class_name BeltSim
## Förderbänder [V]: Schilfband, Förderrampe, Splitter, Merger, Sortierer (+ Königlicher Rollsteig für Spieler).
## Raster aus 2,5-m-Feldern, deckungsgleich mit dem Pyramidenraster, mit Höhenstufe (Pyramidenstufe).
## Feldschlüssel: (stufe << 20) | ((i + 512) << 10) | (j + 512).
## Zustand in WorldState: belts {key: {t, d, u?, rule?, rr, t0}} und belt_items {key: [[p, mat], …]} (vorderster zuerst).

const B := Cfg.BRICK
const DIRS := [Vector2i(0, 1), Vector2i(1, 0), Vector2i(0, -1), Vector2i(-1, 0)]
const SIDE_NAMES := ["vorne", "links", "rechts"]

static func key(i: int, j: int, lvl: int) -> int:
	return (lvl << 20) | ((i + 512) << 10) | (j + 512)

static func unkey(k: int) -> Vector3i:
	return Vector3i(((k >> 10) & 1023) - 512, (k & 1023) - 512, k >> 20)

static func neighbor(k: int, d: int, dlvl := 0) -> int:
	var c := unkey(k)
	var dv: Vector2i = DIRS[d]
	return key(c.x + dv.x, c.y + dv.y, c.z + dlvl)

static func left_of(d: int) -> int:
	return (d + 1) % 4

static func right_of(d: int) -> int:
	return (d + 3) % 4

## Oberfläche (Mitte) eines Felds in Weltkoordinaten.
static func tile_center(ws: WorldState, k: int) -> Vector3:
	var c := unkey(k)
	return ws.layout.center + Vector3(c.x * B, c.z * B, c.y * B)

static func world_to_tile(ws: WorldState, p: Vector3) -> int:
	var rel := p - ws.layout.center
	var lvl := maxi(0, int(floor((rel.y + 0.3) / B)))
	return key(int(round(rel.x / B)), int(round(rel.z / B)), lvl)

static func dir_from_yaw(yaw: float) -> int:
	# yaw 0 schaut nach -z (Godot); Richtung des Blicks auf das Raster
	var f := Vector2(-sin(yaw), -cos(yaw))
	if absf(f.x) > absf(f.y):
		return 1 if f.x > 0 else 3
	return 0 if f.y > 0 else 2

## Pyramidenzelle (Ebene lvl) unter diesem Rasterpunkt oder -1.
static func pyramid_cell(ws: WorldState, i: int, j: int, lvl: int) -> int:
	return ws.layout.world_to_cell(ws.layout.center + Vector3(i * B, lvl * B + B * 0.5, j * B))

static func solid(ws: WorldState, i: int, j: int, lvl: int) -> bool:
	var c := pyramid_cell(ws, i, j, lvl)
	return c >= 0 and ws.placed[c] != 0

## Fester Boden für ein Feld: Erdboden, ein gesetzter Ziegel darunter oder ein Baugerüst-Deck.
static func has_floor(ws: WorldState, i: int, j: int, lvl: int) -> bool:
	return lvl == 0 or solid(ws, i, j, lvl - 1) or ws.decks.has(key(i, j, lvl))

static func in_level(t: Dictionary, lvl: int) -> int:
	return lvl + 1 if t.t == "rampe" and not bool(t.get("u", true)) else lvl

static func out_level(t: Dictionary, lvl: int) -> int:
	return lvl + 1 if t.t == "rampe" and bool(t.get("u", true)) else lvl

## Darf hier ein Feld liegen? Gibt "" oder einen Grund zurück.
static func check_tile(ws: WorldState, k: int, kind: String, d: int) -> String:
	var c := unkey(k)
	if ws.belts.has(k):
		return "Hier liegt schon ein Band."
	if ws.shafts.has(k) or ws.shaft_alias.has(k):
		return "Hier liegt eine Welle."
	if ws.obj_tiles.has(k):
		return "Hier steht etwas."
	if solid(ws, c.x, c.y, c.z):
		return "Hier ist ein Ziegel im Weg."
	if not has_floor(ws, c.x, c.y, c.z):
		return "Ein Band braucht festen Boden."
	if c.z == 0 and ws.layout.center.z + c.y * B < WorldBuilder_BANK_Z - 1.0:
		return "Nicht im Nil."
	if kind == "rampe" and ramp_up(ws, k, d) == -1:
		return "Eine Rampe braucht eine Pyramidenstufe direkt davor oder dahinter."
	return ""

