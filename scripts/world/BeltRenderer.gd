class_name BeltRenderer
extends Node3D
## Darstellung der Förderbänder: ein kleiner Knoten pro Feld (Holzbohlen, blaue Seitenleiste, Pfeil) und
## alle fahrenden Ziegel als ein MultiMesh (GPU-Instancing), jedes Bild aus WorldState.belt_items neu gesetzt.

const ITEM := 1.0                        # Kantenlänge der Ziegel auf dem Band [A]
const PLANK := Color(0.62, 0.45, 0.27)
const RAIL := Color(0.40, 0.27, 0.15)
const STRIPE := Color(0.16, 0.30, 0.70)
const RED := Color(0.72, 0.22, 0.14)

var world: World
var tiles := {}            # key -> Node3D
var _mm: MultiMesh
var _ghosts: Array[MeshInstance3D] = []
static var _arrow_mesh: PrismMesh

func setup(p_world: World) -> void:
	world = p_world
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_colors = true
	var bm := BoxMesh.new()
	bm.size = Vector3(ITEM, ITEM * 0.62, ITEM * 0.8)
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.roughness = 0.9
	WorldBuilder.apply_brick_look(m)
	bm.material = m
	_mm.mesh = bm
	_mm.instance_count = 0
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = _mm
	add_child(mmi)
	rebuild()

func rebuild() -> void:
	for n in tiles.values():
		n.queue_free()
	tiles.clear()
	for k in world.state.belts:
		add_tile(k)

func add_tile(k: int) -> void:
	if tiles.has(k):
		tiles[k].queue_free()
	var t: Dictionary = world.state.belts[k]
	var n := build_tile(t, k)
	n.position = BeltSim.tile_center(world.state, k)
	n.rotation.y = dir_yaw(int(t.d))
	add_child(n)
	tiles[k] = n

func remove_tile(k: int) -> void:
	if tiles.has(k):
		tiles[k].queue_free()
		tiles.erase(k)

func refresh_tile(k: int) -> void:
	if world.state.belts.has(k):
		add_tile(k)

## Drehung, sodass lokales +Z in Richtung d zeigt.
static func dir_yaw(d: int) -> float:
	var v: Vector2i = BeltSim.DIRS[d]
	return atan2(float(v.x), float(v.y))

