class_name ConsoleView
extends PanelContainer
## Konsolenfenster (0.9.9): Verlauf oben, Eingabezeile unten. Öffnen und Schließen mit der Konsolen-Taste
## (Standard ^), Esc schließt auch. Pfeil hoch/runter holt frühere Eingaben zurück.
## Die Befehle prüft und führt der Server aus (World.req_console); hier wird nur getippt und angezeigt.

var world: World
var hud: HUD
var _log: RichTextLabel
var _edit: LineEdit
var _history: Array[String] = []
var _hist_i := -1
const MAX_LINES := 60

func _ready() -> void:
	visible = false
	add_theme_stylebox_override("panel", Ui.dark_box(0.94))
	set_anchors_preset(Control.PRESET_TOP_WIDE)
	offset_left = 380    # links bleibt das Ereignisfeld frei – dort sehen alle, welche Befehle benutzt wurden
	offset_right = -18
	offset_top = 130     # unter Fortschrittsbalken und Münzanzeige
	custom_minimum_size = Vector2(0, 320)
	var v := VBoxContainer.new()
	add_child(v)
	var head := Ui.label("KONSOLE", 16, Color(0.98, 0.8, 0.45))
	v.add_child(head)
	_log = RichTextLabel.new()
	_log.bbcode_enabled = true
	_log.scroll_following = true
	_log.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_log.custom_minimum_size = Vector2(0, 240)
	_log.add_theme_font_size_override("normal_font_size", 14)
	v.add_child(_log)
	_edit = LineEdit.new()
	_edit.max_length = 100
	_edit.placeholder_text = "Befehl eingeben, Enter schickt ab – „hilfe“ zeigt alle Befehle"
	_edit.text_submitted.connect(_submit)
	v.add_child(_edit)
	world.console_reply.connect(func(t, ok): add_line(t, Color(0.85, 0.95, 0.8) if ok else Color(1.0, 0.6, 0.5)))
	world.console_changed.connect(func(on): add_line("Der Host hat die Konsole %s." % ("eingeschaltet" if on else "ausgeschaltet"), Color(0.8, 0.8, 0.8)))

func is_open() -> bool:
	return visible

func open() -> void:
	if visible:
		return
	visible = true
	hud.set_menu(true)
	if _log.get_parsed_text().strip_edges() == "":
		add_line("„hilfe“ zeigt alle Befehle." if (world.console_on or world.is_server()) else "Die Konsole ist für Gäste aus. Nur der Host kann sie freigeben (Einstellungen → Spiel).", Color(0.8, 0.8, 0.8))
	_edit.text = ""
	_edit.grab_focus.call_deferred()

func close() -> void:
	if not visible:
		return
	visible = false
	_edit.release_focus()
	hud.set_menu(false)

func add_line(text: String, color := Color.WHITE) -> void:
	if text == "":
		return
	_log.append_text("[color=#%s]%s[/color]\n" % [color.to_html(false), text.replace("[", "[lb]")])
	while _log.get_paragraph_count() > MAX_LINES:
		_log.remove_paragraph(0)

func _submit(t: String) -> void:
	var line := t.strip_edges()
	_edit.text = ""
	if line == "":
		return
	_history.push_front(line)
	if _history.size() > 20:
		_history.pop_back()
	_hist_i = -1
	add_line("> " + line, Color(0.98, 0.88, 0.62))
	world.req_console.rpc_id(1, line)

## Vor der Eingabezeile abfangen: sonst landet die Taste (früher ^, ab 0.9.11 Strg+K) beim Schließen im Textfeld.
func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("console") or event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		close()
	elif event is InputEventKey and event.pressed and _history.size() > 0 and event.keycode in [KEY_UP, KEY_DOWN]:
		_hist_i = clampi(_hist_i + (1 if event.keycode == KEY_UP else -1), -1, _history.size() - 1)
		_edit.text = "" if _hist_i < 0 else _history[_hist_i]
		_edit.caret_column = _edit.text.length()
		get_viewport().set_input_as_handled()
