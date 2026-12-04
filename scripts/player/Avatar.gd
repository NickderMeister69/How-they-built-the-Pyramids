class_name Avatar
extends Node3D
## Sichtbare Figur eines (fremden) Spielers, nachgebaut nach dem Original [V v5 1:47:20]:
## brauner „Bohnen“-Körper, runder Kopf mit großen Comic-Augen und Lächeln, blau-gold gestreiftes
## Nemes-Kopftuch, schwebende Fausthandschuh-Hände. Dazu Namensschild, getragener Ziegelstapel,
## Lauf-Animation und Posen an Hantelbank/Laufband.

const SKIN := Color(0.55, 0.36, 0.24)
const GOLD := Color(0.95, 0.76, 0.25)
const LITTER_LIFT := Cfg.LITTER_SEAT_LIFT
const LITTER_EYE := Cfg.LITTER_EYE

var _body_root: Node3D
var _stack_root: Node3D
var _head: Node3D
var _hands: Array[Node3D] = []
var _glove_mat: StandardMaterial3D
var _shoes: Array[MeshInstance3D] = []
var _tool_node: MeshInstance3D
var _label: Label3D
var _stack_n := -1
var _tool := -1
var _walk := 0.0
var _last_pos := Vector3.ZERO
var _station := ""
var _rep := 0.0

static var _stripe_tex := {}

## Streifen-Textur für das Kopftuch (Farbe des Spielers + Gold).
static func _stripes(color: Color) -> ImageTexture:
	var key := color.to_html()
	if _stripe_tex.has(key):
		return _stripe_tex[key]
	var img := Image.create(8, 64, false, Image.FORMAT_RGB8)
	for y in 64:
		var c := GOLD if (y / 8) % 2 == 1 else color
		for x in 8:
			img.set_pixel(x, y, c)
	var tex := ImageTexture.create_from_image(img)
	_stripe_tex[key] = tex
	return tex

