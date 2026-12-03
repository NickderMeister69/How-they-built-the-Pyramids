class_name EndingView
extends Control
## Ende nach dem Krönen [V v2 73:30–74:20]: Kamerafahrt um die fertige Pyramide, rechts die Tafel
## „DIE PYRAMIDE VON … · PRESTIGE“. Die Posten erscheinen nacheinander, der aktuelle groß im dunklen Kasten,
## Prestige zählt hoch, Multiplikatoren zuletzt. Danach Rang-Karte mit Statistik und Crew.
## [Leertaste] schneller · [F10] Karte speichern · [Esc] weiter.

var world: World
var hud: HUD
var instant := false          # true: gleich die fertige Rang-Karte (aus dem Pausemenü)

var _p: Dictionary
var _cam: Camera3D
var _angle := 0.0
var _card: PanelContainer
var _list: VBoxContainer
var _total: Label
var _mult: Label
var _hl: PanelContainer
var _hl_name: Label
var _hl_who: Label
var _hl_val: Label
var _hl_desc: Label
var _shown := 0.0             # angezeigte Prestige-Zahl (zählt hoch)
var _target := 0.0
var _idx := 0
var _wait := 1.2
var _final := false
var _hint: Label
var _m_acc := 1.0
var _glow: MultiMeshInstance3D   # leuchtendes Zierband während des Postens

const PAPER := Color(0.93, 0.85, 0.7)
const INK := Color(0.29, 0.2, 0.12)
const RED := Color(0.55, 0.18, 0.1)
const GOLD := Color(0.62, 0.45, 0.16)

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = Ui.theme()
	hud.set_menu(true)
	hud._root.visible = false     # wie im Video: nur Pyramide und Tafel
	_p = world.state.crowned.get("prestige", {})
	# Kamera kreist um die Pyramide
	_cam = Camera3D.new()
	_cam.fov = 55.0
	world.add_child(_cam)
	_cam.make_current()
	_place_cam()
	_card = PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = PAPER
	sb.border_color = Color(0.55, 0.42, 0.26)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 34
	sb.content_margin_right = 34
	sb.content_margin_top = 28
	sb.content_margin_bottom = 24
	sb.shadow_color = Color(0, 0, 0, 0.35)
	sb.shadow_size = 10
	_card.add_theme_stylebox_override("panel", sb)
	_card.custom_minimum_size = Vector2(520, 820)
	Ui.anchor(_card, 1, 0.5, Vector2(-580, -410))
	add_child(_card)
	_hint = Ui.outlined("[Leertaste] schneller", 15)
	Ui.anchor(_hint, 0.5, 1, Vector2(-200, -44))
	_hint.custom_minimum_size = Vector2(400, 0)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_hint)
	if instant or _p.is_empty():
		_show_final()
	else:
		_build_tally()

func _place_cam() -> void:
	var c: Vector3 = world.state.layout.center
	var r := world.state.layout.base_side * Cfg.BRICK * 1.05 + 30.0
	_cam.global_position = c + Vector3(sin(_angle) * r, 38.0, cos(_angle) * r)
	_cam.look_at(c + Vector3(0, 18.0, 0))

func _process(delta: float) -> void:
	_angle += delta * 0.06
	_place_cam()
	if _final:
		return
	var fast := Input.is_key_pressed(KEY_SPACE)
	_shown = move_toward(_shown, _target, maxf(1.0, absf(_target - _shown)) * delta * (12.0 if fast else 3.0))
	_total.text = Ui.fmt(int(round(_shown)))
	_wait -= delta * (5.0 if fast else 1.0)
	if _wait > 0.0:
		return
	var items: Array = _p.get("items", [])
	if _idx < items.size():
		_reveal(items[_idx])
		_idx += 1
		_wait = 1.5
	elif absf(_shown - _target) < 1.0:
		_wait = 1.0
		_final = true
		get_tree().create_timer(0.1 if fast else 1.2).timeout.connect(_show_final)