const WorldBuilder_BANK_Z := -103.0

## Rampenrichtung: 1 = hinauf (Stufe vorne), 0 = hinunter (Stufe hinten), -1 = keine Stufe.
static func ramp_up(ws: WorldState, k: int, d: int) -> int:
	var c := unkey(k)
	var dv: Vector2i = DIRS[d]
	var f: Vector2i = Vector2i(c.x, c.y) + dv
	var b: Vector2i = Vector2i(c.x, c.y) - dv
	if solid(ws, f.x, f.y, c.z) and not solid(ws, f.x, f.y, c.z + 1):
		return 1
	if solid(ws, b.x, b.y, c.z) and not solid(ws, b.x, b.y, c.z + 1):
		return 0
	return -1

static func add_tile(ws: WorldState, k: int, kind: String, d: int) -> void:
	var t := {"t": kind, "d": d, "rr": 0, "t0": ws.play_time}
	if kind == "rampe":
		t.u = ramp_up(ws, k, d) == 1
	if kind == "sortierer":
		t.rule = {}
	ws.belts[k] = t
	if kind != "rollsteig":
		ws.belt_items[k] = []
	ws.rebuild_caches()

## Entfernt ein Feld; gibt die Ziegel darauf zurück.
static func remove_tile(ws: WorldState, k: int) -> Array:
	var mats := []
	for it in ws.belt_items.get(k, []):
		mats.append(int(it[1]))
	ws.belts.erase(k)
	ws.belt_items.erase(k)
	ws.rebuild_caches()
	return mats

## Felder einer gezogenen Linie (gerade, entlang der längeren Achse).
static func line(a: int, b: int) -> Array:
	var ca := unkey(a)
	var cb := unkey(b)
	var out := []
	var dx := cb.x - ca.x
	var dz := cb.y - ca.y
	if absi(dx) >= absi(dz):
		for n in absi(dx) + 1:
			out.append(key(ca.x + n * signi(dx), ca.y, ca.z))
	else:
		for n in absi(dz) + 1:
			out.append(key(ca.x, ca.y + n * signi(dz), ca.z))
	return out

static func line_dir(a: int, b: int, fallback: int) -> int:
	var ca := unkey(a)
	var cb := unkey(b)
	var dx := cb.x - ca.x
	var dz := cb.y - ca.y
	if dx == 0 and dz == 0:
		return fallback
	if absi(dx) >= absi(dz):
		return 1 if dx > 0 else 3
	return 0 if dz > 0 else 2

# --- Bewegung -------------------------------------------------------------------
static func speed(ws: WorldState) -> float:
	var s := Cfg.BELT_SPEED * (1.0 + float(Cfg.TEAM_UPGRADES.geschmierte_rollen.vals[ws.team_lvl("geschmierte_rollen")]) / 100.0)
	return s * (Cfg.BOON_BELT_MULT if ws.boon_on("segen_strom") else 1.0)

## Seite, von der ein Gegenstand mit Bewegungsrichtung md in Feld t eintritt: 0 hinten, 1 links, 2 rechts, -1 vorne.
static func entry_side(t: Dictionary, md: int) -> int:
	var d := int(t.d)
	if md == d:
		return 0
	if md == (d + 2) % 4:
		return -1
	var from := (md + 2) % 4
	return 1 if from == left_of(d) else 2

static func has_room(ws: WorldState, k: int) -> bool:
	var items: Array = ws.belt_items.get(k, [])
	return items.is_empty() or float(items[-1][0]) > Cfg.BELT_GAP

## Nachbarfeld in Richtung md ab Ausgangsstufe ol, das Gegenstände annimmt (-1 sonst).
static func target_tile(ws: WorldState, k: int, md: int, ol: int) -> int:
	var c := unkey(k)
	var mv: Vector2i = DIRS[md]
	var ni: int = c.x + mv.x
	var nj: int = c.y + mv.y
	for lvl in [ol, ol - 1]:
		if lvl < 0:
			continue
		var nk := key(ni, nj, lvl)
		if ws.belts.has(nk) and in_level(ws.belts[nk], lvl) == ol:
			return nk
	return -1

