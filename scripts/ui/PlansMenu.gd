class_name PlansMenu
extends Control
## BAUPLÄNE [V]: Suchfeld und Kategorien links, Kartenraster rechts, Beschreibung und Tastenhilfe unten.
## [1–0] Karte wählen · [Q] [E] / Pfeile wechseln Reiter · [F] suchen, [Enter] nimmt die erste · [Rechtsklick] / [Esc] schließen

var world: World
var hud: HUD
static var recent: Array[String] = []
var _cat := "ton"
var _cats: Array = []
var _cat_buttons := {}
var _grid: GridContainer
var _cat_title: Label
var _desc: Label
var _search: LineEdit
var _coins: Label
var _shown: Array[String] = []
var _panel: PanelContainer
## Höhe des Kartenbereichs (zwei Kartenreihen); mehr Karten werden gescrollt.
const GRID_HEIGHT := 460.0
const DESC_HEIGHT := 48.0
## Feste Kartenbreite: kein Text darin darf breiter werden (sonst wächst das Fenster je nach Suchtreffern).
const CARD_W := 160.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = Ui.theme()
	hud.set_menu(true)
	# Nur Kategorien mit funktionierenden Bauplänen anzeigen (keine leeren Menüs).
	for c in Cfg.CATEGORIES:
		if c[0] == "recent" or _items_in(c[0]).size() > 0:
			_cats.append(c)
	var cc := Ui.overlay(self)
	var pc := PanelContainer.new()
	pc.custom_minimum_size = Vector2(1180, 660)
	cc.add_child(pc)
	_panel = pc
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	pc.add_child(v)
	var head := HBoxContainer.new()
	v.add_child(head)
	head.add_child(Ui.button("✕", close, 44))
	var tv := VBoxContainer.new()
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(tv)
	var t := Ui.label("BAUPLÄNE", 40)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tv.add_child(t)
	var st := Ui.label("Baumeisterhammer · Linksklick setzt den Bau ans Fadenkreuz · die Teamkasse zahlt", 13, Color(0.45, 0.35, 0.25))
	st.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tv.add_child(st)
	var cb := PanelContainer.new()
	cb.custom_minimum_size = Vector2(170, 0)
	var ch := HBoxContainer.new()
	cb.add_child(ch)
	ch.add_child(HUD._icon("coin", 36))
	_coins = Ui.label("0", 26)
	ch.add_child(_coins)
	head.add_child(cb)
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 14)
	v.add_child(body)
	var left := VBoxContainer.new()
	left.custom_minimum_size.x = 230
	left.add_theme_constant_override("separation", 6)
	body.add_child(left)
	_search = LineEdit.new()
	_search.placeholder_text = "Suchen … [F]"
	_search.text_changed.connect(func(_x): _refresh())
	_search.text_submitted.connect(func(_x):
		if _shown.size() > 0:
			_choose(_shown[0]))
	left.add_child(_search)
	for c in _cats:
		var cid: String = c[0]
		var n := _items_in(cid).size()
		var b := Ui.button("%s  %d" % [c[1], n], func(): _set_cat(cid), 230)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		left.add_child(b)
		_cat_buttons[cid] = b
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(right)
	_cat_title = Ui.label("", 26)
	right.add_child(_cat_title)
	var line := ColorRect.new()
	line.color = Color(0.8, 0.6, 0.3)
	line.custom_minimum_size = Vector2(0, 2)
	right.add_child(line)
	# 0.9.9: fester Kartenbereich mit Scrollleiste – sonst wuchs und schrumpfte das Fenster beim Suchen
	# mit der Zahl der Treffer (Rückmeldung von Nick).
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, GRID_HEIGHT)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right.add_child(scroll)
	_grid = GridContainer.new()
	_grid.columns = 5
	_grid.add_theme_constant_override("h_separation", 12)
	_grid.add_theme_constant_override("v_separation", 12)
	scroll.add_child(_grid)
	_desc = Ui.label("Wähl einen Bauplan, dann baut ein Linksklick ihn dort, wo du hinzielst. Die Kosten gehen von der Teamkasse ab. Fahr über eine Karte, um mehr zu lesen.", 15)
	_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_desc.custom_minimum_size = Vector2(1100, DESC_HEIGHT)
	_desc.max_lines_visible = 2
	_desc.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	v.add_child(_desc)
	var foot := Ui.label("[1–0] Karte · [Q] [E] / Pfeiltasten: Reiter · [F] Suche, [Enter] wählt den ersten Treffer · [Rechtsklick] / [Esc] zurück", 12, Color(0.5, 0.4, 0.3))
	foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(foot)
	world.coins_changed.connect(func(_c): _refresh())
	if recent.size() > 0:
		_cat = "recent"
	_refresh()

func _items_in(cat: String) -> Array[String]:
	var out: Array[String] = []
	if cat == "recent":
		for r in recent:
			out.append(r)
		return out
	for id in Cfg.PLANS:
		if (Cfg.PLANS[id].cat == cat or Cfg.PLANS[id].get("also", "") == cat) and _visible(id):
			out.append(id)
	return out

## Versteckte Pläne (Nil-Kai) nie zeigen; Händler-Baupläne erst, wenn das Team sie gekauft hat.
func _visible(id: String) -> bool:
	return not Cfg.PLANS[id].get("hidden", false) and world.state.plan_available(id)

func _cat_name(cat: String) -> String:
	for c in Cfg.CATEGORIES:
		if c[0] == cat:
			return c[1]
	return cat

