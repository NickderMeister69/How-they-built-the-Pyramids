extends Node
## Einstellungen (gespeichert in user://settings.cfg) und Tastenbelegung.

signal changed

const PATH := "user://settings.cfg"

var player_name := "Spieler"
## Zufällige Kennung dieses Spiels (0.9.10): Daran hängt der eigene Fortschritt in einer Welt, nicht am Namen.
var player_id := ""
var persist := true          # false bei Testläufen (--name/--autotest): echte settings.cfg nicht überschreiben
var mouse_sensitivity := 0.12
var fov := 75.0
var master_volume := 0.8
var sfx_volume := 0.7        # Effekte (Bus „SFX“)
var voice_volume := 0.6      # Brabbel-Stimmen der Zurufe (Bus „Stimmen“)
var music_volume := 0.3      # Hintergrundmusik (Bus „Musik“), bewusst leise (0.9.72)
var sound_on := true         # Ton ganz aus/an
var fullscreen := false
var vsync := true
var shadows := 2          # 0 aus, 1 mittel, 2 hoch
var max_fps := 165
var render_scale := 1.0
var last_join := ""
var view_mode := 0          # 0 Ego, 1 Third-Person hinten, 2 Third-Person vorne (Taste V)
# Grafik: Hochskalierung (DLSS gibt es in Godot nicht – FSR 2.2 ist das Gegenstück und läuft auf jeder GPU)
var upscaler := 0          # 0 aus, 1 FSR 1.0, 2 FSR 2.2
var antialias := 3         # 0 aus, 1 FXAA, 2 TAA, 3 MSAA 4×
var quality := 1           # 0 Standard (wie im Original), 1 Realistisch
var sdfgi := false         # Globale Beleuchtung (teuer)
var console_enabled := false   # 0.9.9: Konsole in Spielen, die ich hoste (nur der Host entscheidet)
var grand_unlocked := false    # 0.9.70: Große Pyramide frei, sobald man eine normale Pyramide gekrönt hat (auch als Gast)

func _ready() -> void:
	_setup_input()
	load_settings()
	apply()

# --- Tastenbelegung ----------------------------------------------------------------
## Eine Belegung ist ein int: Taste = physischer Keycode (> 0), Maustaste = −Button-Index (< 0).
## Ab 0.9.11 darf eine Taste Umschalter tragen (KEY_MASK_CTRL/ALT/SHIFT, z. B. Strg+K für die Konsole).
const DEFAULT_KEYS := {
	"move_forward": KEY_W, "move_back": KEY_S, "move_left": KEY_A, "move_right": KEY_D,
	"jump": KEY_SPACE, "sprint": KEY_SHIFT, "primary": -MOUSE_BUTTON_LEFT, "secondary": -MOUSE_BUTTON_RIGHT,
	"interact": KEY_E, "inspect": KEY_F, "drop": KEY_G, "rotate": KEY_R, "demolish": KEY_Q, "carry": KEY_T,
	"tool_hands": KEY_1, "tool_bowl": KEY_2, "tool_hammer": KEY_3, "tool_whip": KEY_4, "hammer_b": KEY_B,
	"view_toggle": KEY_V, "players": KEY_TAB, "chat": KEY_ENTER, "pause": KEY_ESCAPE, "console": KEY_K | KEY_MASK_CTRL,   # 0.9.11: Strg+K (Wunsch Nick)
	"tab_switch": KEY_Q, "lock": KEY_SPACE, "mute": KEY_M,   # 0.9.77: Ton aus/an
}
## Was im Menü „Steuerung“ einstellbar ist, mit deutscher Bezeichnung (Reihenfolge = Anzeige).
## tab_switch und lock folgen automatisch demolish bzw. jump (gleiche Taste wie im Original).
const BINDABLE := [
	["move_forward", "Vorwärts"], ["move_back", "Rückwärts"], ["move_left", "Links"], ["move_right", "Rechts"],
	["jump", "Springen / Klettern"], ["sprint", "Rennen"],
	["primary", "Hauptaktion (nehmen, gießen, setzen, bauen)"], ["secondary", "Zweitaktion (pusten, werfen, Baupläne)"],
	["interact", "Benutzen"], ["inspect", "Upgrades / Profil"], ["drop", "Fallen lassen"],
	["rotate", "Drehen"], ["demolish", "Abreißen / Shabti absetzen (halten)"], ["carry", "Gebäude aufheben (halten)"],
	["tool_hands", "Hände"], ["tool_bowl", "Lehmschale"], ["tool_hammer", "Baumeisterhammer"], ["hammer_b", "Baumeisterhammer (2. Taste)"],
	["tool_whip", "Peitsche"], ["view_toggle", "Ansicht wechseln (Ego / Third-Person)"],
	["players", "Übersicht (halten)"], ["chat", "Chat"], ["pause", "Pausemenü"],
	["console", "Konsole (Host immer, Gäste wenn erlaubt)"], ["mute", "Ton aus / an"],
]
const LINKED := {"tab_switch": "demolish", "lock": "jump"}
var tut_progress := {}   # Weltdatei-Kürzel -> erledigte „Erste Schritte“ (Sicherung, falls sich der Spielername ändert)
var keys := {}   # action -> int (nur Abweichungen vom Standard werden gespeichert)

