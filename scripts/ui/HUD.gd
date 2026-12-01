class_name HUD
extends CanvasLayer
## Spieler-HUD: Baufortschritt (oben Mitte), Münzen (oben rechts), Spielerliste (oben links),
## Fadenkreuz + Interaktionshinweis, Werkzeugleiste, Meldungen und Chat.

var world: World
var menus_open := 0

var _layer_label: Label
var _progress: ProgressBar
var _count_label: Label
var _coins_label: Label
var _players_box: VBoxContainer
var _prompt: Label
var _slots: Array[PanelContainer] = []
var _inv_label: Label
var _toasts: VBoxContainer
var _chat_log: VBoxContainer
var _chat_edit: LineEdit
var _loading: Control
var _root: Control

func _ready() -> void:
	layer = 5
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.theme = Ui.theme()
	add_child(_root)
	_build_top()
	_build_center()
	_build_bottom()
	_build_chat()
	_loading = Ui.overlay(_root).get_parent()
	var lp := Ui.panel(_loading.get_child(1), "")
	lp.add_child(Ui.label("Welt wird geladen …", 28))
	world.coins_changed.connect(_on_coins)
	world.pyramid_changed.connect(_on_pyramid)
	world.inventory_changed.connect(_on_inventory)
	world.chat_received.connect(_on_chat)
	world.notify.connect(toast)
	world.roster_changed.connect(_on_roster)
	world.synced_changed.connect(func():
		_loading.visible = not world.synced
		_on_pyramid(); _on_coins(world.state.coins); _on_inventory())
	_loading.visible = not world.synced

func _build_top() -> void:
	# Fortschritt
	var top := PanelContainer.new()
	top.set_anchors_preset(Control.PRESET_CENTER_TOP)
	top.position = Vector2(-260, 12)
	top.custom_minimum_size = Vector2(520, 0)
	_root.add_child(top)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	top.add_child(v)
	_layer_label = Ui.label("Ebene 1", 20)
	_layer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_layer_label)
	_progress = ProgressBar.new()
	_progress.custom_minimum_size = Vector2(480, 16)
	_progress.show_percentage = false
	v.add_child(_progress)
	_count_label = Ui.label("0 / 23.426 Ziegel", 16)
	_count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_count_label)
	# Münzen
	var coin := PanelContainer.new()
	coin.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	coin.position = Vector2(-220, 12)
	coin.custom_minimum_size = Vector2(200, 0)
	_root.add_child(coin)
	var h := HBoxContainer.new()
	coin.add_child(h)
	var dot := Label.new()
	dot.text = "●"
	dot.add_theme_color_override("font_color", Ui.GOLD.darkened(0.1))
	dot.add_theme_font_size_override("font_size", 26)
	h.add_child(dot)
	_coins_label = Ui.label("0", 26)
	h.add_child(_coins_label)
	# Spielerliste
	_players_box = VBoxContainer.new()
	_players_box.position = Vector2(14, 14)
	_root.add_child(_players_box)

func _build_center() -> void:
	var cross := Label.new()
	cross.text = "·"
	cross.add_theme_font_size_override("font_size", 40)
	cross.add_theme_color_override("font_color", Color.WHITE)
	cross.add_theme_color_override("font_outline_color", Color.BLACK)
	cross.add_theme_constant_override("outline_size", 4)
	cross.set_anchors_preset(Control.PRESET_CENTER)
	cross.position = Vector2(-6, -30)
	_root.add_child(cross)
	_prompt = Ui.outlined("", 22)
	_prompt.set_anchors_preset(Control.PRESET_CENTER)
	_prompt.position = Vector2(-400, 40)
	_prompt.custom_minimum_size = Vector2(800, 0)
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_root.add_child(_prompt)
	_toasts = VBoxContainer.new()
	_toasts.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_toasts.position = Vector2(-300, 120)
	_toasts.custom_minimum_size = Vector2(600, 0)
	_root.add_child(_toasts)

func _build_bottom() -> void:
	var bar := HBoxContainer.new()
	bar.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	bar.position = Vector2(-200, -110)
	bar.add_theme_constant_override("separation", 8)
	_root.add_child(bar)
	for t in [["1", "Hände"], ["2", "Lehmschale"], ["3", "Hammer"]]:
		var pc := PanelContainer.new()
		pc.custom_minimum_size = Vector2(124, 64)
		var vb := VBoxContainer.new()
		vb.add_child(Ui.label(t[0], 14))
		vb.add_child(Ui.label(t[1], 18))
		pc.add_child(vb)
		bar.add_child(pc)
		_slots.append(pc)
	_inv_label = Ui.outlined("", 20)
	_inv_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_inv_label.position = Vector2(-300, -150)
	_inv_label.custom_minimum_size = Vector2(600, 0)
	_inv_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_root.add_child(_inv_label)

