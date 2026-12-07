class_name WorldObjectView
extends StaticBody3D
## Sichtbare Darstellung eines platzierbaren Objekts. Die Logik liegt in WorldState;
## diese Klasse zeigt den Zustand an und liefert den Fadenkreuz-Tooltip (tip()).

var oid := 0
var type := ""
var data := {}
var world: World
var _fills: Array[MeshInstance3D] = []
var _blade: Node3D
var _stack_root: Node3D
var _monument_body: Node3D
var _mats: Array[Node3D] = []   # Gebetsmatten vor dem Monument (sichtbar je nach Stufe)
const MONUMENT_HEIGHT := {"obelisk": 21.0, "anubis": 9.0, "tempel": 8.0, "sphinx": 7.0, "koloss": 14.0}
var _hopper_fill: MeshInstance3D
var _barbell: Node3D
var _slats: Array[MeshInstance3D] = []
var _hut_fan: Node3D
var _boat: Node3D
var _rep := 0.0
var _smoke: CPUParticles3D
var _glitter: CPUParticles3D

const WOOD := Color(0.62, 0.42, 0.24)
const WOOD_DARK := Color(0.42, 0.28, 0.16)
const BLUE := Color(0.16, 0.30, 0.70)
const GOLD := Color(0.95, 0.76, 0.25)
const CLAY_WET := Color(0.40, 0.28, 0.18)

func setup(p_oid: int, d: Dictionary, p_world: World) -> void:
	oid = p_oid
	type = d.type
	world = p_world
	collision_layer = WorldBuilder.L_WORLD | WorldBuilder.L_INTERACT
	collision_mask = 0
	set_meta("kind", "object")
	set_meta("oid", oid)
	match type:
		"rack": _build_rack()
		"fan": _build_fan()
		"hopper": _build_hopper()
		"crate": _build_crate()
		"lager": _build_lager()
		"basar": _build_basar()
		"hantelbank": _build_bench()
		"laufband": _build_treadmill()
		"sonnensegel": _build_sail()
		"schattenhuette": _build_hut()
		"nilkai": _build_kai()
		"sonnenobelisk": _build_sun_obelisk()
		"wasserkrug": _build_jug()
		"herd": _build_herd()
		"saenfte": _build_litter()
		"tablett": _build_bottle_crate() if HerdSim.is_crate(d) else _build_tray()
		"horn": _build_horn()
		"bastet": _build_bastet()
		"palmenschleuder": _build_palm()
		"schlittenaufzug": _build_lift()
		"ziegeltribok": _build_tribok()
		"conga": _build_conga()
		"garderobe": _build_wardrobe()
		"tonkatapult": _build_catapult()
		"taubenschlag": _build_dovecote()
		"schilfliege": _build_cot()
		"steinrampe": _build_ramp()
		"geruest", "geruest_breit": _build_deck(d)
		"obelisk", "anubis", "tempel", "sphinx", "koloss": _build_monument()
		"polierstein": _build_polish()
		"karren": _build_trolley()
		"arbeitsposten": _build_post()
		"schabti_markt": _build_market()
		"handkurbel": _build_crank()
		"tretrad": _build_treadwheel()
		"wasserrad": _build_waterwheel()
		"schlammrad": _build_mudwheel()
		"tonschoepfer": _build_dredger()
		"lehmhaufen": _build_clayheap()
		"blasebalg": _build_bellows()
		"brennofen": _build_kiln()
		"zahnradhand": _build_claw()
		"polierrad", "glasurofen", "druckpresse", "schreiberbank", "siebschale", "wiegesieb", "goldtiegel", "goldtruhe": MachineModels.build(self)
	apply(d)

## Rot einfärben, solange das Gebäude Ziegelplätze der aktuellen Schicht blockiert [V v2 1:11:52]
static var _red_mat: StandardMaterial3D
var _blocked := false

func set_blocked(on: bool) -> void:
	if on == _blocked:
		return
	_blocked = on
	if _red_mat == null:
		_red_mat = StandardMaterial3D.new()
		_red_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_red_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_red_mat.albedo_color = Color(1.0, 0.12, 0.08, 0.45)
	_tint(self, _red_mat if on else null)

func _tint(n: Node, m: Material) -> void:
	for c in n.get_children():
		if c is MeshInstance3D:
			(c as MeshInstance3D).material_overlay = m
		_tint(c, m)

## Verkleinertes Modell ohne Kollision, z. B. das getragene Gebäude in den Händen [V]. width = Breite in m.
static func miniature(parent: Node3D, d: Dictionary, p_world: World, width: float) -> Node3D:
	var pivot := Node3D.new()
	parent.add_child(pivot)
	var d2 := d.duplicate(true)
	d2.pos = Vector3.ZERO
	d2.rot = 0.0
	var v := WorldObjectView.new()
	pivot.add_child(v)
	v.setup(-1, d2, p_world)
	v.collision_layer = 0
	v.remove_meta("kind")
	v.set_process(false)
	# nach der größten Kante skalieren und mittig setzen (hohe Modelle wie der Ventilator sonst zu groß)
	var box := _local_aabb(v, v)
	var big := maxf(box.size.x, maxf(box.size.y, box.size.z))
	v.position = -box.get_center()
	pivot.scale = Vector3.ONE * (width / maxf(0.5, big))
	return pivot

## Durchscheinende Vorschau beim Tragen (0.9.24): echtes Modell in Originalgröße, alle Teile mit einem
## gemeinsamen Glas-Material, ohne Kollision (sonst träfe der Zielstrahl die Vorschau selbst).
static func ghost(parent: Node3D, d: Dictionary, p_world: World, mat: Material) -> WorldObjectView:
	var d2 := d.duplicate(true)
	d2.pos = Vector3.ZERO
	d2.rot = 0.0
	var v := WorldObjectView.new()
	parent.add_child(v)
	v.setup(-1, d2, p_world)
	v.set_process(false)
	v.remove_meta("kind")
	WorldBuilder.ghostify(v, mat)
	return v

## Umriss aller Meshes unter n, in Koordinaten von root (ohne Baum-Transformationen)
static func _local_aabb(root: Node3D, n: Node, xf := Transform3D.IDENTITY) -> AABB:
	var out := AABB()
	var first := true
	for c in n.get_children():
		if not c is Node3D:
			continue
		var t: Transform3D = xf * (c as Node3D).transform
		var b := AABB()
		var has := false
		if c is MeshInstance3D and (c as MeshInstance3D).mesh:
			b = t * (c as MeshInstance3D).get_aabb()
			has = true
		var sub := _local_aabb(root, c, t)
		if sub.size != Vector3.ZERO:
			b = sub if not has else b.merge(sub)
			has = true
		if has:
			out = b if first else out.merge(b)
			first = false
	return out

func _part(size: Vector3, pos: Vector3, color: Color, parent: Node3D = self) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = WorldBuilder.mat(color)
	mi.position = pos
	parent.add_child(mi)
	return mi

func _cyl(r_top: float, r_bot: float, h: float, pos: Vector3, color: Color, parent: Node3D = self) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r_top
	cm.bottom_radius = r_bot
	cm.height = h
	mi.mesh = cm
	mi.material_override = WorldBuilder.mat(color)
	mi.position = pos
	parent.add_child(mi)
	return mi

func _collider(size: Vector3, pos: Vector3, layer_body: StaticBody3D = null) -> void:
	var cs := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = size
	cs.shape = b
	cs.position = pos
	(layer_body if layer_body else self).add_child(cs)

## Steinrampe: Keil aus Sandstein, RAMP_LEN Felder lang, eine Stufe hoch; steigt zur lokalen -Z-Seite an
## (= Blickrichtung des Drehwinkels). Kollision ist derselbe Keil, damit man (auch mit Karren) hinaufläuft.
func _build_ramp() -> void:
	var b := Cfg.BRICK
	var l := b * Cfg.RAMP_LEN
	var mi := MeshInstance3D.new()
	var pm := PrismMesh.new()
	pm.size = Vector3(l, b, b)
	pm.left_to_right = 1.0          # senkrechte Kante bei +x → nach der Drehung bei -z
	mi.mesh = pm
	mi.material_override = WorldBuilder.mat(Color(0.80, 0.69, 0.50))
	mi.position = Vector3(0, b * 0.5, 0)
	mi.rotation.y = PI * 0.5
	add_child(mi)
	# dunklere Fugen quer über die Lauffläche
	var ang := atan2(b, l)
	for i in range(1, Cfg.RAMP_LEN * 2):
		var z := l * 0.5 - i * (l / (Cfg.RAMP_LEN * 2))
		var y := (l * 0.5 - z) / l * b
		var seam := _part(Vector3(b * 0.98, 0.04, 0.08), Vector3(0, y + 0.01, z), Color(0.62, 0.52, 0.38))
		seam.rotation.x = ang
	var cs := CollisionShape3D.new()
	var shape := ConvexPolygonShape3D.new()
	var h := b * 0.5
	shape.points = PackedVector3Array([
		Vector3(-h, 0, l * 0.5), Vector3(h, 0, l * 0.5),
		Vector3(-h, 0, -l * 0.5), Vector3(h, 0, -l * 0.5),
		Vector3(-h, b, -l * 0.5), Vector3(h, b, -l * 0.5)])
	cs.shape = shape
	add_child(cs)

## Baugerüst: Holzdeck auf Höhe der Stufenoberkante (lokal y = 0), ragt zur lokalen -Z-Seite über die Kante.
## Spalten laufen zur lokalen -X-Seite (siehe WorldState.deck_tiles). Pfosten reichen bis zum nächsten Boden darunter.
func _build_deck(d: Dictionary) -> void:
	var b := Cfg.BRICK
	var sz: Vector2i = Cfg.DECK_SIZE[type]
	var w := sz.x * b
	var dep := sz.y * b
	var ctr := WorldState.deck_center_local(type)
	# Deck mit Bohlen-Fugen
	_part(Vector3(w, 0.2, dep), ctr + Vector3(0, -0.1, 0), WOOD)
	for i in range(1, sz.x * 4):
		_part(Vector3(0.05, 0.02, dep * 0.98), Vector3(0.5 * b - i * (b / 4.0), 0.005, ctr.z), WOOD_DARK)
	_collider(Vector3(w, 0.2, dep), ctr + Vector3(0, -0.1, 0))
	# Tragbalken: an der Stufenkante, zwischen den Reihen und außen
	var z_in := 0.5 * b
	var z_out := -(sz.y - 0.5) * b
	for r in sz.y + 1:
		_part(Vector3(w, 0.3, 0.3), Vector3(ctr.x, -0.35, z_in - r * b), WOOD_DARK)
	# Pfosten an jeder zweiten Spaltenkante, Länge bis zum Boden darunter
	var tiles: Array = []
	var ws: WorldState = world.state if world else null
	if ws:
		tiles = ws.deck_tiles(type, d.pos, float(d.get("rot", 0.0)))
	var edges: Array = range(0, sz.x + 1, 2)
	if not edges.has(sz.x):
		edges.append(sz.x)
	for r in range(1, sz.y + 1):
		var z := z_in - r * b
		var prev := Vector2(INF, 0)
		for e: int in edges:
			var x := 0.5 * b - e * b
			var depth := b * r
			if ws and not tiles.is_empty():
				depth = _deck_drop(ws, tiles[(r - 1) * sz.x + mini(e, sz.x - 1)])
			_part(Vector3(0.25, depth, 0.25), Vector3(x, -depth * 0.5, z), WOOD_DARK)
			# Schrägstreben (X) zwischen zwei Pfosten der Außenreihe
			if r == sz.y and prev.x != INF:
				var h := minf(depth, prev.y)
				var span := absf(prev.x - x)
				var ang := atan2(h, span)
				for sgn in [1.0, -1.0]:
					var br := _part(Vector3(sqrt(span * span + h * h), 0.12, 0.12), Vector3((prev.x + x) * 0.5, -h * 0.5, z), WOOD)
					br.rotation.z = ang * sgn
			prev = Vector2(x, depth)
	# Geländer außen und an beiden Seiten (nur Optik, keine Kollision); 0.9.92: eigener Knoten, spart Gebäude aus
	_deck_rail_lines = [[Vector3(0.5 * b - 0.05, 0, z_out + 0.05), Vector3(0.5 * b - w + 0.05, 0, z_out + 0.05), sz.x * 2 + 1]]
	for sx in [0.5 * b - 0.05, 0.5 * b - w + 0.05]:
		_deck_rail_lines.append([Vector3(sx, 0, z_in - 0.05), Vector3(sx, 0, z_out + 0.05), sz.y * 2 + 1])
	deck_rail()

var _deck_rail: Node3D
var _deck_rail_lines: Array = []   # [Anfang, Ende, Pfostenzahl] in Ansichtskoordinaten

## Geländer neu aufbauen: Abschnitte und Pfosten, die in einem Gebäude auf dem Deck stünden, entfallen (0.9.92).
func deck_rail() -> void:
	if _deck_rail_lines.is_empty():
		return
	if _deck_rail != null:
		_deck_rail.free()
	_deck_rail = Node3D.new()
	add_child(_deck_rail)
	const RAIL_Y := 1.0
	for ln in _deck_rail_lines:
		var a: Vector3 = ln[0]
		var e: Vector3 = ln[1]
		var n: int = ln[2]
		var free := []
		for i in n:
			free.append(_rail_free(a.lerp(e, float(i) / float(n - 1))))
		for i in n:
			var p := a.lerp(e, float(i) / float(n - 1))
			if free[i]:
				_part(Vector3(0.1, RAIL_Y, 0.1), p + Vector3(0, RAIL_Y * 0.5, 0), WOOD, _deck_rail)
			if i < n - 1 and free[i] and free[i + 1]:
				var q := a.lerp(e, float(i + 1) / float(n - 1))
				var dq := q - p
				_part(Vector3(absf(dq.x) + 0.1, 0.1, absf(dq.z) + 0.1), (p + q) * 0.5 + Vector3(0, RAIL_Y, 0), WOOD, _deck_rail)

## Steht an dieser Geländerstelle (Ansichtskoordinaten) ein Gebäude auf derselben Höhe?
func _rail_free(local: Vector3) -> bool:
	if world == null or world.state == null or not world.state.objects.has(oid):
		return true
	var me: Dictionary = world.state.objects[oid]
	var g: Vector3 = (me.pos as Vector3) + local.rotated(Vector3.UP, float(me.get("rot", 0.0)))
	for o in world.state.objects.values():
		if WorldState.is_deck(o.type) or o.type == "steinrampe" or absf(float(o.pos.y) - g.y) > 1.5:
			continue
		if WorldState.build_rect(o.type, o.pos, float(o.get("rot", 0.0))).grow(0.1).has_point(Vector2(g.x, g.z)):
			return false
	return true

## Wie tief reicht ein Pfosten unter dem Deckfeld k? Bis zum nächsten Boden (Stufe, Erdboden, tieferes Gerüst).
static func _deck_drop(ws: WorldState, k: int) -> float:
	var c := BeltSim.unkey(k)
	for lvl in range(c.z - 1, -1, -1):
		if not BeltSim.solid(ws, c.x, c.y, lvl) and BeltSim.has_floor(ws, c.x, c.y, lvl):
			return (c.z - lvl) * Cfg.BRICK
	return c.z * Cfg.BRICK

func _sign(text: String, pos: Vector3, size := 72) -> void:
	WorldBuilder.sign_board(self, pos, text, 0.0, size, 0.0048)

# --- Modelle ---------------------------------------------------------------
const BAND := Color(0.90, 0.92, 0.95)   # helles Band um die Formen [V]
const ROPE := Color(0.86, 0.76, 0.55)

