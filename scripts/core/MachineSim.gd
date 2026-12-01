class_name MachineSim
## Veredelungsmaschinen mit Eingang und Ausgang [V]: Polierrad (Shabti-Mannschaft, optional Welle),
## Glasurofen (polierte → glasierte Ziegel ×5), Druckerpresse (angetrieben, Lehmziegel → geschnitzt ×3).
## Bänder füllen den Eingang und leeren den Ausgang (BeltSim), Spieler legen mit Linksklick ein und nehmen heraus.

const MACHINES := ["polierrad", "glasurofen", "druckpresse"]

static func accepts(type: String) -> int:
	match type:
		"polierrad", "druckpresse": return Cfg.MAT_PLAIN
		"glasurofen": return Cfg.MAT_POLISHED
	return 0

static func produces(type: String) -> int:
	match type:
		"polierrad": return Cfg.MAT_POLISHED
		"glasurofen": return Cfg.MAT_GLAZED
		"druckpresse": return Cfg.MAT_CARVED
	return 0

static func capacity(o: Dictionary) -> int:
	match str(o.type):
		"polierrad": return Cfg.POLIERRAD_BIN_BASE * int(Cfg.POLIERRAD_BIN[int(o.up.bin)])
		"glasurofen": return Cfg.GLASUROFEN_CAP
		"druckpresse": return Cfg.PRESSE_CAP
	return 0

static func can_take(o: Dictionary, mat: int) -> bool:
	return MACHINES.has(o.type) and mat == accepts(o.type) and (o.inp as Array).size() < capacity(o)

## Ziegel in den Eingang legen. true bei Erfolg.
static func put(o: Dictionary, mat: int) -> bool:
	if not can_take(o, mat):
		return false
	(o.inp as Array).append(mat)
	return true

# --- Polierrad -----------------------------------------------------------------------
static func seats(o: Dictionary) -> int:
	return int(Cfg.POLIERRAD_SEATS[int(o.up.crew)])

## Beitrag eines Shabti: Fähigkeit macht ihn geschickter [A], Feine Hände +30 % [V-Eigenschaft].
static func shabti_factor(sh: Dictionary) -> float:
	var f := clampf(0.55 + 0.09 * int(sh.skl), 0.4, 1.4)
	if ShabtiSim.has_trait(sh, "feine_haende"):
		f *= 1.3
	return f

## Mannschaft: stärkster Shabti voll, jeder weitere weniger [V „×1, +0,6, +0,4, …“]. Ergebnis als Faktor (1,38 = +138 %).
static func crew_bonus(ws: WorldState, oid: int) -> float:
	var fs := []
	var crew := PowerSim._shabti_at(ws, oid)
	for i in mini(crew.size(), seats(ws.objects[oid])):   # nur wer einen Platz an den Speichen hat
		fs.append(shabti_factor(crew[i]))
	fs.sort()
	fs.reverse()
	var b := 0.0
	for i in mini(fs.size(), Cfg.POLIERRAD_SEAT_WEIGHT.size()):
		b += float(fs[i]) * float(Cfg.POLIERRAD_SEAT_WEIGHT[i])
	return b

## Tempo des Polierrads: Mannschaft plus Wellenkraft.
static func polierrad_tempo(ws: WorldState, oid: int) -> float:
	return crew_bonus(ws, oid) + PowerSim.rpm_of(ws, oid) * Cfg.POLIERRAD_RPM_TEMPO

static func seconds_per_brick(ws: WorldState, oid: int) -> float:
	var o: Dictionary = ws.objects[oid]
	match str(o.type):
		"polierrad":
			var t := polierrad_tempo(ws, oid)
			return INF if t <= 0.0 else float(Cfg.POLIERRAD_TIME[int(o.up.zeit)]) / t
		"glasurofen":
			return Cfg.GLASUROFEN_TIME
		"druckpresse":
			var rpm := PowerSim.rpm_of(ws, oid)
			return INF if rpm <= 0.0 else Cfg.PRESSE_TIME_16 * 16.0 / rpm
	return INF