# --- Tafel mit Posten ------------------------------------------------------------
func _head(v: VBoxContainer) -> void:
	var a := Ui.label("DIE PYRAMIDE VON", 14, RED)
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(a)
	var n := Ui.label(str(world.state.crowned.get("name", "")), 34, INK)
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(n)
	var d := Ui.label("◆", 12, Color(0.45, 0.35, 0.25))
	d.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(d)

func _build_tally() -> void:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	_card.add_child(v)
	_head(v)
	var pl := Ui.label("PRESTIGE", 14, RED)
	pl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(pl)
	var th := HBoxContainer.new()
	th.alignment = BoxContainer.ALIGNMENT_CENTER
	th.add_theme_constant_override("separation", 16)
	v.add_child(th)
	_total = Ui.label("0", 46, GOLD)
	th.add_child(_total)
	_mult = Ui.label("", 22, INK)
	th.add_child(_mult)
	v.add_child(HSeparator.new())
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 2)
	_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(_list)
	_hl = PanelContainer.new()
	_hl.add_theme_stylebox_override("panel", Ui.dark_box(0.95))
	_hl.custom_minimum_size = Vector2(0, 120)
	_hl.modulate.a = 0.0
	v.add_child(_hl)
	var hv := VBoxContainer.new()
	_hl.add_child(hv)
	var hh := HBoxContainer.new()
	hv.add_child(hh)
	_hl_name = Ui.label("", 24, Color(0.98, 0.9, 0.7))
	_hl_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hh.add_child(_hl_name)
	_hl_val = Ui.label("", 24, Color(0.98, 0.85, 0.5))
	hh.add_child(_hl_val)
	_hl_who = Ui.label("", 15, Color(0.95, 0.95, 0.95))
	hv.add_child(_hl_who)
	_hl_desc = Ui.label("", 14, Color(0.9, 0.86, 0.78))
	_hl_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hv.add_child(_hl_desc)

## Ein Posten erscheint: Zeile in der Liste, groß im dunklen Kasten, Prestige zählt weiter.
func _reveal(it: Dictionary) -> void:
	var mult := float(it.mult)
	var is_mult := mult != 1.0
	var row := HBoxContainer.new()
	var nl := Ui.label(str(it.name), 16, INK)
	row.add_child(nl)
	if str(it.who) != "":
		row.add_child(Ui.label(str(it.who), 12, Color(0.5, 0.42, 0.32)))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(sp)
	row.add_child(Ui.label(("× %s" % _m(mult)) if is_mult else ("+" + Ui.fmt(int(it.value))), 16, GOLD))
	_list.add_child(row)
	_hl_name.text = str(it.name)
	var col := Color(1.0, 0.65, 0.35) if is_mult else (Color(0.55, 0.8, 1.0) if str(it.who) != "" else Color(0.98, 0.9, 0.7))
	_hl_name.add_theme_color_override("font_color", col)
	_hl_val.text = ("× %s" % _m(mult)) if is_mult else ("+" + Ui.fmt(int(it.value)))
	_hl_who.text = str(it.who)
	_hl_who.visible = str(it.who) != ""
	_hl_desc.text = str(it.desc)
	_hl.modulate.a = 1.0
	_set_glow(Prestige.frieze(world.state).ids if str(it.key) == "zierband" else PackedInt32Array())
	if is_mult:
		_target *= mult
		_m_acc *= mult
		_mult.text = "× %s" % _m(_m_acc)
	else:
		_target += int(it.value)
	Sfx.play("buy")

## Zierband: Die gezählte Reihe leuchtet hell auf der Pyramide, solange der Posten groß zu sehen ist [B v2 1:14:04].
func _set_glow(ids: PackedInt32Array) -> void:
	if _glow != null:
		_glow.queue_free()
		_glow = null
	if ids.is_empty():
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var box := BoxMesh.new()
	box.size = Vector3.ONE * Cfg.BRICK * 1.04
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1, 1, 1, 0.75)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	box.material = mat
	mm.mesh = box
	mm.instance_count = ids.size()
	for i in ids.size():
		mm.set_instance_transform(i, Transform3D(Basis(), world.state.layout.id_center(ids[i])))
	_glow = MultiMeshInstance3D.new()
	_glow.multimesh = mm
	world.add_child(_glow)

