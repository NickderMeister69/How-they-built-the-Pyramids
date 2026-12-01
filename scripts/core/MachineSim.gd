class_name MachineSim
## Veredelungsmaschinen mit Eingang und Ausgang [V]: Polierrad (Shabti-Mannschaft, optional Welle),
## Glasurofen (polierte → glasierte Ziegel ×5), Druckerpresse (angetrieben, Lehmziegel → geschnitzt ×3).
## Bänder füllen den Eingang und leeren den Ausgang (BeltSim), Spieler legen mit Linksklick ein und nehmen heraus.

const MACHINES := ["polierrad", "glasurofen", "druckpresse", "goldtiegel"]

## Hauptmaterial, das die Maschine annimmt (für Texte).
static func accepts(type: String) -> int:
	match type:
		"polierrad", "druckpresse", "goldtiegel": return Cfg.MAT_PLAIN
		"glasurofen": return Cfg.MAT_POLISHED
	return 0

## Alle Materialien, die die Maschine annimmt. Der Tiegel vergoldet jeden Ziegel außer goldenen [A].
static func accepts_mat(type: String, mat: int) -> bool:
	if type == "goldtiegel":
		return mat != Cfg.MAT_GOLD and mat != Cfg.MAT_NONE and mat != Cfg.MAT_CLAY
	return mat == accepts(type)

static func produces(type: String) -> int:
	match type:
		"polierrad": return Cfg.MAT_POLISHED
		"glasurofen": return Cfg.MAT_GLAZED
		"druckpresse": return Cfg.MAT_CARVED
		"goldtiegel": return Cfg.MAT_GOLD
	return 0

static func capacity(o: Dictionary) -> int:
	match str(o.type):
		"polierrad": return Cfg.POLIERRAD_BIN_BASE * int(Cfg.POLIERRAD_BIN[int(o.up.bin)])
		"glasurofen": return Cfg.GLASUROFEN_CAP
		"druckpresse": return Cfg.PRESSE_CAP
		"goldtiegel": return Cfg.TIEGEL_BIN_BASE * int(level_value(o, "bin"))
	return 0

static func can_take(o: Dictionary, mat: int) -> bool:
	return MACHINES.has(o.type) and accepts_mat(o.type, mat) and (o.inp as Array).size() < capacity(o)

## Ziegel in den Eingang legen. true bei Erfolg.
static func put(o: Dictionary, mat: int) -> bool:
	if not can_take(o, mat):
		return false
	(o.inp as Array).append(mat)
	return true

# --- Polierrad -----------------------------------------------------------------------
static func seats(o: Dictionary) -> int:
	return int(level_value(o, "crew"))

## Beitrag eines Shabti: Fähigkeit macht ihn geschickter [A], Feine Hände +30 % [V-Eigenschaft].
static func shabti_factor(sh: Dictionary) -> float:
	var f := clampf(0.55 + 0.09 * int(sh.skl), 0.4, 1.4)
	if ShabtiSim.has_trait(sh, "feine_haende"):
		f *= 1.3
	if ShabtiSim.has_trait(sh, "meisterpolierer"):
		f *= 2.0
	return f

## Mannschaft: stärkster Shabti voll, jeder weitere weniger [V „×1, +0,6, +0,4, …“]. Ergebnis als Faktor (1,38 = +138 %).
static func crew_bonus(ws: WorldState, oid: int) -> float:
	var fs := []
	var crew := PowerSim._shabti_at(ws, oid)
	for i in mini(crew.size(), seats(ws.objects[oid])):   # nur wer einen Platz hat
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
	return _raw_spb(ws, oid) / ws.refine_mult()

static func _raw_spb(ws: WorldState, oid: int) -> float:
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
		if not MACHINES.has(o.type) or o.type == "goldtiegel" or (o.inp as Array).is_empty():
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