## Offene Holzkiste aus Brettern: Boden, vier Wände, Eckpfosten.
func _plank_box(sz: Vector3, c: Vector3, wood: Color, parent: Node3D = self) -> void:
	var t := 0.08
	_part(Vector3(sz.x, t, sz.z), c + Vector3(0, t * 0.5, 0), wood.darkened(0.15), parent)
	for sgn in [-1, 1]:
		_part(Vector3(sz.x, sz.y, t), c + Vector3(0, sz.y * 0.5, sgn * (sz.z * 0.5 - t * 0.5)), wood, parent)
		_part(Vector3(t, sz.y, sz.z - 2 * t), c + Vector3(sgn * (sz.x * 0.5 - t * 0.5), sz.y * 0.5, 0), wood.lightened(0.06), parent)
	# dunkle Eckpfosten
	for x in [-1, 1]:
		for z in [-1, 1]:
			_part(Vector3(0.1, sz.y + 0.02, 0.1), c + Vector3(x * (sz.x * 0.5 - 0.02), sz.y * 0.5, z * (sz.z * 0.5 - 0.02)), wood.darkened(0.3), parent)

func _rope_handle(pos: Vector3, rot_y: float, parent: Node3D = self) -> void:
	var r := _torus(0.1, 0.15, pos, ROPE, parent)
	r.rotation = Vector3(0, rot_y, PI * 0.5)
	r.scale = Vector3(1.0, 1.0, 0.6)

func _build_rack() -> void:
	# Formenregal ×4 [V v3 10:50]: vier hohe, oben offene Holzformen mit hellem Band und Seilgriff auf dunklen Kufen
	for z in [-1.1, 0.0, 1.1]:
		_part(Vector3(3.1, 0.12, 0.5), Vector3(0, 0.06, z), WOOD_DARK)
	for i in Cfg.MOLDS_PER_RACK:
		var c := Vector3(-0.72 + (i % 2) * 1.44, 0.12, -0.72 + (i / 2) * 1.44)
		var w := 1.3
		var h := 0.82
		_plank_box(Vector3(w, h, w), c, WOOD)
		# helles Band um die Form (nur außen sichtbar) [V]
		var bx := 0.32 if i % 2 == 0 else -0.32
		for sgn in [-1, 1]:
			_part(Vector3(0.22, h - 0.02, 0.02), c + Vector3(bx, h * 0.5, sgn * (w * 0.5 + 0.01)), BAND)
		_rope_handle(c + Vector3(0, h * 0.55, (w * 0.5 + 0.03) * (-1 if i < 2 else 1)), 0.0)
		var f := _part(Vector3(w - 0.2, 0.6, w - 0.2), c + Vector3(0, 0.08, 0), CLAY_WET)
		f.material_override = WorldBuilder.mat(CLAY_WET)
		f.set_meta("base", c.y + 0.08)
		_fills.append(f)
	_collider(Vector3(3.0, 0.7, 3.0), Vector3(0, 0.35, 0))

func _build_fan() -> void:
	_part(Vector3(0.7, 0.12, 0.7), Vector3(0, 0.06, 0), WOOD_DARK)
	_cyl(0.07, 0.1, 2.4, Vector3(0, 1.2, 0), WOOD)
	_blade = Node3D.new()
	_blade.position = Vector3(0, 2.3, 0.15)
	add_child(_blade)
	for k in 4:
		var pivot := Node3D.new()
		pivot.rotation.z = k * PI * 0.5
		_blade.add_child(pivot)
		_part(Vector3(0.35, 1.1, 0.03), Vector3(0, 0.6, 0), Color(0.92, 0.86, 0.66), pivot)
	_collider(Vector3(0.7, 2.5, 0.7), Vector3(0, 1.25, 0))

func _build_hopper() -> void:
	for x in [-0.8, 0.8]:
		for z in [-0.8, 0.8]:
			_part(Vector3(0.14, 2.0, 0.14), Vector3(x, 1.0, z), WOOD)
	var funnel := _cyl(1.3, 0.35, 1.2, Vector3(0, 2.4, 0), WOOD)
	(funnel.mesh as CylinderMesh).radial_segments = 4
	funnel.rotation.y = PI * 0.25
	_part(Vector3(2.0, 0.12, 0.25), Vector3(0, 3.0, 0.95), BLUE)
	_hopper_fill = _cyl(1.1, 1.1, 0.1, Vector3(0, 2.2, 0), CLAY_WET)
	_collider(Vector3(2.0, 3.0, 2.0), Vector3(0, 1.5, 0))

func _build_crate() -> void:
	# Ziegelkiste [V]: offene Bretterkiste mit Seilgriffen an den Stirnseiten, auf Kufen
	for x in [-0.7, 0.7]:
		_part(Vector3(0.3, 0.1, 1.6), Vector3(x, 0.05, 0), WOOD_DARK)
	_plank_box(Vector3(2.0, 1.0, 1.5), Vector3(0, 0.1, 0), WOOD.lightened(0.1))
	# Querlatten außen
	for sgn in [-1, 1]:
		_part(Vector3(1.9, 0.1, 0.04), Vector3(0, 0.55, sgn * 0.77), WOOD_DARK)
		_rope_handle(Vector3(sgn * 1.03, 0.75, 0), PI * 0.5)
	_stack_root = Node3D.new()
	_stack_root.position.y = 0.2
	add_child(_stack_root)
	_collider(Vector3(2.0, 1.1, 1.5), Vector3(0, 0.55, 0))

func _build_lager() -> void:
	# Lagerhaus: Lehmziegelbau mit Kuppel und Tor [V Bauplan-Bild]
	var W := Cfg.BRICK * 2.8
	_part(Vector3(W, 3.2, W), Vector3(0, 1.6, 0), Color(0.80, 0.66, 0.46))
	_part(Vector3(W + 0.2, 0.3, W + 0.2), Vector3(0, 3.3, 0), Color(0.62, 0.48, 0.32))
	var dome := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = W * 0.42
	sm.height = W * 0.6
	sm.is_hemisphere = true
	dome.mesh = sm
	dome.material_override = WorldBuilder.mat(Color(0.78, 0.62, 0.42))
	dome.position.y = 3.45
	add_child(dome)
	for a in 4:
		var door := Node3D.new()
		door.rotation.y = a * PI * 0.5
		add_child(door)
		_part(Vector3(1.6, 2.2, 0.1), Vector3(0, 1.1, W * 0.5 + 0.02), Color(0.28, 0.18, 0.10), door)
	_stack_root = Node3D.new()
	_stack_root.position.y = 0.0
	add_child(_stack_root)
	var l := Label3D.new()
	l.name = "Fill"
	l.font_size = 72
	l.pixel_size = 0.008
	l.outline_size = 10
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.position.y = 6.0
	add_child(l)
	_collider(Vector3(W, 3.4, W), Vector3(0, 1.7, 0))

func _build_basar() -> void:
	# Marktstand mit blau-weiß gestreiftem Sonnendach und Schild [V]
	_part(Vector3(4.0, 1.1, 1.2), Vector3(0, 0.55, 0.6), Color(0.55, 0.18, 0.12))
	_part(Vector3(4.1, 0.1, 1.3), Vector3(0, 1.12, 0.6), WOOD_DARK)
	for x in [-1.9, 1.9]:
		for z in [-0.4, 1.2]:
			_part(Vector3(0.14, 3.0, 0.14), Vector3(x, 1.5, z), WOOD_DARK)
	for i in 8:
		_part(Vector3(0.52, 0.06, 2.0), Vector3(-1.82 + i * 0.52, 3.05, 0.4), BLUE if i % 2 == 0 else Color(0.95, 0.95, 0.92))
	_sign("ZIEGELBASAR", Vector3(0, 3.55, -0.55), 64)
	for x in [-1.2, 0.0, 1.2]:
		_cyl(0.18, 0.25, 0.45, Vector3(x, 1.4, 0.6), Color(0.75, 0.4, 0.2))
	_collider(Vector3(4.0, 1.2, 1.4), Vector3(0, 0.6, 0.6))

func _build_bench() -> void:
	_part(Vector3(0.6, 0.12, 2.0), Vector3(0, 0.6, 0), Color(0.55, 0.2, 0.12))
	for z in [-0.8, 0.8]:
		_part(Vector3(0.5, 0.6, 0.12), Vector3(0, 0.3, z), WOOD_DARK)
	for x in [-0.6, 0.6]:
		_part(Vector3(0.1, 1.45, 0.1), Vector3(x, 0.72, -0.7), WOOD_DARK)
		_part(Vector3(0.16, 0.08, 0.16), Vector3(x, 1.42, -0.7), WOOD)
	# Hantel als eigener Knoten, damit sie beim Drücken hochgeht
	_barbell = Node3D.new()
	_barbell.position = Vector3(0, 1.5, -0.7)
	add_child(_barbell)
	var bar := _cyl(0.04, 0.04, 2.0, Vector3.ZERO, Color(0.6, 0.45, 0.25), _barbell)
	bar.rotation.z = PI * 0.5
	for x in [-0.85, 0.85]:
		var w := _cyl(0.28, 0.28, 0.12, Vector3(x, 0, 0), Color(0.4, 0.33, 0.3), _barbell)
		w.rotation.z = PI * 0.5
	# Fausthandschuhe an der Stange – sichtbar, solange jemand drückt
	var grip := Node3D.new()
	grip.name = "Grip"
	grip.visible = false
	_barbell.add_child(grip)
	for x in [-0.4, 0.4]:
		var hand := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.13
		sm.height = 0.26
		hand.mesh = sm
		hand.material_override = WorldBuilder.mat(Avatar.SKIN)
		hand.position = Vector3(x, -0.02, 0)
		hand.scale = Vector3(1.1, 0.9, 1.2)
		grip.add_child(hand)
	_collider(Vector3(1.6, 1.6, 2.0), Vector3(0, 0.8, 0))

func _build_treadmill() -> void:
	_part(Vector3(1.0, 0.3, 2.6), Vector3(0, 0.15, 0), WOOD_DARK)
	for i in 8:
		_slats.append(_part(Vector3(0.9, 0.05, 0.25), Vector3(0, 0.32, -1.1 + i * 0.32), WOOD))
	for x in [-0.5, 0.5]:
		_part(Vector3(0.1, 1.3, 0.1), Vector3(x, 0.95, -1.2), WOOD_DARK)
	_part(Vector3(1.1, 0.1, 0.1), Vector3(0, 1.4, -1.2), Color(0.85, 0.75, 0.5))
	var gauge := _cyl(0.28, 0.28, 0.08, Vector3(0, 1.75, -1.25), Color(0.95, 0.9, 0.75))
	gauge.rotation.x = PI * 0.5
	_collider(Vector3(1.1, 1.5, 2.6), Vector3(0, 0.75, 0))

func _build_sail() -> void:
	for x in [-1.8, 1.8]:
		for z in [-1.8, 1.8]:
			_part(Vector3(0.14, 3.2, 0.14), Vector3(x, 1.6, z), WOOD_DARK)
	var cloth := _part(Vector3(4.0, 0.05, 4.0), Vector3(0, 3.2, 0), BLUE)
	cloth.rotation.x = 0.08
	for i in 6:
		_part(Vector3(0.6, 0.3, 0.06), Vector3(-1.65 + i * 0.66, 3.0, -2.0), Color(0.95, 0.85, 0.3) if i % 2 == 0 else BLUE)
	# Dach wirft Schatten für das Hitze-System, ist aber nicht begehbar
	var shade := StaticBody3D.new()
	shade.collision_layer = WorldBuilder.L_SHADE
	shade.collision_mask = 0
	add_child(shade)
	_collider(Vector3(4.2, 0.1, 4.2), Vector3(0, 3.2, 0), shade)
	_collider(Vector3(0.3, 3.2, 0.3), Vector3(-1.8, 1.6, -1.8))

## Schattenhütte (eigene Ergänzung): Lehmraum mit Dach, Sitzbank für 3 und Deckenfächer. Öffnung bei −z.
func _build_hut() -> void:
	var mud := Color(0.80, 0.62, 0.42)
	var mud_dark := Color(0.70, 0.52, 0.34)
	_part(Vector3(4.0, 0.12, 3.6), Vector3(0, 0.06, 0), Color(0.74, 0.6, 0.42))
	# Rückwand und Seitenwände
	_part(Vector3(4.0, 2.6, 0.25), Vector3(0, 1.3, 1.68), mud)
	for x in [-1.88, 1.88]:
		_part(Vector3(0.25, 2.6, 3.6), Vector3(x, 1.3, 0), mud)
		_part(Vector3(0.32, 2.7, 0.32), Vector3(x, 1.35, -1.72), mud_dark)
	# kleines Fenster in den Seitenwänden
	for x in [-1.88, 1.88]:
		_part(Vector3(0.27, 0.5, 0.9), Vector3(x, 1.75, 0.3), Color(0.25, 0.18, 0.12))
	# Dach mit Überstand nach vorn und Stoffkante
	_part(Vector3(4.5, 0.2, 4.3), Vector3(0, 2.72, -0.25), WOOD_DARK)
	_part(Vector3(4.5, 0.08, 4.3), Vector3(0, 2.86, -0.25), Color(0.85, 0.78, 0.55))
	for i in 7:
		_part(Vector3(0.64, 0.28, 0.05), Vector3(-1.93 + i * 0.643, 2.5, -2.4), GOLD if i % 2 == 0 else BLUE)
	# Sitzbank an der Rückwand
	_part(Vector3(3.4, 0.12, 0.62), Vector3(0, 0.5, 1.2), WOOD)
	for x in [-1.4, 0.0, 1.4]:
		_part(Vector3(0.14, 0.45, 0.5), Vector3(x, 0.24, 1.2), WOOD_DARK)
	# Kissen in Spielerfarben
	for i in 3:
		_part(Vector3(0.8, 0.08, 0.5), Vector3(-1.1 + i * 1.1, 0.6, 1.2), [BLUE, Color(0.7, 0.2, 0.2), GOLD][i])
	# Wasserschale neben der Tür
	_cyl(0.28, 0.22, 0.25, Vector3(1.4, 0.24, -1.2), Color(0.75, 0.38, 0.2))
	# Deckenfächer (Palmblätter an einer Stange)
	_part(Vector3(0.06, 0.5, 0.06), Vector3(0, 2.4, 0.3), WOOD_DARK)
	_hut_fan = Node3D.new()
	_hut_fan.position = Vector3(0, 2.15, 0.3)
	add_child(_hut_fan)
	for k in 4:
		var pivot := Node3D.new()
		pivot.rotation.y = k * PI * 0.5
		_hut_fan.add_child(pivot)
		var leaf := _part(Vector3(0.22, 0.03, 0.85), Vector3(0, 0, 0.5), Color(0.45, 0.62, 0.25), pivot)
		leaf.rotation.z = 0.25
	# Kollision: Wände und Dach (Dach wirft Schatten für das Hitze-System)
	_collider(Vector3(4.0, 2.6, 0.25), Vector3(0, 1.3, 1.68))
	for x in [-1.88, 1.88]:
		_collider(Vector3(0.25, 2.6, 3.6), Vector3(x, 1.3, 0))
	_collider(Vector3(4.5, 0.3, 4.3), Vector3(0, 2.77, -0.25))
	_sign("SCHATTENHÜTTE", Vector3(0, 3.25, -2.3), 56)

