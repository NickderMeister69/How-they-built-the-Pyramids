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

static var _detail_tex: NoiseTexture2D
static var _detail_nrm: NoiseTexture2D

## Feine Material-Struktur für alle Gebäude und Figuren (triplanar, geteilt).
static func _detail() -> void:
	if _detail_tex:
		return
	var n := FastNoiseLite.new()
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n.frequency = 0.035
	n.fractal_octaves = 4
	_detail_tex = NoiseTexture2D.new()
	_detail_tex.noise = n
	_detail_tex.seamless = true
	_detail_tex.width = 256
	_detail_tex.height = 256
	var g := Gradient.new()
	g.set_color(0, Color(0.80, 0.80, 0.80))
	g.set_color(1, Color(1.0, 1.0, 1.0))
	_detail_tex.color_ramp = g
	_detail_nrm = NoiseTexture2D.new()
	_detail_nrm.noise = n
	_detail_nrm.seamless = true
	_detail_nrm.width = 256
	_detail_nrm.height = 256
	_detail_nrm.as_normal_map = true
	_detail_nrm.bump_strength = 6.0

## Vorschau-Modell (0.9.24): alle Teile mit einem Material, ohne Kollision, Schatten und Schrift.
static func ghostify(n: Node, m: Material) -> void:
	if n is CollisionObject3D:
		(n as CollisionObject3D).collision_layer = 0
		(n as CollisionObject3D).collision_mask = 0
	if n is GeometryInstance3D:
		(n as GeometryInstance3D).material_override = m
		(n as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if n is Label3D:
		(n as Label3D).visible = false
	for c in n.get_children():
		ghostify(c, m)

static var _stripe_tex := {}

## Kopftuch-Streifen: Farbe und Gold im Wechsel, 4 Paare über die Höhe (Avatar und Shabti).
static func stripes(color: Color) -> ImageTexture:
	var key := color.to_html()
	if _stripe_tex.has(key):
		return _stripe_tex[key]
	var img := Image.create(8, 64, false, Image.FORMAT_RGB8)
	for y in 64:
		var c := Color(0.95, 0.76, 0.25) if (y / 8) % 2 == 1 else color
		for x in 8:
			img.set_pixel(x, y, c)
	var tex := ImageTexture.create_from_image(img)
	_stripe_tex[key] = tex
	return tex

static func mat(c: Color, rough := 0.9, metallic := 0.0) -> StandardMaterial3D:
	_detail()
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metallic
	m.albedo_texture = _detail_tex
	m.normal_enabled = true
	m.normal_texture = _detail_nrm
	m.normal_scale = 0.35
	m.uv1_triplanar = true
	m.uv1_scale = Vector3(1.6, 1.6, 1.6)
	return m

## Glatte Farbe ohne Struktur (UI-nahe Teile, Wimpel).
static func flat_mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.9
	return m

static var _brick_tex: Texture2D
static var _brick_nrm: Texture2D
static var _brick_mats := {}

## Sandstein-Ziegel: poröse Oberfläche, abgerundete Kanten und dunklere Fugen (eigene, prozedurale Textur).
static func _make_brick_textures() -> void:
	var S := 256
	var col := Image.create(S, S, false, Image.FORMAT_RGB8)
	var hgt := Image.create(S, S, false, Image.FORMAT_RGB8)
	var pores := FastNoiseLite.new()
	pores.noise_type = FastNoiseLite.TYPE_CELLULAR
	pores.frequency = 0.06
	pores.cellular_return_type = FastNoiseLite.RETURN_DISTANCE
	var mottle := FastNoiseLite.new()
	mottle.frequency = 0.012
	mottle.fractal_octaves = 3
	for y in S:
		for x in S:
			var e := float(mini(mini(x, S - 1 - x), mini(y, S - 1 - y)))
			var edge := clampf(e / 14.0, 0.0, 1.0)
			edge = edge * edge * (3.0 - 2.0 * edge)
			var p := pores.get_noise_2d(x, y) * 0.5 + 0.5
			var pit := 1.0 - clampf((0.12 - p) * 6.0, 0.0, 0.5)
			var mt := mottle.get_noise_2d(x, y) * 0.07
			var v := (0.82 + 0.16 * edge + mt) * pit
			if x < 10 or y < 10:
				v += 0.04 * (1.0 - edge)
			col.set_pixel(x, y, Color(v, v * 0.985, v * 0.96))
			var hv := 0.35 + 0.65 * edge - (1.0 - pit) * 0.6
			hgt.set_pixel(x, y, Color(hv, hv, hv))
	hgt.bump_map_to_normal_map(5.0)
	col.generate_mipmaps()
	hgt.generate_mipmaps()
	_brick_tex = ImageTexture.create_from_image(col)
	_brick_nrm = ImageTexture.create_from_image(hgt)

static func brick_texture() -> Texture2D:
	if _brick_tex == null:
		_make_brick_textures()
	return _brick_tex

static func brick_normal() -> Texture2D:
	if _brick_nrm == null:
		_make_brick_textures()
	return _brick_nrm

## Ziegelmaterial für BoxMesh: uv1_scale (3, 2) legt die Textur einmal pro Fläche.
static func apply_brick_look(m: StandardMaterial3D) -> void:
	m.albedo_texture = brick_texture()
	m.normal_enabled = true
	m.normal_texture = brick_normal()
	m.normal_scale = 0.8
	m.uv1_scale = Vector3(3, 2, 1)
	m.uv1_triplanar = false

static func brick_material(m: int) -> StandardMaterial3D:
	if _brick_mats.has(m):
		return _brick_mats[m]
	var mt := StandardMaterial3D.new()
	mt.albedo_color = Cfg.mat_color(m)
	var b := Cfg.base_of(m)
	mt.roughness = 0.9 if b < 3 else 0.35
	mt.metallic = 0.6 if b == 4 else 0.0
	apply_brick_look(mt)
	_brick_mats[m] = mt
	return mt

static func noise_mat(c: Color, scale := 40.0) -> StandardMaterial3D:
	var m := mat(c, 1.0)
	m.uv1_scale = Vector3(scale, scale, scale) * 0.02
	return m

# --- Gelände ------------------------------------------------------------------------
static var _dune_noise: FastNoiseLite
static var _ripple_noise: FastNoiseLite

## Geländehöhe: flache Spielfläche, Nilbett, Dünen ringsum.
static func height_at(x: float, z: float) -> float:
	if _dune_noise == null:
		_dune_noise = FastNoiseLite.new()
		_dune_noise.seed = 7
		_dune_noise.frequency = 0.006
		_dune_noise.fractal_octaves = 3
		_ripple_noise = FastNoiseLite.new()
		_ripple_noise.seed = 11
		_ripple_noise.frequency = 0.03
	var out := maxf(maxf(absf(x) - 165.0, z - 175.0), maxf(-140.0 - z, 0.0))
	var dune := (_dune_noise.get_noise_2d(x, z) * 0.5 + 0.5) * 26.0 * smoothstep(0.0, 110.0, out)
	dune += _ripple_noise.get_noise_2d(x, z) * 0.8 * smoothstep(0.0, 40.0, out)
	var d := absf(z - RIVER_Z)
	var h := dune * smoothstep(8.0, 30.0, d)
	if d < 8.0:
		var bed := -1.8
		h = lerpf(bed, h, smoothstep(4.6, 8.0, d))
	return h

static func _sand_material() -> StandardMaterial3D:
	var S := 256
	var col := Image.create(S, S, false, Image.FORMAT_RGB8)
	var hgt := Image.create(S, S, false, Image.FORMAT_RGB8)
	var n := FastNoiseLite.new()
	n.frequency = 0.02
	n.fractal_octaves = 3
	var g := FastNoiseLite.new()
	g.noise_type = FastNoiseLite.TYPE_VALUE
	g.frequency = 0.9
	for y in S:
		for x in S:
			var warp := n.get_noise_2d(x, y) * 18.0
			var rip := sin((y + warp) * TAU / 16.0) * 0.5 + 0.5
			var grain := g.get_noise_2d(x, y) * 0.5 + 0.5
			var v := 0.92 + 0.025 * rip + 0.06 * grain + n.get_noise_2d(x * 0.5, y * 0.5) * 0.05
			col.set_pixel(x, y, Color(v, v, v))
			var hv := rip * 0.55 + grain * 0.45
			hgt.set_pixel(x, y, Color(hv, hv, hv))
	hgt.bump_map_to_normal_map(2.0)
	col.generate_mipmaps()
	hgt.generate_mipmaps()
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.94, 0.72, 0.45)
	m.albedo_texture = ImageTexture.create_from_image(col)
	m.normal_enabled = true
	m.normal_texture = ImageTexture.create_from_image(hgt)
	m.normal_scale = 0.35
	m.roughness = 0.95
	m.vertex_color_use_as_albedo = true
	m.uv1_scale = Vector3(1, 1, 1)
	return m

