class_name ViewModel
extends Node3D
## Ego-Ansicht: schwebende Hände, Lehmschale, Baumeisterhammer und getragener Ziegelstapel.

var _hands: Node3D
var _bowl: Node3D
var _bowl_fill: MeshInstance3D
var _hammer: Node3D
var _stack: Node3D
var _stack_n := -1
var _bob := 0.0
var _swing := 0.0

func _ready() -> void:
	var skin := WorldBuilder.mat(Color(0.72, 0.52, 0.36))
	_hands = Node3D.new()
	add_child(_hands)
	skin.roughness = 0.75
	# Fausthandschuh-Hände wie im Original: Handrücken zur Kamera, runde Fingerkuppe, Daumen innen
	for x in [-0.28, 0.28]:
		var h := Node3D.new()
		h.name = "Hand%s" % ("L" if x < 0 else "R")
		h.position = Vector3(x * 0.92, -0.3, -0.5)
		h.scale = Vector3.ONE * 0.88
		h.rotation_degrees = Vector3(18, -14 if x > 0 else 14, -18 if x > 0 else 18)
		_hands.add_child(h)
		for part in [[Vector3(0, 0, 0.02), Vector3(1.0, 0.55, 1.1), 0.05], [Vector3(0, 0.004, -0.045), Vector3(0.95, 0.55, 0.9), 0.047]]:
			var mi := MeshInstance3D.new()
			var sm := SphereMesh.new()
			sm.radius = part[2]
			sm.height = part[2] * 2.0
			sm.radial_segments = 24
			sm.rings = 12
			mi.mesh = sm
			mi.material_override = skin
			mi.position = part[0]
			mi.scale = part[1]
			h.add_child(mi)
		var thumb := MeshInstance3D.new()
		var tm := CapsuleMesh.new()
		tm.radius = 0.016
		tm.height = 0.07
		thumb.mesh = tm
		thumb.material_override = skin
		thumb.position = Vector3(-0.045 if x > 0 else 0.045, 0.006, -0.01)
		thumb.rotation_degrees = Vector3(-75, 0, 25 if x > 0 else -25)
		h.add_child(thumb)
	_bowl = Node3D.new()
	_bowl.position = Vector3(0.2, -0.24, -0.5)
	add_child(_bowl)
	var bowl_mesh := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.09
	cm.bottom_radius = 0.05
	cm.height = 0.05
	bowl_mesh.mesh = cm
	bowl_mesh.material_override = WorldBuilder.mat(Color(0.62, 0.36, 0.20))
	_bowl.add_child(bowl_mesh)
	_bowl_fill = MeshInstance3D.new()
	var fm := CylinderMesh.new()
	fm.top_radius = 0.08
	fm.bottom_radius = 0.08
	fm.height = 0.02
	_bowl_fill.mesh = fm
	_bowl_fill.material_override = WorldBuilder.mat(Color(0.38, 0.27, 0.18))
	_bowl.add_child(_bowl_fill)
	_hammer = Node3D.new()
	_hammer.position = Vector3(0.22, -0.26, -0.45)
	_hammer.rotation_degrees = Vector3(10, 0, -20)
	add_child(_hammer)
	var handle := MeshInstance3D.new()
	var hm := CylinderMesh.new()
	hm.top_radius = 0.009
	hm.bottom_radius = 0.011
	hm.height = 0.22
	handle.mesh = hm
	handle.material_override = WorldBuilder.mat(Color(0.55, 0.38, 0.22))
	_hammer.add_child(handle)
	var headm := MeshInstance3D.new()
	var hb := CylinderMesh.new()
	hb.top_radius = 0.03
	hb.bottom_radius = 0.03
	hb.height = 0.09
	headm.mesh = hb
	headm.material_override = WorldBuilder.mat(Color(0.45, 0.30, 0.18))
	headm.rotation_degrees.z = 90
	headm.position.y = 0.11
	_hammer.add_child(headm)
	_stack = Node3D.new()
	_stack.position = Vector3(0.42, -0.42, -0.75)
	add_child(_stack)

var _blow := 0.0

func swing() -> void:
	_swing = 1.0

func blow() -> void:
	_blow = 1.0

func update_state(tool: int, bowl_g: int, stack: Array, moving: bool, delta: float) -> void:
	var stack_n := stack.size()
	var sig := hash(stack)
	_bowl.visible = tool == 2
	_hammer.visible = tool == 3
	_hands.visible = tool == 1
	_bowl_fill.visible = bowl_g > 0
	_bowl_fill.position.y = -0.015 + 0.035 * clampf(float(bowl_g) / 1000.0, 0.0, 1.0)
	if sig != _stack_n:
		_stack_n = sig
		for c in _stack.get_children():
			c.queue_free()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.34, 0.34, 0.34)
		for i in mini(stack_n, 10):
			var b := MeshInstance3D.new()
			b.mesh = bm
			b.material_override = WorldBuilder.brick_material(int(stack[stack_n - 1 - i]))
			b.position = Vector3(randf_range(-0.012, 0.012), i * 0.345, 0)
			_stack.add_child(b)
	_stack.visible = tool == 1
	if moving:
		_bob += delta * 9.0
	_swing = maxf(0.0, _swing - delta * 4.0)
	_blow = maxf(0.0, _blow - delta * 3.0)
	_hands.position.z = -_blow * 0.08
	position = Vector3(sin(_bob) * 0.01, absf(cos(_bob)) * 0.012 - _swing * 0.05, 0)
	_hammer.rotation_degrees.x = 10 - _swing * 60
