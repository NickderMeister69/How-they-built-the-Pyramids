class_name PowerSim
## Antrieb [V]: Wellen übertragen Drehbewegung von Quellen (Handkurbel, Tretrad, Nil-Wasserrad) zu Maschinen.
## Quellen liefern U/min und Belastbarkeit; jede Maschine braucht Belastung je Umdrehung
## („schnellere Welle = schnellere Maschine, mehr Belastung“). Braucht die Leitung mehr als sie liefert,
## steht alles still („Überlastet … → gestoppt“). Tempo-Zahnräder ändern die Drehzahl um ihr Verhältnis
## und holen sich die Kraft von dem Ende, an dem sie ankommt.
##
## Wellenstücke liegen im selben 2,5-m-Raster wie die Bänder: WorldState.shafts {key: {t, d, r?, st?, t0}}.
## Ergebnis (nicht gespeichert): WorldState.power = {"s": {key: rpm}, "o": {oid: [rpm, need, cap, over]}}.

const B := Cfg.BRICK

# --- Raster und Anschlüsse ----------------------------------------------------------
## Anschlüsse eines Stücks: [richtung, höhenversatz]
static func ports(t: Dictionary) -> Array:
	var d := int(t.d)
	match str(t.t):
		"getriebe":
			return [[0, 0], [1, 0], [2, 0], [3, 0]]
		"wellenaufsatz":
			return [[(d + 2) % 4, 0], [d, 1]]
	return [[d, 0], [(d + 2) % 4, 0]]

static func port_tile(k: int, port: Array) -> int:
	return BeltSim.neighbor(k, int(port[0]), int(port[1]))

## Felder, die ein Stück belegt (der Wellenaufsatz reicht eine Stufe hinauf).
static func piece_tiles(ws: WorldState, k: int) -> Array:
	var t: Dictionary = ws.shafts[k]
	if t.t == "wellenaufsatz":
		var c := BeltSim.unkey(k)
		return [k, BeltSim.key(c.x, c.y, c.z + 1)]
	return [k]

static func check_tile(ws: WorldState, k: int, kind: String, d: int) -> String:
	var c := BeltSim.unkey(k)
	if ws.shafts.has(k) or ws.shaft_alias.has(k):
		return "Hier liegt schon eine Welle."
	if ws.belts.has(k):
		return "Hier liegt ein Band."
	if ws.obj_tiles.has(k):
		return "Hier steht etwas."
	if BeltSim.solid(ws, c.x, c.y, c.z):
		return "Hier ist ein Ziegel im Weg."
	if not BeltSim.has_floor(ws, c.x, c.y, c.z):
		return "Eine Welle braucht festen Boden."
	if c.z == 0 and ws.layout.center.z + c.y * B < WorldBuilder_BANK_Z - 1.0:
		return "Nicht im Nil."
	if kind == "wellenaufsatz" and BeltSim.ramp_up(ws, k, d) != 1:
		return "Ein Wellenaufsatz gehört direkt vor eine Pyramidenstufe, Pfeil zur Stufe."
	return ""

const WorldBuilder_BANK_Z := -103.0

static func add_piece(ws: WorldState, k: int, kind: String, d: int) -> void:
	var t := {"t": kind, "d": d, "t0": ws.play_time}
	if kind == "tempo":
		t.r = 2.0
		t.st = 0
	ws.shafts[k] = t
	ws.rebuild_caches()

static func remove_piece(ws: WorldState, k: int) -> void:
	ws.shafts.erase(k)
	ws.rebuild_caches()

## Nachbarn eines Stücks: [[art ("s"/"o"), id, über welchen eigenen Anschluss], …]
static func _neighbors(ws: WorldState, k: int) -> Array:
	var out := []
	var t: Dictionary = ws.shafts[k]
	var mine := piece_tiles(ws, k)
	var pl := ports(t)
	for pi in pl.size():
		var tt := port_tile(k, pl[pi])
		var nk := -1
		if ws.shafts.has(tt):
			nk = tt
		elif ws.shaft_alias.has(tt):
			nk = int(ws.shaft_alias[tt])
		if nk >= 0 and nk != k:
			for np in ports(ws.shafts[nk]):
				if mine.has(port_tile(nk, np)):
					out.append(["s", nk, pi])
					break
			continue
		var oid := int(ws.obj_tiles.get(tt, -1))
		if oid >= 0 and Cfg.PLANS.get(ws.objects[oid].type, {}).get("power", false):
			out.append(["o", oid, pi])
	return out