static func accepts(ws: WorldState, nk: int, md: int, from_k: int) -> bool:
	var t: Dictionary = ws.belts[nk]
	if t.t == "rollsteig":
		return false
	var side := entry_side(t, md)
	if side < 0:
		return false
	if side > 0 and t.t != "merger":
		return false
	if not has_room(ws, nk):
		return false
	if t.t == "merger" and side != int(t.rr):
		# abwechselnd: andere Seite nur, wenn auf der bevorzugten Seite nichts wartet
		if _merger_waiting(ws, nk, int(t.rr), from_k):
			return false
	return true

## Strecke endet hier: kein Band und kein Gebäude kann vom Feld k abnehmen (0.9.48) [V v3 0:30:26].
static func dead_end(ws: WorldState, k: int) -> bool:
	var t: Dictionary = ws.belts[k]
	if t.t == "rollsteig":
		return false
	var d := int(t.d)
	var ol := out_level(t, unkey(k).z)
	var c := unkey(k)
	for md in ([d, left_of(d), right_of(d)] if t.t in ["splitter", "sortierer"] else [d]):
		var nk := target_tile(ws, k, md, ol)
		if nk >= 0:
			var nt: Dictionary = ws.belts[nk]
			var side := entry_side(nt, md)
			if nt.t != "rollsteig" and (side == 0 or (side > 0 and nt.t == "merger")):
				return false
		elif ws.obj_tiles.has(neighbor(key(c.x, c.y, ol), md)):
			return false
	return true

static func _merger_waiting(ws: WorldState, mk: int, side: int, except_k: int) -> bool:
	var t: Dictionary = ws.belts[mk]
	var d := int(t.d)
	var from_dir: int = [(d + 2) % 4, left_of(d), right_of(d)][side]
	var lvl := unkey(mk).z
	for l2 in [lvl, lvl + 1]:
		var sk := neighbor(key(unkey(mk).x, unkey(mk).y, l2), from_dir)
		if sk == except_k or not ws.belts.has(sk):
			continue
		var items: Array = ws.belt_items.get(sk, [])
		if not items.is_empty() and float(items[0][0]) >= 0.999:
			return true
	return false

static func _push(ws: WorldState, nk: int, mat: int) -> void:
	(ws.belt_items[nk] as Array).append([0.0, mat])

## Ausgangsrichtungen eines Felds für einen Gegenstand in Prüfreihenfolge.
static func out_dirs(t: Dictionary, mat: int) -> Array:
	var d := int(t.d)
	match t.t:
		"splitter":
			var opts := [d, left_of(d), right_of(d)]
			var r := int(t.rr) % 3
			return [opts[r], opts[(r + 1) % 3], opts[(r + 2) % 3]]
		"sortierer":
			var side := int(t.get("rule", {}).get(str(Cfg.kind(mat)), 0))
			return [[d, left_of(d), right_of(d)][side]]
	return [d]

