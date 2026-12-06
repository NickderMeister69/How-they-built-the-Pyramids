class_name PolierradMenu
extends Control
## Maschinen-Upgrades [V Polierrad v5 1:37:50, Goldschmiedetiegel v5 2:07:50]:
## „Name · LEVEL x/y · bezahlt aus der Teamkasse“, eine Spalte je Wert mit KAUFEN, darunter die Crew.

var world: World
var hud: HUD
var oid := -1
var _body: VBoxContainer
var _sig := ""
const FOOT := "Jede Spalte wird einzeln verbessert · [F] oder [Esc] zum Schließen"

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = Ui.theme()
	hud.set_menu(true)
	var cc := Ui.overlay(self, false)
	var pc := PanelContainer.new()
	var ncol: int = MachineSim.UPGRADES.get(world.state.objects[oid].type, {}).size()
	pc.custom_minimum_size = Vector2(640 if ncol == 0 else (860 if ncol <= 3 else 1180), 0)
	cc.add_child(pc)
	_body = VBoxContainer.new()
	_body.add_theme_constant_override("separation", 10)
	pc.add_child(_body)
	world.coins_changed.connect(func(_c): _refresh())
	_refresh()

func _signature() -> String:
	var o: Dictionary = world.state.objects[oid]
	return "%s|%d|%d" % [str(o.get("up", {})), world.state.coins, ShabtiSim.job_count(world.state, oid)]

