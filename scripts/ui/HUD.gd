class_name HUD
extends CanvasLayer
## HUD nach dem Original [V] (docs/REFERENZ_VIDEOS.md, Abschnitt HUD).

var world: World
var menus_open := 0

var _root: Control
var _total_label: Label
var _total_bar: ProgressBar
var _layer_label: Label
var _layer_bar: ProgressBar
var _warn: Label
var _block_warn: Label
var _block_t := 0.0
var _coins_label: Label
var _shade_label: Label
var _feed: VBoxContainer
var _blessings: VBoxContainer
var _tut: PanelContainer
var _tut_rows: Array[Label] = []
var _tut_count: Label
var _tut_bar: ProgressBar
var _tut_how: Label
var _tut_how_box: PanelContainer
var _tut_restored := false
var _item_panel: PanelContainer
var _item_tag: Label
var _item_title: Label
var _item_hint: Label
var _item_count: Label
var _slots: Array[PanelContainer] = []
var _bowl_slot_label: Label
var _tip: PanelContainer
var _tip_box: VBoxContainer
var _big: Label
var _banner: VBoxContainer
var _banner_title: Label
var _banner_sub: Label
var _banner_tw: Tween
var _summit_panel: PanelContainer
var _summit_label: Label
var _summit_names: Label
var _pack_panel: PanelContainer
var _pack_count: Label
var _pack_bar: ProgressBar
var _pack_t := 0.0
var _order_panel: PanelContainer
var _order_box: VBoxContainer
var _order_title: Label
var _order_time: Label
var _order_who: Label
var _order_paid: Label
var _order_rows := []    # [[Schlüssel, Label, ProgressBar, Menge], …] je verlangter Ware
var _order_key := ""
var _done_t := 0.0       # Sekunden, die „GELIEFERT!“ noch steht
var _heat_vignette: ColorRect
var _fade: ColorRect
var _players_box: VBoxContainer
var _chat_log: VBoxContainer
var _chat_edit: LineEdit
var console: ConsoleView   # 0.9.9
var _loading: Control
var _tip_key := ""
var _overview: OverviewPanel

## Erste Schritte: Titel und Anleitung je Schritt. {aktion} wird durch die aktuelle Taste ersetzt.
const TUT_STEPS := [
	["Lehm holen", "Nimm die Lehmschale [{tool_bowl}] und halte [{primary}] am Lehmhaufen am Nilufer, bis die Schale voll ist."],
	["Form füllen", "Geh zum Formgestell und gieß den Lehm mit [{primary}] in eine leere Form."],
	["Schneller trocknen", "Nimm die leeren Hände [{tool_hands}] und puste mit [{secondary}] auf die nasse Form. Sie trocknet dann schneller."],
	["Ziegel herausnehmen", "Ist die Form hell und fertig, nimm den Ziegel mit leeren Händen und [{primary}] heraus."],
	["Ziegel verbauen", "Geh zur großen Pyramide in der Mitte. Zeig auf ein freies Feld (die Vorschau zeigt, wo der Ziegel landet) und setz ihn mit [{primary}]. Jeder Ziegel bringt Münzen."],
	["Stärker werden", "Im Fitnessstudio neben dem Lager: an Hantelbank oder Laufband [{interact}] drücken und trainieren. Mehr Stärke = mehr Ziegel auf einmal tragen."],
]

static func _tut_text(t: String) -> String:
	for a in Settings.DEFAULT_KEYS:
		t = t.replace("{%s}" % a, Settings.key_name(a))
	return t

# --- kleine Zeichen-Symbole (eigene Vektorgrafik) ---------------------------------
class Icon extends Control:
	var kind := "coin"
	func _draw() -> void:
		var c := size * 0.5
		match kind:
			"coin":
				for i in 3:
					var y := c.y + 8 - i * 7
					draw_circle(Vector2(c.x, y + 2), 13, Color(0.55, 0.38, 0.1))
					draw_circle(Vector2(c.x, y), 13, Color(0.98, 0.78, 0.28))
					draw_arc(Vector2(c.x, y), 9, 0, TAU, 20, Color(0.8, 0.55, 0.15), 2)
			"hand":
				draw_circle(c + Vector2(0, 5), 11, Color(0.82, 0.58, 0.38))
				for i in 4:
					draw_rect(Rect2(c.x - 10 + i * 5.5, c.y - 14, 4.5, 14), Color(0.82, 0.58, 0.38))
				draw_rect(Rect2(c.x + 9, c.y - 2, 9, 4), Color(0.82, 0.58, 0.38))
			"bowl":
				draw_colored_polygon(PackedVector2Array([c + Vector2(-17, -3), c + Vector2(17, -3), c + Vector2(10, 9), c + Vector2(-10, 9)]), Color(0.72, 0.38, 0.2))
				draw_line(c + Vector2(-18, -3), c + Vector2(18, -3), Color(0.5, 0.25, 0.12), 3)
			"hammer":
				draw_line(c + Vector2(-10, 14), c + Vector2(6, -6), Color(0.55, 0.38, 0.22), 4)
				draw_colored_polygon(PackedVector2Array([c + Vector2(-2, -14), c + Vector2(14, 2), c + Vector2(19, -3), c + Vector2(3, -19)]), Color(0.45, 0.3, 0.18))
			"whip":
				draw_line(c + Vector2(-14, 14), c + Vector2(-4, 2), Color(0.5, 0.32, 0.16), 4)
				draw_circle(c + Vector2(-4, 2), 3, Color(0.95, 0.76, 0.25))
				var pts := PackedVector2Array()
				for i in 16:
					var a := float(i) / 15.0 * TAU * 0.8
					pts.append(c + Vector2(-2 + i * 0.9, 0) + Vector2(cos(a) * 7 + 6, -sin(a) * 7 - 6))
				draw_polyline(pts, Color(0.42, 0.26, 0.12), 2)
			"brick":
				draw_rect(Rect2(c.x - 14, c.y - 12, 28, 24), Color(0.86, 0.7, 0.45))
				draw_rect(Rect2(c.x - 14, c.y - 12, 28, 24), Color(0.5, 0.38, 0.22), false, 2)
			"shabti":
				draw_rect(Rect2(c.x - 7, c.y - 6, 14, 22), Color(0.25, 0.72, 0.66))
				draw_circle(c + Vector2(0, -10), 7, Color(0.86, 0.66, 0.42))
				draw_colored_polygon(PackedVector2Array([c + Vector2(-10, -12), c + Vector2(10, -12), c + Vector2(8, -2), c + Vector2(-8, -2)]), Color(0.18, 0.28, 0.72))
				draw_line(c + Vector2(-9, -14), c + Vector2(9, -14), Color(0.95, 0.76, 0.25), 3)
			"sun":
				draw_circle(c, 7, Color(1, 0.8, 0.3))
				for i in 8:
					var a := TAU * i / 8.0
					draw_line(c + Vector2(cos(a), sin(a)) * 9, c + Vector2(cos(a), sin(a)) * 13, Color(1, 0.8, 0.3), 2)
			"shade":
				draw_colored_polygon(PackedVector2Array([c + Vector2(-13, -2), c + Vector2(13, -2), c + Vector2(0, -12)]), Color(0.25, 0.35, 0.7))
				draw_line(c + Vector2(0, -2), c + Vector2(0, 12), Color(0.4, 0.28, 0.16), 2)

