class_name PauseMenu
extends Control
## Pausemenü (Esc). Das Spiel läuft im Multiplayer weiter. Enthält Einladungen (Beitrittscodes).

signal leave_requested

var world: World
var hud: HUD
var _v: VBoxContainer

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = Ui.theme()
	hud.set_menu(true)
	var cc := Ui.overlay(self)
	_v = Ui.panel(cc, "Pause")
	_v.custom_minimum_size = Vector2(460, 0)
	_v.add_child(Ui.button("Fortsetzen", close, 440))
	if world.is_server():
		_v.add_child(Ui.button("Freunde einladen", _show_invite, 440))
		_v.add_child(Ui.button("Speichern", func(): world.save_now(), 440))
	if not world.state.crowned.is_empty():
		_v.add_child(Ui.button("Prestige-Tafel", func():
			close()
			var ev := EndingView.new()
			ev.world = world
			ev.hud = hud
			ev.instant = true
			hud.add_child(ev), 440))
	_v.add_child(Ui.button("Einstellungen", func():
		var s := SettingsMenu.new()
		add_child(s), 440))
	_v.add_child(Ui.button("Zum Hauptmenü" + (" (speichert)" if world.is_server() else ""), func():
		close()
		leave_requested.emit(), 440))
	_v.add_child(Ui.button("Spiel beenden", func():
		if world.is_server():
			world.save_now()
		get_tree().quit(), 440))

func _show_invite() -> void:
	var o := Ui.overlay(self)
	var v := Ui.panel(o, "Freunde einladen")
	v.custom_minimum_size = Vector2(640, 0)
	var info := Ui.label("Gib einem Freund einen dieser Codes. Er wählt im Hauptmenü \"Spiel beitreten\".\n" +
		"Internet: braucht UPnP oder eine Portweiterleitung (UDP %d) am Router.\n" % Net.port +
		"VPN: kostenloses virtuelles LAN wie Tailscale/ZeroTier/Radmin – funktioniert ohne Routerzugriff.", 15)
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.custom_minimum_size.x = 600
	v.add_child(info)
	var upnp := Ui.label("UPnP: " + ("aktiv (Port %d geöffnet)" % Net.port if Net.upnp_ok else "nicht verfügbar – Portweiterleitung oder VPN nutzen"), 15)
	v.add_child(upnp)
	for c in Net.join_codes():
		var h := HBoxContainer.new()
		var l := Ui.label("%s (%s):" % [c.label, c.ip], 18)
		l.custom_minimum_size.x = 260
		h.add_child(l)
		var code := LineEdit.new()
		code.text = c.code
		code.editable = false
		code.custom_minimum_size.x = 180
		h.add_child(code)
		var cs: String = c.code
		h.add_child(Ui.button("Kopieren", func(): DisplayServer.clipboard_set(cs), 120))
		v.add_child(h)
	v.add_child(Ui.button("Zurück", func(): o.get_parent().queue_free(), 600))

func close() -> void:
	hud.set_menu(false)
	queue_free()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		if get_child_count() > 1:
			get_child(get_child_count() - 1).queue_free()
		else:
			close()
