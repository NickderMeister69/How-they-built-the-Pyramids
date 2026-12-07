class_name ShabtiView
extends StaticBody3D
## Sichtbare Shabti-Figur: kleine Mumienfigur mit Kopftuch, Farbe nach Material (Ton/Faience/Lapis).
## Positionen kommen 5×/s vom Server und werden geglättet.

var sid := 0
var data := {}
var _label: Label3D
var _load_root: Node3D
var _fig: Node3D
var _bob := 0.0
var _zzz: Label3D            # Schlaf-Anzeige über dem Kopf (0.9.23)
var _spill: MeshInstance3D   # verschütteter Lehm nach dem Stolpern
var _pose_t := 0.0
var _tool: Node3D             # Stielschrubber, nur im Sitzen am Polierstein
var _head: Node3D             # Kopf der Figur (Drehpunkt am Hals)
var _eyes: Node3D             # Augen, zum Blinzeln (0.9.73)
var _hoe: Node3D              # Hacke über der Schulter (0.9.83)
var _sit_lift := 0.0          # aktueller Sitzhub, folgt dem Ziel weich

## Haltungen (0.9.23, eigenes Aussehen): Neigung der Figur um die Füße [x = nach vorn, z = zur Seite].
const POSES := {"nap": Vector3(0.28, 0, 0), "think": Vector3(0, 0, 0.22), "trip": Vector3(1.45, 0, 0.1)}

static func pose_tilt(pose: String) -> Vector3:
	return POSES.get(pose, Vector3.ZERO)

## Arbeitsbewegung (0.9.28, eigenes Aussehen): nur wer steht, aufrecht ist und nicht streikt oder tanzt.
static func work_act(d: Dictionary, moving: bool) -> String:
	if moving or str(d.get("pose", "")) != "" or bool(d.get("strike", false)) or str(d.get("conga", "")) != "" \
			or str(d.get("carried_by", "")) != "":
		return ""
	return str(d.get("act", ""))

## Neigung (x vor, z seitlich) und Hub (y) der Figur zur Zeit t für eine Arbeitsbewegung.
static func work_motion(act: String, t: float) -> Vector3:
	match act:
		"bow":    # im Takt vorbeugen und wieder aufrichten, etwa 0,8 Takte je Sekunde
			var k := 0.5 - 0.5 * cos(t * 5.0)
			return Vector3(k * 0.38, -k * 0.04, 0)
		"rock":   # gleichmäßig von Seite zu Seite schaukeln
			return Vector3(0.05, 0, sin(t * 4.0) * 0.16)
		"push":   # vorgebeugt stemmen und auf der Stelle treten
			return Vector3(0.24, absf(sin(t * 7.0)) * 0.05, sin(t * 7.0) * 0.03)
		"scrub":  # sitzend vorgebeugt schrubben (Polierstein, B vI 0:28:06): Neigung 10,9°–18,9° [A, Vorgabe Nick 10–20°]
			return Vector3(0.26 + sin(t * 6.0) * 0.07, 0, sin(t * 3.0) * 0.05)
	return Vector3.ZERO

## --- Lebendigkeit (0.9.73, eigenes Aussehen, ohne Videovorlage) ---
## Watschelgang: bei Schrittphase `ph` (2 Schritte je Periode) Hüpfer (y), Seitenschwanken (z) und Vorlage (x);
## mit Last lehnt sich die Figur zurück, damit es nach Schleppen aussieht.
static func walk_motion(ph: float, loaded: bool) -> Vector3:
	return Vector3(-0.1 if loaded else 0.06, absf(sin(ph)) * 0.08, sin(ph) * 0.12)

## Augenhöhe (Faktor 0,1–1): alle 3,5 s ein Lidschlag von 0,15 s; `seed` versetzt die Figuren gegeneinander.
static func blink(t: float, seed: int) -> float:
	var p := fmod(t + float(seed % 7) * 0.53, 3.5)
	return 0.1 if p < 0.15 else 1.0

## Drehung des Kopfes (y): beim Streik heftiges Kopfschütteln in Schüben, im Leerlauf langsames Umschauen, sonst 0.
static func head_yaw(t: float, seed: int, idle: bool, strike: bool) -> float:
	if strike:
		return sin(t * 14.0) * 0.4 if fmod(t, 2.0) < 0.8 else 0.0
	if idle:
		return sin(t * 0.6 + float(seed)) * 0.45 * clampf(sin(t * 0.23 + float(seed) * 1.7) * 2.0, 0.0, 1.0)
	return 0.0