static func _icon(kind: String, sz := 40) -> Icon:
	var i := Icon.new()
	i.kind = kind
	i.custom_minimum_size = Vector2(sz, sz)
	i.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return i

# ----------------------------------------------------------------------------
func _ready() -> void:
	layer = 5
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.theme = Ui.theme()
	add_child(_root)
	_heat_vignette = ColorRect.new()
	_heat_vignette.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_heat_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_heat_vignette.color = Color(1.0, 0.45, 0.1, 0.0)
	_root.add_child(_heat_vignette)
	_build_top()
	_build_left()
	_build_center()
	_build_bottom()
	_build_chat()
	console = ConsoleView.new()
	console.world = world
	console.hud = self
	_root.add_child(console)
	_overview = OverviewPanel.new()
	_overview.world = world
	_root.add_child(_overview)
	Ui.anchor(_overview, 0.5, 0.5, Vector2(-410, -260))
	_fade = ColorRect.new()
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.color = Color(0, 0, 0, 0)
	_root.add_child(_fade)
	_loading = Ui.overlay(_root).get_parent()
	var lp := Ui.panel(_loading.get_child(1), "")
	lp.add_child(Ui.label("Welt wird geladen …", 28))
	world.coins_changed.connect(_on_coins)
	world.pyramid_changed.connect(_on_pyramid)
	world.inventory_changed.connect(_on_inventory)
	world.chat_received.connect(_on_chat)
	world.notify.connect(toast)
	world.feed.connect(_on_feed)
	world.roster_changed.connect(_on_roster)
	world.blessings_changed.connect(_on_blessings)
	world.layer_done.connect(_on_layer_done)
	world.summit_changed.connect(_on_summit)
	world.crowned_now.connect(_on_crowned)
	world.packed_now.connect(_on_packed)
	# Baufortschritt der Monumente kommt über Objekt-Updates; einmal pro Sekunde auffrischen
	var bt := Timer.new()
	bt.wait_time = 1.0
	bt.autostart = true
	bt.timeout.connect(_refresh_blessings)
	add_child(bt)
	world.synced_changed.connect(func():
		_loading.visible = not world.synced
		_on_pyramid(); _on_coins(world.state.coins); _on_inventory(); _on_blessings())
	_loading.visible = not world.synced

func _panel(parent: Control, dark := false) -> PanelContainer:
	var pc := PanelContainer.new()
	if dark:
		pc.add_theme_stylebox_override("panel", Ui.dark_box())
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(pc)
	return pc

