class_name PlayerInteraction
extends Node
## Zielerfassung und Interaktion des lokalen Spielers (Steuerung nach Original [V]):
## 1 Hände · 2 Lehmschale · 3/B Hammer · LMB Hauptaktion (gehalten: weiter schöpfen) ·
## RMB Hände: pusten/fächeln, Hammer: Baupläne · E Benutzen · Q halten: abreißen · R drehen · G fallen lassen

var player: Player
## Tooltip am Fadenkreuz: {title, sub, lines:[[taste, text]]} – leer = keiner
var tip := {}
var target_kind := ""
var target_oid := -1
var target_sid := -1
var target_bkey := -1
var target_skey := -1
var _crank_cd := 0.0
var belt_dir := 0
var _belt_start := -1
var _belt_cur := -1
var target_pos := Vector3.ZERO
var place_cell := -1
var place_ok := false
var place_edge := false   # 0.9.11: Ziel ist am Stufenrand eine Reihe nach innen gerückt

var build_plan := ""
var build_rot := 0.0
var demolish_progress := 0.0
var _build_ghost: MeshInstance3D
var _build_pos := Vector3.ZERO
var _scoop_cd := 0.0
var _blow_cd := 0.0
var polish_motion := 0.0
var _polish_cd := 0.0
var _beam_cd := 0.0

const DEMOLISH_HOLD := 0.8

## Gebäude tragen: Taste „carry“ (Standard T, im Original E) gedrückt halten hebt auf – E bleibt fürs Benutzen (Nicks Wunsch)
var move_progress := 0.0
var _e_oid := -1          # Gebäude, auf dem die Tragen-Taste gerade gehalten wird
var carry_oid := -1       # Gebäude, das der Spieler trägt (aus state.held)
var _carry_spot := {}     # letzte Vorschau-Lage {pos, rot} oder {err}
var serve_peer := -1      # 0.9.21: Freund im Blick, dem man aus Kiste/Tablett etwas reicht (-1 = keiner)

func hold_progress() -> float:
	return maxf(demolish_progress, move_progress)

## Lässt sich das Ziel-Gebäude aufheben?
func _carryable(w: World, oid: int) -> bool:
	if not w.views.has(oid) or not w.state.objects.has(oid):
		return false
	return WorldState.can_carry_type(w.views[oid].type)

func _ready() -> void:
	_build_ghost = MeshInstance3D.new()
	_build_ghost.mesh = BoxMesh.new()
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(0.4, 0.8, 1.0, 0.35)
	_build_ghost.material_override = m
	_build_ghost.visible = false
	player.world.add_child.call_deferred(_build_ghost)
	_model_mat = m.duplicate()
	(_model_mat as StandardMaterial3D).shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL

## Durchscheinendes Modell beim Tragen (0.9.24, wie im Original statt einer Box). key = was gerade gezeigt wird.
var _model_ghost: Node3D
var _model_key := ""
var _model_mat: Material

## Steht gerade eine Bau-Vorschau (Kasten bei Gerüstdecks, sonst Modell)? Nur dann setzt ein Klick.
func ghost_shown() -> bool:
	return _build_ghost.visible or (is_instance_valid(_model_ghost) and _model_ghost.visible)

func _hide_model_ghost() -> void:
	if _model_ghost:
		_model_ghost.visible = false

func _show_model_ghost(w: World, o: Dictionary, pos: Vector3, rot: float, ok: bool, ok_color := Color(0.45, 1.0, 0.5, 0.4)) -> void:
	var key := "%s|%s" % [str(o.type), str(o.get("left", ""))]
	if key != _model_key or not is_instance_valid(_model_ghost):
		if is_instance_valid(_model_ghost):
			_model_ghost.queue_free()
		_model_ghost = WorldObjectView.ghost(w, o, w, _model_mat)
		_model_key = key
	_model_ghost.visible = true
	_model_ghost.global_position = pos
	_model_ghost.rotation = Vector3(0, rot, 0)
	(_model_mat as StandardMaterial3D).albedo_color = ok_color if ok else Color(1, 0.35, 0.3, 0.4)

## 0.9.36: Luftkegel der Ventilatoren als Kreissektor am Boden, mit heller Scheibe am Fuß [V v5 0:16:04, 0:11:20].
## extra = [[pos, rot], …] für den Ventilator in der Vorschau; gebaute Ventilatoren kommen immer dazu.
var _cones: MeshInstance3D

func _show_fan_cones(w: World, extra: Array, fill_on := true) -> void:
	if not is_instance_valid(_cones):
		_cones = MeshInstance3D.new()
		_cones.mesh = ImmediateMesh.new()
		_cones.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.vertex_color_use_as_albedo = true
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		_cones.material_override = m
		w.add_child(_cones)
	var fans := extra.duplicate()
	for o in w.state.objects.values():
		if o.type == "fan":
			fans.append([o.pos, float(o.rot), float(MachineSim.level_value_of("fan", o, "range"))])
	var im := _cones.mesh as ImmediateMesh
	im.clear_surfaces()
	_cones.visible = not fans.is_empty()
	if fans.is_empty():
		return
	var half := acos(Cfg.FAN_CONE_DOT)
	const SEG := 16
	var fill := Color(1, 1, 1, 0.10)
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for f in fans:
		var c: Vector3 = (f[0] as Vector3) + Vector3(0, 0.06, 0)
		for i in SEG:
			# Sektor (nur beim Planen gefüllt), dann Scheibe am Fuß
			for pair in ([[f[2], half], [0.8, PI]] if fill_on else [[0.8, PI]]):
				var a0: float = f[1] - pair[1] + 2.0 * pair[1] * i / SEG
				var a1: float = f[1] - pair[1] + 2.0 * pair[1] * (i + 1) / SEG
				for v in [c, c + Vector3(sin(a0), 0, cos(a0)) * pair[0], c + Vector3(sin(a1), 0, cos(a1)) * pair[0]]:
					im.surface_set_color(fill)
					im.surface_add_vertex(v)
	im.surface_end()
	im.surface_begin(Mesh.PRIMITIVE_LINES)
	var edge := Color(0.85, 0.93, 1.0, 0.85)
	for f in fans:
		var c: Vector3 = (f[0] as Vector3) + Vector3(0, 0.07, 0)
		var pts := [c]
		for i in SEG + 1:
			var a: float = f[1] - half + 2.0 * half * i / SEG
			pts.append(c + Vector3(sin(a), 0, cos(a)) * float(f[2]))
		pts.append(c)
		for i in pts.size() - 1:
			im.surface_set_color(edge)
			im.surface_add_vertex(pts[i])
			im.surface_set_color(edge)
			im.surface_add_vertex(pts[i + 1])
	im.surface_end()

func on_tool_changed() -> void:
	if player.tool != Player.TOOL_HAMMER:
		build_plan = ""

## Pläne, die im Feldraster verlegt werden (Bänder und Wellen).
func is_belt_plan() -> bool:
	return build_plan in Cfg.BELT_KINDS or build_plan in Cfg.SHAFT_KINDS

func _check(w: World, k: int, d: int) -> String:
	if build_plan in Cfg.SHAFT_KINDS:
		return PowerSim.check_tile(w.state, k, build_plan, d)
	return BeltSim.check_tile(w.state, k, build_plan, d)