## Geländenetz mit feinerer Auflösung am Nil; Kollision als Dreiecksnetz.
static func _terrain(parent: Node3D) -> void:
	var xs := []
	var x := -460.0
	while x <= 460.0:
		xs.append(x)
		x += 6.0 if absf(x) > 180.0 else 4.0
	var zs := []
	var z := -460.0
	while z <= 460.0:
		zs.append(z)
		var near_river := absf(z - RIVER_Z) < 14.0
		z += 1.0 if near_river else (4.0 if z > -150.0 and z < 190.0 else 6.0)
	var tint := FastNoiseLite.new()
	tint.seed = 3
	tint.frequency = 0.02
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nx := xs.size()
	var nz := zs.size()
	for j in nz:
		for i in nx:
			var px: float = xs[i]
			var pz: float = zs[j]
			var h := height_at(px, pz)
			var t := tint.get_noise_2d(px, pz) * 0.06
			var wet := clampf(1.0 - (absf(pz - RIVER_Z) - 4.0) / 6.0, 0.0, 1.0)
			var c := Color(1.0 + t, 1.0 + t * 0.9, 1.0 + t * 0.6).lerp(Color(0.55, 0.42, 0.30), wet)
			st.set_color(c)
			st.set_uv(Vector2(px, pz) * 0.12)
			st.add_vertex(Vector3(px, h, pz))
	for j in nz - 1:
		for i in nx - 1:
			var a := j * nx + i
			st.add_index(a)
			st.add_index(a + 1)
			st.add_index(a + nx)
			st.add_index(a + 1)
			st.add_index(a + nx + 1)
			st.add_index(a + nx)
	st.generate_normals()
	var mesh := st.commit()
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = _sand_material()
	var body := StaticBody3D.new()
	body.collision_layer = L_WORLD
	body.collision_mask = 0
	var cs := CollisionShape3D.new()
	cs.shape = mesh.create_trimesh_shape()
	body.add_child(cs)
	body.add_child(mi)
	parent.add_child(body)