# --- Quellen -----------------------------------------------------------------------
static func _shabti_at(ws: WorldState, oid: int) -> Array:
	var out := []
	for sid in ws.shabti:
		var sh: Dictionary = ws.shabti[sid]
		if int(sh.job) == oid and not bool(sh.get("strike", false)) and str(sh.carried_by) == "" and not ShabtiSim.paused(ws, sh) \
				and Vector2(sh.pos.x - ws.objects[oid].pos.x, sh.pos.z - ws.objects[oid].pos.z).length() < maxf(3.5, WorldState.footprint(str(ws.objects[oid].type)) + 1.5):
			out.append(sh)
	return out

## [rpm, Belastbarkeit] einer Quelle, [0, 0] wenn sie gerade nicht dreht.
static func source_output(ws: WorldState, oid: int) -> Array:
	var o: Dictionary = ws.objects[oid]
	match str(o.type):
		"handkurbel":
			var crew := _shabti_at(ws, oid)
			var on := float(o.get("crank_until", 0.0)) > ws.play_time or crew.size() > 0
			var f := 1.0
			for sh in crew:
				f = maxf(f, ShabtiSim.trait_mult(sh, "handkurbel"))   # Kräftiger Bau kurbelt +10 % [V]
			return [8.0 * f, 64.0 * f] if on else [0.0, 0.0]
		"tretrad":
			var rpm := 0.0
			if float(o.get("crank_until", 0.0)) > ws.play_time:
				rpm = float(o.get("run_rpm", 6.0))
			# Mehrere Läufer nebeneinander: schnellster voll, jeder weitere weniger [V vHA 0:34:17; Gewichte A]
			var rs := []
			for sh in _shabti_at(ws, oid):
				rs.append(shabti_rpm(sh))
			rs.sort()
			rs.reverse()
			var crew_rpm := 0.0
			for i in mini(rs.size(), mini(MachineSim.seats(o), Cfg.POLIERRAD_SEAT_WEIGHT.size())):
				crew_rpm += float(rs[i]) * float(Cfg.POLIERRAD_SEAT_WEIGHT[i])
			rpm = maxf(rpm, crew_rpm)
			return [rpm, rpm * float(Cfg.POWER_SOURCES.tretrad.cap_per_rpm)]
		"wasserrad":
			# Pfleger: je +20 % [V], Leichtfuß 15 % mehr [V]
			var bonus := 1.0
			var crew := _shabti_at(ws, oid)
			for i in mini(2, crew.size()):
				bonus += Cfg.WASSERRAD_PFLEGER_BONUS * wheel_trait(crew[i]) * ShabtiSim.trait_mult(crew[i], "wasserrad")
			return [8.0 * bonus, 256.0 * bonus]
	return [0.0, 0.0]

## Tempo des Läufers (Spieler-Tempostufe bzw. Shabti-Tempo) → U/min, 6–28 [V-Spanne, A-Formel].
static func tretrad_rpm(speed_lvl: int) -> float:
	return clampf(6.0 + 2.0 * speed_lvl, 6.0, float(Cfg.POWER_SOURCES.tretrad.rpm_max))

## Tretrad mit Shabti: Tretradläufer drehen 50 % schneller, Leichtfuß 15 % [V] (auch über die Höchstdrehzahl hinaus)
static func shabti_rpm(sh: Dictionary) -> float:
	var r := tretrad_rpm(int(sh.spd)) * wheel_trait(sh)
	return r * 1.5 if ShabtiSim.has_trait(sh, "tretradlaeufer") else r

## Räder antreiben: Leichtfuß +15 %, Trippelschritt −15 % [V]
static func wheel_trait(sh: Dictionary) -> float:
	if ShabtiSim.has_trait(sh, "flinke_fuesse"):
		return Cfg.TRAIT_SWIFT_WHEEL
	return Cfg.TRAIT_SHORT_WHEEL if ShabtiSim.has_trait(sh, "kurze_beine") else 1.0

