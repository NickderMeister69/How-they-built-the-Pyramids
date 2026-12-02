class_name ShabtiMenu
extends Control
## Schabti-Markt (3 Angebote) und SCHABTI-PROFIL [V v3 28:50]:
## Name · "FAIENCE SHABTI · IM ANGEBOT" · JETZT · WERTE · EIGENSCHAFTEN · AM BESTEN IN · KAUFEN / SCHLIESSEN.

var world: World
var hud: HUD
var mode := "market"     # "market" | "profile"
var sid := -1            # Profil eines eigenen Shabti
var offer_idx := -1      # Profil eines Angebots
var _body: VBoxContainer
var _coins: Label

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
	for c in _body.get_children():
		c.queue_free()
	if mode == "market":
		_build_market()
	else:
		_build_profile()

# --- Markt ------------------------------------------------------------------------
func _build_market() -> void:
	var ws := world.state
	_head("SCHABTI-MARKT")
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
	var rb := Ui.button("NEU WÜRFELN · %s Münzen" % Ui.fmt(Cfg.SHABTI_REROLL_COST), func(): world.req_shabti_reroll.rpc_id(1), 300)
	rb.disabled = ws.coins < Cfg.SHABTI_REROLL_COST or ws.placed_count < Cfg.SHABTI_MARKET_UNLOCK
	rb.tooltip_text = "Drei neue Shabti mit anderen Spezialgebieten"
	rr.add_child(rb)
	var nx := Ui.label("Jeder Shabti kann eine Sache besonders gut (★) · neue Angebote auch alle %d Minuten von selbst" % int(Cfg.SHABTI_OFFER_REFRESH / 60.0), 13, Color(0.45, 0.35, 0.25))
	rr.add_child(nx)
	var team := Ui.label("Euer Team: %d Shabti · Lohn %s Münzen / Minute" % [ws.shabti.size(), Ui.fmt(ShabtiSim.wage_total(ws))], 16)
	team.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_body.add_child(team)
	var foot := Ui.label("Gekaufte Shabti warten vor dem Markt · Linksklick nimmt sie auf · Linksklick auf Arbeitsposten oder Gebäude setzt sie ein · Q abstellen · F Profil", 13, Color(0.45, 0.35, 0.25))
	foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_body.add_child(foot)

func _offer_card(i: int, o: Dictionary) -> PanelContainer:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", Ui.dark_box(0.92))
	pc.custom_minimum_size = Vector2(320, 330)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	pc.add_child(v)
	var n := Ui.label(str(o.name), 26, Color(0.98, 0.85, 0.55))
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
		if offer_idx >= ws.offers.size():
			close_menu()
			return
		sh = ws.offers[offer_idx]
	else:
		if not ws.shabti.has(sid):
			close_menu()
			return
		sh = ws.shabti[sid]
	_head("SCHABTI-PROFIL")
	var n := Ui.label(str(sh.name), 34, Color(0.55, 0.32, 0.12))
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_body.add_child(n)
	var tl := Ui.label("%s SHABTI · %s" % [str(Cfg.SHABTI_TIERS[int(sh.tier)]).to_upper(), "IM ANGEBOT" if on_offer else "IM TEAM"], 14, Cfg.SHABTI_TIER_COLORS[int(sh.tier)])
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_body.add_child(tl)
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
			txt += "  (%d XP)" % int(sh.xp)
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