## Upgrade-Stufen je Maschine [V Polierrad v5 1:37:50, Goldschmiedetiegel v5 2:07:50]:
## Jede Spalte steigt für sich auf, bezahlt aus der Teamkasse. „costs[i]“ = Preis von Stufe i auf i+1.
const UPGRADES := {
	"polierrad": {
		"zeit": {"name": "Polierzeit", "text": "Sekunden pro Ziegel.", "levels": Cfg.POLIERRAD_TIME, "costs": Cfg.POLIERRAD_TIME_COST, "fmt": "s"},
		"bin": {"name": "Behälter", "text": "Ziegel, die Ein- und Ausgang fassen.", "levels": Cfg.POLIERRAD_BIN, "costs": Cfg.POLIERRAD_BIN_COST, "fmt": "x"},
		"crew": {"name": "Mannschaft", "text": "Shabti-Plätze, die er bietet – jeder weitere Shabti bringt etwas weniger (×1, +0,6, +0,4, …).", "levels": Cfg.POLIERRAD_SEATS, "costs": Cfg.POLIERRAD_SEAT_COST, "fmt": "seats"},
	},
	"goldtiegel": {
		"tiegel": {"name": "Tiegel", "text": "Flüssiges Gold, das der Topf fasst, und Goldsplitter, die die Schale nimmt (beides wächst).", "levels": [40, 80, 120], "costs": [800, 2400], "fmt": "chips"},   # [V 40 → 80, 800; A Rest]
		"guss": {"name": "Gusszeit", "text": "Sekunden pro vergoldetem Ziegel.", "levels": [2.0, 1.5, 1.0], "costs": [1500, 4000], "fmt": "s"},   # [V 1,5 → 1 für 4.000; A Rest]
		"hitze": {"name": "Hitzeverlust", "text": "Hitze, die das Feuer jede Sekunde verliert.", "levels": [0.04, 0.03, 0.02], "costs": [600, 1800], "fmt": "pct"},   # [V 4 → 3 %/s für 600; A Rest]
		"bin": {"name": "Ziegelbehälter", "text": "Ziegel, die aufs Vergolden warten, und goldene, die abgeholt werden wollen.", "levels": [1, 2, 4], "costs": [800, 2000], "fmt": "x"},   # [V ×2 → ×4 für 2.000; A Rest]
		"crew": {"name": "Mannschaft", "text": "Shabti-Plätze, die er bietet – jeder weitere Shabti bringt etwas weniger (×1, +0,6, +0,4, …).", "levels": [2, 3, 4], "costs": [1500, 4000], "fmt": "seats"},   # [V 2 → 3 für 1.500; A Rest]
	},
}

static func default_up(type: String) -> Dictionary:
	var d := {}
	for k in UPGRADES.get(type, {}):
		d[k] = 0
	return d

static func upgrade_def(type: String, key: String) -> Dictionary:
	return UPGRADES.get(type, {}).get(key, {})

static func upgrade_levels(type: String, key: String) -> Array:
	return upgrade_def(type, key).get("levels", [])

static func level_value(o: Dictionary, key: String):
	var lv := upgrade_levels(str(o.type), key)
	return lv[clampi(int(o.get("up", {}).get(key, 0)), 0, lv.size() - 1)]

static func upgrade_cost(type: String, key: String, lvl: int) -> int:
	var costs: Array = upgrade_def(type, key).get("costs", [])
	return int(costs[lvl]) if lvl >= 0 and lvl < costs.size() else -1

static func value_text(type: String, key: String, lvl: int) -> String:
	var d := upgrade_def(type, key)
	var v = d.levels[lvl]
	match str(d.fmt):
		"s": return "%s s/Ziegel" % PowerSim._n(v) if type == "polierrad" else "%s s" % PowerSim._n(v)
		"x": return "×%d" % int(v)
		"seats": return "%d Plätze" % int(v)
		"pct": return "%d %%/s" % int(round(float(v) * 100.0))
		"chips": return "%d Goldsplitter" % int(v)
	return str(v)

static func total_level(o: Dictionary) -> int:
	var n := 0
	for k in o.get("up", {}):
		n += int(o.up[k])
	return n

static func max_level(type: String) -> int:
	var n := 1
	for k in UPGRADES.get(type, {}):
		n += upgrade_levels(type, k).size() - 1
	return n

## Kurzer Status für Tooltip/Übersicht [V „Lehm 160 / 160 → poliert 1 / 160 · Alle 1.02 s ein Ziegel · Tempo ×1.38“].
static func status_lines(ws: WorldState, oid: int) -> Array:
	var o: Dictionary = ws.objects[oid]
	if o.type == "goldtiegel":
		return GoldSim.tiegel_lines(ws, oid)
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