## Nil-Kai [V]: Holzdeck mit Sonnendach und Händlertisch (Waage, Stoffe), Steg in den Nil, Händlerboot.
## Steg zeigt nach −z (zum Fluss).
func _build_kai() -> void:
	_part(Vector3(6.0, 0.25, 4.5), Vector3(0, 0.12, 0), WOOD)
	for x in [-2.7, 2.7]:
		for z in [-2.0, 2.0]:
			_part(Vector3(0.18, 3.0, 0.18), Vector3(x, 1.6, z), WOOD_DARK)
	_part(Vector3(6.4, 0.12, 4.9), Vector3(0, 3.1, 0), Color(0.82, 0.72, 0.5))
	for i in 9:
		_part(Vector3(0.7, 0.25, 0.04), Vector3(-2.8 + i * 0.7, 2.9, -2.45), BLUE if i % 2 == 0 else Color(0.95, 0.93, 0.86))
	# Händlertisch mit Stoffbahn, Waage und Ware
	_part(Vector3(2.6, 0.1, 1.1), Vector3(0, 1.0, 0.6), WOOD)
	for x in [-1.1, 1.1]:
		_part(Vector3(0.1, 0.9, 0.9), Vector3(x, 0.55, 0.6), WOOD_DARK)
	_part(Vector3(1.0, 0.02, 1.12), Vector3(-0.4, 1.06, 0.6), BLUE)
	_cyl(0.03, 0.03, 0.5, Vector3(0.7, 1.3, 0.6), GOLD)
	_part(Vector3(0.6, 0.03, 0.03), Vector3(0.7, 1.55, 0.6), GOLD)
	for x in [0.42, 0.98]:
		_cyl(0.12, 0.1, 0.04, Vector3(x, 1.4, 0.6), GOLD)
	_cyl(0.22, 0.18, 0.5, Vector3(2.2, 0.5, 1.5), Color(0.72, 0.36, 0.2))
	# Steg auf Pfählen in den Fluss
	_part(Vector3(2.2, 0.18, 7.0), Vector3(1.6, 0.15, -5.7), WOOD)
	for z in [-3.0, -5.5, -8.0]:
		for x in [0.6, 2.6]:
			_cyl(0.12, 0.12, 2.0, Vector3(x, -0.6, z), WOOD_DARK)
	# Händlerboot (nur wenn ein Händler da ist)
	_boat = Node3D.new()
	_boat.position = Vector3(-1.5, 0.0, -7.0)
	add_child(_boat)
	var hull := _part(Vector3(2.4, 0.9, 7.0), Vector3(0, 0.1, 0), Color(0.55, 0.3, 0.15), _boat)
	hull.scale = Vector3(1, 1, 1)
	_part(Vector3(2.6, 0.15, 7.2), Vector3(0, 0.6, 0), Color(0.85, 0.3, 0.2), _boat)
	_cyl(0.08, 0.08, 5.0, Vector3(0, 3.0, 0), WOOD_DARK, _boat)
	var sail := _part(Vector3(0.05, 3.2, 3.2), Vector3(0, 3.6, 0), Color(0.95, 0.93, 0.86), _boat)
	sail.rotation.y = PI * 0.5
	for i in 4:
		_part(Vector3(0.06, 0.4, 3.22), Vector3(0, 2.4 + i * 0.8, 0), BLUE if i % 2 == 0 else Color(0.85, 0.3, 0.2), _boat).rotation.y = PI * 0.5
	for i in 3:
		_part(Vector3(0.5, 0.4, 0.5), Vector3(-0.4 + i * 0.4, 0.9, 1.5 - i * 0.6), Color(0.7, 0.5, 0.3), _boat)
	_boat.visible = false
	_collider(Vector3(6.0, 0.4, 4.5), Vector3(0, 0.2, 0))
	_collider(Vector3(2.2, 0.4, 7.0), Vector3(1.6, 0.15, -5.7))
	_sign("NIL-KAI", Vector3(0, 3.55, -2.45), 64)

## Sonnenobelisk [V]: vergoldeter schlanker Obelisk auf einem Sockel.
func _build_sun_obelisk() -> void:
	_part(Vector3(1.4, 0.4, 1.4), Vector3(0, 0.2, 0), Color(0.86, 0.74, 0.52))
	var shaft := _cyl(0.22, 0.42, 4.2, Vector3(0, 2.5, 0), GOLD)
	(shaft.mesh as CylinderMesh).radial_segments = 4
	shaft.rotation.y = PI * 0.25
	var tip := _cyl(0.0, 0.22, 0.5, Vector3(0, 4.85, 0), Color(1.0, 0.9, 0.5))
	(tip.mesh as CylinderMesh).radial_segments = 4
	tip.rotation.y = PI * 0.25
	_collider(Vector3(1.4, 4.8, 1.4), Vector3(0, 2.4, 0))

func _build_jug() -> void:
	_cyl(0.3, 0.42, 0.9, Vector3(0, 0.45, 0), Color(0.75, 0.38, 0.2))
	_cyl(0.16, 0.3, 0.3, Vector3(0, 1.05, 0), Color(0.75, 0.38, 0.2))
	_cyl(0.5, 0.5, 0.06, Vector3(0, 0.03, 0), WOOD_DARK)
	_collider(Vector3(0.9, 1.2, 0.9), Vector3(0, 0.6, 0))

## Teeküche [B v2 0:55:46: Lehmziegelblock mit Feuerloch, darauf eine zweistöckige Kanne, daneben ein Tisch
## mit Gläsern, Tuch und Datteln] – eigenes Modell aus Grundformen. Das Feuer glüht mit der Hitze.
var _herd_glow: StandardMaterial3D
var _herd_glasses: Array = []     # Gläser auf dem Tisch: zeigen das fertige Getränk
func _build_herd() -> void:
	var mud := Color(0.66, 0.47, 0.30)
	_part(Vector3(1.3, 0.85, 1.0), Vector3(-0.45, 0.425, 0), mud)
	_part(Vector3(1.36, 0.08, 1.06), Vector3(-0.45, 0.89, 0), Color(0.58, 0.40, 0.25))
	# Feuerloch vorn mit Glut
	_part(Vector3(0.5, 0.36, 0.06), Vector3(-0.45, 0.3, 0.49), Color(0.12, 0.08, 0.06))
	var glow := _part(Vector3(0.4, 0.22, 0.05), Vector3(-0.45, 0.24, 0.5), Color(1.0, 0.45, 0.1))
	_herd_glow = glow.material_override as StandardMaterial3D
	_herd_glow.emission_enabled = true
	_herd_glow.emission = Color(1.0, 0.4, 0.08)
	_herd_glow.emission_energy_multiplier = 0.2
	# zweistöckige Kanne aus Messing
	var brass := Color(0.80, 0.60, 0.25)
	_cyl(0.2, 0.26, 0.36, Vector3(-0.45, 1.11, 0), brass)
	_cyl(0.13, 0.17, 0.26, Vector3(-0.45, 1.42, 0), brass)
	_cyl(0.04, 0.06, 0.06, Vector3(-0.45, 1.58, 0), brass)
	var spout := _cyl(0.025, 0.04, 0.26, Vector3(-0.2, 1.18, 0), brass)
	spout.rotation.z = -0.9
	# Holztisch mit Tuch, Datteln und Gläsern
	for x in [0.35, 1.05]:
		for z in [-0.3, 0.3]:
			_part(Vector3(0.07, 0.72, 0.07), Vector3(x, 0.36, z), WOOD_DARK)
	_part(Vector3(0.9, 0.06, 0.8), Vector3(0.7, 0.75, 0), WOOD)
	_part(Vector3(0.5, 0.01, 0.5), Vector3(0.85, 0.785, -0.1), Color(0.92, 0.9, 0.84))
	for i in 5:
		_sphere_part(0.035, Vector3(0.78 + (i % 3) * 0.07, 0.79, -0.18 + (i / 3) * 0.07), Color(0.35, 0.18, 0.08))
	for i in 4:
		var g := _cyl(0.045, 0.04, 0.12, Vector3(0.5 + (i % 2) * 0.13, 0.84, 0.12 + (i / 2) * 0.13), Color(0.85, 0.92, 0.95))
		_herd_glasses.append(g)
	_collider(Vector3(2.4, 1.6, 1.1), Vector3(0.1, 0.8, 0))

## Tablett aus der Teeküche: Holztablett mit bis zu vier Gläsern auf einem kleinen Ständer (eigenes Modell)
var _tray_glasses: Array = []
func _build_tray() -> void:
	_part(Vector3(0.08, 0.7, 0.08), Vector3(0, 0.35, 0), WOOD_DARK)
	_part(Vector3(0.4, 0.05, 0.4), Vector3(0, 0.025, 0), WOOD_DARK)
	_part(Vector3(0.62, 0.04, 0.42), Vector3(0, 0.72, 0), WOOD)
	for x in [-0.3, 0.3]:
		_part(Vector3(0.02, 0.05, 0.42), Vector3(x, 0.765, 0), WOOD_DARK)
	for i in Cfg.HERD_GLASSES:
		var g := _cyl(0.05, 0.045, 0.14, Vector3(-0.18 + (i % 2) * 0.36, 0.81, -0.1 + (i / 2) * 0.2) if i < 4 else Vector3.ZERO, Color(0.85, 0.92, 0.95))
		_tray_glasses.append(g)
	_collider(Vector3(0.7, 0.9, 0.5), Vector3(0, 0.45, 0))

## Proviant-Kiste vom Händler (0.9.18, eigenes Modell): offene Holzkiste mit Latten, sechs grüne Tonflaschen
## mit Korken in zwei Reihen. Die Flaschen nutzen _tray_glasses, damit leere Plätze wie beim Tablett verschwinden.
func _build_bottle_crate() -> void:
	_part(Vector3(0.62, 0.04, 0.42), Vector3(0, 0.02, 0), WOOD_DARK)            # Boden
	for z in [-0.19, 0.19]:
		for y in [0.1, 0.24]:
			_part(Vector3(0.62, 0.08, 0.03), Vector3(0, y, z), WOOD)             # Längslatten
	for x in [-0.3, 0.3]:
		_part(Vector3(0.03, 0.32, 0.42), Vector3(x, 0.16, 0), WOOD)              # Stirnbretter
	_part(Vector3(0.03, 0.06, 0.12), Vector3(0, 0.36, 0), WOOD_DARK)             # Griffleiste
	_part(Vector3(0.58, 0.03, 0.03), Vector3(0, 0.34, 0), WOOD_DARK)
	for i in Cfg.PROVISION_BOTTLES:
		var p := Vector3(-0.19 + (i % 3) * 0.19, 0.2, -0.09 + (i / 3) * 0.18)
		var b := _cyl(0.055, 0.06, 0.3, p, Color(0.25, 0.55, 0.35))
		var neck := _cyl(0.022, 0.03, 0.1, Vector3(0, 0.19, 0), Color(0.25, 0.55, 0.35), b)
		_cyl(0.025, 0.025, 0.03, Vector3(0, 0.06, 0), Color(0.6, 0.45, 0.28), neck)   # Korken
		_tray_glasses.append(b)
	_collider(Vector3(0.7, 0.5, 0.5), Vector3(0, 0.25, 0))

## Sänfte [V Kartenbild vI 0:12:29: Tragsessel mit Baldachin auf zwei Tragstangen] – eigenes Modell.
## Vorn ist −z (Blickrichtung des Fahrgasts). Ohne Fahrgast steht sie auf vier kurzen Füßen.
func _build_litter() -> void:
	var red := Color(0.55, 0.14, 0.10)
	for x in [-0.55, 0.55]:
		_part(Vector3(0.09, 0.09, 3.6), Vector3(x, Cfg.LITTER_POLE_Y, 0), WOOD_DARK)            # Tragstangen
		for z in [-1.75, 1.75]:
			_part(Vector3(0.11, 0.11, 0.1), Vector3(x, Cfg.LITTER_POLE_Y, z), GOLD)              # Goldkappen
	for x in [-0.45, 0.45]:
		for z in [-0.4, 0.4]:
			_part(Vector3(0.08, 0.8, 0.08), Vector3(x, 0.4, z), WOOD_DARK)          # Füße
	_part(Vector3(1.0, 0.08, 0.9), Vector3(0, 0.93, 0), red)                        # Sitzfläche
	_part(Vector3(0.9, 0.06, 0.8), Vector3(0, 0.99, 0.02), Color(0.9, 0.75, 0.35))  # Kissen
	_part(Vector3(1.0, 0.75, 0.08), Vector3(0, 1.35, 0.42), red)                    # Lehne
	for x in [-0.48, 0.48]:
		_part(Vector3(0.06, 0.3, 0.8), Vector3(x, 1.12, 0.02), red)                 # Armlehnen
	# Baldachin hoch genug, dass der Kopf der sitzenden Figur darunter passt (0.9.26: 2,66 → 3,2)
	for x in [-0.48, 0.48]:
		for z in [-0.42, 0.42]:
			_part(Vector3(0.05, 2.24, 0.05), Vector3(x, 2.07, z), GOLD)              # Baldachinpfosten
	_part(Vector3(1.2, 0.06, 1.1), Vector3(0, Cfg.LITTER_CANOPY_Y, 0), Color(0.95, 0.93, 0.86))     # Baldachin
	for i in 4:
		_part(Vector3(1.22, 0.04, 0.16), Vector3(0, 3.24, -0.42 + i * 0.28), BLUE if i % 2 == 0 else GOLD)
	for x in [-0.6, 0.6]:
		_part(Vector3(0.02, 0.22, 1.1), Vector3(x, 3.09, 0), Color(0.18, 0.28, 0.72))  # Behang
	_collider(Vector3(1.2, 1.4, 3.6), Vector3(0, 0.7, 0))

## Sitzt jemand drin, folgt die Sänfte seiner Figur, und die Träger gehen an den Stangen mit (nur Anzeige).
func _follow_rider() -> void:
	var rider := str(data.get("rider", ""))
	if rider == "" or world == null or world.players_root == null:
		return
	for pl in world.players_root.get_children():
		if pl is Player and (pl as Player).player_name == rider:
			var n: Node3D = (pl as Player).avatar if (pl as Player).avatar else pl
			global_position = Vector3(n.global_position.x, (pl as Player).global_position.y, n.global_position.z)
			rotation.y = (pl as Player).rotation.y
			break
	var b := ShabtiSim.litter_bearers(world.state, oid)
	var on_pyr := ShabtiSim.surface_height(world.state, global_position) > 0.0
	for i in b.size():
		if world.shabti_views.has(b[i]):
			var sv: Node3D = world.shabti_views[b[i]]
			var p := to_global(Cfg.LITTER_POLES[i])
			if on_pyr:   # 0.9.78: auf der Pyramide steht jeder Träger auf seiner Stufe (wie ShabtiSim.litter_bearer_pos)
				p.y = ShabtiSim.surface_height(world.state, p)
			sv.global_position = p
			sv.rotation.y = rotation.y + PI
			sv.set_meta("target_pos", sv.position)

## Horn des Pharaos [V Karte]: langes Messinghorn auf einem Holzgestell
var _horn: Node3D
func _build_horn() -> void:
	for x in [-0.35, 0.35]:
		_part(Vector3(0.1, 1.3, 0.1), Vector3(x, 0.65, 0), WOOD_DARK)
	_part(Vector3(0.9, 0.1, 0.12), Vector3(0, 1.25, 0), WOOD_DARK)
	_horn = Node3D.new()
	_horn.position = Vector3(0, 1.4, 0)
	add_child(_horn)
	var brass := Color(0.85, 0.66, 0.25)
	var tube := _cyl(0.05, 0.05, 1.6, Vector3(0, 0, 0), brass, _horn)
	tube.rotation.z = PI * 0.5
	var bell := _cyl(0.32, 0.06, 0.5, Vector3(1.0, 0, 0), brass, _horn)
	bell.rotation.z = -PI * 0.5
	_cyl(0.06, 0.04, 0.12, Vector3(-0.85, 0, 0), brass, _horn).rotation.z = PI * 0.5
	_collider(Vector3(1.2, 1.7, 0.6), Vector3(0, 0.85, 0))