static func _mesh(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3, scale := Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.scale = scale
	parent.add_child(mi)
	return mi

static func _sphere(r: float) -> SphereMesh:
	var sm := SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.0
	return sm

## Garderobe: Handschuh- und Schuhfarbe {g, s}
func apply_look(look: Dictionary) -> void:
	if _glove_mat == null:
		return
	_glove_mat.albedo_color = Cfg.GLOVE_COLORS[clampi(int(look.get("g", 0)), 0, Cfg.GLOVE_COLORS.size() - 1)][1]
	var si := clampi(int(look.get("s", 0)), 0, Cfg.SHOE_COLORS.size() - 1)
	for sh in _shoes:
		sh.visible = si > 0
		(sh.material_override as StandardMaterial3D).albedo_color = Cfg.SHOE_COLORS[si][1]

func setup(pname: String, color: Color) -> void:
	var skin := WorldBuilder.mat(SKIN)
	var stripe := StandardMaterial3D.new()
	stripe.albedo_texture = _stripes(color.darkened(0.2) if color.v > 0.6 else color)
	stripe.roughness = 0.7
	var gold := WorldBuilder.mat(GOLD)
	var white := WorldBuilder.flat_mat(Color(0.98, 0.97, 0.94))
	var black := WorldBuilder.flat_mat(Color(0.08, 0.06, 0.05))
	_body_root = Node3D.new()
	add_child(_body_root)
	# Körper: eine Bohne
	var body := CapsuleMesh.new()
	body.radius = 0.34
	body.height = 1.25
	_mesh(_body_root, body, skin, Vector3(0, 0.66, 0), Vector3(1.0, 1.0, 0.9))
	# Schurz in Weiß mit goldenem Gürtel
	var kilt := CylinderMesh.new()
	kilt.top_radius = 0.35
	kilt.bottom_radius = 0.40
	kilt.height = 0.34
	_mesh(_body_root, kilt, WorldBuilder.mat(Color(0.96, 0.94, 0.86)), Vector3(0, 0.42, 0), Vector3(1, 1, 0.9))
	var belt := CylinderMesh.new()
	belt.top_radius = 0.355
	belt.bottom_radius = 0.355
	belt.height = 0.06
	_mesh(_body_root, belt, gold, Vector3(0, 0.6, 0), Vector3(1, 1, 0.9))
	# Kopf
	_head = Node3D.new()
	_head.position.y = 1.5
	_body_root.add_child(_head)
	_mesh(_head, _sphere(0.3), skin, Vector3.ZERO)
	# Augen: groß, weiß, mit dunkler Pupille (Blickrichtung −z)
	for x in [-0.115, 0.115]:
		_mesh(_head, _sphere(0.095), white, Vector3(x, -0.01, -0.245), Vector3(1, 1.2, 0.55))
		_mesh(_head, _sphere(0.045), black, Vector3(x, -0.02, -0.295), Vector3(1, 1.25, 0.5))
	# Lächeln
	var smile := TorusMesh.new()
	smile.inner_radius = 0.06
	smile.outer_radius = 0.075
	var sm := _mesh(_head, smile, black, Vector3(0, -0.16, -0.25))
	sm.rotation.x = PI * 0.5
	sm.scale = Vector3(1, 1, 0.5)
	# Nemes-Kopftuch: Haube, goldenes Stirnband, zwei gestreifte Laschen bis auf die Schultern
	var cap := SphereMesh.new()
	cap.radius = 0.33
	cap.height = 0.5
	cap.is_hemisphere = true
	_mesh(_head, cap, stripe, Vector3(0, 0.12, 0.03), Vector3(1.05, 0.95, 1.05))
	var band := CylinderMesh.new()
	band.top_radius = 0.335
	band.bottom_radius = 0.335
	band.height = 0.05
	_mesh(_head, band, gold, Vector3(0, 0.13, 0.02), Vector3(1.04, 1, 1.04))
	# Laschen: weich gerundet, fallen seitlich vor den Schultern herab
	for x in [-1, 1]:
		var flap := CapsuleMesh.new()
		flap.radius = 0.1
		flap.height = 0.56
		var f := _mesh(_head, flap, stripe, Vector3(x * 0.3, -0.2, -0.02), Vector3(0.7, 1.0, 1.25))
		f.rotation.z = x * 0.1
	# Rückseite: gerundeter Behang, der sich nach unten verjüngt und in einem kleinen Zopf endet
	var back := CylinderMesh.new()
	back.top_radius = 0.3
	back.bottom_radius = 0.2
	back.height = 0.36
	_mesh(_head, back, stripe, Vector3(0, -0.1, 0.1), Vector3(1.0, 1.0, 0.85))
	var tail := CylinderMesh.new()
	tail.top_radius = 0.08
	tail.bottom_radius = 0.05
	tail.height = 0.22
	_mesh(_head, tail, gold, Vector3(0, -0.36, 0.17))
	# Schwebende Fausthandschuh-Hände [V]; Farbe aus der Garderobe
	_glove_mat = (skin as StandardMaterial3D).duplicate()
	for x in [-1, 1]:
		var h := Node3D.new()
		h.position = Vector3(x * 0.48, 0.95, -0.25)
		_body_root.add_child(h)
		_mesh(h, _sphere(0.14), _glove_mat, Vector3.ZERO, Vector3(0.9, 1.0, 1.2))
		_mesh(h, _sphere(0.06), _glove_mat, Vector3(-x * 0.1, 0.05, -0.06), Vector3(1, 1.4, 1))
		_hands.append(h)
	# Schuhe (Garderobe), barfuß unsichtbar
	for x in [-1, 1]:
		var shoe := _mesh(_body_root, _sphere(0.1), WorldBuilder.flat_mat(Color(0.45, 0.28, 0.15)), Vector3(x * 0.17, 0.05, -0.04), Vector3(1.0, 0.6, 1.6))
		shoe.visible = false
		_shoes.append(shoe)
	_label = Label3D.new()
	_label.text = pname
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.font_size = 48
	_label.outline_size = 12
	_label.pixel_size = 0.004
	_label.modulate = color.lightened(0.3)
	_label.position.y = 2.25
	add_child(_label)
	_stack_root = Node3D.new()
	_stack_root.position = Vector3(0, 0.95, -0.55)
	_body_root.add_child(_stack_root)
	_tool_node = MeshInstance3D.new()
	_tool_node.position = Vector3(0.48, 1.0, -0.4)
	_body_root.add_child(_tool_node)

func set_pitch(p: float) -> void:
	if _head and _station in ["", "sit", "litter"]:
		_head.rotation.x = p * 0.6

## Pose an einer Station: "bench" (liegt auf der Hantelbank), "tread" (läuft auf dem Laufband) oder "".
func set_station(kind: String) -> void:
	_station = kind
	_body_root.basis = Basis.IDENTITY
	_body_root.position = Vector3.ZERO
	_head.rotation = Vector3.ZERO
	if kind == "bench":
		# auf dem Rücken liegen: Kopf Richtung −z über das Bankende hinaus, Stange über der Brust, Gesicht nach oben
		_body_root.basis = Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, PI * 0.5)
		_body_root.position = Vector3(0, 1.0, 0.4)
	elif kind == "sit":
		# auf der Bank sitzen: etwas tiefer, leicht zurückgelehnt
		_body_root.position = Vector3(0, -0.42, 0.05)
		_body_root.basis = Basis(Vector3.RIGHT, -0.12)
	elif kind == "litter":
		# in der Sänfte: Unterseite der Figur auf dem Kissen (0.9.26 – vorher hing sie unter dem Sitz durch),
		# leicht zurückgelehnt, Kopf unter dem Baldachin
		_body_root.position = Vector3(0, LITTER_LIFT, 0.04)
		_body_root.basis = Basis(Vector3.RIGHT, -0.1)
	_stack_root.visible = kind == ""
	_tool_node.visible = kind == ""
	for h in _hands:
		h.visible = kind != "bench"
	_label.position.y = 1.6 if kind == "bench" else (2.25 + LITTER_LIFT + 0.3 if kind == "litter" else 2.25)