func start_build(plan_id: String) -> void:
	build_plan = plan_id
	_belt_start = -1
	belt_dir = BeltSim.dir_from_yaw(player.rotation.y)
	var s := World.footprint(plan_id)
	(_build_ghost.mesh as BoxMesh).size = Vector3(s * 1.6, 1.0 if not WorldState.is_monument(plan_id) else 3.0, s * 1.6)
	if plan_id == "steinrampe":
		(_build_ghost.mesh as BoxMesh).size = Vector3(Cfg.BRICK, Cfg.BRICK * 0.5, Cfg.BRICK * Cfg.RAMP_LEN)
	if WorldState.is_deck(plan_id):
		var sz: Vector2i = Cfg.DECK_SIZE[plan_id]
		(_build_ghost.mesh as BoxMesh).size = Vector3(sz.x * Cfg.BRICK, 0.3, sz.y * Cfg.BRICK)
	player.set_tool(Player.TOOL_HAMMER)

func _world() -> World:
	return player.world

func _active() -> bool:
	return not player.input_blocked and player.collapsed_t <= 0.0 and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and player.station_oid < 0

func _process(delta: float) -> void:
	_scoop_cd = maxf(0.0, _scoop_cd - delta)
	_blow_cd = maxf(0.0, _blow_cd - delta)
	var w := _world()
	if w == null or w.state == null or player.camera == null:
		return
	var inv := player.inventory()
	var stack_n := (inv.get("stack", []) as Array).size()
	var moving := player.velocity.length() > 0.5 and player.is_on_floor()
	carry_oid = w.state.held_of(player.player_name)
	if carry_oid >= 0 and player.tool != Player.TOOL_HANDS:
		player.set_tool(Player.TOOL_HANDS)   # beim Tragen hält man nur das Gebäude [V]
	player.viewmodel.set_carry(w.state.held[carry_oid].o if carry_oid >= 0 else {}, w)
	var cs: Array = inv.get("carried", [])
	var csid := int(cs[0]) if cs.size() > 0 and w.state.shabti.has(int(cs[0])) else -1
	player.viewmodel.set_shabti(csid, int(w.state.shabti[csid].tier) if csid >= 0 else 0)
	player.viewmodel.update_state(player.tool, int(inv.get("bowl", 0)), inv.get("stack", []), moving, delta)
	_update_target(w, inv)
	if carry_oid < 0 and target_kind == "object" and not tip.is_empty() and _carryable(w, target_oid):
		tip = tip.duplicate(true)
		if not tip.has("lines"):
			tip.lines = []
		tip.lines.append(["%s gedrückt halten" % Settings.key_name("carry"), "Aufheben"])
	var beam := _beam_target(w)
	if not beam.is_empty():
		tip = {"title": "Hochbeamen", "sub": "Das Mutterschiff mag keine Unordnung.", "lines": [["Linksklick", "Halten und übers Lager ziehen"]]}
	if not _active():
		demolish_progress = 0.0
		move_progress = 0.0
		_e_oid = -1
		return
	# Tragen-Taste gehalten: nach MOVE_HOLD aufheben; früh losgelassen → nichts
	if _e_oid >= 0:
		if not Input.is_action_pressed("carry"):
			_e_oid = -1
			move_progress = 0.0
		elif target_kind != "object" or target_oid != _e_oid:
			_e_oid = -1
			move_progress = 0.0
		else:
			move_progress += delta / Cfg.MOVE_HOLD
			if move_progress >= 1.0:
				w.req_carry.rpc_id(1, _e_oid)
				_e_oid = -1
				move_progress = 0.0
	# Beim Tragen: Q halten packt ein [V]
	if carry_oid >= 0:
		if Input.is_action_pressed("demolish"):
			demolish_progress += delta / DEMOLISH_HOLD
			if demolish_progress >= 1.0:
				demolish_progress = 0.0
				w.req_pack.rpc_id(1)
		else:
			demolish_progress = 0.0
		return
	# Lager abbauen [V]: Linksklick halten, der Strahl holt alles unter dem Fadenkreuz hoch
	_beam_cd = maxf(0.0, _beam_cd - delta)
	if not beam.is_empty() and Input.is_action_pressed("primary") and _beam_cd <= 0.0:
		_beam_cd = 0.2
		w.req_beam.rpc_id(1, str(beam[0]), int(beam[1]))
	# Gehaltene Aktionen
	if Input.is_action_pressed("primary") and player.tool == Player.TOOL_BOWL and target_kind == "clay" and _scoop_cd <= 0.0:
		_scoop_cd = float(w.state.bowl_level(player.player_name)[2])
		w.req_scoop.rpc_id(1, target_pos)
	if Input.is_action_pressed("secondary") and player.tool == Player.TOOL_HANDS and _blow_cd <= 0.0:
		var fan := w.state.fan_hand_mult(player.player_name) > 0.0
		if target_kind == "object" and w.views.has(target_oid) and w.views[target_oid].type == "goldtiegel":
			_blow_cd = 0.2
			player.viewmodel.blow()
			w.req_tiegel_blow.rpc_id(1, target_oid)
		elif target_kind == "object" and w.views.has(target_oid) and w.views[target_oid].type == "herd":
			_blow_cd = 0.2
			player.viewmodel.blow()
			w.req_herd_blow.rpc_id(1, target_oid)
		elif fan or (target_kind == "object" and w.views.has(target_oid) and w.views[target_oid].type == "rack"):
			_blow_cd = 0.2
			player.viewmodel.blow()
			w.req_blow.rpc_id(1, target_oid, player.head.global_position, player.aim_dir())
	# Polieren: E halten und Maus bewegen [B]
	var pol_stone: bool = target_kind == "object" and w.views.has(target_oid) and w.views[target_oid].type == "polierstein"
	var polishing: bool = player.tool == Player.TOOL_HANDS and target_kind == "object" and w.views.has(target_oid) \
		and pol_stone and int(w.views[target_oid].data.get("mud", 0)) > 0 \
		and Input.is_action_pressed("interact")
	player.look_locked = polishing
	_polish_cd -= delta
	if polishing and _polish_cd <= 0.0:
		_polish_cd = 0.1
		if polish_motion > 0.0:
			# Polierstein: zügiges Schrubben (~50 px je 0,1 s) erreicht die Server-Grenze von einem Ziegel je Schrubbzeit
			w.req_polish.rpc_id(1, target_oid, polish_motion * 0.006)
			player.viewmodel.blow()
		polish_motion = 0.0
	# Kurbeln / im Tretrad laufen: Linke Maustaste gedrückt halten [V]
	_crank_cd = maxf(0.0, _crank_cd - delta)
	if Input.is_action_pressed("primary") and player.tool == Player.TOOL_HANDS and target_kind == "object" \
			and w.views.has(target_oid) and w.views[target_oid].type in ["handkurbel", "tretrad"] and _crank_cd <= 0.0:
		_crank_cd = 0.25
		w.req_crank.rpc_id(1, target_oid)
		player.viewmodel.swing()
	if player.tool == Player.TOOL_HAMMER and build_plan == "" and target_kind in ["object", "belt", "shaft"] and Input.is_action_pressed("demolish"):
		demolish_progress += delta / DEMOLISH_HOLD
		if demolish_progress >= 1.0:
			demolish_progress = 0.0
			if target_kind == "shaft":
				w.req_shaft_remove.rpc_id(1, target_skey)
			elif target_kind == "belt":
				w.req_belt_remove.rpc_id(1, target_bkey)
			else:
				w.req_sell.rpc_id(1, target_oid)
	else:
		demolish_progress = 0.0