func _setup_input() -> void:
	for action in DEFAULT_KEYS:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
	_apply_keys()

func binding(action: String) -> int:
	if LINKED.has(action):
		return binding(LINKED[action])
	return int(keys.get(action, DEFAULT_KEYS.get(action, 0)))

func _apply_keys() -> void:
	for action in DEFAULT_KEYS:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		InputMap.action_erase_events(action)
		InputMap.action_add_event(action, _event(binding(action)))

static func _event(code: int) -> InputEvent:
	if code < 0:
		var mb := InputEventMouseButton.new()
		mb.button_index = -code
		return mb
	var ev := InputEventKey.new()
	ev.physical_keycode = code & KEY_CODE_MASK
	ev.ctrl_pressed = (code & KEY_MASK_CTRL) != 0
	ev.alt_pressed = (code & KEY_MASK_ALT) != 0
	ev.shift_pressed = (code & KEY_MASK_SHIFT) != 0
	return ev

## Neue Belegung setzen (wird sofort aktiv und gespeichert).
func rebind(action: String, code: int) -> void:
	if code == int(DEFAULT_KEYS.get(action, 0)):
		keys.erase(action)
	else:
		keys[action] = code
	_apply_keys()
	save_settings()
	changed.emit()

func reset_keys() -> void:
	keys.clear()
	_apply_keys()
	save_settings()
	changed.emit()

## Aktionen (außer `action`), die dieselbe Taste benutzen – für den Hinweis im Menü.
func conflicts(action: String) -> Array:
	var out := []
	for pair in BINDABLE:
		if pair[0] != action and binding(pair[0]) == binding(action):
			out.append(pair[1])
	return out

