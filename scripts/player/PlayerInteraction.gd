class_name PlayerInteraction
extends Node
## Zielerfassung und Interaktion des lokalen Spielers.
## Hände [1]: Ziegel nehmen/setzen/werfen · Lehmschale [2]: schöpfen/gießen · Hammer [3]: bauen/verkaufen.

var player: Player
var prompt := ""
var target_kind := ""
var target_oid := -1
var target_pos := Vector3.ZERO
var place_cell := -1
var place_ok := false

var build_plan := ""
var build_rot := 0.0
var _build_ghost: MeshInstance3D
var _build_pos := Vector3.ZERO
var _build_ok := false
var _scoop_cd := 0.0

func _ready() -> void:
	_build_ghost = MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(1.5, 0.6, 1.5)
	_build_ghost.mesh = bm
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(0.4, 0.8, 1.0, 0.35)
	_build_ghost.material_override = m
	_build_ghost.visible = false
	player.world.add_child.call_deferred(_build_ghost)

func on_tool_changed() -> void:
	if player.tool != Player.TOOL_HAMMER:
		build_plan = ""

func start_build(plan_id: String) -> void:
	build_plan = plan_id
	player.set_tool(Player.TOOL_HAMMER)

func _world() -> World:
	return player.world

func _process(delta: float) -> void:
	_scoop_cd = maxf(0.0, _scoop_cd - delta)
	var w := _world()
	if w == null or w.state == null or player.camera == null:
		return
	var inv := player.inventory()
	var stack_n := (inv.get("stack", []) as Array).size()
	var moving := player.velocity.length() > 0.5 and player.is_on_floor()
	player.viewmodel.update_state(player.tool, int(inv.get("bowl", 0)), stack_n, moving, delta)
	_update_target(w, inv)

func _update_target(w: World, inv: Dictionary) -> void:
	target_kind = ""
	target_oid = -1
	place_cell = -1
	prompt = ""
	var cam := player.camera
	var from := cam.global_position
	var to := from - cam.global_transform.basis.z * (Cfg.REACH + (6.0 if build_plan != "" else 0.0))
	var q := PhysicsRayQueryParameters3D.create(from, to,
		WorldBuilder.L_WORLD | WorldBuilder.L_PYRAMID | WorldBuilder.L_INTERACT | WorldBuilder.L_LOOSE)
	q.exclude = [player.get_rid()]
	var hit := player.get_world_3d().direct_space_state.intersect_ray(q)
	var collider: Object = hit.get("collider")
	if collider and collider.has_meta("kind"):
		target_kind = collider.get_meta("kind")
		target_oid = int(collider.get_meta("oid", -1))
		target_pos = hit.position
	# Bauplan-Vorschau (Hammer)
	_build_ghost.visible = false
	if player.tool == Player.TOOL_HAMMER:
		if build_plan != "":
			_update_build_ghost(w, hit)
			return
		if target_kind == "object" and w.views.has(target_oid):
			var t: String = w.views[target_oid].type
			prompt = "[X] %s verkaufen   [RMB] Baupläne" % _obj_name(t) if t != "training" else "[RMB] Baupläne"
		else:
			prompt = "[RMB] Baupläne öffnen"
		w.pyramid.show_ghost(-1, false)
		return
	# Ziegel-Platzierung (Hände + Stapel)
	var stack_n := (inv.get("stack", []) as Array).size()
	if player.tool == Player.TOOL_HANDS and stack_n > 0 and not hit.is_empty() and target_kind in ["pyramid", ""]:
		var p: Vector3 = hit.position + hit.normal * (Cfg.BRICK * 0.5)
		var cell := w.state.layout.world_to_cell(p)
		if cell >= 0 and w.state.placed[cell] == 0:
			place_cell = cell
			place_ok = w.state.can_place(cell)
	w.pyramid.show_ghost(place_cell, place_ok)
	if place_cell >= 0:
		var lv := w.state.layout.decode(place_cell).x
		prompt = "[LMB] Ziegel setzen (Ebene %d)" % (lv + 1) if place_ok else "Ziegel braucht Halt darunter"
		return
	match target_kind:
		"clay":
			prompt = "[LMB] Lehm schöpfen" if player.tool == Player.TOOL_BOWL else "Nilschlamm – Lehmschale [2] ausrüsten"
		"object":
			if w.views.has(target_oid):
				prompt = w.views[target_oid].prompt(w.state, player.player_name, player.tool)
		"loose":
			prompt = "[LMB] Ziegel aufheben" if player.tool == Player.TOOL_HANDS else "Ziegel – Hände [1] benutzen"
	if prompt == "" and player.tool == Player.TOOL_HANDS and stack_n > 0:
		prompt = "[RMB] Ziegel werfen   [G] fallen lassen"