func _update_target(w: World, inv: Dictionary) -> void:
	target_kind = ""
	target_oid = -1
	target_sid = -1
	target_bkey = -1
	target_skey = -1
	place_cell = -1
	place_edge = false
	tip = {}
	var reach := w.state.place_reach(player.player_name)
	var cam := player.camera
	var fwd := -cam.global_transform.basis.z
	var from := cam.global_position
	if player.view_mode == 2:
		# von vorne: aus dem Kopf in Blickrichtung der Figur zielen
		fwd = player.aim_dir()
		from = player.head.global_position
	elif player.third_person:
		# Third-Person: entlang der Fadenkreuz-Linie, aber erst ab Höhe der Figur zielen (gleiche Reichweite)
		from += fwd * maxf(0.0, fwd.dot(player.head.global_position - from))
	var dist := maxf(reach, Cfg.INTERACT_REACH) + (12.0 if build_plan != "" else 0.0)
	var to := from + fwd * dist
	var q := PhysicsRayQueryParameters3D.create(from, to,
		WorldBuilder.L_WORLD | WorldBuilder.L_PYRAMID | WorldBuilder.L_INTERACT | WorldBuilder.L_LOOSE)
	q.exclude = [player.get_rid()]
	var hit := player.get_world_3d().direct_space_state.intersect_ray(q)
	var collider: Object = hit.get("collider")
	var hit_dist := from.distance_to(hit.position) if not hit.is_empty() else 999.0
	if collider and collider.has_meta("kind"):
		target_kind = collider.get_meta("kind")
		target_oid = int(collider.get_meta("oid", -1))
		target_sid = int(collider.get_meta("sid", -1))
		target_bkey = int(collider.get_meta("bkey", -1))
		target_skey = int(collider.get_meta("skey", -1))
		target_pos = hit.position
	_build_ghost.visible = false
	_hide_model_ghost()
	if is_instance_valid(_cones):
		_cones.visible = false
	w.pyramid.show_ghost(-1, false)
	if not (player.tool == Player.TOOL_HAMMER and is_belt_plan()):
		w.belts.show_ghosts([], false)
	serve_peer = -1
	if carry_oid >= 0 and w.state.held.has(carry_oid):
		_update_carry_ghost(w, hit)
		_update_serve(w)
		return
	# Nicht-Pyramiden-Objekte nur in Griffweite
	if target_kind in ["clay", "object", "loose", "shabti", "belt", "shaft"] and hit_dist > Cfg.INTERACT_REACH + 0.6:
		if not (target_kind == "object" and w.views.has(target_oid) and WorldState.is_monument(w.views[target_oid].type)):
			target_kind = ""
	if player.tool == Player.TOOL_HAMMER:
		if is_belt_plan():
			_update_belt_ghost(w, hit)
		elif build_plan == "meissel":
			_update_chisel(w, hit, reach)
		elif build_plan != "":
			_update_build_ghost(w, hit)
		elif target_kind == "object" and w.views.has(target_oid):
			tip = w.views[target_oid].tip(w.state, player.player_name, player.tool)
		elif target_kind == "belt" and w.state.belts.has(target_bkey):
			tip = belt_tip(w, target_bkey)
		elif target_kind == "shaft" and w.state.shafts.has(target_skey):
			tip = shaft_tip(w, target_skey)
		return
	var carried: Array = inv.get("carried", [])
	if target_kind == "shabti" and w.state.shabti.has(target_sid):
		var sh: Dictionary = w.state.shabti[target_sid]
		tip = {"title": "%s · %s-Shabti" % [sh.name, Cfg.SHABTI_TIERS[int(sh.tier)]],
			"sub": ("Streik – die Teamkasse ist leer" if bool(sh.get("strike", false)) else str(sh.status)),
			"lines": [["F", "Profil"]]}
		if player.tool == Player.TOOL_HANDS:
			tip.lines.push_front(["Linksklick", "Aufheben"])
		return
	if carried.size() > 0 and player.tool == Player.TOOL_HANDS and target_kind == "object" and w.views.has(target_oid) \
			and ShabtiSim.job_slots(w.views[target_oid].type) > 0:
		tip = w.views[target_oid].tip(w.state, player.player_name, player.tool)
		return
	var stack: Array = inv.get("stack", [])
	var tid := w.state.pushed_trolley(player.player_name)
	if tid >= 0 and not (w.state.objects[tid].bricks as Array).is_empty():
		stack = w.state.objects[tid].bricks   # aus dem Karren setzen
	# Ziegel setzen
	if player.tool == Player.TOOL_HANDS and stack.size() > 0 and not hit.is_empty() and target_kind in ["pyramid", ""] and hit_dist <= reach:
		var p: Vector3 = hit.position + hit.normal * (Cfg.BRICK * 0.5)
		var up: bool = (hit.normal as Vector3).y > 0.7
		var cell := w.state.layout.world_to_cell(p)
		if cell < 0 and up:
			cell = w.state.layout.world_to_cell(p, true)   # 0.9.11: am Stufenrand eine Reihe nach innen
			place_edge = cell >= 0
		if cell >= 0 and w.state.placed[cell] == 0:
			place_cell = cell
			place_ok = w.state.can_place(cell)
	var crown_here := place_cell >= 0 and place_cell == w.state.capstone_id()
	w.pyramid.show_ghost(place_cell, place_ok or (crown_here and w.state.capstone_ready()))
	if crown_here:
		if w.state.capstone_ready():
			tip = {"title": "Schlussstein · Pyramide krönen",
				"sub": "Auf dem Gipfel: %d / %d · alle müssen oben stehen · dein oberster Ziegel wird zur Spitze" % [w.summit.size(), maxi(1, w.summit_total)],
				"lines": [["E", "Pyramide krönen"]]}
		else:
			tip = {"title": "Schlussstein", "sub": "Kommt ganz zum Schluss – erst muss der Rest der Pyramide stehen", "lines": []}
		return
	if place_cell >= 0:
		var mat: int = stack[-1]
		var l := w.state.layout.decode(place_cell).x
		var hole := w.state.holes.has(place_cell)
		var val := 0 if hole else roundi(Cfg.layer_value(l, w.state.layout.layers) * Cfg.coin_mult(mat))
		tip = {"title": "%s · %s %s" % [Cfg.mat_name(mat).capitalize(),Ui.fmt(val), "Münze" if val == 1 else "Münzen"],
			"sub": ("Blockiert – hier steht ein Band oder Gebäude" if not place_ok
				else "Stufenrand: Die Ebene darüber beginnt eine Reihe weiter innen" if place_edge
				else "Hier war schon ein Ziegel – ein gestopftes Loch zahlt nichts" if hole else ""),
			"lines": [["Linksklick", "Platzieren (%d übrig)" % stack.size()]] if place_ok else []}
		return
	match target_kind:
		"pyramid":
			# 0.9.11: nicht mehr stumm – sagen, warum hier gerade nichts gesetzt wird
			if player.tool == Player.TOOL_HANDS and hit_dist <= reach:
				var hl := w.state.layout.world_to_cell((hit.position as Vector3) - (hit.normal as Vector3) * (Cfg.BRICK * 0.5))
				var hn := (w.state.layout.decode(hl).x + 1) if hl >= 0 else 0
				if stack.is_empty():
					tip = {"title": "Pyramide" + (" · Ebene %d" % hn if hn > 0 else ""), "sub": "Keine Ziegel in der Hand – hol welche aus der Form oder vom Lager", "lines": []}
		"clay":
			tip = {"title": "Lehmhaufen", "sub": "Nilschlamm · %d g pro Schöpfer" % int(w.state.bowl_level(player.player_name)[1]),
				"lines": [["Linksklick", "Schöpfen (halten)"]] if player.tool == Player.TOOL_BOWL else [["2", "Lehmschale nehmen"]]}
		"object":
			if w.views.has(target_oid):
				tip = w.views[target_oid].tip(w.state, player.player_name, player.tool)
				if w.views[target_oid].type == "schabti_markt":
					tip = market_tip(w, w.views[target_oid].market_slot(target_pos), tip)
		"belt":
			if w.state.belts.has(target_bkey):
				tip = belt_tip(w, target_bkey)
		"shaft":
			if w.state.shafts.has(target_skey):
				tip = shaft_tip(w, target_skey)
		"loose":
			var lmat := int(w.state.loose.get(target_oid, {}).get("mat", 1))
			tip = {"title": Cfg.mat_name(lmat).capitalize(), "sub": "", "lines": [["Linksklick", "Aufheben"]] if player.tool == Player.TOOL_HANDS else []}