static func is_source(type: String) -> bool:
	return Cfg.POWER_SOURCES.has(type)

# --- Netz lösen -----------------------------------------------------------------------
## Berechnet Drehzahlen und Belastung aller Netze neu.
static func solve(ws: WorldState) -> Dictionary:
	var res := {"s": {}, "o": {}}
	var seen := {}
	# alle Knoten: Wellenstücke und angeschlossene Antriebsobjekte
	var nodes := []
	for k in ws.shafts:
		nodes.append(["s", k])
	for oid in ws.objects:
		if Cfg.PLANS.get(ws.objects[oid].type, {}).get("power", false):
			nodes.append(["o", oid])
	for start in nodes:
		var sid := "%s%d" % start
		if seen.has(sid):
			continue
		# Komponente sammeln (ohne Übersetzung), mit relativer Drehzahl je Knoten
		var comp := _component(ws, start, seen)
		var scale: Dictionary = comp.scale
		var best_rpm := 0.0
		var cap := 0.0
		for n in comp.nodes:
			if n[0] == "o" and is_source(ws.objects[n[1]].type):
				var out := source_output(ws, n[1])
				cap += float(out[1])
				var s: float = scale.get("%s%d" % n, 1.0)
				if float(out[0]) > 0.0 and float(out[0]) / s > best_rpm:
					best_rpm = float(out[0]) / s
		var need := 0.0
		for n in comp.nodes:
			if n[0] == "o" and Cfg.POWER_USE.has(ws.objects[n[1]].type):
				need += float(Cfg.POWER_USE[ws.objects[n[1]].type]) * best_rpm * float(scale.get("%s%d" % n, 1.0))
		var over := need > cap + 0.001
		var base := 0.0 if over else best_rpm
		for n in comp.nodes:
			var rpm := base * float(scale.get("%s%d" % n, 1.0))
			if n[0] == "s":
				res.s[n[1]] = rpm
			else:
				res.o[n[1]] = [rpm, need, cap, 1 if over else 0]
	ws.power = res
	return res

## Breitensuche über ein Netz; Tempo-Zahnräder multiplizieren beim Durchqueren mit ihrem Verhältnis.
static func _component(ws: WorldState, start: Array, seen: Dictionary) -> Dictionary:
	var scale := {}
	var nodes := []
	var queue := [[start, 1.0, -1]]   # [knoten, maßstab, über welchen anschluss betreten (nur Wellen)]
	while not queue.is_empty():
		var item: Array = queue.pop_front()
		var n: Array = item[0]
		var id := "%s%d" % n
		if seen.has(id):
			continue
		seen[id] = true
		scale[id] = float(item[1])
		nodes.append(n)
		if n[0] == "s":
			var t: Dictionary = ws.shafts[n[1]]
			for nb in _neighbors(ws, n[1]):
				var f := float(item[1])
				if t.t == "tempo":
					# betreten über den einen Anschluss → auf der anderen Seite ×r
					var entered := int(item[2])
					if entered >= 0 and int(nb[2]) != entered:
						f *= float(t.r)
				var nid := "%s%d" % [nb[0], nb[1]]
				if not seen.has(nid):
					queue.append([[nb[0], nb[1]], f, _entry_port(ws, nb, n)])
		else:
			# Objekt: alle Wellen, die an seine Felder grenzen
			for k in ws.shafts:
				for nb in _neighbors(ws, k):
					if nb[0] == "o" and int(nb[1]) == int(n[1]):
						var sid := "s%d" % k
						if not seen.has(sid):
							queue.append([["s", k], float(item[1]), int(nb[2])])
	# Tempo-Zahnräder, die zuerst betreten wurden, ohne Seite: Maßstab bleibt
	return {"nodes": nodes, "scale": scale}

## Über welchen Anschluss betritt man Knoten nb, wenn man von n kommt (nur für Wellen relevant).
static func _entry_port(ws: WorldState, nb: Array, from: Array) -> int:
	if nb[0] != "s":
		return -1
	for x in _neighbors(ws, nb[1]):
		if x[0] == from[0] and int(x[1]) == int(from[1]):
			return int(x[2])
	return -1