## Bastet, die Tempelkatze [V Karte]: sitzende schwarze Katze mit Goldhalsband auf einem Kissen
var _cat_head: Node3D
var _purr_fx := 0.0
func _build_bastet() -> void:
	_part(Vector3(0.9, 0.15, 0.9), Vector3(0, 0.08, 0), Color(0.55, 0.12, 0.12))
	var black := Color(0.08, 0.07, 0.07)
	var body := _sphere_part(0.32, Vector3(0, 0.45, 0), black)
	body.scale = Vector3(0.85, 1.25, 0.95)
	_sphere_part(0.13, Vector3(0.12, 0.2, 0.22), black)
	_sphere_part(0.13, Vector3(-0.12, 0.2, 0.22), black)
	_cyl(0.2, 0.2, 0.06, Vector3(0, 0.74, 0.02), Color(0.9, 0.72, 0.2))
	_cat_head = Node3D.new()
	_cat_head.position = Vector3(0, 0.92, 0.04)
	add_child(_cat_head)
	_sphere_part(0.19, Vector3.ZERO, black).reparent(_cat_head, false)
	for x in [-0.1, 0.1]:
		var ear := _cyl(0.0, 0.07, 0.16, Vector3(x, 0.2, 0), black, _cat_head)
		ear.rotation.z = -x * 2.0
		_sphere_part(0.03, Vector3(x * 0.7, 0.03, 0.17), Color(0.95, 0.8, 0.2)).reparent(_cat_head, false)
	_sphere_part(0.035, Vector3(0.2, 0.08, 0.0), Color(0.9, 0.72, 0.2)).reparent(_cat_head, false)
	var tail := _cyl(0.04, 0.05, 0.6, Vector3(0, 0.25, -0.3), black)
	tail.rotation.x = 1.2
	_collider(Vector3(0.9, 1.1, 0.9), Vector3(0, 0.55, 0))

## Palmenschleuder [V Karte]: zurückgebogene Palme mit Korb an der Spitze
var _palm: Node3D
## Schrägaufzug (eigenes Aussehen, im Original nicht zu sehen): Holzkäfig auf zwei Kufen, zwei Schienen
## laufen die Stufen hinauf (lokal −Z zeigt zur Pyramide).
var _cage: Node3D
var _rails: Node3D

func _build_lift() -> void:
	_part(Vector3(2.2, 0.2, 2.2), Vector3(0, 0.1, 0), WOOD_DARK)
	_collider(Vector3(2.2, 0.2, 2.2), Vector3(0, 0.1, 0))
	_cage = Node3D.new()
	add_child(_cage)
	var wood := Color(0.62, 0.45, 0.26)
	for x in [-0.75, 0.75]:
		var skid := _part(Vector3(0.14, 0.12, 1.9), Vector3(x, 0.26, 0), WOOD_DARK, _cage)
		skid.name = "Kufe"
		_part(Vector3(0.14, 0.18, 0.3), Vector3(x, 0.3, -1.0), WOOD_DARK, _cage).rotation.x = 0.6
	_part(Vector3(1.7, 0.08, 1.7), Vector3(0, 0.36, 0), wood, _cage)
	for cx in [-0.8, 0.8]:
		for cz in [-0.8, 0.8]:
			_part(Vector3(0.09, 2.0, 0.09), Vector3(cx, 1.36, cz), wood, _cage)
	for y in [1.2, 2.32]:
		_part(Vector3(1.7, 0.07, 0.07), Vector3(0, y, 0.8), wood, _cage)
		_part(Vector3(1.7, 0.07, 0.07), Vector3(0, y, -0.8), wood, _cage)
		_part(Vector3(0.07, 0.07, 1.7), Vector3(0.8, y, 0), wood, _cage)
		_part(Vector3(0.07, 0.07, 1.7), Vector3(-0.8, y, 0), wood, _cage)
	_part(Vector3(1.8, 0.1, 1.8), Vector3(0, 2.4, 0), WOOD_DARK, _cage)
	_rails = Node3D.new()
	add_child(_rails)
	_lift_rails()

## Schienen bis zur obersten fertigen Stufe vor dem Aufzug
func _lift_rails() -> void:
	if _rails == null or world == null or world.state == null or oid < 0:
		return
	for c in _rails.get_children():
		c.queue_free()
	var n := world.state.lift_top(position, rotation.y).z
	if n < 1:
		return
	# Schienen liegen auf den Stufenkanten: Höhe = Abstand vom Aufzug + halbe Stufe
	var b := Cfg.BRICK
	var rail_len := n * b * sqrt(2.0)
	for x in [-0.75, 0.75]:
		var r := _part(Vector3(0.1, 0.1, rail_len), Vector3(x, n * b * 0.5 + b * 0.5 + 0.06, -n * b * 0.5), WOOD_DARK, _rails)
		r.rotation.x = PI * 0.25
		_part(Vector3(0.12, b * 0.5, 0.12), Vector3(x, b * 0.25, 0.0), WOOD_DARK, _rails)   # Bock unten

## Fahrt: Käfig hinauf (dur), oben kurz halten, leer zurück (dur)
func lift_ride(steps: int, dur: float) -> void:
	_lift_rails()
	if _cage == null:
		return
	var b := Cfg.BRICK
	var up := func(u: float) -> void:
		_cage.position = Vector3(0, u * steps * b + b * 0.55 * minf(1.0, u * steps * 2.0) * (1.0 if u < 0.999 else 0.0), -u * steps * b)
	var tw := create_tween()
	tw.tween_method(up, 0.0, 1.0, dur)
	tw.tween_interval(0.6)
	tw.tween_method(up, 1.0, 0.0, dur)

func _build_palm() -> void:
	_part(Vector3(1.4, 0.3, 1.4), Vector3(0, 0.15, 0), Color(0.6, 0.48, 0.3))
	_palm = Node3D.new()
	_palm.position = Vector3(0, 0.3, 0)
	_palm.rotation.x = -0.75
	add_child(_palm)
	var trunk := Color(0.5, 0.36, 0.2)
	for i in 6:
		_cyl(0.16 - i * 0.012, 0.18 - i * 0.012, 0.5, Vector3(0, 0.25 + i * 0.5, 0), trunk, _palm)
	var basket := _cyl(0.45, 0.32, 0.35, Vector3(0, 3.2, 0), Color(0.78, 0.62, 0.32), _palm)
	basket.name = "Basket"
	for a in 6:
		var leaf := _part(Vector3(0.25, 0.04, 1.3), Vector3(sin(a * TAU / 6) * 0.6, 3.5, cos(a * TAU / 6) * 0.6), Color(0.3, 0.55, 0.2), _palm)
		leaf.rotation.y = a * TAU / 6
		leaf.rotation.x = 0.35
	# Seil, das die Palme gespannt hält
	_part(Vector3(0.05, 0.05, 1.6), Vector3(0, 0.35, 0.9), Color(0.75, 0.68, 0.5))
	_collider(Vector3(1.4, 1.2, 1.4), Vector3(0, 0.6, 0))

## Conga-Trommel [V Karte „Darbuka“]: rote Kelchtrommel mit Goldbändern
func _build_conga() -> void:
	var red := Color(0.7, 0.2, 0.12)
	_cyl(0.28, 0.16, 0.45, Vector3(0, 0.55, 0), red)
	_cyl(0.13, 0.22, 0.3, Vector3(0, 0.2, 0), red)
	_cyl(0.3, 0.3, 0.04, Vector3(0, 0.79, 0), Color(0.93, 0.88, 0.75))
	for y in [0.42, 0.68]:
		_cyl(0.27 if y > 0.5 else 0.2, 0.27 if y > 0.5 else 0.2, 0.04, Vector3(0, y, 0), Color(0.9, 0.72, 0.25))
	_collider(Vector3(0.6, 0.8, 0.6), Vector3(0, 0.4, 0))

## Garderobe [V Karte]: blauer Schrank mit Bronzespiegel
func _build_wardrobe() -> void:
	_part(Vector3(1.4, 2.0, 0.6), Vector3(0, 1.0, 0), Color(0.2, 0.32, 0.6))
	_part(Vector3(1.5, 0.12, 0.7), Vector3(0, 2.05, 0), Color(0.85, 0.66, 0.25))
	_part(Vector3(0.05, 1.8, 0.02), Vector3(0, 1.0, 0.31), Color(0.85, 0.66, 0.25))
	var mirror := _cyl(0.32, 0.32, 0.04, Vector3(0.95, 1.4, 0), Color(0.8, 0.6, 0.32))
	mirror.rotation.z = PI * 0.5
	(mirror.material_override as StandardMaterial3D).metallic = 0.9
	(mirror.material_override as StandardMaterial3D).roughness = 0.2
	_part(Vector3(0.06, 1.4, 0.06), Vector3(0.95, 0.7, 0), WOOD_DARK)
	_collider(Vector3(1.6, 2.1, 0.7), Vector3(0, 1.05, 0))

## Ziegeltribok [V Karte]: A-Gestell, langer Wurfarm mit Gegengewicht und Schlinge
var _arm: Node3D
var _load: MeshInstance3D
func _build_tribok() -> void:
	_part(Vector3(3.2, 0.25, 2.2), Vector3(0, 0.12, 0), WOOD_DARK)
	for x in [-0.9, 0.9]:
		for z in [-0.8, 0.8]:
			var leg := _part(Vector3(0.18, 3.2, 0.18), Vector3(x * 0.55, 1.6, z), WOOD_DARK)
			leg.rotation.z = -x * 0.18
	_part(Vector3(0.2, 0.2, 1.9), Vector3(0, 3.1, 0), WOOD_DARK)
	_arm = Node3D.new()
	_arm.position = Vector3(0, 3.1, 0)
	_arm.rotation.z = 0.9
	add_child(_arm)
	_part(Vector3(5.0, 0.18, 0.2), Vector3(0.9, 0, 0), Color(0.55, 0.4, 0.24), _arm)
	_part(Vector3(0.8, 0.8, 0.8), Vector3(-1.4, -0.5, 0), Color(0.45, 0.42, 0.38), _arm)
	_load = _part(Vector3(0.5, 0.3, 0.5), Vector3(3.3, -0.2, 0), Cfg.MAT_COLORS[1], _arm)
	_collider(Vector3(3.2, 3.4, 2.2), Vector3(0, 1.7, 0))

## Tonkatapult [V Karte]: Wurfarm mit Ton-Kelle auf Rädern
func _build_catapult() -> void:
	_part(Vector3(2.4, 0.25, 1.4), Vector3(0, 0.55, 0), WOOD_DARK)
	for x in [-0.9, 0.9]:
		for z in [-0.75, 0.75]:
			var w := _cyl(0.4, 0.4, 0.15, Vector3(x, 0.4, z), Color(0.45, 0.32, 0.18))
			w.rotation.x = PI * 0.5
	_part(Vector3(0.2, 1.0, 1.2), Vector3(-0.3, 1.1, 0), WOOD_DARK)
	_arm = Node3D.new()
	_arm.position = Vector3(-0.3, 1.5, 0)
	_arm.rotation.z = 0.25
	add_child(_arm)
	_part(Vector3(2.0, 0.15, 0.15), Vector3(0.9, 0, 0), Color(0.55, 0.4, 0.24), _arm)
	_cyl(0.35, 0.25, 0.25, Vector3(1.9, 0.12, 0), Color(0.5, 0.36, 0.2), _arm)
	_load = _sphere_part(0.3, Vector3(1.9, 0.3, 0), CLAY_WET)
	_load.reparent(_arm, false)
	_collider(Vector3(2.4, 1.6, 1.6), Vector3(0, 0.8, 0))

## Taubenschlag [V Karte]: Turm aus Lehm mit Fluglöchern und Tauben
func _build_dovecote() -> void:
	_cyl(1.1, 1.3, 4.0, Vector3(0, 2.0, 0), Color(0.82, 0.7, 0.5))
	_cyl(0.0, 1.5, 1.2, Vector3(0, 4.6, 0), Color(0.72, 0.58, 0.38))
	for i in 8:
		var a := TAU * i / 8.0
		_part(Vector3(0.22, 0.3, 0.1), Vector3(sin(a) * 1.18, 2.4 + (i % 2) * 0.9, cos(a) * 1.18), Color(0.2, 0.15, 0.1)).rotation.y = a
	for i in 3:
		var a := TAU * i / 3.0 + 0.4
		_sphere_part(0.22, Vector3(sin(a) * 1.0, 5.3 - i * 0.2, cos(a) * 1.0), Color(0.92, 0.92, 0.95))
	_collider(Vector3(2.6, 5.0, 2.6), Vector3(0, 2.5, 0))

## Wurfarm schnellt hoch und senkt sich wieder (Tribok und Tonkatapult)
func fire() -> void:
	if _arm == null:
		return
	var rest := _arm.rotation.z
	var tw := create_tween()
	tw.tween_property(_arm, "rotation:z", rest - 1.9, 0.25).set_trans(Tween.TRANS_BACK)
	tw.tween_interval(0.4)
	tw.tween_property(_arm, "rotation:z", rest, 1.2).set_trans(Tween.TRANS_SINE)

## Palme schnellt nach vorn und spannt sich wieder (für alle sichtbar)
func palm_fire() -> void:
	if _palm == null:
		return
	var tw := create_tween()
	tw.tween_property(_palm, "rotation:x", 0.9, 0.15).set_trans(Tween.TRANS_BACK)
	tw.tween_interval(0.5)
	tw.tween_property(_palm, "rotation:x", -0.75, 1.5).set_trans(Tween.TRANS_SINE)

func _build_cot() -> void:
	_part(Vector3(1.0, 0.1, 2.2), Vector3(0, 0.45, 0), Color(0.82, 0.74, 0.45))
	for x in [-0.45, 0.45]:
		for z in [-1.0, 1.0]:
			_part(Vector3(0.08, 0.45, 0.08), Vector3(x, 0.22, z), WOOD_DARK)
	_part(Vector3(0.9, 0.15, 0.4), Vector3(0, 0.57, -0.85), Color(0.9, 0.85, 0.7))
	_collider(Vector3(1.0, 0.6, 2.2), Vector3(0, 0.3, 0))