## Lesbarer Name, z. B. „E“, „Leertaste“, „Linksklick“.
static func code_name(code: int) -> String:
	if code < 0:
		match -code:
			MOUSE_BUTTON_LEFT: return "Linksklick"
			MOUSE_BUTTON_RIGHT: return "Rechtsklick"
			MOUSE_BUTTON_MIDDLE: return "Mausrad-Klick"
			MOUSE_BUTTON_WHEEL_UP: return "Mausrad hoch"
			MOUSE_BUTTON_WHEEL_DOWN: return "Mausrad runter"
			MOUSE_BUTTON_XBUTTON1: return "Maustaste 4"
			MOUSE_BUTTON_XBUTTON2: return "Maustaste 5"
		return "Maustaste %d" % -code
	var mods := ""
	if code & KEY_MASK_CTRL:
		mods += "Strg+"
	if code & KEY_MASK_ALT:
		mods += "Alt+"
	if code & KEY_MASK_SHIFT:
		mods += "Shift+"
	if mods != "":
		return mods + code_name(code & KEY_CODE_MASK)
	match code:
		KEY_SPACE: return "Leertaste"
		KEY_SHIFT: return "Shift"
		KEY_CTRL: return "Strg"
		KEY_ALT: return "Alt"
		KEY_ENTER: return "Enter"
		KEY_ESCAPE: return "Esc"
		KEY_TAB: return "Tab"
		KEY_BACKSPACE: return "Rücktaste"
		KEY_CAPSLOCK: return "Feststell"
		KEY_QUOTELEFT: return "^"   # deutsche Tastatur: links neben der 1
	return OS.get_keycode_string(DisplayServer.keyboard_get_keycode_from_physical(code) if DisplayServer.get_name() != "headless" else code)

func key_name(action: String) -> String:
	return code_name(binding(action))

## Feste Tastennamen in Texten und Tooltips auf die eigene Belegung umstellen.
const LABEL_ACTION := {"E": "interact", "F": "inspect", "Q": "demolish", "R": "rotate", "G": "drop", "T": "carry", "B": "hammer_b", "V": "view_toggle",
	"Linksklick": "primary", "Linke Maustaste": "primary", "Rechtsklick": "secondary", "Rechte Maustaste": "secondary",
	"Leertaste": "jump", "Space": "jump", "Tab": "players", "Esc": "pause"}

func remap_key(label: String) -> String:
	if keys.is_empty() or not LABEL_ACTION.has(label):
		return label
	var a: String = LABEL_ACTION[label]
	return key_name(a) if keys.has(a) else label

## Ersetzt „[E]“, „[Linksklick]“ … in einem Text durch die eigene Belegung.
func remap_text(text: String) -> String:
	if keys.is_empty():
		return text
	for lab in LABEL_ACTION:
		var a: String = LABEL_ACTION[lab]
		if keys.has(a):
			text = text.replace("[%s]" % lab, "[%s]" % key_name(a))
	return text

func load_settings() -> void:
	var cf := ConfigFile.new()
	if cf.load(PATH) != OK:
		player_name = "Spieler%d" % (randi() % 900 + 100)
		_ensure_player_id()
		return
	player_name = cf.get_value("player", "name", player_name)
	player_id = str(cf.get_value("player", "id", ""))
	last_join = cf.get_value("player", "last_join", "")
	mouse_sensitivity = cf.get_value("controls", "mouse_sensitivity", mouse_sensitivity)
	fov = cf.get_value("video", "fov", fov)
	fullscreen = cf.get_value("video", "fullscreen", fullscreen)
	vsync = cf.get_value("video", "vsync", vsync)
	shadows = cf.get_value("video", "shadows", shadows)
	max_fps = cf.get_value("video", "max_fps", max_fps)
	render_scale = cf.get_value("video", "render_scale", render_scale)
	master_volume = cf.get_value("audio", "master", master_volume)
	sfx_volume = cf.get_value("audio", "sfx", sfx_volume)
	voice_volume = cf.get_value("audio", "voice", voice_volume)
	music_volume = cf.get_value("audio", "music", music_volume)
	sound_on = cf.get_value("audio", "on", sound_on)
	view_mode = int(cf.get_value("video", "view_mode", 1 if bool(cf.get_value("video", "third_person", false)) else 0))
	keys = {}
	if cf.has_section("keys"):
		for a in cf.get_section_keys("keys"):
			if DEFAULT_KEYS.has(a):
				keys[a] = int(cf.get_value("keys", a))
	_apply_keys()
	upscaler = cf.get_value("video", "upscaler", upscaler)
	antialias = cf.get_value("video", "antialias", antialias)
	quality = cf.get_value("video", "quality", quality)
	sdfgi = cf.get_value("video", "sdfgi", sdfgi)
	console_enabled = cf.get_value("game", "console", console_enabled)
	grand_unlocked = bool(cf.get_value("game", "grand_unlocked", grand_unlocked))
	tut_progress = {}
	if cf.has_section("tut"):
		for k in cf.get_section_keys("tut"):
			tut_progress[k] = int(cf.get_value("tut", k, 0))
	_ensure_player_id()   # erst nach allen Werten, weil es speichert

