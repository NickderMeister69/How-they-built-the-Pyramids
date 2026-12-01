class_name PlansMenu
extends Control
## Baupläne (Hammer + RMB). Tabs mit Q/E wechseln, mit F suchen – wie im Original dokumentiert.
## Auswahl eines Plans startet den Platzierungsmodus (Vorschau, R drehen, LMB bauen).

var world: World
var hud: HUD
var _tab := 0
var _tabbar: TabBar
var _list: VBoxContainer
var _search: LineEdit

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = Ui.theme()
	hud.set_menu(true)
	var cc := Ui.overlay(self)
	var v := Ui.panel(cc, "Baupläne")
	v.custom_minimum_size = Vector2(640, 0)
	var top := HBoxContainer.new()
	v.add_child(top)
	_tabbar = TabBar.new()
	for t in Cfg.PLAN_TABS:
		_tabbar.add_tab(t)
	_tabbar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tabbar.tab_changed.connect(func(i): _tab = i; _refresh())
	top.add_child(_tabbar)
	top.add_child(Ui.label("Q/E Tab · F Suche", 14))
	_search = LineEdit.new()
	_search.placeholder_text = "Suchen …"
	_search.visible = false
	_search.text_changed.connect(func(_t): _refresh())
	v.add_child(_search)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 6)
	v.add_child(_list)
	v.add_child(Ui.button("Schließen [Esc]", close, 620))
	world.coins_changed.connect(func(_c): _refresh())
	_refresh()

func _refresh() -> void:
	for c in _list.get_children():
		c.queue_free()
	var q := _search.text.strip_edges().to_lower()
	for id in Cfg.PLANS:
		var p: Dictionary = Cfg.PLANS[id]
		if q == "" and int(p.tab) != _tab:
			continue
		if q != "" and not str(p.name).to_lower().contains(q):
			continue
		var price := Cfg.plan_price(id, int(world.state.plans_bought.get(id, 0)))
		var locked := world.state.placed_count < int(p.unlock)
		var row := HBoxContainer.new()
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_child(Ui.label(str(p.name), 22))
		var d := Ui.label(("Freischaltung ab %s Ziegeln" % Ui.fmt(int(p.unlock))) if locked else str(p.desc), 15)
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		d.custom_minimum_size.x = 380
		info.add_child(d)
		row.add_child(info)
		var pid: String = id
		var b := Ui.button("● %s" % Ui.fmt(price), func(): _choose(pid), 150)
		b.disabled = locked or world.state.coins < price
		row.add_child(b)
		_list.add_child(row)
	if _list.get_child_count() == 0:
		_list.add_child(Ui.label("Keine Baupläne gefunden."))

func _choose(id: String) -> void:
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
	if event.is_action_pressed("pause") or event.is_action_pressed("secondary"):
		get_viewport().set_input_as_handled()
		close()
	elif event.is_action_pressed("tab_switch"):
		_tabbar.current_tab = posmod(_tabbar.current_tab - 1, _tabbar.tab_count)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("interact"):
		_tabbar.current_tab = posmod(_tabbar.current_tab + 1, _tabbar.tab_count)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("inspect"):
		_search.visible = true
		_search.grab_focus()
		get_viewport().set_input_as_handled()