const WATER_SHADER := """
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;
uniform vec4 deep : source_color = vec4(0.07, 0.36, 0.42, 1.0);
uniform vec4 shallow : source_color = vec4(0.20, 0.56, 0.58, 1.0);
uniform sampler2D n1 : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D n2 : hint_normal, filter_linear_mipmap, repeat_enable;
varying vec3 wpos;
void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX.y += sin(wpos.x * 0.35 + TIME * 1.2) * 0.03 + cos(wpos.z * 0.5 + TIME) * 0.02;
}
void fragment() {
	vec2 uv = wpos.xz * 0.05;
	vec3 a = texture(n1, uv + vec2(TIME * 0.035, TIME * 0.01)).rgb;
	vec3 b = texture(n2, uv * 1.9 + vec2(TIME * 0.05, -TIME * 0.015)).rgb;
	NORMAL_MAP = normalize(mix(a, b, 0.5));
	NORMAL_MAP_DEPTH = 0.7;
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);
	float edge = clamp(abs(wpos.z + 112.0) / 6.0, 0.0, 1.0);
	ALBEDO = mix(deep.rgb, shallow.rgb, edge * 0.7) + vec3(fres * 0.06);
	ROUGHNESS = 0.05;
	SPECULAR = 0.65;
	ALPHA = mix(0.82, 0.96, fres);
}
"""