## „Erste Schritte“ je Welt: Server-Stand und lokale Sicherung zusammenführen.
## Gibt die Bits zurück, die nur lokal bekannt sind (der Server soll sie übernehmen).
func merge_tut(world_name: String, server_bits: int) -> int:
	var k := SaveSystem.slug(world_name)
	var local := int(tut_progress.get(k, 0))
	var both := local | server_bits
	if both != local:
		tut_progress[k] = both
		save_settings()
	return local & ~server_bits

## Legt beim ersten Start eine zufällige Kennung an und speichert sie.
func _ensure_player_id() -> void:
	if player_id != "":
		return
	player_id = Crypto.new().generate_random_bytes(16).hex_encode()
	save_settings()

func save_settings() -> void:
	if not persist:
		return
	var cf := ConfigFile.new()
	cf.set_value("player", "name", player_name)
	cf.set_value("player", "id", player_id)
	cf.set_value("player", "last_join", last_join)
	cf.set_value("controls", "mouse_sensitivity", mouse_sensitivity)
	cf.set_value("video", "fov", fov)
	cf.set_value("video", "fullscreen", fullscreen)
	cf.set_value("video", "vsync", vsync)
	cf.set_value("video", "shadows", shadows)
	cf.set_value("video", "max_fps", max_fps)
	cf.set_value("video", "render_scale", render_scale)
	cf.set_value("audio", "master", master_volume)
	cf.set_value("audio", "sfx", sfx_volume)
	cf.set_value("audio", "voice", voice_volume)
	cf.set_value("audio", "music", music_volume)
	cf.set_value("audio", "on", sound_on)
	cf.set_value("video", "view_mode", view_mode)
	for a in keys:
		cf.set_value("keys", a, keys[a])
	cf.set_value("video", "upscaler", upscaler)
	cf.set_value("video", "antialias", antialias)
	cf.set_value("video", "quality", quality)
	cf.set_value("video", "sdfgi", sdfgi)
	cf.set_value("game", "console", console_enabled)
	cf.set_value("game", "grand_unlocked", grand_unlocked)
	for k in tut_progress:
		cf.set_value("tut", k, int(tut_progress[k]))
	cf.save(PATH)

## Taste „Ton aus / an“ (0.9.77): schaltet den Schalter „Ton an“ um, wendet ihn an und speichert. Rückgabe: Ton jetzt an?
func toggle_sound() -> bool:
	sound_on = not sound_on
	apply_audio()
	save_settings()
	changed.emit()
	return sound_on

## Lautstärken auf die Busse legen. 0 oder „Ton aus“ schaltet den Bus wirklich stumm.
func apply_audio() -> void:
	for nm in ["SFX", "Stimmen", "Musik"]:     # gleiche Namen wie Sfx.BUS_SFX / BUS_VOICE / BUS_MUSIC
		if AudioServer.get_bus_index(nm) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, nm)
			AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master")
	for b in [["Master", master_volume], ["SFX", sfx_volume], ["Stimmen", voice_volume], ["Musik", music_volume]]:
		var i := AudioServer.get_bus_index(b[0])
		if i < 0:
			continue
		var v: float = b[1]
		AudioServer.set_bus_mute(i, v <= 0.001 or (i == 0 and not sound_on))
		AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v, 0.0001)))

func apply() -> void:
	apply_audio()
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
	changed.emit()