## Tooltip am Shabti-Markt je nach Platz [V v3 0:30:06: „LMB kaufen · Material · Preis“, F Profil, Hinweis bei Geldmangel]
func market_tip(w: World, slot: int, base: Dictionary) -> Dictionary:
	var ws := w.state
	if ws.placed_count < Cfg.SHABTI_MARKET_UNLOCK:
		return base
	if slot == Cfg.SHABTI_OFFERS:
		var gc := ShabtiSim.gong_cost(ws)
		return {"title": "Gong · neue Gesichter", "sub": ("Es fehlen %s Münzen" % Ui.fmt(gc - ws.coins)) if ws.coins < gc else "Alle drei Plätze werden sofort neu besetzt",
			"lines": [["Linksklick", "Läuten · %s" % Ui.fmt(gc)]] if player.tool == Player.TOOL_HANDS else []}
	if slot < 0 or slot >= ws.offers.size():
		return base
	var o: Dictionary = ws.offers[slot]
	if ShabtiSim.is_sold(o):
		return {"title": "Verkauft · %s" % o.name, "sub": "Gekauft von %s · neue Gesichter mit dem Gong oder in %s" % [o.by, TraderMenu._mmss(Cfg.SHABTI_OFFER_REFRESH - ws.offer_t)], "lines": []}
	var price := int(o.price)
	var t := {"title": "%s · %s-Shabti" % [o.name, Cfg.SHABTI_TIERS[int(o.tier)]],
		"sub": ("Es fehlen %s Münzen" % Ui.fmt(price - ws.coins)) if ws.coins < price else "Lohn %d / Minute" % ShabtiSim.wage(o),
		"lines": [["F", "Profil"]]}
	if player.tool == Player.TOOL_HANDS:
		t.lines.push_front(["Linksklick", "Kaufen · %s" % Ui.fmt(price)])
	return t

const DIR_NAMES := ["Süden", "Osten", "Norden", "Westen"]

func belt_tip(w: World, k: int) -> Dictionary:
	var t: Dictionary = w.state.belts[k]
	var items: Array = w.state.belt_items.get(k, [])
	var stack_n := (player.inventory().get("stack", []) as Array).size()
	var tp := {"title": str(Cfg.PLANS[t.t].name), "sub": "", "lines": []}
	match str(t.t):
		"rollsteig":
			tp.sub = "Trägt dich in Pfeilrichtung"
		"rampe":
			tp.sub = ("Hinauf" if bool(t.get("u", true)) else "Hinunter") + " · %d Ziegel" % items.size()
		"sortierer":
			var parts := []
			for m in [Cfg.MAT_PLAIN, Cfg.MAT_POLISHED, Cfg.MAT_GLAZED, Cfg.MAT_GOLD]:
				parts.append("%s → %s" % [Cfg.MAT_NAMES[m].capitalize(), BeltSim.SIDE_NAMES[int(t.rule.get(str(m), 0))]])
			tp.sub = " · ".join(parts.slice(0, 2))
		_:
			tp.sub = "%d Ziegel · %s" % [items.size(), "Band läuft %d %% schneller" % int(Cfg.TEAM_UPGRADES.geschmierte_rollen.vals[w.state.team_lvl("geschmierte_rollen")]) if w.state.team_lvl("geschmierte_rollen") > 0 else "Talgachsen aus der Werkbude machen es schneller"]
	if BeltSim.dead_end(w.state, k):
		tp.sub = "Sackgasse: hier holt niemand etwas ab · " + tp.sub
	if player.tool == Player.TOOL_HAMMER:
		var cost := int(Cfg.PLANS[t.t].cost)
		var refund := cost if w.state.play_time - float(t.get("t0", 0.0)) <= Cfg.SELL_FULL_REFUND_S else cost / 2
		tp.lines.append(["Q GEDRÜCKT HALTEN", "Entfernen +%s" % Ui.fmt(refund)])
	elif player.tool == Player.TOOL_HANDS and t.t != "rollsteig":
		if stack_n > 0:
			tp.lines.append(["Linksklick", "Ziegel drauflegen"])
		if t.t == "sortierer":
			var mat := _held_mat()
			tp.lines.append(["E", "%s nach %s schicken" % [Cfg.MAT_NAMES[Cfg.kind(mat)].capitalize(), BeltSim.SIDE_NAMES[(int(t.rule.get(str(Cfg.kind(mat)), 0)) + 1) % 3]]])
		elif items.size() > 0:
			var front := int(items[0][1])
			tp.lines.append(["E", "%s nehmen" % (Cfg.MAT_NAMES[front] if front in [Cfg.MAT_CLAY, Cfg.MAT_GOLDCHIP] else "Ziegel")])
	return tp

func shaft_tip(w: World, k: int) -> Dictionary:
	var t: Dictionary = w.state.shafts[k]
	var rpm := float(w.state.power.get("s", {}).get(k, 0.0))
	var tp := {"title": str(Cfg.PLANS[t.t].name), "sub": ("dreht mit %s U/min" % PowerSim._n(rpm)) if rpm > 0.0 else "steht still", "lines": []}
	if t.t == "tempo":
		tp.sub += " · %s Tempo, %s Kraft" % [PowerSim.ratio_text(float(t.r)), PowerSim.ratio_text(1.0 / float(t.r))]
		tp.lines.append(["F", "Drehzahlräder"])
	if player.tool == Player.TOOL_HAMMER:
		var cost := int(Cfg.PLANS[t.t].cost)
		var refund := cost if w.state.play_time - float(t.get("t0", 0.0)) <= Cfg.SELL_FULL_REFUND_S else cost / 2
		tp.lines.append(["Q GEDRÜCKT HALTEN", "Entfernen +%s" % Ui.fmt(refund)])
	return tp

func _held_mat() -> int:
	var st: Array = player.inventory().get("stack", [])
	return int(st[-1]) if st.size() > 0 else Cfg.MAT_POLISHED

func _aim_tile(w: World, hit: Dictionary) -> int:
	if hit.is_empty():
		return -1
	var p: Vector3 = hit.position + hit.normal * 0.15
	if hit.get("collider") and hit.collider.has_meta("bkey"):
		return int(hit.collider.get_meta("bkey"))
	if hit.get("collider") and hit.collider.has_meta("skey"):
		return int(hit.collider.get_meta("skey"))
	return BeltSim.world_to_tile(w.state, p)

func belt_keys() -> Array:
	if _belt_cur < 0:
		return []
	if _belt_start >= 0 and Cfg.PLANS[build_plan].get("line", false):
		return BeltSim.line(_belt_start, _belt_cur).slice(0, 40)
	return [_belt_cur]

