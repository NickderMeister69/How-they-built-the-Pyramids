extends Node
## Ablaufsteuerung: Hauptmenü ↔ Spielsitzung (Host oder Client), Pausemenü, Wiederverbindung.
## Kommandozeile (nach "--"): --host <Welt> | --join <ip:port> [--name N] [--port P] [--autotest]

var world: World
var hud: HUD
var menu: MainMenu
var _args := {}
var _last_join := {}
var _autotest: Node

func _ready() -> void:
	_args = _parse_args(OS.get_cmdline_user_args())
	if _args.has("name") or _args.has("autotest") or _args.has("shot"):
		Settings.persist = false   # Testläufe ändern die gespeicherten Einstellungen nicht
	if _args.has("name"):
		Settings.player_name = _args.name
	if _args.has("pid"):   # Tests: eigene Spieler-Kennung (zwei Fenster am selben PC)
		Settings.player_id = str(_args.pid)
	Net.join_failed.connect(_on_join_failed)
	Net.server_lost.connect(func(): leave_to_menu("Verbindung zum Host verloren.", true))
	if _args.has("host"):
		var ws: WorldState = null
		if not _args.has("autotest"):
			ws = SaveSystem.load_world(_args.host)
		if ws == null:
			ws = WorldState.new(int(_args.get("layers", Cfg.LAYERS_CLASSIC)))   # --layers 43: Große Pyramide (Tests)
			ws.setup_new_world(_args.host)
		start_host(ws)
	elif _args.has("join"):
		var d := JoinCode.decode(_args.join)
		start_join(d.ip, int(d.port))
	else:
		show_menu()
		if _args.has("shot"):
			var s: Node = load("res://tests/Screenshot.gd").new()
			s.args = _args
			add_child(s)

func _parse_args(arr: PackedStringArray) -> Dictionary:
	var out := {}
	var i := 0
	while i < arr.size():
		var a := arr[i]
		if a.begins_with("--"):
			var key := a.substr(2)
			if i + 1 < arr.size() and not arr[i + 1].begins_with("--"):
				out[key] = arr[i + 1]
				i += 1
			else:
				out[key] = true
		i += 1
	return out

func show_menu(status := "", offer_reconnect := false) -> void:
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	menu = MainMenu.new()
	add_child(menu)
	menu.host_requested.connect(start_host)
	menu.join_requested.connect(start_join)
	if status != "":
		menu.set_status(status)
	if offer_reconnect and not _last_join.is_empty():
		var b := Ui.button("Erneut verbinden", func(): start_join(_last_join.ip, _last_join.port), 520)
		menu._content.add_child(b)
		menu._content.move_child(b, 0)

func _free_menu() -> void:
	if menu:
		menu.queue_free()
		menu = null

func _make_session() -> void:
	world = World.new()
	add_child(world)
	hud = HUD.new()
	hud.world = world
	add_child(hud)
	world.ui_request.connect(_on_ui_request)
	world.synced_changed.connect(func():
		if DisplayServer.get_name() != "headless" and hud.menus_open == 0:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED)
	if _args.has("autotest"):
		_autotest = load("res://tests/AutoTest.gd").new()
		_autotest.world = world
		_autotest.args = _args
		add_child(_autotest)
	if _args.has("shot"):
		var s: Node = load("res://tests/Screenshot.gd").new()
		s.world = world
		s.args = _args
		add_child(s)

func start_host(ws: WorldState) -> void:
	var port := int(_args.get("port", Net.DEFAULT_PORT))
	var err := Net.host(port, not _args.has("autotest"))
	if err != OK:
		if menu == null:
			show_menu()
		menu.set_status("Host konnte nicht gestartet werden (Port %d belegt?). Fehler %d" % [port, err])
		return
	_free_menu()
	_make_session()
	world.start_host(ws)
	hud.toast("Welt \"%s\" gestartet – Freunde über Esc → \"Freunde einladen\" einladen." % ws.world_name)
	print("HOST gestartet auf Port %d" % port)

func start_join(ip: String, port: int) -> void:
	_last_join = {"ip": ip, "port": port}
	var err := Net.join(ip, port)
	if err != OK:
		_on_join_failed("Verbindung konnte nicht aufgebaut werden (%d)." % err)
		return
	if menu:
		menu.set_status("Verbinde mit %s:%d …" % [ip, port])
	await Net.joined
	if not Net.is_online():
		return
	_free_menu()
	_make_session()
	world.start_client()
	print("CLIENT verbunden mit %s:%d" % [ip, port])

func _on_join_failed(reason: String) -> void:
	print("JOIN FAILED: ", reason)
	Net.close()
	if _args.has("autotest"):
		get_tree().quit(2)
		return
	if menu == null:
		show_menu(reason, true)
	else:
		menu.set_status(reason)

func leave_to_menu(reason := "", offer_reconnect := false) -> void:
	if world == null:
		return
	if world.is_server():
		world.save_now()
	Net.close()
	world.queue_free()
	hud.queue_free()
	world = null
	hud = null
	if _args.has("autotest"):
		print("SESSION ENDED: ", reason)
		get_tree().quit()
		return
	show_menu(reason, offer_reconnect)

func _on_ui_request(what: String, oid: int) -> void:
	if hud == null or hud.menus_open > 0:
		return
	var m: Control
	match what:
		"plans": m = PlansMenu.new()
		"basar": m = BasarMenu.new()
		"trader": m = TraderMenu.new()
		"crown": m = CrownDialog.new()
		"garderobe": m = WardrobeMenu.new()
		"train":
			m = TrainingGame.new()
			m.oid = oid
		"schabti_markt":
			m = ShabtiMenu.new()
		"gear":
			m = GearMenu.new()
			m.key = oid
		"polierrad":
			m = PolierradMenu.new()
			m.oid = oid
		"sieve":
			m = SieveGame.new()
			m.oid = oid
		"carve":
			m = CarveGame.new()
			m.oid = oid
		"herd":
			m = HerdMenu.new()
			m.oid = oid
		"shabti_profile":
			m = ShabtiMenu.new()
			m.mode = "profile"
			m.sid = oid
		"shabti_offer":   # 0.9.35: F auf eine Figur am Markt
			m = ShabtiMenu.new()
			m.mode = "profile"
			m.offer_idx = oid
		_: return
	m.world = world
	m.hud = hud
	hud.add_child(m)

func _unhandled_input(event: InputEvent) -> void:
	if world == null or hud == null or not world.synced:
		return
	if event.is_action_pressed("pause") and hud.menus_open == 0:
		get_viewport().set_input_as_handled()
		var pm := PauseMenu.new()
		pm.world = world
		pm.hud = hud
		pm.leave_requested.connect(func(): leave_to_menu())
		hud.add_child(pm)
	elif event is InputEventMouseButton and event.pressed and hud.menus_open == 0 and DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and world and world.is_server():
		world.save_now()
