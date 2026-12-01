class_name OverviewPanel
extends PanelContainer
## Übersicht (Tab gedrückt halten): Team, Spieler, Produktion, Shabti, Segen, Upgrades.
## Nachbau-Ergänzung – im Original nicht belegt (siehe docs/FEATURE_MATRIX.md).
## Aufbau: oben vier Kennzahl-Kacheln, darunter zwei Spalten mit Karten.

const W := 1080.0
const COL_W := 525.0
const TXT := Color(0.93, 0.9, 0.84)
const DIM := Color(0.72, 0.66, 0.55)
const GOLD := Color(0.98, 0.85, 0.55)
const GOOD := Color(0.6, 0.85, 1.0)
const BAD := Color(1.0, 0.5, 0.4)

var world: World
var _box: VBoxContainer
var _t := 0.0

func _ready() -> void:
	add_theme_stylebox_override("panel", Ui.dark_box(0.9))
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(W, 0)
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 10)
	add_child(_box)
	visible = false

func _process(delta: float) -> void:
	if not visible:
		return
	_t -= delta
	if _t <= 0.0:
		_t = 0.5
		_refresh()
	# immer mittig, egal wie hoch die Übersicht gerade ist
	position = (get_viewport_rect().size - size) * 0.5

# --- Bausteine -------------------------------------------------------------------
func _card(parent: Control, title: String, width := COL_W) -> VBoxContainer:
	var pc := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.2, 0.15, 0.1, 0.85)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 8
	sb.content_margin_bottom = 10
	pc.add_theme_stylebox_override("panel", sb)
	pc.custom_minimum_size.x = width
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(pc)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	pc.add_child(v)
	v.add_child(Ui.label(title.to_upper(), 15, GOLD))
	var line := ColorRect.new()
	line.color = Color(0.55, 0.42, 0.22, 0.7)
	line.custom_minimum_size = Vector2(0, 1)
	v.add_child(line)
	return v

## Zweispaltige Liste „Bezeichnung … Wert“.
func _kv(parent: Control) -> GridContainer:
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 18)
	g.add_theme_constant_override("v_separation", 2)
	parent.add_child(g)
	return g

func _row(g: GridContainer, key: String, value: String, color := TXT) -> void:
	g.add_child(Ui.label(key, 14, DIM))
	g.add_child(Ui.label(value, 15, color))

func _note(parent: Control, text: String, color := TXT) -> void:
	var l := Ui.label(text, 14, color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = COL_W - 30
	parent.add_child(l)

func _tile(parent: Control, label: String, value: String, sub := "", progress := -1.0) -> void:
	var pc := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.26, 0.19, 0.11, 0.9)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 6
	sb.content_margin_bottom = 8
	pc.add_theme_stylebox_override("panel", sb)
	pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(pc)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	pc.add_child(v)
	v.add_child(Ui.label(label.to_upper(), 12, DIM))
	v.add_child(Ui.label(value, 24, GOLD))
	if progress >= 0.0:
		var bar := ProgressBar.new()
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(0, 6)
		bar.max_value = 1.0
		bar.value = progress
		v.add_child(bar)
	if sub != "":
		v.add_child(Ui.label(sub, 12, TXT))

