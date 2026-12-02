class_name SieveGame
extends Control
## Siebschalen-Minispiel „WIRBEL“ [V v5 1:48:20]:
## Die Schale schwingt hin und her. [A] drücken, wenn sie links im Takt ankommt, [D] rechts.
## Treffer waschen Ton und bringen Goldplättchen („GOOD early“, Kombo ×N), GOLDFIEBER beschleunigt alles.
## [Linksklick] Schale nehmen · [Space] zurücktreten.

var world: World
var hud: HUD
var oid := -1
var _pos := 0.5
var _dir := 1.0
var _combo := 0
var _zone_hit := {"l": false, "r": false}
var _in_zone := ""
var _fever_t := 0.0
var _charge_gain := 0
var _session := 0
var _last_charge := -1
var _bar: Control
var _title: Label
var _combo_label: Label
var _rating: Label
var _banner: Label
var _banner_sub: Label
var _wash_label: Label
var _gain_label: Label
var _pan_label: Label
var _str_label: Label
var _ton_label: Label
var _wash_bar: ProgressBar
var _xp_bar: ProgressBar

const ZONE := 0.14
const PERFECT := 0.035

class Bar extends Control:
	var game
	func _draw() -> void:
		var w := size.x
		var h := size.y
		draw_rect(Rect2(0, 0, w, h), Color(0.18, 0.13, 0.08))
		var zc := Color(0.55, 0.5, 0.38) if game._fever_t <= 0.0 else Color(0.85, 0.65, 0.2)
		draw_rect(Rect2(4, 4, w * ZONE - 4, h - 8), zc)
		draw_rect(Rect2(w * (1.0 - ZONE), 4, w * ZONE - 4, h - 8), zc)
		var x: float = w * float(game._pos)
		# Goldschale als Marker
		draw_circle(Vector2(x, h * 0.5), h * 0.34, Color(0.98, 0.80, 0.30))
		draw_arc(Vector2(x, h * 0.5), h * 0.34, 0, TAU, 24, Color(0.6, 0.42, 0.15), 2.0)

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = Ui.theme()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.set_menu(true)
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_banner = Ui.outlined("", 44)
	_banner.add_theme_color_override("font_color", Color(1.0, 0.82, 0.3))
	Ui.anchor(_banner, 0.5, 0, Vector2(-400, 120))
	_banner.custom_minimum_size = Vector2(800, 0)
	_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_banner)
	_banner_sub = Ui.outlined("", 18)
	Ui.anchor(_banner_sub, 0.5, 0, Vector2(-400, 172))
	_banner_sub.custom_minimum_size = Vector2(800, 0)
	_banner_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_banner_sub)
	_rating = Ui.outlined("", 34)
	Ui.anchor(_rating, 0.5, 1, Vector2(-300, -400))
	_rating.custom_minimum_size = Vector2(600, 0)
	_rating.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_rating)
	var pc := PanelContainer.new()
	Ui.anchor(pc, 0.5, 1, Vector2(-320, -340))
	pc.custom_minimum_size = Vector2(640, 0)
	add_child(pc)
	var v := VBoxContainer.new()
	pc.add_child(v)
	var head := HBoxContainer.new()
	v.add_child(head)
	_title = Ui.label("WIRBEL", 18, Color(0.45, 0.32, 0.18))
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(_title)
	_combo_label = Ui.label("", 24, Color(0.55, 0.4, 0.2))
	head.add_child(_combo_label)
	head.add_child(Ui.label("  [Linksklick] Schale nehmen · [Space] zurücktreten", 13, Color(0.4, 0.3, 0.2)))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	v.add_child(row)
	row.add_child(Ui.label(" A ", 24))
	_bar = Bar.new()
	_bar.game = self
	_bar.custom_minimum_size = Vector2(540, 38)
	_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(_bar)
	row.add_child(Ui.label(" D ", 24))
	var r2 := HBoxContainer.new()
	v.add_child(r2)
	_wash_label = Ui.label("", 15)
	r2.add_child(_wash_label)
	_gain_label = Ui.label("", 14, Color(0.4, 0.3, 0.2))
	_gain_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_gain_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	r2.add_child(_gain_label)
	_pan_label = Ui.label("", 20)
	r2.add_child(_pan_label)
	_wash_bar = ProgressBar.new()
	_wash_bar.custom_minimum_size = Vector2(0, 6)
	_wash_bar.show_percentage = false
	_wash_bar.max_value = 100
	v.add_child(_wash_bar)
	var r3 := HBoxContainer.new()
	v.add_child(r3)
	_str_label = Ui.label("", 14)
	_str_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r3.add_child(_str_label)
	_ton_label = Ui.label("", 14, Color(0.4, 0.3, 0.2))
	r3.add_child(_ton_label)
	_xp_bar = ProgressBar.new()
	_xp_bar.custom_minimum_size = Vector2(0, 5)
	_xp_bar.show_percentage = false
	v.add_child(_xp_bar)
	world.sieve_result.connect(_on_result)
	world.inventory_changed.connect(_refresh)
	world.coins_changed.connect(func(_c): _refresh())
	_refresh()

