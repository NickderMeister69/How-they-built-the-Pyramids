extends Node
## Einstellungen (gespeichert in user://settings.cfg) und Tastenbelegung.

signal changed

const PATH := "user://settings.cfg"

var player_name := "Spieler"
var mouse_sensitivity := 0.12
var fov := 75.0
var master_volume := 0.8
var fullscreen := false
var vsync := true
var shadows := 2          # 0 aus, 1 mittel, 2 hoch
var max_fps := 165
var render_scale := 1.0
var last_join := ""
var third_person := false   # Kamera hinter der Figur (Taste V)
# Grafik: Hochskalierung (DLSS gibt es in Godot nicht – FSR 2.2 ist das Gegenstück und läuft auf jeder GPU)
var upscaler := 0          # 0 aus, 1 FSR 1.0, 2 FSR 2.2
var antialias := 3         # 0 aus, 1 FXAA, 2 TAA, 3 MSAA 4×
var quality := 1           # 0 Standard (wie im Original), 1 Realistisch
var sdfgi := false         # Globale Beleuchtung (teuer)

func _ready() -> void:
	_setup_input()
	load_settings()
	apply()

func _setup_input() -> void:
	var keys := {
		"move_forward": [KEY_W], "move_back": [KEY_S], "move_left": [KEY_A], "move_right": [KEY_D],
		"jump": [KEY_SPACE], "sprint": [KEY_SHIFT], "interact": [KEY_E], "inspect": [KEY_F],
		"tool_hands": [KEY_1], "tool_bowl": [KEY_2], "tool_hammer": [KEY_3], "tool_whip": [KEY_4],
		"rotate": [KEY_R], "tab_switch": [KEY_Q], "drop": [KEY_G], "chat": [KEY_ENTER], "view_toggle": [KEY_V],
		"pause": [KEY_ESCAPE], "players": [KEY_TAB], "demolish": [KEY_Q], "hammer_b": [KEY_B], "lock": [KEY_SPACE],
	}
	for action in keys:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for k in keys[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = k
			InputMap.action_add_event(action, ev)
	for pair in [["primary", MOUSE_BUTTON_LEFT], ["secondary", MOUSE_BUTTON_RIGHT]]:
		if not InputMap.has_action(pair[0]):
			InputMap.add_action(pair[0])
		var mb := InputEventMouseButton.new()
		mb.button_index = pair[1]
		InputMap.action_add_event(pair[0], mb)

func load_settings() -> void:
	var cf := ConfigFile.new()
	if cf.load(PATH) != OK:
		player_name = "Spieler%d" % (randi() % 900 + 100)
		return
	player_name = cf.get_value("player", "name", player_name)
	last_join = cf.get_value("player", "last_join", "")
	mouse_sensitivity = cf.get_value("controls", "mouse_sensitivity", mouse_sensitivity)
	fov = cf.get_value("video", "fov", fov)
	fullscreen = cf.get_value("video", "fullscreen", fullscreen)
	vsync = cf.get_value("video", "vsync", vsync)
	shadows = cf.get_value("video", "shadows", shadows)
	max_fps = cf.get_value("video", "max_fps", max_fps)
	render_scale = cf.get_value("video", "render_scale", render_scale)
	master_volume = cf.get_value("audio", "master", master_volume)
	third_person = cf.get_value("video", "third_person", third_person)
	upscaler = cf.get_value("video", "upscaler", upscaler)
	antialias = cf.get_value("video", "antialias", antialias)
	quality = cf.get_value("video", "quality", quality)
	sdfgi = cf.get_value("video", "sdfgi", sdfgi)

func save_settings() -> void:
	var cf := ConfigFile.new()
	cf.set_value("player", "name", player_name)
	cf.set_value("player", "last_join", last_join)
	cf.set_value("controls", "mouse_sensitivity", mouse_sensitivity)
	cf.set_value("video", "fov", fov)
	cf.set_value("video", "fullscreen", fullscreen)
	cf.set_value("video", "vsync", vsync)
	cf.set_value("video", "shadows", shadows)
	cf.set_value("video", "max_fps", max_fps)
	cf.set_value("video", "render_scale", render_scale)
	cf.set_value("audio", "master", master_volume)
	cf.set_value("video", "third_person", third_person)
	cf.set_value("video", "upscaler", upscaler)
	cf.set_value("video", "antialias", antialias)
	cf.set_value("video", "quality", quality)
	cf.set_value("video", "sdfgi", sdfgi)
	cf.save(PATH)

func apply() -> void:
	if DisplayServer.get_name() == "headless":
		changed.emit()
		return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_MAXIMIZED)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = max_fps
	var vp := get_viewport()
	# Hochskalierung: FSR 2.2 bringt bei 67–77 % Renderauflösung fast native Schärfe (ähnlich DLSS „Qualität“)
	match upscaler:
		1: vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR
		2: vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR2
		_: vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	vp.scaling_3d_scale = render_scale
	# Kantenglättung (FSR 2.2 glättet selbst; MSAA/TAA dann aus)
	var fsr2 := upscaler == 2
	vp.msaa_3d = Viewport.MSAA_4X if antialias == 3 and not fsr2 else Viewport.MSAA_DISABLED
	vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if antialias == 1 and not fsr2 else Viewport.SCREEN_SPACE_AA_DISABLED
	vp.use_taa = antialias == 2 and not fsr2
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(master_volume, 0.0001)))
	changed.emit()