func _build_top() -> void:
	var top := VBoxContainer.new()
	Ui.anchor(top, 0.5, 0, Vector2(-240, 12))
	top.custom_minimum_size = Vector2(480, 0)
	top.add_theme_constant_override("separation", 4)
	_root.add_child(top)
	var pc := _panel(top)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	pc.add_child(v)
	_total_label = Ui.label("0 / 23,426 Ziegel · 0.0%", 24)
	_total_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_total_label)
	_total_bar = ProgressBar.new()
	_total_bar.custom_minimum_size = Vector2(440, 12)
	_total_bar.show_percentage = false
	v.add_child(_total_bar)
	_layer_label = Ui.outlined("", 19)
	_layer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	top.add_child(_layer_label)
	_layer_bar = ProgressBar.new()
	_layer_bar.custom_minimum_size = Vector2(420, 5)
	_layer_bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_layer_bar.show_percentage = false
	top.add_child(_layer_bar)
	_warn = Ui.label("", 16, Color(0.9, 0.25, 0.2))
	_warn.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_warn.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.6))
	_warn.add_theme_constant_override("outline_size", 4)
	top.add_child(_warn)
	_block_warn = Ui.label("", 15, Color(0.95, 0.3, 0.22))
	_block_warn.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_block_warn.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.6))
	_block_warn.add_theme_constant_override("outline_size", 4)
	top.add_child(_block_warn)
	# Münzen + Schatten
	var right := VBoxContainer.new()
	Ui.anchor(right, 1, 0, Vector2(-236, 16))
	right.custom_minimum_size = Vector2(220, 0)
	right.add_theme_constant_override("separation", 6)
	_root.add_child(right)
	var coin := _panel(right)
	var h := HBoxContainer.new()
	coin.add_child(h)
	h.add_child(_icon("coin", 44))
	_coins_label = Ui.label("0", 32)
	_coins_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_coins_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	h.add_child(_coins_label)
	var shade := _panel(right)
	shade.size_flags_horizontal = Control.SIZE_SHRINK_END
	var sh := HBoxContainer.new()
	shade.add_child(sh)
	var sicon := _icon("shade", 24)
	sicon.name = "ShadeIcon"
	sh.add_child(sicon)
	_shade_label = Ui.label("IM SCHATTEN", 15)
	sh.add_child(_shade_label)
	# 0.9.36: Lieferkarte nach dem Annehmen beim Händler [V vT 0:39:17], unter Münzen und Schatten
	_order_panel = PanelContainer.new()
	var obox := Ui.dark_box(0.85)
	obox.border_color = Color(0.95, 0.76, 0.25)
	obox.border_width_top = 3
	_order_panel.add_theme_stylebox_override("panel", obox)
	_order_panel.custom_minimum_size = Vector2(220, 0)
	right.add_child(_order_panel)
	_order_box = VBoxContainer.new()
	_order_box.add_theme_constant_override("separation", 2)
	_order_panel.add_child(_order_box)
	var oh := HBoxContainer.new()
	_order_box.add_child(oh)
	_order_title = Ui.label("", 12, Color(0.95, 0.76, 0.25))
	_order_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_order_title.clip_text = true
	oh.add_child(_order_title)
	_order_time = Ui.label("", 18, Color.WHITE)
	oh.add_child(_order_time)
	var oh2 := HBoxContainer.new()
	_order_box.add_child(oh2)
	_order_who = Ui.label("", 12, Color(0.93, 0.87, 0.72))
	_order_who.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_order_who.clip_text = true
	oh2.add_child(_order_who)
	_order_paid = Ui.label("", 12, Color(0.95, 0.76, 0.25))
	oh2.add_child(_order_paid)
	_order_panel.visible = false
	# „TO THE SUMMIT · 1 / 1“ [V v2 73:15]: wer schon oben steht, grün darunter
	_summit_panel = _panel(right)
	_summit_panel.size_flags_horizontal = Control.SIZE_SHRINK_END
	_summit_panel.custom_minimum_size = Vector2(220, 0)
	var sv := VBoxContainer.new()
	_summit_panel.add_child(sv)
	_summit_label = Ui.label("ZUM GIPFEL · 0 / 1", 16)
	_summit_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sv.add_child(_summit_label)
	_summit_names = Ui.label("", 13, Color(0.3, 0.7, 0.3))
	_summit_names.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sv.add_child(_summit_names)
	_summit_panel.visible = false
	# „PACK UP THE CAMP · 329 things left · The Mothership doesn't do mess.“ [V v2 74:35]
	_pack_panel = PanelContainer.new()
	var pbox := Ui.dark_box(0.9)
	pbox.bg_color = Color(0.08, 0.16, 0.1, 0.9)
	pbox.border_color = Color(0.45, 1.0, 0.55)
	pbox.border_width_top = 3
	_pack_panel.add_theme_stylebox_override("panel", pbox)
	_pack_panel.size_flags_horizontal = Control.SIZE_SHRINK_END
	_pack_panel.custom_minimum_size = Vector2(220, 0)
	right.add_child(_pack_panel)
	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 2)
	_pack_panel.add_child(pv)
	pv.add_child(Ui.label("LAGER ABBAUEN", 18, Color(0.55, 1.0, 0.6)))
	_pack_count = Ui.label("", 24, Color.WHITE)
	pv.add_child(_pack_count)
	var pm := Ui.label("Das Mutterschiff mag keine Unordnung.", 13, Color(0.85, 0.95, 0.85))
	pm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pm.custom_minimum_size.x = 200
	pv.add_child(pm)
	_pack_bar = ProgressBar.new()
	_pack_bar.show_percentage = false
	_pack_bar.custom_minimum_size = Vector2(0, 8)
	pv.add_child(_pack_bar)
	var ph := Ui.label("[Linksklick] halten: hochbeamen, dabei übers Lager ziehen", 12, Color(0.75, 0.85, 0.75))
	ph.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ph.custom_minimum_size.x = 200
	pv.add_child(ph)
	_pack_panel.visible = false
	_players_box = VBoxContainer.new()
	right.add_child(_players_box)

func _build_left() -> void:
	var left := VBoxContainer.new()
	left.position = Vector2(16, 16)
	left.custom_minimum_size = Vector2(360, 0)
	left.add_theme_constant_override("separation", 6)
	_root.add_child(left)
	_feed = VBoxContainer.new()
	left.add_child(_feed)
	_blessings = VBoxContainer.new()
	left.add_child(_blessings)
	# Erste Schritte unten links: erledigte Schritte abgehakt, der aktuelle mit Anleitung, die nächsten gedimmt
	_tut = _panel(_root, true)
	Ui.anchor(_tut, 0, 1, Vector2(18, -330))
	_tut.custom_minimum_size = Vector2(360, 0)
	var tv := VBoxContainer.new()
	tv.add_theme_constant_override("separation", 3)
	_tut.add_child(tv)
	var head := HBoxContainer.new()
	tv.add_child(head)
	var title := Ui.label("ERSTE SCHRITTE", 17, Color(0.95, 0.88, 0.7))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	_tut_count = Ui.label("0 / 6", 15, Color(0.95, 0.8, 0.45))
	head.add_child(_tut_count)
	_tut_bar = ProgressBar.new()
	_tut_bar.show_percentage = false
	_tut_bar.custom_minimum_size = Vector2(0, 5)
	_tut_bar.max_value = TUT_STEPS.size()
	tv.add_child(_tut_bar)
	for i in TUT_STEPS.size():
		var l := Ui.label("", 14, Color(0.92, 0.9, 0.85))
		tv.add_child(l)
		_tut_rows.append(l)
	_tut_how = Ui.label("", 13, Color(0.98, 0.93, 0.8))
	_tut_how.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tut_how.custom_minimum_size.x = 340
	var hb := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.35, 0.25, 0.12, 0.75)
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 4
	sb.content_margin_bottom = 5
	hb.add_theme_stylebox_override("panel", sb)
	hb.add_child(_tut_how)
	tv.add_child(hb)
	_tut_how_box = hb
	tv.add_child(Ui.label("Alles nachlesen: Esc → Einstellungen → Hilfe", 11, Color(0.7, 0.64, 0.54)))