func _build_chat() -> void:
	_chat_log = VBoxContainer.new()
	_chat_log.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_chat_log.position = Vector2(14, -300)
	_chat_log.custom_minimum_size = Vector2(520, 0)
	_root.add_child(_chat_log)
	_chat_edit = LineEdit.new()
	_chat_edit.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_chat_edit.position = Vector2(14, -60)
	_chat_edit.custom_minimum_size = Vector2(520, 40)
	_chat_edit.placeholder_text = "Nachricht an alle (Enter senden, Esc abbrechen)"
	_chat_edit.max_length = 200
	_chat_edit.visible = false
	_chat_edit.text_submitted.connect(_send_chat)
	_root.add_child(_chat_edit)

func _process(_d: float) -> void:
	if world == null or world.local_player == null or not world.synced:
		return
	var lp: Player = world.local_player
	_prompt.text = lp.interaction.prompt if lp.interaction and menus_open == 0 else ""
	for i in _slots.size():
		_slots[i].modulate = Color(1.15, 1.05, 0.8) if lp.tool == i + 1 else Color(1, 1, 1, 0.7)

func _on_coins(c: int) -> void:
	_coins_label.text = Ui.fmt(c)

func _on_pyramid() -> void:
	if world.state == null:
		return
	var st := world.state
	var cl := st.current_layer()
	_layer_label.text = "Pyramide vollendet!" if cl >= st.layout.layers else "Ebene %d von %d" % [cl + 1, st.layout.layers]
	_progress.max_value = st.layout.total
	_progress.value = st.placed_count
	_count_label.text = "%s / %s Ziegel" % [Ui.fmt(st.placed_count), Ui.fmt(st.layout.total)]

func _on_inventory() -> void:
	if world.state == null:
		return
	var inv := world.state.ensure_player(world.my_name())
	var n := (inv.stack as Array).size()
	_inv_label.text = "Lehm: %d / %d g     Ziegel: %d / %d" % [int(inv.bowl), Cfg.BOWL_CAP_G, n, world.state.stack_cap(world.my_name())]

func _on_roster() -> void:
	for c in _players_box.get_children():
		c.queue_free()
	for id in world.roster:
		var r: Dictionary = world.roster[id]
		var l := Ui.outlined(("★ " if int(id) == 1 else "• ") + str(r.name), 18)
		l.add_theme_color_override("font_color", World.PLAYER_COLORS[int(r.color) % World.PLAYER_COLORS.size()].lightened(0.3))
		_players_box.add_child(l)

func toast(text: String) -> void:
	var l := Ui.outlined(text, 22)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.custom_minimum_size = Vector2(600, 0)
	_toasts.add_child(l)
	if _toasts.get_child_count() > 4:
		_toasts.get_child(0).queue_free()
	var tw := create_tween()
	tw.tween_interval(2.5)
	tw.tween_property(l, "modulate:a", 0.0, 0.8)
	tw.tween_callback(l.queue_free)

func _on_chat(sender: String, text: String, color: Color) -> void:
	var l := RichTextLabel.new()
	l.bbcode_enabled = true
	l.fit_content = true
	l.custom_minimum_size = Vector2(520, 0)
	l.add_theme_color_override("default_color", Color.WHITE)
	l.add_theme_constant_override("outline_size", 4)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	var safe := text.replace("[", "[lb]")
	if sender == "":
		l.text = "[i][color=#%s]%s[/color][/i]" % [color.to_html(false), safe]
	else:
		l.text = "[b][color=#%s]%s:[/color][/b] %s" % [color.lightened(0.3).to_html(false), sender.replace("[", "[lb]"), safe]
	_chat_log.add_child(l)
	if _chat_log.get_child_count() > 8:
		_chat_log.get_child(0).queue_free()
	var tw := create_tween()
	tw.tween_interval(12.0)
	tw.tween_property(l, "modulate:a", 0.25, 2.0)

func open_chat() -> void:
	_chat_edit.visible = true
	_chat_edit.grab_focus()
	set_menu(true)

func _send_chat(t: String) -> void:
	if t.strip_edges() != "":
		world.req_chat.rpc_id(1, t)
	close_chat()

func close_chat() -> void:
	if not _chat_edit.visible:
		return
	_chat_edit.text = ""
	_chat_edit.visible = false
	_chat_edit.release_focus()
	set_menu(false)

func chat_open() -> bool:
	return _chat_edit.visible

## Zählt offene Menüs; solange eines offen ist, ist die Maus frei und die Figur blockiert.
func set_menu(open: bool) -> void:
	menus_open = maxi(0, menus_open + (1 if open else -1))
	var blocked := menus_open > 0
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if blocked else Input.MOUSE_MODE_CAPTURED
	if world.local_player:
		world.local_player.input_blocked = blocked

func _unhandled_input(event: InputEvent) -> void:
	if chat_open():
		if event.is_action_pressed("pause"):
			get_viewport().set_input_as_handled()
			close_chat()
		return
	if menus_open == 0 and event.is_action_pressed("chat"):
		get_viewport().set_input_as_handled()
		open_chat()