func _build_monument() -> void:
	# Treppensockel; der Körper wächst mit jedem eingesetzten Ziegel (von unten nach oben).
	for i in 3:
		var w := 6.0 - i * 1.4
		var step := _part(Vector3(w, 0.5, w), Vector3(0, 0.25 + i * 0.5, 0), Color(0.86, 0.72, 0.48))
		step.material_override = WorldBuilder.brick_material(1)
	for i in 4:   # Gebetsmatten: rote Webmatten mit hellem Rand [eigene Gestaltung]
		var sp := ShabtiSim.mat_spot({"type": type, "pos": Vector3.ZERO, "rot": 0.0}, i)
		var edge := _part(Vector3(0.95, 0.04, 1.3), sp + Vector3(0, 0.02, 0), Color(0.85, 0.78, 0.55))
		_part(Vector3(0.8, 0.05, 1.15), Vector3(0, 0.01, 0), Color(0.6, 0.18, 0.14), edge)
		_mats.append(edge)
	_monument_body = Node3D.new()
	_monument_body.position.y = 1.5
	add_child(_monument_body)
	var stone := Color(0.86, 0.74, 0.52)
	var b := _monument_body
	match type:
		"obelisk":
			var cm := _cyl(0.5, 1.4, 21.0, Vector3(0, 10.5, 0), stone, b)
			(cm.mesh as CylinderMesh).radial_segments = 4
			cm.rotation.y = PI * 0.25
			var tip := _cyl(0.0, 0.5, 1.4, Vector3(0, 23.2, 0), GOLD)
			(tip.mesh as CylinderMesh).radial_segments = 4
			tip.rotation.y = PI * 0.25
			tip.name = "Tip"
		"anubis":
			# liegender Schakal auf einem Kasten
			_part(Vector3(2.4, 4.0, 3.6), Vector3(0, 2.0, 0), stone, b)
			_part(Vector3(1.6, 2.2, 3.0), Vector3(0, 5.1, 0.2), Color(0.18, 0.16, 0.15), b)
			_part(Vector3(1.0, 1.6, 1.2), Vector3(0, 6.9, -1.0), Color(0.18, 0.16, 0.15), b)
			_part(Vector3(0.5, 0.5, 1.1), Vector3(0, 6.7, -2.0), Color(0.18, 0.16, 0.15), b)
			for x in [-0.3, 0.3]:
				_part(Vector3(0.22, 1.2, 0.3), Vector3(x, 8.2, -0.9), Color(0.18, 0.16, 0.15), b)
			_part(Vector3(1.7, 0.2, 3.1), Vector3(0, 4.1, 0.2), GOLD, b)
		"tempel":
			# Pylon-Tor: zwei geböschte Türme, Türsturz, Säulen dahinter
			for x in [-2.0, 2.0]:
				var tower := _cyl(1.1, 1.6, 7.0, Vector3(x, 3.5, 0), stone, b)
				(tower.mesh as CylinderMesh).radial_segments = 4
				tower.rotation.y = PI * 0.25
				tower.scale = Vector3(1.0, 1.0, 0.6)
			_part(Vector3(1.8, 1.0, 1.4), Vector3(0, 5.6, 0), stone, b)
			_part(Vector3(1.8, 0.25, 1.5), Vector3(0, 6.15, 0), BLUE, b)
			for x in [-1.4, 0.0, 1.4]:
				_cyl(0.35, 0.4, 6.0, Vector3(x, 3.0, 2.4), stone.lightened(0.05), b)
			_part(Vector3(4.6, 0.5, 1.2), Vector3(0, 6.2, 2.4), stone, b)
		"sphinx":
			# liegender Löwenkörper mit Pharaonenkopf und Nemes-Tuch
			_part(Vector3(3.0, 2.6, 7.0), Vector3(0, 1.3, 0.8), stone, b)
			for x in [-1.0, 1.0]:
				_part(Vector3(0.9, 0.8, 2.6), Vector3(x, 0.4, -3.6), stone, b)
			_part(Vector3(2.2, 2.4, 2.2), Vector3(0, 3.8, -2.0), stone, b)
			_part(Vector3(2.6, 2.6, 1.6), Vector3(0, 4.2, -1.4), BLUE, b)
			_part(Vector3(1.8, 1.6, 0.4), Vector3(0, 3.7, -3.15), stone.darkened(0.05), b)
			_part(Vector3(2.62, 0.22, 1.62), Vector3(0, 5.0, -1.4), GOLD, b)
		"koloss":
			# sitzender Pharao auf einem Thron
			_part(Vector3(3.6, 4.0, 3.6), Vector3(0, 2.0, 0.6), stone, b)
			_part(Vector3(2.6, 4.8, 2.0), Vector3(0, 6.4, 0.9), stone, b)
			for x in [-0.7, 0.7]:
				_part(Vector3(0.9, 0.9, 2.6), Vector3(x, 4.4, -0.8), stone, b)
				_part(Vector3(0.9, 4.0, 0.9), Vector3(x, 2.0, -1.8), stone, b)
			_part(Vector3(1.8, 2.0, 1.8), Vector3(0, 9.8, 0.8), stone, b)
			_part(Vector3(2.4, 2.4, 1.6), Vector3(0, 10.2, 1.2), BLUE, b)
			_part(Vector3(1.4, 1.6, 1.4), Vector3(0, 11.8, 0.8), Color(0.92, 0.9, 0.84), b)
			_part(Vector3(2.42, 0.2, 1.62), Vector3(0, 11.0, 1.2), GOLD, b)
	for c in b.get_children():
		if c is MeshInstance3D and (c.material_override as StandardMaterial3D).albedo_color == stone:
			c.material_override = WorldBuilder.brick_material(1)
	_collider(Vector3(6.0, 1.5, 6.0), Vector3(0, 0.75, 0))
	var beacon := Label3D.new()
	beacon.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	beacon.font_size = 64
	beacon.outline_size = 12
	beacon.pixel_size = 0.01
	beacon.position.y = 4.0
	beacon.name = "Beacon"
	add_child(beacon)

var _polish_brick: MeshInstance3D

func _build_polish() -> void:
	_part(Vector3(1.6, 0.8, 1.6), Vector3(0, 0.4, 0), WOOD_DARK)
	var stone := _cyl(0.75, 0.8, 0.25, Vector3(0, 0.92, 0), Color(0.78, 0.76, 0.7))
	stone.name = "Stone"
	_polish_brick = _part(Vector3(0.9, 0.9, 0.9), Vector3(0, 1.5, 0), Cfg.MAT_COLORS[1])
	_collider(Vector3(1.6, 1.1, 1.6), Vector3(0, 0.55, 0))
	# Holzpodest je Arbeitsplatz (0.9.62, eigenes Aussehen – im Video Ziegelstufen, B vI 0:28:24): Kasten mit zwei
	# Stufen nach außen, Sitzbrett auf Tischhöhe, Leisten an den Kanten; der zweite erscheint erst mit Mannschaft 2
	var h := Cfg.WORK_SEAT_H
	for sp in Cfg.WORK_SPOTS.polierstein:
		var seat := Node3D.new()
		seat.position = sp
		add_child(seat)
		var out := signf(sp.x)
		_part(Vector3(0.6, h - 0.06, 0.6), Vector3(0, (h - 0.06) * 0.5, 0), WOOD_DARK, seat)
		_part(Vector3(0.25, h * 0.62, 0.6), Vector3(out * 0.425, h * 0.31, 0), WOOD, seat)
		_part(Vector3(0.25, h * 0.31, 0.6), Vector3(out * 0.675, h * 0.155, 0), WOOD.lightened(0.08), seat)
		_part(Vector3(0.7, 0.06, 0.7), Vector3(0, h - 0.03, 0), WOOD.lightened(0.12), seat)
		for z in [-0.31, 0.31]:
			_part(Vector3(0.64, 0.08, 0.04), Vector3(0, h * 0.5, z), WOOD.darkened(0.25), seat)
		_mats.append(seat)

func _build_trolley() -> void:
	# Königlicher Karren: weiß-blau bemalte Wanne auf vier Rädern mit Schiebestange [V]
	collision_layer = WorldBuilder.L_INTERACT   # nicht begehbar/blockierend, damit der Schieber nicht hängen bleibt
	_part(Vector3(2.0, 0.15, 2.6), Vector3(0, 0.75, 0), WOOD)
	for sgn in [-1, 1]:
		_part(Vector3(0.12, 0.7, 2.6), Vector3(sgn * 0.95, 1.15, 0), Color(0.95, 0.93, 0.88))
		_part(Vector3(0.14, 0.12, 2.62), Vector3(sgn * 0.95, 1.2, 0), BLUE)
	for sgn in [-1, 1]:
		_part(Vector3(2.0, 0.7, 0.12), Vector3(0, 1.15, sgn * 1.25), Color(0.95, 0.93, 0.88))
	for x in [-1.05, 1.05]:
		for z in [-0.9, 0.9]:
			var w := _cyl(0.45, 0.45, 0.12, Vector3(x, 0.45, z), WOOD_DARK)
			w.rotation.z = PI * 0.5
	var bar := _cyl(0.05, 0.05, 2.0, Vector3(0, 1.5, 1.7), GOLD)
	bar.rotation.z = PI * 0.5
	_stack_root = Node3D.new()
	_stack_root.position.y = 1.2
	add_child(_stack_root)
	_collider(Vector3(2.2, 1.6, 3.2), Vector3(0, 0.8, 0))

func _build_post() -> void:
	# Holzpfahl mit Wimpel und Werkzeugablage [A]
	_part(Vector3(1.6, 0.1, 1.6), Vector3(0, 0.05, 0), WOOD_DARK)
	_cyl(0.08, 0.1, 2.8, Vector3(0, 1.4, 0), WOOD)
	_part(Vector3(0.9, 0.5, 0.04), Vector3(0.45, 2.5, 0), BLUE).name = "Flag"
	_part(Vector3(1.2, 0.35, 0.6), Vector3(0, 0.27, 0.45), WOOD.lightened(0.1))
	var l := Label3D.new()
	l.name = "ModeLabel"
	l.font_size = 64
	l.pixel_size = 0.006
	l.outline_size = 10
	l.modulate = Color(1, 0.95, 0.8)
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.position = Vector3(0, 3.2, 0)
	add_child(l)
	_collider(Vector3(1.4, 2.8, 1.4), Vector3(0, 1.4, 0))

func _build_market() -> void:
	# Stand mit türkis-weißem Dach, drei Sockeln für die Angebote [V: SHABTI-MARKT]
	_part(Vector3(4.5, 1.0, 1.2), Vector3(0, 0.5, 0.6), Color(0.30, 0.22, 0.45))
	_part(Vector3(4.6, 0.1, 1.3), Vector3(0, 1.05, 0.6), WOOD_DARK)
	for x in [-2.1, 2.1]:
		for z in [-0.4, 1.2]:
			_part(Vector3(0.14, 3.0, 0.14), Vector3(x, 1.5, z), WOOD_DARK)
	for i in 9:
		_part(Vector3(0.5, 0.06, 2.0), Vector3(-2.0 + i * 0.5, 3.05, 0.4), Color(0.22, 0.62, 0.62) if i % 2 == 0 else Color(0.95, 0.95, 0.92))
	_sign("SHABTI-MARKT", Vector3(0, 3.55, -0.55), 64)
	# 0.9.35: Podeste mit schwebenden Schildern [V vT 0:17:50] und Gong rechts auf der Theke [B]; Farben eigen
	for i in Cfg.SHABTI_OFFERS:
		var x: float = MARKET_SLOT_X[i]
		_part(Vector3(0.8, 0.22, 0.8), Vector3(x, 1.21, 0.6), Color(0.86, 0.80, 0.66))
		var lb := Label3D.new()
		lb.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		lb.font_size = 34
		lb.outline_size = 10
		lb.pixel_size = 0.004
		lb.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM  # wächst nach oben, nicht in die Figur
		lb.no_depth_test = true  # Dachkante und Köpfe verdecken das Schild nicht
		lb.position = Vector3(x, 2.5, 0.6)
		add_child(lb)
		_mk_labels.append(lb)
		_mk_figs.append(null)
	_mk_timer = Label3D.new()
	_mk_timer.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_mk_timer.font_size = 44
	_mk_timer.outline_size = 10
	_mk_timer.pixel_size = 0.0045
	_mk_timer.modulate = Color(1, 0.95, 0.8)
	_mk_timer.position = Vector3(0, 4.05, -0.55)
	add_child(_mk_timer)
	# 0.9.36: Faltvorhang hinter der Theke, solange der Markt zu ist [V vG 0:07:24]; Falten aus schmalen Bahnen
	_mk_curtain = Node3D.new()
	add_child(_mk_curtain)
	_part(Vector3(4.2, 0.08, 0.08), Vector3(0, 2.95, -0.3), WOOD_DARK, _mk_curtain)
	for i in 14:
		_part(Vector3(0.3, 1.8, 0.04), Vector3(-1.95 + i * 0.3, 2.0, -0.3 + (0.04 if i % 2 == 0 else -0.04)), Color(0.93, 0.88, 0.76) if i % 2 == 0 else Color(0.85, 0.79, 0.66), _mk_curtain)
	# Gong: Holzrahmen mit hängender Bronzescheibe
	for gx in [MARKET_GONG_X - 0.45, MARKET_GONG_X + 0.45]:
		_part(Vector3(0.08, 1.3, 0.08), Vector3(gx, 1.75, 0.6), WOOD_DARK)
	_part(Vector3(1.0, 0.08, 0.08), Vector3(MARKET_GONG_X, 2.4, 0.6), WOOD_DARK)
	_part(Vector3(1.2, 1.0, 1.2), Vector3(MARKET_GONG_X, 0.5, 0.6), Color(0.30, 0.22, 0.45))
	var disc := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.36
	cm.bottom_radius = 0.36
	cm.height = 0.05
	disc.mesh = cm
	disc.material_override = WorldBuilder.mat(Color(0.78, 0.55, 0.22))
	disc.rotation = Vector3(PI * 0.5, 0, 0)
	disc.position = Vector3(MARKET_GONG_X, 1.85, 0.6)
	add_child(disc)
	_mk_gong = disc
	_collider(Vector3(6.0, 2.4, 1.4), Vector3(0.6, 1.2, 0.6))
	if world and world.state:
		market_refresh(world.state)

const MARKET_SLOT_X := [-1.4, 0.0, 1.4]
const MARKET_GONG_X := 2.75
var _mk_labels: Array[Label3D] = []
var _mk_figs := []
var _mk_timer: Label3D
var _mk_curtain: Node3D
var _mk_gong: Node3D
var _mk_sig := ""

## Platz am Markt aus einem Treffpunkt in Weltkoordinaten: 0..2 Figur, 3 Gong, -1 sonst.
func market_slot(world_pos: Vector3) -> int:
	var lx := (global_transform.affine_inverse() * world_pos).x
	if lx > MARKET_GONG_X - 0.6:
		return Cfg.SHABTI_OFFERS
	for i in Cfg.SHABTI_OFFERS:
		if absf(lx - MARKET_SLOT_X[i]) < 0.65:
			return i
	return -1

## Figuren und Schilder nach den Angeboten [V: Name in Materialfarbe, „MATERIAL · Preis“, Eigenschaften +/−]
func market_refresh(ws: WorldState) -> void:
	var shut := ws.placed_count < Cfg.SHABTI_MARKET_UNLOCK   # vor der Öffnung leere Podeste [V vG 0:07:24]
	var sig := str(ws.offers) + str(shut)
	if sig == _mk_sig:
		return
	_mk_sig = sig
	for i in _mk_labels.size():
		if _mk_figs[i] != null:
			_mk_figs[i].queue_free()
			_mk_figs[i] = null
		var lb: Label3D = _mk_labels[i]
		if shut or i >= ws.offers.size():
			lb.text = ""
			continue
		var o: Dictionary = ws.offers[i]
		var col: Color = Cfg.SHABTI_TIER_COLORS[int(o.tier)]
		if ShabtiSim.is_sold(o):
			# 0.9.36: schräges cremefarbenes Brett mit „VERKAUFT“ in Rot und dem Käufer [V v2 0:10:27]
			lb.text = ""
			var board := Node3D.new()
			board.position = Vector3(MARKET_SLOT_X[i], 1.75, 0.6)
			board.rotation = Vector3(0, 0, 0.12)
			add_child(board)
			_part(Vector3(0.95, 0.55, 0.05), Vector3.ZERO, Color(0.92, 0.86, 0.70), board)
			_part(Vector3(0.06, 0.45, 0.06), Vector3(0, -0.45, 0), WOOD_DARK, board)
			var sl := Label3D.new()
			sl.text = "VERKAUFT\n%s" % o.by
			sl.font_size = 40
			sl.pixel_size = 0.004
			sl.outline_size = 6
			sl.modulate = Color(0.78, 0.10, 0.08)
			sl.outline_modulate = Color(0.95, 0.9, 0.78)
			sl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			sl.no_depth_test = true
			board.add_child(sl)
			_mk_figs[i] = board   # wird beim nächsten Abgleich wie eine Figur entfernt
			continue
		var fig := ShabtiView.figure(col, 0.75, int(o.tier))
		fig.position = Vector3(MARKET_SLOT_X[i], 1.32, 0.6)
		add_child(fig)
		_mk_figs[i] = fig
		var lines := ["%s" % o.name, "%s · %s" % [str(Cfg.SHABTI_TIERS[int(o.tier)]).to_upper(), Ui.fmt(int(o.price))]]
		for t in o.traits:
			var tr: Dictionary = Cfg.SHABTI_TRAITS.get(t, {"name": t, "good": true})
			lines.append("%s %s" % ["+" if tr.good else "−", tr.name])
		lb.text = "\n".join(lines)
		lb.modulate = col.lightened(0.45)

