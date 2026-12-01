class_name WorldBuilder
## Erzeugt die statische Umgebung prozedural (eigene Assets): Wüste, Nil, Lehmufer, Palmen.

const L_WORLD := 1
const L_PYRAMID := 2
const L_INTERACT := 4
const L_LOOSE := 8
const L_SHADE := 16

const RIVER_Z := -112.0
const RIVER_W := 12.0
const BANK_Z := -103.0

static func mat(c: Color, rough := 0.9, metallic := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metallic
	return m

static var _brick_tex: NoiseTexture2D
static var _brick_mats := {}

## Poröse Sandstein-Textur der Ziegel (eigene, prozedurale Nachbildung des Looks).
static func brick_texture() -> NoiseTexture2D:
	if _brick_tex:
		return _brick_tex
	var nt := NoiseTexture2D.new()
	var n := FastNoiseLite.new()
	n.noise_type = FastNoiseLite.TYPE_CELLULAR
	n.frequency = 0.09
	n.cellular_return_type = FastNoiseLite.RETURN_DISTANCE
	nt.noise = n
	nt.width = 128
	nt.height = 128
	nt.seamless = true
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.08, 0.2, 1.0])
	g.colors = PackedColorArray([Color(0.45, 0.38, 0.3), Color(0.8, 0.76, 0.7), Color(0.97, 0.95, 0.92), Color(1, 1, 1)])
	nt.color_ramp = g
	_brick_tex = nt
	return nt

static func brick_material(m: int) -> StandardMaterial3D:
	if _brick_mats.has(m):
		return _brick_mats[m]
	var mt := mat(Cfg.MAT_COLORS.get(m, Color.WHITE), 0.9 if m < 3 else 0.35, 0.6 if m == 4 else 0.0)
	mt.albedo_texture = brick_texture()
	_brick_mats[m] = mt
	return mt

static func noise_mat(c: Color, scale := 40.0) -> StandardMaterial3D:
	var m := mat(c, 1.0)
	var nt := NoiseTexture2D.new()
	var n := FastNoiseLite.new()
	n.frequency = 0.02
	nt.noise = n
	nt.seamless = true
	nt.width = 256
	nt.height = 256
	var grad := Gradient.new()
	grad.set_color(0, Color(0.86, 0.86, 0.86))
	grad.set_color(1, Color(1.0, 1.0, 1.0))
	nt.color_ramp = grad
	m.albedo_texture = nt
	m.uv1_scale = Vector3(scale, scale, scale)
	return m

static func box(parent: Node3D, size: Vector3, pos: Vector3, material: Material, collide_layer := 0) -> Node3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = material
	if collide_layer == 0:
		mi.position = pos
		parent.add_child(mi)
		return mi
	var body := StaticBody3D.new()
	body.collision_layer = collide_layer
	body.collision_mask = 0
	body.position = pos
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	cs.shape = shape
	body.add_child(cs)
	body.add_child(mi)
	parent.add_child(body)
	return body