## Server-Schritt. Gibt geänderte Objekt-IDs zurück.
static func tick(ws: WorldState, dt: float) -> Array:
	var changed := []
	for oid in ws.objects:
		var o: Dictionary = ws.objects[oid]
		if not MACHINES.has(o.type) or (o.inp as Array).is_empty():
			continue
		if (o.out as Array).size() >= capacity(o):
			continue   # Ausgang voll
		var spb := seconds_per_brick(ws, oid)
		if spb == INF:
			continue
		o.prog = float(o.prog) + dt / spb
		var made := false
		while float(o.prog) >= 1.0 and not (o.inp as Array).is_empty() and (o.out as Array).size() < capacity(o):
			o.prog = float(o.prog) - 1.0
			(o.inp as Array).pop_front()
			(o.out as Array).append(produces(o.type))
			made = true
		if (o.inp as Array).is_empty():
			o.prog = 0.0
		if made:
			changed.append(oid)
	return changed

## Upgrade-Stufen des Polierrads [V „LEVEL 3/8 · bezahlt aus der Teamkasse“].
const UPGRADES := {
	"zeit": {"name": "Polierzeit", "text": "Sekunden pro Ziegel."},
	"bin": {"name": "Behälter", "text": "Ziegel, die Ein- und Ausgang fassen."},
	"crew": {"name": "Mannschaft", "text": "Shabti-Plätze, die er bietet – jeder weitere Shabti bringt etwas weniger (×1, +0,6, +0,4, …)."},
}

static func upgrade_levels(key: String) -> Array:
	match key:
		"zeit": return Cfg.POLIERRAD_TIME
		"bin": return Cfg.POLIERRAD_BIN
		"crew": return Cfg.POLIERRAD_SEATS
	return []

static func upgrade_cost(key: String, lvl: int) -> int:
	var costs: Array = {"zeit": Cfg.POLIERRAD_TIME_COST, "bin": Cfg.POLIERRAD_BIN_COST, "crew": Cfg.POLIERRAD_SEAT_COST}[key]
	return int(costs[lvl]) if lvl >= 0 and lvl < costs.size() else -1

static func value_text(key: String, lvl: int) -> String:
	var v = upgrade_levels(key)[lvl]
	match key:
		"zeit": return "%s s/Ziegel" % PowerSim._n(v)
		"bin": return "×%d" % int(v)
		"crew": return "%d Plätze" % int(v)
	return ""

static func total_level(o: Dictionary) -> int:
	return int(o.up.zeit) + int(o.up.bin) + int(o.up.crew)

## Kurzer Status für Tooltip/Übersicht [V „Lehm 160 / 160 → poliert 1 / 160 · Alle 1.02 s ein Ziegel · Tempo ×1.38“].
static func status_lines(ws: WorldState, oid: int) -> Array:
	var o: Dictionary = ws.objects[oid]
	var cap := capacity(o)
	var lines := ["%s %d / %d → %s %d / %d" % [{"glasurofen": "Poliert"}.get(o.type, "Lehm"), (o.inp as Array).size(), cap,
		{"polierrad": "poliert", "glasurofen": "glasiert", "druckpresse": "geschnitzt"}[o.type], (o.out as Array).size(), cap]]
	var spb := seconds_per_brick(ws, oid)
	match str(o.type):
		"polierrad":
			var t := polierrad_tempo(ws, oid)
			lines.append(("Alle %s s ein Ziegel · Tempo ×%s" % [PowerSim._n(spb), PowerSim._n(t)]) if spb != INF else "Steht still – setz Shabti an die Speichen oder leg eine Welle an")
			lines.append("Mannschaft %d / %d · +%d %%" % [mini(PowerSim._shabti_at(ws, oid).size(), seats(o)), seats(o), int(round(crew_bonus(ws, oid) * 100.0))])
			if PowerSim.rpm_of(ws, oid) > 0.0:
				lines.append("Wellenkraft %s U/min" % PowerSim._n(PowerSim.rpm_of(ws, oid)))
		"glasurofen":
			lines.append("Brennt alle %s s einen Ziegel" % PowerSim._n(spb))
		"druckpresse":
			lines.append_array(PowerSim.status_lines(ws, oid))
			if spb != INF:
				lines.append("Alle %s s ein Ziegel" % PowerSim._n(spb))
	return lines
