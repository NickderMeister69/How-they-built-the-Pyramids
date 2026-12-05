class_name Ui
## UI-Hilfen und Theme im Stil des Originals: sandfarbene Tafeln, dunkelbraune Schrift, Goldakzente.

const SAND := Color(0.93, 0.84, 0.66, 0.95)
const SAND_DARK := Color(0.78, 0.64, 0.42, 0.95)
const INK := Color(0.24, 0.15, 0.08)
const GOLD := Color(0.98, 0.76, 0.25)
const ACCENT := Color(0.85, 0.48, 0.18)

static var _theme: Theme

static func theme() -> Theme:
	if _theme:
		return _theme
	var t := Theme.new()
	t.default_font = font()
	t.default_font_size = 20
	var panel := _box(SAND, 10, SAND_DARK)
	t.set_stylebox("panel", "PanelContainer", panel)
	t.set_stylebox("panel", "Panel", panel)
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		var c := SAND_DARK
		match state:
			"hover": c = ACCENT.lightened(0.2)
			"pressed": c = ACCENT
			"disabled": c = Color(0.6, 0.55, 0.48, 0.8)
			"focus": c = SAND_DARK.lightened(0.1)
		t.set_stylebox(state, "Button", _box(c, 8, INK.lightened(0.3), 2))
	t.set_font("font", "Button", font(700, true))
	t.set_color("font_color", "Button", INK)
	t.set_color("font_hover_color", "Button", Color.WHITE)
	t.set_color("font_pressed_color", "Button", Color.WHITE)
	t.set_color("font_disabled_color", "Button", Color(0.35, 0.3, 0.25))
	t.set_color("font_color", "Label", INK)
	t.set_color("font_color", "CheckBox", INK)
	t.set_color("font_hover_color", "CheckBox", INK)
	t.set_color("font_pressed_color", "CheckBox", INK)
	t.set_stylebox("normal", "LineEdit", _box(Color(1, 0.97, 0.9), 6, SAND_DARK, 2))
	t.set_stylebox("focus", "LineEdit", _box(Color(1, 0.97, 0.9), 6, ACCENT, 2))
	t.set_color("font_color", "LineEdit", INK)
	t.set_stylebox("background", "ProgressBar", _box(Color(0.35, 0.25, 0.15, 0.8), 6))
	t.set_stylebox("fill", "ProgressBar", _box(GOLD, 6))
	t.set_stylebox("tab_selected", "TabBar", _box(ACCENT, 6))
	t.set_stylebox("tab_unselected", "TabBar", _box(SAND_DARK, 6))
	t.set_stylebox("tab_hovered", "TabBar", _box(ACCENT.lightened(0.2), 6))
	t.set_color("font_selected_color", "TabBar", Color.WHITE)
	t.set_color("font_unselected_color", "TabBar", INK)
	t.set_color("font_hovered_color", "TabBar", Color.WHITE)
	_theme = t
	return t

## Serifenschrift aus Windows (keine Schriftdatei im Projekt); fehlt sie, nimmt Godot die nächste der Liste bzw. die Standardschrift.
static var _fonts := {}

## Fließtext: klare Bildschirmschrift (Segoe UI); Überschriften (serif=true): Palatino für den Stil.
static func font(weight := 400, serif := false) -> SystemFont:
	var key := "%d%s" % [weight, serif]
	if _fonts.has(key):
		return _fonts[key]
	var f := SystemFont.new()
	if serif:
		f.font_names = PackedStringArray(["Palatino Linotype", "Book Antiqua", "Constantia", "Georgia", "serif"])
	else:
		f.font_names = PackedStringArray(["Segoe UI", "Tahoma", "Arial", "sans-serif"])
	f.font_weight = weight
	f.hinting = TextServer.HINTING_LIGHT
	f.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED   # Buchstaben auf ganze Pixel = schärfer
	_fonts[key] = f
	return f

const MIN_SIZE := 14          # kleiner ist kaum lesbar
const BOLD_FROM := 22         # Überschriften fett, Fließtext normal