# --- Inhalt ----------------------------------------------------------------------
func _refresh() -> void:
	if world == null or world.state == null:
		return
	for c in _box.get_children():
		c.queue_free()
	var st := world.state
	var head := HBoxContainer.new()
	_box.add_child(head)
	var t := Ui.label("ÜBERSICHT", 24, Color(0.98, 0.9, 0.7))
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(t)
	head.add_child(Ui.label("Welt „%s“" % st.world_name, 15, DIM))

	# Kennzahlen
	var tiles := HBoxContainer.new()
	tiles.add_theme_constant_override("separation", 10)
	_box.add_child(tiles)
	var cl := mini(st.current_layer(), st.layout.layers - 1)
	var mins := int(st.play_time) / 60
	var total := maxf(1.0, float(st.layout.total))
	_tile(tiles, "Teamkasse", Ui.fmt(st.coins), "Münzen")
	_tile(tiles, "Pyramide", "%s / %s" % [Ui.fmt(st.placed_count), Ui.fmt(st.layout.total)], "%.1f %% fertig" % (100.0 * st.placed_count / total), st.placed_count / total)
	_tile(tiles, "Schicht", "%d von %d" % [cl + 1, st.layout.layers], "%s / %s Ziegel" % [Ui.fmt(int(st.layer_counts[cl])), Ui.fmt(st.layout.layer_size(cl))],
		float(st.layer_counts[cl]) / maxf(1.0, float(st.layout.layer_size(cl))))
	_tile(tiles, "Spielzeit", "%d:%02d h" % [mins / 60, mins % 60], "%d Spieler online" % world.roster.size())

	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 10)
	_box.add_child(cols)
	var left := VBoxContainer.new()
	left.add_theme_constant_override("separation", 10)
	cols.add_child(left)
	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 10)
	cols.add_child(right)

	# Spieler
	var pv := _card(left, "Spieler")
	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 20)
	pv.add_child(grid)
	for h in ["Name", "Gesetzt", "Stärke", "Tempo", "Trägt"]:
		grid.add_child(Ui.label(h, 13, DIM))
	for id in world.roster:
		var r: Dictionary = world.roster[id]
		var p := st.ensure_player(r.name)
		grid.add_child(Ui.label(("★ " if int(id) == 1 else "") + str(r.name), 15, World.PLAYER_COLORS[int(r.color) % World.PLAYER_COLORS.size()].lightened(0.35)))
		grid.add_child(Ui.label(Ui.fmt(int(p.placed)), 15, TXT))
		grid.add_child(Ui.label("Lv %d" % int(p.strength), 15, TXT))
		grid.add_child(Ui.label("Lv %d" % int(p.speed), 15, TXT))
		grid.add_child(Ui.label("%d / %d" % [(p.stack as Array).size(), st.stack_cap(r.name)], 15, TXT))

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
	var prod := _card(left, "Produktion")
	var g := _kv(prod)
	_row(g, "Formen", "%d  (trocknen %d · fertig %d)" % [molds, drying, ready])
	_row(g, "Trocknung", "×%s (ohne Ventilator)" % WorldObjectView._fmt_mult(st.dry_mult()))
	_row(g, "Ton in Trichtern", "%.1f kg" % (hopper_g / 1000.0))
	_row(g, "Ziegel gelagert", "%d in Kisten/Lagern · %d in Karren" % [stored, in_trolleys])
	_row(g, "Ziegel unterwegs", "%d auf Bändern · %d lose" % [BeltSim.item_count(st), st.loose.size()])
	if st.belts.size() > 0:
		_row(g, "Bandtempo", "%s Felder/s · %d Bandstücke" % [str(snappedf(BeltSim.speed(st), 0.01)).replace(".", ","), st.belts.size()])

	# Gebäude kompakt in drei Spalten, alphabetisch
	var built := []
	for type in counts:
		if Cfg.PLANS.has(type):
			built.append([str(Cfg.PLANS[type].name), int(counts[type])])
	if built.size() > 0:
		built.sort_custom(func(a, b): return a[0] < b[0])
		var bv := _card(left, "Gebaut (%d Arten)" % built.size())
		var bg := GridContainer.new()
		bg.columns = 3
		bg.add_theme_constant_override("h_separation", 16)
		bv.add_child(bg)
		for b in built:
			bg.add_child(Ui.label("%s ×%d" % [b[0], b[1]], 13, TXT))

	# Shabti
	var sv := _card(right, "Shabti")
	if st.shabti.is_empty():
		_note(sv, "Noch keine – der Schabti-Markt öffnet ab %s Ziegeln." % Ui.fmt(Cfg.SHABTI_MARKET_UNLOCK), DIM)
	else:
		var jobs := {}
		var idle := 0
		var striking := false
		var whipped := 0
		for sh in st.shabti.values():
			striking = striking or bool(sh.get("strike", false))
			if float(sh.get("whip_until", 0.0)) > st.play_time:
				whipped += 1
			if str(sh.carried_by) != "":
				jobs["getragen"] = int(jobs.get("getragen", 0)) + 1
			elif int(sh.job) < 0 or not st.objects.has(int(sh.job)):
				idle += 1
			else:
				var o: Dictionary = st.objects[int(sh.job)]
				var jn: String = ("Bauen" if str(o.mode) == "bauen" else "Sammeln") if o.type == "arbeitsposten" else str(Cfg.PLANS.get(o.type, {}).get("name", o.type))
				jobs[jn] = int(jobs.get(jn, 0)) + 1
		var sg := _kv(sv)
		_row(sg, "Anzahl", "%d" % st.shabti.size())
		_row(sg, "Lohn", "%d Münzen / Minute" % ShabtiSim.wage_total(st))
		_row(sg, "Lage", "STREIK – Teamkasse leer!" if striking else ("%d angetrieben" % whipped if whipped > 0 else "arbeiten"), BAD if striking else TXT)
		for k in jobs:
			_row(sg, k, "%d" % jobs[k])
		if idle > 0:
			_row(sg, "ohne Job", "%d" % idle, BAD)

	# Segen
	var bv2 := _card(right, "Segen")
	var any := false
	var bgk := _kv(bv2)
	for b in st.blessings:
		var p: Dictionary = Cfg.PLANS[b]
		_row(bgk, str(p.blessing), str(p.effect) % int(round(st.blessing_value(b))), GOOD)
		any = true
	for oid in st.objects:
		var o: Dictionary = st.objects[oid]
		if WorldState.is_monument(o.type) and not st.blessings.has(o.type):
			_row(bgk, str(Cfg.PLANS[o.type].name), "im Bau %d / %d" % [int(o.filled), int(Cfg.PLANS[o.type].need)], DIM)
			any = true
	if not any:
		_note(bv2, "Noch keine – bau ein Monument und füll es mit Ziegeln.", DIM)

	# Verbesserungen
	var uv := _card(right, "Verbesserungen")
	var ug := _kv(uv)
	var team := []
	for id in Cfg.TEAM_UPGRADES:
		if st.team_lvl(id) > 0:
			team.append("%s %s" % [Cfg.TEAM_UPGRADES[id].name, Cfg.ROMAN[st.team_lvl(id)]])
	var mine := []
	for id in Cfg.PERSONAL_UPGRADES:
		var lv := st.pers_lvl(world.my_name(), id)
		if lv > 0:
			mine.append("%s %s" % [Cfg.PERSONAL_UPGRADES[id].name, Cfg.ROMAN[lv]])
	_row(ug, "Team", "\n".join(team) if team.size() > 0 else "keine")
	_row(ug, "Deine", "\n".join(mine) if mine.size() > 0 else "keine")
	_box.add_child(Ui.label("Tab loslassen zum Schließen", 12, DIM))
