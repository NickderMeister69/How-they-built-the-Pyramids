class_name PowerRenderer
extends Node3D
## Darstellung der Wellenleitungen [V]: Holzwellen mit blauen Bändern und Seilwicklung auf Böcken,
## Getriebekästen, Wellenaufsätze und Tempo-Zahnräder. Drehteile drehen sich mit WorldState.power.

const WOOD := Color(0.60, 0.42, 0.24)
const WOOD_DARK := Color(0.40, 0.27, 0.15)
const BLUE := Color(0.16, 0.30, 0.70)
const ROPE := Color(0.86, 0.76, 0.52)
const H := 1.25                  # Achshöhe über der Feldoberfläche

var world: World
var pieces := {}                 # key -> StaticBody3D
var _spinners := {}              # key -> [Node3D, achse]

func setup(p_world: World) -> void:
	world = p_world
	for n in pieces.values():
		n.queue_free()
	pieces.clear()
	_spinners.clear()
	for k in world.state.shafts:
		add_piece(k)

func add_piece(k: int) -> void:
	remove_piece(k)
	if not world.state.shafts.has(k):
		return
	var t: Dictionary = world.state.shafts[k]
	var body := StaticBody3D.new()
	body.collision_layer = WorldBuilder.L_INTERACT
	body.collision_mask = 0
	body.set_meta("kind", "shaft")
	body.set_meta("skey", k)
	body.position = BeltSim.tile_center(world.state, k)
	body.rotation.y = BeltRenderer.dir_yaw(int(t.d))
	add_child(body)
	pieces[k] = body
	var W := Cfg.BRICK
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	cs.shape = shape
	body.add_child(cs)
	match str(t.t):
		"welle":
			_stand(body)
			var spin := Node3D.new()
			spin.position = Vector3(0, H, 0)
			body.add_child(spin)
			_shaft(spin, W)
			_spinners[k] = [spin, Vector3(0, 0, 1)]
			shape.size = Vector3(0.6, 0.6, W)
			cs.position = Vector3(0, H, 0)
		"getriebe":
			BeltRenderer._box(body, Vector3(1.3, 1.3, 1.3), Vector3(0, H, 0), WOOD_DARK)
			for a in 4:
				var f := Node3D.new()
				f.rotation.y = a * PI * 0.5
				body.add_child(f)
				BeltRenderer._box(f, Vector3(1.0, 0.12, 0.06), Vector3(0, H + 0.45, 0.66), WOOD)
				BeltRenderer._box(f, Vector3(1.0, 0.12, 0.06), Vector3(0, H - 0.45, 0.66), WOOD)
			var gear := Node3D.new()
			gear.position = Vector3(0, H + 0.7, 0)
			body.add_child(gear)
			_cog(gear, 0.45, Color(0.55, 0.45, 0.30))
			_spinners[k] = [gear, Vector3(0, 1, 0)]
			shape.size = Vector3(1.3, 1.3, 1.3)
			cs.position = Vector3(0, H, 0)
		"tempo":
			# rötlicher Holzkäfig mit zwei Zahnrädern [V]
			var cage := Color(0.62, 0.30, 0.20)
			for x in [-0.65, 0.65]:
				for y in [H - 0.65, H + 0.65]:
					BeltRenderer._box(body, Vector3(0.12, 0.12, 1.4), Vector3(x, y, 0), cage)
			for z in [-0.65, 0.65]:
				for x in [-0.65, 0.65]:
					BeltRenderer._box(body, Vector3(0.12, 1.4, 0.12), Vector3(x, H, z), cage)
			BeltRenderer._box(body, Vector3(1.5, 0.1, 1.5), Vector3(0, 0.05, 0), WOOD_DARK)
			var g1 := Node3D.new()
			g1.position = Vector3(0, H, -0.3)
			body.add_child(g1)
			_cog(g1, 0.5, Color(0.55, 0.45, 0.30), true)
			var g2 := Node3D.new()
			g2.position = Vector3(0, H, 0.3)
			body.add_child(g2)
			_cog(g2, 0.3, Color(0.70, 0.58, 0.36), true)
			_shaft(g1, 0.9, false)
			_spinners[k] = [g2, Vector3(0, 0, 1)]
			var l := Label3D.new()
			l.text = PowerSim.ratio_text(float(t.get("r", 2.0)))
			l.font_size = 72
			l.pixel_size = 0.006
			l.outline_size = 10
			l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			l.position = Vector3(0, H + 1.1, 0)
			body.add_child(l)
			shape.size = Vector3(1.4, 1.4, 1.4)
			cs.position = Vector3(0, H, 0)
		"wellenaufsatz":
			# Bock vor der Stufe, Welle steigt schräg zur nächsten Stufe hinauf
			BeltRenderer._box(body, Vector3(0.3, H + W * 0.5, 0.3), Vector3(0, (H + W * 0.5) * 0.5, 0), WOOD_DARK)
			var incl := Node3D.new()
			incl.position = Vector3(0, H + W * 0.5, 0)
			incl.rotation.x = -atan2(W, W)
			body.add_child(incl)
			var spin := Node3D.new()
			incl.add_child(spin)
			_shaft(spin, W * 1.414)
			_spinners[k] = [spin, Vector3(0, 0, 1)]
			shape.size = Vector3(0.6, W + 1.0, W)
			cs.position = Vector3(0, H + W * 0.5, 0)

