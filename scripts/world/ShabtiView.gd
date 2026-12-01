class_name ShabtiView
extends StaticBody3D
## Sichtbare Shabti-Figur: kleine Mumienfigur mit Kopftuch, Farbe nach Material (Ton/Faience/Lapis).
## Positionen kommen 5×/s vom Server und werden geglättet.

var sid := 0
var data := {}
var _label: Label3D
var _load_root: Node3D
var _fig: Node3D
var _bob := 0.0

static func figure(color: Color, scale := 1.0) -> Node3D:
	var root := Node3D.new()
	var body := MeshInstance3D.new()
	var cap := CapsuleMesh.new()
	cap.radius = 0.28 * scale
	cap.height = 1.15 * scale
	body.mesh = cap
	body.material_override = WorldBuilder.mat(color)
	body.position.y = 0.58 * scale
	root.add_child(body)
	var head := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.22 * scale
	sm.height = 0.44 * scale
	head.mesh = sm
	head.material_override = WorldBuilder.mat(Color(0.86, 0.66, 0.42))
	head.position.y = 1.28 * scale
	root.add_child(head)
	# Nemes-Kopftuch blau-gold [V]
	var nemes := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.52, 0.42, 0.34) * scale
	nemes.mesh = bm
	nemes.material_override = WorldBuilder.mat(Color(0.18, 0.28, 0.72))
	nemes.position = Vector3(0, 1.22, -0.08) * scale
	root.add_child(nemes)
	var band := MeshInstance3D.new()
	var bb := BoxMesh.new()
	bb.size = Vector3(0.54, 0.07, 0.36) * scale
	band.mesh = bb
	band.material_override = WorldBuilder.mat(Color(0.95, 0.76, 0.25))
	band.position = Vector3(0, 1.34, -0.07) * scale
	root.add_child(band)
	return root

func setup(p_sid: int, d: Dictionary) -> void:
	sid = p_sid
	collision_layer = WorldBuilder.L_INTERACT
	collision_mask = 0
	set_meta("kind", "shabti")
	set_meta("sid", sid)
	_fig = figure(Cfg.SHABTI_TIER_COLORS[int(d.tier)])
	add_child(_fig)
	var cs := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.4
	shape.height = 1.5
	cs.shape = shape
	cs.position.y = 0.75
	add_child(cs)
	_label = Label3D.new()
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.font_size = 48
	_label.pixel_size = 0.006
	_label.outline_size = 10
	_label.position.y = 1.9
	_label.no_depth_test = false
	add_child(_label)
	_load_root = Node3D.new()
	_load_root.position = Vector3(0, 1.0, 0.35)
	add_child(_load_root)
	position = d.pos
	set_meta("target_pos", d.pos)
	apply(d)

func apply(d: Dictionary) -> void:
	data = d.duplicate(true)
	var carried := str(d.carried_by) != ""
	visible = not carried
	collision_layer = 0 if carried else WorldBuilder.L_INTERACT
	if not carried and position.distance_to(d.pos) > 6.0:
		position = d.pos
	set_meta("target_pos", d.pos)
	var txt := str(d.name)
	if bool(d.get("strike", false)):
		txt += "\nSTREIK"
		_label.modulate = Color(1, 0.4, 0.3)
	elif int(d.job) < 0:
		txt += "\n?"
		_label.modulate = Color(1, 0.9, 0.5)
	else:
		_label.modulate = Color(1, 1, 1)
	_label.text = txt
	for c in _load_root.get_children():
		c.queue_free()
	var load: Array = d.get("load", [])
	for i in mini(load.size(), 4):
		var b := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.36, 0.2, 0.3)
		b.mesh = bm
		b.material_override = WorldBuilder.brick_material(int(load[i]))
		b.position.y = i * 0.21
		_load_root.add_child(b)
	if int(d.get("clay", 0)) > 0:
		var c := MeshInstance3D.new()
		var cm := SphereMesh.new()
		cm.radius = 0.22
		cm.height = 0.3
		c.mesh = cm
		c.material_override = WorldBuilder.mat(Color(0.40, 0.28, 0.18))
		_load_root.add_child(c)

func _process(delta: float) -> void:
	var tgt: Vector3 = get_meta("target_pos", position)
	var d := tgt - position
	if d.length() > 0.02:
		var flat := Vector3(d.x, 0, d.z)
		if flat.length() > 0.05:
			rotation.y = lerp_angle(rotation.y, atan2(flat.x, flat.z), minf(1.0, delta * 8.0))
			_bob += delta * 12.0
		position = position.lerp(tgt, minf(1.0, delta * 6.0))
	if _fig:
		_fig.position.y = absf(sin(_bob)) * 0.08 if d.length() > 0.1 else 0.0
