class_name MainMenu
extends Control
## Hauptmenü: Neue Welt hosten, Welt laden (Weltauswahl), Beitreten per Code, Einstellungen, Beenden.

signal host_requested(ws: WorldState)
signal join_requested(ip: String, port: int)

var _content: VBoxContainer
var _status: Label

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = Ui.theme()
	var bg := TextureRect.new()
	var grad := GradientTexture2D.new()
	var g := Gradient.new()
	g.set_color(0, Color(0.45, 0.68, 0.9))
	g.set_color(1, Color(0.95, 0.80, 0.55))
	grad.gradient = g
	grad.fill_from = Vector2(0, 0)
	grad.fill_to = Vector2(0, 1)
	bg.texture = grad
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	add_child(bg)
	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(cc)
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 18)
	cc.add_child(outer)
	var title := Ui.outlined("PYRAMID COOP", 64)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	outer.add_child(title)
	var sub := Ui.outlined("Baut gemeinsam eine Pyramide aus 23.426 Ziegeln", 22)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	outer.add_child(sub)
	var pc := PanelContainer.new()
	pc.custom_minimum_size = Vector2(560, 0)
	outer.add_child(pc)
	_content = VBoxContainer.new()
	_content.add_theme_constant_override("separation", 10)
	pc.add_child(_content)
	_status = Ui.label("", 18, Color(0.6, 0.15, 0.1))
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	outer.add_child(_status)
	var ver := Ui.outlined("Version %s · eigenständiges Koop-Spiel mit eigenen Assets" % Cfg.GAME_VERSION, 14)
	ver.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	ver.position = Vector2(12, -30)
	add_child(ver)
	show_main()

func set_status(text: String) -> void:
	_status.text = text

func _clear() -> void:
	for c in _content.get_children():
		c.queue_free()

func show_main() -> void:
	_clear()
	var name_row := HBoxContainer.new()
	name_row.add_child(Ui.label("Name:"))
	var ne := LineEdit.new()
	ne.text = Settings.player_name
	ne.max_length = 20
	ne.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ne.text_changed.connect(func(t):
		Settings.player_name = t.strip_edges() if t.strip_edges() != "" else "Spieler"
		Settings.save_settings())
	name_row.add_child(ne)
	_content.add_child(name_row)
	_content.add_child(Ui.button("Neue Welt erstellen", show_new_world, 520))
	_content.add_child(Ui.button("Welt laden", show_load, 520))
	_content.add_child(Ui.button("Spiel beitreten", show_join, 520))
	_content.add_child(Ui.button("Einstellungen", func(): add_child(SettingsMenu.new()), 520))
	_content.add_child(Ui.button("Beenden", func(): get_tree().quit(), 520))

func show_new_world() -> void:
	_clear()
	_content.add_child(Ui.label("Neue Welt", 28))
	var ne := LineEdit.new()
	ne.placeholder_text = "Name der Welt"
	ne.text = _free_name("Pyramide von %s" % Settings.player_name)
	_content.add_child(ne)
	var mode := OptionButton.new()
	mode.add_item("Klassische Pyramide (26 Ebenen · 23.426 Ziegel)")
	# 0.9.70: erst nach einer gekrönten normalen Pyramide [B vR]; alte Spielstände zählen mit
	if not Settings.grand_unlocked and SaveSystem.classic_crowned(SaveSystem.list_worlds()):
		Settings.grand_unlocked = true
		Settings.save_settings()
	if Settings.grand_unlocked:
		mode.add_item("Große Pyramide (43 Ebenen · 105.995 Ziegel)")
	else:
		mode.add_item("Große Pyramide – gesperrt: erst eine normale Pyramide krönen")
		mode.set_item_disabled(1, true)
	_content.add_child(mode)
	_content.add_child(Ui.button("Erstellen und hosten", func():
		var n := ne.text.strip_edges()
		if n == "":
			set_status("Bitte einen Namen eingeben.")
			return
		if FileAccess.file_exists(SaveSystem.path_for(n)):
			set_status("Eine Welt mit diesem Namen gibt es schon.")
			_offer_load(n)
			return
		var ws := WorldState.new(Cfg.LAYERS_CLASSIC if mode.selected == 0 else Cfg.LAYERS_GRAND)
		ws.setup_new_world(n)
		SaveSystem.save(ws)
		host_requested.emit(ws), 520))
	_content.add_child(Ui.button("Zurück", show_main, 520))

## Erster freier Weltname: „Name“, „Name (2)“, „Name (3)“ …
func _free_name(base: String) -> String:
	var n := base
	var i := 2
	while FileAccess.file_exists(SaveSystem.path_for(n)) and i < 100:
		n = "%s (%d)" % [base, i]
		i += 1
	return n

## Bei einem vergebenen Namen: Knopf, der genau diese Welt lädt und hostet.
func _offer_load(n: String) -> void:
	if _content.has_node("OfferLoad"):
		_content.get_node("OfferLoad").queue_free()
	var b := Ui.button("„%s“ laden und hosten" % n, func():
		var ws := SaveSystem.load_world(n)
		if ws == null:
			set_status("Spielstand konnte nicht geladen werden.")
			return
		host_requested.emit(ws), 520)
	b.name = "OfferLoad"
	_content.add_child(b)
	_content.move_child(b, _content.get_child_count() - 2)

func show_load() -> void:
	_clear()
	_content.add_child(Ui.label("Welt laden", 28))
	var worlds := SaveSystem.list_worlds()
	if worlds.is_empty():
		_content.add_child(Ui.label("Noch keine gespeicherten Welten."))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(520, mini(360, 60 * worlds.size() + 10))
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	_content.add_child(scroll)
	for w in worlds:
		var dt := Time.get_datetime_string_from_unix_time(int(w.modified) + int(Time.get_time_zone_from_system().bias) * 60, true)
		var wname: String = w.name
		list.add_child(Ui.button("%s   ·   %s Münzen   ·   %s" % [wname, Ui.fmt(int(w.coins)), dt], func():
			var ws := SaveSystem.load_world(wname)
			if ws == null:
				set_status("Spielstand konnte nicht geladen werden.")
				return
			host_requested.emit(ws), 500))
	_content.add_child(Ui.button("Zurück", show_main, 520))

func show_join() -> void:
	_clear()
	_content.add_child(Ui.label("Spiel beitreten", 28))
	_content.add_child(Ui.label("Beitrittscode (z. B. K7Q2M-4XH9P) oder IP:Port", 16))
	var ce := LineEdit.new()
	ce.text = Settings.last_join
	ce.placeholder_text = "Code oder IP"
	_content.add_child(ce)
	var do_join := func():
		var d := JoinCode.decode(ce.text)
		if d.is_empty():
			set_status("Ungültiger Code.")
			return
		Settings.last_join = ce.text.strip_edges()
		Settings.save_settings()
		join_requested.emit(d.ip, int(d.port))
	ce.text_submitted.connect(func(_t): do_join.call())
	_content.add_child(Ui.button("Beitreten", do_join, 520))
	_content.add_child(Ui.button("Zurück", show_main, 520))