## Ein Simulationsschritt. authority=false (Clients): nur Band-zu-Band-Bewegung, keine Lager/Kisten.
## Rückgabe: geänderte Objekt-IDs (nur mit authority).
static func tick(ws: WorldState, dt: float, authority := true) -> Array:
	var changed := []
	if ws.belts.is_empty():
		return changed
	var step := speed(ws) * dt
	for k in ws.belt_items.keys():
		var items: Array = ws.belt_items[k]
		if items.is_empty():
			continue
		for n in items.size():
			var limit := 1.0 if n == 0 else float(items[n - 1][0]) - Cfg.BELT_GAP
			var p := float(items[n][0])
			if p < limit:
				items[n][0] = minf(p + step, limit)
		if float(items[0][0]) < 1.0:
			continue
		var t: Dictionary = ws.belts[k]
		var mat := int(items[0][1])
		var lvl := unkey(k).z
		var ol := out_level(t, lvl)
		var moved := false
		var dirs := out_dirs(t, mat)
		for di in dirs.size():
			var md: int = dirs[di]
			var nk := target_tile(ws, k, md, ol)
			if nk >= 0:
				if accepts(ws, nk, md, k):
					items.pop_front()
					var nt: Dictionary = ws.belts[nk]
					if nt.t == "merger":
						nt.rr = (entry_side(nt, md) + 1) % 3
					_push(ws, nk, mat)
					moved = true
			elif authority:
				var oid := int(ws.obj_tiles.get(neighbor(key(unkey(k).x, unkey(k).y, ol), md), -1))
				if oid >= 0 and _deposit(ws, oid, mat):
					items.pop_front()
					if not changed.has(oid):
						changed.append(oid)
					moved = true
			if moved:
				if t.t == "splitter":
					t.rr = (([int(t.d), left_of(int(t.d)), right_of(int(t.d))].find(md)) + 1) % 3
				break
	if authority:
		# Kisten und Lager leeren sich auf Bänder, die von ihnen wegführen
		for oid in ws.obj_out:
			var o: Dictionary = ws.objects.get(oid, {})
			if o.is_empty():
				continue
			if o.type == "lehmhaufen":
				# Ton als Klumpen auf wegführende Bänder legen (der Tonschöpfer wirft seit 0.9.12 in Formen und Trichter [V])
				for ok in ws.obj_out[oid]:
					if int(o.clay) < Cfg.CLAY_LUMP_G:
						break
					if ws.belts.has(ok) and has_room(ws, ok):
						_push(ws, ok, Cfg.MAT_CLAY)
						o.clay = int(o.clay) - Cfg.CLAY_LUMP_G
						if not changed.has(oid):
							changed.append(oid)
				continue
			if o.type in GoldSim.SIEVES:
				# Goldsplitter aus der Schale einzeln auf wegführende Bänder (0.9.47) [V v5 1:47:41]
				for ok in ws.obj_out[oid]:
					if int(o.pan) <= 0:
						break
					if ws.belts.has(ok) and has_room(ws, ok):
						_push(ws, ok, Cfg.MAT_GOLDCHIP)
						o.pan = int(o.pan) - 1
						if not changed.has(oid):
							changed.append(oid)
				continue
			if o.type in ["polierstein", "schreiberbank"]:
				# fertige Ziegel auf wegführende Bänder (0.9.40, [A])
				for ok in ws.obj_out[oid]:
					var ready := int(o.pol) if o.type == "polierstein" else (o.out as Array).size()
					if ready <= 0:
						break
					if ws.belts.has(ok) and has_room(ws, ok):
						if o.type == "polierstein":
							_push(ws, ok, Cfg.MAT_POLISHED)
							o.pol = int(o.pol) - 1
						else:
							_push(ws, ok, (o.out as Array).pop_back())
						if not changed.has(oid):
							changed.append(oid)
				continue
			var bricks: Array = o.get("out", o.get("bricks", []))
			for ok in ws.obj_out[oid]:
				if bricks.is_empty():
					break
				if ws.belts.has(ok) and has_room(ws, ok):
					_push(ws, ok, bricks.pop_back())
					if not changed.has(oid):
						changed.append(oid)
	return changed

## Fassung eines bestimmten Speichers: der Ziegelspeicher hängt an seiner Upgrade-Stufe (0.9.31).
static func cap_of(type: String, o: Dictionary) -> int:
	if type == "lager" or type == "crate":
		return int(MachineSim.level_value_of(type, o, "cap"))
	if type == "ziegeltribok":
		return MachineSim.tribok_cap(o)
	if type == "taubenschlag":
		return MachineSim.tauben_cap(o)
	return capacity(type)

static func capacity(type: String) -> int:
	match type:
		"crate": return Cfg.CRATE_CAP
		"lager": return Cfg.LAGER_CAP
		"ziegeltribok": return Cfg.TRIBOK_CAP
		"taubenschlag": return Cfg.TAUBEN_CAP
	return 0