static func rpm_of(ws: WorldState, oid: int) -> float:
	var p: Array = ws.power.get("o", {}).get(oid, [0.0, 0.0, 0.0, 0])
	return float(p[0])

# --- Maschinen ----------------------------------------------------------------------
const DIGGERS := ["tonschoepfer", "schlammrad"]

## Server: Maschinen arbeiten. Gibt geänderte Objekt-IDs zurück.
static func tick(ws: WorldState, dt: float) -> Array:
	var changed := []
	for oid in ws.objects:
		var o: Dictionary = ws.objects[oid]
		if o.type in DIGGERS:
			_dredge(ws, oid, dt, changed)
			continue
		var rpm := rpm_of(ws, oid)
		if rpm <= 0.0:
			continue
		match str(o.type):
			"zahnradhand":
				o.acc = minf(float(o.get("acc", 0.0)) + rpm / 60.0 * dt / Cfg.ZAHNRADHAND_REVS_PER_BRICK, 2.0)
				if float(o.acc) >= 1.0 and _claw(ws, oid, changed):
					o.acc = float(o.acc) - 1.0
	return changed

# --- Lehmbagger, intern „tonschoepfer“ (0.9.12) ----------------------------------------------------------------
## Fahrer-Faktor: Shabti der Mannschaft und ein Spieler, der ihn mit E angeworfen hat, zählen wie bei
## anderen Mannschaften (×1, +0,6) [V „treibt es an wie ein Shabti“, „MANNSCHAFT 0/2“; Gewichte A]. 0 = Leerlauf.
## Schlammschöpfrad (0.9.22) nutzt denselben Ablauf: schöpft ohne Fahrer, Läufer vervielfachen, Welle optional.
static func dredger_drive(ws: WorldState, oid: int) -> float:
	var o: Dictionary = ws.objects[oid]
	var fs := []
	var crew := _shabti_at(ws, oid)
	for i in mini(crew.size(), ShabtiSim.job_slots(str(o.type))):
		fs.append(MachineSim.shabti_factor(crew[i], str(o.type)))
	if float(o.get("crank_until", 0.0)) > ws.play_time:
		fs.append(1.0)
	fs.sort()
	fs.reverse()
	if o.type == "schlammrad":
		# [V „zwei Shabti … für 4x so viel“]: je Läufer +1,5 (zwei gewöhnliche = ×4), höchstens zwei zählen
		var m := 1.0
		for i in mini(fs.size(), Cfg.SCHLAMMRAD_RUNNERS):
			m += Cfg.SCHLAMMRAD_RUNNER * float(fs[i])
		return m
	var b := 0.0
	for i in mini(fs.size(), Cfg.POLIERRAD_SEAT_WEIGHT.size()):
		b += float(fs[i]) * float(Cfg.POLIERRAD_SEAT_WEIGHT[i])
	return b

## Tempo durch die Welle: Lehmbagger linear ab 0 [V „16 U/min = ×1“]; Schlammrad ×rpm/5,66 [V „12 U/min ×2.12“],
## ohne oder mit langsamer Welle ×1, weil es auch ohne Antrieb schöpft [V Kartentext; Untergrenze A].
static func dig_tempo(ws: WorldState, oid: int) -> float:
	var rpm := rpm_of(ws, oid)
	if ws.objects[oid].type == "schlammrad":
		return maxf(1.0, rpm / Cfg.SCHLAMMRAD_RPM_X1)
	return rpm / Cfg.TONSCHOEPFER_RPM_X1

static func dig_bank(type: String) -> float:
	return Cfg.SCHLAMMRAD_BANK if type == "schlammrad" else Cfg.TONSCHOEPFER_BANK

## Grabtempo in g/s: Grundwert × Tempo der Welle × Grabkraft × Fahrer/Läufer.
static func dredger_rate(ws: WorldState, oid: int) -> float:
	var o: Dictionary = ws.objects[oid]
	if not near_bank(o.pos, dig_bank(str(o.type))):
		return 0.0
	var base := Cfg.SCHLAMMRAD_G_PER_S if o.type == "schlammrad" else Cfg.TONSCHOEPFER_G_PER_S
	return base * dig_tempo(ws, oid) * float(MachineSim.level_value(o, "dig")) * dredger_drive(ws, oid)