func _build_center() -> void:
	var cross := ColorRect.new()
	cross.color = Color(1, 1, 1, 0.9)
	cross.custom_minimum_size = Vector2(4, 4)
	Ui.anchor(cross, 0.5, 0.5, Vector2(-2, -2))
	cross.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(cross)
	_tip = _panel(_root, true)
	Ui.anchor(_tip, 0.5, 0.5, Vector2(40, -14))
	_tip_box = VBoxContainer.new()
	_tip_box.add_theme_constant_override("separation", 3)
	_tip.add_child(_tip_box)
	_tip.visible = false
	_big = Ui.outlined("", 44)
	_big.add_theme_color_override("font_color", Color(1.0, 0.62, 0.2))
	Ui.anchor(_big, 0.5, 0, Vector2(-500, 150))
	_big.custom_minimum_size = Vector2(1000, 0)
	_big.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_root.add_child(_big)
	# „LAYER 21 / 26 COMPLETE!“ [V v2 72:30] mit Bonus, neuem Ziegelwert und fleißigstem Bauer
	_banner = VBoxContainer.new()
	_banner.add_theme_constant_override("separation", 0)
	Ui.anchor(_banner, 0.5, 0, Vector2(-600, 190))
	_banner.custom_minimum_size = Vector2(1200, 0)
	_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_banner)
	_banner_title = Ui.outlined("", 60)
	_banner_title.add_theme_color_override("font_color", Color(1.0, 0.6, 0.18))
	_banner_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner.add_child(_banner_title)
	_banner_sub = Ui.outlined("", 22)
	_banner_sub.add_theme_color_override("font_color", Color(1.0, 0.9, 0.7))
	_banner_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner.add_child(_banner_sub)
	_banner.modulate.a = 0.0

func _build_bottom() -> void:
	var bottom := VBoxContainer.new()
	Ui.anchor(bottom, 0.5, 1, Vector2(-270, -150))
	bottom.custom_minimum_size = Vector2(540, 0)
	bottom.add_theme_constant_override("separation", 8)
	_root.add_child(bottom)
	_item_tag = Ui.label("", 11, Color(0.95, 0.9, 0.8))
	_item_tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bottom.add_child(_item_tag)
	_item_panel = _panel(bottom, true)
	var ih := HBoxContainer.new()
	ih.add_theme_constant_override("separation", 10)
	_item_panel.add_child(ih)
	var icon := _icon("hand", 40)
	icon.name = "ItemIcon"
	ih.add_child(icon)
	var iv := VBoxContainer.new()
	iv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	iv.add_theme_constant_override("separation", 0)
	ih.add_child(iv)
	_item_title = Ui.label("Hände leer", 20, Color(0.95, 0.88, 0.7))
	iv.add_child(_item_title)
	_item_hint = Ui.label("", 12, Color(0.85, 0.82, 0.75))
	iv.add_child(_item_hint)
	_item_count = Ui.label("", 22, Color(0.95, 0.88, 0.7))
	ih.add_child(_item_count)
	var bar := HBoxContainer.new()
	bar.alignment = BoxContainer.ALIGNMENT_CENTER
	bar.add_theme_constant_override("separation", 6)
	bottom.add_child(bar)
	for k in [["1", "hand"], ["2", "bowl"], ["3", "hammer"], ["4", "whip"]]:
		var pc := PanelContainer.new()
		pc.custom_minimum_size = Vector2(58, 58)
		pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var stack := Control.new()
		pc.add_child(stack)
		var ic := _icon(k[1], 50)
		stack.add_child(ic)
		var num := Ui.label(k[0], 12, Color.WHITE)
		num.add_theme_color_override("font_outline_color", Color.BLACK)
		num.add_theme_constant_override("outline_size", 4)
		num.position = Vector2(-6, -10)
		stack.add_child(num)
		if k[1] == "bowl":
			_bowl_slot_label = Ui.label("", 11, Color.WHITE)
			_bowl_slot_label.add_theme_color_override("font_outline_color", Color.BLACK)
			_bowl_slot_label.add_theme_constant_override("outline_size", 4)
			_bowl_slot_label.position = Vector2(4, 32)
			stack.add_child(_bowl_slot_label)
		bar.add_child(pc)
		_slots.append(pc)

func _build_chat() -> void:
	_chat_log = VBoxContainer.new()
	Ui.anchor(_chat_log, 0, 1, Vector2(18, -430))
	_chat_log.custom_minimum_size = Vector2(500, 0)
	_root.add_child(_chat_log)
	_chat_edit = LineEdit.new()
	Ui.anchor(_chat_edit, 0, 1, Vector2(18, -280))
	_chat_edit.custom_minimum_size = Vector2(500, 38)
	_chat_edit.placeholder_text = "Nachricht an alle (Enter senden, Esc abbrechen)"
	_chat_edit.max_length = 200
	_chat_edit.visible = false
	_chat_edit.text_submitted.connect(_send_chat)
	_root.add_child(_chat_edit)

