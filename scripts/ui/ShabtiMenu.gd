class_name ShabtiMenu
extends Control
## Shabti-Markt (3 Angebote) und SHABTI-PROFIL [V v3 28:50]:
## Name · "FAIENCE SHABTI · IM ANGEBOT" · JETZT · WERTE · EIGENSCHAFTEN · AM BESTEN IN · KAUFEN / SCHLIESSEN.

var world: World
var hud: HUD
var mode := "market"     # "market" | "profile"
var sid := -1            # Profil eines eigenen Shabti
var offer_idx := -1      # Profil eines Angebots
var _body: VBoxContainer
var _coins: Label
var _name_edit: LineEdit

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = Ui.theme()
	hud.set_menu(true)
	var cc := Ui.overlay(self)
	var pc := PanelContainer.new()
	pc.custom_minimum_size = Vector2(1100 if mode == "market" else 640, 0)
	cc.add_child(pc)
	_body = VBoxContainer.new()
	_body.add_theme_constant_override("separation", 10)
	pc.add_child(_body)
	world.coins_changed.connect(func(_c): _refresh())
	world.inventory_changed.connect(_refresh)
	_refresh()

func _head(title: String) -> void:
	var head := HBoxContainer.new()
	_body.add_child(head)
	head.add_child(Ui.button("✕", close_menu, 44))
	var t := Ui.label(title, 36)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.add_child(t)
	var cb := PanelContainer.new()
	var ch := HBoxContainer.new()
	cb.add_child(ch)
	ch.add_child(HUD._icon("coin", 32))
	_coins = Ui.label(Ui.fmt(world.state.coins), 24)
	ch.add_child(_coins)
	cb.custom_minimum_size = Vector2(160, 0)
	head.add_child(cb)

func _refresh() -> void:
	if not is_inside_tree():
		return
	if is_instance_valid(_name_edit) and _name_edit.has_focus():
		return   # beim Tippen des Namens nicht neu aufbauen
	_name_edit = null
	for c in _body.get_children():
		c.queue_free()
	if mode == "market":
		_build_market()
	else:
		_build_profile()

# --- Markt ------------------------------------------------------------------------
func _build_market() -> void:
	var ws := world.state
	_head("SHABTI-MARKT")
	if ws.placed_count < Cfg.SHABTI_MARKET_UNLOCK:
		var l := Ui.label("Öffnet bei %s Ziegeln · noch %s" % [Ui.fmt(Cfg.SHABTI_MARKET_UNLOCK), Ui.fmt(Cfg.SHABTI_MARKET_UNLOCK - ws.placed_count)], 22)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_body.add_child(l)
	var sub := Ui.label("Shabti arbeiten für das ganze Team · Lohn pro Minute aus der Teamkasse · leere Kasse = Streik", 14, Color(0.45, 0.35, 0.25))
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_body.add_child(sub)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	_body.add_child(row)
	for i in ws.offers.size():
		row.add_child(_offer_card(i, ws.offers[i]))
	var rr := HBoxContainer.new()
	rr.alignment = BoxContainer.ALIGNMENT_CENTER
	rr.add_theme_constant_override("separation", 12)
	_body.add_child(rr)
	var gc := ShabtiSim.gong_cost(ws)
	var rb := Ui.button(("GONG · %s Münzen" % Ui.fmt(gc)) if gc > 0 else "GONG · gratis", func(): world.req_shabti_gong.rpc_id(1), 260)
	rb.disabled = ws.coins < gc or ws.placed_count < Cfg.SHABTI_MARKET_UNLOCK
	rb.tooltip_text = "Sofort drei neue Gesichter · jedes Läuten kostet mehr"
	rr.add_child(rb)
	var nx := Ui.label("Neue Gesichter in %s · jeder Shabti kann eine Sache besonders gut (★)" % TraderMenu._mmss(Cfg.SHABTI_OFFER_REFRESH - ws.offer_t), 13, Color(0.45, 0.35, 0.25))
	rr.add_child(nx)
	var team := Ui.label("Euer Team: %d Shabti · Lohn %s Münzen / Minute · jeder Kauf macht die nächsten %d %% teurer" % [ws.shabti.size(), Ui.fmt(ShabtiSim.wage_total(ws)), int(round((Cfg.SHABTI_PRICE_GROWTH - 1.0) * 100.0))], 16)
	team.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_body.add_child(team)
	var foot := Ui.label("Gekaufte Shabti landen gleich in deinen Armen · Linksklick auf Arbeitsposten oder Gebäude setzt sie ein · Q abstellen · am Stand: Linksklick auf eine Figur kauft, F zeigt ihr Profil", 13, Color(0.45, 0.35, 0.25))
	foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_body.add_child(foot)

