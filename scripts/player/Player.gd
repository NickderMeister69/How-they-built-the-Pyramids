class_name Player
extends CharacterBody3D
## Spielfigur (Ego-Perspektive). Der eigene Spieler wird lokal gesteuert und sendet seine
## Pose an alle (über den Server weitergeleitet); fremde Spieler werden interpoliert.

const TOOL_HANDS := 1
const TOOL_BOWL := 2
const TOOL_HAMMER := 3

var peer_id := 1
var player_name := ""
var color := Color.WHITE
var world: World
var tool := TOOL_HANDS
var input_blocked := false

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
		_yaw = rotation.y
	_target_pos = global_position

func set_tool(t: int) -> void:
	if t == tool:
		return
	tool = t
	Sfx.play("click")
	if interaction:
		interaction.on_tool_changed()

func inventory() -> Dictionary:
	if world == null or world.state == null:
		return {}
	return world.state.ensure_player(player_name)

func _unhandled_input(event: InputEvent) -> void:
	if not is_multiplayer_authority() or input_blocked:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var s := Settings.mouse_sensitivity * 0.01
		_yaw -= event.relative.x * s
		_pitch = clampf(_pitch - event.relative.y * s, deg_to_rad(-89), deg_to_rad(89))
	if event.is_action_pressed("tool_hands"):
		set_tool(TOOL_HANDS)
	elif event.is_action_pressed("tool_bowl"):
		set_tool(TOOL_BOWL)
	elif event.is_action_pressed("tool_hammer"):
		set_tool(TOOL_HAMMER)

func _physics_process(delta: float) -> void:
	if not is_multiplayer_authority():
		_remote_update(delta)
		return
	rotation.y = _yaw
	head.rotation.x = _pitch
	var inp := Vector2.ZERO
	var active := not input_blocked and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	if active:
		inp = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var inv := inventory()
	var speed := Cfg.WALK_SPEED * (1.0 + Cfg.SPEED_PER_LEVEL * float(inv.get("speed", 0)))
	if active and Input.is_action_pressed("sprint"):
		speed *= Cfg.SPRINT_MULT
	var dir := (transform.basis * Vector3(inp.x, 0, inp.y)).normalized()
	var accel := 12.0 if is_on_floor() else 4.0
	velocity.x = move_toward(velocity.x, dir.x * speed, accel * speed * delta)
	velocity.z = move_toward(velocity.z, dir.z * speed, accel * speed * delta)
	if not is_on_floor():
		velocity.y -= Cfg.GRAVITY * delta
	elif active and Input.is_action_just_pressed("jump"):
		velocity.y = Cfg.JUMP_VELOCITY
	move_and_slide()
	if global_position.y < -20.0:
		global_position = Vector3(0, 2, -40)
		velocity = Vector3.ZERO
	if is_on_floor() and dir.length() > 0.1:
		_step_t += delta * speed
		if _step_t > 2.2:
			_step_t = 0.0
			Sfx.play("thud", 0.3)
	_send_t += delta
	if _send_t >= 0.05:
		_send_t = 0.0
		var n := (inv.get("stack", []) as Array).size()
		net_pose.rpc(global_position, _yaw, _pitch, tool, n)

@rpc("authority", "call_remote", "unreliable_ordered")
func net_pose(pos: Vector3, yaw: float, pitch: float, p_tool: int, stack_n: int) -> void:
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
