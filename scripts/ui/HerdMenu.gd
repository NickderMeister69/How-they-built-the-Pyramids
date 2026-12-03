class_name HerdMenu
extends Control
## Teeküche [V v2 0:55:56–0:56:11]: zwei Zutaten aus dem Teamvorrat wählen (Wasser frei, Händlerware grau),
## Rezeptbuch ansehen, dann gießen: [Linksklick] Zutat 1, [Rechtsklick] Zutat 2, [Leertaste] fertig.
## Ziel: bis zum Strich füllen und die Farbe des Musterglases treffen. Texte eigen.

var world: World
var hud: HUD
var oid := -1
var _slots := ["", ""]
var _pouring := false
var _amt := [0.0, 0.0]        # gegossene Menge je Zutat (Strich = 1,0 zusammen)
var _body: VBoxContainer
var _glass: Glass
var _info: Label
var _done := false

class Glass extends Control:
	var menu
	func _draw() -> void:
		var h := size.y
		# Musterglas links, eigenes Glas rechts
		_glass(Rect2(20, h * 0.25, 70, h * 0.7), menu.target_color(), 1.0, "Muster")
		var fill: float = menu.fill()
		_glass(Rect2(150, 10, 120, h - 20), menu.current_color(), fill / Cfg.HERD_FILL_MAX, "")
		# Strich bei Füllung 1,0
		var y_line := 10 + (h - 20) * (1.0 - 1.0 / Cfg.HERD_FILL_MAX)
		draw_line(Vector2(140, y_line), Vector2(280, y_line), Color(0.85, 0.2, 0.15), 3.0)
	func _glass(r: Rect2, col: Color, f: float, label: String) -> void:
		draw_rect(r, Color(0.9, 0.95, 1.0, 0.18))
		var fh := r.size.y * clampf(f, 0.0, 1.0)
		if fh > 0.0:
			draw_rect(Rect2(r.position.x, r.end.y - fh, r.size.x, fh), col)
		draw_rect(r, Color(0.35, 0.3, 0.25), false, 3.0)
		if label != "":
			draw_string(ThemeDB.fallback_font, Vector2(r.position.x, r.position.y - 6), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.3, 0.22, 0.15))

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = Ui.theme()
	hud.set_menu(true)
	var cc := Ui.overlay(self)
	var v := Ui.panel(cc, "TEEKÜCHE")
	v.custom_minimum_size = Vector2(760, 0)
	_body = VBoxContainer.new()
	_body.add_theme_constant_override("separation", 10)
	v.add_child(_body)
	_show_choice()

func _clear() -> void:
	for c in _body.get_children():
		c.queue_free()

# --- Zutaten wählen ---------------------------------------------------------------
func _show_choice() -> void:
	_clear()
	var sub := Ui.label("Zwei Zutaten aus dem Teamvorrat ergeben ein Getränk. Wasser kostet nichts.", 15, Color(0.45, 0.35, 0.25))
	_body.add_child(sub)
	_body.add_child(Ui.label("VORRAT", 16))
	var grid := GridContainer.new()
	grid.columns = 4
	_body.add_child(grid)
	for id in Cfg.HERD_INGREDIENTS:
		var ing: Dictionary = Cfg.HERD_INGREDIENTS[id]
		var trader: bool = not HerdSim.in_pantry(world.state, id)
		var b := Button.new()
		b.text = str(ing.name) + (" (frei)" if id == "wasser" else (" · Händler" if trader else ""))
		b.custom_minimum_size = Vector2(178, 40)
		b.disabled = trader
		b.tooltip_text = "Gibt es nur beim Nilhändler – einmal gekauft, bleibt sie für immer im Vorrat." if trader else ""
		b.pressed.connect(func(): _pick(id))
		grid.add_child(b)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	_body.add_child(row)
	for i in 2:
		var sb := Button.new()
		sb.text = str(Cfg.HERD_INGREDIENTS[_slots[i]].name) if _slots[i] != "" else "Leer"
		sb.custom_minimum_size = Vector2(200, 44)
		sb.pressed.connect(func():
			_slots[i] = ""
			_show_choice())
		row.add_child(sb)
		if i == 0:
			row.add_child(Ui.label("+", 24))
	var rid := HerdSim.recipe_for(_slots[0], _slots[1]) if _slots[0] != "" and _slots[1] != "" else ""
	var hint := ""
	if _slots[0] != "" and _slots[1] != "":
		hint = "→ " + (HerdSim.drink_name(rid) if rid != "" and world.state.recipes.has(rid) else ("unbekanntes Rezept" if rid != "" else HerdSim.drink_name("")))
	_body.add_child(Ui.label(hint, 15, Color(0.3, 0.45, 0.6)))
	_body.add_child(Ui.label("REZEPTBUCH", 16))
	var n := 0
	for r in Cfg.HERD_RECIPES:
		var rc: Dictionary = Cfg.HERD_RECIPES[r]
		if world.state.recipes.has(r):
			_body.add_child(Ui.label("%s + %s → %s: %s" % [Cfg.HERD_INGREDIENTS[rc.a].name, Cfg.HERD_INGREDIENTS[rc.b].name, rc.name, rc.fx], 14))
		else:
			_body.add_child(Ui.label("???", 14, Color(0.5, 0.45, 0.4)))
		n += 1
	while n < Cfg.HERD_RECIPE_SLOTS:
		_body.add_child(Ui.label("??? (braucht Händlerware)", 14, Color(0.5, 0.45, 0.4)))
		n += 1
	_body.add_child(Ui.label("Alles andere ergibt %s – %s" % [Cfg.HERD_MYSTERY.name, Cfg.HERD_MYSTERY.fx], 13, Color(0.45, 0.35, 0.25)))
	var bh := HBoxContainer.new()
	bh.alignment = BoxContainer.ALIGNMENT_CENTER
	bh.add_theme_constant_override("separation", 16)
	_body.add_child(bh)
	var go := Ui.button("Eingießen", _start_pour, 220)
	go.disabled = _slots[0] == "" or _slots[1] == ""
	bh.add_child(go)
	bh.add_child(Ui.button("Schließen", close_menu, 220))