func _o() -> Dictionary:
	return world.state.objects.get(oid, {})

func _refresh() -> void:
	if not is_inside_tree() or _o().is_empty():
		return
	var o := _o()
	if int(o.charge) != _last_charge:
		if _last_charge >= 0 and int(o.charge) > _last_charge and int(o.ton) == int(o.charge):
			_charge_gain = 0
		_last_charge = int(o.charge)
	var p := world.state.ensure_player(world.my_name())
	_title.text = "WIRBEL   GOLDFIEBER" if _fever_t > 0.0 else "WIRBEL"
	_combo_label.text = "×%d" % _combo if _combo > 1 else ""
	_wash_label.text = "Waschen %d %%" % GoldSim.washed_pct(o)
	_wash_bar.value = GoldSim.washed_pct(o)
	_gain_label.text = "+%d diese Charge · %d diese Sitzung" % [_charge_gain, _session]
	_pan_label.text = "Schale %d / %d" % [int(o.pan), GoldSim.pan_cap(o)]
	_ton_label.text = "Ton %s kg" % PowerSim._n(int(o.ton) / 1000.0) if int(o.ton) > 0 else "Kein Ton – gieß Ton mit der Lehmschale hinein"
	var lvl := int(p.strength)
	_str_label.text = "Stärke Lv %d · %d / %d XP" % [lvl, int(p.str_xp), Cfg.xp_needed(lvl)]
	_xp_bar.max_value = Cfg.xp_needed(lvl)
	_xp_bar.value = int(p.str_xp)

func _speed() -> float:
	return (0.9 + 0.01 * mini(_combo, 50)) * (1.4 if _fever_t > 0.0 else 1.0)

func _process(delta: float) -> void:
	var o := _o()
	if o.is_empty() or world.local_player == null or world.local_player.global_position.distance_to(o.pos) > 6.0:
		close_game()
		return
	_fever_t = maxf(0.0, _fever_t - delta)
	if _fever_t <= 0.0 and _banner.text == "GOLDFIEBER!":
		_banner.text = ""
		_banner_sub.text = ""
	if int(o.ton) > 0 and int(o.pan) < GoldSim.pan_cap(o):
		_pos += _dir * _speed() * delta
		if _pos >= 1.0:
			_pos = 1.0
			_dir = -1.0
		elif _pos <= 0.0:
			_pos = 0.0
			_dir = 1.0
	var zone := "l" if _pos <= ZONE else ("r" if _pos >= 1.0 - ZONE else "")
	if zone != _in_zone:
		# Zone verlassen ohne Treffer → Kombo bricht
		if _in_zone != "" and not _zone_hit[_in_zone] and _combo > 1:
			_show_rating("MISS", "")
			_combo = 0
		if zone != "":
			_zone_hit[zone] = false
		_in_zone = zone
	_bar.queue_redraw()

func _swing(side: String) -> void:
	var o := _o()
	if int(o.ton) <= 0:
		_show_rating("Kein Ton", "")
		return
	if _in_zone != side or _zone_hit[side]:
		world.req_sieve_hit.rpc_id(1, oid, 0, _combo)
		_show_rating("MISS", "")
		_combo = 0
		Sfx.play("error")
		return
	_zone_hit[side] = true
	var dist := _pos if side == "l" else 1.0 - _pos
	var q := 3 if dist <= PERFECT else 2
	var moving_in := (_dir < 0.0) if side == "l" else (_dir > 0.0)
	_combo += 1
	world.req_sieve_hit.rpc_id(1, oid, q, _combo)
	_show_rating(GoldSim.QUALITY_TEXT[q], "" if q == 3 else ("early" if moving_in else "late"))
	Sfx.play("pour", 0.02)
	_refresh()

func _show_rating(text: String, sub: String) -> void:
	_rating.text = text + ("  " + sub if sub != "" else "")
	_rating.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(0.4)
	tw.tween_property(_rating, "modulate:a", 0.0, 0.3)

func _on_result(r_oid: int, res: Dictionary) -> void:
	if r_oid != oid:
		return
	_charge_gain += int(res.flakes)
	_session += int(res.flakes)
	if res.fever:
		_fever_t = Cfg.SIEB_FEVER_TIME
		_banner.text = "GOLDFIEBER!"
		_banner_sub.text = "Die Strömung reißt das Gold schneller mit – halt den Takt!"
		Sfx.play("buy")
	if res.nugget:
		Sfx.play("coin")
	_refresh()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("move_left"):
		get_viewport().set_input_as_handled()
		_swing("l")
	elif event.is_action_pressed("move_right"):
		get_viewport().set_input_as_handled()
		_swing("r")
	elif event.is_action_pressed("primary"):
		get_viewport().set_input_as_handled()
		world.req_gold_take.rpc_id(1, oid)
	elif event.is_action_pressed("lock") or event.is_action_pressed("jump") or event.is_action_pressed("pause") or event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		close_game()

func close_game() -> void:
	if is_queued_for_deletion():
		return
	world.req_sieve_leave.rpc_id(1, oid)
	hud.set_menu(false)
	queue_free()