static func dredger_cap(o: Dictionary) -> float:
	return float(MachineSim.level_value(o, "trog")) * 1000.0

## Wurfweite von Schlammrad/Tonschöpfer (waagerecht ab der Mitte).
static func dredger_reach(o: Dictionary) -> float:
	var reach := float(MachineSim.level_value(o, "weite"))
	if o.type == "schlammrad":
		reach += Cfg.SCHLAMMRAD_EDGE   # gemessen ab dem Radrand, wie vor 0.9.22 – alte Anlagen laufen weiter
	return reach

## Ziele in Wurfweite, nächstes zuerst: Formenregale mit leerer Form und Tontrichter mit Platz.
static func dredger_targets(ws: WorldState, oid: int) -> Array:
	var o: Dictionary = ws.objects[oid]
	var reach := dredger_reach(o)
	var found := []
	for rid in ws.objects:
		var r: Dictionary = ws.objects[rid]
		# Schlammrad nur in Formen [V „schleudert ihn in Formen“], Lehmbagger auch in Lehmtrichter
		if not (r.type == "rack" or (r.type == "hopper" and o.type == "tonschoepfer")):
			continue
		var d := Vector2(r.pos.x - o.pos.x, r.pos.z - o.pos.z).length()
		if d > reach:
			continue
		if r.type == "hopper" and int(r.clay) >= MachineSim.clay_cap_g("hopper", r):
			continue
		if r.type == "rack":
			var free := false
			for m in r.molds:
				if int(m.state) == WorldState.MOLD_EMPTY:
					free = true
					break
			if not free:
				continue
		found.append([d, rid])
	found.sort()
	var out := []
	for x in found:
		out.append(int(x[1]))
	return out

static func _dredge(ws: WorldState, oid: int, dt: float, changed: Array) -> void:
	var o: Dictionary = ws.objects[oid]
	var acc := float(o.get("acc", 0.0))
	var bucket := int(acc / 2000.0)
	# Fahrer-Faktor im Objekt merken: Gäste zählen play_time nicht mit und lesen ihn für den Tooltip
	var dv := dredger_drive(ws, oid)
	if absf(dv - float(o.get("dv", 0.0))) > 0.001:
		o.dv = dv
		if not changed.has(oid):
			changed.append(oid)
	acc = minf(acc + dredger_rate(ws, oid) * dt, dredger_cap(o))
	o.wt = float(o.get("wt", 0.0)) + dt
	if float(o.wt) >= float(MachineSim.level_value(o, "takt")):
		o.wt = 0.0
		if acc >= 1.0:
			var tg := dredger_targets(ws, oid)
			if not tg.is_empty():
				var rid: int = tg[0]
				var r: Dictionary = ws.objects[rid]
				var amount := mini(int(acc), Cfg.SCHLAMMRAD_THROW_G if o.type == "schlammrad" else Cfg.TONSCHOEPFER_THROW_G)
				var used := 0
				if r.type == "rack":
					used = ws.pour_into_rack(rid, amount)
				else:
					used = mini(amount, MachineSim.clay_cap_g("hopper", r) - int(r.clay))
					r.clay = int(r.clay) + used
				if used > 0:
					acc -= used
					o.fired = ws.play_time
					if not changed.has(rid):
						changed.append(rid)
	o.acc = acc
	if int(acc / 2000.0) != bucket and not changed.has(oid):
		changed.append(oid)