func _pick(id: String) -> void:
	if _slots[0] == "":
		_slots[0] = id
	elif _slots[1] == "":
		_slots[1] = id
	else:
		_slots[1] = id
	Sfx.play("click")
	_show_choice()

# --- Gießen ---------------------------------------------------------------------------
func _start_pour() -> void:
	_clear()
	_pouring = true
	_amt = [0.0, 0.0]
	_body.add_child(Ui.label("[Linksklick] %s gießen · [Rechtsklick] %s gießen · [Leertaste] fertig" % [
		Cfg.HERD_INGREDIENTS[_slots[0]].name, Cfg.HERD_INGREDIENTS[_slots[1]].name], 15))
	_body.add_child(Ui.label("Füll bis zum roten Strich und triff die Farbe des Musterglases.", 14, Color(0.45, 0.35, 0.25)))
	_glass = Glass.new()
	_glass.menu = self
	_glass.custom_minimum_size = Vector2(300, 260)
	_glass.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var cc := CenterContainer.new()
	cc.add_child(_glass)
	_body.add_child(cc)
	_info = Ui.label("", 18)
	_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_body.add_child(_info)
	_update_info()

func fill() -> float:
	return _amt[0] + _amt[1]

func share_a() -> float:
	return _amt[0] / fill() if fill() > 0.0 else 0.5

func rid() -> String:
	return HerdSim.recipe_for(_slots[0], _slots[1])

func target_color() -> Color:
	var r := rid()
	if not Cfg.HERD_RECIPES.has(r):
		return Color(0.55, 0.5, 0.45)
	var rc: Dictionary = Cfg.HERD_RECIPES[r]
	return HerdSim.mix_color(rc.a, rc.b, float(rc.mix))

func current_color() -> Color:
	return HerdSim.mix_color(_slots[0], _slots[1], share_a())

func colour() -> float:
	return HerdSim.colour_score(rid(), _slots[0], share_a()) if fill() > 0.0 else 0.0

func _update_info() -> void:
	if _info:
		_info.text = "Farbe %d %% · Füllung %d %%" % [int(round(colour() * 100.0)), int(round(fill() * 100.0))]

func _process(delta: float) -> void:
	var o: Dictionary = world.state.objects.get(oid, {}) if world and world.state else {}
	if o.is_empty() or world.local_player == null or world.local_player.global_position.distance_to(o.pos) > 7.0:
		close_menu()
		return
	if not _pouring or _done:
		return
	var room := Cfg.HERD_FILL_MAX - fill()
	if room > 0.0:
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			_amt[0] += minf(Cfg.HERD_POUR_RATE * delta, room)
		elif Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
			_amt[1] += minf(Cfg.HERD_POUR_RATE * delta, room)
	_glass.queue_redraw()
	_update_info()

func finish() -> void:
	if _done or fill() <= 0.0:
		return
	_done = true
	var q := HerdSim.quality(fill(), colour())
	world.req_herd_brew.rpc_id(1, oid, _slots[0], _slots[1], fill(), share_a())
	world.notify.emit("%s · %s – jetzt aufs Feuer (Rechtsklick facht an)" % [HerdSim.drink_name(rid()), HerdSim.grade_text(q)])
	close_menu()

func close_menu() -> void:
	if is_queued_for_deletion():
		return
	hud.set_menu(false)
	queue_free()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		close_menu()
	elif _pouring and event.is_action_pressed("jump"):
		get_viewport().set_input_as_handled()
		finish()
