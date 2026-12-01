class_name World
extends Node3D
## Spielwelt und autoritative Spiellogik.
## Clients senden Anfragen (req_*) an den Server (Peer 1). Der Server prüft sie gegen
## WorldState und verteilt Ereignisse (ev_*) an alle. Clients ändern ihren Zustand nur über ev_*.

signal synced_changed
signal coins_changed(coins: int)
signal pyramid_changed
signal inventory_changed
signal chat_received(sender: String, text: String, color: Color)
signal notify(text: String)
signal roster_changed
signal ui_request(what: String)

const PLAYER_COLORS := [Color(0.25, 0.55, 0.95), Color(0.95, 0.35, 0.30), Color(0.30, 0.80, 0.40), Color(0.95, 0.80, 0.20),
	Color(0.70, 0.40, 0.90), Color(0.95, 0.55, 0.20), Color(0.30, 0.85, 0.85), Color(0.90, 0.45, 0.70)]
const AUTOSAVE_INTERVAL := 60.0
const LOOSE_SYNC_INTERVAL := 0.05

var state: WorldState
var synced := false
var pyramid: PyramidRenderer
var objects_root: Node3D
var players_root: Node3D
var loose_root: Node3D
var views := {}          # oid -> WorldObjectView
var loose_nodes := {}    # id -> RigidBody3D
var roster := {}         # peer_id -> {name, color}
var local_player: Node3D
var _autosave_t := 0.0
var _loose_t := 0.0
var _brick_mesh: BoxMesh
var _brick_shape: BoxShape3D

func _ready() -> void:
	name = "World"
	pyramid = PyramidRenderer.new()
	pyramid.name = "Pyramid"
	add_child(pyramid)
	objects_root = Node3D.new(); objects_root.name = "Objects"; add_child(objects_root)
	players_root = Node3D.new(); players_root.name = "Players"; add_child(players_root)
	loose_root = Node3D.new(); loose_root.name = "Loose"; add_child(loose_root)
	_brick_mesh = BoxMesh.new()
	_brick_mesh.size = Vector3.ONE * Cfg.BRICK * 0.98
	_brick_shape = BoxShape3D.new()
	_brick_shape.size = Vector3.ONE * Cfg.BRICK * 0.98
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)

func is_server() -> bool:
	return multiplayer.is_server()

func my_name() -> String:
	var r: Dictionary = roster.get(multiplayer.get_unique_id(), {})
	return str(r.get("name", Settings.player_name))

# ============================================================== Start
func start_host(ws: WorldState) -> void:
	state = ws
	_apply_full_state()
	_register(1, Settings.player_name)
	synced = true
	synced_changed.emit()

func start_client() -> void:
	req_join.rpc_id(1, Settings.player_name, Cfg.NET_PROTOCOL)

func _apply_full_state() -> void:
	if not has_node("Environment"):
		WorldBuilder.build(self, state.layout)
	pyramid.setup(state.layout, state.placed, state.layer_counts)
	for v in views.values():
		v.queue_free()
	views.clear()
	for oid in state.objects:
		_spawn_view(oid)
	for n in loose_nodes.values():
		n.queue_free()
	loose_nodes.clear()
	for lid in state.loose:
		_spawn_loose(lid, state.loose[lid])
	coins_changed.emit(state.coins)
	pyramid_changed.emit()
	inventory_changed.emit()

func _spawn_view(oid: int) -> void:
	var v := WorldObjectView.new()
	objects_root.add_child(v)
	v.setup(oid, state.objects[oid])
	views[oid] = v

# ============================================================== Beitritt
@rpc("any_peer", "call_remote", "reliable")
func req_join(pname: String, protocol: int) -> void:
	if not is_server():
		return
	var id := multiplayer.get_remote_sender_id()
	if protocol != Cfg.NET_PROTOCOL:
		ev_kicked.rpc_id(id, "Falsche Spielversion (Host: %s)" % Cfg.GAME_VERSION)
		return
	var final_name := pname.strip_edges().substr(0, 20)
	if final_name == "":
		final_name = "Spieler"
	var taken := []
	for r in roster.values():
		taken.append(r.name)
	var base := final_name
	var n := 2
	while final_name in taken:
		final_name = "%s%d" % [base, n]
		n += 1
	_register(id, final_name)
	ev_snapshot.rpc_id(id, state.to_dict(), roster)
	ev_roster.rpc(roster)
	ev_chat.rpc("", "%s ist beigetreten." % final_name, Color(0.8, 0.8, 0.8))

