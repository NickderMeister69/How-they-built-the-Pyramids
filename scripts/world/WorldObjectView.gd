class_name WorldObjectView
extends StaticBody3D
## Sichtbare Darstellung eines platzierbaren Objekts (Lehmform, Ventilator, Trichter, Kiste, Trainingsbank).
## Die Logik liegt in WorldState; diese Klasse zeigt nur den Zustand an.

var oid := 0
var type := ""
var data := {}
var _label: Label3D
var _fill: MeshInstance3D
var _fill_mat: StandardMaterial3D
var _blade: Node3D
var _stack_root: Node3D

const WOOD := Color(0.55, 0.38, 0.22)

func setup(p_oid: int, d: Dictionary) -> void:
	oid = p_oid
	type = d.type
	collision_layer = WorldBuilder.L_WORLD | WorldBuilder.L_INTERACT
	collision_mask = 0
	set_meta("kind", "object")
	set_meta("oid", oid)
	match type:
		"mold": _build_mold()
		"fan": _build_fan()
		"hopper": _build_hopper()
		"crate": _build_crate()
		"training": _build_training()
	_label = Label3D.new()
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.font_size = 40
	_label.outline_size = 10
	_label.pixel_size = 0.004
	_label.position.y = 1.6 if type != "mold" else 0.9
	_label.no_depth_test = false
	add_child(_label)
	apply(d)

func _part(size: Vector3, pos: Vector3, color: Color, parent: Node3D = self) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = WorldBuilder.mat(color)
	mi.position = pos
	parent.add_child(mi)
	return mi

func _collider(size: Vector3, pos: Vector3) -> void:
	var cs := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = size
	cs.shape = b
	cs.position = pos
	add_child(cs)

func _build_mold() -> void:
	var w := 1.5
	_part(Vector3(w, 0.08, w), Vector3(0, 0.04, 0), WOOD.darkened(0.2))
	for s in [-1, 1]:
		_part(Vector3(w, 0.35, 0.1), Vector3(0, 0.2, s * (w * 0.5 - 0.05)), WOOD)
		_part(Vector3(0.1, 0.35, w), Vector3(s * (w * 0.5 - 0.05), 0.2, 0), WOOD)
	_fill = _part(Vector3(w - 0.2, 0.3, w - 0.2), Vector3(0, 0.08, 0), Color(0.4, 0.28, 0.18))
	_fill_mat = _fill.material_override
	_collider(Vector3(w, 0.4, w), Vector3(0, 0.2, 0))

func _build_fan() -> void:
	_part(Vector3(0.6, 0.1, 0.6), Vector3(0, 0.05, 0), WOOD.darkened(0.3))
	_part(Vector3(0.12, 1.3, 0.12), Vector3(0, 0.7, 0), WOOD)
	_blade = Node3D.new()
	_blade.position = Vector3(0, 1.35, 0.12)
	add_child(_blade)
	for k in 4:
		var b := _part(Vector3(0.18, 0.7, 0.03), Vector3(0, 0.35, 0), Color(0.9, 0.85, 0.7), _blade)
		var pivot := Node3D.new()
		_blade.add_child(pivot)
		b.reparent(pivot, false)
		pivot.rotation.z = k * PI * 0.5
	_collider(Vector3(0.6, 1.7, 0.6), Vector3(0, 0.85, 0))

func _build_hopper() -> void:
	for x in [-0.6, 0.6]:
		for z in [-0.6, 0.6]:
			_part(Vector3(0.12, 1.2, 0.12), Vector3(x, 0.6, z), WOOD)
	_part(Vector3(1.6, 0.8, 1.6), Vector3(0, 1.5, 0), WOOD.lightened(0.1))
	_fill = _part(Vector3(1.4, 0.1, 1.4), Vector3(0, 1.2, 0), Color(0.4, 0.28, 0.18))
	_collider(Vector3(1.6, 1.9, 1.6), Vector3(0, 0.95, 0))

func _build_crate() -> void:
	_part(Vector3(1.6, 0.9, 1.2), Vector3(0, 0.45, 0), WOOD.lightened(0.15))
	_part(Vector3(1.62, 0.1, 1.22), Vector3(0, 0.85, 0), WOOD.darkened(0.2))
	_stack_root = Node3D.new()
	_stack_root.position.y = 0.9
	add_child(_stack_root)
	_collider(Vector3(1.6, 0.9, 1.2), Vector3(0, 0.45, 0))

