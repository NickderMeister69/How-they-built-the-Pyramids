class_name TraderMenu
extends Control
## Nilhändler am Nil-Kai [V v5 2:28]: „DER NILHÄNDLER · Händlerin Tiye“, Münzen, „fährt in 3:58 ab“,
## drei Karten mit ANNEHMEN / VERWERFEN. Eine angenommene Karte zeigt, welche Waren noch zum Kai müssen.

var world: World
var hud: HUD
var _title: Label
var _coins: Label
var _timer: Label
var _row: HBoxContainer
var _foot: Label

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = Ui.theme()
	hud.set_menu(true)
	var cc := Ui.overlay(self)
	var pc := PanelContainer.new()
	pc.custom_minimum_size = Vector2(980, 0)
	cc.add_child(pc)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	pc.add_child(v)
	var head := HBoxContainer.new()
	v.add_child(head)
	head.add_child(Ui.button("✕", close_menu, 44))
	_title = Ui.label("DER NILHÄNDLER", 32)
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.add_child(_title)
	var cb := PanelContainer.new()
	var ch := HBoxContainer.new()
	cb.add_child(ch)
	ch.add_child(HUD._icon("coin", 32))
	_coins = Ui.label("0", 24)
	ch.add_child(_coins)
	cb.custom_minimum_size = Vector2(150, 0)
	head.add_child(cb)
	_timer = Ui.label("", 14, Color(0.45, 0.35, 0.25))
	_timer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_timer)
	_row = HBoxContainer.new()
	_row.add_theme_constant_override("separation", 14)
	_row.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(_row)
	_foot = Ui.label("Die Preise ändern sich bei jedem Besuch – nimm eine Karte an und bring die Waren per Förderband oder von Hand zum Kai. Das Boot wartet nicht!", 13, Color(0.45, 0.35, 0.25))
	_foot.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_foot.custom_minimum_size.x = 900
	v.add_child(_foot)
	world.trader_changed.connect(_refresh)
	world.coins_changed.connect(func(_c): _refresh())
	_refresh()

func _process(_d: float) -> void:
	if world and world.state:
		var t := world.state.trader
		_timer.text = "fährt in %s ab" % _mmss(float(t.t)) if bool(t.here) else "Kein Boot am Kai · nächster Händler in ca. %d Min." % ceili(float(t.t) / 60.0)

static func _mmss(sec: float) -> String:
	var s := maxi(0, int(sec))
	return "%d:%02d" % [s / 60, s % 60]

func _refresh() -> void:
	if not is_inside_tree() or world.state == null:
		return
	var t := world.state.trader
	_coins.text = Ui.fmt(world.state.coins)
	_title.text = "DER NILHÄNDLER · %s" % str(t.name) if bool(t.here) else "NIL-KAI"
	for c in _row.get_children():
		c.queue_free()
	if not bool(t.here):
		_row.add_child(Ui.label("Gerade liegt kein Boot an.", 18))
		return
	if (t.offers as Array).is_empty():
		_row.add_child(Ui.label("Heute hat der Händler nichts mehr für euch.", 18))
	for i in (t.offers as Array).size():
		_row.add_child(_card(i, t.offers[i], i == int(t.active)))

## „75 glasierte Ziegel“, „50 Goldplättchen“, „75 kg Ton“
static func need_text(k: String, n: int) -> String:
	return "%s %s" % [need_amount(k, n), need_noun(k)]

static func need_amount(k: String, n: int) -> String:
	return PowerSim._n(n / 1000.0) if k == "clay" else str(n)

static func need_noun(k: String) -> String:
	if k == "gold":
		return "Goldplättchen"
	if k == "clay":
		return "kg Ton"
	if k == "shabti":
		return "Shabti (in den Armen)"
	return {1: "Lehmziegel", 2: "polierte Ziegel", 3: "glasierte Ziegel", 4: "goldene Ziegel", 5: "geschnitzte Ziegel"}.get(int(k.substr(1)), "Ziegel")

func _card(i: int, offer: Dictionary, active: bool) -> PanelContainer:
	var c: Dictionary = Cfg.TRADER_CARDS[offer.id]
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", Ui.dark_box(0.92))
	pc.custom_minimum_size = Vector2(300, 360)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 5)
	pc.add_child(v)
	var ic := _CardIcon.new()
	ic.kind = str(c.icon)
	ic.custom_minimum_size = Vector2(0, 70)
	v.add_child(ic)
	var n := Ui.label(str(c.name), 20, Color(0.98, 0.85, 0.55))
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(n)
	var k := Ui.label(str(c.kind), 11, Color(0.45, 0.7, 1.0))
	k.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(k)
	var d := Ui.label(str(c.desc), 13, Color(0.95, 0.93, 0.88))
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	d.custom_minimum_size = Vector2(280, 100)
	d.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(d)
	var parts := ["%s Münzen" % Ui.fmt(int(offer.coins))]
	for key in offer.need:
		parts.append(need_text(key, int(offer.need[key])))
	var price := Ui.label(" + ".join(parts), 14, Color(0.98, 0.85, 0.55))
	price.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	price.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	price.custom_minimum_size.x = 280
	v.add_child(price)
	if active:
		var miss := world.state.trader_missing()
		var lines := []
		for key in offer.need:
			lines.append("%s: %s / %s" % [need_noun(key), need_amount(key, int(world.state.trader.got.get(key, 0))), need_amount(key, int(offer.need[key]))])
		var st := Ui.label("ANGENOMMEN · bring zum Kai:\n" + "\n".join(lines) if not miss.is_empty() else "ANGENOMMEN", 13, Color(0.6, 0.9, 0.5))
		st.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(st)
	else:
		var other_active := int(world.state.trader.active) >= 0
		var acc := Ui.button("ANNEHMEN", func(): world.req_trade.rpc_id(1, i, true), 280)
		acc.disabled = other_active or world.state.coins < int(offer.coins)
		v.add_child(acc)
		v.add_child(Ui.button("VERWERFEN", func(): world.req_trade.rpc_id(1, i, false), 280))
	return pc

