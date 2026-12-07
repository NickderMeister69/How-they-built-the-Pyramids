class_name ViewModel
extends Node3D
## Ego-Ansicht: schwebende Hände, Lehmschale, Baumeisterhammer und getragener Ziegelstapel.

var _hands: Node3D
var _skin: StandardMaterial3D

## Garderobe: Farbe der eigenen Handschuhe in der Ego-Ansicht
func set_glove(c: Color) -> void:
	if _skin:
		_skin.albedo_color = c
var _bowl: Node3D
var _bowl_fill: MeshInstance3D
var _hammer: Node3D
var _whip: Node3D
var _lash: Array[MeshInstance3D] = []
var _stack: Node3D
var _stack_n := -1
var _carry: Node3D          # verkleinertes Gebäude in den Händen [V]
var _carry_key := ""
var _bob := 0.0
var _swing := 0.0

func _ready() -> void:
	var skin := WorldBuilder.mat(Color(0.72, 0.52, 0.36))
	_skin = skin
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
	# Peitsche des Aufsehers [V]: gedrechselter Holzgriff mit Goldkappe, lange Lederschnur
	_whip = Node3D.new()
	_whip.position = Vector3(0.3, -0.34, -0.62)
	_whip.rotation_degrees = Vector3(-40, 0, 28)
	add_child(_whip)
	var grip := MeshInstance3D.new()
	var gm := CylinderMesh.new()
	gm.top_radius = 0.012
	gm.bottom_radius = 0.016
	gm.height = 0.2
	grip.mesh = gm
	grip.material_override = WorldBuilder.mat(Color(0.5, 0.32, 0.16))
	_whip.add_child(grip)
	var cap := MeshInstance3D.new()
	var capm := SphereMesh.new()
	capm.radius = 0.02
	capm.height = 0.04
	cap.mesh = capm
	cap.material_override = WorldBuilder.mat(Color(0.95, 0.76, 0.25))
	cap.position.y = 0.105
	_whip.add_child(cap)
	# Fausthandschuh, der den Griff hält
	var fist := MeshInstance3D.new()
	var fm2 := SphereMesh.new()
	fm2.radius = 0.045
	fm2.height = 0.08
	fist.mesh = fm2
	fist.material_override = skin
	fist.position = Vector3(0, -0.06, 0.01)
	fist.scale = Vector3(1.0, 1.3, 0.9)
	_whip.add_child(fist)
	var leather := WorldBuilder.mat(Color(0.45, 0.28, 0.14))
	for i in 10:
		var seg := MeshInstance3D.new()
		var sm := CylinderMesh.new()
		sm.top_radius = 0.007 - i * 0.0005
		sm.bottom_radius = 0.0075 - i * 0.0005
		sm.height = 0.07
		seg.mesh = sm
		seg.material_override = leather
		add_child(seg)
		_lash.append(seg)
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
	_stack.position = Vector3(0.25, -0.31, -0.75)   # [B] wie im Original rechts unter der Bildmitte
	add_child(_stack)

var _blow := 0.0

## Getragenes Gebäude als kleines Modell zwischen den Händen (leer = keins) [V v2 1:06:30]
func set_carry(d: Dictionary, world: World) -> void:
	var key := "" if d.is_empty() else "%s:%s:%s" % [d.type, str(d.get("rot", 0.0)), str(d.get("left", ""))]   # left: Flaschen/Gläser
	if key == _carry_key:
		return
	_carry_key = key
	if _carry:
		_carry.queue_free()
		_carry = null
	if d.is_empty():
		return
	_carry = WorldObjectView.miniature(self, d, world, Cfg.CARRY_MODEL)
	_carry.position = Vector3(0.2, -0.36, -0.85)   # rechts unter der Mitte, wie das Lager im Original [V v2 1:06:30]
	_carry.rotation.y = 0.5

var _shabti: Node3D         # getragener Shabti (0.9.82)
var _shabti_key := -1