func _refresh() -> void:
	if not is_inside_tree():
		return
	if not world.state.objects.has(oid):
		close_menu()
		return
	var sig := _signature()
	if sig == _sig:
		return
	_sig = sig
	for c in _body.get_children():
		c.queue_free()
	var o: Dictionary = world.state.objects[oid]
	var head := HBoxContainer.new()
	_body.add_child(head)
	head.add_child(Ui.button("✕", close_menu, 44))
	var plan: Dictionary = Cfg.PLANS.get(o.type, {"name": str(o.type), "desc": ""})
	var has_up := MachineSim.UPGRADES.has(o.type)
	var title := Ui.label(("%s · Stufe %d/%d · die Teamkasse zahlt" % [plan.name, MachineSim.total_level(o) + 1, MachineSim.max_level(o.type)]) if has_up else str(plan.name), 26)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.add_child(title)
	var cb := PanelContainer.new()
	var ch := HBoxContainer.new()
	cb.add_child(ch)
	ch.add_child(HUD._icon("coin", 28))
	ch.add_child(Ui.label(Ui.fmt(world.state.coins), 22))
	head.add_child(cb)
	# 0.9.32: Info-Text zu jedem Bauteil
	if str(plan.get("desc", "")) != "":
		_center(Ui.label(str(plan.desc), 14, Color(0.35, 0.25, 0.15)))
	if not has_up:
		# Bauteil ohne belegte Upgrades: nur Info und Mannschaft
		_center(Ui.label("Dieses Bauteil lässt sich nicht verbessern.", 16))
		var slots := ShabtiSim.job_slots(str(o.type))
		if slots > 0:
			var n := mini(ShabtiSim.job_count(world.state, oid), slots)
			_center(Ui.label("Mannschaft %d/%d · %d frei" % [n, slots, slots - n], 16))
		_center(Ui.label("[F] oder [Esc] zum Schließen", 12, Color(0.45, 0.35, 0.25)))
		return
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 12)
	_body.add_child(cols)
	for key in MachineSim.UPGRADES[o.type]:
		cols.add_child(_column(o, key))
	if o.type == "arbeitsposten":
		_area_row(o)
	# Crew [V „CREW 2/2 · +138 % · up to 4 mit einer Verbesserung“]
	var seat_lv := MachineSim.upgrade_levels(o.type, "crew")
	if seat_lv.is_empty():
		if o.type == "tonschoepfer":
			# feste 2 Plätze [V „MANNSCHAFT 0/2 · +0 % · 2 frei“]
			var n := mini(PowerSim._shabti_at(world.state, oid).size(), 2)
			_center(Ui.label("Mannschaft %d/2 · %d frei" % [n, 2 - n], 16))
			_center(Ui.label("Shabti in der Mannschaft treiben ihn dauerhaft an – trag einen her und Linksklick auf den Lehmbagger. Ohne Mannschaft: E treibt ihn %d s lang an." % int(Cfg.TONSCHOEPFER_DRIVE_S), 14, Color(0.35, 0.25, 0.15)))
		elif o.type == "schlammrad":
			# feste 2 Läufer [V „setz zwei Shabti ein, für 4x so viel Lehm“]
			var n := mini(PowerSim._shabti_at(world.state, oid).size(), Cfg.SCHLAMMRAD_RUNNERS)
			_center(Ui.label("Läufer %d/%d · %d frei" % [n, Cfg.SCHLAMMRAD_RUNNERS, Cfg.SCHLAMMRAD_RUNNERS - n], 16))
			_center(Ui.label("Es schöpft auch allein. Zwei Shabti als Läufer holen viermal so viel – trag einen her und Linksklick aufs Rad. E: selbst %d s lang darin laufen." % int(Cfg.TONSCHOEPFER_DRIVE_S), 14, Color(0.35, 0.25, 0.15)))
		_center(Ui.label(FOOT, 12, Color(0.45, 0.35, 0.25)))
		return
	var crew := PowerSim._shabti_at(world.state, oid)
	var seats := MachineSim.seats(o)
	var mon := WorldState.is_monument(str(o.type))
	var bonus := int(round(MachineSim.crew_bonus(world.state, oid) * 100.0))
	var line := "Mannschaft %d/%d · +%d %%" % [mini(crew.size(), seats), seats, bonus]
	if mon:   # [V vT 0:43:21 „Beten 3/3 · +189 % · Segen +19 %“]
		line = "Beten %d/%d · +%d %% · Segen +%d %%" % [world.state.praying(str(o.type)), seats, bonus, int(round(world.state.prayer_bonus(str(o.type)) * 100.0))]
	if int(o.up.crew) + 1 < seat_lv.size():
		line += " · mit Upgrade bis %d %s" % [int(seat_lv[-1]), "Matten" if mon else "Plätze"]
	# Mannschaftsleiste auf dunklem Streifen
	var strip := PanelContainer.new()
	strip.add_theme_stylebox_override("panel", Ui.dark_box(0.92))
	var sv := VBoxContainer.new()
	strip.add_child(sv)
	_body.add_child(strip)
	var head_l := Ui.label(line, 16, Color(0.55, 0.88, 0.45))
	head_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sv.add_child(head_l)
	var names := []
	var seated := crew.slice(0, mini(crew.size(), seats))
	for i in seated.size():
		names.append("%s +%d %%" % [seated[i].name, int(round(MachineSim.shabti_factor(seated[i], str(o.type), seated) * float(Cfg.POLIERRAD_SEAT_WEIGHT[i]) * 100.0))])
	var empty := "Noch niemand auf den Matten – trag einen Shabti her und Linksklick aufs Monument" if mon else "Noch kein Shabti in der Mannschaft – trag einen her und Linksklick auf die Maschine"
	var nl := Ui.label(" · ".join(names) if names.size() > 0 else empty, 14, Color(0.9, 0.87, 0.8))
	nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sv.add_child(nl)
	_center(Ui.label(FOOT, 12, Color(0.45, 0.35, 0.25)))