func _obj_name(t: String) -> String:
	if Cfg.PLANS.has(t):
		return Cfg.PLANS[t].name
	return t

func _update_build_ghost(w: World, hit: Dictionary) -> void:
	w.pyramid.show_ghost(-1, false)
	var plan: Dictionary = Cfg.PLANS[build_plan]
	if hit.is_empty():
		prompt = "Zielpunkt auf dem Boden wählen   [RMB] Abbrechen"
		return
	_build_pos = (hit.position as Vector3)
	_build_pos.y = maxf(0.0, _build_pos.y) if _build_pos.y < 0.5 else _build_pos.y
	_build_ghost.visible = true
	_build_ghost.global_position = _build_pos + Vector3(0, 0.3, 0)
	_build_ghost.rotation.y = build_rot
	var price := Cfg.plan_price(build_plan, int(w.state.plans_bought.get(build_plan, 0)))
	_build_ok = w.state.coins >= price and w._placement_free(_build_pos)
	(_build_ghost.material_override as StandardMaterial3D).albedo_color = Color(0.4, 0.8, 1.0, 0.35) if _build_ok else Color(1, 0.4, 0.3, 0.35)
	prompt = "[LMB] %s bauen (%d Münzen)   [R] Drehen   [RMB] Abbrechen" % [plan.name, price]

func _unhandled_input(event: InputEvent) -> void:
	if player.input_blocked or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	var w := _world()
	if w == null or w.state == null:
		return
	var inv := player.inventory()
	var stack_n := (inv.get("stack", []) as Array).size()
	if event.is_action_pressed("primary"):
		_primary(w, inv, stack_n)
	elif event.is_action_pressed("secondary"):
		if player.tool == Player.TOOL_HAMMER:
			if build_plan != "":
				build_plan = ""
			else:
				w.ui_request.emit("plans")
		elif player.tool == Player.TOOL_HANDS and stack_n > 0:
			_throw(w, 1.0)
	elif event.is_action_pressed("drop") and player.tool == Player.TOOL_HANDS and stack_n > 0:
		_throw(w, 0.15)
	elif event.is_action_pressed("interact"):
		if target_kind == "object" and w.views.has(target_oid) and w.views[target_oid].type == "crate":
			w.req_collect.rpc_id(1, target_oid)
	elif event.is_action_pressed("inspect"):
		if target_kind == "object" and w.views.has(target_oid) and w.views[target_oid].type == "training":
			w.ui_request.emit("training")
	elif event.is_action_pressed("rotate") and build_plan != "":
		build_rot = fmod(build_rot + PI * 0.25, TAU)
	elif event.is_action_pressed("sell") and player.tool == Player.TOOL_HAMMER and target_kind == "object":
		w.req_sell.rpc_id(1, target_oid)

func _primary(w: World, _inv: Dictionary, stack_n: int) -> void:
	match player.tool:
		Player.TOOL_HAMMER:
			if build_plan != "" and _build_ghost.visible:
				player.viewmodel.swing()
				w.req_build.rpc_id(1, build_plan, _build_pos, build_rot)
		Player.TOOL_BOWL:
			if target_kind == "clay" and _scoop_cd <= 0.0:
				_scoop_cd = Cfg.SCOOP_COOLDOWN
				w.req_scoop.rpc_id(1, target_pos)
			elif target_kind == "object" and w.views.has(target_oid) and w.views[target_oid].type in ["mold", "hopper"]:
				w.req_pour.rpc_id(1, target_oid)
		Player.TOOL_HANDS:
			if place_cell >= 0 and place_ok and stack_n > 0:
				w.req_place.rpc_id(1, place_cell)
			elif target_kind == "loose":
				w.req_pickup.rpc_id(1, target_oid)
			elif target_kind == "object" and w.views.has(target_oid):
				var t: String = w.views[target_oid].type
				if t == "mold":
					w.req_collect.rpc_id(1, target_oid)
				elif t == "crate" and stack_n > 0:
					w.req_store.rpc_id(1, target_oid)

func _throw(w: World, strength: float) -> void:
	var cam := player.camera
	var dir := -cam.global_transform.basis.z
	if strength < 0.5:
		dir = (dir * Vector3(1, 0, 1)).normalized() * 0.5 + Vector3.DOWN * 0.2
	w.req_throw.rpc_id(1, cam.global_position, dir, strength)