## Armhaltung (0.9.75, eigenes Aussehen): verschränkt auf der Brust, mit Last nach vorn gestreckt unter die Ladung
## (Ladung: Mitte z 0,35, Unterkante y 0,9). side −1 = links. Rückgabe [Position, Drehung] im Körper (Maßstab 1).
static func arm_pose(side: float, carrying: bool) -> Array:
	if carrying:
		return [Vector3(0.15 * side, 0.85, 0.36), Vector3(0, -PI * 0.5 * side, 0)]   # Hand (Armende) zeigt nach vorn
	return [Vector3(0, 0.8, 0.22), Vector3(0, 0, 0.45 * side)]

## Arme bei der Arbeit (0.9.97, eigenes Aussehen, ohne Videovorlage): nach vorn gestreckt und im Takt der
## Arbeitsbewegung – beim Vorbeugen greifen sie nach unten, beim Stemmen pumpen sie abwechselnd, beim Schaukeln
## halten sie still. `down` senkt die Hand (Bogenmaß), die Schulter bleibt fest. Leer = Haltung aus arm_pose.
const ARM_SHOULDER := Vector3(0.15, 0.85, 0.18)
const ARM_HALF := 0.18
static func work_arm(act: String, side: float, t: float) -> Array:
	var down := 0.0
	match act:
		"bow":    # gleiche Phase wie work_motion „bow“
			down = 0.3 + (0.5 - 0.5 * cos(t * 5.0)) * 0.6
		"push":
			down = 0.05 + sin(t * 7.0 + (0.0 if side > 0 else PI)) * 0.12
		"rock":
			down = 0.3
		_:
			return []
	var dir := Vector3(0, -sin(down), cos(down))
	return [Vector3(ARM_SHOULDER.x * side, ARM_SHOULDER.y, ARM_SHOULDER.z) + dir * ARM_HALF, Vector3(0, -PI * 0.5 * side, -down * side)]

## Streik (0.9.98, eigenes Aussehen): rechte Faust seitlich über den Kopf gereckt, geschüttelt im Takt des
## Kopfschüttelns (head_yaw); der linke Arm bleibt verschränkt (leer = arm_pose).
const FIST_SHOULDER := Vector3(0.25, 0.95, 0.0)
static func strike_arm(side: float, t: float) -> Array:
	if side < 0:
		return []
	var a := 1.2 + (sin(t * 14.0) * 0.18 if fmod(t, 2.0) < 0.8 else 0.0)
	return [FIST_SHOULDER + Vector3(cos(a), sin(a), 0) * ARM_HALF, Vector3(0, 0, a)]

## Größe der Figur in der Welt (0.9.84, Nick: „so wie Original“): Shabti sind etwa halb so hoch wie die Spielerfigur
## [B v3 0:13:50, v5 3:03:11] – Spieler ≈ 2,0 m, Figur im Maßstab 1 ≈ 1,55 m → ≈ 1,0 m. Alle Maße im Körper unten
## gelten für Maßstab 1; in Weltmaße umrechnen mit SIZE.
const SIZE := 0.65
const LABEL_Y := 1.4             # Namensschild über dem (kleinen) Kopf

## --- Sitzhaltung am Polierstein (0.9.62, specs/001) ---
const NECK_Y := 1.05             # Drehpunkt des Kopfes im Körper
const BASE_R := 0.22             # Sockelradius: so weit taucht die Kante beim Kippen ein
const POLISH_BRICK_Y := 1.5      # Ziegelmitte auf dem Polierstein (WorldObjectView._build_polish)
const POLISH_BRICK_HALF := 0.45  # halbe Ziegelkante: dem Shabti zugewandte Fläche
const TOOL_TIP_Y := 0.99         # Reibklotz im Körper: Höhe …
const TOOL_TIP_Z := 0.73         # … und Vorderkante, solange das Werkzeug nicht verschoben ist
const SEAT_TIME := 0.4           # s für Hinsetzen bzw. Aufstehen (FR-008: höchstens 0,5 s)

## Hub, damit die Sockelkante beim Kippen um den Fußpunkt nicht unter die Sitzfläche taucht.
static func ground_lift(tilt: Vector3) -> float:
	return BASE_R * SIZE * sqrt(sin(tilt.x) * sin(tilt.x) + sin(tilt.z) * sin(tilt.z))