func _column(o: Dictionary, key: String) -> Control:
	# 0.9.32: dunkle Karte je Wert wie im Baumenü (Aufbau nach Video, Farben eigen)
	var pc := PanelContainer.new()
	pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pc.add_theme_stylebox_override("panel", Ui.dark_box(0.92))
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	pc.add_child(vb)
	var lvl := int(o.up[key])
	var levels := MachineSim.upgrade_levels(o.type, key)
	var info: Dictionary = MachineSim.upgrade_def(o.type, key)
	var n := Ui.label(info.name, 20, Color(0.98, 0.88, 0.62))
	n.add_theme_font_override("font", Ui.font(700, true))
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(n)
	var l := Ui.label("Stufe %d/%d" % [lvl + 1, levels.size()], 13, Color(0.62, 0.82, 0.88))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(l)
	# Stufenbalken: erreichte Stufen hell
	var pips := HBoxContainer.new()
	pips.alignment = BoxContainer.ALIGNMENT_CENTER
	pips.add_theme_constant_override("separation", 4)
	for i in levels.size():
		var r := ColorRect.new()
		r.custom_minimum_size = Vector2(26, 5)
		r.color = Color(0.95, 0.75, 0.3) if i <= lvl else Color(1, 1, 1, 0.18)
		pips.add_child(r)
	vb.add_child(pips)
	var d := Ui.label(info.text, 13, Color(0.9, 0.87, 0.8))
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	d.custom_minimum_size = Vector2(240 if MachineSim.UPGRADES[o.type].size() <= 3 else 190, 54)
	vb.add_child(d)
	var maxed := lvl + 1 >= levels.size()
	# Wertzeile: jetzt (hell) → danach (grün)
	var vrow := HBoxContainer.new()
	vrow.alignment = BoxContainer.ALIGNMENT_CENTER
	vrow.add_child(Ui.label(MachineSim.value_text(o.type, key, lvl), 18, Color(0.97, 0.95, 0.9)))
	if not maxed:
		vrow.add_child(Ui.label("→", 18, Color(0.75, 0.7, 0.6)))
		vrow.add_child(Ui.label(MachineSim.value_text(o.type, key, lvl + 1), 18, Color(0.55, 0.88, 0.45)))
	vb.add_child(vrow)
	var cost := MachineSim.upgrade_cost(o.type, key, lvl)
	if not maxed and world.state.coins < cost:
		var miss := Ui.label("Es fehlen noch %s Münzen" % Ui.fmt(cost - world.state.coins), 12, Color(0.95, 0.72, 0.4))
		miss.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vb.add_child(miss)
	var b := Ui.button("MAX" if maxed else "KAUFEN · %s" % Ui.fmt(cost), func(): world.req_machine_upgrade.rpc_id(1, oid, key), 220)
	b.disabled = maxed or world.state.coins < cost
	var bc := CenterContainer.new()
	bc.add_child(b)
	vb.add_child(bc)
	return pc

## Regler „Arbeitsbereich“ [V]: wie weit die Shabti dieses Postens höchstens gehen (4 m bis Radius).
func _area_row(o: Dictionary) -> void:
	var mx := float(MachineSim.level_value_of("arbeitsposten", o, "radius"))
	var lbl := Ui.label("", 16)
	var show := func(v: float): lbl.text = "Arbeitsbereich: %d m von %d m" % [int(v), int(mx)]
	show.call(ShabtiSim.post_range(o))
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_body.add_child(lbl)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(Ui.label("%d m" % int(Cfg.POST_AREA_MIN), 14))
	var sl := HSlider.new()
	sl.custom_minimum_size = Vector2(440, 24)
	sl.min_value = Cfg.POST_AREA_MIN
	sl.max_value = mx
	sl.step = 1
	sl.value = ShabtiSim.post_range(o)
	sl.value_changed.connect(func(v):
		show.call(v)
		world.req_post_area.rpc_id(1, oid, float(v)))
	row.add_child(sl)
	row.add_child(Ui.label("%d m" % int(mx), 14))
	_body.add_child(row)

func _center(l: Label) -> void:
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.add_child(l)

func close_menu() -> void:
	hud.set_menu(false)
	queue_free()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") or event.is_action_pressed("inspect"):
		get_viewport().set_input_as_handled()
		close_menu()