# --- laufende Aktualisierung ---------------------------------------------------
func _process(_d: float) -> void:
	if world == null or world.local_player == null or not world.synced:
		return
	_process_packup(_d)
	var lp: Player = world.local_player
	for i in _slots.size():
		_slots[i].modulate = Color(1.2, 1.1, 0.8) if lp.tool == i + 1 else Color(1, 1, 1, 0.75)
	_update_tip(lp)
	_update_item(lp)
	_update_order()
	_block_t -= _d
	if _block_t <= 0.0:
		_block_t = 0.5
		var cl := world.state.current_layer()
		# [V v2 1:07:26, 1:11:52, 1:12:09]: wer blockiert, wie viele, was tun – Texte eigen
		_block_warn.text = world.state.blocker_text(cl, Settings.key_name("carry"))
		world.show_blockers(cl)
	# Hitze
	_shade_label.text = "IM SCHATTEN" if lp.in_shade else "IN DER SONNE · %d %%" % int(lp.heat)
	(_shade_label.get_parent().get_node("ShadeIcon") as Icon).kind = "shade" if lp.in_shade else "sun"
	_shade_label.get_parent().get_node("ShadeIcon").queue_redraw()
	var hv := clampf((lp.heat - 65.0) / 35.0, 0.0, 1.0)
	_heat_vignette.color.a = hv * 0.28 * (0.8 + 0.2 * sin(Time.get_ticks_msec() * 0.006))
	_fade.color.a = clampf(lp.collapsed_t / 1.5, 0.0, 0.92) if lp.collapsed_t > 0.0 and lp.rested_t <= 0.0 else 0.0
	if lp.camera:
		lp.camera.rotation.z = sin(Time.get_ticks_msec() * 0.002) * 0.04 * hv

## Lieferkarte: was beim Händler angenommen ist, Abfahrt, bezahlte Münzen und je Ware „x / y“ mit Balken [V vT 0:39:17, 0:39:23]
func _update_order() -> void:
	var t: Dictionary = world.state.trader
	var a := int(t.active)
	var on := bool(t.here) and a >= 0 and a < (t.offers as Array).size()
	# 0.9.37: Karte war offen, Händler noch da, Karte weg → geliefert: grüner Stempel, nach 2 s weg [V vT 0:39:25–29]
	if not on and _order_panel.visible and _done_t <= 0.0 and bool(t.here):
		_done_t = 2.0
		_order_title.text = "GELIEFERT!"
		_order_title.add_theme_color_override("font_color", Color(0.45, 0.95, 0.45))
		_order_time.text = ""
		for r in _order_rows:
			r[1].add_theme_color_override("font_color", Color(0.45, 0.95, 0.45))
			r[1].text = "%s / %s" % [TraderMenu.need_amount(r[0], r[3]), TraderMenu.need_text(r[0], r[3])]
			r[2].value = 100.0
			r[2].add_theme_stylebox_override("fill", _flat(Color(0.35, 0.8, 0.35)))
	if _done_t > 0.0:
		_done_t -= get_process_delta_time()
		_order_panel.visible = _done_t > 0.0
		if not _order_panel.visible:
			_order_key = ""   # beim nächsten Auftrag Zeilen und Farben neu aufbauen
			_order_title.add_theme_color_override("font_color", Color(0.95, 0.76, 0.25))
		return
	_order_panel.visible = on
	if not on:
		return
	var offer: Dictionary = t.offers[a]
	_order_title.text = "LIEFERUNG · %s" % Cfg.TRADER_CARDS[offer.id].name
	_order_time.text = TraderMenu._mmss(float(t.t))
	_order_who.text = "%s wartet am Nil-Kai" % str(t.name)
	_order_paid.text = "%s bezahlt" % Ui.fmt(int(offer.coins))
	var key := "%s|%s" % [str(offer.id), str(offer.need)]
	if key != _order_key:
		_order_key = key
		for r in _order_rows:
			r[1].queue_free()
			r[2].queue_free()
		_order_rows.clear()
		for k in offer.need:
			var l := Ui.label("", 14, Color.WHITE)
			_order_box.add_child(l)
			var pb := ProgressBar.new()
			pb.show_percentage = false
			pb.custom_minimum_size = Vector2(0, 5)
			pb.add_theme_stylebox_override("fill", _flat(Color(0.95, 0.6, 0.15)))
			pb.add_theme_stylebox_override("background", _flat(Color(0.12, 0.09, 0.07)))
			_order_box.add_child(pb)
			_order_rows.append([str(k), l, pb, int(offer.need[k])])
	for r in _order_rows:
		var need := int(offer.need[r[0]])
		var got := int(t.got.get(r[0], 0))
		r[1].text = "%s / %s" % [TraderMenu.need_amount(r[0], got), TraderMenu.need_text(r[0], need)]
		r[2].value = 100.0 * got / maxf(1.0, need)