## Zusatzneigung des Kopfes, damit er bei Körperneigung `lean` und Hub `lift` über dem Sitz auf die Ziegelmitte blickt.
static func head_pitch(lean: float, lift: float) -> float:
	var dist := absf(float(Cfg.WORK_SPOTS.polierstein[0].x))
	var eye_f := (NECK_Y * sin(lean) + 0.2) * SIZE
	var eye_y := Cfg.WORK_SEAT_H + lift + (NECK_Y * cos(lean) + 0.23) * SIZE
	return atan2(eye_y - POLISH_BRICK_Y, dist - eye_f) - lean

## Verschiebung des Werkzeugs nach vorn (im Körper), damit der Klotz bei Neigung `lean` gerade an der Ziegelfläche anliegt.
static func scrub_tool_z(lean: float) -> float:
	var face_d := absf(float(Cfg.WORK_SPOTS.polierstein[0].x)) - POLISH_BRICK_HALF - 0.005
	return (face_d - TOOL_TIP_Y * SIZE * sin(lean)) / (SIZE * cos(lean)) - TOOL_TIP_Z

## Sitzhub weich nachführen statt springen.
static func seat_step(cur: float, target: float, delta: float) -> float:
	return move_toward(cur, target, delta * Cfg.WORK_SEAT_H / SEAT_TIME)

## Höhe im Körper, auf der die Figur sitzt. 0 = sie sitzt mit dem Sockel auf dem Brett und steckt nirgends drin
## (Nick 05.12.2026; die Mumienform hat keine Beine zum Anwinkeln).
const SIT_HIP := 0.0

## Hub der Figur am festen Arbeitsplatz: sie sitzt erhöht auf dem Hocker; sonst 0.
static func sit_lift(d: Dictionary, moving: bool) -> float:
	if moving:
		return 0.0
	if d.get("sit", false):
		return Cfg.WORK_SEAT_H - SIT_HIP
	return float(d.get("step", 0.0))   # steht auf einem Podest (Waschpfanne)

## Blickrichtung: am festen Arbeitsplatz (Feld face vom Server) zur Maschine, sonst bleibt die Laufrichtung.
static func face_yaw(d: Dictionary, moving: bool, current: float) -> float:
	if moving or not d.has("face"):
		return current
	return float(d.face)