func _update_belt_ghost(w: World, hit: Dictionary) -> void:
	_belt_cur = _aim_tile(w, hit)
	if _belt_start >= 0 and _belt_cur >= 0:
		# beim Ziehen auf der Starthöhe bleiben
		var c := BeltSim.unkey(_belt_cur)
		_belt_cur = BeltSim.key(c.x, c.y, BeltSim.unkey(_belt_start).z)
	var keys := belt_keys()
	var d := belt_dir
	if keys.size() > 1:
		d = BeltSim.line_dir(keys[0], keys[-1], belt_dir)
	if Input.is_key_pressed(KEY_CTRL):
		d = (d + 2) % 4
	var ok := keys.size() > 0
	var n_ok := 0
	for k in keys:
		if _check(w, k, d) == "":
			n_ok += 1
	ok = n_ok > 0 and w.state.coins >= int(Cfg.PLANS[build_plan].cost)
	w.belts.show_ghosts(keys, ok, d)
	var p: Dictionary = Cfg.PLANS[build_plan]
	var why := _check(w, keys[0], d) if keys.size() > 0 else ""
	tip = {"title": "%s · %d pro Stück" % [p.name, int(p.cost)],
		"sub": ("%d Felder · %s" % [n_ok, Ui.fmt(n_ok * int(p.cost))]) if n_ok > 0 else why,
		"lines": [["Linke Maustaste GEDRÜCKT HALTEN", "ziehen zum Verlegen"] if p.get("line", false) else ["Linksklick", "Bauen"], ["R", "Pfeil drehen"], ["STRG", "umkehren"], ["Q GEDRÜCKT HALTEN", "entfernen"]]}

func _belt_commit(w: World) -> void:
	var keys := belt_keys()
	if keys.is_empty():
		_belt_start = -1
		return
	var a: int = keys[0]
	var b: int = keys[-1]
	var d := belt_dir
	if keys.size() > 1:
		d = BeltSim.line_dir(a, b, belt_dir)
	if Input.is_key_pressed(KEY_CTRL):
		if keys.size() > 1:
			var tmp := a
			a = b
			b = tmp
		d = (d + 2) % 4
	player.viewmodel.swing()
	if build_plan in Cfg.SHAFT_KINDS:
		w.req_shaft_line.rpc_id(1, build_plan, a, b, d)
	else:
		w.req_belt_line.rpc_id(1, build_plan, a, b, d)
	_belt_start = -1

## Maurermeißel: der angezielte Pyramidenziegel
var chisel_cell := -1
func _update_chisel(w: World, hit: Dictionary, reach: float) -> void:
	chisel_cell = -1
	if hit.is_empty() or (hit.position as Vector3).distance_to(player.camera.global_position) > reach + 1.0:
		tip = {"title": "Ziegelbrecher", "sub": "Zeig auf einen Ziegel der Pyramide", "lines": []}
		return
	var cell := w.state.layout.world_to_cell((hit.position as Vector3) - (hit.normal as Vector3) * (Cfg.BRICK * 0.5))
	if cell < 0 or w.state.placed[cell] == 0:
		tip = {"title": "Ziegelbrecher", "sub": "Zeig auf einen Ziegel der Pyramide", "lines": []}
		return
	chisel_cell = cell
	var ok := w.state.can_chisel(cell)
	w.pyramid.show_ghost(cell, ok)
	var owned := int(w.state.plans_bought.get("meissel", 0)) > 0
	tip = {"title": "Ziegelbrecher · %s" % Cfg.mat_name(int(w.state.placed[cell])),
		"sub": ("Der Ziegel geht dabei verloren." if owned else "Einmalig %s Münzen, danach gratis. Der Ziegel geht dabei verloren." % Ui.fmt(int(Cfg.PLANS.meissel.cost))) if ok else "Darauf liegt noch ein Ziegel",
		"lines": [["Linksklick", "Herausschlagen"]] if ok else []}

func _update_build_ghost(w: World, hit: Dictionary) -> void:
	if hit.is_empty():
		return
	if WorldState.is_deck(build_plan):
		_update_deck_ghost(w, hit)
		return
	_build_pos = hit.position
	_build_pos.y = 0.0 if _build_pos.y < 0.6 else _build_pos.y
	# 0.9.34: derselbe Weg wie beim Server (Einrasten, Drehung, Begründung)
	var spot := w.place_spot(build_plan, _build_pos, build_rot)
	var rot := build_rot
	if spot.has("pos"):
		_build_pos = spot.pos
		rot = float(spot.rot)
	var plan: Dictionary = Cfg.PLANS[build_plan]
	var price := Cfg.plan_price(build_plan, int(w.state.plans_bought.get(build_plan, 0)))
	var why := str(spot.get("err", ""))
	if why == "" and w.state.coins < price:
		why = "In der Teamkasse fehlen noch %s." % Ui.fmt(price - w.state.coins)
	# Vorschau in voller Größe: grün = geht, rot = blockiert oder zu teuer [V v5 0:11:20, vS 1:18:52]
	_show_model_ghost(w, WorldState.new_object_data(build_plan, Vector3.ZERO, 0.0), _build_pos, rot, why == "")
	if build_plan in ["fan", "rack"]:
		_show_fan_cones(w, [[_build_pos, rot]] if build_plan == "fan" else [])
	tip ={"title": "%s bauen · %s" % [str(plan.name), Ui.fmt(price)], "sub": why if why != "" else build_hint(w, build_plan, _build_pos, rot),
		"lines": [["Linksklick", "Bauen"], ["R", "Drehen"]] if why == "" else [["R", "Drehen"]]}

## Was das Gebäude an dieser Stelle bewirken würde [V v5 0:11:20 Form, 0:16:04 Ventilator, vS 1:19:04 Wurfgerät; Wortlaut eigen]
func build_hint(w: World, type: String, pos: Vector3, rot: float) -> String:
	match type:
		"fan":
			var n := 0
			var fwd := Vector3(sin(rot), 0, cos(rot))
			for o in w.state.objects.values():
				var to: Vector3 = (o.pos as Vector3) - pos
				to.y = 0
				if o.type == "rack" and to.length() <= Cfg.FAN_RANGE and (to.length() < 0.5 or fwd.dot(to.normalized()) > Cfg.FAN_CONE_DOT):
					n += 1
			return "Luftstrom +%d %% · %s m · erreicht %d %s" % [int(Cfg.FAN_DRY_BONUS * 100), PowerSim._n(Cfg.FAN_RANGE), n, "Formgestell" if n == 1 else "Formgestelle"]
		"rack":
			var r := w.state.fan_rate_at(pos)
			return "Hier trocknet es ×%s schneller" % PowerSim._n(r) if r > 1.0 else "Hier hilft nichts beim Trocknen"
		"ziegeltribok", "taubenschlag":
			return "Wurfweite %s m" % PowerSim._n(Cfg.TRIBOK_RANGE if type == "ziegeltribok" else Cfg.TAUBEN_RANGE)
	return str(Cfg.PLANS[type].get("short", ""))

## Baugerüst: Zielpunkt aus WorldState.deck_aim (Stufenoberseite → dieses Feld, Stufenwand → Oberkante dieser Stufe). Die Lage rechnet WorldState.deck_place aus – derselbe Weg wie beim Server.
func _update_deck_ghost(w: World, hit: Dictionary) -> void:
	_build_pos = WorldState.deck_aim(hit.position, hit.normal)
	var pl := w.state.deck_place(build_plan, _build_pos, build_rot)
	var plan: Dictionary = Cfg.PLANS[build_plan]
	var price := Cfg.plan_price(build_plan, int(w.state.plans_bought.get(build_plan, 0)))
	_build_ghost.visible = true
	var mat := _build_ghost.material_override as StandardMaterial3D
	if pl.has("err"):
		_build_ghost.global_position = _build_pos
		_build_ghost.rotation.y = 0.0
		mat.albedo_color = Color(1, 0.35, 0.3, 0.35)
		tip = {"title": str(plan.name), "sub": str(pl.err), "lines": []}
		return
	var rot := float(pl.rot)
	_build_ghost.rotation.y = rot
	_build_ghost.global_position = (pl.pos as Vector3) + Basis(Vector3.UP, rot) * WorldState.deck_center_local(build_plan) + Vector3(0, -0.15, 0)
	var ok := w.state.coins >= price
	mat.albedo_color = Color(0.4, 0.8, 1.0, 0.35) if ok else Color(1, 0.35, 0.3, 0.35)
	tip = {"title": "%s · %s" % [str(plan.name), Ui.fmt(price)], "sub": "Hängt an der Stufenkante und ragt nach außen" if ok else "Nicht genug Münzen",
		"lines": [["Linksklick", "Bauen"], ["R", "An einer Ecke: Seite wählen"]]}

