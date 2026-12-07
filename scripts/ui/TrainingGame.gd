class_name TrainingGame
extends Control
## Kombo-Training an Hantelbank/Laufband [V]:
## Eine Nadel läuft über den Balken. [LMB] wenn sie im Gold ist → XP × Kombo; daneben → "COMBO BROKEN".
## [Space] einrasten = Training beenden.

var world: World
var hud: HUD
var oid := -1
var _stat := "strength"
var _needle := 0.0
var _dir := 1.0
var _speed := 0.9
var _gold_from := 0.4
var _gold_w := 0.14
var _combo := 1
var _bar: Control
var _combo_label: Label
var _info: Label
var _gain: Label
var _xp_bar: ProgressBar
var _msg: Label

class Bar extends Control:
	var game
	func _draw() -> void:
		var w := size.x
		var h := size.y
		draw_rect(Rect2(0, 0, w, h), Color(0.18, 0.13, 0.08))
		draw_rect(Rect2(w * game._gold_from, 0, w * game._gold_w, h), Color(0.98, 0.78, 0.25))
		draw_rect(Rect2(w * (game._gold_from - 0.05), 0, w * 0.05, h), Color(0.6, 0.45, 0.25))
		draw_rect(Rect2(w * (game._gold_from + game._gold_w), 0, w * 0.05, h), Color(0.6, 0.45, 0.25))
		var x: float = w * float(game._needle)
		draw_rect(Rect2(x - 2, -8, 4, h + 16), Color.WHITE)
		draw_circle(Vector2(x, -8), 6, Color(0.95, 0.8, 0.35))

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = Ui.theme()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.set_menu(true)
	_stat = "strength" if world.state.objects[oid].type == "hantelbank" else "speed"
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_msg = Ui.outlined("", 40)
	_msg.add_theme_color_override("font_color", Color(1.0, 0.35, 0.25))
	Ui.anchor(_msg, 0.5, 1, Vector2(-300, -300))
	_msg.custom_minimum_size = Vector2(600, 0)
	_msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_msg)
	var pc := PanelContainer.new()
	Ui.anchor(pc, 0.5, 1, Vector2(-310, -250))
	pc.custom_minimum_size = Vector2(620, 0)
	add_child(pc)
	var v := VBoxContainer.new()
	pc.add_child(v)
	var head := HBoxContainer.new()
	v.add_child(head)
	var k := Ui.label("KOMBO", 26, Color(0.75, 0.6, 0.4))
	k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(k)
	_combo_label = Ui.label("×1 XP", 22)
	head.add_child(_combo_label)
	_bar = Bar.new()
	_bar.game = self
	_bar.custom_minimum_size = Vector2(580, 34)
	v.add_child(_bar)
	var hint := Ui.label("[Linksklick], sobald die Nadel im goldenen Feld steht · [Leertaste] festhalten", 14, Color(0.4, 0.3, 0.2))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(hint)
	var foot := HBoxContainer.new()
	v.add_child(foot)
	_info = Ui.label("", 15)
	_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot.add_child(_info)
	_gain = Ui.label("", 18, Color(0.95, 0.7, 0.2))
	foot.add_child(_gain)
	_xp_bar = ProgressBar.new()
	_xp_bar.custom_minimum_size = Vector2(580, 6)
	_xp_bar.show_percentage = false
	v.add_child(_xp_bar)
	world.req_station.rpc_id(1, oid)
	world.xp_gained.connect(_on_xp)
	world.inventory_changed.connect(_refresh)
	_new_gold()
	_refresh()

func _refresh() -> void:
	if not is_inside_tree():
		return
	var p := world.state.ensure_player(world.my_name())
	var lvl := int(p[_stat])
	var xp := int(p["str_xp" if _stat == "strength" else "spd_xp"])
	_info.text = "%s Lv %d · %d / %d XP" % ["Stärke" if _stat == "strength" else "Tempo", lvl, xp, Cfg.xp_needed(lvl, _stat)]
	_xp_bar.max_value = Cfg.xp_needed(lvl, _stat)
	_xp_bar.value = xp
	_combo_label.text = "×%d XP" % _combo

func _new_gold() -> void:
	_gold_w = clampf(0.16 - 0.008 * _combo, 0.07, 0.16)
	_gold_from = randf_range(0.1, 0.9 - _gold_w)
	_speed = 0.8 + 0.07 * _combo

func _process(delta: float) -> void:
	_needle += _dir * _speed * delta
	if _needle >= 1.0:
		_needle = 1.0
		_dir = -1.0
	elif _needle <= 0.0:
		_needle = 0.0
		_dir = 1.0
	_bar.queue_redraw()
	if not world.state.objects.has(oid) or world.local_player.global_position.distance_to(world.state.objects[oid].pos) > 8.0:
		close_game()

func _on_xp(stat: String, amount: int, up: bool) -> void:
	if stat != _stat:
		return
	_gain.text = "+%d XP" % amount
	if up:
		_msg.add_theme_color_override("font_color", Color(1.0, 0.8, 0.3))
		_flash("STUFE ERREICHT!")

func _flash(text: String) -> void:
	_msg.text = text
	_msg.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(0.8)
	tw.tween_property(_msg, "modulate:a", 0.0, 0.4)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("primary"):
		get_viewport().set_input_as_handled()
		if _needle >= _gold_from and _needle <= _gold_from + _gold_w:
			world.req_train_hit.rpc_id(1, oid, _combo)
			Sfx.play("coin", 0.02)
			_combo = mini(_combo + 1, 10)
		else:
			if _combo > 1:
				_msg.add_theme_color_override("font_color", Color(1.0, 0.35, 0.25))
				_flash("COMBO BROKEN")
			Sfx.play("error")
			_combo = 1
		_new_gold()
		_refresh()
	elif event.is_action_pressed("lock") or event.is_action_pressed("pause") or event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		close_game()

func close_game() -> void:
	if is_queued_for_deletion():
		return
	world.req_station.rpc_id(1, -1)
	hud.set_menu(false)
	queue_free()