# --- Antrieb ------------------------------------------------------------------
var _spin: Node3D            # dreht sich mit der Welle
var _spin_axis := Vector3.FORWARD
var _pump: Node3D

func _torus(r_in: float, r_out: float, pos: Vector3, color: Color, parent: Node3D) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = r_in
	tm.outer_radius = r_out
	tm.rings = 32
	tm.ring_segments = 8
	mi.mesh = tm
	mi.material_override = WorldBuilder.mat(color)
	mi.position = pos
	parent.add_child(mi)
	return mi

## Speichenrad in der lokalen XY-Ebene (Achse Z).
func _wheel(parent: Node3D, r: float, width: float, spokes: int, color: Color, paddles := 0, pots := false) -> void:
	for z in [-width * 0.5, width * 0.5]:
		var rim := _torus(r - 0.14, r, Vector3(0, 0, z), color, parent)
		rim.rotation.x = PI * 0.5
	for i in spokes:
		var a := TAU * i / spokes
		var sp := _part(Vector3(0.12, r * 2.0 - 0.2, 0.12), Vector3.ZERO, WOOD_DARK, parent)
		sp.rotation.z = a
	for i in paddles:
		var a := TAU * i / paddles
		var pd := _part(Vector3(0.1, 0.7, width), Vector3(cos(a) * (r - 0.1), sin(a) * (r - 0.1), 0), color.lightened(0.1), parent)
		pd.rotation.z = a
		if pots and i % 2 == 0:
			_cyl(0.18, 0.13, 0.36, Vector3(cos(a) * (r + 0.15), sin(a) * (r + 0.15), 0), Color(0.68, 0.36, 0.20), parent)
	var hub := _cyl(0.3, 0.3, width + 0.5, Vector3.ZERO, WOOD_DARK, parent)
	hub.rotation.x = PI * 0.5

func _band(parent: Node3D, pos: Vector3, r: float) -> void:
	var b := _cyl(r, r, 0.12, pos, BLUE, parent)
	b.rotation.x = PI * 0.5

func _build_crank() -> void:
	# Handkurbel [V]: Holzbock mit Speichenrad und Griff, Wellenstummel nach hinten
	_part(Vector3(1.5, 0.25, 1.5), Vector3(0, 0.12, 0), WOOD_DARK)
	_part(Vector3(0.35, 1.5, 0.35), Vector3(0, 0.95, 0), WOOD)
	for x in [-0.55, 0.55]:
		var leg := _part(Vector3(0.12, 1.4, 0.12), Vector3(x, 0.75, 0), WOOD_DARK)
		leg.rotation.z = -x * 0.5
	_part(Vector3(0.5, 0.5, 1.2), Vector3(0, 1.25, -0.6), WOOD_DARK)
	_band(self, Vector3(0, 1.25, -1.15), 0.24)
	_cyl(0.12, 0.12, 0.45, Vector3(0, 2.05, 0), Color(0.92, 0.88, 0.78))
	_spin = Node3D.new()
	_spin.position = Vector3(0, 1.25, 0.25)
	add_child(_spin)
	_wheel(_spin, 0.7, 0.12, 6, WOOD, 0)
	var handle := _cyl(0.06, 0.06, 0.45, Vector3(0.55, 0, 0.25), Color(0.85, 0.74, 0.5), _spin)
	handle.rotation.x = PI * 0.5
	_spin_axis = Vector3(0, 0, 1)
	_collider(Vector3(1.4, 2.0, 1.4), Vector3(0, 1.0, 0))

func _build_treadwheel() -> void:
	# Tretrad: großes Laufrad zwischen zwei Böcken
	for x in [-1.3, 1.3]:
		for z in [-1.2, 1.2]:
			var leg := _part(Vector3(0.18, 3.0, 0.18), Vector3(x, 1.4, z * 0.6), WOOD_DARK)
			leg.rotation.z = -signf(z) * 0.0
			leg.rotation.x = signf(z) * 0.35
	_part(Vector3(2.9, 0.2, 0.3), Vector3(0, 2.6, 0), WOOD_DARK)
	_spin = Node3D.new()
	_spin.position = Vector3(0, 2.3, 0)
	_spin.rotation.y = PI * 0.5
	add_child(_spin)
	# 0.9.122: offene Trommel, damit die Läufer (bis 3 nebeneinander) von außen zu sehen sind:
	# Speichen nur an den beiden Radkränzen (nicht mehr mitten durch die Läuferbahn), schmale Sprossen mit breiten Lücken.
	_wheel(_spin, 2.1, 1.8, 0, WOOD, 0)
	for side in [-0.9, 0.9]:
		for i in 4:
			var sp := _part(Vector3(0.12, 4.0, 0.12), Vector3(0, 0, side), WOOD_DARK, _spin)
			sp.rotation.z = TAU * i / 8.0
	for i in 16:
		var a := TAU * i / 16.0
		var rung := _part(Vector3(0.1, 0.18, 1.8), Vector3(cos(a) * 2.0, sin(a) * 2.0, 0), WOOD.lightened(0.1), _spin)
		rung.rotation.z = a
	_spin_axis = Vector3(0, 0, 1)
	_collider(Vector3(2.2, 4.4, 4.4), Vector3(0, 2.2, 0))

func _build_waterwheel() -> void:
	# Nil-Wasserrad [V]: großes Schaufelrad mit Tonkrügen auf einem Holzgestell, taucht in den Nil
	for x in [-1.6, 1.6]:
		_part(Vector3(0.3, 4.6, 0.3), Vector3(x, 2.1, 0), WOOD_DARK)
		var br := _part(Vector3(0.18, 3.8, 0.18), Vector3(x, 1.6, 1.0), WOOD_DARK)
		br.rotation.x = 0.5
	_part(Vector3(3.6, 0.3, 0.3), Vector3(0, 4.3, 0), WOOD_DARK)
	_spin = Node3D.new()
	_spin.position = Vector3(0, 3.0, -1.2)
	_spin.rotation.y = PI * 0.5
	add_child(_spin)
	_wheel(_spin, 3.2, 1.4, 10, WOOD, 20, true)
	_spin_axis = Vector3(0, 0, 1)
	_collider(Vector3(3.6, 6.0, 4.0), Vector3(0, 3.0, -0.6))

func _build_mudwheel() -> void:
	# Nil-Schlammrad: Schöpfrad mit Eimern und Rutsche
	_part(Vector3(2.4, 0.3, 2.4), Vector3(0, 0.15, 0), WOOD_DARK)
	for x in [-0.9, 0.9]:
		_part(Vector3(0.22, 2.6, 0.22), Vector3(x, 1.4, 0), WOOD_DARK)
	var chute := _part(Vector3(0.7, 0.12, 2.0), Vector3(0, 2.0, 1.2), WOOD)
	chute.rotation.x = 0.35
	_part(Vector3(0.6, 0.2, 0.5), Vector3(0, 1.5, 2.2), CLAY_WET)
	_spin = Node3D.new()
	_spin.position = Vector3(0, 1.8, -0.2)
	_spin.rotation.y = PI * 0.5
	add_child(_spin)
	_wheel(_spin, 1.5, 0.9, 6, WOOD, 10, true)
	_spin_axis = Vector3(0, 0, 1)
	_collider(Vector3(2.4, 3.4, 2.4), Vector3(0, 1.7, 0))

var _trog_fill: MeshInstance3D

## Lehmbagger (0.9.12, eigenes Aussehen): hohes dunkles Schöpfrad mit Töpfen im Holzgestell,
## vorne ein Trog, der sich mit Ton füllt, unten der Antriebskasten mit Goldrand für die Welle [B v5 2:53:34].
func _build_dredger() -> void:
	_part(Vector3(2.4, 0.3, 2.4), Vector3(0, 0.15, 0), WOOD_DARK)
	for x in [-1.0, 1.0]:
		_part(Vector3(0.24, 3.6, 0.24), Vector3(x, 1.9, -0.3), WOOD_DARK)
		var strut := _part(Vector3(0.16, 2.6, 0.16), Vector3(x, 1.4, 0.45), WOOD_DARK)
		strut.rotation.x = -0.35
	_part(Vector3(2.2, 0.2, 0.24), Vector3(0, 3.6, -0.3), WOOD_DARK)
	# Antriebskasten mit Goldrand und blauer Kante
	_part(Vector3(0.9, 0.6, 0.7), Vector3(0, 0.6, -0.3), WOOD)
	_part(Vector3(0.96, 0.08, 0.76), Vector3(0, 0.92, -0.3), GOLD)
	_part(Vector3(0.96, 0.06, 0.76), Vector3(0, 0.32, -0.3), BLUE)
	# Trog vorne
	_plank_box(Vector3(1.6, 0.5, 0.9), Vector3(0, 0.3, 0.85), WOOD)
	_trog_fill = _part(Vector3(1.4, 0.1, 0.7), Vector3(0, 0.4, 0.85), CLAY_WET)
	_trog_fill.visible = false
	_spin = Node3D.new()
	_spin.position = Vector3(0, 2.2, -0.3)
	_spin.rotation.y = PI * 0.5
	add_child(_spin)
	_wheel(_spin, 1.9, 0.8, 8, Color(0.26, 0.18, 0.11), 12, true)
	_spin_axis = Vector3(0, 0, 1)
	_collider(Vector3(2.4, 4.2, 2.4), Vector3(0, 2.1, 0))

var _heap_body: MeshInstance3D

## Lehmhaufen [V]: Bretterrahmen, darin ein Hügel aus nassem Ton, der mit dem Füllstand wächst.
func _build_clayheap() -> void:
	_plank_box(Vector3(2.6, 0.45, 2.6), Vector3(0, 0.0, 0), WOOD)
	_heap_body = _sphere_part(1.15, Vector3(0, 0.3, 0), CLAY_WET)
	_collider(Vector3(2.6, 1.0, 2.6), Vector3(0, 0.5, 0))

func _sphere_part(r: float, pos: Vector3, c: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = r
	sm.height = r
	sm.is_hemisphere = true
	mi.mesh = sm
	mi.material_override = WorldBuilder.mat(c)
	mi.position = pos
	add_child(mi)
	return mi

func _build_bellows() -> void:
	# Topfblasebalg: Tontopf mit Blasebalg und Düse in Blasrichtung
	_cyl(0.55, 0.45, 0.9, Vector3(0, 0.45, 0), Color(0.70, 0.40, 0.22))
	_pump = Node3D.new()
	_pump.position = Vector3(0, 1.0, 0)
	add_child(_pump)
	_part(Vector3(0.9, 0.35, 0.9), Vector3(0, 0.18, 0), Color(0.55, 0.38, 0.24), _pump)
	_part(Vector3(0.95, 0.08, 0.95), Vector3(0, 0.4, 0), WOOD_DARK, _pump)
	var noz := _cyl(0.08, 0.15, 0.9, Vector3(0, 0.6, 0.7), Color(0.55, 0.45, 0.3))
	noz.rotation.x = PI * 0.5
	_part(Vector3(0.4, 0.4, 0.6), Vector3(0, 0.4, -0.75), WOOD_DARK)
	_band(self, Vector3(0, 0.4, -1.1), 0.2)
	_collider(Vector3(1.2, 1.5, 1.2), Vector3(0, 0.75, 0))

func _build_kiln() -> void:
	# Brennofen [V]: bollernder Lehmkuppelofen mit Glut
	_cyl(1.1, 1.2, 0.5, Vector3(0, 0.25, 0), Color(0.60, 0.40, 0.26))
	var dome := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 1.05
	sm.height = 1.6
	sm.is_hemisphere = true
	dome.mesh = sm
	dome.material_override = WorldBuilder.mat(Color(0.66, 0.44, 0.28))
	dome.position.y = 0.5
	add_child(dome)
	_cyl(0.18, 0.22, 0.8, Vector3(0.3, 1.7, -0.2), Color(0.55, 0.36, 0.22))
	_smoke = Fx.smoke(self, Vector3(0.3, 2.15, -0.2), true)
	var glow := _part(Vector3(0.6, 0.45, 0.1), Vector3(0, 0.75, 1.02), Color(1.0, 0.45, 0.1))
	var gm := glow.material_override as StandardMaterial3D
	gm.emission_enabled = true
	gm.emission = Color(1.0, 0.45, 0.12)
	gm.emission_energy_multiplier = 3.0
	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.55, 0.2)
	light.light_energy = 1.6
	light.omni_range = Cfg.BRENNOFEN_RANGE + 1.0
	light.position = Vector3(0, 0.8, 1.4)
	add_child(light)
	_collider(Vector3(2.2, 1.6, 2.2), Vector3(0, 0.8, 0))

func _build_claw() -> void:
	# Zahnradhand: angetriebener Greifarm auf einem Getriebekasten
	_part(Vector3(1.4, 0.9, 1.4), Vector3(0, 0.45, 0), WOOD_DARK)
	_band(self, Vector3(0, 0.6, -0.75), 0.22)
	_pump = Node3D.new()
	_pump.position = Vector3(0, 1.0, 0)
	add_child(_pump)
	var arm := _part(Vector3(0.2, 0.2, 2.0), Vector3(0, 0.4, 0.7), WOOD, _pump)
	arm.rotation.x = -0.3
	_part(Vector3(0.5, 0.3, 0.2), Vector3(0, 0.0, 1.65), Color(0.55, 0.45, 0.3), _pump)
	for x in [-0.2, 0.2]:
		_part(Vector3(0.08, 0.45, 0.08), Vector3(x, -0.25, 1.7), Color(0.4, 0.35, 0.3), _pump)
	_collider(Vector3(1.4, 1.2, 1.4), Vector3(0, 0.6, 0))