static func _water(parent: Node3D) -> void:
	var pm := PlaneMesh.new()
	pm.size = Vector2(920, RIVER_W + 1.5)
	pm.subdivide_width = 160
	pm.subdivide_depth = 4
	var mi := MeshInstance3D.new()
	mi.mesh = pm
	var sh := Shader.new()
	sh.code = WATER_SHADER
	var m := ShaderMaterial.new()
	m.shader = sh
	for k in ["n1", "n2"]:
		var nt := NoiseTexture2D.new()
		var nn := FastNoiseLite.new()
		nn.frequency = 0.02 if k == "n1" else 0.035
		nn.seed = 21 if k == "n1" else 42
		nt.noise = nn
		nt.seamless = true
		nt.as_normal_map = true
		nt.bump_strength = 4.0
		nt.width = 256
		nt.height = 256
		m.set_shader_parameter(k, nt)
	mi.material_override = m
	mi.position = Vector3(0, -0.45, RIVER_Z)
	parent.add_child(mi)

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

## Liegt (x, z) auf der Grundfläche der Pyramide (plus Rand in m)?
static func in_pyramid_area(layout: PyramidLayout, x: float, z: float, margin := 0.0) -> bool:
	var half := layout.base_side * Cfg.BRICK * 0.5 + margin
	return absf(x - layout.center.x) < half and absf(z - layout.center.z) < half

static func build(world: Node3D, layout: PyramidLayout = null) -> void:
	_lighting(world)
	var env := Node3D.new()
	env.name = "Environment"
	world.add_child(env)
	# Gelände mit Dünen und Nilbett, animierter Nil
	_terrain(env)
	_water(env)
	# Fundamentfläche der Pyramide
	var found := mat(Color(0.78, 0.64, 0.44))
	if layout:
		var base := layout.base_side
		box(env, Vector3(base * Cfg.BRICK + 2, 0.04, base * Cfg.BRICK + 2), layout.center + Vector3(0, 0.02, 0), found)
	# Lehmhaufen am Ufer (Interaktion: Lehm schöpfen)
	var clay := mat(Color(0.40, 0.27, 0.17), 0.6)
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
		sm.radial_segments = 20
		sm.rings = 10
		mi.mesh = sm
		mi.material_override = clay
		mi.scale = Vector3(1.35, 0.85, 1.05)
		mi.position.y = -0.05
		for b in 2:
			var lump := MeshInstance3D.new()
			var lm := SphereMesh.new()
			lm.radius = 0.6
			lm.height = 0.9
			lm.radial_segments = 12
			lm.rings = 6
			lump.mesh = lm
			lump.material_override = clay
			lump.position = Vector3(-0.8 + b * 1.5, 0.35 + b * 0.1, randf_range(-0.4, 0.4))
			pile.add_child(lump)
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
	signpost(env, Vector3(-12.5, 0, -76.5), "FITNESSSTUDIO", PI * 0.5)   # direkt am Fitnessstudio (Hantelbank, Sonnensegel, Laufband)
	signpost(env, Vector3(0, 0, -72), "PYRAMIDE", PI * 0.5)
	signpost(env, Vector3(-6, 0, -98), "TONGRUBE", 0.0)
	# Palmen, Büsche und Felsen entlang des Flusses
	var rng := RandomNumberGenerator.new()
	rng.seed = 1234
	for k in 90:
		var side := 1.0 if k % 2 == 0 else -1.0
		var px := rng.randf_range(-260, 260)
		var pz := RIVER_Z + side * rng.randf_range(8, 34)
		if side > 0 and absf(px) < 45:
			continue
		_palm(env, Vector3(px, height_at(px, pz), pz), rng)
	for k in 70:
		var px := rng.randf_range(-250, 250)
		var pz := RIVER_Z + (1.0 if rng.randf() < 0.5 else -1.0) * rng.randf_range(7, 26)
		if absf(px) < 40 and pz > RIVER_Z:
			continue
		_shrub(env, Vector3(px, height_at(px, pz), pz), rng)
	for k in 60:
		var a := rng.randf() * TAU
		var r := rng.randf_range(120, 300)
		var px := cos(a) * r
		var pz := sin(a) * r
		if absf(pz - RIVER_Z) < 10.0 or (absf(px) < 90 and pz > -100 and pz < 90):
			continue
		if layout and in_pyramid_area(layout, px, pz, 8.0):   # 0.9.69: Große Pyramide reicht über die alte Sperrzone hinaus
			continue
		_rock(env, Vector3(px, height_at(px, pz), pz), rng.randf_range(0.6, 2.4), rng)
	# Tafelberge am Horizont
	var mesa := mat(Color(0.80, 0.58, 0.38), 1.0)
	for k in 18:
		var a := TAU * k / 18.0 + rng.randf_range(-0.1, 0.1)
		var r := rng.randf_range(380, 440)
		var w := rng.randf_range(25, 60)
		var hh := rng.randf_range(18, 40)
		var m2 := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = w * 0.75
		cm.bottom_radius = w
		cm.height = hh
		cm.radial_segments = 7
		cm.rings = 1
		m2.mesh = cm
		m2.material_override = mesa
		m2.position = Vector3(cos(a) * r, hh * 0.5 + height_at(cos(a) * r, sin(a) * r) - 4.0, sin(a) * r)
		m2.rotation.y = rng.randf() * TAU
		m2.scale = Vector3(1.0, 1.0, rng.randf_range(0.5, 0.9))
		env.add_child(m2)

