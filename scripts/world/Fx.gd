class_name Fx
## Kleine Partikeleffekte (CPU-Partikel, laufen auf jeder Grafikkarte):
## Staub beim Setzen von Ziegeln, Rauch aus Öfen und Tiegel, Glitzern bei Gold.

static var _soft: GradientTexture2D

## Weicher, runder Punkt als Textur (Rauch/Staub sollen nicht eckig aussehen).
static func _soft_tex() -> GradientTexture2D:
	if _soft == null:
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 1))
		g.set_color(1, Color(1, 1, 1, 0))
		g.add_point(0.45, Color(1, 1, 1, 0.6))
		_soft = GradientTexture2D.new()
		_soft.gradient = g
		_soft.fill = GradientTexture2D.FILL_RADIAL
		_soft.fill_from = Vector2(0.5, 0.5)
		_soft.fill_to = Vector2(1.0, 0.5)
		_soft.width = 64
		_soft.height = 64
	return _soft

static func _quad(size: float, color: Color, additive := false) -> QuadMesh:
	var q := QuadMesh.new()
	q.size = Vector2(size, size)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.vertex_color_use_as_albedo = true
	m.albedo_color = color
	m.albedo_texture = _soft_tex()
	if additive:
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	q.material = m
	return q

static func _fade_ramp(a0: float) -> Gradient:
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, a0))
	g.set_color(1, Color(1, 1, 1, 0))
	return g

## Staubwolke, z. B. beim Setzen eines Ziegels. Räumt sich selbst auf.
## Ziegel fliegt auf einer Wurfparabel (Tribok); mit Taube darüber, wenn pigeon (Taubenschlag)
static func fly_brick(parent: Node, from: Vector3, to: Vector3, mat: int, t: float, pigeon := false) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var n := Node3D.new()
	parent.add_child(n)
	n.global_position = from
	var b := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3.ONE * Cfg.BRICK * 0.55
	b.mesh = bm
	b.material_override = WorldBuilder.brick_material(mat)
	n.add_child(b)
	if pigeon:
		var bird := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.35
		sm.height = 0.5
		bird.mesh = sm
		var wm := StandardMaterial3D.new()
		wm.albedo_color = Color(0.92, 0.92, 0.95)
		bird.material_override = wm
		bird.position.y = 1.1
		n.add_child(bird)
		for side in [-1.0, 1.0]:
			var wing := MeshInstance3D.new()
			var wb := BoxMesh.new()
			wb.size = Vector3(0.7, 0.05, 0.3)
			wing.mesh = wb
			wing.material_override = wm
			wing.position = Vector3(side * 0.45, 1.15, 0)
			n.add_child(wing)
	var peak := maxf(from.y, to.y) + (3.0 if pigeon else 8.0)
	var tw := n.create_tween()
	tw.tween_method(func(k: float):
		var p := from.lerp(to, k)
		p.y = lerpf(lerpf(from.y, peak, k), lerpf(peak, to.y, k), k)
		n.global_position = p
		b.rotation.x = k * TAU * (0.2 if pigeon else 1.5), 0.0, 1.0, t)
	tw.tween_callback(n.queue_free)

static func dust(parent: Node, pos: Vector3, color := Color(0.86, 0.76, 0.58)) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.explosiveness = 0.9
	p.amount = 14
	p.lifetime = 0.9
	p.mesh = _quad(0.5, color)
	p.direction = Vector3.UP
	p.spread = 80.0
	p.initial_velocity_min = 1.2
	p.initial_velocity_max = 2.6
	p.gravity = Vector3(0, -2.0, 0)
	p.damping_min = 2.0
	p.damping_max = 3.0
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.4
	p.color_ramp = _fade_ramp(0.7)
	parent.add_child(p)
	p.global_position = pos
	p.emitting = true
	p.get_tree().create_timer(1.5).timeout.connect(p.queue_free)

## Dauerhafter Rauch aus einem Schornstein. emitting steuert der Aufrufer.
static func smoke(parent: Node3D, pos: Vector3, dark := false) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = 18
	p.lifetime = 3.0
	p.mesh = _quad(0.6, Color(0.35, 0.33, 0.32) if dark else Color(0.85, 0.83, 0.80))
	p.direction = Vector3.UP
	p.spread = 12.0
	p.initial_velocity_min = 0.6
	p.initial_velocity_max = 1.0
	p.gravity = Vector3(0.25, 0.3, 0.0)   # leichter Wind
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.0
	var sc := Curve.new()
	sc.add_point(Vector2(0, 0.5))
	sc.add_point(Vector2(1, 2.2))
	p.scale_amount_curve = sc
	p.color_ramp = _fade_ramp(0.55)
	p.position = pos
	parent.add_child(p)
	return p

## Goldglitzern über einem Objekt. emitting steuert der Aufrufer.
static func sparkle(parent: Node3D, pos: Vector3, radius := 0.6) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = 10
	p.lifetime = 1.2
	p.mesh = _quad(0.12, Color(1.0, 0.88, 0.4), true)
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = radius
	p.direction = Vector3.UP
	p.spread = 30.0
	p.initial_velocity_min = 0.2
	p.initial_velocity_max = 0.5
	p.gravity = Vector3.ZERO
	p.color_ramp = _fade_ramp(1.0)
	p.position = pos
	parent.add_child(p)
	return p

## Sprechblase über einer Figur (alle sehen sie), verschwindet nach ein paar Sekunden.
static func bubble(owner: Node3D, text: String, height := 2.7) -> void:
	var old := owner.get_node_or_null("Bubble")
	if old:
		old.name = "BubbleOld"
		old.queue_free()
	var l := Label3D.new()
	l.name = "Bubble"
	l.text = text
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = false
	l.font_size = 48
	l.pixel_size = 0.006
	l.outline_size = 14
	l.modulate = Color(1, 0.97, 0.88)
	l.outline_modulate = Color(0.25, 0.17, 0.08)
	l.position = Vector3(0, height, 0)
	owner.add_child(l)
	var tw := l.create_tween()
	tw.tween_property(l, "position:y", height + 0.35, 0.25)
	tw.tween_interval(2.2)
	tw.tween_property(l, "modulate:a", 0.0, 0.6)
	tw.parallel().tween_property(l, "outline_modulate:a", 0.0, 0.6)
	tw.tween_callback(l.queue_free)
