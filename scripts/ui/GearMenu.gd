class_name GearMenu
extends Control
## DREHZAHLRÄDER [V v5 1:33:20]: Übersetzung der Tempo-Zahnräder wählen und aufrüsten.

var world: World
var hud: HUD
var key := -1
var _body: VBoxContainer

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = Ui.theme()
	hud.set_menu(true)
	var cc := Ui.overlay(self, false)
	var pc := PanelContainer.new()
	pc.custom_minimum_size = Vector2(680, 0)
	cc.add_child(pc)
	_body = VBoxContainer.new()
	_body.add_theme_constant_override("separation", 10)
	pc.add_child(_body)
	world.inventory_changed.connect(_refresh)
	world.coins_changed.connect(func(_c): _refresh())
	_refresh()

func _refresh() -> void:
	if not is_inside_tree():
		return
	for c in _body.get_children():
		c.queue_free()
	if not world.state.shafts.has(key):
		close_menu()
		return
	var t: Dictionary = world.state.shafts[key]
	var st := int(t.get("st", 0))
	var ratios: Array = Cfg.GEAR_RATIOS[st]
	var r := float(t.get("r", 2.0))
	var head := HBoxContainer.new()
	_body.add_child(head)
	head.add_child(Ui.button("✕", close_menu, 44))
	var title := Ui.label("DREHZAHLRÄDER · %s" % PowerSim.ratio_text(r), 32)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.add_child(title)
	var cb := PanelContainer.new()
	var ch := HBoxContainer.new()
	cb.add_child(ch)
	ch.add_child(HUD._icon("coin", 28))
	ch.add_child(Ui.label(Ui.fmt(world.state.coins), 22))
	head.add_child(cb)
	_center(Ui.label("Übersetzung %s (max %s) · Stufe %d/3 · Upgrades aus der Teamkasse" % [PowerSim.ratio_text(r), PowerSim.ratio_text(float(ratios[-1])), st + 1], 13, Color(0.45, 0.35, 0.25)))
	var rpm := float(world.state.power.get("s", {}).get(key, 0.0))
	_center(Ui.label("Dreht mit %s U/min" % PowerSim._n(rpm) if rpm > 0.0 else "Noch kein Antrieb: Sie holen sich Kraft von dem Ende, an dem sie ankommt", 16))
	_center(Ui.label(PowerSim.ratio_text(r), 30))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(Ui.label(PowerSim.ratio_text(float(ratios[0])), 16))
	var sl := HSlider.new()
	sl.custom_minimum_size = Vector2(440, 24)
	# stufenlos im Raster 0,25 [V v5 1:30:10 „×1.75“]
	sl.min_value = PowerSim.gear_s(float(ratios[0]))
	sl.max_value = PowerSim.gear_s(float(ratios[-1]))
	sl.step = 0.25
	sl.value = PowerSim.gear_s(r)
	sl.value_changed.connect(func(v): world.req_gear_ratio.rpc_id(1, key, PowerSim.gear_r(float(v))))
	row.add_child(sl)
	row.add_child(Ui.label(PowerSim.ratio_text(float(ratios[-1])), 16))
	_body.add_child(row)
	var what := "%s: direkt durch – leitet die Drehung unverändert durch." % PowerSim.ratio_text(r)
	if r > 1.0:
		what = "%s: %s so schnell, aber nur %s der Kraft – schnellere Maschinen, weniger davon." % [PowerSim.ratio_text(r), PowerSim._n(r) + "-mal", "1/" + PowerSim._n(r)]
	elif r < 1.0:
		what = "%s: langsamer, dafür mehr Kraft – mehr Maschinen an einer Leitung." % PowerSim.ratio_text(r)
	_center(Ui.label(what, 14, Color(0.35, 0.25, 0.15)))
	if st < Cfg.GEAR_UPGRADE_COST.size():
		var nxt: Array = Cfg.GEAR_RATIOS[st + 1]
		_center(Ui.label("Nächste Stufe: bis %s (auch langsamere Übersetzungen)" % PowerSim.ratio_text(float(nxt[-1])), 13, Color(0.45, 0.35, 0.25)))
		var b := Ui.button("VERBESSERN · %s" % Ui.fmt(Cfg.GEAR_UPGRADE_COST[st]), func(): world.req_gear_upgrade.rpc_id(1, key), 280)
		b.disabled = world.state.coins < int(Cfg.GEAR_UPGRADE_COST[st])
		var bc := CenterContainer.new()
		bc.add_child(b)
		_body.add_child(bc)
	_center(Ui.label("Schnellere Maschinen oder mehr davon: du entscheidest · [F] oder [Esc] schließt", 12, Color(0.45, 0.35, 0.25)))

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