# --- Zustand anzeigen --------------------------------------------------------
func apply(d: Dictionary) -> void:
	data = d.duplicate(true)
	position = d.pos
	rotation.y = float(d.rot)
	if not _mats.is_empty() and MachineSim.UPGRADES.has(type):
		# Ohne Mannschafts-Upgrade (z. B. Polierstein seit 0.9.116) zählen die festen Plätze
		var n: int = ShabtiSim.job_slots(type)
		if not MachineSim.upgrade_levels(type, "crew").is_empty():
			n = int(MachineSim.level_value_of(type, data, "crew"))
		for i in _mats.size():
			_mats[i].visible = i < n
	match type:
		"rack":
			for i in _fills.size():
				var m: Dictionary = data.molds[i]
				var st := int(m.state)
				var fill := clampf(float(m.clay) / Cfg.MOLD_CLAY_G, 0.0, 1.0)
				var f := _fills[i]
				f.visible = st != WorldState.MOLD_EMPTY or fill > 0.0
				f.scale.y = maxf(fill, 0.05) if st == WorldState.MOLD_EMPTY else 1.0
				f.position.y = float(f.get_meta("base", 0.2)) + 0.3 * f.scale.y
				var mat := f.material_override as StandardMaterial3D
				var gold := st == WorldState.MOLD_READY and bool(m.get("gold", false))
				mat.albedo_color = Cfg.MAT_COLORS[4] if gold else (Cfg.MAT_COLORS[1] if st == WorldState.MOLD_READY else CLAY_WET)
				mat.emission_enabled = gold      # goldener Ziegel leuchtet [B v5 2:01:31]
				if gold:
					mat.emission = Color(1.0, 0.8, 0.25)
					mat.emission_energy_multiplier = 1.2
		"ziegeltribok", "tonkatapult":
			if _load:
				_load.visible = (type == "tonkatapult" and int(d.get("clay", 0)) > 0) or (type == "ziegeltribok" and not (d.get("bricks", []) as Array).is_empty())
			if type == "tonkatapult" and world and world.state and float(d.get("fired", 0.0)) > world.state.play_time - 0.2:
				fire()
		"lehmhaufen":
			var lf := clampf(float(data.clay) / maxf(1.0, MachineSim.clay_cap_g("lehmhaufen", data)), 0.0, 1.0)
			_heap_body.visible = lf > 0.0
			_heap_body.scale = Vector3(0.35 + 0.65 * lf, 0.1 + 1.6 * lf, 0.35 + 0.65 * lf)
		"tonschoepfer":
			var tf := clampf(float(data.get("acc", 0.0)) / maxf(1.0, PowerSim.dredger_cap(data)), 0.0, 1.0)
			_trog_fill.visible = tf > 0.02
			_trog_fill.scale.y = 1.0 + 3.0 * tf
			_trog_fill.position.y = 0.4 + 0.15 * tf
		"hopper":
			var hf := clampf(float(data.clay) / maxf(1.0, MachineSim.clay_cap_g("hopper", data)), 0.0, 1.0)
			_hopper_fill.visible = hf > 0.0
			_hopper_fill.position.y = 2.0 + 0.9 * hf
		"crate":
			for c in _stack_root.get_children():
				c.queue_free()
			var n := (data.bricks as Array).size()
			for i in mini(n, 9):
				var b := _part(Vector3(0.55, 0.55, 0.55), Vector3(-0.6 + (i % 3) * 0.6, 0.28 + (i / 3) * 0.57, 0), Cfg.MAT_COLORS[1], _stack_root)
				b.material_override = WorldBuilder.brick_material(int((data.bricks as Array)[i]))
		"polierrad", "glasurofen", "druckpresse", "schreiberbank", "siebschale", "wiegesieb", "goldtiegel", "goldtruhe":
			MachineModels.apply(self)
		"herd":
			var st := str(data.get("stage", ""))
			if _herd_glow:
				_herd_glow.emission_energy_multiplier = 0.2 + 3.0 * float(data.get("heat", 0.0)) if st == "brau" else 0.2
			var col := HerdSim.mix_color(str(data.get("a", "")), str(data.get("b", "")), float(data.get("share", 0.5)))
			for g in _herd_glasses:
				(g.material_override as StandardMaterial3D).albedo_color = col if st == "fertig" else Color(0.85, 0.92, 0.95)
		"saenfte":
			# mit Fahrgast keine Kollision (die Figur sitzt mittendrin), danach wieder fest
			collision_layer = (WorldBuilder.L_WORLD | WorldBuilder.L_INTERACT) if str(d.get("rider", "")) == "" else 0
		"tablett":
			var tcol := HerdSim.mix_color(str(data.get("a", "")), str(data.get("b", "")), float(data.get("share", 0.5)))
			for i in _tray_glasses.size():
				_tray_glasses[i].visible = i < int(data.get("left", 0))
				if not HerdSim.is_crate(data):   # Flaschen bleiben grün
					(_tray_glasses[i].material_override as StandardMaterial3D).albedo_color = tcol
		"polierstein":
			_polish_brick.visible = int(data.mud) + int(data.pol) > 0
			if _polish_brick.visible:
				_polish_brick.material_override = WorldBuilder.brick_material(Cfg.MAT_PLAIN if int(data.mud) > 0 else Cfg.MAT_POLISHED)
		"karren":
			for c in _stack_root.get_children():
				c.queue_free()
			var nb := (data.bricks as Array).size()
			for i in mini((nb + 9) / 10, 9):
				var b := _part(Vector3(0.55, 0.45, 0.75), Vector3(-0.6 + (i % 3) * 0.6, 0.23, -0.8 + (i / 3) * 0.8), Cfg.MAT_COLORS[1], _stack_root)
				b.material_override = WorldBuilder.brick_material(int((data.bricks as Array)[mini(i * 10, nb - 1)]))
		"obelisk", "anubis", "tempel", "sphinx", "koloss":
			var need := float(Cfg.PLANS[type].need)
			var f2 := clampf(float(data.filled) / need, 0.0, 1.0)
			_monument_body.visible = f2 > 0.0
			if type == "obelisk":
				_monument_body.scale = Vector3(1, maxf(f2, 0.02), 1)
			else:
				# Teile erscheinen von unten nach oben, so wie Ziegel eingesetzt werden
				var top := float(MONUMENT_HEIGHT[type]) * f2
				for c in _monument_body.get_children():
					c.visible = f2 >= 1.0 or c.position.y - (c.mesh as Mesh).get_aabb().size.y * 0.5 * c.scale.y <= top
			if has_node("Tip"):
				get_node("Tip").visible = f2 >= 1.0
			var beacon: Label3D = get_node("Beacon")
			beacon.text = "" if f2 >= 1.0 else "%d / %d" % [int(data.filled), int(need)]
			beacon.position.y = 1.5 + float(MONUMENT_HEIGHT[type]) * maxf(f2, 0.02) + 2.0

## Eine Wiederholung beim Training (alle sehen die Hantel hochgehen).
func rep() -> void:
	_rep = 1.0

func _process(delta: float) -> void:
	if type == "saenfte" and world and world.state:
		_follow_rider()
	if _mk_timer and world and world.state:
		# „Neue Gesichter in m:ss“ über dem Stand [V v2 0:09:57]
		var ws := world.state
		var shut := ws.placed_count < Cfg.SHABTI_MARKET_UNLOCK
		_mk_curtain.visible = shut
		_mk_timer.text = ("ÖFFNET BEI %s ZIEGELN\n%s / %s" % [Ui.fmt(Cfg.SHABTI_MARKET_UNLOCK), Ui.fmt(ws.placed_count), Ui.fmt(Cfg.SHABTI_MARKET_UNLOCK)]) if shut \
			else "Neue Gesichter in %s" % TraderMenu._mmss(maxf(0.0, Cfg.SHABTI_OFFER_REFRESH - ws.offer_t))
		market_refresh(ws)
	if _cat_head and world and world.state:
		var purring := float(data.get("purr_until", 0.0)) > world.state.play_time
		_purr_fx += delta * (18.0 if purring else 1.2)
		_cat_head.rotation.z = sin(_purr_fx) * (0.04 if purring else 0.08)
		_cat_head.position.y = 0.92 + (sin(_purr_fx * 2.0) * 0.006 if purring else 0.0)
	if _horn and world and world.state:
		_horn.rotation.z = sin(world.state.play_time * 30.0) * 0.02 if world.state.horn_until - world.state.play_time > Cfg.HORN_TIME - 2.0 else 0.0
	if _boat and world and world.state:
		# Boot fährt beim Anlegen ein und beim Ablegen hinaus
		var tr := world.state.trader
		var here := bool(tr.here)
		_boat.visible = here
		if here:
			var since := Cfg.TRADER_STAY - float(tr.t)
			var off := clampf(1.0 - since / 6.0, 0.0, 1.0)
			_boat.position.x = lerpf(-1.5, -40.0, off * off)
			_boat.position.y = sin(Time.get_ticks_msec() / 700.0) * 0.08
	if _barbell:
		_barbell.get_node("Grip").visible = world != null and oid in world.stations.values()
		_rep = maxf(0.0, _rep - delta * 2.5)
		_barbell.position.y = 1.5 + sin(_rep * PI) * 0.35
	if _hut_fan:
		var busy := world != null and oid in world.stations.values()
		_hut_fan.rotate_y(delta * (4.0 if busy else 1.2))
	if not _slats.is_empty() and world and oid in world.stations.values():
		for sl in _slats:
			sl.position.z += delta * 2.2
			if sl.position.z > 1.14:
				sl.position.z -= 2.56
	if (_spin or _pump) and world and world.state:
		var rpm := MachineModels.anim_rpm(self, world.state)
		if _spin and rpm > 0.0:
			_spin.rotate_object_local(_spin_axis, rpm / 60.0 * TAU * delta)
		if _pump:
			_pump.set_meta("t", float(_pump.get_meta("t", 0.0)) + rpm / 60.0 * TAU * delta)
			var ph := float(_pump.get_meta("t"))
			if type == "blasebalg":
				_pump.scale.y = 1.0 + 0.35 * sin(ph) if rpm > 0.0 else 1.0
			elif type in ["siebschale", "wiegesieb"]:
				_pump.rotation.x = 0.07 * sin(ph * 1.5) if rpm > 0.0 and int(data.get("ton", 0)) > 0 else 0.0
			elif type == "druckpresse":
				_pump.position.y = 1.55 + 0.35 * cos(ph) if rpm > 0.0 and not (data.inp as Array).is_empty() else 1.9
			else:
				_pump.rotation.y = 0.6 * sin(ph * 0.5) if rpm > 0.0 else 0.0
	if type == "fan" and _blade:
		_blade.rotation.z += delta * 9.0
	elif type == "rack" and world.state and world.state.objects.has(oid):
		var rate := -1.0
		for m in data.get("molds", []):
			if int(m.state) == WorldState.MOLD_DRYING:
				if rate < 0.0:
					rate = world.state.rack_rate(oid)
				m.t_left = maxf(0.0, float(m.t_left) - delta * rate)

# --- Tooltip ----------------------------------------------------------------
func _name() -> String:
	if Cfg.PLANS.has(type):
		return str(Cfg.PLANS[type].name)
	return {"basar": "Werkbude", "schabti_markt": "Shabti-Markt"}.get(type, type)