func _build_training() -> void:
	_part(Vector3(2.0, 0.15, 0.6), Vector3(0, 0.5, 0), WOOD)
	for x in [-0.8, 0.8]:
		_part(Vector3(0.15, 0.5, 0.5), Vector3(x, 0.25, 0), WOOD.darkened(0.2))
	_part(Vector3(0.1, 1.4, 0.1), Vector3(-0.9, 1.2, 0), WOOD.darkened(0.3))
	_part(Vector3(0.1, 1.4, 0.1), Vector3(0.9, 1.2, 0), WOOD.darkened(0.3))
	_part(Vector3(2.0, 0.08, 0.08), Vector3(0, 1.85, 0), Color(0.3, 0.3, 0.3))
	for x in [-0.8, 0.8]:
		var w := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.25
		cm.bottom_radius = 0.25
		cm.height = 0.12
		w.mesh = cm
		w.material_override = WorldBuilder.mat(Color(0.35, 0.3, 0.28))
		w.rotation.z = PI * 0.5
		w.position = Vector3(x, 1.85, 0)
		add_child(w)
	_collider(Vector3(2.0, 2.0, 0.6), Vector3(0, 1.0, 0))

func apply(d: Dictionary) -> void:
	data = d.duplicate(true)
	position = d.pos
	rotation.y = float(d.rot)
	match type:
		"mold":
			var st := int(d.state)
			var fill := clampf(float(d.clay) / Cfg.MOLD_CLAY_G, 0.0, 1.0)
			_fill.visible = fill > 0.0 or st != WorldState.MOLD_EMPTY
			_fill.scale.y = maxf(fill, 0.05)
			_fill.position.y = 0.08 + 0.15 * fill
			if st == WorldState.MOLD_READY:
				_fill_mat.albedo_color = Cfg.MAT_COLORS[1]
			else:
				_fill_mat.albedo_color = Color(0.40, 0.28, 0.18)
		"hopper":
			var f := clampf(float(d.clay) / Cfg.HOPPER_CAP_G, 0.0, 1.0)
			_fill.visible = f > 0.0
			_fill.position.y = 1.15 + 0.7 * f
		"crate":
			for c in _stack_root.get_children():
				c.queue_free()
			var n := (d.bricks as Array).size()
			for i in mini(n, 6):
				_part(Vector3(0.45, 0.45, 0.45), Vector3(-0.5 + (i % 3) * 0.5, 0.23 + (i / 3) * 0.46, 0), Cfg.MAT_COLORS[1], _stack_root)
	_update_label()

func _process(delta: float) -> void:
	if type == "fan" and _blade:
		_blade.rotation.z += delta * 12.0
	elif type == "mold" and int(data.get("state", 0)) == WorldState.MOLD_DRYING:
		data.t_left = maxf(0.0, float(data.t_left) - delta)
		_update_label()

func _update_label() -> void:
	match type:
		"mold":
			match int(data.state):
				WorldState.MOLD_EMPTY:
					_label.text = "%d / %d g" % [int(data.clay), Cfg.MOLD_CLAY_G]
					_label.modulate = Color.WHITE
				WorldState.MOLD_DRYING:
					var pct := 1.0 - float(data.t_left) / Cfg.DRY_TIME
					_label.text = "Trocknet %d %%" % int(clampf(pct, 0, 1) * 100)
					_label.modulate = Color(1, 0.9, 0.6)
				WorldState.MOLD_READY:
					_label.text = "Fertig"
					_label.modulate = Color(0.6, 1, 0.6)
		"hopper":
			_label.text = "Lehm %.1f / %d kg" % [float(data.clay) / 1000.0, Cfg.HOPPER_CAP_G / 1000]
		"crate":
			_label.text = "%d / %d Ziegel" % [(data.bricks as Array).size(), Cfg.CRATE_CAP]
		"fan":
			_label.text = ""
		"training":
			_label.text = "Körpertraining [F]"

func prompt(world_state: WorldState, pname: String, tool: int) -> String:
	var p := world_state.ensure_player(pname)
	match type:
		"mold":
			match int(data.state):
				WorldState.MOLD_EMPTY:
					return "[LMB] Lehm eingießen" if tool == 2 else "Lehmform – Lehmschale [2] benutzen"
				WorldState.MOLD_DRYING:
					return "Trocknet …"
				WorldState.MOLD_READY:
					return "[LMB] Ziegel nehmen" if tool == 1 else "Ziegel fertig – Hände [1] benutzen"
		"hopper":
			return "[LMB] Lehm in den Trichter füllen" if tool == 2 else "Lehmtrichter"
		"crate":
			if tool == 1:
				return "[LMB] Ziegel ablegen   [E] Ziegel nehmen" if (p.stack as Array).size() > 0 else "[E] Ziegel nehmen"
			return "Kiste"
		"training":
			return "[F] Körpertraining öffnen"
		"fan":
			return "Standventilator"
	return ""