static func _rock(parent: Node3D, pos: Vector3, s: float, rng: RandomNumberGenerator) -> void:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = s
	sm.height = s * 1.3
	sm.radial_segments = 7
	sm.rings = 4
	mi.mesh = sm
	mi.material_override = mat(Color(0.62, 0.46, 0.32).lerp(Color(0.75, 0.60, 0.42), rng.randf()), 1.0)
	mi.position = pos + Vector3(0, s * 0.15, 0)
	mi.rotation = Vector3(rng.randf_range(-0.3, 0.3), rng.randf() * TAU, rng.randf_range(-0.3, 0.3))
	mi.scale = Vector3(rng.randf_range(1.0, 1.6), rng.randf_range(0.5, 0.9), rng.randf_range(0.8, 1.3))
	parent.add_child(mi)

static func _shrub(parent: Node3D, pos: Vector3, rng: RandomNumberGenerator) -> void:
	var root := Node3D.new()
	root.position = pos
	parent.add_child(root)
	var g := mat(Color(0.32, 0.50, 0.20).lerp(Color(0.50, 0.58, 0.25), rng.randf()), 0.9)
	for i in rng.randi_range(3, 5):
		var mi := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = rng.randf_range(0.4, 0.8)
		sm.height = sm.radius * 1.6
		sm.radial_segments = 8
		sm.rings = 5
		mi.mesh = sm
		mi.material_override = g
		mi.position = Vector3(rng.randf_range(-0.6, 0.6), sm.radius * 0.6, rng.randf_range(-0.6, 0.6))
		root.add_child(mi)

## Breite eines Schildtexts in Metern (damit nichts abgeschnitten wird).
static func text_width(text: String, font_size: int, pixel_size: float) -> float:
	return ThemeDB.fallback_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x * pixel_size

## Holzschild mit Rahmen und Text auf beiden Seiten. Die Breite richtet sich nach dem Text.
static func sign_board(parent: Node3D, center: Vector3, text: String, yaw := 0.0, font_size := 64, pixel_size := 0.0048) -> Node3D:
	var root := Node3D.new()
	root.position = center
	root.rotation.y = yaw
	parent.add_child(root)
	var w := text_width(text, font_size, pixel_size) + 0.5
	var h := font_size * pixel_size * 1.6
	box(root, Vector3(w, h, 0.08), Vector3.ZERO, mat(Color(0.86, 0.75, 0.53)))
	var frame := mat(Color(0.48, 0.32, 0.18))
	for y in [-h * 0.5, h * 0.5]:
		box(root, Vector3(w + 0.08, 0.07, 0.12), Vector3(0, y, 0), frame)
	for x in [-w * 0.5, w * 0.5]:
		box(root, Vector3(0.07, h + 0.08, 0.12), Vector3(x, 0, 0), frame)
	for side in [1, -1]:
		var l := Label3D.new()
		l.text = text
		l.font_size = font_size
		l.pixel_size = pixel_size
		l.modulate = Color(0.28, 0.17, 0.08)
		l.outline_size = 0
		l.position = Vector3(0, 0, 0.05 * side)
		l.rotation.y = 0.0 if side == 1 else PI
		root.add_child(l)
	return root

