class_name TrainingMenu
extends Control
## Körpertraining: Stärke (Ziegel pro Stapel) und Tempo (Laufgeschwindigkeit). Kosten aus der Teamkasse.

var world: World
var hud: HUD
var _box: VBoxContainer

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = Ui.theme()
	hud.set_menu(true)
	var cc := Ui.overlay(self)
	var v := Ui.panel(cc, "Körpertraining")
	v.custom_minimum_size = Vector2(560, 0)
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 8)
	v.add_child(_box)
	v.add_child(Ui.button("Schließen [Esc]", close, 540))
	world.coins_changed.connect(func(_c): _refresh())
	world.inventory_changed.connect(_refresh)
	_refresh()

func _refresh() -> void:
	if not is_inside_tree():
		return
	for c in _box.get_children():
		c.queue_free()
	var inv := world.state.ensure_player(world.my_name())
	var rows := [
		["strength", "Stärke", "Ziegel pro Stapel: %d → %d" % [Cfg.stack_capacity(int(inv.strength)), Cfg.stack_capacity(int(inv.strength) + 1)]],
		["speed", "Tempo", "Laufgeschwindigkeit: +%d %% → +%d %%" % [int(inv.speed) * 10, (int(inv.speed) + 1) * 10]],
	]
	for r in rows:
		var lvl := int(inv[r[0]])
		var h := HBoxContainer.new()
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_child(Ui.label("%s  (Stufe %d/%d)" % [r[1], lvl, Cfg.MAX_TRAINING_LEVEL], 22))
		info.add_child(Ui.label(r[2], 15))
		h.add_child(info)
		var stat: String = r[0]
		var cost := Cfg.training_cost(lvl)
		var b := Ui.button("MAX" if lvl >= Cfg.MAX_TRAINING_LEVEL else "● %s" % Ui.fmt(cost), func(): world.req_train.rpc_id(1, stat), 150)
		b.disabled = lvl >= Cfg.MAX_TRAINING_LEVEL or world.state.coins < cost
		h.add_child(b)
		_box.add_child(h)

func close() -> void:
	hud.set_menu(false)
	queue_free()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") or event.is_action_pressed("inspect"):
		get_viewport().set_input_as_handled()
		close()
