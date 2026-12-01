class_name Mothership
extends Node3D
## Mutterschiff nach der Krönung [V v2 74:30]: Untertasse über dem Lager, grüne Strahlen holen alles hoch.
## Eigenes Modell aus Grundformen. beam_to() fliegt hin und zeigt einen Strahl; depart() fliegt über die Spitze davon.

var _target := Vector3.ZERO
var _beams: Array[MeshInstance3D] = []
var _lights: Array[MeshInstance3D] = []
var _t := 0.0
var departing := false

func _ready() -> void:
	_target = global_position
	var hull := StandardMaterial3D.new()
	hull.albedo_color = Color(0.62, 0.66, 0.7)
	hull.metallic = 0.8
	hull.roughness = 0.3
	var disc := MeshInstance3D.new()
	var dm := CylinderMesh.new()
	dm.top_radius = 7.0
	dm.bottom_radius = 9.5
	dm.height = 1.6
	dm.radial_segments = 48
	disc.mesh = dm
	disc.material_override = hull
	add_child(disc)
	var under := MeshInstance3D.new()
	var um := CylinderMesh.new()
	um.top_radius = 9.5
	um.bottom_radius = 4.0
	um.height = 1.4
	um.radial_segments = 48
	under.mesh = um
	under.position.y = -1.5
	under.material_override = hull
	add_child(under)
	var dome := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 3.6
	sm.height = 3.6
	sm.is_hemisphere = true
	dome.mesh = sm
	dome.position.y = 0.8
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.45, 0.95, 0.6, 0.75)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.emission_enabled = true
	glass.emission = Color(0.3, 1.0, 0.5)
	glass.emission_energy_multiplier = 0.6
	dome.material_override = glass
	add_child(dome)
	var lm := StandardMaterial3D.new()
	lm.albedo_color = Color(0.6, 1.0, 0.6)
	lm.emission_enabled = true
	lm.emission = Color(0.4, 1.0, 0.5)
	lm.emission_energy_multiplier = 3.0
	for i in 12:
		var l := MeshInstance3D.new()
		var lsm := SphereMesh.new()
		lsm.radius = 0.35
		lsm.height = 0.7
		l.mesh = lsm
		l.material_override = lm
		var a := TAU * i / 12.0
		l.position = Vector3(cos(a) * 8.6, -0.6, sin(a) * 8.6)
		add_child(l)
		_lights.append(l)
	var glow := OmniLight3D.new()
	glow.light_color = Color(0.4, 1.0, 0.5)
	glow.light_energy = 4.0
	glow.omni_range = 40.0
	glow.position.y = -3.0
	add_child(glow)

## Fliegt zum Ding und zieht es mit einem grünen Strahl hoch.
func beam_to(pos: Vector3) -> void:
	if departing:
		return
	_target = Vector3(pos.x, maxf(45.0, pos.y + 40.0), pos.z)
	var b := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	var h := maxf(4.0, global_position.y - pos.y)
	cm.top_radius = 2.2
	cm.bottom_radius = 1.0
	cm.height = h
	b.mesh = cm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.4, 1.0, 0.45, 0.45)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	b.material_override = m
	get_parent().add_child(b)
	b.global_position = pos + Vector3(0, h * 0.5, 0)
	var tw := b.create_tween()
	tw.tween_property(m, "albedo_color:a", 0.0, 1.2)
	tw.tween_callback(b.queue_free)

## Abflug: über die Pyramidenspitze, dann steil nach oben davon.
func depart(apex: Vector3) -> void:
	departing = true
	var tw := create_tween()
	tw.tween_property(self, "global_position", apex + Vector3(0, 30, 0), 4.0).set_trans(Tween.TRANS_SINE)
	tw.tween_interval(1.5)
	tw.tween_property(self, "global_position", apex + Vector3(60, 400, -80), 3.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(queue_free)

func _process(delta: float) -> void:
	_t += delta
	rotation.y += delta * 0.4
	for i in _lights.size():
		_lights[i].visible = int(_t * 4.0 + i) % 3 != 0
	if not departing:
		global_position = global_position.lerp(_target + Vector3(0, sin(_t * 1.3) * 0.6, 0), minf(1.0, delta * 0.8))
