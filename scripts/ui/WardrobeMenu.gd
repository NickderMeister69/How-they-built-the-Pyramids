class_name WardrobeMenu
extends Control
## Garderobe [V „Probier deine Schuhe und Handschuhe an einem Bronzespiegel an.“]:
## Handschuh- und Schuhfarbe wählen; alle Spieler sehen die Auswahl.

var world: World
var hud: HUD
var oid := -1
var _g := 0
var _s := 0
var _rows: VBoxContainer

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = Ui.theme()
	hud.set_menu(true)
	var lk: Dictionary = world.state.ensure_player(world.my_name()).get("look", {})
	_g = int(lk.get("g", 0))
	_s = int(lk.get("s", 0))
	var cc := Ui.overlay(self)
	var v := Ui.panel(cc, "GARDEROBE")
	v.custom_minimum_size = Vector2(640, 0)
	var sub := Ui.label("Probier deine Schuhe und Handschuhe an einem Bronzespiegel an.", 15, Color(0.45, 0.35, 0.25))
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(sub)
	_rows = VBoxContainer.new()
	_rows.add_theme_constant_override("separation", 10)
	v.add_child(_rows)
	var bh := HBoxContainer.new()
	bh.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(bh)
	bh.add_child(Ui.button("Fertig", close_menu, 220))
	_refresh()

func _refresh() -> void:
	for c in _rows.get_children():
		c.queue_free()
	_rows.add_child(_row("Handschuhe", Cfg.GLOVE_COLORS, _g, func(i): _g = i))
	_rows.add_child(_row("Schuhe", Cfg.SHOE_COLORS, _s, func(i): _s = i))

func _row(title: String, colors: Array, sel: int, set_fn: Callable) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.add_child(Ui.label(title, 18))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	box.add_child(h)
	for i in colors.size():
		var b := Button.new()
		b.text = ("✓ " if i == sel else "") + str(colors[i][0])
		b.custom_minimum_size = Vector2(96, 44)
		var col: Color = colors[i][1]
		if col.a > 0.0:
			var sb := StyleBoxFlat.new()
			sb.bg_color = col
			sb.set_corner_radius_all(6)
			sb.border_color = Color(1, 0.9, 0.5) if i == sel else Color(0, 0, 0, 0.3)
			sb.set_border_width_all(3 if i == sel else 1)
			b.add_theme_stylebox_override("normal", sb)
			b.add_theme_stylebox_override("hover", sb)
			b.add_theme_color_override("font_color", Color.WHITE if col.get_luminance() < 0.55 else Color(0.15, 0.1, 0.05))
		b.pressed.connect(func():
			set_fn.call(i)
			world.req_look.rpc_id(1, _g, _s)
			Sfx.play("click")
			_refresh())
		h.add_child(b)
	return box

func close_menu() -> void:
	hud.set_menu(false)
	queue_free()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		close_menu()