func _register(id: int, pname: String) -> void:
	var used := []
	for r in roster.values():
		used.append(int(r.color))
	var color := 0
	while color in used and color < PLAYER_COLORS.size() - 1:
		color += 1
	roster[id] = {"name": pname, "color": color}
	state.ensure_player(pname)
	_sync_player_nodes()
	roster_changed.emit()

@rpc("authority", "call_remote", "reliable")
func ev_kicked(reason: String) -> void:
	notify.emit(reason)
	get_parent().call_deferred("leave_to_menu", reason)

@rpc("authority", "call_remote", "reliable")
func ev_snapshot(d: Dictionary, p_roster: Dictionary) -> void:
	state = WorldState.from_dict(d)
	roster = p_roster
	_apply_full_state()
	_sync_player_nodes()
	synced = true
	synced_changed.emit()
	roster_changed.emit()

@rpc("authority", "call_local", "reliable")
func ev_roster(p_roster: Dictionary) -> void:
	roster = p_roster
	_sync_player_nodes()
	roster_changed.emit()

func _on_peer_disconnected(id: int) -> void:
	if not is_server() or not roster.has(id):
		return
	var pname: String = roster[id].name
	var pl := players_root.get_node_or_null(str(id))
	if pl:
		state.ensure_player(pname).pos = pl.global_position
	roster.erase(id)
	ev_roster.rpc(roster)
	ev_chat.rpc("", "%s hat das Spiel verlassen." % pname, Color(0.8, 0.8, 0.8))

func _sync_player_nodes() -> void:
	if state == null:
		return
	for c in players_root.get_children():
		if not roster.has(int(str(c.name))):
			c.queue_free()
	for id in roster:
		if players_root.has_node(str(id)):
			continue
		var p := Player.new()
		p.name = str(id)
		p.peer_id = id
		p.player_name = roster[id].name
		p.color = PLAYER_COLORS[int(roster[id].color) % PLAYER_COLORS.size()]
		p.world = self
		p.set_multiplayer_authority(id)
		var saved: Dictionary = state.ensure_player(p.player_name)
		p.position = saved.pos
		players_root.add_child(p)
		if id == multiplayer.get_unique_id():
			local_player = p

func player_node(id: int) -> Node3D:
	return players_root.get_node_or_null(str(id))

func name_of(id: int) -> String:
	return str(roster.get(id, {}).get("name", ""))

# ============================================================== Server-Hilfen
func _sender() -> int:
	var id := multiplayer.get_remote_sender_id()
	return id if id != 0 else multiplayer.get_unique_id()

func _near(sender: int, pos: Vector3, reach := Cfg.REACH) -> bool:
	var p := player_node(sender)
	if p == null:
		return false
	return p.global_position.distance_to(pos) <= reach + Cfg.SERVER_REACH_TOLERANCE + 1.5

func _send_inv(pname: String) -> void:
	ev_inv.rpc(pname, state.ensure_player(pname))

func _send_obj(oid: int) -> void:
	ev_obj.rpc(oid, state.objects[oid], state.coins)

# ============================================================== Lehm
@rpc("any_peer", "call_local", "reliable")
func req_scoop(pile_pos: Vector3) -> void:
	if not is_server():
		return
	var s := _sender()
	var pname := name_of(s)
	if pname == "" or not _near(s, pile_pos, 3.5) or pile_pos.z > WorldBuilder.BANK_Z + 4.0:
		return
	var p := state.ensure_player(pname)
	if int(p.bowl) >= Cfg.BOWL_CAP_G:
		ev_toast.rpc_id(s, "Deine Lehmschale ist voll – gieß sie in eine Form.")
		return
	p.bowl = mini(Cfg.BOWL_CAP_G, int(p.bowl) + Cfg.SCOOP_G)
	_send_inv(pname)
	ev_sfx.rpc("scoop", pile_pos)

