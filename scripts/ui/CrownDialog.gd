class_name CrownDialog
extends Control
## „Name your pyramid“ [V v2 73:25]: „Everyone will see it. Forever. Choose wisely.“, Namensfeld, ROLL,
## „Not yet“ / „CROWN IT!“. Krönen geht nur, wenn alle auf dem Gipfel stehen (Anzeige „ZUM GIPFEL n / N“).

var world: World
var hud: HUD
var _name: LineEdit
var _status: Label
var _crown: Button
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = Ui.theme()
	hud.set_menu(true)
	_rng.randomize()
	var cc := Ui.overlay(self)
	var pc := PanelContainer.new()
	pc.custom_minimum_size = Vector2(640, 0)
	cc.add_child(pc)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	pc.add_child(v)
	var t := Ui.label("Benenne eure Pyramide", 34)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var s := Ui.label("Alle werden den Namen sehen. Für immer. Wähl weise.", 16, Color(0.45, 0.35, 0.25))
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(s)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	v.add_child(row)
	_name = LineEdit.new()
	_name.max_length = 40
	_name.custom_minimum_size = Vector2(470, 48)
	_name.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name.add_theme_font_size_override("font_size", 22)
	_name.text = Prestige.roll_name(_rng, world.my_name())
	_name.select_all_on_focus = true
	row.add_child(_name)
	row.add_child(Ui.button("WÜRFELN", func(): _name.text = Prestige.roll_name(_rng, world.my_name()), 130))
	_status = Ui.label("", 15, Color(0.45, 0.35, 0.25))
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_status)
	var bh := HBoxContainer.new()
	bh.alignment = BoxContainer.ALIGNMENT_CENTER
	bh.add_theme_constant_override("separation", 16)
	v.add_child(bh)
	bh.add_child(Ui.button("Noch nicht", close_menu, 200))
	_crown = Ui.button("KRÖNEN!", _do_crown, 260)
	bh.add_child(_crown)
	world.summit_changed.connect(_refresh)
	world.inventory_changed.connect(_refresh)
	_refresh()
	_name.grab_focus()

func _refresh() -> void:
	if not is_inside_tree():
		return
	var up := world.summit.size()
	var total := maxi(1, world.summit_total)
	var stack: Array = world.state.ensure_player(world.my_name()).get("stack", [])
	if stack.is_empty():
		_status.text = "Nimm einen Ziegel in die Hände – er wird zum Schlussstein. Ein goldener zählt fürs Prestige."
	elif up < total:
		_status.text = "Auf dem Gipfel: %d / %d · alle müssen oben stehen" % [up, total]
	else:
		_status.text = "Alle sind oben (%d / %d). Dein %s wird zum Schlussstein." % [up, total, Cfg.MAT_NAMES[int(stack[-1])]]
	_crown.disabled = stack.is_empty() or up < total

func _do_crown() -> void:
	world.req_crown.rpc_id(1, _name.text)
	close_menu()

func close_menu() -> void:
	hud.set_menu(false)
	queue_free()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		close_menu()