static func signpost(parent: Node3D, pos: Vector3, text: String, yaw: float) -> void:
	box(parent, Vector3(0.18, 3.0, 0.18), pos + Vector3(0, 1.5, 0), mat(Color(0.45, 0.3, 0.18)))
	var w := text_width(text, 64, 0.0048) + 0.5
	# Schild hängt rechts neben dem Pfosten, ohne ihn zu verdecken
	sign_board(parent, pos + Vector3(0.15 + w * 0.5, 0, 0).rotated(Vector3.UP, yaw) + Vector3(0, 2.55, 0), text, yaw)

static func _palm(parent: Node3D, pos: Vector3, rng: RandomNumberGenerator) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = rng.randf() * TAU
	parent.add_child(root)
	var h := rng.randf_range(5.0, 9.0)
	var lean := rng.randf_range(0.04, 0.16)
	var bark := mat(Color(0.52, 0.38, 0.24), 1.0)
	var ring := mat(Color(0.42, 0.30, 0.18), 1.0)
	var segs := 7
	var top := Vector3.ZERO
	for i in segs:
		var t := float(i) / segs
		var seg := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = lerpf(0.24, 0.16, t + 1.0 / segs)
		cm.bottom_radius = lerpf(0.26, 0.17, t)
		cm.height = h / segs
		cm.radial_segments = 10
		seg.mesh = cm
		seg.material_override = bark if i % 2 == 0 else ring
		var bend := lean * t * t * h
		seg.position = Vector3(bend, h / segs * (i + 0.5), 0)
		seg.rotation.z = -lean * t * 2.0
		root.add_child(seg)
		top = Vector3(lean * h, h, 0)
	var leaf_mat := mat(Color(0.26, 0.50, 0.18).lerp(Color(0.40, 0.58, 0.20), rng.randf()), 0.8)
	var n_fronds := rng.randi_range(8, 10)
	for j in n_fronds:
		var frond := Node3D.new()
		frond.position = top
		frond.rotation = Vector3(0, TAU * j / n_fronds + rng.randf_range(-0.2, 0.2), 0)
		root.add_child(frond)
		var tilt := rng.randf_range(-0.5, -0.1)
		var p := Vector3.ZERO
		var length := rng.randf_range(2.6, 3.6)
		for k in 4:
			var leaf := MeshInstance3D.new()
			var bm := BoxMesh.new()
			var w := lerpf(0.9, 0.25, k / 3.0)
			bm.size = Vector3(w, 0.04, length / 4.0 + 0.1)
			leaf.mesh = bm
			leaf.material_override = leaf_mat
			var ang := tilt + k * 0.32
			var dir := Vector3(0, -sin(ang), cos(ang))
			leaf.position = p + dir * length / 8.0
			leaf.rotation.x = ang
			frond.add_child(leaf)
			p += dir * length / 4.0
	for c in 3:
		var nut := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.14
		sm.height = 0.28
		nut.mesh = sm
		nut.material_override = mat(Color(0.35, 0.25, 0.12))
		nut.position = top + Vector3(cos(c * 2.1) * 0.18, -0.25, sin(c * 2.1) * 0.18)
		root.add_child(nut)