func close_menu() -> void:
	hud.set_menu(false)
	queue_free()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") or event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		close_menu()

## Einfaches gezeichnetes Kartenbild: Handschuh, Buch oder Obelisk.
class _CardIcon extends Control:
	var kind := ""
	func _draw() -> void:
		var c := size * 0.5
		var gold := Color(0.95, 0.76, 0.25)
		var blue := Color(0.2, 0.45, 0.85)
		match kind:
			"gloves":
				draw_rect(Rect2(c.x - 16, c.y - 8, 32, 34), gold)
				draw_circle(c + Vector2(0, -12), 18, gold)
				draw_circle(c + Vector2(20, 0), 8, gold)
				draw_circle(c + Vector2(0, 4), 6, blue)
			"book":
				draw_rect(Rect2(c.x - 26, c.y - 22, 52, 44), Color(0.55, 0.3, 0.15))
				draw_rect(Rect2(c.x - 22, c.y - 18, 44, 36), Color(0.95, 0.88, 0.7))
				draw_circle(c, 9, gold)
			"obelisk":
				var pts := PackedVector2Array([c + Vector2(-8, 30), c + Vector2(8, 30), c + Vector2(5, -20), c + Vector2(0, -30), c + Vector2(-5, -20)])
				draw_colored_polygon(pts, Color(0.86, 0.74, 0.52))
				draw_colored_polygon(PackedVector2Array([c + Vector2(5, -20), c + Vector2(0, -30), c + Vector2(-5, -20)]), gold)
			"linen":   # Hand mit Leinenbinden
				var linen := Color(0.95, 0.92, 0.84)
				draw_rect(Rect2(c.x - 14, c.y - 6, 28, 30), linen)
				for i in 4:
					draw_rect(Rect2(c.x - 14 + i * 7, c.y - 26, 6, 22), linen)
				draw_circle(c + Vector2(18, 4), 6, linen)
				for i in 4:
					draw_line(c + Vector2(-14, -2 + i * 7), c + Vector2(14, 2 + i * 7), Color(0.7, 0.65, 0.55), 1.5)
			"weights":   # Hantel aus zwei Bronzescheiben
				var bronze := Color(0.72, 0.45, 0.2)
				draw_line(c + Vector2(-30, 0), c + Vector2(30, 0), Color(0.5, 0.4, 0.3), 5)
				draw_rect(Rect2(c.x - 26, c.y - 18, 12, 36), bronze)
				draw_rect(Rect2(c.x + 14, c.y - 18, 12, 36), bronze)
			"shoes":   # geflochtene Sohle mit Riemen
				var reed := Color(0.85, 0.75, 0.45)
				draw_colored_polygon(PackedVector2Array([c + Vector2(-30, 10), c + Vector2(26, 6), c + Vector2(32, 16), c + Vector2(-30, 20)]), reed)
				for i in 6:
					draw_line(c + Vector2(-26 + i * 10, 10), c + Vector2(-26 + i * 10, 19), Color(0.6, 0.5, 0.28), 1.5)
				draw_arc(c + Vector2(4, 8), 14, PI, TAU, 12, Color(0.45, 0.28, 0.15), 3)
			"ibis":   # Schreibpalette mit Binse – Segen fürs Lernen
				draw_rect(Rect2(c.x - 30, c.y - 12, 60, 22), Color(0.82, 0.7, 0.5))
				draw_circle(c + Vector2(-20, -1), 4, Color(0.15, 0.12, 0.1))
				draw_circle(c + Vector2(-10, -1), 4, Color(0.75, 0.2, 0.15))
				draw_line(c + Vector2(-4, 24), c + Vector2(26, -26), Color(0.55, 0.4, 0.2), 3)
				draw_circle(c + Vector2(0, -22), 6, blue)
			"wave":   # Wellenlinien und Pfeil – Bänder schneller
				var water := Color(0.4, 0.65, 0.9)
				for row in 3:
					var pts := PackedVector2Array()
					for i in 13:
						pts.append(c + Vector2(-30 + i * 5, -14 + row * 12 + sin(i * 1.2) * 3))
					draw_polyline(pts, water, 3)
				draw_colored_polygon(PackedVector2Array([c + Vector2(26, -8), c + Vector2(38, 0), c + Vector2(26, 8)]), gold)
			"sun":   # Sonnenscheibe mit Strahlen
				for i in 12:
					var a := TAU * i / 12.0
					draw_line(c + Vector2(cos(a), sin(a)) * 20, c + Vector2(cos(a), sin(a)) * 32, gold, 3)
				draw_circle(c, 17, Color(0.98, 0.6, 0.15))
			"grain":   # Ähre
				var ear := Color(0.85, 0.74, 0.48)
				draw_line(c + Vector2(0, 32), c + Vector2(0, -30), Color(0.6, 0.55, 0.3), 2)
				for i in 5:
					draw_circle(c + Vector2(-6, -24 + i * 9), 5, ear)
					draw_circle(c + Vector2(6, -20 + i * 9), 5, ear)
			"milk":   # Tonkrug mit weißem Rand
				draw_circle(c + Vector2(0, 8), 20, Color(0.7, 0.45, 0.3))
				draw_rect(Rect2(c.x - 9, c.y - 26, 18, 20), Color(0.7, 0.45, 0.3))
				draw_rect(Rect2(c.x - 11, c.y - 28, 22, 5), Color(0.96, 0.95, 0.9))
			"crate":   # Holzkiste mit drei grünen Flaschen
				var green := Color(0.25, 0.55, 0.35)
				for i in 3:
					var x := c.x - 18 + i * 18
					draw_rect(Rect2(x - 6, c.y - 18, 12, 24), green)
					draw_rect(Rect2(x - 3, c.y - 28, 6, 10), green)
					draw_rect(Rect2(x - 3, c.y - 31, 6, 4), Color(0.6, 0.45, 0.28))
				draw_rect(Rect2(c.x - 32, c.y, 64, 26), Color(0.62, 0.42, 0.24))
				for i in 2:
					draw_line(Vector2(c.x - 32, c.y + 9 + i * 9), Vector2(c.x + 32, c.y + 9 + i * 9), Color(0.42, 0.28, 0.16), 2)
			"syrup":   # Topf mit goldenem Sirup
				draw_rect(Rect2(c.x - 22, c.y - 10, 44, 34), Color(0.6, 0.4, 0.28))
				draw_rect(Rect2(c.x - 20, c.y - 14, 40, 8), Color(0.96, 0.8, 0.18))
				draw_circle(c + Vector2(10, -2), 4, Color(0.96, 0.8, 0.18))
			"honey":   # Tontopf mit Honig und Holzlöffel
				draw_rect(Rect2(c.x - 22, c.y - 8, 44, 32), Color(0.55, 0.36, 0.24))
				draw_rect(Rect2(c.x - 24, c.y - 12, 48, 7), Color(0.88, 0.58, 0.12))
				draw_line(c + Vector2(6, -12), c + Vector2(20, -30), Color(0.7, 0.5, 0.3), 3)
				draw_circle(c + Vector2(21, -31), 5, Color(0.88, 0.58, 0.12))
			"onion":   # 0.9.122: violette Zwiebel und roter Rettich mit grünem Kraut
				draw_line(c + Vector2(-10, -14), c + Vector2(-14, -34), Color(0.35, 0.6, 0.25), 3)
				draw_line(c + Vector2(-10, -14), c + Vector2(-4, -32), Color(0.35, 0.6, 0.25), 3)
				draw_circle(c + Vector2(-10, 4), 18, Color(0.62, 0.38, 0.62))
				draw_line(c + Vector2(14, -6), c + Vector2(22, -30), Color(0.35, 0.6, 0.25), 3)
				draw_circle(c + Vector2(14, 8), 12, Color(0.82, 0.22, 0.28))
				draw_colored_polygon(PackedVector2Array([c + Vector2(6, 14), c + Vector2(22, 14), c + Vector2(14, 32)]), Color(0.95, 0.92, 0.88))
			"shabti_gold":   # Tonfigur → Pfeil → Goldfigur
				for side in [[-22.0, Cfg.SHABTI_TIER_COLORS[0]], [22.0, gold]]:
					var x: float = side[0]
					draw_rect(Rect2(c.x + x - 8, c.y - 12, 16, 34), side[1])
					draw_circle(c + Vector2(x, -18), 8, side[1])
				draw_colored_polygon(PackedVector2Array([c + Vector2(-6, -4), c + Vector2(6, 4), c + Vector2(-6, 12)]), blue)
			"gong":   # Holzrahmen mit Bronzescheibe
				var wood := Color(0.45, 0.28, 0.15)
				draw_rect(Rect2(c.x - 30, c.y - 30, 6, 60), wood)
				draw_rect(Rect2(c.x + 24, c.y - 30, 6, 60), wood)
				draw_rect(Rect2(c.x - 30, c.y - 32, 60, 6), wood)
				draw_circle(c + Vector2(0, 4), 18, Color(0.8, 0.55, 0.2))
				draw_circle(c + Vector2(0, 4), 7, gold)