@rpc("any_peer", "call_local", "reliable")
func req_pour(oid: int) -> void:
	if not is_server() or not state.objects.has(oid):
		return
	var s := _sender()
	var pname := name_of(s)
	var o: Dictionary = state.objects[oid]
	if pname == "" or not _near(s, o.pos):
		return
	var p := state.ensure_player(pname)
	if int(p.bowl) <= 0:
		ev_toast.rpc_id(s, "Deine Lehmschale ist leer – schöpfe Lehm am Nilufer.")
		return
	if o.type == "mold":
		if int(o.state) != WorldState.MOLD_EMPTY:
			return
		var amount: int = mini(int(p.bowl), Cfg.MOLD_CLAY_G - int(o.clay))
		o.clay = int(o.clay) + amount
		p.bowl = int(p.bowl) - amount
		if int(o.clay) >= Cfg.MOLD_CLAY_G:
			state.start_drying(oid)
	elif o.type == "hopper":
		var amount2: int = mini(int(p.bowl), Cfg.HOPPER_CAP_G - int(o.clay))
		o.clay = int(o.clay) + amount2
		p.bowl = int(p.bowl) - amount2
	else:
		return
	_send_inv(pname)
	_send_obj(oid)
	ev_sfx.rpc("pour", o.pos)

# ============================================================== Ziegel
@rpc("any_peer", "call_local", "reliable")
func req_collect(oid: int) -> void:
	if not is_server() or not state.objects.has(oid):
		return
	var s := _sender()
	var pname := name_of(s)
	var o: Dictionary = state.objects[oid]
	if pname == "" or not _near(s, o.pos):
		return
	var p := state.ensure_player(pname)
	if (p.stack as Array).size() >= state.stack_cap(pname):
		ev_toast.rpc_id(s, "Du kannst nicht mehr tragen (Stärke im Körpertraining verbessern).")
		return
	if o.type == "mold" and int(o.state) == WorldState.MOLD_READY:
		o.state = WorldState.MOLD_EMPTY
		o.clay = 0
		o.t_left = 0.0
		(p.stack as Array).append(Cfg.MAT_PLAIN)
	elif o.type == "crate" and (o.bricks as Array).size() > 0:
		var cap := state.stack_cap(pname)
		while (o.bricks as Array).size() > 0 and (p.stack as Array).size() < cap:
			(p.stack as Array).append((o.bricks as Array).pop_back())
	else:
		return
	_send_inv(pname)
	_send_obj(oid)
	ev_sfx.rpc("thud", o.pos)

@rpc("any_peer", "call_local", "reliable")
func req_store(oid: int) -> void:
	if not is_server() or not state.objects.has(oid):
		return
	var s := _sender()
	var pname := name_of(s)
	var o: Dictionary = state.objects[oid]
	if pname == "" or o.type != "crate" or not _near(s, o.pos):
		return
	var p := state.ensure_player(pname)
	while (p.stack as Array).size() > 0 and (o.bricks as Array).size() < Cfg.CRATE_CAP:
		(o.bricks as Array).append((p.stack as Array).pop_back())
	_send_inv(pname)
	_send_obj(oid)
	ev_sfx.rpc("thud", o.pos)

@rpc("any_peer", "call_local", "reliable")
func req_place(cell: int) -> void:
	if not is_server():
		return
	var s := _sender()
	var pname := name_of(s)
	if pname == "" or cell < 0 or cell >= state.layout.total:
		return
	var p := state.ensure_player(pname)
	if (p.stack as Array).is_empty():
		return
	if not _near(s, state.layout.id_center(cell), Cfg.REACH + 1.0):
		return
	if not state.can_place(cell):
		# Gleichzeitige Platzierung: der erste Request gewinnt, der zweite wird verworfen.
		ev_toast.rpc_id(s, "Hier kann gerade kein Ziegel liegen.")
		return
	var mat: int = (p.stack as Array).pop_back()
	var reward := state.apply_place(cell, mat)
	p.placed = int(p.placed) + 1
	ev_placed.rpc(cell, mat, state.coins, reward)
	_send_inv(pname)
	if state.is_finished():
		ev_chat.rpc("", "Die Pyramide ist vollendet! %d Ziegel gesetzt." % state.layout.total, Color(1, 0.85, 0.3))

@rpc("authority", "call_local", "reliable")
func ev_placed(cell: int, mat: int, coins: int, reward: int) -> void:
	if not synced:
		return
	if not is_server():
		state.placed[cell] = mat
		state.placed_count += 1
		state.layer_counts[state.layout.decode(cell).x] += 1
		state.coins = coins
	var l := state.layout.decode(cell).x
	pyramid.set_cell(cell, mat, state.layer_complete(l), state.placed)
	coins_changed.emit(state.coins)
	pyramid_changed.emit()
	Sfx.play_at("place", state.layout.id_center(cell), self)
	if state.layer_complete(l):
		notify.emit("Ebene %d fertiggestellt!" % (l + 1))