static func _flat(c: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	return s

func _update_tip(lp: Player) -> void:
	var t: Dictionary = lp.interaction.tip if lp.interaction and menus_open == 0 else {}
	if t.is_empty():
		_tip.visible = false
		_tip_key = ""
		return
	var key := str(t) + str(lp.interaction.hold_progress() > 0.0)
	_tip.visible = true
	if key == _tip_key and lp.interaction.hold_progress() <= 0.0:
		return
	_tip_key = key
	for c in _tip_box.get_children():
		c.queue_free()
	_tip_box.add_child(Ui.label(str(t.title), 18, Color(0.98, 0.92, 0.78)))
	if str(t.get("sub", "")) != "":
		_tip_box.add_child(Ui.label("◦ " + str(t.sub), 14, Color(0.98, 0.72, 0.3)))
	for note in t.get("notes", []):
		var nc := Color(0.95, 0.93, 0.88)
		if str(note).begins_with("Überlastet") or str(note).begins_with("Steht still") or str(note).begins_with("Noch kein Antrieb"):
			nc = Color(1.0, 0.45, 0.35)
		elif str(note).begins_with("Erzeugt") or str(note).begins_with("Dreht"):
			nc = Color(0.55, 0.92, 0.55)
		var nl := Ui.label("◦ " + str(note), 14, nc)
		nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nl.custom_minimum_size = Vector2(300, 0)
		_tip_box.add_child(nl)
	for line in t.get("lines", []):
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		h.add_child(Ui.key_badge(str(line[0])))
		h.add_child(Ui.label(str(line[1]), 15, Color(0.95, 0.93, 0.88)))
		_tip_box.add_child(h)
	if lp.interaction.hold_progress() > 0.0:
		var pb := ProgressBar.new()
		pb.custom_minimum_size = Vector2(200, 6)
		pb.show_percentage = false
		pb.max_value = 1.0
		pb.value = lp.interaction.hold_progress()
		_tip_box.add_child(pb)

func _update_item(lp: Player) -> void:
	var inv := world.state.ensure_player(world.my_name())
	var icon: Icon = _item_panel.get_child(0).get_node("ItemIcon")
	var n := (inv.stack as Array).size()
	var lvl := world.state.bowl_level(world.my_name())
	_bowl_slot_label.text = _fmt_g(int(inv.bowl))
	_item_tag.text = ""
	match lp.tool:
		Player.TOOL_HANDS:
			var tid := world.state.pushed_trolley(world.my_name())
			var carried: Array = inv.get("carried", [])
			var held := world.state.held_of(world.my_name())
			if held >= 0:
				# [V „Trägt · Standventilator  [LMB] setzen · [R] drehen · [Q] gedrückt halten einpacken“] – eigene Formulierung
				icon.kind = "brick"
				_item_tag.text = "TRAGEN"
				var ho: Dictionary = world.state.held[held].o
				_item_title.text = "Trägt · %s" % ("Proviant-Kiste" if HerdSim.is_crate(ho) else WorldState._plan_name(str(ho.type)))
				_item_hint.text = "[Linksklick] absetzen · [R] drehen · [Q] gedrückt halten: einpacken"
				if str(ho.type) == "tablett":   # 0.9.21: Kiste/Tablett – R trinkt, Freund anschauen bedient [V vI 0:47:40]
					_item_hint.text = "Freund anschauen: [Linksklick] reichen · [%s] selbst trinken · [%s] absetzen" % [Settings.key_name("rotate"), Settings.key_name("carry")]
				_item_count.text = ""
			elif carried.size() > 0 and world.state.shabti.has(int(carried[0])):
				icon.kind = "shabti"
				_item_tag.text = "SHABTI"
				_item_title.text = "Shabti · %s (next) 1/%d" % [world.state.shabti[int(carried[0])].name, carried.size()]
				_item_hint.text = "[Linksklick] einsetzen · [Q] abstellen · [Mausrad] wechseln · [F] Profil"
				_item_count.text = "%d" % carried.size()
			elif int(inv.get("gold", 0)) > 0 and n == 0:
				# [V „Gold · gilds 1 brick · [LMB] in Tiegel oder Truhe legen · 31 / 100“]
				icon.kind = "coin"
				_item_tag.text = "GOLD"
				var g := int(inv.gold)
				var bricks := g / Cfg.GOLD_PER_BRICK
				_item_title.text = "Gold · vergoldet %d Ziegel" % bricks
				_item_hint.text = "[Linksklick] in die Goldschmelze oder die Schatzkiste"
				_item_count.text = "%d / %d" % [g, Cfg.GOLD_CARRY_CAP]
			elif tid >= 0:
				icon.kind = "brick"
				var tn := (world.state.objects[tid].bricks as Array).size()
				_item_tag.text = "TRANSPORTIEREN"
				_item_title.text = "Schieben · %s" % Cfg.PLANS.karren.name
				_item_hint.text = "[Linksklick] aus dem Karren setzen · eingesammelte Ziegel landen im Karren · [E] loslassen"
				_item_count.text = "%d / %d" % [tn, world.state.trolley_cap(world.state.objects[tid])]
			elif n > 0:
				icon.kind = "brick"
				var pol := 0
				for b in inv.stack:
					if int(b) == Cfg.MAT_POLISHED:
						pol += 1
				_item_title.text = "Ziegel · %d" % n + (" · %d poliert" % pol if pol > 0 else "")
				if int(inv.get("gold", 0)) > 0:
					_item_title.text += " · %d Gold" % int(inv.gold)
				_item_hint.text = "[Linksklick] auf die Pyramide · [Rechtsklick] werfen · [G] fallen lassen"
				_item_count.text = "%d / %d" % [n, world.state.stack_cap(world.my_name())]
			else:
				icon.kind = "hand"
				_item_title.text = "Hände leer"
				_item_hint.text = "[Linksklick] Ziegel aus Formen nehmen · [Rechtsklick] auf Formen pusten"
				_item_count.text = ""
		Player.TOOL_BOWL:
			icon.kind = "bowl"
			_item_title.text = ("Amphore" if world.state.pers_lvl(world.my_name(), "amphore") > 0 else "Lehmschale") + " · " + _fmt_g(int(inv.bowl))
			_item_hint.text = "[Linke Maustaste halten] am Lehmhaufen: schöpfen · [Linksklick] auf eine Form gießen"
			_item_count.text = "%s / %s" % [_fmt_g(int(inv.bowl)), _fmt_g(int(lvl[0]))]
		Player.TOOL_HAMMER:
			icon.kind = "hammer"
			var plan := lp.interaction.build_plan
			if plan != "":
				var p: Dictionary = Cfg.PLANS[plan]
				_item_tag.text = _cat_name(str(p.cat)).to_upper()
				_item_title.text = str(p.name)
				if plan in Cfg.BELT_KINDS:
					_item_hint.text = ("Linke Maustaste halten und ziehen zum Verlegen" if p.get("line", false) else "Linksklick bauen") + " · R Pfeil · Strg umkehren · Q gedrückt halten entfernen"
					_item_count.text = "%s pro Stück" % Ui.fmt(int(p.cost))
				else:
					_item_hint.text = "Linksklick bauen · R drehen · Rechtsklick Baupläne · Esc abbrechen"
					_item_count.text = Ui.fmt(Cfg.plan_price(plan, int(world.state.plans_bought.get(plan, 0))))
			else:
				_item_title.text = "Baumeisterhammer"
				_item_hint.text = "Rechtsklick: Bauplan-Liste · Q gedrückt halten: abreißen"
				_item_count.text = ""
		Player.TOOL_WHIP:
			icon.kind = "whip"
			_item_title.text = "Antreiberpeitsche"
			_item_hint.text = "[Linksklick] knallen: Shabti vor dir arbeiten %d s lang %d %% schneller · [Rechtsklick] Zuruf ans Team" % [int(Cfg.WHIP_TIME), int(round((Cfg.WHIP_BOOST - 1.0) * 100.0))]
			_item_count.text = ""
	_item_hint.text = Settings.remap_text(_item_hint.text)
	icon.queue_redraw()

static func _cat_name(id: String) -> String:
	for c in Cfg.CATEGORIES:
		if c[0] == id:
			return c[1]
	return id

static func _fmt_g(g: int) -> String:
	if g >= 1000:
		return ("%.1f kg" % (g / 1000.0)).replace(".0 kg", " kg")
	return "%d g" % g

func _on_coins(c: int) -> void:
	_coins_label.text = Ui.fmt(c)

func _on_pyramid() -> void:
	if world.state == null:
		return
	var st := world.state
	var pct := 100.0 * st.placed_count / st.layout.total
	_total_label.text = "%s / %s Ziegel · %s%%" % [Ui.fmt(st.placed_count), Ui.fmt(st.layout.total), ("%.1f" % pct) if pct < 10.0 else str(int(pct))]
	_total_bar.max_value = st.layout.total
	_total_bar.value = st.placed_count
	_summit_panel.visible = st.capstone_ready()
	if not st.crowned.is_empty():
		_layer_label.text = "DIE GROSSE PYRAMIDE IST FERTIG! · „%s“" % str(st.crowned.get("name", ""))
		_layer_bar.max_value = 1
		_layer_bar.value = 1
		return
	var cl := mini(st.current_layer(), st.layout.layers - 1)
	var height := "Bodenebene" if cl == 0 else ("%.1f m up" % (cl * Cfg.BRICK))
	_layer_label.text = "Schicht %d von %d · %s / %s · Ziegel im Wert von %d · %s" % [cl + 1, st.layout.layers,
		Ui.fmt(st.layer_counts[cl]), Ui.fmt(st.layout.layer_size(cl)), Cfg.layer_value(cl, st.layout.layers), height]
	_layer_bar.max_value = st.layout.layer_size(cl)
	_layer_bar.value = st.layer_counts[cl]

func _on_inventory() -> void:
	if world.state == null:
		return
	var inv := world.state.ensure_player(world.my_name())
	var tut := int(inv.get("tut", 0))
	if world.synced:
		var missing := Settings.merge_tut(world.state.world_name, tut)
		if missing != 0 and not _tut_restored:
			_tut_restored = true
			world.req_tut_restore.rpc_id(1, missing)
			tut |= missing
	_tut.visible = tut != WorldState.TUT_ALL
	var n_done := 0
	var cur := -1
	for i in TUT_STEPS.size():
		if (tut & (1 << i)) != 0:
			n_done += 1
		elif cur < 0:
			cur = i
	_tut_count.text = "%d / %d" % [n_done, TUT_STEPS.size()]
	_tut_bar.value = n_done
	for i in _tut_rows.size():
		var done := (tut & (1 << i)) != 0
		var l := _tut_rows[i]
		if done:
			l.text = "✓  %d. %s" % [i + 1, TUT_STEPS[i][0]]
			l.add_theme_color_override("font_color", Color(0.55, 0.8, 0.45))
		elif i == cur:
			l.text = "▶  %d. %s" % [i + 1, TUT_STEPS[i][0]]
			l.add_theme_color_override("font_color", Color(1.0, 0.9, 0.55))
		else:
			l.text = "     %d. %s" % [i + 1, TUT_STEPS[i][0]]
			l.add_theme_color_override("font_color", Color(0.65, 0.6, 0.52))
	_tut_how_box.visible = cur >= 0
	if cur >= 0:
		_tut_how.text = _tut_text(TUT_STEPS[cur][1])

var _bless_key := ""

func _refresh_blessings() -> void:
	if world == null or world.state == null:
		return
	if _bless_state_key() != _bless_key:
		_on_blessings()

func _bless_state_key() -> String:
	var key := str(world.state.blessings)
	for oid in world.state.objects:
		var o: Dictionary = world.state.objects[oid]
		if WorldState.is_monument(o.type):
			key += "|%d:%d:%s" % [oid, int(o.filled), str(o.get("qsum", 0))]
	for r in HerdSim.drink_rows(world.state, world.my_name()):
		key += "|%s:%d" % [r[0], int(r[2])]
	for b in world.state.boons:
		if world.state.boon_on(b):
			key += "|%s:%d" % [b, int(float(world.state.boons[b]) - world.state.play_time)]
	return key

func _on_blessings() -> void:
	_bless_key = ""
	for c in _blessings.get_children():
		c.queue_free()
	if world.state == null:
		return
	# Vollendete Monumente und solche, die gerade gebaut werden [V „Tempel des Ptah · Im Bau 0 / 407 · Veredeln +25 %, wenn fertig“]
	var rows := []
	for b in world.state.blessings:
		var pr := world.state.praying(b)
		rows.append([str(Cfg.PLANS[b].blessing), str(Cfg.PLANS[b].effect) % int(round(world.state.blessing_value(b)))
			+ (" · %d beten +%d %%" % [pr, int(round(world.state.prayer_bonus(b) * 100.0))] if pr > 0 else "")])
	for oid in world.state.objects:
		var o: Dictionary = world.state.objects[oid]
		if WorldState.is_monument(o.type) and not world.state.blessings.has(o.type):
			var p: Dictionary = Cfg.PLANS[o.type]
			rows.append([str(p.name), "Im Bau %d / %d · %s, wenn fertig" % [int(o.filled), int(p.need), str(p.effect) % int(round(float(p.base) * WorldState.monument_quality(o)))]])
	# Getränke aus der Teeküche [V Segensleiste mit Restzeit; Nebenwirkung rot]
	for r in HerdSim.drink_rows(world.state, world.my_name()):
		rows.append([str(r[0]) + " · " + TraderMenu._mmss(float(r[2])), str(r[1]), r[3]])
	# Segen vom Nilhändler (10 Minuten fürs ganze Team)
	for b in world.state.boons:
		if world.state.boon_on(b):
			rows.append([str(Cfg.TRADER_CARDS[b].name) + " · " + TraderMenu._mmss(float(world.state.boons[b]) - world.state.play_time), str(Cfg.TRADER_CARDS[b].fx)])
	_bless_key = _bless_state_key()
	if rows.is_empty():
		return
	_blessings.add_child(Ui.outlined("SEGEN", 14))
	for r in rows:
		var pc := _panel(_blessings, true)
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 0)
		pc.add_child(v)
		var bad: bool = r.size() > 2 and r[2]
		v.add_child(Ui.label(r[0], 13, Color(1.0, 0.55, 0.5) if bad else Color(0.95, 0.9, 0.8)))
		v.add_child(Ui.label(r[1], 14, Color(1.0, 0.4, 0.35) if bad else Color(0.6, 0.85, 1.0)))

