class_name CarveGame
extends Control
## 0.9.44: Schnitz-Minispiel an der Ritzbank [V v2 0:57:14–0:57:50]. Nahansicht auf den Ziegel mit blasser Vorlage;
## mit gedrückter Maustaste nachfahren, Mausrad breiter/feiner Meißel, Enter schließt ab, E/Esc geht weg (der Stand bleibt).

## Stand je Ritzbank, damit Weggehen und Wiederkommen weitermacht [V „the carving stays“].
## shortcut: nur auf diesem Rechner und nur bis zum Spielende gemerkt; reicht, solange der Ziegel auf der Bank liegt.
static var _kept := {}

var world: World
var hud: HUD
var oid := -1
var _g := 0
var _s: Dictionary
var _hit := []
var _cuts := 0
var _strays := 0
var _broad := true
var _down := false
var _last := Vector2.ZERO
var _brick := 0
var _face: Face
var _title: Label
var _hand: Label
var _hint: Label
var _bar: ProgressBar

class Face extends Control:
	var game
	func to_unit(p: Vector2) -> Vector2:
		return p / size
	func _draw() -> void:
		var col: Color = Cfg.mat_color(game._brick)
		draw_rect(Rect2(Vector2.ZERO, size), col)
		draw_rect(Rect2(Vector2.ZERO, size), col.darkened(0.35), false, 4.0)
		var lines: Array = CarveGlyph.glyphs()[game._g].lines
		for ln in lines:
			var pts := PackedVector2Array()
			for p in ln[1]:
				pts.append(p * size)
			draw_polyline(pts, col.darkened(0.2), 13.0)   # Schatten, damit die Vorlage auch auf hellen Ziegeln sichtbar ist
			draw_polyline(pts, Color(1, 1, 1, 0.6), 9.0)
		var sp: PackedVector2Array = game._s.p
		for i in sp.size():
			if game._hit[i] == 1:
				draw_circle(sp[i] * size, 7.0, col.darkened(0.6))
		var m := get_local_mouse_position()
		if Rect2(Vector2.ZERO, size).has_point(m):
			draw_arc(m, (CarveGlyph.BROAD if game._broad else CarveGlyph.FINE) * size.x, 0, TAU, 24, Color(0.2, 0.12, 0.05, 0.8), 2.0)
	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			match event.button_index:
				MOUSE_BUTTON_LEFT:
					game._down = event.pressed
					if event.pressed:
						game._last = to_unit(event.position)
						game._cut_at(game._last)
				MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN:
					if event.pressed:
						game._broad = event.button_index == MOUSE_BUTTON_WHEEL_UP
			accept_event()
		elif event is InputEventMouseMotion:
			if game._down:
				# Zwischenpunkte, damit schnelle Striche keine Lücken lassen
				var to := to_unit(event.position)
				var r: float = CarveGlyph.BROAD if game._broad else CarveGlyph.FINE
				var n := maxi(1, ceili(game._last.distance_to(to) / (r * 0.5)))
				for j in range(1, n + 1):
					game._cut_at(game._last.lerp(to, float(j) / n))
				game._last = to
			queue_redraw()

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = Ui.theme()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.set_menu(true)
	var o := _o()
	_brick = WorldState.carve_piece(o)
	var kept: Dictionary = _kept.get(oid, {})
	if kept.get("brick", -1) == _brick:
		_g = int(kept.g)
		_hit = kept.hit
		_cuts = int(kept.cuts)
		_strays = int(kept.strays)
	else:
		_g = world.state.carve_n % CarveGlyph.glyphs().size()
	_s = CarveGlyph.samples(_g)
	if _hit.size() != (_s.p as PackedVector2Array).size():
		_hit = []
		_hit.resize((_s.p as PackedVector2Array).size())
		_hit.fill(0)
	world.req_carve_begin.rpc_id(1, oid)
	var pc := PanelContainer.new()
	Ui.anchor(pc, 0.5, 0.5, Vector2(-300, -330))
	pc.custom_minimum_size = Vector2(600, 0)
	add_child(pc)
	var v := VBoxContainer.new()
	pc.add_child(v)
	_title = Ui.label("Ritze %s" % CarveGlyph.glyphs()[_g].name, 22)
	v.add_child(_title)
	_face = Face.new()
	_face.game = self
	_face.custom_minimum_size = Vector2(440, 440)
	_face.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_face.mouse_filter = Control.MOUSE_FILTER_STOP
	v.add_child(_face)
	_hint = Ui.label("", 15, Color(0.4, 0.3, 0.2))
	v.add_child(_hint)
	_hand = Ui.label("", 18)
	v.add_child(_hand)
	_bar = ProgressBar.new()
	_bar.custom_minimum_size = Vector2(0, 8)
	_bar.show_percentage = false
	_bar.max_value = 100
	v.add_child(_bar)
	v.add_child(Ui.label("[Maustaste halten] ritzen · [Mausrad] breiter/feiner Meißel · [Enter] fertig · [E]/[Esc] weggehen (der Stand bleibt)", 13, Color(0.4, 0.3, 0.2)))
	_refresh()

func _o() -> Dictionary:
	return world.state.objects.get(oid, {})

func quality() -> float:
	return CarveGlyph.quality(_hit, _cuts, _strays)

func _cut_at(p: Vector2) -> void:
	_cuts += 1
	if CarveGlyph.cut(_s, _hit, p, CarveGlyph.BROAD if _broad else CarveGlyph.FINE):
		_strays += 1
	_refresh()

func _refresh() -> void:
	var q := quality()
	var miss := CarveGlyph.missing_line(_g, _s, _hit)
	_hint.text = ("Noch zu ritzen: " + miss) if miss != "" else "Alles geritzt – Enter schließt ab."
	_hand.text = "Hand %d %% · %s · ×%s · %s" % [int(q * 100.0), CarveGlyph.grade(q),
		str(snappedf(Cfg.carve_factor(q), 0.1)).replace(".", ","), "breiter Meißel" if _broad else "feiner Meißel"]
	_bar.value = q * 100.0
	_face.queue_redraw()

func _process(_delta: float) -> void:
	var o := _o()
	if o.is_empty() or WorldState.carve_piece(o) != _brick or world.local_player == null or world.local_player.global_position.distance_to(o.pos) > 6.0:
		close_game()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_ENTER, KEY_KP_ENTER]:
		get_viewport().set_input_as_handled()
		_finish()
	elif event.is_action_pressed("pause") or event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		close_game()

func _finish() -> void:
	var q := quality()
	if q < 0.05:
		_hint.text = "Noch kaum etwas geritzt – fahr die Vorlage nach."
		return
	world.req_carve.rpc_id(1, oid, q)
	world.notify.emit("Geschnitzt! Hand %d %% · %s · ×%s" % [int(q * 100.0), CarveGlyph.grade(q), str(snappedf(Cfg.carve_factor(q), 0.1)).replace(".", ",")])
	_kept.erase(oid)
	_close(false)

func close_game() -> void:
	_close(true)

func _close(keep: bool) -> void:
	if is_queued_for_deletion():
		return
	if keep and _cuts > 0:
		_kept[oid] = {"brick": _brick, "g": _g, "hit": _hit, "cuts": _cuts, "strays": _strays}
	hud.set_menu(false)
	queue_free()