static func _box(parent: Node3D, size: Vector3, pos: Vector3, c: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = WorldBuilder.mat(c)
	mi.position = pos
	parent.add_child(mi)
	return mi

static func _arrow(parent: Node3D, pos: Vector3, yaw: float, c: Color, s := 0.7) -> void:
	if _arrow_mesh == null:
		_arrow_mesh = PrismMesh.new()
		_arrow_mesh.size = Vector3(1.0, 1.0, 0.06)
	var mi := MeshInstance3D.new()
	mi.mesh = _arrow_mesh
	mi.material_override = WorldBuilder.mat(c)
	mi.scale = Vector3(s, s, 1)
	var pivot := Node3D.new()
	pivot.rotation.y = yaw
	pivot.position = pos
	parent.add_child(pivot)
	mi.rotation = Vector3(PI * 0.5, 0, 0)   # flach liegend, Spitze zeigt in lokales +Z
	pivot.add_child(mi)

## Baut die Geometrie eines Felds (lokal: +Z = Laufrichtung, Ursprung = Oberfläche der Feldmitte).
static func build_tile(t: Dictionary, k: int) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.collision_layer = WorldBuilder.L_WORLD | WorldBuilder.L_INTERACT
	body.collision_mask = 0
	body.set_meta("kind", "belt")
	body.set_meta("bkey", k)
	var W := Cfg.BRICK
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	cs.shape = shape
	body.add_child(cs)
	match str(t.t):
		"schilfband", "rollsteig":
			var roll: bool = t.t == "rollsteig"
			_box(body, Vector3(W * 0.86, 0.12, W * 0.98), Vector3(0, 0.22, 0), Color(0.80, 0.72, 0.50) if roll else PLANK)
			for x in [-1, 1]:
				_box(body, Vector3(0.14, 0.3, W), Vector3(x * W * 0.45, 0.15, 0), RAIL)
				_box(body, Vector3(0.05, 0.08, W), Vector3(x * W * 0.53, 0.2, 0), STRIPE)
			for z in [-0.35, 0.35]:
				_box(body, Vector3(0.12, 0.2, 0.12), Vector3(-W * 0.42, 0.1, z * W), RAIL)
				_box(body, Vector3(0.12, 0.2, 0.12), Vector3(W * 0.42, 0.1, z * W), RAIL)
			_arrow(body, Vector3(0, 0.3, 0), 0.0, Color(0.95, 0.82, 0.3) if roll else STRIPE.lightened(0.3), 0.8)
			shape.size = Vector3(W * 0.95, 0.3, W)
			cs.position = Vector3(0, 0.15, 0)
		"rampe":
			var up := bool(t.get("u", true))
			var plank := Node3D.new()
			plank.rotation.x = -PI * 0.25 if up else PI * 0.25
			plank.position = Vector3(0, W * 0.5, 0)
			body.add_child(plank)
			_box(plank, Vector3(W * 0.86, 0.14, W * 1.414), Vector3(0, 0.1, 0), PLANK)
			for x in [-1, 1]:
				_box(plank, Vector3(0.14, 0.32, W * 1.414), Vector3(x * W * 0.45, 0.12, 0), RAIL)
				_box(plank, Vector3(0.05, 0.08, W * 1.414), Vector3(x * W * 0.53, 0.18, 0), STRIPE)
			for z in [-0.4, 0.4]:
				var h: float = W * (0.5 + (z if up else -z))
				_box(body, Vector3(0.14, h, 0.14), Vector3(-W * 0.42, h * 0.5, z * W), RAIL)
				_box(body, Vector3(0.14, h, 0.14), Vector3(W * 0.42, h * 0.5, z * W), RAIL)
			cs.position = Vector3(0, W * 0.5, 0)
			cs.rotation.x = plank.rotation.x
			shape.size = Vector3(W * 0.95, 0.3, W * 1.414)
		_:
			# Splitter / Merger / Sortierer: Holzkasten mit roten Pfeilen [V]
			_box(body, Vector3(W * 0.9, 0.9, W * 0.9), Vector3(0, 0.45, 0), Color(0.55, 0.38, 0.22))
			_box(body, Vector3(W * 0.7, 0.06, W * 0.7), Vector3(0, 0.93, 0), Color(0.82, 0.70, 0.50))
			var outs := []
			match str(t.t):
				"splitter": outs = [0.0, PI * 0.5, -PI * 0.5]
				"merger": outs = [0.0]
				"sortierer": outs = [0.0, PI * 0.5, -PI * 0.5]
			for a in outs:
				var off := Vector3(sin(a), 0, cos(a)) * W * 0.25
				_arrow(body, off + Vector3(0, 0.98, 0), a, RED, 0.55)
			if t.t == "merger":
				for a in [PI * 0.5, -PI * 0.5, PI]:
					var off2 := Vector3(sin(a), 0, cos(a)) * W * 0.3
					_arrow(body, off2 + Vector3(0, 0.98, 0), a + PI, RED.darkened(0.3), 0.4)
			if t.t == "sortierer":
				var l := Label3D.new()
				l.text = "SORT"
				l.font_size = 64
				l.pixel_size = 0.006
				l.outline_size = 8
				l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
				l.position = Vector3(0, 1.5, 0)
				body.add_child(l)
			shape.size = Vector3(W * 0.9, 0.95, W * 0.9)
			cs.position = Vector3(0, 0.47, 0)
	return body

## Position eines Ziegels auf einem Feld (p = 0 hinten … 1 vorne).
func item_pos(k: int, t: Dictionary, p: float) -> Vector3:
	var c := BeltSim.tile_center(world.state, k)
	var dv: Vector2i = BeltSim.DIRS[int(t.d)]
	var lvl := BeltSim.unkey(k).z
	var y0 := float(BeltSim.in_level(t, lvl) - lvl) * Cfg.BRICK
	var y1 := float(BeltSim.out_level(t, lvl) - lvl) * Cfg.BRICK
	var off := (p - 0.5) * Cfg.BRICK
	var h := 0.3 + ITEM * 0.31
	if t.t in ["splitter", "merger", "sortierer"]:
		h = 0.95 + ITEM * 0.31
	return c + Vector3(dv.x * off, lerpf(y0, y1, p) + h, dv.y * off)

func _process(_delta: float) -> void:
	if world == null or world.state == null:
		return
	var ws := world.state
	var n := BeltSim.item_count(ws)
	if _mm.instance_count != n:
		_mm.instance_count = n
	var idx := 0
	for k in ws.belt_items:
		var t: Dictionary = ws.belts.get(k, {})
		if t.is_empty():
			continue
		for it in ws.belt_items[k]:
			if idx >= n:
				break
			var tr := Transform3D(Basis(Vector3.UP, dir_yaw(int(t.d))), item_pos(k, t, clampf(float(it[0]), 0.0, 1.0)))
			if int(it[1]) == Cfg.MAT_GOLDCHIP:
				tr.basis = tr.basis.scaled(Vector3(0.35, 0.35, 0.35))   # Splitter: kleines Goldstück statt Ziegel [A]
			_mm.set_instance_transform(idx, tr)
			_mm.set_instance_color(idx, Cfg.mat_color(int(it[1])))
			idx += 1

var _ghost_arrow: Node3D

## Vorschau beim Verlegen: halbtransparente Felder und ein Pfeil in Laufrichtung.
func show_ghosts(keys: Array, ok: bool, d := 0) -> void:
	if _ghost_arrow == null:
		_ghost_arrow = Node3D.new()
		add_child(_ghost_arrow)
		_arrow(_ghost_arrow, Vector3.ZERO, 0.0, Color(1, 0.9, 0.3), 1.2)
	_ghost_arrow.visible = keys.size() > 0
	if keys.size() > 0:
		_ghost_arrow.global_position = BeltSim.tile_center(world.state, keys[-1]) + Vector3(0, 0.45, 0)
		_ghost_arrow.rotation.y = dir_yaw(d)
	while _ghosts.size() < keys.size():
		var g := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(Cfg.BRICK * 0.9, 0.35, Cfg.BRICK * 0.9)
		g.mesh = bm
		var m := StandardMaterial3D.new()
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		g.material_override = m
		add_child(g)
		_ghosts.append(g)
	for i in _ghosts.size():
		var g := _ghosts[i]
		g.visible = i < keys.size()
		if g.visible:
			g.global_position = BeltSim.tile_center(world.state, keys[i]) + Vector3(0, 0.2, 0)
			(g.material_override as StandardMaterial3D).albedo_color = Color(0.4, 0.8, 1.0, 0.35) if ok else Color(1, 0.35, 0.3, 0.35)