func _set_cat(cat: String) -> void:
	_cat = cat
	_search.text = ""
	_refresh()

func _refresh() -> void:
	if not is_inside_tree():
		return
	_coins.text = Ui.fmt(world.state.coins)
	for cid in _cat_buttons:
		_cat_buttons[cid].modulate = Color(1.15, 1.05, 0.85) if cid == _cat else Color(1, 1, 1)
	for c in _grid.get_children():
		_grid.remove_child(c)   # sofort raus, nicht erst am Bildende (sonst kurz doppelt so viele Karten)
		c.queue_free()
	var q := _search.text.strip_edges().to_lower()
	_shown.clear()
	if q != "":
		_cat_title.text = "Suche: " + _search.text
		for id in Cfg.PLANS:
			if _visible(id) and (str(Cfg.PLANS[id].name).to_lower().contains(q) or str(Cfg.PLANS[id].short).to_lower().contains(q)):
				_shown.append(id)
	else:
		_cat_title.text = _cat_name(_cat)
		_shown = _items_in(_cat)
	for i in _shown.size():
		_grid.add_child(_card(i, _shown[i]))
	if _shown.is_empty():
		_grid.add_child(Ui.label("Keine Baupläne." if q != "" else "Noch nichts gebaut.", 16))

func _card(i: int, id: String) -> PanelContainer:
	var p: Dictionary = Cfg.PLANS[id]
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", Ui.dark_box(0.92))
	pc.custom_minimum_size = Vector2(CARD_W, 220)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	pc.add_child(v)
	var top := HBoxContainer.new()
	v.add_child(top)
	top.add_child(Ui.key_badge(str((i + 1) % 10)))
	var tag := Ui.label(_cat_name(str(p.cat)).to_upper(), 10, Color(0.98, 0.8, 0.45))
	tag.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS   # 0.9.9: Karten bleiben gleich breit
	top.add_child(tag)
	var name := Ui.label(str(p.name), 17, Color(0.98, 0.88, 0.62))
	name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(name)
	if PlanIcon.has_icon(id):   # A-016: eigenes, gezeichnetes Bild
		var ic := PlanIcon.new()
		ic.plan = id
		ic.custom_minimum_size = Vector2(0, 56)
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(ic)
	var s := Ui.label(str(p.short), 12, Color(0.92, 0.9, 0.85))
	s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	s.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(s)
	var locked := world.state.placed_count < int(p.unlock)
	var owned := int(world.state.plans_bought.get(id, 0))
	if locked:
		var l := Ui.label("Freigeschaltet bei %s Ziegeln" % Ui.fmt(int(p.unlock)), 11, Color(0.9, 0.85, 0.75))
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(l)
		var pb := ProgressBar.new()
		pb.show_percentage = false
		pb.custom_minimum_size = Vector2(140, 6)
		pb.max_value = int(p.unlock)
		pb.value = world.state.placed_count
		v.add_child(pb)
	elif p.get("unique", false) and owned > 0:
		v.add_child(Ui.label("Bereits gebaut", 13, Color(0.6, 0.85, 0.5)))
	else:
		var price := Cfg.plan_price(id, owned)
		var b := Ui.button(("WÄHLEN · %s pro Stück" % Ui.fmt(price)) if id in Cfg.BELT_KINDS else ("BAUEN %s" % Ui.fmt(price)), func(): _choose(id), 140)
		b.disabled = world.state.coins < price
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # 0.9.9: lange Preise umbrechen statt die Karte zu verbreitern
		b.custom_minimum_size.x = 0
		v.add_child(b)
	pc.mouse_entered.connect(func(): _desc.text = "%s (%s) — %s" % [p.name, _cat_name(str(p.cat)), p.desc])
	pc.mouse_filter = Control.MOUSE_FILTER_PASS
	return pc

func _choose(id: String) -> void:
	var p: Dictionary = Cfg.PLANS[id]
	if world.state.placed_count < int(p.unlock) or (p.get("unique", false) and not p.get("tool", false) and int(world.state.plans_bought.get(id, 0)) > 0):
		Sfx.play("error")
		return
	recent.erase(id)
	recent.push_front(id)
	if recent.size() > 8:
		recent.pop_back()
	world.local_player.interaction.start_build(id)
	close()

func close() -> void:
	hud.set_menu(false)
	queue_free()

func _unhandled_input(event: InputEvent) -> void:
	if _search.has_focus():
		if event.is_action_pressed("pause"):
			_search.release_focus()
			get_viewport().set_input_as_handled()
		return
	var idx := _cats.map(func(c): return c[0]).find(_cat)
	if event.is_action_pressed("pause") or event.is_action_pressed("secondary"):
		get_viewport().set_input_as_handled()
		close()
	elif event.is_action_pressed("tab_switch") or (event is InputEventKey and event.pressed and event.keycode == KEY_UP):
		_set_cat(_cats[posmod(idx - 1, _cats.size())][0])
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("interact") or (event is InputEventKey and event.pressed and event.keycode == KEY_DOWN):
		_set_cat(_cats[posmod(idx + 1, _cats.size())][0])
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("inspect"):
		_search.grab_focus()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and event.keycode >= KEY_0 and event.keycode <= KEY_9:
		var n: int = (int(event.keycode) - KEY_0 + 9) % 10
		if n < _shown.size():
			_choose(_shown[n])
		get_viewport().set_input_as_handled()