func _offer_card(i: int, o: Dictionary) -> PanelContainer:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", Ui.dark_box(0.92))
	pc.custom_minimum_size = Vector2(320, 330)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	pc.add_child(v)
	if ShabtiSim.is_sold(o):
		# verkaufter Platz bleibt bis zur Erneuerung leer [V v2 0:10:27]
		var sl := Ui.label("VERKAUFT\n%s · an %s" % [o.name, o.by], 20, Color(0.8, 0.78, 0.72))
		sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sl.size_flags_vertical = Control.SIZE_EXPAND_FILL
		sl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		v.add_child(sl)
		return pc
	var n := Ui.label(str(o.name), 26, Cfg.SHABTI_TIER_COLORS[int(o.tier)].lightened(0.45))
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(n)
	var tier := Ui.label("%s-SHABTI · %s" % [str(Cfg.SHABTI_TIERS[int(o.tier)]).to_upper(), Ui.fmt(int(o.price))], 13, Cfg.SHABTI_TIER_COLORS[int(o.tier)].lightened(0.35))
	tier.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(tier)
	v.add_child(_stats_grid(o, false))
	for t in o.traits:
		v.add_child(_trait_line(t))
	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(sp)
	var wl := Ui.label("Lohn %d / Minute" % ShabtiSim.wage(o), 13, Color(0.8, 0.75, 0.65))
	wl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(wl)
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(h)
	h.add_child(Ui.button("PROFIL", func(): _open_offer(i), 110))
	var b := Ui.button("KAUFEN %s" % Ui.fmt(int(o.price)), func(): world.req_shabti_buy.rpc_id(1, i), 170)
	b.disabled = world.state.coins < int(o.price) or world.state.placed_count < Cfg.SHABTI_MARKET_UNLOCK
	h.add_child(b)
	return pc

func _open_offer(i: int) -> void:
	mode = "profile"
	offer_idx = i
	_refresh()

# --- Profil -----------------------------------------------------------------------
func _build_profile() -> void:
	var ws := world.state
	var sh: Dictionary
	var on_offer := offer_idx >= 0
	if on_offer:
		if offer_idx >= ws.offers.size() or ShabtiSim.is_sold(ws.offers[offer_idx]):
			close_menu()
			return
		sh = ws.offers[offer_idx]
	else:
		if not ws.shabti.has(sid):
			close_menu()
			return
		sh = ws.shabti[sid]
	_head("SHABTI-PROFIL")
	if on_offer:
		var n := Ui.label(str(sh.name), 34, Color(0.55, 0.32, 0.12))
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_body.add_child(n)
	else:
		# Umbenennen [V v2 0:10:36]: Eingabe mit Enter oder Knopf
		var nr := HBoxContainer.new()
		nr.alignment = BoxContainer.ALIGNMENT_CENTER
		var le := LineEdit.new()
		le.text = str(sh.name)
		le.max_length = Cfg.SHABTI_NAME_MAX
		le.custom_minimum_size = Vector2(300, 0)
		le.alignment = HORIZONTAL_ALIGNMENT_CENTER
		le.add_theme_font_size_override("font_size", 28)
		le.text_submitted.connect(func(tx): le.release_focus(); world.req_shabti_rename.rpc_id(1, sid, tx))
		_name_edit = le
		nr.add_child(le)
		nr.add_child(Ui.button("UMBENENNEN", func(): world.req_shabti_rename.rpc_id(1, sid, le.text), 170))
		_body.add_child(nr)
	var tl := Ui.label("%s SHABTI · %s" % [str(Cfg.SHABTI_TIERS[int(sh.tier)]).to_upper(), "IM ANGEBOT" if on_offer else "IM TEAM"], 14, Cfg.SHABTI_TIER_COLORS[int(sh.tier)])
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_body.add_child(tl)
	if not on_offer and int(sh.get("no", 0)) > 0:
		# [V vT 0:19:52 „#N · von X für P gekauft“] – Text eigen
		var bl := Ui.label("#%d · %s für %s Münzen angeworben" % [int(sh.no), "von " + str(sh.by) if str(sh.get("by", "")) != "" else "vom Team", Ui.fmt(int(sh.get("paid", 0)))], 13, Color(0.45, 0.35, 0.25))
		bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_body.add_child(bl)
	_body.add_child(_section("JETZT"))
	var now := "Wartet auf dem Markt auf einen Käufer" if on_offer else ("Streik – die Teamkasse ist leer" if bool(sh.get("strike", false)) else str(sh.status))
	var nl := Ui.label(now, 16)
	nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.add_child(nl)
	_body.add_child(_section("WERTE"))
	var box := PanelContainer.new()
	box.add_theme_stylebox_override("panel", Ui.dark_box(0.9))
	box.add_child(_stats_grid(sh, not on_offer))
	_body.add_child(box)
	var hint := Ui.label("Stärke wächst an der Hantelbank, Tempo auf dem Laufband, der Rest mit der Arbeit.", 12, Color(0.45, 0.35, 0.25))
	_body.add_child(hint)
	_body.add_child(_section("EIGENSCHAFTEN"))
	if (sh.traits as Array).is_empty():
		_body.add_child(Ui.label("Keine besonderen Eigenschaften", 14, Color(0.45, 0.35, 0.25)))
	for t in sh.traits:
		var tb := PanelContainer.new()
		tb.add_theme_stylebox_override("panel", Ui.dark_box(0.9))
		tb.add_child(_trait_line(t))
		_body.add_child(tb)
	_body.add_child(_section("AM BESTEN IN"))
	var best := HBoxContainer.new()
	best.add_theme_constant_override("separation", 18)
	for a in ShabtiSim.aptitudes(sh).slice(0, 3):
		best.add_child(Ui.label("%s %d %%" % [a[0], a[1]], 16))
	_body.add_child(best)
	_body.add_child(Ui.label("Lohn %d Münzen / Minute" % ShabtiSim.wage(sh), 14, Color(0.45, 0.35, 0.25)))
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 12)
	_body.add_child(h)
	if on_offer:
		var b := Ui.button("KAUFEN %s" % Ui.fmt(int(sh.price)), _buy_offer, 200)
		b.disabled = ws.coins < int(sh.price) or ws.placed_count < Cfg.SHABTI_MARKET_UNLOCK
		h.add_child(b)
		h.add_child(Ui.button("ZURÜCK", _back, 160))
	h.add_child(Ui.button("SCHLIESSEN", close_menu, 160))