## 0.9.21: Kiste oder Tablett in den Händen [V vI 0:47:40]: Freund anschauen = bedienen (Linksklick [A]),
## R = selbst trinken [V], Tragen-Taste = absetzen [V, im Original E]. Linksklick ins Leere setzt wie sonst ab.
func _update_serve(w: World) -> void:
	var o: Dictionary = w.state.held[carry_oid].o
	if str(o.type) != "tablett":
		return
	serve_peer = friend_in_sight(w)
	var lines := []
	var sub := "Freund anschauen zum Bedienen"
	if serve_peer >= 0:
		_build_ghost.visible = false
		_hide_model_ghost()
		sub = ""
		lines.append(["Linksklick", "%s %s reichen" % [w.name_of(serve_peer), HerdSim.serve_noun(o)]])
	elif not _carry_spot.has("err"):   # blockiert: der rote Vorschaukasten zeigt es, der Hinweis bleibt [V]
		lines.append(["Linksklick", "Absetzen"])
	lines.append([Settings.key_name("rotate"), "Selbst trinken"])
	if not _carry_spot.has("err"):
		lines.append([Settings.key_name("carry"), "Absetzen"])
	var info := HerdSim.tray_lines(o)
	tip = {"title": str(info[0]), "sub": sub, "lines": lines}

## Mitspieler, den man gerade anschaut und der nah genug steht (Peer-ID, -1 = keiner)
func friend_in_sight(w: World) -> int:
	var from := player.camera.global_position
	var fwd := -player.camera.global_transform.basis.z
	if player.view_mode == 2:
		from = player.head.global_position
		fwd = player.aim_dir()
	var best := -1
	var best_d := INF
	for c in w.players_root.get_children():
		var p := c as Player
		if p == null or p == player:
			continue
		var d := player.global_position.distance_to(p.global_position)
		var to := p.global_position + Vector3(0, 1.2, 0) - from
		if d > Cfg.SERVE_REACH or to.length() < 0.05 or fwd.dot(to.normalized()) < Cfg.SERVE_CONE:
			continue
		if d < best_d:
			best = p.peer_id
			best_d = d
	return best

## Getragenes Gebäude: Vorschau in voller Größe am Ziel, grün = frei, rot = blockiert [V]
func _update_carry_ghost(w: World, hit: Dictionary) -> void:
	var o: Dictionary = w.state.held[carry_oid].o
	var type := str(o.type)
	var title := "Trägt · %s" % WorldState._plan_name(type)
	var pack := ["Q gedrückt halten", "Einpacken +%s" % Ui.fmt(w.sell_refund(o))]
	if hit.is_empty() or player.global_position.distance_to(hit.position) > 10.0:
		_carry_spot = {"err": "Zu weit weg"}
		tip = {"title": title, "sub": "", "lines": [["R", "Drehen"], pack]}
		return
	var aim: Vector3 = hit.position
	if WorldState.is_deck(type):
		aim = WorldState.deck_aim(hit.position, hit.normal)
	elif aim.y < 0.6:
		aim.y = 0.0
	_carry_spot = w.place_spot(type, aim, build_rot)
	var bm := _build_ghost.mesh as BoxMesh
	var s := World.footprint(type)
	bm.size = Vector3(s * 1.6, 1.0, s * 1.6)
	if WorldState.is_deck(type):
		var sz: Vector2i = Cfg.DECK_SIZE[type]
		bm.size = Vector3(sz.x * Cfg.BRICK, 0.3, sz.y * Cfg.BRICK)
	elif type == "steinrampe":
		bm.size = Vector3(Cfg.BRICK, Cfg.BRICK * 0.5, Cfg.BRICK * Cfg.RAMP_LEN)
	var model := not WorldState.is_deck(type)   # Gerüstdecks behalten den flachen Kasten (Lage über der Stufe)
	_build_ghost.visible = not model
	var mat := _build_ghost.material_override as StandardMaterial3D
	if _carry_spot.has("err"):
		if model:
			_show_model_ghost(w, o, aim, build_rot, false)
		_build_ghost.global_position = aim + Vector3(0, bm.size.y * 0.5, 0)
		_build_ghost.rotation.y = build_rot
		mat.albedo_color = Color(1, 0.35, 0.3, 0.35)
		tip = {"title": title, "sub": str(_carry_spot.err), "lines": [["R", "Drehen"], pack]}
		return
	var rot := float(_carry_spot.rot)
	var p: Vector3 = _carry_spot.pos
	if model:
		_show_model_ghost(w, o, p, rot, true)
	if type == "rack":   # 0.9.37: Formgestell tragen zeigt die Kegelkanten gebauter Ventilatoren [V v5 0:11:20]
		_show_fan_cones(w, [], false)
	_build_ghost.rotation.y = rot
	if WorldState.is_deck(type):
		_build_ghost.global_position = p + Basis(Vector3.UP, rot) * WorldState.deck_center_local(type) + Vector3(0, -0.15, 0)
	else:
		_build_ghost.global_position = p + Vector3(0, bm.size.y * 0.5, 0)
	mat.albedo_color = Color(0.45, 1.0, 0.5, 0.35)
	tip = {"title": title, "sub": "", "lines": [["Linksklick", "Absetzen"], ["R", "Drehen"], pack]}