# ============================================================== Werfen / Aufheben
@rpc("any_peer", "call_local", "reliable")
func req_throw(origin: Vector3, dir: Vector3, strength: float) -> void:
	if not is_server():
		return
	var s := _sender()
	var pname := name_of(s)
	if pname == "" or not _near(s, origin, 2.0):
		return
	var p := state.ensure_player(pname)
	if (p.stack as Array).is_empty():
		return
	var mat: int = (p.stack as Array).pop_back()
	var lid := state.new_id()
	var d := {"mat": mat, "pos": origin + dir.normalized() * 0.9, "rot": Vector3.ZERO}
	state.loose[lid] = d
	ev_loose_add.rpc(lid, d)
	var body: RigidBody3D = loose_nodes.get(lid)
	if body:
		body.linear_velocity = dir.normalized() * Cfg.THROW_SPEED * clampf(strength, 0.1, 1.0)
		body.angular_velocity = Vector3(randf_range(-3, 3), randf_range(-3, 3), randf_range(-3, 3))
	_send_inv(pname)
	ev_sfx.rpc("throw", origin)

@rpc("any_peer", "call_local", "reliable")
func req_pickup(lid: int) -> void:
	if not is_server() or not loose_nodes.has(lid):
		return
	var s := _sender()
	var pname := name_of(s)
	var body: Node3D = loose_nodes[lid]
	if pname == "" or not _near(s, body.global_position):
		return
	var p := state.ensure_player(pname)
	if (p.stack as Array).size() >= state.stack_cap(pname):
		ev_toast.rpc_id(s, "Du kannst nicht mehr tragen.")
		return
	(p.stack as Array).append(int(state.loose[lid].mat))
	state.loose.erase(lid)
	ev_loose_remove.rpc(lid)
	_send_inv(pname)

@rpc("authority", "call_local", "reliable")
func ev_loose_add(lid: int, d: Dictionary) -> void:
	if not synced:
		return
	if not is_server():
		state.loose[lid] = d
	_spawn_loose(lid, d)

@rpc("authority", "call_local", "reliable")
func ev_loose_remove(lid: int) -> void:
	if not synced:
		return
	state.loose.erase(lid)
	if loose_nodes.has(lid):
		loose_nodes[lid].queue_free()
		loose_nodes.erase(lid)

@rpc("authority", "call_remote", "unreliable_ordered")
func ev_loose_poses(ids: PackedInt32Array, pos: PackedVector3Array, rot: PackedVector3Array) -> void:
	for i in ids.size():
		var b: Node3D = loose_nodes.get(ids[i])
		if b:
			b.set_meta("target_pos", pos[i])
			b.set_meta("target_rot", rot[i])

@rpc("authority", "call_remote", "reliable")
func ev_loose_settle(lid: int, pos: Vector3, rot: Vector3) -> void:
	var b: Node3D = loose_nodes.get(lid)
	if b:
		b.global_position = pos
		b.rotation = rot
		b.remove_meta("target_pos")
	if state and state.loose.has(lid):
		state.loose[lid].pos = pos
		state.loose[lid].rot = rot

func _spawn_loose(lid: int, d: Dictionary) -> void:
	var b := RigidBody3D.new()
	b.collision_layer = WorldBuilder.L_LOOSE
	b.collision_mask = WorldBuilder.L_WORLD | WorldBuilder.L_PYRAMID | WorldBuilder.L_LOOSE
	b.mass = 30.0
	b.set_meta("kind", "loose")
	b.set_meta("oid", lid)
	var mi := MeshInstance3D.new()
	mi.mesh = _brick_mesh
	mi.material_override = WorldBuilder.mat(Cfg.MAT_COLORS.get(int(d.mat), Color.WHITE))
	b.add_child(mi)
	var cs := CollisionShape3D.new()
	cs.shape = _brick_shape
	b.add_child(cs)
	if not is_server():
		b.freeze = true
		b.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	else:
		b.body_entered.connect(func(_o): Sfx.play_at("thud", b.global_position, self))
		b.contact_monitor = true
		b.max_contacts_reported = 1
		b.set_meta("was_sleeping", false)
	loose_root.add_child(b)
	b.global_position = d.pos
	b.rotation = d.rot
	loose_nodes[lid] = b

