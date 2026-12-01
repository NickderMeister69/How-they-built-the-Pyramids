class_name SettingsMenu
extends Control
## Einstellungen: Spieler, Steuerung, Grafik, Audio. Änderungen werden sofort angewendet und gespeichert.

signal closed

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = Ui.theme()
	var cc := Ui.overlay(self)
	var v := Ui.panel(cc, "Einstellungen")
	v.custom_minimum_size = Vector2(620, 0)
	var tabs := TabContainer.new()
	tabs.custom_minimum_size = Vector2(600, 380)
	v.add_child(tabs)
	# --- Spiel
	var g := _page(tabs, "Spiel")
	var name_edit := LineEdit.new()
	name_edit.text = Settings.player_name
	name_edit.max_length = 20
	name_edit.text_changed.connect(func(t): Settings.player_name = t.strip_edges() if t.strip_edges() != "" else "Spieler")
	_row(g, "Spielername", name_edit)
	_slider(g, "Mausempfindlichkeit", 0.02, 0.5, 0.01, Settings.mouse_sensitivity, func(x): Settings.mouse_sensitivity = x)
	_slider(g, "Sichtfeld (FOV)", 60, 110, 1, Settings.fov, func(x): Settings.fov = x)
	_check(g, "Third-Person-Ansicht (Taste V)", Settings.third_person, func(b):
		Settings.third_person = b
		var w = get_tree().get_first_node_in_group("world")
		if w and w.local_player:
			w.local_player.set_third_person(b))
	# --- Grafik
	var gr := _page(tabs, "Grafik")
	_check(gr, "Vollbild", Settings.fullscreen, func(b): Settings.fullscreen = b)
	_check(gr, "VSync", Settings.vsync, func(b): Settings.vsync = b)
	var sh := OptionButton.new()
	for s in ["Aus", "Mittel", "Hoch"]:
		sh.add_item(s)
	sh.selected = Settings.shadows
	sh.item_selected.connect(func(i): Settings.shadows = i)
	_row(gr, "Schatten (ab nächster Welt)", sh)
	var fps := OptionButton.new()
	var fps_vals := [60, 120, 144, 165, 0]
	for f in fps_vals:
		fps.add_item("Unbegrenzt" if f == 0 else str(f))
	fps.selected = maxi(0, fps_vals.find(Settings.max_fps))
	fps.item_selected.connect(func(i): Settings.max_fps = fps_vals[i])
	_row(gr, "FPS-Limit", fps)
	var q := OptionButton.new()
	for t in ["Standard (wie im Original)", "Realistisch (indirektes Licht, Spiegelungen, Lichtstrahlen)"]:
		q.add_item(t)
	q.selected = Settings.quality
	q.item_selected.connect(func(i): Settings.quality = i; Settings.apply(); Settings.save_settings())
	_row(gr, "Grafikqualität", q)
	_check(gr, "Globale Beleuchtung SDFGI (nur Realistisch, kostet FPS)", Settings.sdfgi, func(b): Settings.sdfgi = b)
	var up := OptionButton.new()
	for t in ["Aus", "AMD FSR 1.0", "AMD FSR 2.2 (empfohlen, wie DLSS)"]:
		up.add_item(t)
	up.selected = Settings.upscaler
	up.item_selected.connect(func(i):
		Settings.upscaler = i
		if i == 2 and Settings.render_scale > 0.8:
			Settings.render_scale = 0.77   # FSR-2-„Qualität“
		Settings.apply()
		Settings.save_settings())
	_row(gr, "Hochskalierung", up)
	var aa := OptionButton.new()
	for t in ["Aus", "FXAA", "TAA", "MSAA 4×"]:
		aa.add_item(t)
	aa.selected = Settings.antialias
	aa.item_selected.connect(func(i): Settings.antialias = i; Settings.apply(); Settings.save_settings())
	_row(gr, "Kantenglättung (bei FSR 2.2 automatisch)", aa)
	_slider(gr, "Renderauflösung", 0.5, 1.0, 0.01, Settings.render_scale, func(x): Settings.render_scale = x)
	# --- Audio
	var au := _page(tabs, "Audio")
	_slider(au, "Gesamtlautstärke", 0.0, 1.0, 0.05, Settings.master_volume, func(x): Settings.master_volume = x)
	v.add_child(Ui.button("Zurück", _close))

func _page(tabs: TabContainer, title: String) -> VBoxContainer:
	var m := MarginContainer.new()
	m.name = title
	m.add_theme_constant_override("margin_left", 12)
	m.add_theme_constant_override("margin_right", 12)
	m.add_theme_constant_override("margin_top", 12)
	tabs.add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	m.add_child(v)
	return v

func _row(parent: Control, text: String, ctrl: Control) -> void:
	var h := HBoxContainer.new()
	var l := Ui.label(text)
	l.custom_minimum_size.x = 260
	h.add_child(l)
	ctrl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(ctrl)
	parent.add_child(h)

func _slider(parent: Control, text: String, mn: float, mx: float, step: float, val: float, cb: Callable) -> void:
	var s := HSlider.new()
	s.min_value = mn
	s.max_value = mx
	s.step = step
	s.value = val
	s.custom_minimum_size.x = 220
	var vl := Ui.label(str(snappedf(val, step)))
	s.value_changed.connect(func(x):
		vl.text = str(snappedf(x, step))
		cb.call(x)
		Settings.apply())
	var h := HBoxContainer.new()
	h.add_child(s)
	h.add_child(vl)
	_row(parent, text, h)

func _check(parent: Control, text: String, val: bool, cb: Callable) -> void:
	var c := CheckBox.new()
	c.button_pressed = val
	c.toggled.connect(func(b):
		cb.call(b)
		Settings.apply())
	_row(parent, text, c)

func _close() -> void:
	Settings.save_settings()
	Settings.apply()
	closed.emit()
	queue_free()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		_close()