func _unhandled_input(event: InputEvent) -> void:
	if not _active():
		return
	var w := _world()
	if w == null or w.state == null:
		return
	var inv := player.inventory()
	var stack_n := (inv.get("stack", []) as Array).size()
	# Beim Tragen: LMB absetzen, R drehen – sonst nichts [V]
	if carry_oid >= 0:
		var tray := w.state.held.has(carry_oid) and str(w.state.held[carry_oid].o.type) == "tablett"
		var can_put := not _carry_spot.has("err") and _carry_spot.has("pos")
		if tray and event.is_action_pressed("primary") and serve_peer >= 0:
			w.req_serve.rpc_id(1, serve_peer)   # Freund bedienen [V]
		elif event.is_action_pressed("primary") and can_put:
			w.req_put.rpc_id(1, _carry_spot.pos, float(_carry_spot.rot))
		elif tray and event.is_action_pressed("carry") and can_put:
			w.req_put.rpc_id(1, _carry_spot.pos, float(_carry_spot.rot))   # Tablett absetzen [V „E: absetzen“]
		elif tray and event.is_action_pressed("rotate"):
			w.req_serve.rpc_id(1, 0)            # selbst trinken [V „R“]
		elif event.is_action_pressed("rotate"):
			build_rot = fmod(build_rot + PI * 0.5, TAU)
		return
	# Mittelklick mit dem Hammer auf ein Gebäude: denselben Bauplan nehmen, gleich gedreht [V v5 0:12:00]
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_MIDDLE and player.tool == Player.TOOL_HAMMER:
		var pick := ""
		if target_kind == "object" and w.views.has(target_oid):
			pick = w.views[target_oid].type
			build_rot = float(w.state.objects[target_oid].rot) if w.state.objects.has(target_oid) else build_rot
		elif target_kind == "belt" and w.state.belts.has(target_bkey):
			pick = str(w.state.belts[target_bkey].get("t", "schilfband"))
			belt_dir = int(w.state.belts[target_bkey].get("d", belt_dir))
		elif target_kind == "shaft" and w.state.shafts.has(target_skey):
			pick = str(w.state.shafts[target_skey].get("t", "welle"))
		if Cfg.PLANS.has(pick) and not Cfg.PLANS[pick].get("hidden", false) and not Cfg.PLANS[pick].get("unique", false) \
				and w.state.plan_available(pick) and w.state.placed_count >= int(Cfg.PLANS[pick].unlock):
			var r := build_rot
			var bd := belt_dir
			start_build(pick)
			build_rot = r
			belt_dir = bd
			Sfx.play("click")
		return
	if event.is_action_released("primary") and player.tool == Player.TOOL_HAMMER and is_belt_plan() and _belt_start >= 0:
		_belt_commit(w)
	elif event.is_action_pressed("primary") and not _beam_target(w).is_empty():
		pass   # beim Lagerabbau holt der Strahl das Ding hoch (siehe _process)
	elif event.is_action_pressed("primary"):
		_primary(w, stack_n)
	elif event.is_action_pressed("secondary") and player.tool == Player.TOOL_WHIP:
		# Zurufe der Reihe nach, damit sich nichts zu schnell wiederholt
		_shout_i = (_shout_i + 1 + randi() % 2) % Cfg.SHOUT_LINES.size()
		w.req_shout.rpc_id(1, _shout_i)
	elif event.is_action_pressed("secondary"):
		if player.tool == Player.TOOL_HAMMER:
			if build_plan != "":
				w.ui_request.emit("plans", -1)
			else:
				w.ui_request.emit("plans", -1)
		elif player.tool == Player.TOOL_HANDS and stack_n > 0 and not (target_kind == "object" and w.views.has(target_oid) and w.views[target_oid].type == "rack"):
			_throw(w, 1.0)
	elif event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN] \
			and (inv.get("carried", []) as Array).size() > 1:
		w.req_shabti_cycle.rpc_id(1)
	elif event.is_action_pressed("inspect"):
		if target_kind == "shaft" and w.state.shafts.has(target_skey) and w.state.shafts[target_skey].t == "tempo":
			w.ui_request.emit("gear", target_skey)
		elif target_kind == "object" and w.views.has(target_oid) and w.views[target_oid].type == "schabti_markt":
			var slot: int = w.views[target_oid].market_slot(target_pos)
			if slot >= 0 and slot < w.state.offers.size() and not ShabtiSim.is_sold(w.state.offers[slot]):
				w.ui_request.emit("shabti_offer", slot)
			else:
				w.ui_request.emit("schabti_markt", target_oid)
		# 0.9.32: jedes Bauteil hat ein Fenster; wer einen Shabti trägt, sieht bei Bauteilen ohne Upgrades weiter dessen Profil
		elif target_kind == "object" and w.views.has(target_oid) and Cfg.PLANS.has(w.views[target_oid].type) \
				and (MachineSim.UPGRADES.has(w.views[target_oid].type) or (inv.get("carried", []) as Array).is_empty()):
			w.ui_request.emit("polierrad", target_oid)
		elif target_kind == "shabti" and target_sid >= 0:
			w.ui_request.emit("shabti_profile", target_sid)
		elif (inv.get("carried", []) as Array).size() > 0:
			w.ui_request.emit("shabti_profile", int(inv.carried[0]))
	elif event.is_action_pressed("demolish") and player.tool != Player.TOOL_HAMMER and (inv.get("carried", []) as Array).size() > 0:
		var drop_pos := player.global_position - player.global_transform.basis.z * 1.2
		w.req_shabti_drop.rpc_id(1, drop_pos)
	elif event.is_action_pressed("drop") and player.tool == Player.TOOL_HANDS and stack_n > 0:
		_throw(w, 0.15)
	elif event.is_action_pressed("interact"):
		_interact(w)
	elif event.is_action_pressed("carry"):
		if target_kind == "object" and _carryable(w, target_oid):
			var why := w.carry_block(player.player_name, target_oid)
			if why == "":
				_e_oid = target_oid
				move_progress = 0.0
			else:
				w.notify.emit(why)
	elif event.is_action_pressed("rotate") and build_plan != "":
		build_rot = fmod(build_rot + PI * 0.25, TAU)
		belt_dir = (belt_dir + 1) % 4
	elif event.is_action_pressed("pause") and build_plan != "":
		build_plan = ""
		get_viewport().set_input_as_handled()

## Was der Strahl beim Lagerabbau gerade erfasst: [art, id] oder []
func _beam_target(w: World) -> Array:
	if not w.state.packup_active():
		return []
	match target_kind:
		"object":
			if w.state.objects.has(target_oid) and not WorldState.is_monument(str(w.state.objects[target_oid].type)):
				return ["object", target_oid]
		"belt":
			return ["belt", target_bkey]
		"shaft":
			return ["shaft", target_skey]
		"loose":
			return ["loose", target_oid]
		"shabti":
			if target_sid >= 0:
				return ["shabti", target_sid]
	return []

func _interact(w: World) -> void:
	var lit := w.state.litter_of(player.player_name)
	if lit >= 0:
		w.req_litter.rpc_id(1, lit)   # aus der Sänfte aussteigen
		return
	var drum := w._held_drum(player.player_name)
	if drum >= 0 and not (target_kind == "object" and target_oid == drum):
		w.req_conga_take.rpc_id(1, drum)   # Trommel abstellen
		return
	if place_cell >= 0 and place_cell == w.state.capstone_id() and w.state.capstone_ready():
		w.ui_request.emit("crown", -1)
		return
	if w.state.pushed_trolley(player.player_name) >= 0:
		w.req_trolley_grab.rpc_id(1, -1)
		return
	if target_kind == "belt" and w.state.belts.has(target_bkey):
		if w.state.belts[target_bkey].t == "sortierer":
			w.req_sorter_rule.rpc_id(1, target_bkey, _held_mat())
		else:
			w.req_belt_take.rpc_id(1, target_bkey)
		return
	if target_kind != "object" or not w.views.has(target_oid):
		return
	match w.views[target_oid].type:
		"karren": w.req_trolley_grab.rpc_id(1, target_oid)
		"lager": w.req_collect.rpc_id(1, target_oid)
		"arbeitsposten": w.req_post_mode.rpc_id(1, target_oid)
		"schabti_markt": w.ui_request.emit("schabti_markt", target_oid)
		"crate": w.req_collect.rpc_id(1, target_oid)
		"basar": w.ui_request.emit("basar", target_oid)
		"hantelbank", "laufband": w.ui_request.emit("train", target_oid)
		"horn": w.req_horn.rpc_id(1, target_oid)
		"conga": w.req_conga_take.rpc_id(1, target_oid)
		"garderobe": w.ui_request.emit("garderobe", target_oid)
		"bastet": w.req_pet.rpc_id(1, target_oid)
		"schlittenaufzug": w.req_lift.rpc_id(1, target_oid)
		"saenfte": w.req_litter.rpc_id(1, target_oid)
		"palmenschleuder":
			w.req_palm.rpc_id(1, target_oid)
			player.launch(w.palm_target(w.views[target_oid].global_position))
		"schattenhuette": w.req_station.rpc_id(1, target_oid)
		"nilkai": w.ui_request.emit("trader", target_oid)
		"siebschale": w.ui_request.emit("sieve", target_oid)
		"schreiberbank":   # [V „Leg einen Ziegel darauf und tipp E“]
			var bd: Dictionary = w.views[target_oid].data
			if WorldState.carve_piece(bd) == 0:
				w.notify.emit("Leg erst Ziegel ins Eingangsfach (Linksklick).")
			elif (bd.get("out", []) as Array).size() >= Cfg.CARVE_OUT:
				w.notify.emit("Die Ritzbank ist voll – erst Ziegel nehmen.")
			else:
				w.ui_request.emit("carve", target_oid)
		"tonschoepfer", "schlammrad": w.req_crank.rpc_id(1, target_oid)
		"herd":
			match str(w.views[target_oid].data.get("stage", "")):
				"": w.ui_request.emit("herd", target_oid)
				"fertig": w.req_herd_tray.rpc_id(1, target_oid)
				_: w.notify.emit("Das braut noch – Rechtsklick facht das Feuer an.")
		"wasserkrug":
			if player.drink_cd > 0.0:
				w.notify.emit("Du hast gerade erst getrunken – wieder in %s." % TraderMenu._mmss(player.drink_cd))
			else:
				player.cool(Cfg.HEAT_JUG)
				player.drink_cd = Cfg.DRINK_COOLDOWN
				Sfx.play("pour")
				w.notify.emit("Ahh, kühles Nilwasser · Hitze −20 %")
		"schilfliege":
			player.cool(-100.0)
			player.rested_t = Cfg.RESTED_TIME
			player.collapsed_t = 2.0
			w.notify.emit("Ausgeruht · Hitzeaufnahme −20 %")