static func _m(x: float) -> String:
	return ("%.2f" % x).rstrip("0").rstrip(".").replace(".", ",")

# --- Rang-Karte ------------------------------------------------------------------
func _show_final() -> void:
	if not is_inside_tree():
		return
	_final = true
	_set_glow(PackedInt32Array())
	for c in _card.get_children():
		c.queue_free()
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	_card.add_child(v)
	_head(v)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 14)
	v.add_child(top)
	var rb := PanelContainer.new()
	var rs := StyleBoxFlat.new()
	rs.bg_color = Color(0.2, 0.15, 0.1)
	rs.border_color = Color(0.62, 0.45, 0.16)
	rs.set_border_width_all(3)
	rb.add_theme_stylebox_override("panel", rs)
	rb.custom_minimum_size = Vector2(110, 110)
	top.add_child(rb)
	var rl := Ui.label(str(_p.get("rank", "?")), 70, Color(0.98, 0.85, 0.5))
	rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	rb.add_child(rl)
	var tv := VBoxContainer.new()
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(tv)
	var tl := Ui.label(str(_p.get("title", "")), 22, INK)
	tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tv.add_child(tl)
	tv.add_child(Ui.label("PRESTIGE", 13, RED))
	tv.add_child(Ui.label(Ui.fmt(int(_p.get("prestige", 0))), 36, GOLD))
	v.add_child(HSeparator.new())
	var st: Dictionary = _p.get("stats", {})
	var c: Dictionary = world.state.crowned
	var rows := [
		["Gebaut in", Prestige.duration(float(st.get("time", 0.0)))],
		["Ziegel", "%s · %s golden" % [Ui.fmt(int(st.get("bricks", 0))), Ui.fmt(int(st.get("golden", 0)))]],
		["Schnitzereien", Ui.fmt(int(st.get("carved", 0)))],
		["Von Shabti gesetzt", Ui.fmt(int(st.get("shabti", 0)))],
		["Gekrönt von", str(c.get("by", ""))],
		["Gekrönt am", _date(str(c.get("date", "")))],
	]
	for r in rows:
		var h := HBoxContainer.new()
		var a := Ui.label(r[0], 16, Color(0.45, 0.35, 0.25))
		a.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(a)
		h.add_child(Ui.label(r[1], 16, INK))
		v.add_child(h)
	v.add_child(HSeparator.new())
	var cl := Ui.label("DIE CREW", 14, RED)
	cl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(cl)
	var crew := HFlowContainer.new()
	crew.alignment = FlowContainer.ALIGNMENT_CENTER
	crew.add_theme_constant_override("h_separation", 6)
	v.add_child(crew)
	for n in _p.get("crew", []):
		var chip := PanelContainer.new()
		chip.add_theme_stylebox_override("panel", Ui.dark_box(0.95))
		chip.add_child(Ui.label(str(n), 15, Color.WHITE))
		crew.add_child(chip)
	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(sp)
	var logo := Ui.label("PYRAMIDCOOP · gemeinsam gebaut", 13, GOLD)
	logo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(logo)
	_hint.text = "[F10] Karte speichern · [Esc] Weiter"

static func _date(iso: String) -> String:
	var p := iso.split("-")
	return "%s.%s.%s" % [p[2], p[1], p[0]] if p.size() == 3 else iso

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F10 and _final:
			_save_card()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("pause"):
			get_viewport().set_input_as_handled()
			if _final:
				close()
			else:
				_idx = 999
				_target = float(_p.get("prestige", 0))
				_shown = _target
				_show_final()

func _save_card() -> void:
	DirAccess.make_dir_recursive_absolute("user://karten")
	var path := "user://karten/%s.png" % SaveSystem.slug(str(world.state.crowned.get("name", "pyramide")))
	get_viewport().get_texture().get_image().save_png(path)
	hud.toast("Karte gespeichert: %s" % ProjectSettings.globalize_path(path))

func close() -> void:
	if world.local_player and world.local_player.camera:
		world.local_player.camera.make_current()
	_cam.queue_free()
	_set_glow(PackedInt32Array())
	hud._root.visible = true
	hud.set_menu(false)
	queue_free()
