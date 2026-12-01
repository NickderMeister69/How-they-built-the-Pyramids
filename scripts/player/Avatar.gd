class_name Avatar
extends Node3D
## Sichtbare Figur eines (fremden) Spielers: stilisierter Arbeiter mit Kopfschmuck,
## Namensschild und dem getragenen Ziegelstapel.

var _stack_root: Node3D
var _head: Node3D
var _tool_node: MeshInstance3D
var _stack_n := -1
var _tool := -1

func setup(pname: String, color: Color) -> void:
	var skin := WorldBuilder.mat(Color(0.72, 0.52, 0.36))
	var cloth := WorldBuilder.mat(Color(0.95, 0.93, 0.85))
	var accent := WorldBuilder.mat(color)
	var body := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = 0.32
	cm.height = 1.1
	body.mesh = cm
	body.material_override = skin
	body.position.y = 1.0
	add_child(body)
	var kilt := MeshInstance3D.new()
	var km := CylinderMesh.new()
	km.top_radius = 0.33
	km.bottom_radius = 0.42
	km.height = 0.5
	kilt.mesh = km
	kilt.material_override = cloth
	kilt.position.y = 0.6
	add_child(kilt)
	for x in [-0.15, 0.15]:
		var leg := MeshInstance3D.new()
		var lm := CapsuleMesh.new()
		lm.radius = 0.1
		lm.height = 0.6
		leg.mesh = lm
		leg.material_override = skin
		leg.position = Vector3(x, 0.3, 0)
		add_child(leg)
	_head = Node3D.new()
	_head.position.y = 1.65
	add_child(_head)
	var head := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.24
	sm.height = 0.48
	head.mesh = sm
	head.material_override = skin
	_head.add_child(head)
	var cloth_hat := MeshInstance3D.new()
	var hm := BoxMesh.new()
	hm.size = Vector3(0.52, 0.22, 0.5)
	cloth_hat.mesh = hm
	cloth_hat.material_override = accent
	cloth_hat.position = Vector3(0, 0.13, 0.04)
	_head.add_child(cloth_hat)
	var flap := MeshInstance3D.new()
	var fm := BoxMesh.new()
	fm.size = Vector3(0.56, 0.4, 0.06)
	flap.mesh = fm
	flap.material_override = accent
	flap.position = Vector3(0, -0.05, 0.25)
	_head.add_child(flap)
	var label := Label3D.new()
	label.text = pname
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.font_size = 48
	label.outline_size = 12
	label.pixel_size = 0.004
	label.modulate = color.lightened(0.3)
	label.position.y = 2.25
	add_child(label)
	_stack_root = Node3D.new()
	_stack_root.position = Vector3(0, 0.95, -0.55)
	add_child(_stack_root)
	_tool_node = MeshInstance3D.new()
	_tool_node.position = Vector3(0.35, 1.0, -0.4)
	add_child(_tool_node)

func set_pitch(p: float) -> void:
	if _head:
		_head.rotation.x = p * 0.6

func set_carry(n: int, tool: int) -> void:
	if n != _stack_n:
		_stack_n = n
		for c in _stack_root.get_children():
			c.queue_free()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.5, 0.32, 0.4)
		for i in mini(n, 12):
			var b := MeshInstance3D.new()
			b.mesh = bm
			b.material_override = WorldBuilder.mat(Cfg.MAT_COLORS[1])
			b.position.y = i * 0.33
			_stack_root.add_child(b)
	if tool != _tool:
		_tool = tool
		match tool:
			2:
				var cm := CylinderMesh.new()
				cm.top_radius = 0.22; cm.bottom_radius = 0.14; cm.height = 0.14
				_tool_node.mesh = cm
				_tool_node.material_override = WorldBuilder.mat(Color(0.6, 0.35, 0.2))
			3:
				var hm := BoxMesh.new()
				hm.size = Vector3(0.12, 0.12, 0.35)
				_tool_node.mesh = hm
				_tool_node.material_override = WorldBuilder.mat(Color(0.5, 0.35, 0.2))
			_:
				_tool_node.mesh = null
