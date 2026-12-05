class_name BasarMenu
extends Control
## Ziegelbasar [V]: TEAM-VERBESSERUNGEN (Teamkasse) und PERSÖNLICHE UPGRADES als Kartenreihen.

var world: World
var hud: HUD
var _team_row: HBoxContainer
var _pers_row: HBoxContainer
var _coins: Label

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = Ui.theme()
	hud.set_menu(true)
	var cc := Ui.overlay(self)
	var pc := PanelContainer.new()
	pc.custom_minimum_size = Vector2(1240, 0)
	cc.add_child(pc)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	pc.add_child(v)
	var head := HBoxContainer.new()
	v.add_child(head)
	var close := Ui.button("✕", close_menu, 44)
	head.add_child(close)
	var title := Ui.label("ZIEGELBASAR", 40)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.add_child(title)
	var cb := PanelContainer.new()
	var ch := HBoxContainer.new()
	cb.add_child(ch)
	ch.add_child(HUD._icon("coin", 36))
	_coins = Ui.label("0", 26)
	ch.add_child(_coins)
	cb.custom_minimum_size = Vector2(170, 0)
	head.add_child(cb)
	v.add_child(_section("TEAM-VERBESSERUNGEN", "wirkt für alle · die Teamkasse zahlt"))
	_team_row = HBoxContainer.new()
	_team_row.add_theme_constant_override("separation", 12)
	v.add_child(_team_row)
	v.add_child(_section("PERSÖNLICHE UPGRADES", "nur für dich · Gebäude kommen vom Hammer [B]"))
	_pers_row = HBoxContainer.new()
	_pers_row.add_theme_constant_override("separation", 12)
	v.add_child(_pers_row)
	world.coins_changed.connect(func(_c): _refresh())
	world.inventory_changed.connect(_refresh)
	_refresh()

func _section(title: String, sub: String) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_child(Ui.label(title, 22))
	var s := Ui.label(sub, 13, Color(0.45, 0.35, 0.25))
	s.size_flags_vertical = Control.SIZE_SHRINK_END
	h.add_child(s)
	return h

func _refresh() -> void:
	if not is_inside_tree():
		return
	_coins.text = Ui.fmt(world.state.coins)
	for c in _team_row.get_children():
		c.queue_free()
	for c in _pers_row.get_children():
		c.queue_free()
	for id in Cfg.TEAM_UPGRADES:
		_team_row.add_child(_card("team", id, Cfg.TEAM_UPGRADES[id], world.state.team_lvl(id), "TEAM-VERBESSERUNG"))
	for id in Cfg.PERSONAL_UPGRADES:
		_pers_row.add_child(_card("pers", id, Cfg.PERSONAL_UPGRADES[id], world.state.pers_lvl(world.my_name(), id), "DEINS"))

func _card(kind: String, id: String, u: Dictionary, lvl: int, tag: String) -> PanelContainer:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", Ui.dark_box(0.92))
	pc.custom_minimum_size = Vector2(230, 230)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	pc.add_child(v)
	var maxed := lvl >= int(u.max)
	var shown := mini(lvl + 1, int(u.max))
	var name := str(u.name)
	if int(u.max) > 2 and not id in ["amphore", "bronzehanteln"]:
		name += " " + Cfg.ROMAN[shown]
	var t := Ui.label(name, 19, Color(0.98, 0.85, 0.55))
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var lock := 0 if maxed else Cfg.upgrade_unlock(u, lvl)
	var locked := world.state.placed_count < lock
	if maxed or locked:   # [V vG 0:07:12, vT 1:00:38] ausgeschöpfte und gesperrte Karten grau
		pc.modulate = Color(0.62, 0.62, 0.62)
	var lt := Ui.label("%s · Stufe %d/%d%s" % [tag, lvl, int(u.max), " · MAXIMUM" if maxed else ""], 11, Color(0.45, 0.7, 1.0))
	lt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(lt)
	var val = u.vals[shown]
	var d := Ui.label(str(u.text) % [_val(val)], 14, Color(0.95, 0.93, 0.88))
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	d.custom_minimum_size = Vector2(210, 90)
	d.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(d)
	if locked:
		var ll := Ui.label("Freigeschaltet bei %s Ziegeln" % Ui.fmt(lock), 12, Color(0.9, 0.85, 0.75))
		ll.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(ll)
		var pb := ProgressBar.new()
		pb.show_percentage = false
		pb.custom_minimum_size = Vector2(200, 6)
		pb.max_value = lock
		pb.value = world.state.placed_count
		v.add_child(pb)
		return pc
	var cost := 0 if maxed else int(u.costs[lvl])
	var done := "MAXIMUM" if kind == "team" else "IM BESITZ"
	var b := Ui.button(done if maxed else "KAUFEN %s" % Ui.fmt(cost), func(): world.req_buy_upgrade.rpc_id(1, kind, id), 210)
	b.disabled = maxed or world.state.coins < cost
	v.add_child(b)
	return pc

static func _val(v) -> String:
	if typeof(v) == TYPE_FLOAT and absf(v - round(v)) > 0.01:
		return str(v).replace(".", ",")
	return str(int(v))

func close_menu() -> void:
	hud.set_menu(false)
	queue_free()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") or event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		close_menu()