static func _box(c: Color, radius := 8, border := Color.TRANSPARENT, bw := 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.set_corner_radius_all(radius)
	s.content_margin_left = 12
	s.content_margin_right = 12
	s.content_margin_top = 8
	s.content_margin_bottom = 8
	if bw > 0:
		s.border_color = border
		s.set_border_width_all(bw)
	return s

static func label(text: String, size := 20, color := INK) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", maxi(size, MIN_SIZE))
	if size >= BOLD_FROM:
		l.add_theme_font_override("font", font(700, true))
	l.add_theme_color_override("font_color", color)
	return l

static func outlined(text: String, size := 22) -> Label:
	var l := label(text, size, Color.WHITE)
	l.add_theme_font_override("font", font(600, size >= BOLD_FROM))   # dünne Striche verschwinden vor hellem Himmel
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("outline_size", 6 if size >= 20 else 4)
	return l

static func button(text: String, cb: Callable, min_w := 260) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(min_w, 44)
	b.pressed.connect(func():
		Sfx.play("click")
		cb.call())
	return b

static func panel(parent: Control, title := "") -> VBoxContainer:
	var pc := PanelContainer.new()
	parent.add_child(pc)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	pc.add_child(v)
	if title != "":
		v.add_child(label(title, 30))
	return v

## Vollbild-Overlay mit zentriertem Inhalt.
## Verankert ein Control an einem Punkt des Elternelements (0..1) mit festem Pixel-Versatz.
static func anchor(c: Control, ax: float, ay: float, off: Vector2) -> void:
	c.anchor_left = ax
	c.anchor_right = ax
	c.anchor_top = ay
	c.anchor_bottom = ay
	c.offset_left = off.x
	c.offset_top = off.y
	c.offset_right = off.x
	c.offset_bottom = off.y

static func dark_box(alpha := 0.82) -> StyleBoxFlat:
	var s := _box(Color(0.12, 0.09, 0.06, alpha), 4, Color(0.55, 0.42, 0.22, 0.9), 1)
	s.content_margin_left = 10
	s.content_margin_right = 10
	s.content_margin_top = 6
	s.content_margin_bottom = 6
	return s

## Tastensymbol wie im Original: Taste im Kästchen, Maustasten als Maus mit markierter Taste,
## Zusatz „GEDRÜCKT HALTEN“ klein daneben.
static func key_badge(key: String) -> Control:
	var hold := key.contains("GEDRÜCKT HALTEN")
	var k := Settings.remap_key(key.replace("GEDRÜCKT HALTEN", "").strip_edges())
	var box := HBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	var mouse := {"Linksklick": 1, "Linke Maustaste": 1, "Rechtsklick": 2, "Rechte Maustaste": 2, "Mausrad": 3}
	if mouse.has(k):
		var mi := MouseIcon.new()
		mi.button = mouse[k]
		box.add_child(mi)
	else:
		var pc := PanelContainer.new()
		var sb := _box(Color(0.92, 0.86, 0.72), 3, Color(0.4, 0.3, 0.2), 1)
		sb.content_margin_left = 5
		sb.content_margin_right = 5
		sb.content_margin_top = 0
		sb.content_margin_bottom = 0
		pc.add_theme_stylebox_override("panel", sb)
		pc.add_child(label(k, 13, INK))
		box.add_child(pc)
	if hold:
		var l := label("GEDRÜCKT HALTEN", 10, Color(0.85, 0.80, 0.70))
		l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		box.add_child(l)
	return box

## Kleine Maus: 1 linke Taste, 2 rechte Taste, 3 Mausrad markiert.
class MouseIcon extends Control:
	var button := 1
	func _init() -> void:
		custom_minimum_size = Vector2(16, 22)
	func _draw() -> void:
		var w := 14.0
		var h := 20.0
		var o := Vector2(1, 1)
		var body := Color(0.92, 0.86, 0.72)
		var line := Color(0.35, 0.26, 0.18)
		var hi := Color(0.96, 0.72, 0.25)
		draw_rect(Rect2(o + Vector2(0, h * 0.35), Vector2(w, h * 0.65)), body)
		draw_circle(o + Vector2(w * 0.5, h * 0.35), w * 0.5, body)
		if button == 1:
			draw_rect(Rect2(o + Vector2(0.5, h * 0.12), Vector2(w * 0.5 - 1, h * 0.3)), hi)
		elif button == 2:
			draw_rect(Rect2(o + Vector2(w * 0.5 + 0.5, h * 0.12), Vector2(w * 0.5 - 1, h * 0.3)), hi)
		draw_arc(o + Vector2(w * 0.5, h * 0.35), w * 0.5, PI, TAU, 16, line, 1.2)
		draw_line(o + Vector2(0, h * 0.35), o + Vector2(0, h), line, 1.2)
		draw_line(o + Vector2(w, h * 0.35), o + Vector2(w, h), line, 1.2)
		draw_line(o + Vector2(0, h), o + Vector2(w, h), line, 1.2)
		draw_line(o + Vector2(0, h * 0.45), o + Vector2(w, h * 0.45), line, 1.0)
		draw_line(o + Vector2(w * 0.5, h * 0.05), o + Vector2(w * 0.5, h * 0.45), line, 1.0)
		if button == 3:
			draw_rect(Rect2(o + Vector2(w * 0.5 - 2, h * 0.12), Vector2(4, h * 0.22)), hi)

static func overlay(parent: Node, dim := true) -> CenterContainer:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.theme = theme()
	parent.add_child(root)
	if dim:
		var bg := ColorRect.new()
		bg.color = Color(0, 0, 0, 0.45)
		bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		root.add_child(bg)
	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(cc)
	return cc

static func fmt(n: int) -> String:
	var s := str(absi(n))
	var out := ""
	while s.length() > 3:
		out = "," + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return ("-" if n < 0 else "") + s + out
