extends Node
## Hilfswerkzeug für Dokumentation/QA: optional Pyramide vorbefüllen (--demo <Ziegel>),
## Kamera positionieren (--cam x,y,z,yaw_deg,pitch_deg) und ein Bildschirmfoto speichern (--shot <png>).

var world: World
var args := {}

func _ready() -> void:
	if world == null:
		await get_tree().create_timer(2.0).timeout
		get_viewport().get_texture().get_image().save_png(str(args.shot))
		print("SHOT gespeichert: ", args.shot)
		get_tree().quit()
		return
	if world.synced:
		_run()
	else:
		world.synced_changed.connect(_run, CONNECT_ONE_SHOT)

func _run() -> void:
	if args.has("demo") and world.is_server():
		var n := mini(int(args.demo), world.state.layout.total)
		var id := 0
		var done := 0
		while done < n and id < world.state.layout.total:
			if world.state.can_place(id):
				world.state.apply_place(id, Cfg.MAT_PLAIN)
				done += 1
			id += 1
		world._apply_full_state()
	await get_tree().create_timer(1.0).timeout
	if args.has("cam") and world.local_player:
		var c := str(args.cam).split(",")
		var p: Player = world.local_player
		p.global_position = Vector3(float(c[0]), float(c[1]), float(c[2]))
		p._yaw = deg_to_rad(float(c[3]))
		p._pitch = deg_to_rad(float(c[4]))
	if args.has("tool") and world.local_player:
		world.local_player.set_tool(int(args.tool))
	if args.has("menu"):
		world.ui_request.emit(str(args.menu))
	if args.has("pause"):
		var ev := InputEventAction.new()
		ev.action = "pause"
		ev.pressed = true
		Input.parse_input_event(ev)
	await get_tree().create_timer(float(args.get("delay", 2.5))).timeout
	var img := get_viewport().get_texture().get_image()
	img.save_png(str(args.shot))
	print("SHOT gespeichert: ", args.shot)
	get_tree().quit()
