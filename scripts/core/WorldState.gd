class_name WorldState
extends RefCounted
## Vollständiger, serialisierbarer Spielzustand (ohne Nodes).
## Der Server ist die einzige Instanz, die Spielregeln anwendet;
## Clients übernehmen nur die vom Server gesendeten Ergebnisse.

const MOLD_EMPTY := 0
const MOLD_DRYING := 1
const MOLD_READY := 2

var world_name := "Neue Welt"
var layout: PyramidLayout
var placed := PackedByteArray()        # Material pro Zelle (0 = leer)
var placed_count := 0
var layer_counts := PackedInt32Array()
var coins := 0
var play_time := 0.0
var next_id := 1
var objects := {}      # int -> Dictionary
var players := {}      # Spielername -> Dictionary (Inventar, Training)
var loose := {}        # int -> {mat, pos, rot}
var plans_bought := {} # plan_id -> Anzahl

func _init(layer_count: int = Cfg.LAYERS_CLASSIC) -> void:
	layout = PyramidLayout.new(layer_count)
	placed.resize(layout.total)
	placed.fill(0)
	layer_counts.resize(layout.layers)
	layer_counts.fill(0)

func new_id() -> int:
	next_id += 1
	return next_id - 1

# --- Neues Spiel ---------------------------------------------------------
func setup_new_world(name: String) -> void:
	world_name = name
	coins = 0
	# Startausstattung: Lehmformen am Nilufer und eine Trainingsbank.
	for i in 4:
		add_object("mold", Vector3(-6.0 + i * 3.0, 0.0, -50.0), 0.0, true)
	add_object("crate", Vector3(8.0, 0.0, -46.0), 0.0, true)
	add_object("training", Vector3(-12.0, 0.0, -44.0), 0.0, true)

func add_object(type: String, pos: Vector3, rot: float, starter := false) -> int:
	var id := new_id()
	var o := {"type": type, "pos": pos, "rot": rot, "t": play_time, "starter": starter}
	match type:
		"mold":
			o["clay"] = 0
			o["state"] = MOLD_EMPTY
			o["t_left"] = 0.0
		"crate":
			o["bricks"] = []
		"hopper":
			o["clay"] = 0
	objects[id] = o
	return id

# --- Spieler ---------------------------------------------------------------
func ensure_player(pname: String) -> Dictionary:
	if not players.has(pname):
		players[pname] = {"bowl": 0, "stack": [], "strength": 0, "speed": 0, "placed": 0,
			"pos": Vector3(randf_range(-4, 4), 1.0, -40.0)}
	return players[pname]

func stack_cap(pname: String) -> int:
	return Cfg.stack_capacity(int(ensure_player(pname).strength))

# --- Pyramide --------------------------------------------------------------
func can_place(id: int) -> bool:
	if id < 0 or id >= layout.total:
		return false
	if placed[id] != 0:
		return false
	return layout.is_supported(placed, id)

## Setzt den Ziegel und gibt die Münzbelohnung zurück.
func apply_place(id: int, mat: int) -> int:
	placed[id] = mat
	placed_count += 1
	var l := layout.decode(id).x
	layer_counts[l] += 1
	var reward := layout.layer_value(l) * int(Cfg.MAT_COIN_MULT.get(mat, 1))
	coins += reward
	return reward

func layer_complete(l: int) -> bool:
	return layer_counts[l] >= layout.layer_size(l)

func current_layer() -> int:
	for l in layout.layers:
		if not layer_complete(l):
			return l
	return layout.layers

func is_finished() -> bool:
	return placed_count >= layout.total

# --- Formen ------------------------------------------------------------------
func mold_dry_rate(mold_id: int) -> float:
	var m: Dictionary = objects[mold_id]
	var rate := 1.0
	for oid in objects:
		var o: Dictionary = objects[oid]
		if o.type != "fan":
			continue
		var to: Vector3 = m.pos - o.pos
		to.y = 0
		if to.length() > Cfg.FAN_RANGE:
			continue
		var fwd := Vector3(sin(o.rot), 0, cos(o.rot))
		if to.length() < 0.5 or fwd.dot(to.normalized()) > 0.5:
			rate += Cfg.FAN_DRY_BONUS
	return rate