## Tooltip-Zeilen [V „Ton 0 / 40 kg“, „Leerlauf“, „Schleudert Ton · 4.5 m · nichts in Reichweite“], Texte eigen.
static func dredger_lines(ws: WorldState, oid: int) -> Array:
	var o: Dictionary = ws.objects[oid]
	var lines := [("Im Trog %s / %d kg Lehm" if o.type == "schlammrad" else "Im Kasten %s / %d kg Ton") % [_n(float(o.get("acc", 0.0)) / 1000.0), int(MachineSim.level_value(o, "trog"))]]
	var rpm := rpm_of(ws, oid)
	var drive := float(o.get("dv", 0.0))   # vom Server gesetzt (siehe _dredge)
	if o.type == "schlammrad":
		return _mudwheel_lines(ws, oid, lines, rpm, maxf(1.0, drive))
	var rate := Cfg.TONSCHOEPFER_G_PER_S * rpm / Cfg.TONSCHOEPFER_RPM_X1 * float(MachineSim.level_value(o, "dig")) * drive
	if not near_bank(o.pos, Cfg.TONSCHOEPFER_BANK):
		lines.append("Zu weit vom Flussufer – hier gibt es nichts zu graben")
	elif drive <= 0.0:
		lines.append("Steht still · niemand treibt ihn an: Shabti einsetzen oder E drücken")
	elif rpm <= 0.0:
		lines.append("Jemand treibt ihn an · aber die Welle steht")
	else:
		lines.append("Gräbt %s kg/s · Welle %s U/min → ×%s" % [_n(rate / 1000.0), _n(rpm), _n(rpm / Cfg.TONSCHOEPFER_RPM_X1)])
	lines.append("Mannschaft %d / 2 · ×%s" % [mini(_shabti_at(ws, oid).size(), 2), _n(drive)])
	var n := dredger_targets(ws, oid).size()
	var reach_txt := ("%d Ziel%s erreichbar" % [n, "" if n == 1 else "e"]) if n > 0 else "keine Form und kein Lehmtrichter erreichbar"
	lines.append("Wirft bis %s m · %s" % [_n(MachineSim.level_value(o, "weite")), reach_txt])
	return lines

## Schlammrad-Tooltip [V „15 kg Lehm pro Minute“, „12 U/min ×2.12“], Texte eigen.
static func _mudwheel_lines(ws: WorldState, oid: int, lines: Array, rpm: float, drive: float) -> Array:
	var o: Dictionary = ws.objects[oid]
	var tempo := maxf(1.0, rpm / Cfg.SCHLAMMRAD_RPM_X1)
	var rate := Cfg.SCHLAMMRAD_G_PER_S * tempo * float(MachineSim.level_value(o, "dig")) * drive
	if not near_bank(o.pos, Cfg.SCHLAMMRAD_BANK):
		lines.append("Zu weit vom Flussufer – hier gibt es keinen Lehm")
	else:
		lines.append("Schöpft %s kg Lehm pro Minute" % _n(rate * 60.0 / 1000.0))
		if rpm > 0.0:
			lines.append("Welle %s U/min → ×%s" % [_n(rpm), _n(tempo)])
	lines.append("Läufer %d / %d · ×%s" % [mini(_shabti_at(ws, oid).size(), Cfg.SCHLAMMRAD_RUNNERS), Cfg.SCHLAMMRAD_RUNNERS, _n(drive)])
	var n := dredger_targets(ws, oid).size()
	var reach_txt := ("%d Form%s erreichbar" % [n, "" if n == 1 else "en"]) if n > 0 else "keine leere Form erreichbar"
	lines.append("Wirft bis %s m · %s" % [_n(MachineSim.level_value(o, "weite")), reach_txt])
	return lines

static func near_bank(p: Vector3, dist: float) -> bool:
	return absf(p.z - WorldBuilder_BANK_Z) <= dist

static func forward(o: Dictionary) -> Vector3:
	return Vector3(sin(float(o.rot)), 0, cos(float(o.rot)))