## Shabti-Figur aus Grundformen (eigenes Aussehen): Mumienform in der Materialfarbe, verschränkte Arme,
## Goldkragen, rundes Gesicht mit Augen, Kopftuch mit Laschen und Goldstreifen [V: blau-goldenes Kopftuch].
## Vorne ist +Z.
## tier: Material (Cfg.SHABTI_TIERS) – bestimmt die Kopfbedeckung (0.9.81, Aufbau nach [B v3 0:28:50], eigenes Aussehen)
static func figure(color: Color, scale := 1.0, tier := 0) -> Node3D:
	var root := Node3D.new()
	var s := scale
	var gold := Color(0.95, 0.76, 0.25)
	var cloth := Color(0.18, 0.28, 0.72)
	var face := color.lightened(0.1)   # Gesicht aus demselben Material wie der Körper [B v3 0:28:50]
	# Sockel und Körper (unten schmaler)
	_cyl(root, 0.2 * s, 0.22 * s, 0.1 * s, Vector3(0, 0.05, 0) * s, color.darkened(0.25))
	_cyl(root, 0.25 * s, 0.19 * s, 0.95 * s, Vector3(0, 0.575, 0) * s, color)
	# Mittelstreifen vorn am Körper mit Goldkante oben [B]
	var belly := _box(root, Vector3(0.07, 0.5, 0.02) * s, Vector3(0, 0.42, 0.215) * s, Color(0.1, 0.09, 0.08))
	belly.rotation.x = 0.063   # folgt der Schräge des Körpers
	_box(root, Vector3(0.09, 0.035, 0.025) * s, Vector3(0, 0.66, 0.23) * s, gold)
	# verschränkte Arme vorne auf der Brust, runde Hand am oberen Ende [B]
	for side in [-1.0, 1.0]:
		var arm := _box(root, Vector3(0.36, 0.09, 0.09) * s, Vector3(0, 0.8, 0.22) * s, color.lightened(0.12))
		arm.name = "ArmL" if side < 0 else "ArmR"
		arm.rotation.z = 0.45 * side
		_sphere(arm, 0.065 * s, Vector3(0.18 * side, 0, 0.01) * s, color.lightened(0.2))
	# Kragen
	_cyl(root, 0.27 * s, 0.27 * s, 0.07 * s, Vector3(0, 1.05, 0) * s, gold)
	# Kopf mit Gesicht und Kopftuch als eigener Teil, Drehpunkt am Hals (0.9.62: blickt im Sitzen auf den Ziegel)
	var head := Node3D.new()
	head.name = "Kopf"
	head.position = Vector3(0, NECK_Y, 0) * s
	root.add_child(head)
	var n := Vector3(0, NECK_Y, 0)
	_sphere(head, 0.22 * s, (Vector3(0, 1.25, 0.03) - n) * s, face)
	var eyes := Node3D.new()   # eigener Knoten auf Augenhöhe: zum Blinzeln in y stauchen (0.9.73)
	eyes.name = "Augen"
	eyes.position = (Vector3(0, 1.28, 0) - n) * s
	head.add_child(eyes)
	for side in [-1.0, 1.0]:
		_sphere(eyes, 0.072 * s, Vector3(0.085 * side, 0, 0.19) * s, Color(0.97, 0.96, 0.92))   # große runde Augen [B]
		_sphere(eyes, 0.038 * s, Vector3(0.085 * side, 0, 0.245) * s, Color(0.08, 0.06, 0.05))
	# Kopftuch (0.9.74 rund statt aus Klötzen): Haube über der Stirn, Goldband, gestreifte Laschen vor den Schultern,
	# Behang hinten mit kleinem Goldzopf. Streifen-Textur wie beim Spieler-Avatar.
	var hc := Vector3(0, 1.25, 0.03) - n   # Kopfmitte relativ zum Hals
	# dicke Brauen über den Augen [B] (Kapseln, damit der Kopf ohne Klötze bleibt)
	for side in [-1.0, 1.0]:
		var brow := CapsuleMesh.new()
		brow.radius = 0.018 * s
		brow.height = 0.11 * s
		var b := _put(head, brow, WorldBuilder.mat(Color(0.08, 0.06, 0.05)), (hc + Vector3(0.08 * side, 0.1, 0.205)) * s)
		b.rotation.z = PI * 0.5 + 0.12 * side
	# Kopfbedeckung je Material (Aufbau [B v3 0:28:50], Farben eigen): Ton/Gold gestreiftes Tuch,
	# Fayence glatte dunkle Haube mit schwarzen Locken, Lapis Haube im Körperton mit Goldband
	var stripe: Material = _stripe_mat(cloth)
	var flap_m: Material = stripe
	var show_band := true
	if tier == 1:
		stripe = WorldBuilder.mat(Color(0.1, 0.14, 0.38))
		flap_m = WorldBuilder.mat(Color(0.05, 0.05, 0.07))
		show_band = false
	elif tier == 2:
		stripe = WorldBuilder.mat(color.darkened(0.15))
		flap_m = stripe
	var cap := SphereMesh.new()
	cap.radius = 0.25 * s
	cap.height = 0.36 * s
	cap.is_hemisphere = true
	_put(head, cap, stripe, (hc + Vector3(0, 0.06, -0.02)) * s, Vector3(1.05, 0.95, 1.05))
	var band := CylinderMesh.new()
	band.top_radius = 0.255 * s
	band.bottom_radius = 0.255 * s
	band.height = 0.04 * s
	_put(head, band, WorldBuilder.mat(gold), (hc + Vector3(0, 0.07, -0.02)) * s, Vector3(1.05, 1, 1.05)).visible = show_band
	for side in [-1.0, 1.0]:
		var flap := CapsuleMesh.new()
		flap.radius = 0.08 * s
		flap.height = 0.42 * s
		var f := _put(head, flap, flap_m, (hc + Vector3(0.22 * side, -0.16, 0.02)) * s, Vector3(0.7, 1.0, 1.2))
		f.rotation.z = -0.1 * side
	var back := CylinderMesh.new()
	back.top_radius = 0.23 * s
	back.bottom_radius = 0.16 * s
	back.height = 0.3 * s
	_put(head, back, stripe, (hc + Vector3(0, -0.08, -0.09)) * s, Vector3(1.0, 1.0, 0.85))
	var tail := CylinderMesh.new()
	tail.top_radius = 0.06 * s
	tail.bottom_radius = 0.04 * s
	tail.height = 0.16 * s
	_put(head, tail, WorldBuilder.mat(gold), (hc + Vector3(0, -0.29, -0.15)) * s).visible = tier != 1
	# Hacke über der rechten Schulter und Korb an der linken Seite [B v3 0:14:00], eigenes Aussehen (0.9.83)
	var hoe := Node3D.new()
	hoe.name = "Hacke"
	root.add_child(hoe)
	# Stiel von der rechten Hand (0,12 | 0,85 | 0,25) schräg über die Schulter nach hinten oben (0,30 | 1,55 | −0,20)
	var handle := _cyl(hoe, 0.025 * s, 0.025 * s, 0.85 * s, Vector3(0.21, 1.2, 0.025) * s, Color(0.55, 0.38, 0.2))
	handle.rotation = Vector3(-0.57, 0, -0.21)
	var blade := _box(hoe, Vector3(0.06, 0.24, 0.13) * s, Vector3(0.3, 1.47, -0.3) * s, Color(0.62, 0.6, 0.56))
	blade.rotation.x = 0.9
	var basket := _cyl(root, 0.1 * s, 0.075 * s, 0.15 * s, Vector3(-0.24, 0.62, -0.1) * s, Color(0.78, 0.64, 0.38))
	basket.name = "Korb"
	_cyl(basket, 0.105 * s, 0.105 * s, 0.025 * s, Vector3(0, 0.075, 0) * s, Color(0.62, 0.48, 0.26))   # Rand
	return root