func _buy_offer() -> void:
	world.req_shabti_buy.rpc_id(1, offer_idx)
	_back()

func _back() -> void:
	mode = "market"
	offer_idx = -1
	_refresh()

func _section(t: String) -> Label:
	return Ui.label(t, 18, Color(0.55, 0.32, 0.12))

func _stats_grid(sh: Dictionary, show_xp: bool) -> GridContainer:
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 16)
	var rows := [["Stärke", "str"], ["Tempo", "spd"], ["Ausdauer", "sta"], ["Fähigkeit", "skl"]]
	for r in rows:
		var l := Ui.label(r[0], 15, Color(0.95, 0.93, 0.88))
		l.custom_minimum_size = Vector2(110, 0)
		g.add_child(l)
		var val := int(sh[r[1]])
		var txt := "%d  %s" % [val, "■".repeat(mini(val, 12))]
		if show_xp and r[1] in ["str", "spd"] and int(sh.get("xp", 0)) > 0:
			txt += "  (%d / %d XP)" % [int(sh.xp) / 10, Cfg.shabti_xp_need(val)]
		elif show_xp and r[1] == ShabtiSim.work_stat(sh) and int(sh.get("wxp", 0)) > 0:
			txt += "  (%d / %d XP)" % [ShabtiSim.work_xp(sh), Cfg.shabti_xp_need(val)]
		g.add_child(Ui.label(txt, 15, Color(0.98, 0.85, 0.55)))
	return g

func _trait_line(t: String) -> Label:
	var tr: Dictionary = Cfg.SHABTI_TRAITS.get(t, {"name": t, "good": true, "desc": ""})
	var spec := bool(tr.get("spec", false))
	var l := Ui.label("%s %s · %s" % ["★" if spec else ("+" if tr.good else "−"), tr.name, tr.desc], 15 if spec else 14,
		Color(1.0, 0.82, 0.35) if spec else (Color(0.55, 0.9, 0.55) if tr.good else Color(1.0, 0.5, 0.4)))
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l

func close_menu() -> void:
	hud.set_menu(false)
	queue_free()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") or event.is_action_pressed("interact") or event.is_action_pressed("inspect"):
		get_viewport().set_input_as_handled()
		close_menu()