func _on_feed(text: String) -> void:
	var pc := _panel(_feed, true)
	pc.add_child(Ui.label(text, 15, Color(0.95, 0.9, 0.8)))
	if _feed.get_child_count() > 5:
		_feed.get_child(0).queue_free()
	var tw := create_tween()
	tw.tween_interval(6.0)
	tw.tween_property(pc, "modulate:a", 0.0, 1.0)
	tw.tween_callback(pc.queue_free)

func _on_roster() -> void:
	for c in _players_box.get_children():
		c.queue_free()
	if world.roster.size() < 2:
		return
	for id in world.roster:
		var r: Dictionary = world.roster[id]
		var l := Ui.outlined(("★ " if int(id) == 1 else "• ") + str(r.name), 15)
		l.add_theme_color_override("font_color", World.PLAYER_COLORS[int(r.color) % World.PLAYER_COLORS.size()].lightened(0.3))
		_players_box.add_child(l)

## Meldungen: Großbuchstaben-Texte als großer Schriftzug (z. B. "SCHICHT 4 / 26 FERTIG!"), sonst rote Warnzeile.
## Schicht fertig [V]: „SCHICHT 21 / 26 FERTIG!“, „+678 Münzen fürs Team“, „ZIEGEL SIND JETZT 9 WERT!“, „Fleißigste Bauer: …“
func _on_layer_done(l: int, bonus: int, top: String, top_n: int) -> void:
	var st := world.state
	_banner_title.text = "SCHICHT %d / %d FERTIG!" % [l + 1, st.layout.layers]
	var lines := ["+%s Münzen fürs Team" % Ui.fmt(bonus)]
	var nv := Cfg.layer_value(l + 1, st.layout.layers)
	if l + 1 < st.layout.layers and nv > Cfg.layer_value(l, st.layout.layers):
		lines.append("ZIEGEL SIND JETZT %d WERT!" % nv)
	if top != "":
		lines.append("Fleißigste Bauer: %s %d" % [top, top_n])
	_banner_sub.text = "\n".join(lines)
	if _banner_tw:
		_banner_tw.kill()
	_banner.modulate.a = 1.0
	_banner_tw = create_tween()
	_banner_tw.tween_interval(4.5)
	_banner_tw.tween_property(_banner, "modulate:a", 0.0, 1.0)