static func build(world: Node3D, layout: PyramidLayout = null) -> void:
	_lighting(world)
	var env := Node3D.new()
	env.name = "Environment"
	world.add_child(env)
	# Boden (Wüste) – zwei Hälften, dazwischen das Flussbett
	var sand := noise_mat(Color(0.86, 0.70, 0.46), 60.0)
	box(env, Vector3(800, 2, 506), Vector3(0, -1, 147), sand, L_WORLD)
	box(env, Vector3(800, 2, 282), Vector3(0, -1.4, -259), sand, L_WORLD)
	# Flussbett und Wasser
	box(env, Vector3(800, 1, RIVER_W + 2), Vector3(0, -1.5, RIVER_Z), mat(Color(0.45, 0.36, 0.22)), L_WORLD)
	var water := mat(Color(0.22, 0.55, 0.62, 0.82), 0.1)
	water.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water.metallic_specular = 0.8
	box(env, Vector3(800, 0.1, RIVER_W), Vector3(0, -0.45, RIVER_Z), water)
	# Fundamentfläche der Pyramide
	var found := mat(Color(0.80, 0.66, 0.44))
	if layout:
		var base := layout.base_side
		box(env, Vector3(base * Cfg.BRICK + 2, 0.04, base * Cfg.BRICK + 2), layout.center + Vector3(0, 0.02, 0), found)
	# Lehmhaufen am Ufer (Interaktion: Lehm schöpfen)
	var clay := noise_mat(Color(0.42, 0.30, 0.20), 4.0)
	var i := 0
	for x in range(-36, 37, 6):
		var pile := StaticBody3D.new()
		pile.collision_layer = L_WORLD | L_INTERACT
		pile.collision_mask = 0
		pile.position = Vector3(x + randf_range(-1, 1), 0.0, BANK_Z + randf_range(-0.8, 0.8))
		pile.set_meta("kind", "clay")
		pile.set_meta("oid", i)
		var mi := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 1.3
		sm.height = 1.2
		mi.mesh = sm
		mi.material_override = clay
		mi.scale = Vector3(1.4, 0.7, 1.0)
		pile.add_child(mi)
		var cs := CollisionShape3D.new()
		var shape := CylinderShape3D.new()
		shape.radius = 1.7
		shape.height = 0.8
		cs.shape = shape
		cs.position.y = 0.2
		pile.add_child(cs)
		env.add_child(pile)
		i += 1
	# Wegweiser [V]
	signpost(env, Vector3(-8, 0, -88), "FITNESSSTUDIO", 0.0)
	signpost(env, Vector3(0, 0, -72), "PYRAMIDE", PI * 0.5)
	signpost(env, Vector3(-6, 0, -98), "TONGRUBE", 0.0)
	# Palmen entlang des Flusses
	var rng := RandomNumberGenerator.new()
	rng.seed = 1234
	for k in 70:
		var side := 1.0 if k % 2 == 0 else -1.0
		var px := rng.randf_range(-200, 200)
		var pz := RIVER_Z + side * rng.randf_range(9, 30)
		if side > 0 and absf(px) < 45:
			continue
		_palm(env, Vector3(px, 0 if side > 0 else -0.6, pz), rng)
	# Felsen / Dünen in der Ferne
	var rock := mat(Color(0.78, 0.60, 0.40))
	for k in 24:
		var a := TAU * k / 24.0
		var r := rng.randf_range(260, 340)
		var s := rng.randf_range(10, 30)
		var d := box(env, Vector3(s * 2, s * 0.6, s * 1.5), Vector3(cos(a) * r, s * 0.2, sin(a) * r), rock)
		d.rotation.y = rng.randf() * TAU

static func signpost(parent: Node3D, pos: Vector3, text: String, yaw: float) -> void:
	var post := box(parent, Vector3(0.18, 3.0, 0.18), pos + Vector3(0, 1.5, 0), mat(Color(0.45, 0.3, 0.18)))
	var board := box(parent, Vector3(2.4, 0.6, 0.08), pos + Vector3(0.9, 2.6, 0), mat(Color(0.85, 0.74, 0.52)))
	board.rotation.y = yaw
	var l := Label3D.new()
	l.text = text
	l.font_size = 64
	l.pixel_size = 0.005
	l.modulate = Color(0.3, 0.2, 0.1)
	l.outline_size = 0
	l.position = Vector3(0, 0, 0.05)
	board.add_child(l)
	var l2 := l.duplicate()
	l2.position = Vector3(0, 0, -0.05)
	l2.rotation.y = PI
	board.add_child(l2)

static func _palm(parent: Node3D, pos: Vector3, rng: RandomNumberGenerator) -> void:
	var root := Node3D.new()
	root.position = pos
	parent.add_child(root)
	var h := rng.randf_range(4.0, 7.0)
	var trunk := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.15
	cm.bottom_radius = 0.25
	cm.height = h
	trunk.mesh = cm
	trunk.material_override = mat(Color(0.50, 0.36, 0.22))
	trunk.position.y = h * 0.5
	trunk.rotation.z = rng.randf_range(-0.12, 0.12)
	root.add_child(trunk)
	var leaf_mat := mat(Color(0.30, 0.55, 0.22))
	for j in 6:
		var leaf := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.5, 0.05, 2.4)
		leaf.mesh = bm
		leaf.material_override = leaf_mat
		leaf.position = Vector3(0, h, 0)
		leaf.rotation = Vector3(0.45, TAU * j / 6.0, 0)
		leaf.translate_object_local(Vector3(0, 0, 1.0))
		root.add_child(leaf)

static func _lighting(world: Node3D) -> void:
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-52, -35, 0)
	sun.light_energy = 1.0
	sun.light_color = Color(1.0, 0.95, 0.85)
	sun.shadow_enabled = Settings.shadows > 0
	sun.directional_shadow_max_distance = 120.0 if Settings.shadows > 1 else 60.0
	world.add_child(sun)
	var we := WorldEnvironment.new()
	var env := Environment.new()
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.35, 0.60, 0.88)
	sm.sky_horizon_color = Color(0.85, 0.82, 0.75)
	sm.ground_horizon_color = Color(0.85, 0.78, 0.62)
	sm.ground_bottom_color = Color(0.7, 0.6, 0.45)
	sky.sky_material = sm
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.45
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = Color(0.88, 0.82, 0.70)
	env.fog_density = 0.0006
	env.fog_sky_affect = 0.0
	env.ssao_enabled = false
	we.environment = env
	world.add_child(we)
