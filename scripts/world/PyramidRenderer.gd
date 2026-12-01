class_name PyramidRenderer
extends Node3D
## Darstellung und Kollision der Pyramide.
## - Ein MultiMesh pro Ebene (GPU-Instancing, 23.426 Instanzen gesamt).
## - Unplatzierte Zellen werden mit Skalierung 0 ausgeblendet.
## - Kollision: einzelne Box-Shapes für Ebenen im Bau, eine einzige Box für fertige Ebenen.
##   Platzierte Ziegel werden nie physikalisch simuliert.

var layout: PyramidLayout
var _mm: Array[MultiMesh] = []
var _bodies: Array[StaticBody3D] = []
var _shapes: Array[Dictionary] = []   # pro Ebene: cell_id -> CollisionShape3D
var _layer_done: Array[bool] = []
var _brick_shape: BoxShape3D
var ghost: MeshInstance3D

func setup(p_layout: PyramidLayout, placed: PackedByteArray, layer_counts: PackedInt32Array) -> void:
	layout = p_layout
	for c in get_children():
		c.queue_free()
	_mm.clear(); _bodies.clear(); _shapes.clear(); _layer_done.clear()
	_brick_shape = BoxShape3D.new()
	_brick_shape.size = Vector3.ONE * Cfg.BRICK
	var mesh := BoxMesh.new()
	mesh.size = Vector3.ONE * Cfg.BRICK * 0.995
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.roughness = 0.95
	var nt := NoiseTexture2D.new()
	var n := FastNoiseLite.new()
	n.frequency = 0.08
	nt.noise = n
	nt.width = 64
	nt.height = 64
	var grad := Gradient.new()
	grad.set_color(0, Color(0.8, 0.8, 0.8))
	grad.set_color(1, Color(1, 1, 1))
	nt.color_ramp = grad
	m.albedo_texture = nt
	mesh.material = m
	for l in layout.layers:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = mesh
		mm.instance_count = layout.layer_size(l)
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.name = "Layer%d" % l
		add_child(mmi)
		_mm.append(mm)
		var body := StaticBody3D.new()
		body.collision_layer = WorldBuilder.L_PYRAMID | WorldBuilder.L_WORLD
		body.collision_mask = 0
		body.set_meta("kind", "pyramid")
		add_child(body)
		_bodies.append(body)
		_shapes.append({})
		_layer_done.append(false)
		var s := layout.side(l)
		var base_id := layout.offsets[l]
		for z in s:
			for x in s:
				var id := base_id + z * s + x
				var mat := placed[id]
				_write_instance(l, id - base_id, layout.cell_center(l, x, z), mat, id)
		_rebuild_layer_collision(l, placed, layer_counts[l] >= layout.layer_size(l))
	ghost = MeshInstance3D.new()
	var gm := BoxMesh.new()
	gm.size = Vector3.ONE * Cfg.BRICK * 1.01
	ghost.mesh = gm
	var gmat := StandardMaterial3D.new()
	gmat.albedo_color = Color(0.4, 1.0, 0.5, 0.35)
	gmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	gmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ghost.material_override = gmat
	ghost.visible = false
	add_child(ghost)

func _write_instance(l: int, idx: int, center: Vector3, mat: int, id: int) -> void:
	var mm := _mm[l]
	if mat == 0:
		mm.set_instance_transform(idx, Transform3D(Basis().scaled(Vector3.ZERO), center))
	else:
		mm.set_instance_transform(idx, Transform3D(Basis(), center))
		var c: Color = Cfg.MAT_COLORS.get(mat, Color.WHITE)
		var v := 0.92 + 0.08 * float(hash(id) % 100) / 100.0
		mm.set_instance_color(idx, Color(c.r * v, c.g * v, c.b * v))

func set_cell(id: int, mat: int, layer_complete: bool, placed: PackedByteArray) -> void:
	var c := layout.decode(id)
	_write_instance(c.x, id - layout.offsets[c.x], layout.cell_center(c.x, c.y, c.z), mat, id)
	if layer_complete != _layer_done[c.x]:
		_rebuild_layer_collision(c.x, placed, layer_complete)
	elif not layer_complete:
		if mat != 0:
			_add_shape(c.x, id)
		elif _shapes[c.x].has(id):
			_shapes[c.x][id].queue_free()
			_shapes[c.x].erase(id)

func _add_shape(l: int, id: int) -> void:
	if _shapes[l].has(id):
		return
	var cs := CollisionShape3D.new()
	cs.shape = _brick_shape
	cs.position = layout.id_center(id)
	_bodies[l].add_child(cs)
	_shapes[l][id] = cs

func _rebuild_layer_collision(l: int, placed: PackedByteArray, complete: bool) -> void:
	for c in _bodies[l].get_children():
		c.queue_free()
	_shapes[l] = {}
	_layer_done[l] = complete
	if complete:
		var cs := CollisionShape3D.new()
		var b := BoxShape3D.new()
		var s := layout.side(l) * Cfg.BRICK
		b.size = Vector3(s, Cfg.BRICK, s)
		cs.shape = b
		cs.position = layout.center + Vector3(0, l * Cfg.BRICK + Cfg.BRICK * 0.5, 0)
		_bodies[l].add_child(cs)
		return
	var start := layout.offsets[l]
	for i in layout.layer_size(l):
		if placed[start + i] != 0:
			_add_shape(l, start + i)

func show_ghost(id: int, ok: bool) -> void:
	if id < 0:
		ghost.visible = false
		return
	ghost.visible = true
	ghost.global_position = layout.id_center(id)
	(ghost.material_override as StandardMaterial3D).albedo_color = Color(0.4, 1.0, 0.5, 0.35) if ok else Color(1.0, 0.35, 0.3, 0.3)