## Hacke nur beim Shabti ohne Arbeit (belegt nur so: „?“ über dem Kopf, B v3 0:14:00) und ohne Last/Bewegung – 0.9.83
static func show_hoe(d: Dictionary, act: String, sitting: bool) -> bool:
	return int(d.get("job", -1)) < 0 and act == "" and not sitting and (d.get("load", []) as Array).is_empty() \
		and int(d.get("clay", 0)) == 0 and not bool(d.get("strike", false))   # Streik: Faust statt Hacke (0.9.98)

static var _stripe_mats := {}

## Gestreifter Stoff (eine Material-Instanz je Farbe für alle Figuren).
static func _stripe_mat(c: Color) -> StandardMaterial3D:
	var key := c.to_html()
	if not _stripe_mats.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_texture = WorldBuilder.stripes(c)
		m.roughness = 0.7
		_stripe_mats[key] = m
	return _stripe_mats[key]

static func _put(parent: Node3D, mesh: Mesh, m: Material, pos: Vector3, scl := Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = m
	mi.position = pos
	mi.scale = scl
	parent.add_child(mi)
	return mi

static func _box(root: Node3D, size: Vector3, pos: Vector3, c: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = WorldBuilder.mat(c)
	mi.position = pos
	root.add_child(mi)
	return mi

static func _cyl(root: Node3D, r_top: float, r_bot: float, h: float, pos: Vector3, c: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r_top
	cm.bottom_radius = r_bot
	cm.height = h
	cm.radial_segments = 16
	mi.mesh = cm
	mi.material_override = WorldBuilder.mat(c)
	mi.position = pos
	root.add_child(mi)
	return mi

static func _sphere(root: Node3D, r: float, pos: Vector3, c: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.0
	sm.radial_segments = 16
	sm.rings = 8
	mi.mesh = sm
	mi.material_override = WorldBuilder.mat(c)
	mi.position = pos
	root.add_child(mi)
	return mi

func setup(p_sid: int, d: Dictionary) -> void:
	sid = p_sid
	collision_layer = WorldBuilder.L_INTERACT
	collision_mask = 0
	set_meta("kind", "shabti")
	set_meta("sid", sid)
	_fig = figure(Cfg.SHABTI_TIER_COLORS[int(d.tier)], 1.0, int(d.tier))
	_fig.scale = Vector3.ONE * SIZE   # Kinder von _fig (Werkzeug, Ladung) rechnen in Körpermaßen
	add_child(_fig)
	_head = _fig.get_node("Kopf")
	_eyes = _head.get_node("Augen")
	_hoe = _fig.get_node("Hacke")
	# Stielschrubber für den Sitzplatz (eigenes Aussehen): Stiel aus den Händen schräg nach vorn, Reibklotz am Ende
	_tool = Node3D.new()
	_tool.visible = false
	_fig.add_child(_tool)
	# Länge so, dass der Klotz auch vorgebeugt nur an den Ziegel stößt (Ziegelseite 0,45 m vor der Tischmitte, Sitz 1,35 m)
	var stick := _cyl(_tool, 0.025, 0.025, 0.47, Vector3(0, 0.9, 0.44), Color(0.55, 0.38, 0.2))
	stick.rotation.x = 1.13
	_box(_tool, Vector3(0.22, 0.12, 0.1), Vector3(0, 0.99, 0.68), Color(0.72, 0.72, 0.68))
	var cs := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.3
	shape.height = 1.05
	cs.shape = shape
	cs.position.y = 0.52
	add_child(cs)
	_label = Label3D.new()
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.font_size = 48
	_label.pixel_size = 0.006
	_label.outline_size = 10
	_label.position.y = LABEL_Y
	_label.no_depth_test = false
	add_child(_label)
	_load_root = Node3D.new()
	_load_root.position = Vector3(0, 1.0, 0.35)   # Körpermaße: hängt an der Figur, zwischen den gestreckten Armen
	_fig.add_child(_load_root)
	_zzz = Label3D.new()
	_zzz.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_zzz.font_size = 40
	_zzz.pixel_size = 0.006
	_zzz.outline_size = 8
	_zzz.modulate = Color(0.75, 0.85, 1.0)
	_zzz.text = "z z z"
	_zzz.visible = false
	add_child(_zzz)
	_spill = MeshInstance3D.new()
	var sm := CylinderMesh.new()
	sm.top_radius = 0.45
	sm.bottom_radius = 0.5
	sm.height = 0.04
	_spill.mesh = sm
	_spill.material_override = WorldBuilder.mat(Color(0.40, 0.28, 0.18))
	_spill.position = Vector3(0.1, 0.02, 1.7 * SIZE)   # dort, wo der Kopf beim Stolpern landet
	_spill.visible = false
	add_child(_spill)
	position = d.pos
	set_meta("target_pos", d.pos)
	apply(d)
	if d.get("sit", false):   # wer beim Beitritt schon sitzt, sitzt sofort (US3)
		_sit_lift = Cfg.WORK_SEAT_H - SIT_HIP

## Höhe der Sprechblase: über dem (bis zu zweizeiligen) Namensschild, das im Sitzen mitwandert (0.9.74; vorher fest 2,2 m → überdeckte „Name / STREIK“).
func bubble_height() -> float:
	return _label.position.y + LABEL_TO_BUBBLE

const LABEL_TO_BUBBLE := 0.55   # halbe Höhe zweier Zeilen (48 px × 0,006 m ≈ 0,35 m je Zeile) plus Luft

func apply(d: Dictionary) -> void:
	var was_carried := str(data.get("carried_by", "")) != ""
	data = d.duplicate(true)
	var carried := str(d.carried_by) != ""
	if was_carried and not carried and is_inside_tree() and DisplayServer.get_name() != "headless":
		# Absetzen: kurzer Goldfunkenstoß über dem Kopf [B v2 0:11:09], eigenes Aussehen (0.9.82)
		var p := Fx.sparkle(self, Vector3(0, 1.5, 0), 0.35)
		p.one_shot = true
		p.explosiveness = 0.85
		p.amount = 18
		p.initial_velocity_max = 1.3
		p.emitting = true
		get_tree().create_timer(2.0).timeout.connect(p.queue_free)
	visible = not carried
	collision_layer = 0 if carried else WorldBuilder.L_INTERACT
	if not carried and position.distance_to(d.pos) > 6.0:
		position = d.pos
	set_meta("target_pos", d.pos)
	var txt := str(d.name)
	if bool(d.get("strike", false)):
		txt += "\nSTREIK"
		_label.modulate = Color(1, 0.4, 0.3)
	elif int(d.job) < 0:
		txt += "\n?"
		_label.modulate = Color(1, 0.9, 0.5)
	else:
		_label.modulate = Color(1, 1, 1)
	_label.text = txt
	for c in _load_root.get_children():
		c.queue_free()
	var load: Array = d.get("load", [])
	for i in mini(load.size(), 4):
		var b := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.36, 0.2, 0.3)
		b.mesh = bm
		b.material_override = WorldBuilder.brick_material(int(load[i]))
		b.position.y = i * 0.21
		_load_root.add_child(b)
	if int(d.get("clay", 0)) > 0:
		var c := MeshInstance3D.new()
		var cm := SphereMesh.new()
		cm.radius = 0.22
		cm.height = 0.3
		c.mesh = cm
		c.material_override = WorldBuilder.mat(Color(0.40, 0.28, 0.18))
		_load_root.add_child(c)

func _process(delta: float) -> void:
	var tgt: Vector3 = get_meta("target_pos", position)
	var d := tgt - position
	if d.length() > 0.02:
		var flat := Vector3(d.x, 0, d.z)
		if flat.length() > 0.05:
			rotation.y = lerp_angle(rotation.y, atan2(flat.x, flat.z), minf(1.0, delta * 8.0))
			_bob += delta * 12.0
		position = position.lerp(tgt, minf(1.0, delta * 6.0))
	rotation.y = lerp_angle(rotation.y, face_yaw(data, d.length() > 0.1, rotation.y), minf(1.0, delta * 8.0))
	if _fig:
		_fig.position.y = absf(sin(_bob)) * 0.08 if d.length() > 0.1 else 0.0
		var pose := str(data.get("pose", ""))
		_pose_t += delta
		var want := pose_tilt(pose)
		if pose == "nap":
			want.x += sin(_pose_t * 1.6) * 0.05   # ruhiges Atmen
		var moving := d.length() > 0.1
		var act := work_act(data, moving)
		var w := work_motion(act, _pose_t)
		want += Vector3(w.x, 0, w.z)
		if act != "":
			_fig.position.y = w.y
		var carrying := not (data.get("load", []) as Array).is_empty() or int(data.get("clay", 0)) > 0
		for side in [-1.0, 1.0]:
			var arm: Node3D = _fig.get_node("ArmL" if side < 0 else "ArmR")
			var ap := work_arm(act, side, _pose_t)
			if ap.is_empty() and bool(data.get("strike", false)) and not moving:
				ap = strike_arm(side, _pose_t)
			if ap.is_empty():
				ap = arm_pose(side, carrying)
			arm.position = ap[0]
			arm.rotation = ap[1]
		var waddle := moving and pose == ""
		if waddle:
			var wm := walk_motion(_bob, not (data.get("load", []) as Array).is_empty() or int(data.get("clay", 0)) > 0)
			_fig.position.y = wm.y
			want += Vector3(wm.x, 0, wm.z)
		_fig.rotation = _fig.rotation.lerp(want, minf(1.0, delta * (10.0 if pose == "trip" or act != "" or waddle else 4.0)))
		var sitting := bool(data.get("sit", false)) and not moving
		var lift := sit_lift(data, moving)
		if sitting or _sit_lift > 0.0:   # Polierstein-Podest: weich hinsetzen/aufstehen und nicht einsinken (specs/001)
			_sit_lift = seat_step(_sit_lift, lift if sitting else 0.0, delta)
			lift = _sit_lift + ground_lift(_fig.rotation)
		_fig.position.y += lift
		_tool.visible = sitting   # Schrubber nur auf dem Podest
		_hoe.visible = show_hoe(data, act, sitting)
		_label.position.y = LABEL_Y + lift
		_tool.position.z = scrub_tool_z(_fig.rotation.x) if sitting else 0.0
		_tool.position.x = sin(_pose_t * 6.0) * 0.08 if act == "scrub" else 0.0   # über die Ziegelfläche hin und her
		var look := head_pitch(_fig.rotation.x, lift - Cfg.WORK_SEAT_H) if sitting and pose == "" else 0.0
		_head.rotation.x = lerp_angle(_head.rotation.x, look, minf(1.0, delta * 8.0))
		var strike := bool(data.get("strike", false)) and not moving
		var idle := not moving and act == "" and pose == "" and not sitting
		_head.rotation.y = lerp_angle(_head.rotation.y, head_yaw(_pose_t, sid, idle, strike), minf(1.0, delta * (12.0 if strike else 4.0)))
		_eyes.scale.y = 0.1 if pose == "nap" or pose == "trip" else blink(_pose_t, sid)
		_zzz.visible = pose == "nap"
		if _zzz.visible:
			_zzz.position = Vector3(0.4, 0.95 + fmod(_pose_t * 0.25, 0.35), 0.2)   # seitlich neben dem Kopf, unter dem Namen
		_spill.visible = pose == "trip"
		_load_root.visible = pose != "trip"
