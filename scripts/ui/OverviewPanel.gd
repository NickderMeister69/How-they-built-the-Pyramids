class_name OverviewPanel
extends PanelContainer
## Übersicht (Tab gedrückt halten): Team, Spieler, Produktion, Segen, Upgrades.
## Nachbau-Ergänzung – im Original nicht belegt (siehe docs/FEATURE_MATRIX.md).

var world: World
var _box: VBoxContainer
var _t := 0.0

func _ready() -> void:
	add_theme_stylebox_override("panel", Ui.dark_box(0.88))
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(820, 0)
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 6)
	add_child(_box)
	visible = false

func _process(delta: float) -> void:
	if not visible:
		return
	_t -= delta
	if _t <= 0.0:
		_t = 0.5
		_refresh()

func _h(text: String) -> Label:
	return Ui.label(text, 18, Color(0.98, 0.85, 0.55))

func _l(text: String, color := Color(0.93, 0.9, 0.84), wrap := true) -> Label:
	var l := Ui.label(text, 15, color)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 780
	return l

func _refresh() -> void:
	if world == null or world.state == null:
		return
	for c in _box.get_children():
		c.queue_free()
	var st := world.state
	var t := Ui.label("ÜBERSICHT", 26, Color(0.98, 0.9, 0.7))
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_box.add_child(t)
	var cl := mini(st.current_layer(), st.layout.layers - 1)
	var mins := int(st.play_time) / 60
	_box.add_child(_l("Welt „%s“ · Teamkasse %s Münzen · %s / %s Ziegel · Schicht %d · Spielzeit %d:%02d h" % [
		st.world_name, Ui.fmt(st.coins), Ui.fmt(st.placed_count), Ui.fmt(st.layout.total), cl + 1, mins / 60, mins % 60]))
	# Spieler
	_box.add_child(_h("Spieler"))
	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 24)
	for head in ["Name", "Ziegel gesetzt", "Stärke", "Tempo", "Trägt"]:
		grid.add_child(Ui.label(head, 14, Color(0.75, 0.68, 0.55)))
	for id in world.roster:
		var r: Dictionary = world.roster[id]
		var p := st.ensure_player(r.name)
		grid.add_child(_l(("★ " if int(id) == 1 else "") + str(r.name), World.PLAYER_COLORS[int(r.color) % World.PLAYER_COLORS.size()].lightened(0.35), false))
		grid.add_child(_l(Ui.fmt(int(p.placed)), Color(0.93, 0.9, 0.84), false))
		grid.add_child(_l("Lv %d" % int(p.strength), Color(0.93, 0.9, 0.84), false))
		grid.add_child(_l("Lv %d" % int(p.speed), Color(0.93, 0.9, 0.84), false))
		grid.add_child(_l("%d / %d Ziegel" % [(p.stack as Array).size(), st.stack_cap(r.name)], Color(0.93, 0.9, 0.84), false))
	_box.add_child(grid)
	# Produktion
	var molds := 0
	var drying := 0
	var ready := 0
	var hopper_g := 0
	var stored := 0
	var in_trolleys := 0
	var counts := {}
	for o in st.objects.values():
		counts[o.type] = int(counts.get(o.type, 0)) + 1
		match o.type:
			"rack":
				for m in o.molds:
					molds += 1
					if int(m.state) == WorldState.MOLD_DRYING: drying += 1
					elif int(m.state) == WorldState.MOLD_READY: ready += 1
			"hopper": hopper_g += int(o.clay)
			"crate", "lager": stored += (o.bricks as Array).size()
			"karren": in_trolleys += (o.bricks as Array).size()
	_box.add_child(_h("Produktion"))
	_box.add_child(_l("Formen %d · trocknen %d · fertig %d · Trocknung ×%s (ohne Ventilator) · Ton in Trichtern %.1f kg" % [
		molds, drying, ready, WorldObjectView._fmt_mult(st.dry_mult()), hopper_g / 1000.0]))
	_box.add_child(_l("Ziegel in Kisten/Lagern %d · in Karren %d · auf Bändern %d · lose %d" % [stored, in_trolleys, BeltSim.item_count(st), st.loose.size()]))
	if st.belts.size() > 0:
		var bc := {}
		for bt in st.belts.values():
			bc[bt.t] = int(bc.get(bt.t, 0)) + 1
		var bl := []
		for k in bc:
			bl.append("%s ×%d" % [Cfg.PLANS[k].name, bc[k]])
		_box.add_child(_l("Förderanlagen: " + ", ".join(bl) + " · Tempo %s Felder/s" % str(snappedf(BeltSim.speed(st), 0.01)).replace(".", ",")))
	var built := []
	for type in counts:
		if Cfg.PLANS.has(type):
			built.append("%s ×%d" % [Cfg.PLANS[type].name, counts[type]])
	if built.size() > 0:
		_box.add_child(_l("Gebaut: " + ", ".join(built)))
	# Shabti
	if st.shabti.size() > 0:
		var jobs := {}
		var idle := 0
		var striking := false
		for sh in st.shabti.values():
			striking = striking or bool(sh.get("strike", false))
			if str(sh.carried_by) != "":
				jobs["getragen"] = int(jobs.get("getragen", 0)) + 1
			elif int(sh.job) < 0 or not st.objects.has(int(sh.job)):
				idle += 1
			else:
				var o: Dictionary = st.objects[int(sh.job)]
				var jn: String = ("Bauen" if str(o.mode) == "bauen" else "Sammeln") if o.type == "arbeitsposten" else str(Cfg.PLANS.get(o.type, {}).get("name", o.type))
				jobs[jn] = int(jobs.get(jn, 0)) + 1
		var jl := []
		for k in jobs:
			jl.append("%s %d" % [k, jobs[k]])
		if idle > 0:
			jl.append("ohne Job %d" % idle)
		_box.add_child(_h("Shabti"))
		_box.add_child(_l("%d Shabti · Lohn %d Münzen / Minute%s · %s" % [st.shabti.size(), ShabtiSim.wage_total(st),
			" · STREIK" if striking else "", " · ".join(jl)], Color(1, 0.5, 0.4) if striking else Color(0.93, 0.9, 0.84)))
	# Segen und Team-Verbesserungen
	_box.add_child(_h("Segen & Team-Verbesserungen"))
	var parts := []
	for b in st.blessings:
		parts.append(str(Cfg.PLANS[b].blessing))
	for id in Cfg.TEAM_UPGRADES:
		if st.team_lvl(id) > 0:
			parts.append("%s %s" % [Cfg.TEAM_UPGRADES[id].name, Cfg.ROMAN[st.team_lvl(id)]])
	_box.add_child(_l(" · ".join(parts) if parts.size() > 0 else "Noch keine – vollende Monumente und kauf Verbesserungen im Ziegelbasar."))
	var mine := []
	for id in Cfg.PERSONAL_UPGRADES:
		var lv := st.pers_lvl(world.my_name(), id)
		if lv > 0:
			mine.append("%s %s" % [Cfg.PERSONAL_UPGRADES[id].name, Cfg.ROMAN[lv]])
	_box.add_child(_l("Deine Upgrades: " + (" · ".join(mine) if mine.size() > 0 else "keine")))