# ============================================================== Bauen (Hammer)
@rpc("any_peer", "call_local", "reliable")
func req_build(plan_id: String, pos: Vector3, rot: float) -> void:
	if not is_server() or not Cfg.PLANS.has(plan_id):
		return
	var s := _sender()
	if name_of(s) == "" or not _near(s, pos, 8.0):
		return
	var plan: Dictionary = Cfg.PLANS[plan_id]
	if state.placed_count < int(plan.unlock):
		ev_toast.rpc_id(s, "Noch gesperrt – freigeschaltet ab %d Ziegeln." % int(plan.unlock))
		return
	var price := Cfg.plan_price(plan_id, int(state.plans_bought.get(plan_id, 0)))
	if state.coins < price:
		ev_toast.rpc_id(s, "Nicht genug Münzen (%d benötigt)." % price)
		return
	if not _placement_free(pos):
		ev_toast.rpc_id(s, "Hier ist kein Platz.")
		return
	state.coins -= price
	state.plans_bought[plan_id] = int(state.plans_bought.get(plan_id, 0)) + 1
	var oid := state.add_object(plan_id, pos, rot)
	ev_obj_add.rpc(oid, state.objects[oid], state.coins)
	ev_sfx.rpc("buy", pos)

func _placement_free(pos: Vector3) -> bool:
	var half := (state.layout.base_side * Cfg.BRICK) * 0.5 + 1.0
	var rel := pos - state.layout.center
	if absf(rel.x) < half and absf(rel.z) < half:
		return false
	if pos.z < WorldBuilder.BANK_Z - 1.0:
		return false
	for o in state.objects.values():
		if (o.pos as Vector3).distance_to(pos) < 1.6:
			return false
	return true

@rpc("any_peer", "call_local", "reliable")
func req_sell(oid: int) -> void:
	if not is_server() or not state.objects.has(oid):
		return
	var s := _sender()
	var o: Dictionary = state.objects[oid]
	if name_of(s) == "" or not _near(s, o.pos, 8.0) or o.type == "training":
		return
	if bool(o.get("starter", false)) and state.placed_count < 1000:
		ev_toast.rpc_id(s, "Startausstattung kann erst ab 1.000 Ziegeln entfernt werden.")
		return
	var refund := 0
	if Cfg.PLANS.has(o.type):
		var n := int(state.plans_bought.get(o.type, 1)) - 1
		var paid := Cfg.plan_price(o.type, maxi(n, 0))
		refund = paid if state.play_time - float(o.t) <= Cfg.SELL_FULL_REFUND_S else paid / 2
		state.plans_bought[o.type] = maxi(n, 0)
	if o.type == "crate":
		for m in o.bricks:
			var lid := state.new_id()
			var d := {"mat": int(m), "pos": (o.pos as Vector3) + Vector3(randf_range(-0.5, 0.5), 1.5, randf_range(-0.5, 0.5)), "rot": Vector3.ZERO}
			state.loose[lid] = d
			ev_loose_add.rpc(lid, d)
	state.coins += refund
	state.objects.erase(oid)
	ev_obj_remove.rpc(oid, state.coins)

@rpc("authority", "call_local", "reliable")
func ev_obj_add(oid: int, d: Dictionary, coins: int) -> void:
	if not synced:
		return
	if not is_server():
		state.objects[oid] = d
		state.coins = coins
	_spawn_view(oid)
	coins_changed.emit(state.coins)

@rpc("authority", "call_local", "reliable")
func ev_obj(oid: int, d: Dictionary, coins: int) -> void:
	if not synced:
		return
	if not is_server():
		state.objects[oid] = d
		state.coins = coins
	if views.has(oid):
		views[oid].apply(d)
	coins_changed.emit(state.coins)

@rpc("authority", "call_local", "reliable")
func ev_obj_remove(oid: int, coins: int) -> void:
	if not synced:
		return
	state.objects.erase(oid)
	state.coins = coins
	if views.has(oid):
		views[oid].queue_free()
		views.erase(oid)
	coins_changed.emit(state.coins)