## Zahnradhand: fertigen Ziegel aus dem Formenregal vorne nehmen und hinten ablegen.
static func _claw(ws: WorldState, oid: int, changed: Array) -> bool:
	var o: Dictionary = ws.objects[oid]
	var fwd := forward(o)
	var rack := -1
	for rid in ws.objects:
		var r: Dictionary = ws.objects[rid]
		if r.type != "rack" or ws.rack_ready_count(rid) == 0:
			continue
		var to: Vector3 = r.pos - o.pos
		to.y = 0
		if to.length() < 4.2 and fwd.dot(to.normalized()) > 0.5:
			rack = rid
			break
	if rack < 0:
		return false
	var back := BeltSim.world_to_tile(ws, (o.pos as Vector3) - fwd * B + Vector3(0, 0.3, 0))
	var placed := false
	var mold: Dictionary = {}
	for m in ws.objects[rack].molds:
		if int(m.state) == WorldState.MOLD_READY:
			mold = m
			break
	var mat := Cfg.MAT_GOLD if bool(mold.get("gold", false)) else Cfg.MAT_PLAIN
	if ws.belts.has(back):
		placed = BeltSim.put(ws, back, mat)
	elif ws.obj_tiles.has(back):
		var cid: int = ws.obj_tiles[back]
		var c: Dictionary = ws.objects[cid]
		if c.has("bricks") and (c.bricks as Array).size() < BeltSim.cap_of(str(c.type), c):
			(c.bricks as Array).append(mat)
			placed = true
			if not changed.has(cid):
				changed.append(cid)
	if not placed:
		return false
	WorldState.take_mold(mold)
	if not changed.has(rack):
		changed.append(rack)
	return true

## Text für den Tooltip [V „Erzeugt 8 U/min · 64 Belastung“, „Leitung braucht 63 von 64 Belastung“,
## „Überlastet: braucht 144 Belastung, die Leitung liefert 64 → gestoppt“].
static func status_lines(ws: WorldState, oid: int) -> Array:
	var o: Dictionary = ws.objects[oid]
	var p: Array = ws.power.get("o", {}).get(oid, [0.0, 0.0, 0.0, 0])
	var lines := []
	if is_source(o.type):
		var out := source_output(ws, oid)
		if float(out[0]) > 0.0:
			lines.append("Erzeugt %s U/min · %s Belastung" % [_n(out[0]), _n(out[1])])
		else:
			lines.append({"handkurbel": "Steht still – kurble, oder setz einen Shabti dran", "tretrad": "Steht still – lauf drin, oder setz einen Shabti hinein"}.get(o.type, "Steht still"))
	elif float(p[0]) > 0.0:
		lines.append("Dreht mit %s U/min · braucht %s Belastung" % [_n(p[0]), _n(float(Cfg.POWER_USE.get(o.type, 0.0)) * float(p[0]))])
	elif o.type != "schlammrad":   # das Schlammrad schöpft auch ohne Welle (0.9.22)
		lines.append("Noch kein Antrieb – leg eine Welle zu einer Kurbel oder einem Rad")
	if int(p[3]) == 1:
		lines.append("Überlastet: braucht %s Belastung, die Leitung liefert %s → gestoppt" % [_n(p[1]), _n(p[2])])
	elif float(p[2]) > 0.0:
		lines.append("Leitung braucht %s von %s Belastung" % [_n(p[1]), _n(p[2])])
	return lines

static func _n(v) -> String:
	var f := float(v)
	if absf(f - round(f)) < 0.005:
		return str(int(round(f)))
	var one := snappedf(f, 0.1)
	return str(one if absf(f - one) < 0.005 else snappedf(f, 0.01)).replace(".", ",")   # ×1,08 bleibt ×1,08

## Stufenloser Regler der Drehzahlräder [V v5 1:30:10 „Auf ×1.75 gesetzt“]: Reglerwert s ≥ 0 → ×(1+s), s < 0 → ÷(1−s), Raster 0,25 [A].
static func gear_r(s: float) -> float:
	s = snappedf(s, 0.25)
	return 1.0 + s if s >= 0.0 else 1.0 / (1.0 - s)

static func gear_s(r: float) -> float:
	return r - 1.0 if r >= 1.0 else 1.0 - 1.0 / r

## Erlaubte Übersetzung für Stufe st (auf das Raster gerundet und auf die Grenzen der Stufe begrenzt).
static func gear_clamp(st: int, r: float) -> float:
	var lim: Array = Cfg.GEAR_RATIOS[st]
	return gear_r(clampf(gear_s(r), gear_s(float(lim[0])), gear_s(float(lim[-1]))))

static func ratio_text(r: float) -> String:
	if r >= 1.0:
		return "×%s" % _n(r)
	return "÷%s" % _n(1.0 / r)