## {title, sub, sub_color, lines:[[taste, text], ...]}
func tip(ws: WorldState, pname: String, tool: int) -> Dictionary:
	var t := {"title": _name(), "sub": "", "lines": []}
	var p := ws.ensure_player(pname)
	var stack_n := (p.stack as Array).size()
	match type:
		"rack":
			var ready := 0
			var golden := 0
			var drying := 0
			var empty_g := 0
			var pct := 0.0
			for m in data.molds:
				match int(m.state):
					WorldState.MOLD_READY:
						ready += 1
						if bool(m.get("gold", false)):
							golden += 1
					WorldState.MOLD_DRYING:
						drying += 1
						pct = maxf(pct, 1.0 - float(m.t_left) / Cfg.DRY_TIME)
					_: empty_g += Cfg.MOLD_CLAY_G - int(m.clay)
			var rate := ws.rack_rate(oid)
			t.sub = "Trocknung ×%s" % _fmt_mult(rate)
			t.notes = []
			var src := []
			for s in ws.dry_sources(data.pos):
				src.append("%s +%d %%%s" % [Cfg.PLANS[str(s[0])].name, int(round(float(s[1]) * 100.0)), " (halb, weil zusätzlich)" if src.size() > 0 else ""])
			if not src.is_empty():
				t.notes.append(", ".join(src))
			var links := ws.rack_links(oid)
			var link_txt := []
			if not (links.collect as Array).is_empty():
				link_txt.append("Ziegel gehen in: " + ", ".join((links.collect as Array).map(func(k): return Cfg.PLANS[k].name)))
			if not (links.feed as Array).is_empty():
				link_txt.append("Lehm kommt von: " + ", ".join((links.feed as Array).map(func(k): return Cfg.PLANS[k].name)))
			if not link_txt.is_empty():
				t.notes.append(" · ".join(link_txt))
			if drying > 0:
				t.sub += " · trocknet %d %%" % int(pct * 100)
			if ready > 0:
				t.sub += " · %d fertig" % ready
			if golden > 0:
				t.notes.append("Ein goldener Ziegel liegt in der Form!")
			if tool == Player.TOOL_BOWL and empty_g > 0:
				t.lines.append(["Linksklick", "Lehm eingießen (%d g frei)" % empty_g])
			if tool == Player.TOOL_HANDS:
				if ready > 0:
					t.lines.append(["Linksklick", ("Ziegel einsammeln (%d, darunter der goldene – ×30 auf der Pyramide)" % ready) if golden > 0 else ("Ziegel einsammeln (%d)" % ready)])
				if drying > 0:
					t.lines.append(["Rechtsklick", "Fächeln" if ws.fan_hand_mult(pname) > 0 else "Pusten"])
		"lehmhaufen":
			# [V „Lehmhaufen · Ton 3.9 / 40 kg · 3.9 kg nehmen“]
			var hcap := MachineSim.clay_cap_g("lehmhaufen", data)
			t.sub = "Ton %.1f / %d kg" % [float(data.clay) / 1000.0, hcap / 1000]
			t.lines.append(["F", MachineModels._upgrade_key(self, ws)])
			MachineModels._upgrade_tip(self, ws, t)
			var outs: Array = ws.obj_out.get(oid, [])
			if outs.size() > 0:
				t.sub += " · gibt Klumpen auf %d Band%s" % [outs.size(), "" if outs.size() == 1 else "er"]
			if tool == Player.TOOL_BOWL:
				var bowl := int(p.bowl)
				if bowl <= 0:
					var tk := mini(int(ws.bowl_level(pname)[0]), int(data.clay))
					if tk > 0:
						t.lines.append(["Linksklick", "%.1f kg nehmen" % (tk / 1000.0)])
				else:
					t.lines.append(["Linksklick", "%.1f kg hineinkippen" % (mini(bowl, hcap - int(data.clay)) / 1000.0)])
		"hopper":
			t.sub = "Ton %.1f / %d kg · füllt Formen in %s m" % [float(data.clay) / 1000.0, MachineSim.clay_cap_g("hopper", data) / 1000, PowerSim._n(MachineSim.hopper_reach(data))]
			if tool == Player.TOOL_BOWL:
				t.lines.append(["Linksklick", "Ton einfüllen"])
			t.lines.append(["F", MachineModels._upgrade_key(self, ws)])
			MachineModels._upgrade_tip(self, ws, t)
		"crate", "lager":
			t.sub = "%d / %d Ziegel" % [(data.bricks as Array).size(), BeltSim.cap_of(type, data)]
			if type == "crate":
				t.sub += " · fängt bis %s m" % PowerSim._n(float(MachineSim.level_value_of("crate", data, "radius")))
			if MachineSim.UPGRADES.has(type):
				t.lines.append(["F", MachineModels._upgrade_key(self, ws)])
				MachineModels._upgrade_tip(self, ws, t)
			var outs: Array = ws.obj_out.get(oid, [])
			if outs.size() > 0:
				t.sub += " · leert sich auf %d Band%s" % [outs.size(), "" if outs.size() == 1 else "er"]
			if tool == Player.TOOL_HANDS:
				if stack_n > 0:
					t.lines.append(["Linksklick", "Ziegel ablegen"])
				if (data.bricks as Array).size() > 0:
					t.lines.append(["E", "Ziegel nehmen"])
		"fan":
			t.sub = "Trocknung +%d %% · %s m vor ihm" % [int(round(float(MachineSim.level_value_of("fan", data, "power")) * 100.0)), PowerSim._n(MachineSim.level_value_of("fan", data, "range"))]
		"polierstein":
			var caps := WorldState.polish_caps(data)
			t.sub = "Lehm %d / %d → poliert %d / %d · nur Lehmziegel, polierte zahlen ×2" % [int(data.mud), caps[0], int(data.pol), caps[1]]
			if int(data.mud) > 0:
				t.lines.append(["E HALTEN + MAUS ← →", "Schrubben (%s s je Ziegel)" % PowerSim._n(float(MachineSim.level_value_of("polierstein", data, "zeit")))])
			if tool == Player.TOOL_HANDS and stack_n > 0 and int(data.mud) < int(caps[0]):
				t.lines.append(["Linksklick", "Lehmziegel auflegen"])
			if int(data.pol) > 0:
				t.lines.append(["Linksklick (Hände frei)", "%d polierte Ziegel nehmen" % int(data.pol)])
			t.lines.append(["F", MachineModels._upgrade_key(self, ws)])
		"karren":
			t.sub = "%d / %d Ziegel" % [(data.bricks as Array).size(), ws.trolley_cap(data)]
			if str(data.pusher) != "" and str(data.pusher) != pname:
				t.sub += " · %s schiebt" % data.pusher
			else:
				t.lines.append(["E", "Loslassen" if str(data.pusher) == pname else "Schieben"])
				if stack_n > 0 and tool == Player.TOOL_HANDS:
					t.lines.append(["Linksklick", "Ziegel einladen"])
				t.lines.append(["F", MachineModels._upgrade_key(self, ws)])
		"basar":
			t.sub = "Team-Verbesserungen und persönliche Upgrades"
			t.lines.append(["E", "Einkaufen"])
		"schabti_markt":
			t.sub = "Shabti anwerben – sie schleppen, schlammen und bauen für euch"
			t.lines.append(["E", "Shabti anwerben"])
		"hantelbank", "laufband":
			var stat := "strength" if type == "hantelbank" else "speed"
			t.sub = "%s Lv %d · %d / %d XP" % ["Stärke" if stat == "strength" else "Tempo", int(p[stat]),
				int(p["str_xp" if stat == "strength" else "spd_xp"]), Cfg.xp_needed(int(p[stat]), stat)]
			t.lines.append(["E", "Trainieren"])
			var gx := float(MachineSim.level_value_of(type, data, "xp"))
			if gx > 1.0:
				t.sub += " · XP ×%s" % PowerSim._n(gx)
			t.lines.append(["F", MachineModels._upgrade_key(self, ws)])
			MachineModels._upgrade_tip(self, ws, t)
		"handkurbel", "tretrad", "wasserrad", "schlammrad", "tonschoepfer", "blasebalg", "zahnradhand":
			t.notes = PowerSim.status_lines(ws, oid)
			match type:
				"handkurbel":
					if tool == Player.TOOL_HANDS:
						t.lines.append(["Linke Maustaste GEDRÜCKT HALTEN", "Kurbeln (treibt 64 Belastung bei 8 U/min an)"])
				"tretrad":
					if tool == Player.TOOL_HANDS:
						var rr := PowerSim.tretrad_rpm(int(p.speed))
						t.lines.append(["Linke Maustaste GEDRÜCKT HALTEN", "Laufen (%s U/min, %s Belastung)" % [PowerSim._n(rr), PowerSim._n(rr * 20.0)]])
				"wasserrad":
					t.sub = "Gratis-Strom am Flussufer · Shabti-Pfleger %d / 2" % PowerSim._shabti_at(ws, oid).size()
				"schlammrad":
					t.sub = "Schöpft Lehm am Ufer und wirft ihn in Formen"
					t.notes = PowerSim.dredger_lines(ws, oid) + t.notes
					t.lines.append(["E", "Selbst darin laufen (%d s, zählt wie ein Shabti)" % int(Cfg.TONSCHOEPFER_DRIVE_S)])
					t.lines.append(["F", MachineModels._upgrade_key(self, ws)])
					MachineModels._upgrade_tip(self, ws, t)
				"tonschoepfer":
					t.sub = "Gräbt Ton am Ufer und wirft ihn in Formen und Lehmtrichter"
					t.notes = PowerSim.dredger_lines(ws, oid) + t.notes
					t.lines.append(["E", "Selbst antreiben (%d s, zählt wie ein Shabti)" % int(Cfg.TONSCHOEPFER_DRIVE_S)])
					t.lines.append(["F", MachineModels._upgrade_key(self, ws)])
					MachineModels._upgrade_tip(self, ws, t)
				"blasebalg":
					t.sub = "Formen davor trocknen schneller, Goldtiegel davor glühen bis 100 %"
					var tiegel := 0
					for tid in ws.objects:
						if ws.objects[tid].type == "goldtiegel" and ws._in_cone(ws.objects[oid], ws.objects[tid].pos):
							tiegel += 1
					if tiegel > 0:
						t.notes.append("Facht %d Schmelztiegel an%s" % [tiegel, "" if PowerSim.rpm_of(ws, oid) > 0.0 else " · braucht Wellenkraft"])
					t.lines.append(["F", MachineModels._upgrade_key(self, ws)])
				"zahnradhand":
					t.sub = "Pflückt fertige Ziegel aus dem Regal vorne, legt sie hinten ab"
		"polierrad", "glasurofen", "druckpresse", "schreiberbank", "siebschale", "wiegesieb", "goldtiegel", "goldtruhe":
			t["_gold"] = int(p.get("gold", 0))
			MachineModels.tip(self, ws, t, tool, p.stack)
			t.erase("_gold")
		"brennofen":
			t.sub = "Formen im Umkreis von %s m trocknen %d× so schnell" % [PowerSim._n(snappedf(WorldState.kiln_range(data), 0.1)), int(round(1.0 + float(MachineSim.level_value_of("brennofen", data, "heat"))))]
			t.lines.append(["F", MachineModels._upgrade_key(self, ws)])
			MachineModels._upgrade_tip(self, ws, t)
			var racks := ws.kiln_racks(oid)
			if racks > 0:
				t.notes = ["Wärmt %d Formgestell%s" % [racks, "" if racks == 1 else "e"]]
		"sonnensegel":
			t.sub = "Im Schatten kühlst du ab"
		"nilkai":
			var tr := ws.trader
			if ws.placed_count < Cfg.TRADER_UNLOCK:
				t.sub = "Händler kommen ab %s Ziegeln" % Ui.fmt(Cfg.TRADER_UNLOCK)
			elif not bool(tr.here):
				t.sub = "Nächster Händler in ca. %d Minuten" % maxi(1, ceili(float(tr.t) / 60.0))
			else:
				t.sub = "%s legt an · fährt in %s ab" % [tr.name, TraderMenu._mmss(float(tr.t))]
				t.lines.append(["E", "Handeln"])
				var miss := ws.trader_missing()
				if not miss.is_empty():
					var parts := []
					for k in miss:
						parts.append(TraderMenu.need_text(k, int(miss[k])))
					t.notes = ["Noch bringen: " + ", ".join(parts)]
					t.lines.append(["Linksklick", "Waren abgeben"])
		"sonnenobelisk":
			t.sub = "Formen im Umkreis von 7 m trocknen 60 % schneller"
		"schattenhuette":
			var sitting := 0
			if world:
				for peer in world.stations:
					if int(world.stations[peer]) == oid:
						sitting += 1
			t.sub = "Schatten und Fächer · sitzend kühlst du doppelt so schnell ab · %d / %d Plätze belegt" % [sitting, Cfg.HUT_SEATS]
			t.lines.append(["E", "Hinsetzen (aufstehen: E, Leertaste oder laufen)"])
		"horn":
			var left := float(data.get("ready_at", 0.0)) - ws.play_time
			if ws.horn_until > ws.play_time:
				t.sub = "Das Team ist angetrieben: noch %s · Formen +25 %%, Laufen +15 %%" % TraderMenu._mmss(ws.horn_until - ws.play_time)
			elif left > 0.0:
				t.sub = "Muss noch %s verschnaufen" % TraderMenu._mmss(left)
			else:
				t.sub = str(Cfg.PLANS.horn.short)
				t.lines.append(["E", "Ins Horn blasen"])
		"bastet":
			if float(data.get("purr_until", 0.0)) > ws.play_time:
				t.sub = "Schnurrt … Formen in %s m trocknen 50 %% schneller (%s)" % [PowerSim._n(Cfg.BASTET_RANGE), TraderMenu._mmss(float(data.purr_until) - ws.play_time)]
			else:
				t.sub = str(Cfg.PLANS.bastet.short)
			t.lines.append(["E", "Streicheln"])
		"ziegeltribok", "taubenschlag":
			var nb := (data.bricks as Array).size()
			var tri: bool = type == "ziegeltribok"
			if tri:
				var iv := MachineSim.tribok_interval(ws, oid) if ws.objects.has(oid) else Cfg.TRIBOK_INTERVAL
				t.sub = "%d / %d Ziegel · Salve aus %d alle %s s in %s m" % [nb, BeltSim.cap_of(type, data), MachineSim.tribok_salvo(data), PowerSim._n(snappedf(iv, 0.1)), PowerSim._n(MachineSim.tribok_range(data))]
			else:
				t.sub = "%d / %d Ziegel · eine Taube alle %s s in %s m" % [nb, BeltSim.cap_of(type, data), PowerSim._n(snappedf(MachineSim.tauben_interval(data), 0.1)), PowerSim._n(MachineSim.tauben_range(data))]
			if nb == 0:
				t.sub += " · Braucht Ziegel"
			if stack_n > 0 and tool == Player.TOOL_HANDS:
				t.lines.append(["Linksklick", "Ziegel hineinlegen"])
			if tri:
				t.lines.append(["F", MachineModels._upgrade_key(self, ws)])
				MachineModels._upgrade_tip(self, ws, t)
		"tonkatapult":
			t.sub = "%s / %s kg Ton · klatscht alle 6 s Ton in alle leeren Formen in 10 m" % [PowerSim._n(int(data.clay) / 1000.0), PowerSim._n(Cfg.TONKATAPULT_CAP_G / 1000.0)]
			if tool == Player.TOOL_BOWL:
				t.lines.append(["Linksklick", "Ton hineingießen"])
		"conga":
			if str(data.get("by", "")) == pname:
				t.sub = "Du hältst die Darbuka. Linksklick: trommeln – Shabti in der Nähe tanzen Polonaise, nochmal: sie bleiben stehen."
				t.lines.append(["E", "Abstellen"])
			elif str(data.get("by", "")) != "":
				t.sub = "%s trommelt gerade" % str(data.by)
			else:
				t.sub = str(Cfg.PLANS.conga.short)
				t.lines.append(["E", "Aufheben"])
		"steinrampe":
			t.sub = "Eine Stufe hinauf – lauf oder schieb den Karren hoch, oben seitlich weiter"
		"geruest", "geruest_breit":
			var why := ws.deck_busy(oid)
			t.sub = "Holzdeck an der Stufenkante – hier darfst du Bänder und Gebäude aufstellen" if why == "" else why
		"garderobe":
			t.sub = str(Cfg.PLANS.garderobe.short)
			t.lines.append(["E", "Vor den Spiegel treten"])
		"palmenschleuder":
			t.sub = str(Cfg.PLANS.palmenschleuder.short)
			t.lines.append(["E", "Einsteigen und abheben"])
		"schlittenaufzug":
			var top := ws.lift_top(position, rotation.y).z
			t.sub = "Fährt bis Stufe %d hinauf" % top if top >= 1 else "Vor dem Aufzug ist noch keine Stufe fertig"
			if top >= 1:
				t.lines.append(["E", "Einsteigen und hochfahren"])
		"herd":
			var hl := HerdSim.herd_lines(data)
			match str(data.get("stage", "")):
				"":
					t.sub = str(Cfg.PLANS.herd.short)
					t.lines.append(["E", "Getränk brauen"])
				"brau":
					t.sub = hl[0]
					t.notes = hl.slice(1)
					t.lines.append(["Rechtsklick", "Ins Feuer pusten"])
				"fertig":
					t.sub = hl[0]
					t.lines.append(["E", "Tablett nehmen"])
		"saenfte":
			var rider := str(data.get("rider", ""))
			var nb := ShabtiSim.litter_bearers(ws, oid).size()
			if rider == pname:
				t.sub = "Du sitzt im Schatten · Tempo %s m/s" % PowerSim._n(float(data.get("speed", 0.0)))
				t.lines.append(["E / Leertaste", "Aussteigen"])
			elif rider != "":
				t.sub = "%s lässt sich tragen" % rider
			else:
				var why := ShabtiSim.litter_block(ws, oid) if ws.objects.has(oid) else ""
				t.sub = "Träger %d / %d" % [nb, Cfg.LITTER_BEARERS] + (" · " + why if why != "" else " · bereit")
				if why == "":
					t.lines.append(["E", "Einsteigen"])
		"tablett":
			var tl := HerdSim.tray_lines(data)
			var crate := HerdSim.is_crate(data)
			if crate:
				t.title = "Proviant-Kiste"
			t.sub = tl[0]
			t.notes = tl.slice(1)
			if HerdSim.belly(ws, pname) >= Cfg.BELLY_MAX:
				t.notes.append("Dein Bauch ist voll")
			elif tool == Player.TOOL_HANDS:
				t.lines.append(["Linksklick", "Eine Flasche trinken" if crate else "Ein Glas trinken"])
		"wasserkrug":
			var lp: Player = world.local_player if world else null
			if lp and lp.drink_cd > 0.0:
				t.sub = "Kühles Nilwasser · wieder trinken in %s" % TraderMenu._mmss(lp.drink_cd)
			else:
				t.sub = "Kühles Nilwasser · ein Schluck: Hitze −20 % (alle 2 Minuten)"
				t.lines.append(["E", "Einen Schluck trinken"])
		"schilfliege":
			t.sub = "Nickerchen: ausgeruht, Hitzeaufnahme −20 %"
			t.lines.append(["E", "Hinlegen"])
		"obelisk", "anubis", "tempel", "sphinx", "koloss":
			# [V „Gebaut 0 / 407 · Qualität ×1.0 · Veredeln +25 % bei Fertigstellung · Braucht Ziegel“]
			var pl: Dictionary = Cfg.PLANS[type]
			var need := int(pl.need)
			var q := WorldState.monument_quality(data)
			if ws.blessings.has(type):
				t.sub = WorldState.blessing_text(type, float(ws.blessings[type]))
			else:
				t.notes = ["Gebaut %d / %d · Qualität ×%.1f" % [int(data.filled), need, q],
					"%s bei Fertigstellung" % (str(pl.effect) % int(round(float(pl.base) * q))),
					"Braucht Ziegel"]
				if tool == Player.TOOL_HANDS and stack_n > 0:
					t.lines.append(["Linksklick", "Ziegel einsetzen"])
	var slots := MachineSim.slots(ws.objects[oid]) if ws.objects.has(oid) else ShabtiSim.job_slots(type)
	if slots > 0:
		var workers := []
		for sid in ws.shabti:
			if int(ws.shabti[sid].job) == oid:
				workers.append(str(ws.shabti[sid].name))
		if type != "arbeitsposten" and workers.size() > 0:
			t.sub += " · Shabti: " + ", ".join(workers)
		if tool == Player.TOOL_HANDS and (p.get("carried", []) as Array).size() > 0 and workers.size() < slots:
			t.lines.push_front(["Linksklick", "Shabti an die Arbeit"])
	if tool == Player.TOOL_HAMMER and type == "tablett":
		t.lines.append(["Q GEDRÜCKT HALTEN", "Wegräumen"])
	elif tool == Player.TOOL_HAMMER and Cfg.PLANS.has(type) and not WorldState.is_monument(type):
		var n := int(ws.plans_bought.get(type, 1)) - 1
		var paid := Cfg.plan_price(type, maxi(n, 0))
		var refund := paid if ws.play_time - float(data.get("t", 0.0)) <= Cfg.SELL_FULL_REFUND_S else paid / 2
		t.lines.append(["Q GEDRÜCKT HALTEN", "Abreißen +%s" % Ui.fmt(refund)])
	return t

static func _fmt_mult(x: float) -> String:
	if absf(x - round(x)) < 0.05:
		return str(int(round(x)))
	return ("%.1f" % x).replace(".", ",")