var _shout_i := -1

func _primary(w: World, stack_n: int) -> void:
	match player.tool:
		Player.TOOL_WHIP:
			player.viewmodel.swing()
			w.req_whip.rpc_id(1, player.head.global_position, player.aim_dir())
			return
		Player.TOOL_HAMMER:
			if is_belt_plan():
				_belt_start = _belt_cur
				if not Cfg.PLANS[build_plan].get("line", false):
					_belt_commit(w)
				return
			if build_plan == "meissel":
				if chisel_cell >= 0:
					player.viewmodel.swing()
					w.req_chisel.rpc_id(1, chisel_cell)
				return
			if build_plan != "" and ghost_shown():
				player.viewmodel.swing()
				w.req_build.rpc_id(1, build_plan, _build_pos, build_rot)
				if Cfg.PLANS[build_plan].get("unique", false):
					build_plan = ""
		Player.TOOL_BOWL:
			if target_kind == "object" and w.views.has(target_oid) and w.views[target_oid].type == "nilkai":
				w.req_kai_deliver.rpc_id(1, target_oid)
			elif target_kind == "object" and w.views.has(target_oid) and w.views[target_oid].type == "lehmhaufen":
				w.req_heap.rpc_id(1, target_oid)
			elif target_kind == "object" and w.views.has(target_oid) and w.views[target_oid].type in ["rack", "hopper", "tonkatapult", "siebschale", "wiegesieb"]:
				w.req_pour.rpc_id(1, target_oid)
		Player.TOOL_HANDS:
			if w._held_drum(player.player_name) >= 0:
				player.viewmodel.blow()
				w.req_conga_play.rpc_id(1)
				return
			if target_kind == "shabti" and target_sid >= 0:
				w.req_shabti_pick.rpc_id(1, target_sid)
				return
			# Shabti-Markt: Figur kaufen oder Gong läuten [V vT 0:17:49]
			if target_kind == "object" and w.views.has(target_oid) and w.views[target_oid].type == "schabti_markt":
				var slot: int = w.views[target_oid].market_slot(target_pos)
				if slot == Cfg.SHABTI_OFFERS:
					w.req_shabti_gong.rpc_id(1)
				elif slot >= 0:
					w.req_shabti_buy.rpc_id(1, slot)
				return
			if target_kind == "object" and w.views.has(target_oid) and w.views[target_oid].type == "nilkai":
				w.req_kai_deliver.rpc_id(1, target_oid)
				return
			if target_kind == "object" and w.views.has(target_oid) and w.views[target_oid].type == "tablett":
				w.req_tray_drink.rpc_id(1, target_oid)
				return
			if (w.state.ensure_player(player.player_name).get("carried", []) as Array).size() > 0 and target_kind == "object" \
					and w.views.has(target_oid) and ShabtiSim.job_slots(w.views[target_oid].type) > 0:
				w.req_shabti_assign.rpc_id(1, target_oid)
				return
			# Gold [V „[LMB] in Tiegel oder Truhe legen“, „Schale nehmen“]
			if target_kind == "object" and w.views.has(target_oid):
				var gt: String = w.views[target_oid].type
				var my_gold := int(w.state.ensure_player(player.player_name).get("gold", 0))
				if gt in GoldSim.SIEVES:
					w.req_gold_take.rpc_id(1, target_oid)
					return
				if gt == "goldtruhe":
					if my_gold > 0:
						w.req_gold_put.rpc_id(1, target_oid)
					else:
						w.req_gold_take.rpc_id(1, target_oid)
					return
				if gt == "goldtiegel" and my_gold > 0:
					w.req_gold_put.rpc_id(1, target_oid)
					return
			var tid := w.state.pushed_trolley(player.player_name)
			if tid >= 0:
				stack_n += (w.state.objects[tid].bricks as Array).size()
			if target_kind == "object" and w.views.has(target_oid) and MachineSim.MACHINES.has(w.views[target_oid].type):
				w.req_machine.rpc_id(1, target_oid)
				return
			if target_kind == "object" and w.views.has(target_oid) and w.views[target_oid].type in ["polierstein", "schreiberbank", "karren"]:
				var v: WorldObjectView = w.views[target_oid]
				if v.type == "polierstein":
					var st: Array = w.state.ensure_player(player.player_name).stack
					# Lehmziegel oben in der Hand: auflegen; sonst fertige Ziegel nehmen (falsche Sorte ohne Fertige: Hinweis vom Server)
					if not st.is_empty() and (int(st[-1]) == Cfg.MAT_PLAIN or int(v.data.pol) == 0):
						w.req_polish_put.rpc_id(1, target_oid)
					else:
						w.req_polish_take.rpc_id(1, target_oid)
				elif v.type != "karren":
					var hs: Array = w.state.ensure_player(player.player_name).stack
					# passender Ziegel oben in der Hand und Platz im Eingangsfach: einlegen; sonst einen nehmen
					if not hs.is_empty() and WorldState.carve_accepts(v.data, int(hs[-1])) \
							or (v.data.inp as Array).is_empty() and (v.data.out as Array).is_empty():
						w.req_polish_put.rpc_id(1, target_oid)
					else:
						w.req_polish_take.rpc_id(1, target_oid)
				elif (_inv_stack(w) > 0):
					w.req_trolley_load.rpc_id(1, target_oid)
				return
			if place_cell >= 0 and place_ok and stack_n > 0:
				w.req_place.rpc_id(1, place_cell)
			elif target_kind == "loose":
				w.req_pickup.rpc_id(1, target_oid)
			elif target_kind == "belt" and stack_n > 0:
				w.req_belt_put.rpc_id(1, target_bkey)
			elif target_kind == "object" and w.views.has(target_oid):
				var t: String = w.views[target_oid].type
				if t == "rack":
					w.req_collect.rpc_id(1, target_oid)
				elif t in ["crate", "lager", "ziegeltribok", "taubenschlag"] and stack_n > 0:
					w.req_store.rpc_id(1, target_oid)
				elif WorldState.is_monument(t) and stack_n > 0:
					w.req_monument_add.rpc_id(1, target_oid)

func _inv_stack(w: World) -> int:
	return (w.state.ensure_player(player.player_name).stack as Array).size()

func _throw(w: World, strength: float) -> void:
	var dir := player.aim_dir()
	if strength < 0.5:
		dir = (dir * Vector3(1, 0, 1)).normalized() * 0.5 + Vector3.DOWN * 0.2
	else:
		dir = (dir + Vector3.UP * 0.25).normalized()
	w.req_throw.rpc_id(1, player.head.global_position, dir, strength)