# ============================================================== Training
@rpc("any_peer", "call_local", "reliable")
func req_train(stat: String) -> void:
	if not is_server() or not stat in ["strength", "speed"]:
		return
	var s := _sender()
	var pname := name_of(s)
	if pname == "":
		return
	var p := state.ensure_player(pname)
	var lvl := int(p[stat])
	if lvl >= Cfg.MAX_TRAINING_LEVEL:
		return
	var cost := Cfg.training_cost(lvl)
	if state.coins < cost:
		ev_toast.rpc_id(s, "Nicht genug Münzen (%d benötigt)." % cost)
		return
	state.coins -= cost
	p[stat] = lvl + 1
	ev_coins.rpc(state.coins)
	_send_inv(pname)
	ev_sfx.rpc("buy", player_node(s).global_position)

@rpc("authority", "call_local", "reliable")
func ev_coins(coins: int) -> void:
	if state:
		state.coins = coins
	coins_changed.emit(coins)

# ============================================================== Inventar, Chat, Sound
@rpc("authority", "call_local", "reliable")
func ev_inv(pname: String, inv: Dictionary) -> void:
	if not synced:
		return
	if not is_server():
		state.players[pname] = inv
	inventory_changed.emit()

@rpc("any_peer", "call_local", "reliable")
func req_chat(text: String) -> void:
	if not is_server():
		return
	var s := _sender()
	var t := text.strip_edges().substr(0, 200)
	if t == "" or name_of(s) == "":
		return
	ev_chat.rpc(name_of(s), t, PLAYER_COLORS[int(roster[s].color) % PLAYER_COLORS.size()])

@rpc("authority", "call_local", "reliable")
func ev_chat(sender: String, text: String, color: Color) -> void:
	chat_received.emit(sender, text, color)

@rpc("authority", "call_local", "reliable")
func ev_toast(text: String) -> void:
	notify.emit(text)
	Sfx.play("error")

@rpc("authority", "call_local", "unreliable")
func ev_sfx(sfx: String, pos: Vector3) -> void:
	Sfx.play_at(sfx, pos, self)

# ============================================================== Server-Tick
func _physics_process(delta: float) -> void:
	if state == null or not synced:
		return
	if not is_server():
		_interpolate_loose(delta)
		return
	for oid in state.tick(delta):
		if state.objects.has(oid):
			_send_obj(oid)
			if state.objects[oid].type == "mold" and int(state.objects[oid].state) == WorldState.MOLD_READY:
				ev_sfx.rpc("ready", state.objects[oid].pos)
	_loose_t += delta
	if _loose_t >= LOOSE_SYNC_INTERVAL:
		_loose_t = 0.0
		_broadcast_loose()
	_autosave_t += delta
	if _autosave_t >= AUTOSAVE_INTERVAL:
		_autosave_t = 0.0
		save_now()

func _broadcast_loose() -> void:
	var ids := PackedInt32Array()
	var ps := PackedVector3Array()
	var rs := PackedVector3Array()
	for lid in loose_nodes:
		var b: RigidBody3D = loose_nodes[lid]
		if b.global_position.y < -30.0:
			state.loose.erase(lid)
			ev_loose_remove.rpc(lid)
			continue
		var sleeping := b.sleeping
		if not sleeping:
			ids.append(lid); ps.append(b.global_position); rs.append(b.rotation)
			b.set_meta("was_sleeping", false)
		elif not bool(b.get_meta("was_sleeping", false)):
			b.set_meta("was_sleeping", true)
			state.loose[lid].pos = b.global_position
			state.loose[lid].rot = b.rotation
			ev_loose_settle.rpc(lid, b.global_position, b.rotation)
	if ids.size() > 0:
		ev_loose_poses.rpc(ids, ps, rs)

func _interpolate_loose(delta: float) -> void:
	for b in loose_nodes.values():
		if b.has_meta("target_pos"):
			b.global_position = b.global_position.lerp(b.get_meta("target_pos"), minf(1.0, delta * 15.0))
			b.rotation = b.get_meta("target_rot")

func save_now() -> bool:
	if not is_server() or state == null:
		return false
	for id in roster:
		var pl := player_node(id)
		if pl:
			state.ensure_player(roster[id].name).pos = pl.global_position
	for lid in loose_nodes:
		if state.loose.has(lid):
			state.loose[lid].pos = loose_nodes[lid].global_position
			state.loose[lid].rot = loose_nodes[lid].rotation
	var ok := SaveSystem.save(state)
	if ok:
		notify.emit("Spiel gespeichert.")
	return ok