## Getragener Shabti liegt waagerecht in beiden Händen, Kopf nach rechts [B v2 0:11:07] (sid < 0 = keiner)
func set_shabti(sid: int, tier: int) -> void:
	var key := -1 if sid < 0 else sid * 8 + tier
	if key == _shabti_key:
		return
	_shabti_key = key
	if _shabti:
		_shabti.queue_free()
		_shabti = null
	if sid < 0:
		return
	_shabti = ShabtiView.figure(Cfg.SHABTI_TIER_COLORS[tier], CARRY_SHABTI_SCALE, tier)
	_shabti.rotation = Vector3(0.25, 0, -PI * 0.5)   # liegend (Kopf +x), leicht zum Spieler gekippt: Gesicht sichtbar
	_shabti.get_node("Hacke").visible = false   # in der Hand ohne Hacke
	_shabti.position = Vector3(-0.18, -0.175, -0.6)   # liegt auf beiden Händen (s. update_state)
	for mi in _shabti.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF   # Hände nicht abdunkeln
	add_child(_shabti)

const CARRY_SHABTI_SCALE := 0.24   # ~0,36 m lang in den Händen [A]
const HAND_REST := Vector3(0.258, -0.3, -0.5)      # normale Handhaltung (x je Seite)
const HAND_SHABTI := Vector3(0.155, -0.25, -0.54)   # Hände unter Fuß- und Kopfende des getragenen Shabti

func swing() -> void:
	_swing = 1.0

func blow() -> void:
	_blow = 1.0

func update_state(tool: int, bowl_g: int, stack: Array, moving: bool, delta: float) -> void:
	var stack_n := stack.size()
	var sig := hash(stack)
	_bowl.visible = tool == 2
	_hammer.visible = tool == 3
	_whip.visible = tool == 4
	_hands.visible = tool == 1
	_bowl_fill.visible = bowl_g > 0
	_bowl_fill.position.y = -0.015 + 0.035 * clampf(float(bowl_g) / 1000.0, 0.0, 1.0)
	if sig != _stack_n:
		_stack_n = sig
		for c in _stack.get_children():
			c.queue_free()
		var bm := BoxMesh.new()
		bm.size = Vector3.ONE * Cfg.HAND_BRICK
		for i in mini(stack_n, Cfg.HAND_STACK_SHOW):
			var b := MeshInstance3D.new()
			b.mesh = bm
			b.material_override = WorldBuilder.brick_material(int(stack[stack_n - 1 - i]))
			b.position = Vector3(randf_range(-0.01, 0.01), i * (Cfg.HAND_BRICK + 0.004), 0)
			_stack.add_child(b)
	_stack.visible = tool == 1 and _carry == null and _shabti == null
	if _shabti:
		_shabti.visible = tool == 1
	var hp := HAND_SHABTI if _shabti else HAND_REST
	for h in _hands.get_children():
		h.position = Vector3(hp.x * (-1.0 if h.name == "HandL" else 1.0), hp.y, hp.z)
	if moving:
		_bob += delta * 9.0
	_swing = maxf(0.0, _swing - delta * 4.0)
	_blow = maxf(0.0, _blow - delta * 3.0)
	_hands.position.z = -_blow * 0.08
	position = Vector3(sin(_bob) * 0.01, absf(cos(_bob)) * 0.012 - _swing * 0.05, 0)
	_hammer.rotation_degrees.x = 10 - _swing * 60
	for seg in _lash:
		seg.visible = _whip.visible
	if _whip.visible:
		# Schnur hängt in einem Bogen vor dem Griff herab und schnalzt beim Knallen nach vorn
		var k := sin(_swing * PI)
		_whip.rotation_degrees.x = -40 - k * 40
		var p := _whip.transform * Vector3(0, 0.12, 0)
		for i in _lash.size():
			var a := -0.25 + i * 0.3 + k * (1.6 - i * 0.12)
			var d := Vector3(0, -cos(a), -sin(a)) * 0.07
			_lash[i].position = p + d * 0.5
			_lash[i].rotation = Vector3(a + PI, 0, 0)
			p += d
