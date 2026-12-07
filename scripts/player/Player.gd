class_name Player
extends CharacterBody3D
## Spielfigur (Ego-Perspektive). Der eigene Spieler wird lokal gesteuert und sendet seine
## Pose an alle (über den Server weitergeleitet); fremde Spieler werden interpoliert.

const TOOL_HANDS := 1
const TOOL_BOWL := 2
const TOOL_HAMMER := 3
const TOOL_WHIP := 4     # Peitsche des Aufsehers [V]

var peer_id := 1
var player_name := ""
var color := Color.WHITE
var world: World
var tool := TOOL_HANDS
var input_blocked := false
var look_locked := false   # beim Polieren dreht die Maus nicht die Kamera

var head: Node3D
var camera: Camera3D
var interaction: PlayerInteraction
var viewmodel: ViewModel
var avatar: Avatar

var _yaw := 0.0
var _pitch := 0.0
var _send_t := 0.0
var _target_pos := Vector3.ZERO
var _target_yaw := 0.0
var _remote_tool := 1
var _remote_stack := 0
var _step_t := 0.0

# Hitze (lokal je Spieler) [V]
var heat := 0.0
var in_shade := false
var rested_t := 0.0
var _flight_t := 0.0        # Palmenschleuder: Restflugzeit
var _ride := {}             # Schrägaufzug: {a, b, t, dur, n} – leer = keine Fahrt
var drink_cd := 0.0         # Sekunden bis zum nächsten Schluck aus dem Wasserkrug
var collapsed_t := 0.0
var _shade_t := 0.0
var station_oid := -1       # Hantelbank/Laufband, an dem die Figur gerade trainiert
var _station_kind := ""
var _station_pos := Vector3.ZERO
var _station_rot := 0.0
var _station_t := 0.0

func _ready() -> void:
	collision_layer = 0
	collision_mask = WorldBuilder.L_WORLD | WorldBuilder.L_PYRAMID
	floor_snap_length = 0.3
	floor_max_angle = deg_to_rad(50)
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = 1.8
	cs.shape = cap
	cs.position.y = 0.9
	add_child(cs)
	head = Node3D.new()
	head.position.y = 1.62
	add_child(head)
	avatar = Avatar.new()
	avatar.setup(player_name, color)
	add_child(avatar)
	if is_multiplayer_authority():
		camera = Camera3D.new()
		camera.fov = Settings.fov
		camera.near = 0.05
		camera.far = 800.0
		head.add_child(camera)
		camera.current = true
		viewmodel = ViewModel.new()
		camera.add_child(viewmodel)
		interaction = PlayerInteraction.new()
		interaction.player = self
		add_child(interaction)
		avatar.visible = false
		Settings.changed.connect(func(): camera.fov = Settings.fov)
		if Settings.view_mode > 0:
			set_view_mode.call_deferred(Settings.view_mode)
		_yaw = rotation.y
	_target_pos = global_position

func set_tool(t: int) -> void:
	if t == tool:
		return
	tool = t
	Sfx.play("click")
	if interaction:
		interaction.on_tool_changed()

## Gebäude, das dieser Spieler trägt (Eintrag aus state.held), sonst {}
func _held_obj() -> Dictionary:
	if world == null or world.state == null:
		return {}
	var oid := world.state.held_of(player_name)
	return world.state.held[oid].o if oid >= 0 else {}

func inventory() -> Dictionary:
	if world == null or world.state == null:
		return {}
	return world.state.ensure_player(player_name)

func _unhandled_input(event: InputEvent) -> void:
	if not is_multiplayer_authority() or input_blocked:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and look_locked:
		if interaction:
			interaction.polish_motion += event.relative.length()
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var s := Settings.mouse_sensitivity * 0.01
		_yaw -= event.relative.x * s
		_pitch = clampf(_pitch - event.relative.y * s, deg_to_rad(-89), deg_to_rad(89))
	if event.is_action_pressed("view_toggle") and camera:
		set_view_mode((view_mode + 1) % 3)
	if event.is_action_pressed("tool_hands"):
		set_tool(TOOL_HANDS)
	elif event.is_action_pressed("tool_bowl"):
		set_tool(TOOL_BOWL)
	elif event.is_action_pressed("tool_hammer") or event.is_action_pressed("hammer_b"):
		set_tool(TOOL_HAMMER)
	elif event.is_action_pressed("tool_whip"):
		if world and world.state and not world.state.has_whip(player_name):
			world.notify.emit("Eine Peitsche gibt es im Baumenü unter „Spaß und Chaos“.")
		else:
			set_tool(TOOL_WHIP)