func show_label(on: bool) -> void:
	if _label:
		_label.visible = on

func rep() -> void:
	_rep = 1.0

var _held: Node3D
var _held_key := ""

## Getragenes Gebäude klein vor der Brust (andere Spieler sehen, was du trägst)
func set_held(d: Dictionary, world: World) -> void:
	var key := "" if d.is_empty() else str(d.type)
	if key == _held_key:
		return
	_held_key = key
	if _held:
		_held.queue_free()
		_held = null
	if not d.is_empty():
		_held = WorldObjectView.miniature(_body_root, d, world, Cfg.CARRY_MODEL * 1.4)
		_held.position = Vector3(0, 0.9, -0.6)
	_stack_root.visible = _held == null

func set_carry(n: int, tool: int) -> void:
	if n != _stack_n:
		_stack_n = n
		for c in _stack_root.get_children():
			c.queue_free()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.36, 0.36, 0.36)   # passend zum Ziegel in der Hand (kleiner als vor 0.9.5)
		for i in mini(n, 6):
			var b := MeshInstance3D.new()
			b.mesh = bm
			b.material_override = WorldBuilder.brick_material(1)
			b.position.y = i * 0.365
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
			4:
				# Peitsche: Griff mit Schnur (vereinfacht als lange, dünne Kapsel)
				var wm := CapsuleMesh.new()
				wm.radius = 0.04; wm.height = 1.1
				_tool_node.mesh = wm
				_tool_node.material_override = WorldBuilder.mat(Color(0.45, 0.28, 0.14))
			_:
				_tool_node.mesh = null

func _process(delta: float) -> void:
	if _body_root == null:
		return
	var moved := global_position.distance_to(_last_pos) / maxf(delta, 0.001)
	_last_pos = global_position
	_rep = maxf(0.0, _rep - delta * 2.5)
	if _station == "bench":
		return   # die Hände sitzen dann an der Hantelstange (WorldObjectView)
	if _station == "litter":
		for i in _hands.size():   # Hände auf den Armlehnen
			_hands[i].position = Vector3((i * 2 - 1) * 0.44, 0.4, -0.12)
		return
	if _station == "sit":
		for i in _hands.size():
			_hands[i].position = Vector3((i * 2 - 1) * 0.34, 0.62, -0.32)
		return
	var speed := 9.0 if _station == "tread" else clampf(moved, 0.0, 8.0) * 1.6
	if speed > 0.4:
		_walk += delta * speed
	var going := speed > 0.4
	_body_root.position.y = absf(sin(_walk)) * (0.08 if going else 0.0) + (0.32 if _station == "tread" else 0.0)
	_body_root.rotation.z = sin(_walk) * (0.06 if going else 0.0)
	var hold := _stack_n > 0 or _tool == 2
	for i in _hands.size():
		var side := i * 2 - 1
		var swing := sin(_walk + i * PI) * (0.18 if going and not hold else 0.0)
		if hold:
			_hands[i].position = Vector3(side * 0.3, 1.0, -0.45)
		else:
			_hands[i].position = Vector3(side * 0.48, 0.95, -0.2 + swing)