## Gibt die IDs der Objekte zurück, deren Zustand sich geändert hat.
func tick(dt: float) -> Array:
	play_time += dt
	var changed := []
	for oid in objects:
		var o: Dictionary = objects[oid]
		if o.type == "mold" and o.state == MOLD_DRYING:
			o.t_left = float(o.t_left) - dt * mold_dry_rate(oid)
			if o.t_left <= 0.0:
				o.t_left = 0.0
				o.state = MOLD_READY
				changed.append(oid)
		elif o.type == "hopper" and int(o.clay) > 0:
			var budget := int(Cfg.HOPPER_FEED_G_PER_S * dt + 0.5)
			for mid in objects:
				if budget <= 0 or int(o.clay) <= 0:
					break
				var m: Dictionary = objects[mid]
				if m.type != "mold" or m.state != MOLD_EMPTY:
					continue
				if (m.pos as Vector3).distance_to(o.pos) > Cfg.HOPPER_RANGE:
					continue
				var amount: int = mini(mini(budget, int(o.clay)), Cfg.MOLD_CLAY_G - int(m.clay))
				if amount <= 0:
					continue
				m.clay = int(m.clay) + amount
				o.clay = int(o.clay) - amount
				budget -= amount
				if int(m.clay) >= Cfg.MOLD_CLAY_G:
					start_drying(mid)
				if not changed.has(mid):
					changed.append(mid)
				if not changed.has(oid):
					changed.append(oid)
	return changed

func start_drying(mold_id: int) -> void:
	var m: Dictionary = objects[mold_id]
	m.clay = Cfg.MOLD_CLAY_G
	m.state = MOLD_DRYING
	m.t_left = Cfg.DRY_TIME

# --- Serialisierung ----------------------------------------------------------
static func _v3(v: Vector3) -> Array:
	return [snappedf(v.x, 0.001), snappedf(v.y, 0.001), snappedf(v.z, 0.001)]

static func _to_v3(a) -> Vector3:
	if a is Vector3:
		return a
	return Vector3(float(a[0]), float(a[1]), float(a[2]))

func to_dict() -> Dictionary:
	var objs := {}
	for oid in objects:
		var o: Dictionary = objects[oid].duplicate(true)
		o.pos = _v3(o.pos)
		objs[str(oid)] = o
	var pls := {}
	for pn in players:
		var p: Dictionary = players[pn].duplicate(true)
		p.pos = _v3(p.pos)
		pls[pn] = p
	var ls := {}
	for lid in loose:
		var b: Dictionary = loose[lid]
		ls[str(lid)] = {"mat": b.mat, "pos": _v3(b.pos), "rot": _v3(b.rot)}
	return {
		"save_version": Cfg.SAVE_VERSION,
		"game_version": Cfg.GAME_VERSION,
		"world_name": world_name,
		"layers": layout.layers,
		"placed": Marshalls.raw_to_base64(placed.compress(FileAccess.COMPRESSION_DEFLATE)),
		"placed_size": placed.size(),
		"coins": coins,
		"play_time": play_time,
		"next_id": next_id,
		"objects": objs,
		"players": pls,
		"loose": ls,
		"plans_bought": plans_bought.duplicate(),
	}

static func from_dict(d: Dictionary) -> WorldState:
	var ws := WorldState.new(int(d.get("layers", Cfg.LAYERS_CLASSIC)))
	ws.world_name = str(d.get("world_name", "Welt"))
	var raw := Marshalls.base64_to_raw(str(d.placed)).decompress(int(d.placed_size), FileAccess.COMPRESSION_DEFLATE)
	if raw.size() == ws.layout.total:
		ws.placed = raw
	ws.placed_count = 0
	ws.layer_counts.fill(0)
	for i in ws.placed.size():
		if ws.placed[i] != 0:
			ws.placed_count += 1
			ws.layer_counts[ws.layout.decode(i).x] += 1
	ws.coins = int(d.get("coins", 0))
	ws.play_time = float(d.get("play_time", 0.0))
	ws.next_id = int(d.get("next_id", 1))
	for k in d.get("objects", {}):
		var o: Dictionary = d.objects[k].duplicate(true)
		o.pos = _to_v3(o.pos)
		for key in ["clay", "state"]:
			if o.has(key):
				o[key] = int(o[key])
		if o.has("bricks"):
			var arr := []
			for b in o.bricks:
				arr.append(int(b))
			o.bricks = arr
		ws.objects[int(k)] = o
	for pn in d.get("players", {}):
		var p: Dictionary = d.players[pn].duplicate(true)
		p.pos = _to_v3(p.pos)
		for key in ["bowl", "strength", "speed", "placed"]:
			p[key] = int(p.get(key, 0))
		var st := []
		for b in p.get("stack", []):
			st.append(int(b))
		p.stack = st
		ws.players[pn] = p
	for k in d.get("loose", {}):
		var b: Dictionary = d.loose[k]
		ws.loose[int(k)] = {"mat": int(b.mat), "pos": _to_v3(b.pos), "rot": _to_v3(b.rot)}
	for k in d.get("plans_bought", {}):
		ws.plans_bought[k] = int(d.plans_bought[k])
	return ws

## Prüfsumme für Synchronisations-Tests.
func state_hash() -> int:
	var h := hash(placed)
	h = hash([h, coins, placed_count, objects.size(), loose.size()])
	return h