var _riding := false        # sitzt in einer Sänfte (für Pose und Aussteigen)
var _mantle := {}           # 0.9.79: laufendes Aufschwingen {a, top, fwd, t, dur}

## Oberkante einer Stufe vor der Figur in Richtung dir (Welt-y), NAN wenn keine Kante in Reichweite (zu hoch oder Wand ohne Oberseite).
func _ledge_top(dir: Vector3) -> float:
	var from := global_position + Vector3(0, Cfg.MANTLE_MAX + 0.3, 0) + dir.normalized() * 0.7
	var q := PhysicsRayQueryParameters3D.create(from, from - Vector3(0, Cfg.MANTLE_MAX + 0.3, 0), collision_mask)
	q.exclude = [get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty():
		return NAN
	var h: float = (hit.position as Vector3).y - global_position.y
	if h < 0.3 or h > Cfg.MANTLE_MAX or (hit.normal as Vector3).y < 0.7:
		return NAN
	return (hit.position as Vector3).y

func _physics_process(delta: float) -> void:
	_update_litter_pose()
	if not is_multiplayer_authority():
		_remote_update(delta)
		return
	if _station_kind != "":
		_station_physics(delta)
		return
	rotation.y = _yaw
	head.rotation.x = _pitch
	if not _mantle.is_empty():   # 0.9.79: Aufschwingen läuft, Eingaben sind solange aus
		_mantle.t += delta
		var m := Cfg.mantle_offset(float(_mantle.t) / float(_mantle.dur), float(_mantle.top) - (_mantle.a as Vector3).y)
		global_position = (_mantle.a as Vector3) + Vector3(0, m.y, 0) + (_mantle.fwd as Vector3) * m.z
		head.rotation.x = _pitch - m.x
		velocity = Vector3.ZERO
		if float(_mantle.t) >= float(_mantle.dur):
			_mantle = {}
		_send_t += delta
		if _send_t >= 0.05:
			_send_t = 0.0
			world.req_pose.rpc_id(1, global_position, _yaw, _pitch, tool, (inventory().get("stack", []) as Array).size())
		return
	var inp := Vector2.ZERO
	var active := not input_blocked and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	if active:
		inp = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var inv := inventory()
	if collapsed_t > 0.0:
		collapsed_t -= delta
		inp = Vector2.ZERO
		active = false
	var mult := world.state.move_mult(player_name) if world and world.state else 1.0
	var push_id := world.state.pushed_trolley(player_name) if world != null and world.state != null else -1
	var pushing := push_id >= 0
	if pushing:
		mult *= Cfg.TROLLEY_SPEED_MULT * float(MachineSim.level_value_of("karren", world.state.objects[push_id], "wheels"))
	var speed := Cfg.WALK_SPEED * mult
	if active and Input.is_action_pressed("sprint"):
		speed *= Cfg.SPRINT_MULT
	# Sänfte: Die Träger bestimmen das Tempo (vom Server), Leertaste steigt aus; seit 0.9.78 klettert sie die Stufen hinauf
	var lit := world.state.litter_of(player_name) if world and world.state else -1
	if lit >= 0:
		speed = float(world.state.objects[lit].get("speed", 0.0))
		if active and Input.is_action_just_pressed("jump"):
			world.req_litter.rpc_id(1, lit)
	var dir := (transform.basis * Vector3(inp.x, 0, inp.y)).normalized()
	# Klettern: gegen eine Stufe laufen zieht die Figur hoch [V] ("läuft und klettert")
	# 0.9.79: Ist oben eine Kante in Reichweite, schwingt sich die Figur wie im Original in ≈ 0,6 s hinauf (mantle_offset)
	if not pushing and is_on_wall() and dir.length() > 0.1 and get_wall_normal().dot(dir) < -0.5:
		var cm := mult * (HerdSim.climb_mult(world.state, player_name) if world and world.state else 1.0)   # 0.9.122: Zwiebelwasser
		var top := _ledge_top(-get_wall_normal())
		if not is_nan(top):
			var fwd := -get_wall_normal()
			fwd.y = 0.0
			_mantle = {"a": global_position, "top": top, "fwd": fwd.normalized(), "t": 0.0, "dur": Cfg.MANTLE_TIME / maxf(cm, 0.1)}
			velocity = Vector3.ZERO
			return
		velocity.y = Cfg.CLIMB_SPEED * cm
	_update_heat(delta, dir.length() > 0.1 or (inv.get("stack", []) as Array).size() > 0)
	# Schrägaufzug: der Käfig zieht die Figur die Schräge hinauf, knapp über den Stufenkanten
	if not _ride.is_empty():
		_ride.t += delta
		var u := clampf(float(_ride.t) / float(_ride.dur), 0.0, 1.0)
		var lift_y := Cfg.BRICK * 0.55 * minf(1.0, u * float(_ride.n) * 2.0)
		global_position = (_ride.a as Vector3).lerp(_ride.b, u) + Vector3(0, lift_y, 0)
		velocity = Vector3.ZERO
		if u >= 1.0:
			global_position = _ride.b
			_ride = {}
		_send_t += delta
		if _send_t >= 0.05:
			_send_t = 0.0
			world.req_pose.rpc_id(1, global_position, _yaw, _pitch, tool, (inv.get("stack", []) as Array).size())
		return
	# Palmenschleuder: Flugbahn ohne Lenkung, bis man landet
	if _flight_t > 0.0:
		_flight_t -= delta
		velocity.y -= Cfg.GRAVITY * delta
		move_and_slide()
		if is_on_floor() and _flight_t < Cfg.PALM_FLIGHT - 0.3:
			_flight_t = 0.0
		_send_t += delta
		if _send_t >= 0.05:
			_send_t = 0.0
			world.req_pose.rpc_id(1, global_position, _yaw, _pitch, tool, (inv.get("stack", []) as Array).size())
		return
	var accel := 12.0 if is_on_floor() else 4.0
	velocity.x = move_toward(velocity.x, dir.x * speed, accel * speed * delta)
	velocity.z = move_toward(velocity.z, dir.z * speed, accel * speed * delta)
	if not is_on_floor() and not (is_on_wall() and dir.length() > 0.1):
		velocity.y -= Cfg.GRAVITY * delta
	elif active and lit < 0 and Input.is_action_just_pressed("jump"):
		velocity.y = Cfg.JUMP_VELOCITY * (HerdSim.jump_mult(world.state, player_name) if world and world.state else 1.0)
	# Königlicher Rollsteig: trägt dich in Pfeilrichtung [V]
	var carry := Vector3.ZERO
	if is_on_floor() and world and world.state and not world.state.belts.is_empty():
		var bk := BeltSim.world_to_tile(world.state, global_position)
		var bt: Dictionary = world.state.belts.get(bk, {})
		if bt.get("t", "") == "rollsteig":
			var dv: Vector2i = BeltSim.DIRS[int(bt.d)]
			carry = Vector3(dv.x, 0, dv.y) * Cfg.ROLLSTEIG_SPEED
	velocity += carry
	move_and_slide()
	velocity -= carry
	if global_position.y < -20.0:
		global_position = Vector3(0, 2, -40)
		velocity = Vector3.ZERO
	if is_on_floor() and dir.length() > 0.1:
		_step_t += delta * speed
		if _step_t > 2.2:
			_step_t = 0.0
			Sfx.play("step", 0.06)
	_send_t += delta
	if _send_t >= 0.05:
		_send_t = 0.0
		var n := (inv.get("stack", []) as Array).size()
		world.req_pose.rpc_id(1, global_position, _yaw, _pitch, tool, n)

## Schleudert die Figur auf einer Wurfparabel in PALM_FLIGHT Sekunden zum Ziel.
## Schrägaufzug: von a die Stufen hinauf nach b in dur Sekunden (n Stufen); Eingaben sind solange aus
func ride(a: Vector3, b: Vector3, dur: float, n: int) -> void:
	_ride = {"a": a, "b": b, "t": 0.0, "dur": maxf(0.1, dur), "n": maxi(1, n)}
	_flight_t = 0.0
	velocity = Vector3.ZERO

func riding() -> bool:
	return not _ride.is_empty()

func launch(target: Vector3) -> void:
	var t := Cfg.PALM_FLIGHT
	var d := target - global_position
	velocity = Vector3(d.x / t, (d.y + 0.5 * Cfg.GRAVITY * t * t) / t, d.z / t)
	_flight_t = t
	global_position.y += 0.3

func _update_heat(delta: float, working: bool) -> void:
	_shade_t -= delta
	if _shade_t <= 0.0 and world and world.sun:
		_shade_t = 0.25
		var from := global_position + Vector3(0, 1.6, 0)
		var q := PhysicsRayQueryParameters3D.create(from, from + world.sun.global_transform.basis.z * 120.0,
			WorldBuilder.L_WORLD | WorldBuilder.L_SHADE | WorldBuilder.L_PYRAMID)
		q.exclude = [get_rid()]
		if station_oid >= 0 and world.views.has(station_oid):
			q.exclude.append((world.views[station_oid] as CollisionObject3D).get_rid())
		in_shade = not get_world_3d().direct_space_state.intersect_ray(q).is_empty()
		if world.state and world.state.litter_of(player_name) >= 0:
			in_shade = true   # unter dem Baldachin der Sänfte [A]
	rested_t = maxf(0.0, rested_t - delta)
	drink_cd = maxf(0.0, drink_cd - delta)
	var rate := Cfg.HEAT_SHADE
	if _station_kind == "sit":
		in_shade = true
		rate = Cfg.HEAT_HUT_SIT
	elif not in_shade:
		rate = Cfg.HEAT_SUN_WORK if working else Cfg.HEAT_SUN_IDLE
		if rested_t > 0.0:
			rate *= Cfg.HEAT_RESTED_MULT
		if world and world.state:
			rate *= HerdSim.heat_mult(world.state, player_name)   # Teeküche: Dattelkühle
			if world.state.linen:
				rate *= Cfg.LINEN_HEAT_MULT
	heat = clampf(heat + rate * delta, 0.0, 100.0)
	# Teeküche: Schattentee verhindert das Umkippen [V „kein Ohnmächtigwerden“]
	if heat >= 100.0 and world and world.state and HerdSim.no_faint(world.state, player_name):
		return
	if heat >= 100.0 and collapsed_t <= 0.0:
		collapsed_t = 3.0
		heat = 45.0
		Sfx.play("thud", 0.0)
		if world:
			world.notify.emit("Du bist in der Hitze umgekippt!")

## Training an Hantelbank/Laufband: die Figur liegt bzw. läuft wirklich an der Station [V].
## Ansicht (Taste V schaltet durch): 0 Ego, 1 Third-Person von hinten, 2 Third-Person von vorne.
## Zielen, Reichweite und Aktionen bleiben immer an Kopf und Blickrichtung der Figur.
var view_mode := 0
var third_person := false
const TP_OFFSET := Vector3(0.7, 0.45, 3.6)      # hinter der Figur, über der Schulter
const TP_FRONT := Vector3(0.0, 0.15, -3.2)      # vor der Figur, Blick aufs Gesicht

func set_view_mode(m: int) -> void:
	view_mode = clampi(m, 0, 2)
	third_person = view_mode > 0
	if Settings.view_mode != view_mode:
		Settings.view_mode = view_mode
		Settings.save_settings()
	if avatar:
		avatar.visible = third_person
		avatar.show_label(false)   # eigener Name nicht über dem eigenen Kopf
	if viewmodel:
		viewmodel.visible = not third_person and _station_kind != "bench"
	if camera:
		camera.position = Vector3.ZERO
		camera.rotation = Vector3.ZERO
	if world:
		world.notify.emit(["EGO-ANSICHT", "THIRD-PERSON · VON HINTEN", "THIRD-PERSON · VON VORNE"][view_mode])

func set_third_person(on: bool) -> void:
	set_view_mode(1 if on else 0)

## Blickrichtung und Startpunkt für Zielen/Werfen/Pusten (unabhängig von der Kameraposition).
func aim_dir() -> Vector3:
	return -head.global_transform.basis.z

func _update_tp_camera() -> void:
	if not third_person or camera == null:
		return
	if _station_kind != "":
		# An Hantelbank, Laufband und in der Hütte: feste Kamera schräg vor der Station, Blick auf die eigene Figur
		var so := Vector3(0.0, 1.9, -3.8) if _station_kind == "sit" else Vector3(2.9, 2.3, 1.0)
		if view_mode == 2:
			so = Vector3(1.2, 1.6, -3.2) if _station_kind == "sit" else Vector3(-2.9, 2.3, -1.0)
		camera.global_position = _station_pos + so.rotated(Vector3.UP, _station_rot)
		camera.look_at(_station_pos + Vector3(0, 0.9 if _station_kind != "bench" else 1.0, 0), Vector3.UP)
		return
	var off := TP_FRONT if view_mode == 2 else TP_OFFSET
	# Kamera nicht durch Wände/Pyramide schieben
	var want := head.global_transform * off
	var q := PhysicsRayQueryParameters3D.create(head.global_position, want, WorldBuilder.L_WORLD | WorldBuilder.L_PYRAMID)
	q.exclude = [get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	var f := 1.0
	if not hit.is_empty():
		f = clampf(head.global_position.distance_to(hit.position) / off.length() - 0.08, 0.1, 1.0)
	camera.position = off * f
	# von vorne: Kamera dreht sich um und schaut die Figur an
	if view_mode == 2:
		camera.look_at(head.global_position - Vector3(0, 0.15, 0), Vector3.UP)
	else:
		camera.rotation = Vector3.ZERO
	if avatar:
		avatar.set_pitch(_pitch)
		avatar.set_carry((inventory().get("stack", []) as Array).size(), tool)
		avatar.set_held(_held_obj(), world)

## Glättung: Die Figur bewegt sich im Physik-Takt (60 Hz), der Bildschirm läuft schneller (z. B. 165 Hz).
## Damit Kamera und eigene Figur nicht ruckeln, wird zwischen den letzten zwei Physik-Positionen gemittelt
## und die Blickrichtung jedes Bild nachgeführt.
var _prev_pos := Vector3.ZERO
var _cur_pos := Vector3.ZERO
var _last_pf := -1

func _process(_delta: float) -> void:
	if not is_multiplayer_authority() or camera == null:
		return
	var pf := Engine.get_physics_frames()
	if pf != _last_pf:
		_prev_pos = _cur_pos if _last_pf >= 0 and _cur_pos.distance_to(global_position) < 4.0 else global_position
		_cur_pos = global_position
		_last_pf = pf
	var smooth := _prev_pos.lerp(_cur_pos, Engine.get_physics_interpolation_fraction()) - global_position
	if _station_kind == "":
		rotation.y = _yaw
		head.rotation.x = _pitch
	else:
		smooth = Vector3.ZERO
	if not third_person:
		camera.position = Vector3.ZERO
	_update_tp_camera()
	if _station_kind == "" or not third_person:
		camera.global_position += smooth
	if avatar:
		avatar.position = smooth.rotated(Vector3.UP, -rotation.y)

var _seat := 0

func set_station(oid: int, seat := 0) -> void:
	var kind := ""
	if oid >= 0 and world and world.state and world.state.objects.has(oid):
		kind = {"hantelbank": "bench", "laufband": "tread", "schattenhuette": "sit"}.get(str(world.state.objects[oid].type), "")
	_seat = seat
	_station_t = 0.0
	if avatar:
		avatar.set_station(kind)
	if not is_multiplayer_authority():
		return
	if kind != "":
		var o: Dictionary = world.state.objects[oid]
		_station_pos = o.pos
		_station_rot = float(o.rot)
		velocity = Vector3.ZERO
		if kind == "sit":
			_yaw = _station_rot        # Blick aus der Hütte hinaus (Öffnung bei −z)
			_pitch = 0.0
	elif _station_kind == "sit":
		# vor der Hütte aufstehen
		global_position = _station_pos + Vector3((_seat - 1) * 1.1, 0.2, -2.6).rotated(Vector3.UP, _station_rot)
		head.position = Vector3(0, 1.62, 0)
	elif _station_kind != "":
		# neben der Station wieder aufstehen
		global_position = _station_pos + Vector3(1.6, 0.2, 0).rotated(Vector3.UP, _station_rot)
		_yaw = _station_rot
		head.position = Vector3(0, 1.62, 0)
		head.rotation = Vector3(_pitch, 0, 0)
	station_oid = oid
	_station_kind = kind
	if viewmodel:
		viewmodel.visible = kind != "bench" and not third_person

func _station_physics(delta: float) -> void:
	_station_t += delta
	_update_heat(delta, true)
	rotation.y = _station_rot
	velocity = Vector3.ZERO
	if _station_kind == "sit":
		# auf der Bank in der Hütte sitzen, frei umschauen; Bewegen/Springen/E = aufstehen
		global_position = _station_pos + Vector3((_seat - 1) * 1.1, 0.0, 0.85).rotated(Vector3.UP, _station_rot)
		rotation.y = _yaw
		head.position = Vector3(0, 1.15, 0)
		head.rotation = Vector3(_pitch, 0, 0)
		if not input_blocked and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and _station_t > 0.4 and (Input.is_action_just_pressed("jump") \
				or Input.is_action_just_pressed("interact") or Input.get_vector("move_left", "move_right", "move_forward", "move_back").length() > 0.5):
			_station_t = -10.0
			world.req_station.rpc_id(1, -1)
		_send_t += delta
		if _send_t >= 0.05:
			_send_t = 0.0
			world.req_pose.rpc_id(1, global_position, _yaw, _pitch, tool, 0)
		return
	if _station_kind == "bench":
		# auf dem Rücken, Kopf hinter der Stange, Blick zur Stange und zu den Füßen
		global_position = _station_pos
		head.position = Vector3(0, 0.88, -0.85)
		head.rotation = Vector3(deg_to_rad(78), PI, 0)
	else:
		# auf dem Laufband: auf der Stelle laufen, Blick zur Anzeige
		global_position = _station_pos + Vector3(0, 0.32, 0.3).rotated(Vector3.UP, _station_rot)
		head.position = Vector3(0, 1.62 + absf(sin(_station_t * 9.0)) * 0.06, 0)
		head.rotation = Vector3(deg_to_rad(-8), 0, 0)
		if viewmodel:
			viewmodel.position.y = sin(_station_t * 9.0) * 0.02
	_send_t += delta
	if _send_t >= 0.05:
		_send_t = 0.0
		world.req_pose.rpc_id(1, global_position, _station_rot, 0.0, tool, 0)

## Sitzpose in der Sänfte (alle Figuren); beim Aussteigen tritt die eigene Figur seitlich heraus.
func _update_litter_pose() -> void:
	var r := world != null and world.state != null and world.state.litter_of(player_name) >= 0
	if r == _riding:
		return
	_riding = r
	if avatar and _station_kind == "":
		avatar.set_station("litter" if r else "")
	if _station_kind == "":
		head.position = Vector3(0, Avatar.LITTER_EYE if r else 1.62, 0)   # Augen dort, wo der Kopf auf dem Sitz ist
	if not r and is_multiplayer_authority():
		global_position += global_transform.basis.x * 1.4
		velocity = Vector3.ZERO

func cool(amount: float) -> void:
	heat = clampf(heat + amount, 0.0, 100.0)

func apply_pose(pos: Vector3, yaw: float, pitch: float, p_tool: int, stack_n: int) -> void:
	_target_pos = pos
	_target_yaw = yaw
	_remote_tool = p_tool
	_remote_stack = stack_n
	if avatar:
		avatar.set_pitch(pitch)

func _remote_update(delta: float) -> void:
	var t := minf(1.0, delta * 12.0)
	if global_position.distance_to(_target_pos) > 8.0:
		global_position = _target_pos
	else:
		global_position = global_position.lerp(_target_pos, t)
	rotation.y = lerp_angle(rotation.y, _target_yaw, t)
	if avatar:
		avatar.set_carry(_remote_stack, _remote_tool)
		avatar.set_held(_held_obj(), world)