func _process_packup(delta: float) -> void:
	_pack_t -= delta
	if _pack_t > 0.0 or world.state == null:
		return
	_pack_t = 0.25
	var on := world.state.packup_active()
	_pack_panel.visible = on
	if on:
		var left := world.state.packup_things()
		var total := maxi(left, int(world.state.crowned.get("things0", left)))
		_pack_count.text = "%s %s übrig" % [Ui.fmt(left), "Ding" if left == 1 else "Dinge"]
		_pack_bar.max_value = maxi(1, total)
		_pack_bar.value = total - left

## Lager abgebaut: Abflug des Mutterschiffs und Schlusssatz [V v2 75:20]
func _on_packed() -> void:
	_pack_panel.visible = false
	for c in get_children():
		if c is EndingView:
			c.tree_exited.connect(_on_packed, CONNECT_ONE_SHOT)   # erst die Tafel schließen lassen
			return
	var f := FinaleView.new()
	f.world = world
	f.hud = self
	add_child(f)

func _on_summit() -> void:
	var total := maxi(1, world.summit_total)
	_summit_label.text = "ZUM GIPFEL · %d / %d" % [world.summit.size(), total]
	_summit_names.text = " · ".join(world.summit)
	_summit_panel.visible = world.state.capstone_ready()

func _on_crowned() -> void:
	_summit_panel.visible = false
	_on_pyramid()
	var ev := EndingView.new()
	ev.world = world
	ev.hud = self
	add_child(ev)

func toast(text: String) -> void:
	var target := _big if text == text.to_upper() else _warn
	target.text = text
	target.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(3.0 if target == _big else 2.5)
	tw.tween_property(target, "modulate:a", 0.0, 0.8)

func _on_chat(sender: String, text: String, color: Color) -> void:
	var l := RichTextLabel.new()
	l.bbcode_enabled = true
	l.fit_content = true
	l.custom_minimum_size = Vector2(500, 0)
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
	if event.is_action_pressed("players"):
		_overview.visible = true
		_overview._refresh()
	elif event.is_action_released("players"):
		_overview.visible = false
	if menus_open == 0 and event.is_action_pressed("console"):
		get_viewport().set_input_as_handled()
		console.open()
		return
	if event.is_action_pressed("mute") and not event.is_echo():   # 0.9.77: Ton aus/an per Taste (nicht im Chat, der kehrt oben zurück)
		get_viewport().set_input_as_handled()
		toast("Ton an" if Settings.toggle_sound() else "Ton aus")
		return
	if menus_open == 0 and event.is_action_pressed("chat"):
		get_viewport().set_input_as_handled()
		open_chat()