static func _lighting(world: Node3D) -> void:
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-48, -35, 0)
	sun.light_energy = 1.25
	sun.light_color = Color(1.0, 0.93, 0.80)
	sun.light_angular_distance = 0.6
	sun.shadow_enabled = _shadows() > 0
	sun.shadow_blur = 1.2
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.directional_shadow_max_distance = 160.0 if _shadows() > 1 else 70.0
	world.add_child(sun)
	var we := WorldEnvironment.new()
	var env := Environment.new()
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.22, 0.46, 0.80)
	sm.sky_horizon_color = Color(0.80, 0.80, 0.78)
	sm.sky_curve = 0.12
	sm.ground_horizon_color = Color(0.84, 0.74, 0.58)
	sm.ground_bottom_color = Color(0.62, 0.50, 0.36)
	sm.sun_angle_max = 25.0
	sm.sun_curve = 0.12
	sky.sky_material = sm
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.7
	env.ambient_light_sky_contribution = 0.85
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.0
	env.tonemap_white = 6.0
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.12
	env.adjustment_contrast = 1.04
	env.glow_enabled = _shadows() > 0
	env.glow_intensity = 0.35
	env.glow_bloom = 0.04
	env.glow_hdr_threshold = 1.2
	env.ssao_enabled = _shadows() > 0
	env.ssao_radius = 1.4
	env.ssao_intensity = 1.6
	env.ssao_power = 1.4
	env.fog_enabled = true
	env.fog_light_color = Color(0.90, 0.82, 0.68)
	env.fog_density = 0.0016
	env.fog_aerial_perspective = 0.6
	env.fog_sky_affect = 0.25
	env.fog_height = 6.0
	env.fog_height_density = 0.02
	we.environment = env
	we.name = "WorldEnv"
	world.add_child(we)
	apply_graphics(world)

## Grafikqualität live anwenden (Einstellungen → Grafik). „Realistisch“ nutzt indirektes Licht im Bildraum (SSIL),
## Spiegelungen (SSR) auf dem Nil, Volumennebel mit Sonnenstrahlen, feinere Schatten und Kontaktschatten.
static func _shadows() -> int:
	var S = (Engine.get_main_loop() as SceneTree).root.get_node_or_null("Settings")
	return int(S.shadows) if S else 2

static func apply_graphics(world: Node) -> void:
	var we: WorldEnvironment = world.get_node_or_null("WorldEnv")
	var sun: DirectionalLight3D = world.get_node_or_null("Sun")
	if we == null or sun == null:
		return
	var env := we.environment
	var S = world.get_node_or_null("/root/Settings")   # Autoload (über den Baum, damit Test-Skripte ohne Autoload kompilieren)
	if S == null:
		return
	var real: bool = S.quality >= 1 and S.shadows > 0
	env.ssao_enabled = S.shadows > 0
	env.ssao_radius = 1.0 if real else 1.4
	env.ssao_intensity = 2.0 if real else 1.6
	env.ssao_detail = 0.8 if real else 0.5
	env.ssil_enabled = real
	env.ssil_radius = 6.0
	env.ssil_intensity = 0.9
	env.ssr_enabled = real
	env.ssr_max_steps = 48
	env.ssr_fade_in = 0.15
	env.ssr_fade_out = 2.0
	env.volumetric_fog_enabled = real
	env.volumetric_fog_density = 0.0035
	env.volumetric_fog_albedo = Color(0.95, 0.86, 0.72)
	env.volumetric_fog_anisotropy = 0.6
	env.volumetric_fog_length = 120.0
	env.volumetric_fog_sky_affect = 0.15
	env.fog_enabled = not real
	env.sdfgi_enabled = real and S.sdfgi
	env.sdfgi_use_occlusion = true
	env.sdfgi_cascades = 4
	env.sdfgi_min_cell_size = 0.4
	env.sdfgi_energy = 0.9
	env.tonemap_mode = Environment.TONE_MAPPER_AGX if real else Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.1 if real else 1.0
	env.adjustment_saturation = 1.05 if real else 1.12
	env.adjustment_contrast = 1.08 if real else 1.04
	env.glow_enabled = S.shadows > 0
	env.glow_intensity = 0.45 if real else 0.35
	env.glow_bloom = 0.06 if real else 0.04
	sun.shadow_enabled = S.shadows > 0
	sun.light_energy = 1.6 if real else 1.25
	sun.light_volumetric_fog_energy = 1.4
	sun.shadow_blur = 0.8 if real else 1.2
	sun.directional_shadow_max_distance = (200.0 if real else 160.0) if S.shadows > 1 else 70.0
	RenderingServer.directional_shadow_atlas_set_size(8192 if real and S.shadows > 1 else 4096, true)
	RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH if real else RenderingServer.SHADOW_QUALITY_SOFT_LOW)
	RenderingServer.environment_set_ssao_quality(RenderingServer.ENV_SSAO_QUALITY_HIGH if real else RenderingServer.ENV_SSAO_QUALITY_MEDIUM, true, 0.5, 2, 50, 300)