func remove_piece(k: int) -> void:
	if pieces.has(k):
		pieces[k].queue_free()
		pieces.erase(k)
	_spinners.erase(k)

## Holzbock unter der Welle.
static func _stand(parent: Node3D) -> void:
	for x in [-0.32, 0.32]:
		var leg := BeltRenderer._box(parent, Vector3(0.1, H + 0.2, 0.1), Vector3(x, H * 0.5, 0), WOOD_DARK)
		leg.rotation.z = x * 0.6
	BeltRenderer._box(parent, Vector3(0.7, 0.1, 0.25), Vector3(0, H - 0.3, 0), WOOD_DARK)

## Welle entlang lokaler Z-Achse mit blauen Bändern und Seilwicklung.
static func _shaft(parent: Node3D, length: float, deco := true) -> void:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.2
	cm.bottom_radius = 0.2
	cm.height = length
	cm.radial_segments = 8
	mi.mesh = cm
	mi.material_override = WorldBuilder.mat(WOOD)
	mi.rotation.x = PI * 0.5
	parent.add_child(mi)
	if not deco:
		return
	for z in [-0.3, 0.3]:
		var b := MeshInstance3D.new()
		var bm := CylinderMesh.new()
		bm.top_radius = 0.23
		bm.bottom_radius = 0.23
		bm.height = 0.1
		bm.radial_segments = 8
		b.mesh = bm
		b.material_override = WorldBuilder.mat(BLUE)
		b.rotation.x = PI * 0.5
		b.position.z = z * length
		parent.add_child(b)
	var r := MeshInstance3D.new()
	var rm := CylinderMesh.new()
	rm.top_radius = 0.24
	rm.bottom_radius = 0.24
	rm.height = 0.3
	rm.radial_segments = 8
	r.mesh = rm
	r.material_override = WorldBuilder.mat(ROPE)
	r.rotation.x = PI * 0.5
	parent.add_child(r)
	# Markierung, damit die Drehung sichtbar ist
	var k := MeshInstance3D.new()
	var km := BoxMesh.new()
	km.size = Vector3(0.08, 0.06, length * 0.9)
	k.mesh = km
	k.material_override = WorldBuilder.mat(Color(0.95, 0.76, 0.25))
	k.position = Vector3(0, 0.2, 0)
	parent.add_child(k)

## Zahnrad: Scheibe mit Zähnen (Achse lokal Y, bei vertical=true lokal Z).
static func _cog(parent: Node3D, r: float, c: Color, vertical := false) -> void:
	var root := Node3D.new()
	if vertical:
		root.rotation.x = PI * 0.5
	parent.add_child(root)
	var disc := MeshInstance3D.new()
	var dm := CylinderMesh.new()
	dm.top_radius = r
	dm.bottom_radius = r
	dm.height = 0.12
	dm.radial_segments = 16
	disc.mesh = dm
	disc.material_override = WorldBuilder.mat(c)
	root.add_child(disc)
	var n := int(8 + r * 12)
	for i in n:
		var a := TAU * i / n
		var tooth := MeshInstance3D.new()
		var tm := BoxMesh.new()
		tm.size = Vector3(0.1, 0.12, 0.14)
		tooth.mesh = tm
		tooth.material_override = WorldBuilder.mat(c.darkened(0.2))
		tooth.position = Vector3(cos(a) * (r + 0.05), 0, sin(a) * (r + 0.05))
		tooth.rotation.y = -a
		root.add_child(tooth)

func _process(delta: float) -> void:
	if world == null or world.state == null or _spinners.is_empty():
		return
	var rpms: Dictionary = world.state.power.get("s", {})
	for k in _spinners:
		var rpm := float(rpms.get(k, 0.0))
		if rpm > 0.0:
			var sp: Array = _spinners[k]
			(sp[0] as Node3D).rotate_object_local(sp[1], rpm / 60.0 * TAU * delta)