static func _deposit(ws: WorldState, oid: int, mat: int) -> bool:
	var o: Dictionary = ws.objects[oid]
	if mat == Cfg.MAT_GOLDCHIP:
		# Goldsplitter füllen nur die Goldtruhe [V v5 1:47:41]
		if o.type != "goldtruhe" or int(o.gold) >= Cfg.TRUHE_CAP:
			return false
		o.gold = int(o.gold) + 1
		return true
	if o.type == "nilkai":
		# Bänder liefern Waren für die angenommene Händlerkarte
		var key := "clay" if mat == Cfg.MAT_CLAY else "m%d" % mat
		var amount := Cfg.CLAY_LUMP_G if mat == Cfg.MAT_CLAY else 1
		if ws.trader_missing().get(key, 0) < amount and not (key == "clay" and ws.trader_missing().has("clay")):
			return false
		ws.trader_deliver(key, amount)
		ws.trader_dirty = true
		return true
	if mat == Cfg.MAT_CLAY:
		# Tonklumpen gehen nur in Lehmhaufen, Tontrichter und Siebe (Kartentext Waschpfanne „Bänder können Ton bringen“, 0.9.47 [A])
		if o.type in GoldSim.SIEVES:
			if int(o.ton) + Cfg.CLAY_LUMP_G > GoldSim.ton_cap(o):
				return false
			GoldSim.pour(o, Cfg.CLAY_LUMP_G)
			return true
		var cap := MachineSim.clay_cap_g(str(o.type), o)
		if cap == 0 or int(o.clay) + Cfg.CLAY_LUMP_G > cap:
			return false
		o.clay = int(o.clay) + Cfg.CLAY_LUMP_G
		return true
	if o.type in ["lehmhaufen", "hopper", "tonkatapult"]:
		return false
	# Handstationen (0.9.40, [A]): Lehmziegel vom Band auf den Stein bzw. in die leere Schreiberbank
	if o.type == "polierstein":
		if mat != Cfg.MAT_PLAIN or int(o.mud) >= int(WorldState.polish_caps(o)[0]):
			return false
		o.mud = int(o.mud) + 1
		return true
	if o.type == "schreiberbank":
		if not WorldState.carve_accepts(o, mat):
			return false
		(o.inp as Array).append(mat)
		return true
	if MachineSim.MACHINES.has(o.type):
		return MachineSim.put(o, mat)
	var cap := cap_of(str(o.type), o)
	if cap == 0 or (o.bricks as Array).size() >= cap:
		return false
	(o.bricks as Array).append(mat)
	return true

## Ziegel von Hand auf ein Band legen.
static func put(ws: WorldState, k: int, mat: int) -> bool:
	if not ws.belts.has(k) or ws.belts[k].t == "rollsteig" or not has_room(ws, k):
		return false
	_push(ws, k, mat)
	return true

## Was vorne auf einem Feld liegt (-1 wenn leer), ohne es wegzunehmen.
static func peek(ws: WorldState, k: int) -> int:
	var items: Array = ws.belt_items.get(k, [])
	return -1 if items.is_empty() else int(items[0][1])

## Vordersten Ziegel von einem Feld nehmen (-1 wenn leer).
static func take(ws: WorldState, k: int) -> int:
	var items: Array = ws.belt_items.get(k, [])
	if items.is_empty():
		return -1
	return int(items.pop_front()[1])

static func item_count(ws: WorldState) -> int:
	var n := 0
	for items in ws.belt_items.values():
		n += (items as Array).size()
	return n

# --- Netzwerk ---------------------------------------------------------------------
static func pack_items(ws: WorldState) -> Array:
	var ks := PackedInt32Array()
	var ps := PackedFloat32Array()
	var ms := PackedByteArray()
	for k in ws.belt_items:
		for it in ws.belt_items[k]:
			ks.append(k)
			ps.append(float(it[0]))
			ms.append(int(it[1]))
	return [ks, ps, ms]

static func unpack_items(ws: WorldState, data: Array) -> void:
	for k in ws.belt_items:
		(ws.belt_items[k] as Array).clear()
	var ks: PackedInt32Array = data[0]
	var ps: PackedFloat32Array = data[1]
	var ms: PackedByteArray = data[2]
	for n in ks.size():
		if ws.belt_items.has(ks[n]):
			(ws.belt_items[ks[n]] as Array).append([ps[n], int(ms[n])])
