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
signal feed(text: String)
signal roster_changed
signal blessings_changed
signal ui_request(what: String, oid: int)
signal xp_gained(stat: String, amount: int, level_up: bool)
signal sieve_result(oid: int, res: Dictionary)

const PLAYER_COLORS := [Color(0.25, 0.55, 0.95), Color(0.95, 0.35, 0.30), Color(0.30, 0.80, 0.40), Color(0.95, 0.80, 0.20),
	Color(0.70, 0.40, 0.90), Color(0.95, 0.55, 0.20), Color(0.30, 0.85, 0.85), Color(0.90, 0.45, 0.70)]
const AUTOSAVE_INTERVAL := 60.0
const LOOSE_SYNC_INTERVAL := 0.05
const TRAIN_HIT_MIN_INTERVAL := 0.18

var state: WorldState
var synced := false
var pyramid: PyramidRenderer
var objects_root: Node3D
var players_root: Node3D
var loose_root: Node3D
var shabti_root: Node3D
var belts: BeltRenderer
var power_view: PowerRenderer
var _belt_t := 0.0
var _belt_sync_t := 0.0
var shabti_views := {}   # sid -> ShabtiView
var _shabti_t := 0.0
var _shabti_pose_t := 0.0
var sun: DirectionalLight3D
var views := {}          # oid -> WorldObjectView
var loose_nodes := {}    # id -> RigidBody3D
var roster := {}         # peer_id -> {name, color}
var local_player: Node3D
var _autosave_t := 0.0
var _loose_t := 0.0
var _last_train := {}    # peer -> play_time
var _brick_mesh: BoxMesh
var _brick_shape: BoxShape3D

func _ready() -> void:
	name = "World"
	add_to_group("world")
	Settings.changed.connect(func(): WorldBuilder.apply_graphics(self))
	pyramid = PyramidRenderer.new()
	pyramid.name = "Pyramid"
	add_child(pyramid)
	objects_root = Node3D.new(); objects_root.name = "Objects"; add_child(objects_root)
	players_root = Node3D.new(); players_root.name = "Players"; add_child(players_root)
	loose_root = Node3D.new(); loose_root.name = "Loose"; add_child(loose_root)
	shabti_root = Node3D.new(); shabti_root.name = "Shabti"; add_child(shabti_root)
	belts = BeltRenderer.new(); belts.name = "Belts"; add_child(belts)
	power_view = PowerRenderer.new(); power_view.name = "Power"; add_child(power_view)
	_brick_mesh = BoxMesh.new()
	_brick_mesh.size = Vector3.ONE * Cfg.LOOSE_BRICK
	_brick_shape = BoxShape3D.new()
	_brick_shape.size = Vector3.ONE * Cfg.LOOSE_BRICK
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)

func is_server() -> bool:
	return multiplayer.is_server()

func my_name() -> String:
	var r: Dictionary = roster.get(multiplayer.get_unique_id(), {})
	return str(r.get("name", Settings.player_name))

# ============================================================== Start
func start_host(ws: WorldState) -> void:
	state = ws
	console_on = Settings.console_enabled
	_apply_full_state()
	_ensure_ship()
	_register(1, state.claim_player(Settings.player_id, Settings.player_name, []))
	synced = true
	synced_changed.emit()

func start_client() -> void:
	req_join.rpc_id(1, Settings.player_name, Cfg.NET_PROTOCOL, Settings.player_id)

func _apply_full_state() -> void:
	if not has_node("Environment"):
		WorldBuilder.build(self, state.layout)
		sun = get_node("Sun")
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
	for v in shabti_views.values():
		v.queue_free()
	shabti_views.clear()
	for sid in state.shabti:
		_spawn_shabti(sid)
	belts.setup(self)
	power_view.setup(self)
	if is_server() and state.offers.size() < Cfg.SHABTI_OFFERS:
		ShabtiSim.refresh_offers(state)
	coins_changed.emit(state.coins)
	pyramid_changed.emit()
	inventory_changed.emit()
	blessings_changed.emit()

func _spawn_view(oid: int) -> void:
	var v := WorldObjectView.new()
	objects_root.add_child(v)
	v.setup(oid, state.objects[oid], self)
	views[oid] = v

# ============================================================== Beitritt
@rpc("any_peer", "call_remote", "reliable")
func req_join(pname: String, protocol: int, pid := "") -> void:
	if not is_server():
		return
	var id := multiplayer.get_remote_sender_id()
	if protocol != Cfg.NET_PROTOCOL:
		ev_kicked.rpc_id(id, "Falsche Spielversion (Host: %s)" % Cfg.GAME_VERSION)
		return
	# Eigener Fortschritt hängt an der Kennung, nicht am Namen (0.9.10); Namen im Spiel bleiben eindeutig
	var taken := []
	for r in roster.values():
		taken.append(r.name)
	var final_name := state.claim_player(str(pid).strip_edges().substr(0, 64), pname, taken)
	_register(id, final_name)
	ev_snapshot.rpc_id(id, state.to_client_dict(), roster)
	ev_console_state.rpc_id(id, console_on)
	_power_hash = 0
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
	var hb: Dictionary = d.get("held_by", {})
	for k in hb:
		if state.objects.has(int(k)):
			state.pick_up(int(k), str(hb[k]))
	roster = p_roster
	_apply_full_state()
	_ensure_ship()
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
	var tid := state.pushed_trolley(pname)
	if tid >= 0:
		state.objects[tid].pusher = ""
		_send_obj(tid)
	var hid := state.held_of(pname)
	if hid >= 0:
		var ho: Dictionary = state.held[hid].o
		ev_put.rpc(hid, state.put_down(hid, ho.pos, float(ho.rot)))
	# getragene Shabti am letzten Ort absetzen
	for sid in state.ensure_player(pname).carried:
		if state.shabti.has(sid):
			state.shabti[sid].carried_by = ""
			state.shabti[sid].pos = state.ensure_player(pname).pos
			ev_shabti.rpc(sid, state.shabti[sid])
	state.ensure_player(pname).carried = []
	if stations.has(id):
		stations.erase(id)
		ev_station.rpc(id, -1, 0)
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
	_apply_looks.call_deferred()

func player_node(id: int) -> Node3D:
	return players_root.get_node_or_null(str(id))

func name_of(id: int) -> String:
	return str(roster.get(id, {}).get("name", ""))

# ============================================================== Spielerpositionen
## Positionen laufen über den Server und gehen nur an Spieler, die bereits in der Welt sind.
@rpc("any_peer", "call_local", "unreliable_ordered")
func req_pose(pos: Vector3, yaw: float, pitch: float, tool: int, stack_n: int) -> void:
	if not is_server():
		return
	var s := _sender()
	if not roster.has(s):
		return
	if s != multiplayer.get_unique_id():
		_check_jump(s, pos)
		var p := player_node(s)
		if p:
			p.apply_pose(pos, yaw, pitch, tool, stack_n)
	for id in roster:
		if id != s and id != multiplayer.get_unique_id():
			ev_pose.rpc_id(id, s, pos, yaw, pitch, tool, stack_n)

@rpc("authority", "call_remote", "unreliable_ordered")
func ev_pose(pid: int, pos: Vector3, yaw: float, pitch: float, tool: int, stack_n: int) -> void:
	var p := player_node(pid)
	if p and pid != multiplayer.get_unique_id():
		p.apply_pose(pos, yaw, pitch, tool, stack_n)

# ============================================================== Server-Hilfen
func _sender() -> int:
	var id := multiplayer.get_remote_sender_id()
	return id if id != 0 else multiplayer.get_unique_id()

var _pose_last := {}    # Gast -> [Position, Zeit] (nur Server)
var _pose_block := {}   # Gast -> Zeit, bis seine Aktionen gesperrt sind
var _pose_free := {}    # Gast -> Zeit, bis Sprünge erlaubt sind (Palmenwippe, Aufzug, Konsole)

static func _clock() -> float:
	return Time.get_ticks_msec() / 1000.0

## Sprunggrenze: eine Positionsmeldung, die schneller springt als möglich, sperrt kurz die Aktionen des Gasts.
func _check_jump(s: int, pos: Vector3) -> void:
	var now := _clock()
	var last: Array = _pose_last.get(s, [])
	_pose_last[s] = [pos, now]
	if last.is_empty() or now < float(_pose_free.get(s, 0.0)):
		return
	if WorldState.pose_jump(last[0], pos, now - float(last[1])):
		_pose_block[s] = now + Cfg.POSE_BLOCK
		print("SPRUNG: Gast %d meldet %s nach %s – Aktionen kurz gesperrt" % [s, pos, last[0]])

## Der Server bewegt den Gast selbst (oder erlaubt es): Sprünge zählen eine Weile nicht.
## clear: auch eine schon gesetzte Sperre aufheben (nur Palmenwippe – dort fliegt der Gast los, bevor der Server zusagt).
func _pose_grace(s: int, secs: float, clear := false) -> void:
	_pose_free[s] = _clock() + secs
	if clear:
		_pose_block.erase(s)

func _near(sender: int, pos: Vector3, reach := Cfg.INTERACT_REACH) -> bool:
	var p := player_node(sender)
	if p == null:
		return false
	if _clock() < float(_pose_block.get(sender, 0.0)):
		print("SPERRE: Aktion von Gast %d bei %s abgewiesen (gerade gesprungen)" % [sender, pos])
		return false
	return (p.global_position + Vector3(0, 1.6, 0)).distance_to(pos) <= reach + Cfg.SERVER_REACH_TOLERANCE

func _send_inv(pname: String) -> void:
	ev_inv.rpc(pname, state.ensure_player(pname))

func _send_obj(oid: int) -> void:
	ev_obj.rpc(oid, state.objects[oid], state.coins)

## Client meldet „Erste Schritte“, die er lokal schon erledigt hat (z. B. nach einem Namenswechsel)
@rpc("any_peer", "call_local", "reliable")
func req_tut_restore(bits: int) -> void:
	if not is_server():
		return
	var pname := name_of(_sender())
	if pname == "":
		return
	var p := state.ensure_player(pname)
	p.tut = int(p.tut) | (bits & WorldState.TUT_ALL)
	_send_inv(pname)

func _tut(pname: String, flag: int) -> void:
	var p := state.ensure_player(pname)
	p.tut = int(p.tut) | flag

# ============================================================== Lehm
@rpc("any_peer", "call_local", "reliable")
func req_scoop(pile_pos: Vector3) -> void:
	if not is_server():
		return
	var s := _sender()
	var pname := name_of(s)
	if pname == "" or not _near(s, pile_pos, 4.0) or pile_pos.z > WorldBuilder.BANK_Z + 5.0:
		return
	var p := state.ensure_player(pname)
	var lvl := state.bowl_level(pname)
	if int(p.bowl) >= int(lvl[0]):
		ev_toast.rpc_id(s, "Deine Lehmschale ist voll – gieß sie in eine Form.")
		return
	var before := int(p.bowl)
	p.bowl = mini(int(lvl[0]), int(p.bowl) + int(round(float(lvl[1]) * HerdSim.scoop_mult(state, pname))))   # Perlbrause +25 % [V]
	state.stat_add(pname, "clay_g", int(p.bowl) - before)
	_tut(pname, WorldState.TUT_SCOOP)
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
		ev_toast.rpc_id(s, "Deine Lehmschale ist leer – schöpf Lehm an der Tongrube.")
		return
	var used := 0
	if o.type == "rack":
		used = state.pour_into_rack(oid, int(p.bowl))
	elif o.type in ["hopper", "tonkatapult"]:
		used = mini(int(p.bowl), MachineSim.clay_cap_g(str(o.type), o) - int(o.clay))
		o.clay = int(o.clay) + used
	elif o.type in GoldSim.SIEVES:
		used = GoldSim.pour(o, int(p.bowl))
	if used <= 0:
		return
	p.bowl = int(p.bowl) - used
	_tut(pname, WorldState.TUT_POUR)
	_send_inv(pname)
	_send_obj(oid)
	ev_sfx.rpc("pour", o.pos)

## Lehmhaufen mit der Lehmschale: leere Schale → Ton nehmen, sonst Ton hineinkippen [V „3.9 kg nehmen“ / „Put 3.9 kg in“].
@rpc("any_peer", "call_local", "reliable")
func req_heap(oid: int) -> void:
	if not is_server() or not state.objects.has(oid) or state.objects[oid].type != "lehmhaufen":
		return
	var s := _sender()
	var pname := name_of(s)
	var o: Dictionary = state.objects[oid]
	if pname == "" or not _near(s, o.pos):
		return
	var p := state.ensure_player(pname)
	var cap := int(state.bowl_level(pname)[0])
	if int(p.bowl) <= 0:
		var take := mini(cap, int(o.clay))
		if take <= 0:
			ev_toast.rpc_id(s, "Der Lehmhaufen ist leer.")
			return
		o.clay = int(o.clay) - take
		p.bowl = take
		_tut(pname, WorldState.TUT_SCOOP)
		ev_sfx.rpc("scoop", o.pos)
	else:
		var hcap := MachineSim.clay_cap_g("lehmhaufen", o)
		var put := mini(int(p.bowl), hcap - int(o.clay))
		if put <= 0:
			ev_toast.rpc_id(s, "Der Lehmhaufen ist voll (%d kg)." % (hcap / 1000))
			return
		o.clay = int(o.clay) + put
		p.bowl = int(p.bowl) - put
		ev_sfx.rpc("pour", o.pos)
	_send_inv(pname)
	_send_obj(oid)

## Pusten (Hände, RMB) auf ein Formenregal oder Fächeln mit dem Papyrus-Handfächer auf alle Regale vor dem Spieler.
@rpc("any_peer", "call_local", "unreliable_ordered")
func req_blow(oid: int, origin: Vector3, dir: Vector3) -> void:
	if not is_server():
		return
	var s := _sender()
	var pname := name_of(s)
	if pname == "":
		return
	var fan := state.fan_hand_mult(pname)
	var targets := []
	if fan > 0.0:
		for rid in state.fan_hand_targets(pname, origin, dir):
			if _near(s, state.objects[rid].pos, state.fan_hand_range(pname) + 1.0):   # origin kommt vom Client
				targets.append(rid)
	elif state.objects.has(oid) and state.objects[oid].type == "rack" and _near(s, state.objects[oid].pos):
		targets.append(oid)
	var mult := fan if fan > 0.0 else Cfg.BLOW_MULT
	for rid in targets:
		var r: Dictionary = state.objects[rid]
		if not state.rack_has_drying(rid):
			continue
		r.blow_until = state.play_time + 0.45
		r.blow_mult = mult
		if not (int(state.ensure_player(pname).tut) & WorldState.TUT_BLOW):
			_tut(pname, WorldState.TUT_BLOW)
			_send_inv(pname)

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
	# Beim Schieben landen eingesammelte Ziegel im Karren [V]
	var tid := state.pushed_trolley(pname)
	var target: Array = state.objects[tid].bricks if tid >= 0 else p.stack
	var cap := state.trolley_cap(state.objects[tid]) if tid >= 0 else state.stack_cap(pname)
	if target.size() >= cap:
		ev_toast.rpc_id(s, "Der Karren ist voll." if tid >= 0 else "Du kannst nicht mehr tragen – trainier Stärke im Fitnessstudio.")
		return
	var got := 0
	if o.type == "rack":
		for m in o.molds:
			if int(m.state) == WorldState.MOLD_READY and target.size() < cap:
				target.append(WorldState.take_mold(m))
				got += 1
	elif o.type in ["crate", "lager"]:
		while (o.bricks as Array).size() > 0 and target.size() < cap:
			target.append((o.bricks as Array).pop_back())
			got += 1
	if got == 0:
		return
	if tid >= 0:
		_send_obj(tid)
	_tut(pname, WorldState.TUT_COLLECT)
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
	if pname == "" or not o.type in ["crate", "lager", "ziegeltribok", "taubenschlag"] or not _near(s, o.pos):
		return
	var p := state.ensure_player(pname)
	while (p.stack as Array).size() > 0 and (o.bricks as Array).size() < BeltSim.cap_of(str(o.type), o):
		(o.bricks as Array).append((p.stack as Array).pop_back())
	_send_inv(pname)
	_send_obj(oid)
	ev_sfx.rpc("thud", o.pos)

## Setzt einen Ziegel auf die Zielzelle, mit "Zusätzliche Hände" weitere auf benachbarte gestützte Zellen.
@rpc("any_peer", "call_local", "reliable")
func req_place(cell: int) -> void:
	if not is_server():
		return
	var s := _sender()
	var pname := name_of(s)
	if pname == "" or cell < 0 or cell >= state.layout.total:
		return
	var p := state.ensure_player(pname)
	var tid := state.pushed_trolley(pname)
	var source: Array = p.stack
	if tid >= 0 and not (state.objects[tid].bricks as Array).is_empty():
		source = state.objects[tid].bricks   # "Aus dem Karren setzen" [V]
	if source.is_empty():
		return
	if not _near(s, state.layout.id_center(cell), state.place_reach(pname)):
		return
	if cell == state.capstone_id():
		ev_toast.rpc_id(s, "Der Schlussstein kommt zum Schluss: Wenn alles andere steht, krönt ihr die Pyramide oben auf dem Gipfel.")
		return
	if not state.can_place(cell):
		# Gleichzeitige Platzierung: die erste Anfrage gewinnt.
		ev_toast.rpc_id(s, "Hier kann gerade kein Ziegel liegen.")
		return
	var cells := [cell]
	var extra := state.bricks_per_click(pname) - 1
	if extra > 0:
		cells.append_array(_neighbour_cells(cell, mini(extra, source.size() - 1)))
	var from_trolley: bool = tid >= 0 and source == state.objects[tid].bricks
	for c in cells:
		var mat: int = source.pop_back()
		var reward := state.apply_place(c, mat, pname)
		p.placed = int(p.placed) + 1
		state.stat_add(pname, "trolley" if from_trolley else "hand", 1)
		if mat == Cfg.MAT_GOLD:
			state.stat_add(pname, "gold", 1)
		elif Cfg.is_carved(mat):
			state.stat_add(pname, "carved", 1)
		ev_placed.rpc(c, mat, state.coins, reward)
	_tut(pname, WorldState.TUT_PLACE)
	_send_inv(pname)
	if tid >= 0:
		_send_obj(tid)

func _neighbour_cells(cell: int, count: int) -> Array:
	var c := state.layout.decode(cell)
	var out := []
	for r in range(1, 4):
		for dz in range(-r, r + 1):
			for dx in range(-r, r + 1):
				if out.size() >= count:
					return out
				if maxi(absi(dx), absi(dz)) != r or not state.layout.is_valid(c.x, c.y + dx, c.z + dz):
					continue
				var id := state.layout.cell_id(c.x, c.y + dx, c.z + dz)
				if state.can_place(id):
					out.append(id)
	return out

@rpc("authority", "call_local", "reliable")
func ev_placed(cell: int, mat: int, coins: int, _reward: int) -> void:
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
	Fx.dust(self, state.layout.id_center(cell) - Vector3(0, Cfg.BRICK * 0.45, 0))

# ============================================================== Monumente
@rpc("any_peer", "call_local", "reliable")
func req_monument_add(oid: int) -> void:
	if not is_server() or not state.objects.has(oid):
		return
	var s := _sender()
	var pname := name_of(s)
	var o: Dictionary = state.objects[oid]
	if pname == "" or not WorldState.is_monument(o.type) or not _near(s, o.pos, state.place_reach(pname) + 4.0):
		return
	var need := int(Cfg.PLANS[o.type].need)
	var p := state.ensure_player(pname)
	var n := mini(state.bricks_per_click(pname), need - int(o.filled))
	n = mini(n, (p.stack as Array).size())
	if n <= 0:
		return
	for i in n:
		var mat := int((p.stack as Array).pop_back())
		o.qsum = float(o.get("qsum", 0.0)) + (float(Cfg.MONUMENT_QUALITY.get(Cfg.base_of(mat), 1.0)) * 0.6 * Cfg.carve_factor(Cfg.carve_quality(mat)) if Cfg.is_carved(mat) else float(Cfg.MONUMENT_QUALITY.get(mat, 1.0)))   # geschnitzt: Basis × 0,6 × Schnitz-Faktor [A] (Lehm 100 % = 1,8 wie bisher)
	o.filled = int(o.filled) + n
	_send_inv(pname)
	_send_obj(oid)
	ev_sfx.rpc("place", o.pos)
	if int(o.filled) >= need and not state.blessings.has(o.type):
		var q := WorldState.monument_quality(o)
		state.blessings[o.type] = q
		ev_blessing.rpc(o.type, q)
		ev_feed.rpc("%s vollendet: %s" % [Cfg.PLANS[o.type].name, WorldState.blessing_text(o.type, q)])

@rpc("authority", "call_local", "reliable")
func ev_blessing(type: String, quality: float) -> void:
	if state:
		state.blessings[type] = quality
	blessings_changed.emit()
	notify.emit(WorldState.blessing_text(type, quality).to_upper())

# ============================================================== Werfen / Aufheben
@rpc("any_peer", "call_local", "reliable")
func req_throw(origin: Vector3, dir: Vector3, strength: float) -> void:
	if not is_server():
		return
	var s := _sender()
	var pname := name_of(s)
	if pname == "" or not _near(s, origin, 1.0):
		return
	var p := state.ensure_player(pname)
	if (p.stack as Array).is_empty():
		return
	var mat: int = (p.stack as Array).pop_back()
	var lid := state.new_id()
	var d := {"mat": mat, "pos": origin + dir.normalized() * 1.8, "rot": Vector3.ZERO}
	state.loose[lid] = d
	ev_loose_add.rpc(lid, d)
	var body: RigidBody3D = loose_nodes.get(lid)
	if body:
		body.linear_velocity = dir.normalized() * state.throw_speed() * clampf(strength, 0.1, 1.0)
		body.angular_velocity = Vector3(randf_range(-2, 2), randf_range(-2, 2), randf_range(-2, 2))
	_send_inv(pname)
	ev_sfx.rpc("throw", origin)

@rpc("any_peer", "call_local", "reliable")
func req_pickup(lid: int) -> void:
	if not is_server() or not loose_nodes.has(lid):
		return
	var s := _sender()
	var pname := name_of(s)
	var body: Node3D = loose_nodes[lid]
	if pname == "" or not _near(s, body.global_position, Cfg.INTERACT_REACH + 1.0):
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
	b.mass = 60.0
	b.set_meta("kind", "loose")
	b.set_meta("oid", lid)
	var mi := MeshInstance3D.new()
	mi.mesh = _brick_mesh
	mi.material_override = WorldBuilder.brick_material(int(d.mat))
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
	var pname := name_of(s)
	if pname == "" or not _near(s, pos, 10.0):
		return
	var plan: Dictionary = Cfg.PLANS[plan_id]
	if plan.get("hidden", false) or not state.plan_available(plan_id):
		ev_toast.rpc_id(s, "Diesen Bauplan habt ihr noch nicht – es gibt ihn beim Nilhändler.")
		return
	if state.placed_count < int(plan.unlock):
		ev_toast.rpc_id(s, "Noch gesperrt – freigeschaltet bei %s Ziegeln." % Ui.fmt(int(plan.unlock)))
		return
	if plan.get("unique", false) and int(state.plans_bought.get(plan_id, 0)) > 0:
		ev_toast.rpc_id(s, "Davon gibt es nur einen pro Team.")
		return
	var price := Cfg.plan_price(plan_id, int(state.plans_bought.get(plan_id, 0)))
	if state.coins < price:
		ev_toast.rpc_id(s, "Nicht genug Münzen – %s fehlen noch." % Ui.fmt(price - state.coins))
		return
	var spot := place_spot(plan_id, pos, rot)
	if spot.has("err"):
		ev_toast.rpc_id(s, str(spot.err))
		return
	pos = spot.pos
	rot = spot.rot
	state.coins -= price
	state.plans_bought[plan_id] = int(state.plans_bought.get(plan_id, 0)) + 1
	var oid := state.add_object(plan_id, pos, rot)
	ev_obj_add.rpc(oid, state.objects[oid], state.coins, state.plans_bought)
	ev_sfx.rpc("buy", pos)
	ev_feed.rpc("%s hat %s gebaut (-%s)" % [pname, plan.name, Ui.fmt(price)])

## Lage für ein Gebäude an einem Zielpunkt – Bauen, Absetzen und die Vorschau nutzen denselben Weg.
## Gibt {pos, rot} oder {err} zurück.
func place_spot(type: String, pos: Vector3, rot: float) -> Dictionary:
	if Cfg.PLANS.has(type) and Cfg.PLANS[type].get("grid", false):
		pos = snap_to_grid(pos)
	if type == "steinrampe":
		rot = WorldState.yaw_of_dir(WorldState.ramp_dir(rot))
	if WorldState.is_deck(type):
		# Baugerüst: Lage aus dem Zielpunkt (an der Stufenkante, nach außen)
		return state.deck_place(type, pos, rot)
	if type == "schlittenaufzug":
		return state.lift_place(pos)
	var why := placement_why(pos, type, type in ["arbeitsposten", "lager", "crate"], rot)
	if why != "":
		return {"err": why}
	if type == "nilkai":
		if not PowerSim.near_bank(pos, WorldState.KAI_BANK):
			return {"err": "Der Nil-Kai gehört direkt ans Flussufer."}
		rot = 0.0   # Steg zeigt immer aufs Wasser
	if type == "wasserrad" and not PowerSim.near_bank(pos, 3.5):
		return {"err": "Das Strömungsrad gehört direkt ans Flussufer."}
	if type == "tonschoepfer" and not PowerSim.near_bank(pos, Cfg.TONSCHOEPFER_BANK):
		return {"err": "Der Lehmbagger muss nah am Flussufer stehen."}
	if type == "schlammrad" and not PowerSim.near_bank(pos, Cfg.SCHLAMMRAD_BANK):
		return {"err": "Das Schlammschöpfrad muss nah am Flussufer stehen, um Grubenlehm zu schöpfen."}
	return {"pos": pos, "rot": rot}

static func footprint(type: String) -> float:
	return WorldState.footprint(type)

func snap_to_grid(pos: Vector3) -> Vector3:
	var k := BeltSim.world_to_tile(state, pos)
	return BeltSim.tile_center(state, k)

func placement_free(pos: Vector3, type := "", on_pyramid_ok := false, rot := 0.0) -> bool:
	return placement_why(pos, type, on_pyramid_ok, rot) == ""

## Warum hier nicht gebaut werden kann ("" = geht). Eigene Meldung für „zu nah an der Pyramide“ [V vT 0:34:28, Wortlaut eigen].
func placement_why(pos: Vector3, type := "", on_pyramid_ok := false, rot := 0.0) -> String:
	const BLOCKED := "Hier steht etwas im Weg."
	# Steinrampe: eigene Feldprüfung (drei Felder, gestützt), darf an und auf die Pyramide
	if type == "steinrampe":
		if not state.ramp_ok(pos, rot) or pos.z < WorldBuilder.BANK_Z - 1.0:
			return "Die Rampe braucht festen Grund und eine Stufe davor."
		for o in state.objects.values():
			if o.type != "steinrampe" and not WorldState.is_deck(o.type) \
					and (o.pos as Vector3).distance_to(pos) < footprint(type) + footprint(o.type) - 1.0:
				return BLOCKED
		return ""
	if WorldState.is_deck(type):
		return state.deck_check(type, pos, rot)
	var on_deck := false
	for k in state.object_tiles({"type": type, "pos": pos}):
		if state.belts.has(k) or state.shafts.has(k) or state.shaft_alias.has(k):
			return BLOCKED
		# nichts auf eine Steinrampe stellen
		if state.obj_tiles.has(k) and state.objects.has(state.obj_tiles[k]) and state.objects[state.obj_tiles[k]].type == "steinrampe":
			return BLOCKED
		var c := BeltSim.unkey(k)
		if BeltSim.solid(state, c.x, c.y, c.z):
			return BLOCKED
		if not BeltSim.has_floor(state, c.x, c.y, c.z):
			return "Hier fehlt fester Boden."
		on_deck = on_deck or state.decks.has(k)
	var half := (state.layout.base_side * Cfg.BRICK) * 0.5 + 1.0
	var rel := pos - state.layout.center
	# auf der Pyramide nur Lager, Kisten, Arbeitsposten – oder alles, was (teils) auf einem Baugerüst steht
	if not on_pyramid_ok and not on_deck and absf(rel.x) < half + footprint(type) and absf(rel.z) < half + footprint(type):
		return "Zu dicht an der Pyramide."
	if pos.z < WorldBuilder.BANK_Z - 1.0:
		return "Das ist schon der Fluss."
	# 0.9.91: Rechtecke nach Modellmaß statt Kreisen, mit Mindestlücke (Cfg.BUILD_RECT/BUILD_GAP, Grundriss am Boden)
	if state.build_blocker(type, pos, rot) >= 0:
		return BLOCKED
	return ""

## Steht ein Spieler auf diesem Baugerüst? (Server: Positionen der Spielerknoten)
func _deck_has_player(oid: int) -> bool:
	var tiles := state.object_tiles(state.objects[oid])
	for p in players_root.get_children():
		if p is Node3D and tiles.has(BeltSim.world_to_tile(state, (p as Node3D).global_position)):
			return true
	return false

@rpc("any_peer", "call_local", "reliable")
func req_sell(oid: int) -> void:
	if not is_server() or not state.objects.has(oid):
		return
	var s := _sender()
	if name_of(s) == "" or not _near(s, state.objects[oid].pos, 10.0):
		return
	_sell(s, oid)

## Warum sich dieses Gebäude nicht abreißen/einpacken lässt ("" = geht)
func sell_block(o: Dictionary, oid: int) -> String:
	if o.type in ["basar", "schabti_markt"] or WorldState.is_monument(o.type):
		return "Das bleibt stehen."
	if o.type == "saenfte" and str(o.get("rider", "")) != "":
		return "Da sitzt gerade jemand drin."
	if bool(o.get("starter", false)) and state.placed_count < 1000:
		return "Startausstattung kann erst ab 1.000 Ziegeln entfernt werden."
	if WorldState.is_deck(o.type) and state.objects.has(oid):
		var why := state.deck_busy(oid)
		if why == "" and is_server() and _deck_has_player(oid):
			why = "Geht nicht – auf dem Gerüst steht noch jemand."
		if why != "":
			return why
	var inside := 0
	if MachineSim.MACHINES.has(o.type):
		inside = o.inp.size() + o.out.size() + int(o.get("chips", 0))
	elif o.type in GoldSim.SIEVES:
		inside = int(o.pan)
	elif o.type == "goldtruhe":
		inside = int(o.gold)
	if inside > 0:
		return "Erst leeren (%d drin)." % inside
	if o.type == "lager" and not (o.bricks as Array).is_empty():
		return "Erst das Lager leeren (%d Ziegel drin)." % (o.bricks as Array).size()
	return ""

## Erstattung beim Abreißen: in der ersten Minute alles, danach die Hälfte [B]
func sell_refund(o: Dictionary) -> int:
	if not Cfg.PLANS.has(o.type):
		return 0
	var paid := Cfg.plan_price(o.type, maxi(int(state.plans_bought.get(o.type, 1)) - 1, 0))
	return paid if state.play_time - float(o.t) <= Cfg.SELL_FULL_REFUND_S else paid / 2

func _sell(s: int, oid: int) -> void:
	var o: Dictionary = state.objects[oid]
	var why := sell_block(o, oid)
	if why != "":
		ev_toast.rpc_id(s, why)
		return
	var refund := sell_refund(o)
	if Cfg.PLANS.has(o.type):
		state.plans_bought[o.type] = maxi(int(state.plans_bought.get(o.type, 1)) - 1, 0)
	if o.type in ["crate", "karren"]:
		for m in o.bricks:
			var lid := state.new_id()
			var d := {"mat": int(m), "pos": (o.pos as Vector3) + Vector3(randf_range(-0.5, 0.5), 2.5, randf_range(-0.5, 0.5)), "rot": Vector3.ZERO}
			state.loose[lid] = d
			ev_loose_add.rpc(lid, d)
	for sid in state.shabti:
		if int(state.shabti[sid].job) == oid:
			state.shabti[sid].job = -1
	state.coins += refund
	state.remove_object(oid)
	ev_obj_remove.rpc(oid, state.coins, state.plans_bought)
	if o.type == "tablett":
		return   # ein Tablett wird nur weggeräumt
	ev_feed.rpc("%s abgerissen (+%s)" % [Cfg.PLANS[o.type].name if Cfg.PLANS.has(o.type) else o.type, Ui.fmt(refund)])

# ============================================================== Gebäude tragen (E halten) [V]
@rpc("any_peer", "call_local", "reliable")
func req_carry(oid: int) -> void:
	if not is_server() or not state.objects.has(oid):
		return
	var s := _sender()
	var pname := name_of(s)
	var o: Dictionary = state.objects[oid]
	if pname == "" or not _near(s, o.pos, Cfg.MOVE_REACH):
		return
	var why := carry_block(pname, oid)
	if why == "" and o.type == "saenfte" and str(o.get("rider", "")) != "":
		why = "Da sitzt gerade jemand drin."
	if why == "" and WorldState.is_deck(o.type) and _deck_has_player(oid):
		why = "Geht nicht – auf dem Gerüst steht noch jemand."
	if why == "" and oid in stations.values():
		why = "Da ist gerade jemand dran."
	if why != "":
		ev_toast.rpc_id(s, why)
		return
	state.pick_up(oid, pname)
	ev_held.rpc(oid, pname)

## Warum dieser Spieler das Gebäude nicht aufheben kann ("" = geht); auch für den Tooltip beim Gast
func carry_block(pname: String, oid: int) -> String:
	var o: Dictionary = state.objects[oid]
	if not WorldState.can_carry_type(o.type):
		return "Das bleibt, wo es steht."
	if state.held_of(pname) >= 0 or state.pushed_trolley(pname) >= 0 or _held_drum(pname) >= 0 \
			or not (state.ensure_player(pname).get("carried", []) as Array).is_empty():
		return "Du hast die Hände schon voll."
	if WorldState.is_deck(o.type):
		return state.deck_busy(oid)
	return ""

@rpc("any_peer", "call_local", "reliable")
func req_put(pos: Vector3, rot: float) -> void:
	if not is_server():
		return
	var s := _sender()
	var pname := name_of(s)
	var oid := state.held_of(pname)
	if pname == "" or oid < 0 or not _near(s, pos, 10.0):
		return
	var spot := place_spot(str(state.held[oid].o.type), pos, rot)
	if spot.has("err"):
		ev_toast.rpc_id(s, str(spot.err))
		return
	ev_put.rpc(oid, state.put_down(oid, spot.pos, float(spot.rot)))
	ev_sfx.rpc("click", spot.pos)

## Q halten beim Tragen: einpacken – das Gebäude geht zurück an seinen Platz und wird dort abgerissen [V „Einpacken +24“]
@rpc("any_peer", "call_local", "reliable")
func req_pack() -> void:
	if not is_server():
		return
	var s := _sender()
	var pname := name_of(s)
	var oid := state.held_of(pname)
	if pname == "" or oid < 0:
		return
	var why := sell_block(state.held[oid].o, -1)
	if why != "":
		ev_toast.rpc_id(s, why)
		return
	var ho: Dictionary = state.held[oid].o
	ev_put.rpc(oid, state.put_down(oid, ho.pos, float(ho.rot)))
	_sell(s, oid)

@rpc("authority", "call_local", "reliable")
func ev_held(oid: int, by: String) -> void:
	if not synced:
		return
	if not is_server() and state.objects.has(oid):
		state.pick_up(oid, by)
	if views.has(oid):
		views[oid].queue_free()
		views.erase(oid)
	Sfx.play("click")

@rpc("authority", "call_local", "reliable")
func ev_put(oid: int, d: Dictionary) -> void:
	if not synced:
		return
	if not is_server():
		state.held.erase(oid)
		state.objects[oid] = d
		state.rebuild_caches()
	if views.has(oid):
		views[oid].queue_free()
		views.erase(oid)
	_spawn_view(oid)

@rpc("authority", "call_local", "reliable")
func ev_obj_add(oid: int, d: Dictionary, coins: int, bought: Dictionary) -> void:
	if not synced:
		return
	if not is_server():
		state.objects[oid] = d
		state.coins = coins
		state.plans_bought = bought
		state.rebuild_caches()
	_spawn_view(oid)
	_refresh_deck_rails()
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
func ev_obj_remove(oid: int, coins: int, bought: Dictionary) -> void:
	if not synced:
		return
	state.remove_object(oid)
	state.coins = coins
	state.plans_bought = bought
	if views.has(oid):
		views[oid].queue_free()
		views.erase(oid)
	_refresh_deck_rails()
	coins_changed.emit(state.coins)

## Gerüst-Geländer neu aufbauen, wenn Gebäude dazukommen oder verschwinden (0.9.92).
func _refresh_deck_rails() -> void:
	for v in views.values():
		if WorldState.is_deck(v.type):
			v.deck_rail()

# ============================================================== Polierstein
var _last_polish := {}

@rpc("any_peer", "call_local", "reliable")
func req_polish_put(oid: int) -> void:
	if not is_server() or not state.objects.has(oid):
		return
	var s := _sender()
	var pname := name_of(s)
	var o: Dictionary = state.objects[oid]
	if pname == "" or not o.type in ["polierstein", "schreiberbank"] or not _near(s, o.pos):
		return
	var p := state.ensure_player(pname)
	if o.type == "polierstein":
		# alle Lehmziegel aus der Hand auf den Stein, bis er voll ist [B vI 0:14:48: 9 Ziegel als Stapel]
		var st: Array = p.stack
		var n := 0
		while not st.is_empty() and int(st[-1]) == Cfg.MAT_PLAIN and int(o.mud) < int(WorldState.polish_caps(o)[0]):
			st.pop_back()
			o.mud = int(o.mud) + 1
			n += 1
		if n == 0:
			ev_toast.rpc_id(s, "Der Stein ist voll." if not st.is_empty() and int(st[-1]) == Cfg.MAT_PLAIN else "Nur Lehmziegel lassen sich polieren.")
			return
		_send_inv(pname)
		_send_obj(oid)
		ev_sfx.rpc("thud", o.pos)
		return
	# Ritzbank: alle passenden Ziegel aus der Hand ins Eingangsfach [V „Put 4 bricks in (in-tray 4/6)“]
	var hand: Array = p.stack
	var k := 0
	while not hand.is_empty() and WorldState.carve_accepts(o, int(hand[-1])):
		(o.inp as Array).append(hand.pop_back())
		k += 1
	if k == 0:
		if hand.is_empty():
			ev_toast.rpc_id(s, "Du trägst keinen Ziegel.")
		elif (o.inp as Array).size() >= Cfg.CARVE_IN:
			ev_toast.rpc_id(s, "Die Ritzbank ist voll.")
		else:
			ev_toast.rpc_id(s, "Der Ziegel ist schon geschnitzt." if Cfg.is_carved(int(hand[-1])) else "Ton lässt sich nicht schnitzen.")
		return
	_send_inv(pname)
	_send_obj(oid)
	ev_sfx.rpc("thud", o.pos)

## Polierfortschritt durch Mausbewegung. Der Server begrenzt die Geschwindigkeit.
@rpc("any_peer", "call_local", "unreliable_ordered")
func req_polish(oid: int, amount: float) -> void:
	if not is_server() or not state.objects.has(oid):
		return
	var s := _sender()
	var o: Dictionary = state.objects[oid]
	if name_of(s) == "" or o.type != "polierstein" or not _near(s, o.pos):   # Ritzbank: nur per Minispiel (req_carve)
		return
	var dt := clampf(state.play_time - float(_last_polish.get(s, state.play_time - 0.5)), 0.0, 0.5)
	_last_polish[s] = state.play_time
	# Polierstein: höchstens ein Ziegel je Schrubbzeit [V 0,35 s]
	var cap := dt / float(MachineSim.level_value(o, "zeit"))
	var done := state.add_polish(oid, clampf(amount, 0.0, cap))
	_send_obj(oid)
	if done:
		ev_sfx.rpc("coin", o.pos)

## 0.9.44: Schnitz-Minispiel. Beginn merkt sich der Server (bleibt bei Wiederaufnahme am selben Ziegel), damit die Qualität zeitlich begrenzt ist.
var _carve_start := {}

@rpc("any_peer", "call_local", "reliable")
func req_carve_begin(oid: int) -> void:
	if not is_server() or not state.objects.has(oid):
		return
	var s := _sender()
	var o: Dictionary = state.objects[oid]
	if name_of(s) == "" or o.type != "schreiberbank" or not _near(s, o.pos):
		return
	var st: Array = _carve_start.get(s, [])
	var piece := WorldState.carve_piece(o)
	if st.is_empty() or int(st[0]) != oid or int(st[2]) != piece:
		_carve_start[s] = [oid, state.play_time, piece]

@rpc("any_peer", "call_local", "reliable")
func req_carve(oid: int, q: float) -> void:
	if not is_server() or not state.objects.has(oid):
		return
	var s := _sender()
	var o: Dictionary = state.objects[oid]
	var st: Array = _carve_start.get(s, [])
	if name_of(s) == "" or o.type != "schreiberbank" or not _near(s, o.pos) or st.is_empty() or int(st[0]) != oid \
			or int(st[2]) != WorldState.carve_piece(o):
		return
	q = minf(clampf(q, 0.0, 1.0), (state.play_time - float(st[1])) / Cfg.CARVE_MIN_TIME)
	if q < 0.05:
		return
	if not state.carve_brick(oid, q):
		ev_toast.rpc_id(s, "Das Ausgangsfach ist voll – erst Ziegel nehmen.")
		return
	_carve_start.erase(s)
	_send_obj(oid)
	ev_sfx.rpc("coin", o.pos)

@rpc("any_peer", "call_local", "reliable")
func req_polish_take(oid: int) -> void:
	if not is_server() or not state.objects.has(oid):
		return
	var s := _sender()
	var pname := name_of(s)
	var o: Dictionary = state.objects[oid]
	if pname == "" or not o.type in ["polierstein", "schreiberbank"] or not _near(s, o.pos):
		return
	var p := state.ensure_player(pname)
	if o.type == "polierstein":
		# fertige Ziegel nehmen, so viele in die Hände passen; ohne fertige die Lehmziegel zurück
		var key := "pol" if int(o.pol) > 0 else "mud"
		var n := mini(int(o[key]), state.stack_cap(pname) - (p.stack as Array).size())
		if int(o[key]) == 0:
			return
		if n <= 0:
			ev_toast.rpc_id(s, "Du kannst nicht mehr tragen.")
			return
		for i in n:
			(p.stack as Array).append(Cfg.MAT_POLISHED if key == "pol" else Cfg.MAT_PLAIN)
		o[key] = int(o[key]) - n
		if int(o.mud) == 0:
			o.progress = 0.0
		_send_inv(pname)
		_send_obj(oid)
		return
	# Ritzbank: einen Ziegel nehmen [V „Take 1 brick“] – geschnitzte zuerst, sonst den hintersten aus dem Eingangsfach
	var tray: Array = o.out if not (o.out as Array).is_empty() else o.inp
	if tray.is_empty():
		return
	if (p.stack as Array).size() >= state.stack_cap(pname):
		ev_toast.rpc_id(s, "Du kannst nicht mehr tragen.")
		return
	(p.stack as Array).append(int(tray.pop_back()))
	if (o.inp as Array).is_empty():
		o.progress = 0.0
	_send_inv(pname)
	_send_obj(oid)

# ============================================================== Veredelungsmaschinen
## Linksklick mit Ziegeln: passende Ziegel in den Eingang legen; mit leeren Händen: fertige aus dem Ausgang nehmen.
@rpc("any_peer", "call_local", "reliable")
func req_machine(oid: int) -> void:
	if not is_server() or not state.objects.has(oid):
		return
	var s := _sender()
	var pname := name_of(s)
	var o: Dictionary = state.objects[oid]
	if pname == "" or not MachineSim.MACHINES.has(o.type) or not _near(s, o.pos, Cfg.INTERACT_REACH + 2.0):
		return
	var p := state.ensure_player(pname)
	var stack: Array = p.stack
	var want := MachineSim.accepts(o.type)
	var put := 0
	while stack.size() > 0 and MachineSim.accepts_mat(o.type, int(stack[-1])) and MachineSim.put(o, int(stack[-1])):
		stack.pop_back()
		put += 1
	if put == 0:
		var took := 0
		while (o.out as Array).size() > 0 and stack.size() < state.stack_cap(pname):
			stack.append((o.out as Array).pop_front())
			took += 1
		if took == 0:
			if stack.size() > 0 and not MachineSim.accepts_mat(o.type, int(stack[-1])):
				ev_toast.rpc_id(s, "%s nimmt nur %s." % [Cfg.PLANS[o.type].name, Cfg.mat_name(want)])
			return
	_send_inv(pname)
	_send_obj(oid)
	ev_sfx.rpc("thud", o.pos)

@rpc("any_peer", "call_local", "reliable")
func req_machine_upgrade(oid: int, key: String) -> void:
	if not is_server() or not state.objects.has(oid):
		return
	var s := _sender()
	var o: Dictionary = state.objects[oid]
	if name_of(s) == "" or MachineSim.upgrade_def(o.type, key).is_empty() or not _near(s, o.pos, 12.0):
		return
	var lvl := int(o.up[key])
	if lvl + 1 >= MachineSim.upgrade_levels(o.type, key).size():
		return
	var cost := MachineSim.upgrade_cost(o.type, key, lvl)
	if cost < 0 or state.coins < cost:
		ev_toast.rpc_id(s, "In der Teamkasse fehlen noch %s." % Ui.fmt(maxi(0, cost - state.coins)))
		return
	state.coins -= cost
	o.up[key] = lvl + 1
	_send_obj(oid)
	ev_coins.rpc(state.coins)
	ev_feed.rpc("%s · %s jetzt %s (%s, −%s)" % [Cfg.PLANS[o.type].name, MachineSim.upgrade_def(o.type, key).name,
		MachineSim.value_text(o.type, key, lvl + 1), name_of(s), Ui.fmt(cost)])

# ============================================================== Gold
var _last_sieve := {}     # peer -> play_time
var _last_heat := {}      # peer -> play_time
var _sieve_busy := {}     # oid -> letzter Schwenk
var _gold_rng := RandomNumberGenerator.new()

## Ein Schwenk im Siebschalen-Minispiel [V „WIRBEL“]. quality 0..3 (MISS, OKAY, GOOD, PERFECT), combo ab 1.
@rpc("any_peer", "call_local", "reliable")
func req_sieve_hit(oid: int, quality: int, combo: int) -> void:
	if not is_server() or not state.objects.has(oid):
		return
	var s := _sender()
	var pname := name_of(s)
	var o: Dictionary = state.objects[oid]
	if pname == "" or o.type != "siebschale" or not _near(s, o.pos, Cfg.INTERACT_REACH + 2.0):
		return
	if state.play_time - float(_last_sieve.get(s, -10.0)) < TRAIN_HIT_MIN_INTERVAL:
		return
	_last_sieve[s] = state.play_time
	if str(o.user) != "" and str(o.user) != pname and state.play_time - float(_sieve_busy.get(oid, -10.0)) < 3.0:
		ev_toast.rpc_id(s, "%s siebt hier gerade." % o.user)
		return
	o.user = pname
	_sieve_busy[oid] = state.play_time
	var p := state.ensure_player(pname)
	var res := GoldSim.sieve_hit(state, oid, quality, combo, int(p.strength), _gold_rng)
	if quality >= 2:
		var up := state.add_xp(pname, "strength", 1 + quality)
		ev_xp.rpc_id(s, "strength", 1 + quality, up)
		_send_inv(pname)
	if res.nugget:
		ev_feed.rpc("%s HAT EIN NUGGET GEFUNDEN! (+%d Splitter)" % [pname.to_upper(), Cfg.SIEB_NUGGET])
	ev_sieve.rpc_id(s, oid, res)
	_send_obj(oid)
	if int(res.flakes) > 0:
		ev_sfx.rpc("coin", o.pos)

@rpc("authority", "call_local", "reliable")
func ev_sieve(oid: int, res: Dictionary) -> void:
	sieve_result.emit(oid, res)

## Siebschale verlassen ([Space] zurücktreten).
@rpc("any_peer", "call_local", "reliable")
func req_sieve_leave(oid: int) -> void:
	if not is_server() or not state.objects.has(oid):
		return
	var o: Dictionary = state.objects[oid]
	if o.has("user") and str(o.user) == name_of(_sender()):
		o.user = ""

## Linksklick mit leeren Händen: Goldplättchen aus Siebschale, Wiegesieb oder Truhe nehmen (bis 100 [V]).
@rpc("any_peer", "call_local", "reliable")
func req_gold_take(oid: int) -> void:
	if not is_server() or not state.objects.has(oid):
		return
	var s := _sender()
	var pname := name_of(s)
	var o: Dictionary = state.objects[oid]
	if pname == "" or not _near(s, o.pos, Cfg.INTERACT_REACH + 2.0):
		return
	var key := "gold" if o.type == "goldtruhe" else "pan"
	if not o.type in ["siebschale", "wiegesieb", "goldtruhe"] or int(o[key]) <= 0:
		return
	var p := state.ensure_player(pname)
	var n := mini(int(o[key]), Cfg.GOLD_CARRY_CAP - int(p.gold))
	if n <= 0:
		ev_toast.rpc_id(s, "Mehr Gold passt nicht in deine Hände (%d / %d)." % [int(p.gold), Cfg.GOLD_CARRY_CAP])
		return
	o[key] = int(o[key]) - n
	p.gold = int(p.gold) + n
	_send_inv(pname)
	_send_obj(oid)
	ev_sfx.rpc("coin", o.pos)

## Linksklick mit Gold in den Händen: in den Tiegel oder die Truhe legen [V „[LMB] in Tiegel oder Truhe legen“].
@rpc("any_peer", "call_local", "reliable")
func req_gold_put(oid: int) -> void:
	if not is_server() or not state.objects.has(oid):
		return
	var s := _sender()
	var pname := name_of(s)
	var o: Dictionary = state.objects[oid]
	if pname == "" or not o.type in ["goldtiegel", "goldtruhe"] or not _near(s, o.pos, Cfg.INTERACT_REACH + 2.0):
		return
	var p := state.ensure_player(pname)
	var used := 0
	if o.type == "goldtiegel":
		used = GoldSim.put_chips(o, int(p.gold))
	else:
		used = mini(int(p.gold), Cfg.TRUHE_CAP - int(o.gold))
		o.gold = int(o.gold) + maxi(used, 0)
	if used <= 0:
		ev_toast.rpc_id(s, "%s ist voll." % Cfg.PLANS[o.type].name)
		return
	p.gold = int(p.gold) - used
	_send_inv(pname)
	_send_obj(oid)
	ev_sfx.rpc("coin", o.pos)

## Rechtsklick auf den Tiegel: in das Feuer pusten [V].
@rpc("any_peer", "call_local", "unreliable_ordered")
func req_tiegel_blow(oid: int) -> void:
	if not is_server() or not state.objects.has(oid):
		return
	var s := _sender()
	var o: Dictionary = state.objects[oid]
	if name_of(s) == "" or o.type != "goldtiegel" or not _near(s, o.pos, Cfg.INTERACT_REACH + 2.0):
		return
	if state.play_time - float(_last_heat.get(s, -10.0)) < 0.18:
		return
	_last_heat[s] = state.play_time
	GoldSim.blow(o)
	_send_obj(oid)
	ev_sfx.rpc("kiln", o.pos)

# ============================================================== Königlicher Karren
var _trolley_t := 0.0

@rpc("any_peer", "call_local", "reliable")
func req_trolley_grab(oid: int) -> void:
	if not is_server():
		return
	var s := _sender()
	var pname := name_of(s)
	if pname == "":
		return
	var own := state.pushed_trolley(pname)
	if own >= 0:
		state.objects[own].pusher = ""
		_send_obj(own)
		return
	if not state.objects.has(oid):
		return
	var o: Dictionary = state.objects[oid]
	if o.type != "karren" or not _near(s, o.pos) or str(o.pusher) != "":
		return
	o.pusher = pname
	_send_obj(oid)

@rpc("any_peer", "call_local", "reliable")
func req_trolley_load(oid: int) -> void:
	if not is_server() or not state.objects.has(oid):
		return
	var s := _sender()
	var pname := name_of(s)
	var o: Dictionary = state.objects[oid]
	if pname == "" or o.type != "karren" or not _near(s, o.pos):
		return
	var p := state.ensure_player(pname)
	while (p.stack as Array).size() > 0 and (o.bricks as Array).size() < state.trolley_cap(o):
		(o.bricks as Array).append((p.stack as Array).pop_back())
	_send_inv(pname)
	_send_obj(oid)
	ev_sfx.rpc("thud", o.pos)

## Geschobene Karren folgen ihrem Schieber (Server), Clients erhalten 10 Posen pro Sekunde.
func _move_trolleys(delta: float) -> void:
	_trolley_t += delta
	var send := _trolley_t >= 0.1
	if send:
		_trolley_t = 0.0
	for oid in state.objects:
		var o: Dictionary = state.objects[oid]
		if o.type != "karren" or str(o.pusher) == "":
			continue
		var pl: Node3D = null
		for id in roster:
			if roster[id].name == o.pusher:
				pl = player_node(id)
		if pl == null:
			continue
		var yaw := pl.rotation.y
		o.pos = pl.global_position + Vector3(-sin(yaw), 0, -cos(yaw)) * 2.4
		o.pos.y = _trolley_ground(o.pos, oid, pl)
		o.rot = yaw
		if views.has(oid):
			views[oid].position = o.pos
			views[oid].rotation.y = yaw
		if send:
			ev_trolley_pose.rpc(oid, o.pos, yaw)

## Boden unter dem Karren (Steinrampe, Gelände): Strahl von oben; nur bis ±1 m um den Schieber, sonst dessen Höhe
## (kein Aufsteigen auf Kisten oder die nächste Stufe). 0.9.92: vorher sank der Karren auf der Rampe ein.
func _trolley_ground(p: Vector3, oid: int, pl: Node3D) -> float:
	var base := pl.global_position.y
	var q := PhysicsRayQueryParameters3D.create(Vector3(p.x, base + 1.0, p.z), Vector3(p.x, base - 1.0, p.z), WorldBuilder.L_WORLD | WorldBuilder.L_PYRAMID)
	var ex := []
	if views.has(oid) and views[oid] is CollisionObject3D:
		ex.append((views[oid] as CollisionObject3D).get_rid())
	if pl is CollisionObject3D:
		ex.append((pl as CollisionObject3D).get_rid())
	q.exclude = ex
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	return base if hit.is_empty() else float((hit.position as Vector3).y)

@rpc("authority", "call_remote", "unreliable_ordered")
func ev_trolley_pose(oid: int, pos: Vector3, yaw: float) -> void:
	if state and state.objects.has(oid):
		state.objects[oid].pos = pos
		state.objects[oid].rot = yaw
	if views.has(oid):
		views[oid].set_meta("target_pos", pos)
		views[oid].set_meta("target_yaw", yaw)

# ============================================================== Förderbänder
func _belt_cost(kind: String) -> int:
	return int(Cfg.PLANS[kind].cost)

@rpc("any_peer", "call_local", "reliable")
func req_belt_line(kind: String, a: int, b: int, d: int) -> void:
	if not is_server() or not kind in Cfg.BELT_KINDS or d < 0 or d > 3:
		return
	var s := _sender()
	var pname := name_of(s)
	if pname == "" or not _near(s, BeltSim.tile_center(state, a), 14.0):
		return
	var plan: Dictionary = Cfg.PLANS[kind]
	if state.placed_count < int(plan.unlock):
		ev_toast.rpc_id(s, "Noch gesperrt – freigeschaltet bei %s Ziegeln." % Ui.fmt(int(plan.unlock)))
		return
	var keys: Array = BeltSim.line(a, b) if plan.get("line", false) else [a]
	if keys.size() > 40:
		keys = keys.slice(0, 40)
	if plan.get("line", false):
		d = BeltSim.line_dir(a, b, d)
	var added := {}
	var reason := ""
	for k in keys:
		var why := BeltSim.check_tile(state, k, kind, d)
		if why != "":
			reason = why
			continue
		if state.coins < _belt_cost(kind):
			reason = "Nicht genug Münzen."
			break
		state.coins -= _belt_cost(kind)
		BeltSim.add_tile(state, k, kind, d)
		added[k] = state.belts[k]
	if added.is_empty():
		ev_toast.rpc_id(s, reason if reason != "" else "Hier geht das nicht.")
		return
	state.plans_bought[kind] = int(state.plans_bought.get(kind, 0)) + added.size()
	ev_belts_add.rpc(added, state.coins, state.plans_bought)
	if not added.is_empty():
		ev_sfx.rpc("belt", BeltSim.tile_center(state, int(added.keys()[0])))
	ev_sfx.rpc("buy", BeltSim.tile_center(state, a))
	ev_feed.rpc("%s hat %s ×%d gebaut (-%s)" % [pname, plan.name, added.size(), Ui.fmt(added.size() * _belt_cost(kind))])
	if reason != "" and added.size() < keys.size():
		ev_toast.rpc_id(s, "%d Felder übersprungen: %s" % [keys.size() - added.size(), reason])

@rpc("authority", "call_local", "reliable")
func ev_belts_add(added: Dictionary, coins: int, bought: Dictionary) -> void:
	if not synced:
		return
	if not is_server():
		for k in added:
			state.belts[int(k)] = added[k]
			if added[k].t != "rollsteig":
				state.belt_items[int(k)] = []
		state.rebuild_caches()
		state.coins = coins
		state.plans_bought = bought
	for k in added:
		belts.add_tile(int(k))
	coins_changed.emit(state.coins)
	pyramid_changed.emit()

@rpc("any_peer", "call_local", "reliable")
func req_belt_remove(k: int) -> void:
	if not is_server() or not state.belts.has(k):
		return
	var s := _sender()
	var pname := name_of(s)
	var pos := BeltSim.tile_center(state, k)
	if pname == "" or not _near(s, pos, 10.0):
		return
	var t: Dictionary = state.belts[k]
	var cost := _belt_cost(str(t.t))
	var refund := cost if state.play_time - float(t.get("t0", 0.0)) <= Cfg.SELL_FULL_REFUND_S else cost / 2
	var mats := BeltSim.remove_tile(state, k)
	state.coins += refund
	ev_belt_remove.rpc(k, state.coins)
	for m in mats:
		var lid := state.new_id()
		var ld := {"mat": m, "pos": pos + Vector3(randf_range(-0.6, 0.6), 0.8, randf_range(-0.6, 0.6)), "rot": Vector3.ZERO}
		state.loose[lid] = ld
		ev_loose_add.rpc(lid, ld)

@rpc("authority", "call_local", "reliable")
func ev_belt_remove(k: int, coins: int) -> void:
	if not synced:
		return
	if not is_server():
		BeltSim.remove_tile(state, k)
		state.coins = coins
	belts.remove_tile(k)
	coins_changed.emit(state.coins)
	pyramid_changed.emit()

@rpc("authority", "call_local", "reliable")
func ev_belt(k: int, t: Dictionary) -> void:
	if not synced:
		return
	if not is_server():
		state.belts[k] = t
	belts.refresh_tile(k)

@rpc("authority", "call_remote", "unreliable_ordered")
func ev_belt_items(ks: PackedInt32Array, ps: PackedFloat32Array, ms: PackedByteArray) -> void:
	if state:
		BeltSim.unpack_items(state, [ks, ps, ms])

@rpc("any_peer", "call_local", "reliable")
func req_belt_put(k: int) -> void:
	if not is_server() or not state.belts.has(k):
		return
	var s := _sender()
	var pname := name_of(s)
	var p := state.ensure_player(pname)
	if pname == "" or (p.stack as Array).is_empty() or not _near(s, BeltSim.tile_center(state, k), Cfg.INTERACT_REACH + 2.0):
		return
	if BeltSim.put(state, k, int((p.stack as Array)[-1])):
		(p.stack as Array).pop_back()
		_send_inv(pname)

@rpc("any_peer", "call_local", "reliable")
func req_belt_take(k: int) -> void:
	if not is_server() or not state.belts.has(k):
		return
	var s := _sender()
	var pname := name_of(s)
	var p := state.ensure_player(pname)
	if pname == "" or not _near(s, BeltSim.tile_center(state, k), Cfg.INTERACT_REACH + 2.0):
		return
	if BeltSim.peek(state, k) == Cfg.MAT_GOLDCHIP:
		# Goldsplitter wandern zu den Goldplättchen in den Händen (0.9.47)
		if int(p.gold) >= Cfg.GOLD_CARRY_CAP:
			ev_toast.rpc_id(s, "Mehr Gold passt nicht in deine Hände (%d / %d)." % [int(p.gold), Cfg.GOLD_CARRY_CAP])
			return
		BeltSim.take(state, k)
		p.gold = int(p.gold) + 1
		_send_inv(pname)
		return
	if (p.stack as Array).size() >= state.stack_cap(pname):
		return
	if BeltSim.peek(state, k) == Cfg.MAT_CLAY:
		# Tonklumpen wandern in die Lehmschale, nicht in den Ziegelstapel
		if int(p.bowl) + Cfg.CLAY_LUMP_G > int(state.bowl_level(pname)[0]):
			ev_toast.rpc_id(s, "Tonklumpen passen nur in die Lehmschale – sie ist zu voll.")
			return
		BeltSim.take(state, k)
		p.bowl = int(p.bowl) + Cfg.CLAY_LUMP_G
		_send_inv(pname)
		return
	var m := BeltSim.take(state, k)
	if m > 0:
		(p.stack as Array).append(m)
		_send_inv(pname)

@rpc("any_peer", "call_local", "reliable")
func req_sorter_rule(k: int, mat: int) -> void:
	if not is_server() or not state.belts.has(k) or state.belts[k].t != "sortierer":
		return
	var s := _sender()
	if name_of(s) == "" or not _near(s, BeltSim.tile_center(state, k), Cfg.INTERACT_REACH + 2.0):
		return
	var rule: Dictionary = state.belts[k].rule
	var key := str(Cfg.kind(mat))   # alle geschnitzten teilen eine Regel
	rule[key] = (int(rule.get(key, 0)) + 1) % 3
	ev_belt.rpc(k, state.belts[k])

# ============================================================== Antrieb
var _power_t := 0.0
var _power_hash := 0

@rpc("any_peer", "call_local", "reliable")
func req_shaft_line(kind: String, a: int, b: int, d: int) -> void:
	if not is_server() or not kind in Cfg.SHAFT_KINDS or d < 0 or d > 3:
		return
	var s := _sender()
	var pname := name_of(s)
	if pname == "" or not _near(s, BeltSim.tile_center(state, a), 14.0):
		return
	var plan: Dictionary = Cfg.PLANS[kind]
	if state.placed_count < int(plan.unlock):
		ev_toast.rpc_id(s, "Noch gesperrt – freigeschaltet bei %s Ziegeln." % Ui.fmt(int(plan.unlock)))
		return
	var keys: Array = BeltSim.line(a, b) if plan.get("line", false) else [a]
	if keys.size() > 40:
		keys = keys.slice(0, 40)
	if plan.get("line", false):
		d = BeltSim.line_dir(a, b, d)
	var added := {}
	var reason := ""
	for k in keys:
		var why := PowerSim.check_tile(state, k, kind, d)
		if why != "":
			reason = why
			continue
		if state.coins < int(plan.cost):
			reason = "Nicht genug Münzen."
			break
		state.coins -= int(plan.cost)
		PowerSim.add_piece(state, k, kind, d)
		added[k] = state.shafts[k]
	if added.is_empty():
		ev_toast.rpc_id(s, reason if reason != "" else "Hier geht das nicht.")
		return
	state.plans_bought[kind] = int(state.plans_bought.get(kind, 0)) + added.size()
	ev_shafts_add.rpc(added, state.coins, state.plans_bought)
	if not added.is_empty():
		ev_sfx.rpc("gear", BeltSim.tile_center(state, int(added.keys()[0])))
	ev_sfx.rpc("buy", BeltSim.tile_center(state, a))
	ev_feed.rpc("%s hat %s ×%d gebaut (-%s)" % [pname, plan.name, added.size(), Ui.fmt(added.size() * int(plan.cost))])
	_power_t = 1.0

@rpc("authority", "call_local", "reliable")
func ev_shafts_add(added: Dictionary, coins: int, bought: Dictionary) -> void:
	if not synced:
		return
	if not is_server():
		for k in added:
			state.shafts[int(k)] = added[k]
		state.rebuild_caches()
		state.coins = coins
		state.plans_bought = bought
	for k in added:
		power_view.add_piece(int(k))
	coins_changed.emit(state.coins)
	pyramid_changed.emit()

@rpc("any_peer", "call_local", "reliable")
func req_shaft_remove(k: int) -> void:
	if not is_server() or not state.shafts.has(k):
		return
	var s := _sender()
	if name_of(s) == "" or not _near(s, BeltSim.tile_center(state, k), 10.0):
		return
	var t: Dictionary = state.shafts[k]
	var cost := int(Cfg.PLANS[t.t].cost)
	state.coins += cost if state.play_time - float(t.get("t0", 0.0)) <= Cfg.SELL_FULL_REFUND_S else cost / 2
	PowerSim.remove_piece(state, k)
	ev_shaft_remove.rpc(k, state.coins)
	_power_t = 1.0

@rpc("authority", "call_local", "reliable")
func ev_shaft_remove(k: int, coins: int) -> void:
	if not synced:
		return
	if not is_server():
		PowerSim.remove_piece(state, k)
		state.coins = coins
	power_view.remove_piece(k)
	coins_changed.emit(state.coins)
	pyramid_changed.emit()

@rpc("authority", "call_local", "reliable")
func ev_shaft(k: int, t: Dictionary) -> void:
	if not synced:
		return
	if not is_server():
		state.shafts[k] = t
	power_view.add_piece(k)
	inventory_changed.emit()

## Drehzahlräder: Übersetzung wählen [V „mit [F] verschiebst du die Übersetzung“].
@rpc("any_peer", "call_local", "reliable")
func req_gear_ratio(k: int, ratio: float) -> void:
	if not is_server() or not state.shafts.has(k) or state.shafts[k].t != "tempo":
		return
	var s := _sender()
	if name_of(s) == "" or not _near(s, BeltSim.tile_center(state, k), 10.0):
		return
	var t: Dictionary = state.shafts[k]
	if is_nan(ratio) or ratio <= 0.0:
		return
	t.r = PowerSim.gear_clamp(int(t.get("st", 0)), ratio)
	ev_shaft.rpc(k, t)
	ev_sfx.rpc("gear", BeltSim.tile_center(state, k))
	_power_t = 1.0

@rpc("any_peer", "call_local", "reliable")
func req_gear_upgrade(k: int) -> void:
	if not is_server() or not state.shafts.has(k) or state.shafts[k].t != "tempo":
		return
	var s := _sender()
	var t: Dictionary = state.shafts[k]
	var st := int(t.get("st", 0))
	if name_of(s) == "" or st >= Cfg.GEAR_UPGRADE_COST.size() or not _near(s, BeltSim.tile_center(state, k), 10.0):
		return
	var cost: int = Cfg.GEAR_UPGRADE_COST[st]
	if state.coins < cost:
		ev_toast.rpc_id(s, "Nicht genug Münzen in der Teamkasse.")
		return
	state.coins -= cost
	t.st = st + 1
	ev_shaft.rpc(k, t)
	ev_coins.rpc(state.coins)
	ev_feed.rpc("%s verbesserte Drehzahlräder auf Stufe %d (-%s)" % [name_of(s), st + 2, Ui.fmt(cost)])

## Kurbeln / im Tretrad laufen: gedrückt halten schickt laufend Impulse [V „GEDRÜCKT HALTEN Kurbeln“].
@rpc("any_peer", "call_local", "unreliable")
func req_crank(oid: int) -> void:
	if not is_server() or not state.objects.has(oid):
		return
	var s := _sender()
	var pname := name_of(s)
	var o: Dictionary = state.objects[oid]
	if pname == "" or not o.type in ["handkurbel", "tretrad", "tonschoepfer", "schlammrad"] or not _near(s, o.pos, Cfg.INTERACT_REACH + 2.0):
		return
	var was_on := float(o.get("crank_until", 0.0)) > state.play_time
	if o.type in PowerSim.DIGGERS:
		# [V „treibt es an wie ein Shabti“ / „Lauf selbst drin“]: ein Druck auf E treibt es eine Weile an
		o.crank_until = state.play_time + Cfg.TONSCHOEPFER_DRIVE_S
		_send_obj(oid)   # Gäste brauchen crank_until für den Tooltip
		if o.type == "schlammrad":
			ev_toast.rpc_id(s, "Du läufst im Schlammrad (%d s) – zwei Shabti als Läufer machen das dauerhaft." % int(Cfg.TONSCHOEPFER_DRIVE_S))
		else:
			ev_toast.rpc_id(s, "Du treibst den Lehmbagger an (%d s) – Shabti in der Mannschaft machen das dauerhaft." % int(Cfg.TONSCHOEPFER_DRIVE_S))
		ev_sfx.rpc("crank", o.pos)
		return
	o.crank_until = state.play_time + Cfg.CRANK_HOLD
	if o.type == "tretrad":
		o.run_rpm = PowerSim.tretrad_rpm(int(state.ensure_player(pname).speed))
	if not was_on:
		_power_t = 1.0
	if state.play_time - float(o.get("snd_t", -10.0)) >= 0.35:
		o.snd_t = state.play_time
		ev_sfx.rpc("crank", o.pos)

@rpc("authority", "call_remote", "reliable")
func ev_power(pw: Dictionary) -> void:
	if state:
		state.power = pw

func _tick_power(delta: float) -> void:
	_power_t += delta
	if _power_t >= 0.2:
		_power_t = 0.0
		var pw := PowerSim.solve(state)
		var h := hash(str(pw))
		if h != _power_hash:
			_power_hash = h
			ev_power.rpc(pw)
	for oid in PowerSim.tick(state, delta) + MachineSim.tick(state, delta) + GoldSim.tick(state, delta):
		if state.objects.has(oid):
			_send_obj(oid)
	_tick_herd(delta)
	if state.trader_dirty:
		state.trader_dirty = false
		_trader_check()
	match state.trader_tick(delta, _gold_rng):
		"arrive":
			ev_trader.rpc(state.trader)
			ev_feed.rpc("Ein Händler legt am Nil-Kai an – 4 Min. zum Handeln!")
			ev_sfx.rpc("buy", state.objects[state.kai_id()].pos)
		"leave":
			ev_trader.rpc(state.trader)
			ev_feed.rpc("Das Händlerboot hat abgelegt. Nächster Händler in ca. 2 Minuten.")

# ============================================================== Shabti
func _spawn_shabti(sid: int) -> void:
	var v := ShabtiView.new()
	shabti_root.add_child(v)
	v.setup(sid, state.shabti[sid])
	shabti_views[sid] = v

@rpc("any_peer", "call_local", "reliable")
func req_shabti_buy(idx: int) -> void:
	if not is_server():
		return
	var s := _sender()
	var pname := name_of(s)
	var market := -1
	for oid in state.objects:
		if state.objects[oid].type == "schabti_markt":
			market = oid
	if pname == "" or market < 0 or not _near(s, state.objects[market].pos, 6.0) or idx < 0 or idx >= state.offers.size():
		return
	if state.placed_count < Cfg.SHABTI_MARKET_UNLOCK:
		ev_toast.rpc_id(s, "Der Shabti-Markt öffnet bei %s Ziegeln." % Ui.fmt(Cfg.SHABTI_MARKET_UNLOCK))
		return
	if ShabtiSim.is_sold(state.offers[idx]):
		ev_toast.rpc_id(s, "Dieser Platz ist schon verkauft – neue Gesichter kommen mit dem Gong oder bei der Erneuerung.")
		return
	var price := int(state.offers[idx].price)
	if state.coins < price:
		ev_toast.rpc_id(s, "Nicht genug Münzen – %s fehlen noch." % Ui.fmt(price - state.coins))
		return
	state.coins -= price
	state.stat_add(pname, "hired", 1)
	var mpos: Vector3 = state.objects[market].pos
	var sid := ShabtiSim.buy(state, idx, mpos + Vector3(randf_range(-2, 2), 0, -3.5), pname)
	# gleich in die Arme [V v2 0:10:27]
	var sh: Dictionary = state.shabti[sid]
	sh.carried_by = pname
	sh.status = "Wird von %s getragen" % pname
	(state.ensure_player(pname).carried as Array).append(sid)
	ev_shabti_add.rpc(sid, sh, state.coins, state.offers)
	_send_offers()
	_send_inv(pname)
	ev_sfx.rpc("buy", mpos)
	ev_feed.rpc("%s kaufte %s-Shabti %s (-%s)" % [pname, Cfg.SHABTI_TIERS[int(sh.tier)], sh.name, Ui.fmt(price)])
	ev_toast.rpc_id(s, "%s ist in deinen Armen – Linksklick auf einen Arbeitsplatz setzt ihn ein, Q stellt ihn ab." % sh.name)

## Markt-Gong: sofort neue Gesichter, jedes Läuten teurer [V vT 0:17:49; ersetzt „Neu würfeln“ seit 0.9.35]
@rpc("any_peer", "call_local", "reliable")
func req_shabti_gong() -> void:
	if not is_server():
		return
	var s := _sender()
	var pname := name_of(s)
	var market := -1
	for oid in state.objects:
		if state.objects[oid].type == "schabti_markt":
			market = oid
	if pname == "" or market < 0 or not _near(s, state.objects[market].pos, 6.0):
		return
	if state.placed_count < Cfg.SHABTI_MARKET_UNLOCK:
		ev_toast.rpc_id(s, "Der Shabti-Markt öffnet bei %s Ziegeln." % Ui.fmt(Cfg.SHABTI_MARKET_UNLOCK))
		return
	var cost := ShabtiSim.gong_cost(state)
	if state.coins < cost:
		ev_toast.rpc_id(s, "Nicht genug Münzen – der Gong kostet %s." % Ui.fmt(cost))
		return
	state.coins -= cost
	ShabtiSim.ring_gong(state)
	ev_coins.rpc(state.coins)
	_send_offers()
	ev_sfx.rpc("gong", state.objects[market].pos)
	ev_feed.rpc("%s schlägt den Gong – neue Gesichter auf dem Shabti-Markt (%s)" % [pname, ("-" + Ui.fmt(cost)) if cost > 0 else "gratis"])

## Shabti umbenennen [V v2 0:10:36 Profil]
@rpc("any_peer", "call_local", "reliable")
func req_shabti_rename(sid: int, new_name: String) -> void:
	if not is_server() or not state.shabti.has(sid):
		return
	var nm := ShabtiSim.clean_name(new_name)
	if name_of(_sender()) == "" or nm == "":
		return
	state.shabti[sid].name = ShabtiSim.dedupe(state, nm, sid)   # 0.9.76: kein Name doppelt
	ev_shabti.rpc(sid, state.shabti[sid])

func _send_offers() -> void:
	ev_offers.rpc(state.offers, state.offer_t, state.gong_n, state.shabti_bought)

@rpc("authority", "call_local", "reliable")
func ev_shabti_add(sid: int, sh: Dictionary, coins: int, offers: Array) -> void:
	if not synced:
		return
	if not is_server():
		state.shabti[sid] = sh
		state.coins = coins
		state.offers = offers
	_spawn_shabti(sid)
	coins_changed.emit(state.coins)
	inventory_changed.emit()

@rpc("authority", "call_local", "reliable")
func ev_shabti(sid: int, sh: Dictionary) -> void:
	if not synced:
		return
	if not is_server():
		state.shabti[sid] = sh
	if shabti_views.has(sid) and int(shabti_views[sid].data.get("tier", -1)) != int(sh.tier):
		shabti_views[sid].queue_free()   # Shabti-Tausch: neues Material → Figur neu bauen
		_spawn_shabti(sid)
	elif shabti_views.has(sid):
		shabti_views[sid].apply(sh)
	inventory_changed.emit()

@rpc("authority", "call_remote", "unreliable_ordered")
func ev_shabti_poses(ids: PackedInt32Array, pos: PackedVector3Array) -> void:
	for i in ids.size():
		if shabti_views.has(ids[i]):
			shabti_views[ids[i]].set_meta("target_pos", pos[i])
		if state and state.shabti.has(ids[i]):
			state.shabti[ids[i]].pos = pos[i]

@rpc("authority", "call_local", "reliable")
func ev_offers(offers: Array, t: float, gong_n: int, bought: int) -> void:
	if state:
		state.offers = offers
		state.offer_t = t
		state.gong_n = gong_n
		state.shabti_bought = bought
	inventory_changed.emit()

@rpc("any_peer", "call_local", "reliable")
func req_shabti_pick(sid: int) -> void:
	if not is_server() or not state.shabti.has(sid):
		return
	var s := _sender()
	var pname := name_of(s)
	var sh: Dictionary = state.shabti[sid]
	if pname == "" or str(sh.carried_by) != "" or not _near(s, sh.pos, Cfg.INTERACT_REACH + 1.0):
		return
	sh.carried_by = pname
	sh.job = -1
	sh.status = "Wird von %s getragen" % pname
	(state.ensure_player(pname).carried as Array).append(sid)
	ev_shabti.rpc(sid, sh)
	_send_inv(pname)

@rpc("any_peer", "call_local", "reliable")
func req_shabti_assign(oid: int) -> void:
	if not is_server() or not state.objects.has(oid):
		return
	var s := _sender()
	var pname := name_of(s)
	var o: Dictionary = state.objects[oid]
	var p := state.ensure_player(pname)
	if pname == "" or (p.carried as Array).is_empty() or not _near(s, o.pos, Cfg.INTERACT_REACH + 1.0):
		return
	var slots := MachineSim.slots(o)
	if slots == 0:
		return
	if ShabtiSim.job_count(state, oid) >= slots:
		ev_toast.rpc_id(s, "Hier ist kein Platz mehr frei (%d/%d)." % [slots, slots])
		return
	if ShabtiSim.too_high(state.shabti[int((p.carried as Array)[0])], o):
		ev_toast.rpc_id(s, "%s ist ein Schwindelkopf und arbeitet nicht über Schicht %d." % [state.shabti[int((p.carried as Array)[0])].name, Cfg.TRAIT_HEIGHT_LAYERS])
		return
	if ShabtiSim.gun_shy(state.shabti[int((p.carried as Array)[0])], o):
		ev_toast.rpc_id(s, "%s ist schreckhaft und geht nicht an Wurfmaschinen." % state.shabti[int((p.carried as Array)[0])].name)
		return
	var sid: int = (p.carried as Array).pop_front()
	var sh: Dictionary = state.shabti[sid]
	sh.carried_by = ""
	sh.job = oid
	sh.pos = (o.pos as Vector3) + Vector3(randf_range(-1.5, 1.5), 0, 1.8)
	sh.pos.y = ShabtiSim.surface_height(state, sh.pos) if (o.pos as Vector3).y > 0.5 else 0.0
	sh.status = "An der Arbeit"
	sh.tgt = -1
	ev_shabti.rpc(sid, sh)
	_send_inv(pname)
	ev_feed.rpc("%s arbeitet jetzt: %s" % [sh.name, Cfg.PLANS[o.type].name if Cfg.PLANS.has(o.type) else o.type])

@rpc("any_peer", "call_local", "reliable")
func req_shabti_drop(pos: Vector3) -> void:
	if not is_server():
		return
	var s := _sender()
	var pname := name_of(s)
	var p := state.ensure_player(pname)
	if pname == "" or (p.carried as Array).is_empty() or not _near(s, pos, 6.0):
		return
	var sid: int = (p.carried as Array).pop_front()
	var sh: Dictionary = state.shabti[sid]
	sh.carried_by = ""
	sh.job = -1
	sh.pos = pos
	sh.status = "Ohne Aufgabe – stell einen Arbeitsposten oder ein Gebäude mit Mannschaft auf"
	ev_shabti.rpc(sid, sh)
	_send_inv(pname)

@rpc("any_peer", "call_local", "reliable")
func req_shabti_cycle() -> void:
	if not is_server():
		return
	var pname := name_of(_sender())
	var c: Array = state.ensure_player(pname).get("carried", [])
	if c.size() > 1:
		c.push_back(c.pop_front())
		_send_inv(pname)

@rpc("any_peer", "call_local", "reliable")
func req_post_mode(oid: int) -> void:
	if not is_server() or not state.objects.has(oid):
		return
	var s := _sender()
	var o: Dictionary = state.objects[oid]
	if name_of(s) == "" or o.type != "arbeitsposten" or not _near(s, o.pos):
		return
	var modes := ["schleppen", "schlammen", "bauen"]
	o.mode = modes[(modes.find(str(o.mode)) + 1) % modes.size()]
	for sid in state.shabti:
		if int(state.shabti[sid].job) == oid:
			state.shabti[sid].tgt = -1
	_send_obj(oid)

## Regler „Arbeitsbereich“ [V]: 4 m bis zum gekauften Radius.
@rpc("any_peer", "call_local", "reliable")
func req_post_area(oid: int, r: float) -> void:
	if not is_server() or not state.objects.has(oid):
		return
	var s := _sender()
	var o: Dictionary = state.objects[oid]
	if name_of(s) == "" or o.type != "arbeitsposten" or not _near(s, o.pos, 12.0) or is_nan(r):
		return
	o.area = clampf(roundf(r), Cfg.POST_AREA_MIN, float(MachineSim.level_value_of("arbeitsposten", o, "radius")))
	for sid in state.shabti:
		if int(state.shabti[sid].job) == oid:
			state.shabti[sid].tgt = -1
	_send_obj(oid)

func _tick_shabti(delta: float) -> void:
	_shabti_t += delta
	if _shabti_t < ShabtiSim.TICK:
		return
	var dt := _shabti_t
	_shabti_t = 0.0
	var offers_before := str(state.offers)
	var sent := {}
	for e in ShabtiSim.tick(state, dt):
		match e[0]:
			"shabti":
				if not sent.has("s%d" % e[1]):
					sent["s%d" % e[1]] = true
					ev_shabti.rpc(e[1], state.shabti[e[1]])
			"obj":
				if not sent.has("o%d" % e[1]) and state.objects.has(e[1]):
					sent["o%d" % e[1]] = true
					_send_obj(e[1])
			"placed":
				ev_placed.rpc(e[1], e[2], state.coins, 0)
			"coins":
				ev_coins.rpc(state.coins)
			"feed":
				ev_feed.rpc(e[1])
	if str(state.offers) != offers_before:
		_send_offers()
		ev_feed.rpc("Neue Gesichter auf dem Shabti-Markt.")
	# Positionen 5× pro Sekunde
	_shabti_pose_t += dt
	if _shabti_pose_t >= 0.2:
		_shabti_pose_t = 0.0
		var ids := PackedInt32Array()
		var ps := PackedVector3Array()
		for sid in state.shabti:
			ids.append(sid)
			ps.append(state.shabti[sid].pos)
			if shabti_views.has(sid):
				shabti_views[sid].set_meta("target_pos", state.shabti[sid].pos)
		if ids.size() > 0:
			ev_shabti_poses.rpc(ids, ps)

# ============================================================== Fitnessstudio
var stations := {}   # peer -> oid der Hantelbank/des Laufbands/der Schattenhütte
var station_seats := {}   # peer -> Sitzplatz (Schattenhütte)

## An die Hantelbank legen / aufs Laufband stellen (oid) oder wieder aufstehen (-1).
@rpc("any_peer", "call_local", "reliable")
func req_station(oid: int) -> void:
	if not is_server():
		return
	var s := _sender()
	if name_of(s) == "":
		return
	if oid >= 0:
		if not state.objects.has(oid) or not state.objects[oid].type in ["hantelbank", "laufband", "schattenhuette"] or not _near(s, state.objects[oid].pos, 6.0):
			return
		var hut: bool = state.objects[oid].type == "schattenhuette"
		var used := []
		for peer in stations:
			if peer != s and int(stations[peer]) == oid:
				used.append(int(station_seats.get(peer, 0)))
				if not hut:
					ev_toast.rpc_id(s, "%s trainiert hier gerade." % name_of(peer))
					ev_station.rpc_id(s, s, -1, 0)
					return
		var seat := 0
		while seat in used:
			seat += 1
		if seat >= Cfg.HUT_SEATS:
			ev_toast.rpc_id(s, "Die Hütte ist voll.")
			ev_station.rpc_id(s, s, -1, 0)
			return
		stations[s] = oid
		_pose_grace(s, 1.0)   # Platz nehmen versetzt die Figur
		ev_station.rpc(s, oid, seat)
		return
	_pose_grace(s, 1.0)
	stations.erase(s)
	ev_station.rpc(s, -1, 0)

@rpc("authority", "call_local", "reliable")
func ev_station(peer: int, oid: int, seat: int) -> void:
	if oid >= 0:
		stations[peer] = oid
		station_seats[peer] = seat
	else:
		stations.erase(peer)
		station_seats.erase(peer)
	var p := player_node(peer)
	if p:
		p.set_station(oid, seat)

@rpc("authority", "call_local", "unreliable")
func ev_train_rep(peer: int, oid: int) -> void:
	if views.has(oid):
		views[oid].rep()
	var p := player_node(peer)
	if p and p.avatar:
		p.avatar.rep()

## Ein Treffer im Kombo-Minispiel. combo = aktuelle Kombo (1..10).
@rpc("any_peer", "call_local", "reliable")
func req_train_hit(oid: int, combo: int) -> void:
	if not is_server() or not state.objects.has(oid):
		return
	var s := _sender()
	var pname := name_of(s)
	var o: Dictionary = state.objects[oid]
	if pname == "" or not o.type in ["hantelbank", "laufband"] or not _near(s, o.pos):
		return
	if state.play_time - float(_last_train.get(s, -10.0)) < TRAIN_HIT_MIN_INTERVAL:
		return
	_last_train[s] = state.play_time
	var stat := "strength" if o.type == "hantelbank" else "speed"
	var amount := MachineSim.train_xp(state, o, combo)
	var up := state.add_xp(pname, stat, amount)
	ev_train_rep.rpc(s, oid)
	_tut(pname, WorldState.TUT_TRAIN)
	_send_inv(pname)
	ev_xp.rpc_id(s, stat, amount, up)
	if up:
		ev_feed.rpc("%s: %s Lv %d" % [pname, "Stärke" if stat == "strength" else "Tempo", int(state.ensure_player(pname)[stat])])

@rpc("authority", "call_local", "reliable")
func ev_xp(stat: String, amount: int, up: bool) -> void:
	xp_gained.emit(stat, amount, up)

# ============================================================== Ziegelbasar
@rpc("any_peer", "call_local", "reliable")
func req_buy_upgrade(kind: String, id: String) -> void:
	if not is_server():
		return
	var s := _sender()
	var pname := name_of(s)
	if pname == "":
		return
	var table: Dictionary = Cfg.TEAM_UPGRADES if kind == "team" else Cfg.PERSONAL_UPGRADES
	if not table.has(id):
		return
	var u: Dictionary = table[id]
	var lvl := state.team_lvl(id) if kind == "team" else state.pers_lvl(pname, id)
	if lvl >= int(u.max):
		return
	if state.placed_count < Cfg.upgrade_unlock(u, lvl):
		ev_toast.rpc_id(s, "Noch gesperrt – freigeschaltet bei %s Ziegeln." % Ui.fmt(Cfg.upgrade_unlock(u, lvl)))
		return
	var cost := int(u.costs[lvl])
	if state.coins < cost:
		ev_toast.rpc_id(s, "Nicht genug Münzen – %s fehlen noch." % Ui.fmt(cost - state.coins))
		return
	state.coins -= cost
	state.stat_add(pname, "bazaar", cost)
	if kind == "team":
		state.team[id] = lvl + 1
		ev_team.rpc(state.team, state.coins)
	else:
		state.ensure_player(pname).upgrades[id] = lvl + 1
		ev_coins.rpc(state.coins)
		_send_inv(pname)
	ev_sfx.rpc("buy", player_node(s).global_position if player_node(s) else Vector3.ZERO)
	ev_feed.rpc("%s kaufte %s %s (-%s)" % [pname, u.name, Cfg.ROMAN[lvl + 1], Ui.fmt(cost)])

@rpc("authority", "call_local", "reliable")
func ev_team(team: Dictionary, coins: int) -> void:
	if state:
		state.team = team
		state.coins = coins
	coins_changed.emit(coins)
	inventory_changed.emit()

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
	_apply_looks()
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
func ev_feed(text: String) -> void:
	feed.emit(text)

@rpc("authority", "call_local", "reliable")
func ev_toast(text: String) -> void:
	notify.emit(text)
	Sfx.play("error")

@rpc("authority", "call_local", "unreliable")
func ev_sfx(sfx: String, pos: Vector3) -> void:
	Sfx.play_at(sfx, pos, self)

# ============================================================== Konsole (0.9.9)
## Wunsch von Nick, im Original nicht vorhanden: Hilfsbefehle, falls etwas verbuggt ist.
## Nur der Host schaltet sie an oder aus (Einstellungen → Spiel); dann dürfen alle Spieler sie benutzen.
## Jeder Eingriff erscheint für alle im Ereignisfeld. Befehle: ConsoleCmd.COMMANDS, docs/KONSOLE.md.
signal console_changed(on: bool)
signal console_reply(text: String, ok: bool)
var console_on := false

## Nur Host: Konsole für dieses Spiel an- oder ausschalten.
func set_console(on: bool) -> void:
	if not is_server():
		return
	ev_console_state.rpc(on)
	ev_feed.rpc("Der Host hat die Konsole %s." % ("eingeschaltet" if on else "ausgeschaltet"))

@rpc("authority", "call_local", "reliable")
func ev_console_state(on: bool) -> void:
	console_on = on
	console_changed.emit(on)

@rpc("any_peer", "call_local", "reliable")
func req_console(line: String) -> void:
	if not is_server():
		return
	var s := _sender()
	var pname := name_of(s)
	if pname == "":
		return
	if not console_on and s != 1:   # 0.9.11: der Host darf immer, der Schalter gilt für Gäste
		ev_console_reply.rpc_id(s, "Die Konsole ist für Gäste aus. Nur der Host kann sie freigeben (Einstellungen → Spiel).", false)
		return
	var line2 := line.strip_edges().substr(0, 100)
	var r := ConsoleCmd.run(state, line2)
	match str(r.get("sync", "")):
		"coins":
			ev_coins.rpc(state.coins)
		"trader":
			ev_trader_reward.rpc(str(r.id), state.trader_perks())
			ev_trader.rpc(state.trader)
			_send_provisions()
	match str(r.get("action", "")):
		"free":
			if stations.has(s):
				ev_station.rpc(s, -1, 0)
			_pose_grace(s, 1.5)
			ev_teleport.rpc_id(s, Cfg.CONSOLE_FREE_POS)
			r.text = "Zurück ins Lager gesetzt."
		"save":
			r.ok = save_now()
			r.text = "Gespeichert." if r.ok else "Speichern hat nicht geklappt."
		"trader_call":
			if bool(state.trader.here):
				r.ok = false
				r.text = "Der Händler ist schon am Nil-Kai."
			else:
				state.trader.t = 0.05   # kommt beim nächsten Takt an
				r.text = "Der Händler ist unterwegs zum Nil-Kai."
		"reload":
			r.merge(_console_reload(bool(r.backup)), true)
	if r.ok and ConsoleCmd.is_visible_to_all(str(r.cmd)):
		ev_feed.rpc("Konsole (%s): %s" % [pname, line2])
	ev_console_reply.rpc_id(s, str(r.text), bool(r.ok))

@rpc("authority", "call_local", "reliable")
func ev_console_reply(text: String, ok: bool) -> void:
	console_reply.emit(text, ok)
	if not ok:
		Sfx.play("error")

## Server schickt einen Spieler an einen Ort (Konsole „befreien“).
@rpc("authority", "call_local", "reliable")
func ev_teleport(pos: Vector3) -> void:
	if local_player:
		local_player.global_position = pos
		local_player.velocity = Vector3.ZERO

## Server: letzten gespeicherten Stand (oder die Sicherung davor) laden und an alle verteilen.
func _console_reload(backup: bool) -> Dictionary:
	var path := SaveSystem.path_for(state.world_name) + (".bak" if backup else "")
	var d := SaveSystem._read(path)
	if d.is_empty():
		return {"ok": false, "text": "Keine %s gefunden." % ("Sicherungskopie" if backup else "gespeicherte Welt")}
	var ws := WorldState.from_dict(d)
	ws.golden_chance = state.golden_chance   # nicht gespeichert; Tests setzen sie
	# Laufende Dinge, die an Objekt-IDs hängen, beenden: Stationen, Takte, Spuren
	for peer in stations.keys():
		ev_station.rpc(peer, -1, 0)
	stations.clear()
	station_seats.clear()
	_last_polish.clear()
	_carve_start.clear()
	_sieve_busy.clear()
	_lift_until.clear()
	_conga_trail.clear()
	_power_hash = 0
	state = ws
	for id in roster:
		state.ensure_player(str(roster[id].name))
	_apply_full_state()
	_ensure_ship()
	for id in roster:
		if id != multiplayer.get_unique_id():
			ev_snapshot.rpc_id(id, state.to_client_dict(), roster)
	var when := Time.get_datetime_string_from_unix_time(FileAccess.get_modified_time(path) + int(Time.get_time_zone_from_system().bias) * 60, true)
	return {"ok": true, "text": "%s geladen (gespeichert %s)." % ["Sicherungskopie" if backup else "Letzter Spielstand", when]}

# ============================================================== Nil-Kai und Nilhändler
signal trader_changed

@rpc("authority", "call_local", "reliable")
func ev_trader(tr: Dictionary) -> void:
	if state:
		state.trader = WorldState.trader_from(tr)
	trader_changed.emit()

@rpc("authority", "call_local", "reliable")
func ev_trader_reward(id: String, perks: Dictionary) -> void:
	if state:
		state.set_trader_perks(perks)
	notify.emit(("%s gekauft!" % Cfg.TRADER_CARDS[id].name).to_upper())
	trader_changed.emit()
	inventory_changed.emit()

## Karte annehmen (accept) oder verwerfen. Beim Annehmen werden die Münzen fällig; die Waren kommen danach zum Kai.
@rpc("any_peer", "call_local", "reliable")
func req_trade(idx: int, accept: bool) -> void:
	if not is_server() or not bool(state.trader.here) or idx < 0 or idx >= (state.trader.offers as Array).size():
		return
	var s := _sender()
	var pname := name_of(s)
	if pname == "":
		return
	if not accept:
		if idx == int(state.trader.active):
			ev_toast.rpc_id(s, "Die angenommene Karte läuft schon – bring die Waren zum Kai.")
			return
		(state.trader.offers as Array).remove_at(idx)
		if int(state.trader.active) > idx:
			state.trader.active = int(state.trader.active) - 1
		ev_trader.rpc(state.trader)
		return
	if int(state.trader.active) >= 0:
		ev_toast.rpc_id(s, "Erst die angenommene Karte erfüllen – nur eine auf einmal.")
		return
	if state.kai_id() < 0:
		ev_toast.rpc_id(s, "Erst den Kai absetzen.")   # sonst fände die Belohnung keinen Kai (Münzen weg)
		return
	var offer: Dictionary = state.trader.offers[idx]
	if state.coins < int(offer.coins):
		ev_toast.rpc_id(s, "Nicht genug Münzen – %s fehlen noch." % Ui.fmt(int(offer.coins) - state.coins))
		return
	state.coins -= int(offer.coins)
	state.trader.active = idx
	state.trader.got = {}
	state.trader.t = maxf(float(state.trader.t), Cfg.TRADER_ORDER_STAY)   # das Boot wartet auf die Lieferung
	ev_coins.rpc(state.coins)
	ev_feed.rpc("%s nahm „%s“ an (-%s)" % [pname, Cfg.TRADER_CARDS[offer.id].name, Ui.fmt(int(offer.coins))])
	_trader_check()

## Von Hand liefern: Linksklick am Kai mit passenden Ziegeln, Gold oder Ton in der Schale.
@rpc("any_peer", "call_local", "reliable")
func req_kai_deliver(oid: int) -> void:
	if not is_server() or not state.objects.has(oid) or state.objects[oid].type != "nilkai":
		return
	var s := _sender()
	var pname := name_of(s)
	if pname == "" or not _near(s, state.objects[oid].pos, 7.0):
		return
	if int(state.trader.active) < 0:
		ev_toast.rpc_id(s, "Erst eine Karte beim Händler annehmen (E).")
		return
	var p := state.ensure_player(pname)
	var n := 0
	var stack: Array = p.stack
	var keep := []
	for m in stack:
		if state.trader_deliver("m%d" % int(m), 1) == 1:
			n += 1
		else:
			keep.append(m)
	p.stack = keep
	var g := state.trader_deliver("gold", int(p.get("gold", 0)))
	p.gold = int(p.get("gold", 0)) - g
	var c := state.trader_deliver("clay", int(p.bowl))
	p.bowl = int(p.bowl) - c
	var sw := state.trader_swap_shabti(pname)   # Shabti-Tausch (0.9.67)
	if sw >= 0:
		ev_shabti.rpc(sw, state.shabti[sw])
		ev_feed.rpc("%s ist jetzt ein Gold-Shabti mit Blattgold" % str(state.shabti[sw].name))
	if n + g + c <= 0 and sw < 0:
		ev_toast.rpc_id(s, "Du hast nichts dabei, was der Händler noch braucht.")
		return
	_send_inv(pname)
	ev_sfx.rpc("pour", state.objects[oid].pos)
	_trader_check()

## Server: Fortschritt senden und bei vollständiger Lieferung die Belohnung vergeben.
func _trader_check() -> void:
	var id := state.trader_complete()
	ev_trader.rpc(state.trader)
	if id != "":
		ev_trader_reward.rpc(id, state.trader_perks())
		ev_feed.rpc("Handel abgeschlossen: %s" % Cfg.TRADER_CARDS[id].name)
	_send_provisions()

## Server: frisch abgestellte Proviant-Kisten an alle schicken.
func _send_provisions() -> void:
	for oid in state.provisions_new:
		if state.objects.has(oid):
			ev_obj_add.rpc(oid, state.objects[oid], state.coins, state.plans_bought)
			ev_sfx.rpc("thud", state.objects[oid].pos)
			ev_feed.rpc("Eine Kiste %s steht am Kai – Linksklick nimmt eine Flasche." % Cfg.BRAUSE.name)
	state.provisions_new.clear()

# ============================================================== Peitsche und Zurufe
var _whip_t := {}   # peer -> letzte Aktion (Server)
signal whipped(peer: int, sids: Array)

func _whip_ok(s: int) -> bool:
	var now := Time.get_ticks_msec() / 1000.0
	if now - float(_whip_t.get(s, -10.0)) < Cfg.WHIP_COOLDOWN:
		return false
	_whip_t[s] = now
	return true

## Linksklick mit der Peitsche: knallen; Shabti vor dem Aufseher arbeiten eine Weile schneller [A].
@rpc("any_peer", "call_local", "reliable")
func req_whip(origin: Vector3, dir: Vector3) -> void:
	if not is_server():
		return
	var s := _sender()
	var p := player_node(s)
	if name_of(s) == "" or p == null or not state.has_whip(name_of(s)) or not _whip_ok(s):
		return
	origin = p.global_position + Vector3(0, 1.6, 0)   # nicht dem Client glauben
	# aus der Sänfte heraus trifft der Knall immer die eigenen Träger [A]
	var lit := state.litter_of(name_of(s))
	var hit := ShabtiSim.whip(state, origin, dir, ShabtiSim.litter_bearers(state, lit) if lit >= 0 else [])
	var replies := []
	var kinds := []
	for sid in hit:
		var k := ShabtiSim.whip_kind(state, state.shabti[sid])
		kinds.append(k)
		replies.append(randi() % 12)
		if k == 2:
			ev_shabti.rpc(sid, state.shabti[sid])
	ev_whip.rpc(s, hit, replies, kinds)

@rpc("authority", "call_local", "reliable")
func ev_whip(peer: int, sids: Array, replies: Array, kinds: Array = []) -> void:
	var p := player_node(peer)
	if p:
		Sfx.play_at("whip", p.global_position + Vector3(0, 1.4, 0), self)
		if p.avatar:
			p.avatar.rep()
	for i in sids.size():
		var sid := int(sids[i])
		if not shabti_views.has(sid) or state == null or not state.shabti.has(sid):
			continue
		var k := int(kinds[i]) if i < kinds.size() else (1 if bool(state.shabti[sid].strike) else 0)
		var pool: Array = [Cfg.WHIP_LINES, Cfg.STRIKE_LINES, Cfg.PROTEST_LINES][k]
		_say(shabti_views[sid], str(pool[int(replies[i]) % pool.size()]), true, 0.25 + i * 0.35)
		if k == 0 and not is_server():
			state.shabti[sid].whip_until = state.play_time + Cfg.WHIP_TIME
	whipped.emit(peer, sids)

## Rechtsklick mit der Peitsche: dem Team etwas zurufen; Shabti in der Nähe antworten.
@rpc("any_peer", "call_local", "reliable")
func req_shout(line: int) -> void:
	if not is_server():
		return
	var s := _sender()
	var p := player_node(s)
	if name_of(s) == "" or p == null or not state.has_whip(name_of(s)) or not _whip_ok(s):
		return
	line = clampi(line, 0, Cfg.SHOUT_LINES.size() - 1)
	var near := []
	var replies := []
	for sid in state.shabti:
		var sh: Dictionary = state.shabti[sid]
		if str(sh.carried_by) == "" and (sh.pos as Vector3).distance_to(p.global_position) < 14.0 and near.size() < 4:
			near.append(sid)
			var pool: Array = Cfg.STRIKE_LINES if bool(sh.strike) else Cfg.CHEER_LINES
			replies.append(randi() % pool.size())
	ev_shout.rpc(s, line, near, replies)

@rpc("authority", "call_local", "reliable")
func ev_shout(peer: int, line: int, sids: Array, replies: Array) -> void:
	var p := player_node(peer)
	if p:
		_say(p, str(Cfg.SHOUT_LINES[clampi(line, 0, Cfg.SHOUT_LINES.size() - 1)]), false, 0.0)
	for i in sids.size():
		var sid := int(sids[i])
		if shabti_views.has(sid) and state and state.shabti.has(sid):
			var pool: Array = Cfg.STRIKE_LINES if bool(state.shabti[sid].strike) else Cfg.CHEER_LINES
			_say(shabti_views[sid], str(pool[int(replies[i]) % pool.size()]), true, 0.6 + i * 0.4)

## Sprechblase plus Brabbel-Stimme (prozedural, ohne Sprachaufnahmen).
func _say(node: Node3D, text: String, shabti: bool, delay: float) -> void:
	if delay > 0.0:
		await get_tree().create_timer(delay).timeout
	if not is_instance_valid(node) or not node.is_inside_tree():
		return
	Fx.bubble(node, text, (node as ShabtiView).bubble_height() if node is ShabtiView else (2.2 if shabti else 2.7))
	Sfx.play_voice(node.global_position + Vector3(0, 1.8, 0), self, text.length(), shabti)

# ============================================================== Server-Tick
func _physics_process(delta: float) -> void:
	if state == null or not synced:
		return
	if not is_server():
		state.play_time += delta
		state.offer_t += delta   # Markt-Countdown läuft beim Gast mit (ev_offers gleicht ab)
		if bool(state.trader.here):   # Abfahrt läuft beim Gast mit (ev_trader gleicht ab)
			state.trader.t = maxf(0.0, float(state.trader.t) - delta)
		_interpolate_loose(delta)
		BeltSim.tick(state, delta, false)
		return
	for oid in BeltSim.tick(state, delta, true):
		if state.objects.has(oid):
			_send_obj(oid)
	_tick_power(delta)
	_belt_sync_t += delta
	if _belt_sync_t >= 0.25 and not state.belts.is_empty():
		_belt_sync_t = 0.0
		var pk := BeltSim.pack_items(state)
		ev_belt_items.rpc(pk[0], pk[1], pk[2])
	for oid in state.tick(delta):
		if state.objects.has(oid):
			_send_obj(oid)
			if state.objects[oid].type == "rack":
				ev_sfx.rpc("ready", state.objects[oid].pos)
	# goldener Ziegel in einer Form [V v5 2:01:35, Text eigen]
	for oid in state.golden_caught:
		if state.objects.has(oid):
			ev_feed.rpc("Glückstreffer! In einer Form ist ein goldener Ziegel getrocknet – auf der Pyramide zählt er 30-fach.")
			ev_sfx.rpc("coin", state.objects[oid].pos)
	state.golden_caught.clear()
	_move_trolleys(delta)
	_tick_shabti(delta)
	_tick_conga(delta)
	_tick_litter(delta)
	_tick_summit(delta)
	_loose_t += delta
	if _loose_t >= LOOSE_SYNC_INTERVAL:
		_loose_t = 0.0
		_broadcast_loose()
	_autosave_t += delta
	if _autosave_t >= AUTOSAVE_INTERVAL:
		_autosave_t = 0.0
		save_now()

# ============================================================== Wurfmaschinen, Maurermeißel
## Flug eines Ziegels von der Maschine zur Zelle (nur Anzeige)
@rpc("authority", "call_local", "unreliable")
func ev_throw(oid: int, cell: int, mat: int) -> void:
	if not views.has(oid) or state == null:
		return
	var v: WorldObjectView = views[oid]
	v.fire()
	Fx.fly_brick(self, v.global_position + Vector3(0, 4.0, 0), state.layout.id_center(cell), mat, Cfg.THROW_FLIGHT, v.type == "taubenschlag")

## Maurermeißel [V]: einmal 150 Münzen, danach kostenlos; der Ziegel ist verloren
@rpc("any_peer", "call_local", "reliable")
func req_chisel(cell: int) -> void:
	if not is_server():
		return
	var s := _sender()
	var pname := name_of(s)
	if pname == "" or cell < 0 or cell >= state.layout.total or not _near(s, state.layout.id_center(cell), state.place_reach(pname)):
		return
	if not state.can_chisel(cell):
		ev_toast.rpc_id(s, "Dieser Ziegel trägt einen anderen – erst den oberen herausschlagen.")
		return
	if int(state.plans_bought.get("meissel", 0)) == 0:
		var price := int(Cfg.PLANS.meissel.cost)
		if state.coins < price:
			ev_toast.rpc_id(s, "Nicht genug Münzen – %s fehlen noch." % Ui.fmt(price - state.coins))
			return
		state.coins -= price
		state.plans_bought["meissel"] = 1
		ev_bought.rpc(state.plans_bought, state.coins)
	state.chisel(cell)
	ev_unplaced.rpc(cell)

## Werkzeug-Bauplan ("buy", nur die Peitsche) kaufen: jeder Spieler seine eigene, nichts aufstellen
@rpc("any_peer", "call_local", "reliable")
func req_buy_plan(id: String) -> void:
	if not is_server():
		return
	var s := _sender()
	var pname := name_of(s)
	if pname == "" or id != "peitsche" or state.has_whip(pname):
		return
	var price := Cfg.plan_price(id, int(state.plans_bought.get(id, 0)))
	if state.coins < price:
		ev_toast.rpc_id(s, "Nicht genug Münzen – %s fehlen noch." % Ui.fmt(price - state.coins))
		return
	state.coins -= price
	state.give_whip(pname)
	ev_whip_bought.rpc(pname)
	ev_bought.rpc(state.plans_bought, state.coins)

@rpc("authority", "call_local", "reliable")
func ev_whip_bought(pname: String) -> void:
	if not is_server():
		state.ensure_player(pname)["whip"] = 1

@rpc("authority", "call_local", "reliable")
func ev_bought(bought: Dictionary, coins: int) -> void:
	state.plans_bought = bought
	state.coins = coins
	coins_changed.emit(coins)

@rpc("authority", "call_local", "reliable")
func ev_unplaced(cell: int) -> void:
	if not synced:
		return
	if not is_server():
		state.chisel(cell)
	var l := state.layout.decode(cell).x
	pyramid.set_cell(cell, 0, state.layer_complete(l), state.placed)
	pyramid_changed.emit()
	Sfx.play_at("thud", state.layout.id_center(cell), self)
	Fx.dust(self, state.layout.id_center(cell) - Vector3(0, Cfg.BRICK * 0.45, 0))

# ============================================================== Conga-Trommel und Garderobe
var _conga_trail := {}   # Spielername -> Spur [Vector3] für die Polonaise
var _conga_t := 0.0

## Conga-Trommel [V]: [E] aufheben / abstellen
@rpc("any_peer", "call_local", "reliable")
func req_conga_take(oid: int) -> void:
	if not is_server() or not state.objects.has(oid):
		return
	var s := _sender()
	var pname := name_of(s)
	var o: Dictionary = state.objects[oid]
	var p := player_node(s)
	if pname == "" or o.type != "conga" or p == null:
		return
	if str(o.by) == "" and _near(s, o.pos):
		for other in state.objects.values():
			if other.type == "conga" and str(other.by) == pname:
				return
		o.by = pname
		ev_sfx.rpc("drum", o.pos)
	elif str(o.by) == pname:
		o.by = ""
		o.pos = Vector3(p.global_position.x, 0.0, p.global_position.z) - p.global_transform.basis.z * 1.0
		_conga_stop(pname)
	_send_obj(oid)

func _held_drum(pname: String) -> int:
	for oid in state.objects:
		if state.objects[oid].type == "conga" and str(state.objects[oid].by) == pname:
			return oid
	return -1

## [LMB] mit der Trommel: Polonaise starten oder anhalten [V]
@rpc("any_peer", "call_local", "reliable")
func req_conga_play() -> void:
	if not is_server():
		return
	var s := _sender()
	var pname := name_of(s)
	var p := player_node(s)
	if pname == "" or p == null or _held_drum(pname) < 0:
		return
	ev_sfx.rpc("drum", p.global_position)
	for sid in state.shabti:
		if str(state.shabti[sid].get("conga", "")) == pname:
			_conga_stop(pname)
			return
	var n := 0
	for sid in state.shabti:
		var sh: Dictionary = state.shabti[sid]
		if str(sh.carried_by) != "" or Vector2(sh.pos.x - p.global_position.x, sh.pos.z - p.global_position.z).length() > Cfg.CONGA_RANGE:
			continue
		# lassen alles fallen [V]
		for m in sh.load:
			var lid := state.new_id()
			var ld := {"mat": int(m), "pos": (sh.pos as Vector3) + Vector3(randf_range(-0.4, 0.4), 0.8, randf_range(-0.4, 0.4)), "rot": Vector3.ZERO}
			state.loose[lid] = ld
			ev_loose_add.rpc(lid, ld)
		sh.load = []
		sh.clay = 0
		sh.job = -1
		sh.conga = pname
		sh.status = "Tanzt Polonaise hinter %s" % pname
		ev_shabti.rpc(sid, sh)
		n += 1
	_conga_trail[pname] = [p.global_position]
	if n > 0:
		ev_feed.rpc("%d Shabti tanzen Polonaise hinter %s her!" % [n, pname])

func _conga_stop(pname: String) -> void:
	for sid in state.shabti:
		var sh: Dictionary = state.shabti[sid]
		if str(sh.get("conga", "")) == pname:
			sh.conga = ""
			sh.status = "Bleibt stehen – noch etwas außer Atem"
			ev_shabti.rpc(sid, sh)
	_conga_trail.erase(pname)

## Trommel folgt ihrem Träger, Tänzer folgen seiner Spur (nur Server)
func _tick_conga(delta: float) -> void:
	_conga_t += delta
	var send := _conga_t >= 0.1
	if send:
		_conga_t = 0.0
	for oid in state.objects:
		var o: Dictionary = state.objects[oid]
		if o.type != "conga" or str(o.by) == "":
			continue
		var holder := -1
		for id in roster:
			if str(roster[id].name) == str(o.by):
				holder = id
		var p := player_node(holder) if holder >= 0 else null
		if p == null:
			_conga_stop(str(o.by))
			o.by = ""
			_send_obj(oid)
			continue
		o.pos = p.global_position + Vector3(0, 0.9, 0) - p.global_transform.basis.z * 0.5
		if send:
			_send_obj(oid)
		var trail: Array = _conga_trail.get(str(o.by), [])
		if trail.is_empty() or (trail[-1] as Vector3).distance_to(p.global_position) > 0.5:
			trail.append(p.global_position)
			if trail.size() > 80:
				trail.pop_front()
		_conga_trail[str(o.by)] = trail
	var i := {}
	for sid in state.shabti:
		var sh: Dictionary = state.shabti[sid]
		var lead := str(sh.get("conga", ""))
		if lead == "" or not _conga_trail.has(lead):
			continue
		var trail: Array = _conga_trail[lead]
		var k := int(i.get(lead, 0)) + 1
		i[lead] = k
		var idx := maxi(0, trail.size() - 1 - k * int(round(Cfg.CONGA_GAP / 0.5)))
		var tgt: Vector3 = trail[idx]
		var to := tgt - (sh.pos as Vector3)
		to.y = 0.0
		if to.length() > 0.3:
			sh.pos = (sh.pos as Vector3) + to.normalized() * minf(to.length(), Cfg.CONGA_SPEED * delta)
			sh.pos.y = tgt.y

## Garderobe [V]: Handschuh- und Schuhfarbe
@rpc("any_peer", "call_local", "reliable")
func req_look(g: int, sh: int) -> void:
	if not is_server():
		return
	var pname := name_of(_sender())
	if pname == "":
		return
	state.ensure_player(pname).look = {"g": clampi(g, 0, Cfg.GLOVE_COLORS.size() - 1), "s": clampi(sh, 0, Cfg.SHOE_COLORS.size() - 1)}
	_send_inv(pname)

func _apply_looks() -> void:
	for id in roster:
		var pl := player_node(id)
		if pl and pl.avatar and state:
			pl.avatar.apply_look(state.ensure_player(str(roster[id].name)).get("look", {}))
	if local_player and local_player.viewmodel and state:
		var lk: Dictionary = state.ensure_player(my_name()).get("look", {})
		local_player.viewmodel.set_glove(Cfg.GLOVE_COLORS[int(lk.get("g", 0))][1])

# ============================================================== Spaß und Chaos
## Horn des Pharaos [V]: ein Stoß treibt das ganze Team an (Trocknen und Laufen, Werte A)
@rpc("any_peer", "call_local", "reliable")
func req_horn(oid: int) -> void:
	if not is_server() or not state.objects.has(oid):
		return
	var s := _sender()
	var pname := name_of(s)
	var o: Dictionary = state.objects[oid]
	if pname == "" or o.type != "horn" or not _near(s, o.pos):
		return
	var left := float(o.get("ready_at", 0.0)) - state.play_time
	if left > 0.0:
		ev_toast.rpc_id(s, "Das Horn muss noch %s verschnaufen." % TraderMenu._mmss(left))
		return
	state.horn_until = state.play_time + Cfg.HORN_TIME
	o.ready_at = state.play_time + Cfg.HORN_COOLDOWN
	_send_obj(oid)
	ev_horn.rpc(state.horn_until, o.pos)
	ev_feed.rpc("%s bläst ins Weckhorn – eine Minute lang trocknet und läuft das Team schneller!" % pname)

@rpc("authority", "call_local", "reliable")
func ev_horn(until: float, pos: Vector3) -> void:
	state.horn_until = until
	Sfx.play_at("horn", pos, self)

# ============================================================== Sänfte [V Karte; Ablauf A]
var _litter_t := 0.0

## E an der Sänfte: einsteigen bzw. aussteigen
@rpc("any_peer", "call_local", "reliable")
func req_litter(oid: int) -> void:
	if not is_server():
		return
	var s := _sender()
	var pname := name_of(s)
	if pname == "":
		return
	_pose_grace(s, 1.0)   # Ein- und Aussteigen versetzt die Figur
	var own := state.litter_of(pname)
	if own >= 0:
		_litter_off(own, "")
		return
	if not state.objects.has(oid):
		return
	var o: Dictionary = state.objects[oid]
	if o.type != "saenfte" or not _near(s, o.pos, Cfg.INTERACT_REACH + 1.0):
		return
	if str(o.rider) != "":
		ev_toast.rpc_id(s, "%s sitzt schon drin." % str(o.rider))
		return
	if state.held_of(pname) >= 0 or state.pushed_trolley(pname) >= 0 or _held_drum(pname) >= 0 			or not (state.ensure_player(pname).get("carried", []) as Array).is_empty():
		ev_toast.rpc_id(s, "Mit vollen Händen kommst du nicht in die Sänfte.")
		return
	var why := ShabtiSim.litter_block(state, oid)
	if why != "":
		ev_toast.rpc_id(s, why)
		return
	o.rider = pname
	o.speed = ShabtiSim.litter_speed(state, oid)
	_send_obj(oid)
	ev_sfx.rpc("click", o.pos)
	ev_feed.rpc("%s lässt sich in der Sänfte tragen." % pname)

func _litter_off(oid: int, why: String) -> void:
	var o: Dictionary = state.objects[oid]
	var pname := str(o.rider)
	o.rider = ""
	o.speed = 0.0
	_send_obj(oid)
	if why != "":
		for id in roster:
			if str(roster[id].name) == pname:
				ev_toast.rpc_id(id, why)

## Server: Die Sänfte folgt ihrem Fahrgast, die Träger gehen mit (ShabtiSim). Protest oder Streik → absetzen.
func _tick_litter(delta: float) -> void:
	_litter_t += delta
	var send := _litter_t >= 0.1
	if send:
		_litter_t = 0.0
	for oid in state.objects:
		var o: Dictionary = state.objects[oid]
		if o.type != "saenfte" or str(o.get("rider", "")) == "":
			continue
		var p: Node3D = null
		for id in roster:
			if str(roster[id].name) == str(o.rider):
				p = player_node(id)
		if p == null:
			_litter_off(oid, "")
			continue
		var why := ShabtiSim.litter_block(state, oid)
		if why != "":
			_litter_off(oid, "Die Träger setzen dich ab: " + why)
			continue
		o.pos = p.global_position
		o.rot = p.rotation.y
		var v := ShabtiSim.litter_speed(state, oid)
		if send or not is_equal_approx(v, float(o.speed)):
			o.speed = v
			_send_obj(oid)

# ============================================================== Teeküche [V v2 0:55:46–0:56:50]
var _herd_rng := RandomNumberGenerator.new()

## Gießen fertig: Zutaten a und b, Füllung und Anteil von a kommen aus dem Minispiel des Spielers.
## Der Server begrenzt die Werte und rechnet Rezept und Güte selbst aus.
@rpc("any_peer", "call_local", "reliable")
func req_herd_brew(oid: int, a: String, b: String, fill: float, share_a: float) -> void:
	if not is_server() or not state.objects.has(oid):
		return
	var s := _sender()
	var pname := name_of(s)
	var o: Dictionary = state.objects[oid]
	if pname == "" or o.type != "herd" or not _near(s, o.pos, Cfg.INTERACT_REACH + 2.0):
		return
	var picks := ["schattentee", "dattelkuehle", "sirupsprung", ""]
	var res := HerdSim.start_brew(state, o, a, b, fill, share_a, str(picks[_herd_rng.randi() % picks.size()]))
	if res.has("err"):
		ev_toast.rpc_id(s, str(res.err))
		return
	_send_obj(oid)
	ev_sfx.rpc("pour", o.pos)
	if res.new:
		ev_recipes.rpc(state.recipes)
		ev_feed.rpc("%s hat ein neues Rezept entdeckt: %s!" % [pname, HerdSim.drink_name(str(res.drink))])

@rpc("authority", "call_local", "reliable")
func ev_recipes(r: Array) -> void:
	state.recipes = r.duplicate()

## Rechtsklick auf die Teeküche: ins Feuer pusten [V]
@rpc("any_peer", "call_local", "unreliable_ordered")
func req_herd_blow(oid: int) -> void:
	if not is_server() or not state.objects.has(oid):
		return
	var s := _sender()
	var o: Dictionary = state.objects[oid]
	if name_of(s) == "" or o.type != "herd" or str(o.get("stage", "")) != "brau" or not _near(s, o.pos, Cfg.INTERACT_REACH + 2.0):
		return
	if state.play_time - float(_last_heat.get(s, -10.0)) < 0.18:
		return
	_last_heat[s] = state.play_time
	HerdSim.blow(o)
	_send_obj(oid)
	ev_sfx.rpc("kiln", o.pos)

## E an der fertigen Teeküche: Das Tablett landet in deinen Händen (wie ein aufgehobenes Gebäude).
@rpc("any_peer", "call_local", "reliable")
func req_herd_tray(oid: int) -> void:
	if not is_server() or not state.objects.has(oid):
		return
	var s := _sender()
	var pname := name_of(s)
	var o: Dictionary = state.objects[oid]
	if pname == "" or o.type != "herd" or str(o.get("stage", "")) != "fertig" or not _near(s, o.pos):
		return
	if state.held_of(pname) >= 0 or state.pushed_trolley(pname) >= 0 or _held_drum(pname) >= 0 			or not (state.ensure_player(pname).get("carried", []) as Array).is_empty():
		ev_toast.rpc_id(s, "Du hast die Hände schon voll.")
		return
	var t := HerdSim.take_tray(o)
	_send_obj(oid)
	var tid := state.add_object("tablett", (o.pos as Vector3) + Vector3(0, 0, 1.5).rotated(Vector3.UP, float(o.rot)), float(o.rot))
	state.objects[tid].merge(t, true)
	ev_obj_add.rpc(tid, state.objects[tid], state.coins, state.plans_bought)
	state.pick_up(tid, pname)
	ev_held.rpc(tid, pname)

## Linksklick auf ein abgestelltes Tablett: ein Glas trinken [V „Maustaste: trinken“]
@rpc("any_peer", "call_local", "reliable")
func req_tray_drink(oid: int) -> void:
	if not is_server() or not state.objects.has(oid):
		return
	var s := _sender()
	var pname := name_of(s)
	var o: Dictionary = state.objects[oid]
	if pname == "" or o.type != "tablett" or not _near(s, o.pos):
		return
	var why := HerdSim.drink(state, pname, o)
	if why != "":
		ev_toast.rpc_id(s, why)
		return
	_send_inv(pname)
	ev_drank.rpc_id(s, str(o.drink), str(o.fx), float(o.q))
	ev_sfx.rpc("burp" if HerdSim.is_crate(o) else "pour", o.pos)   # Perlbrause: Nebenwirkung Rülpsen [V]
	if int(o.left) <= 0:
		state.remove_object(oid)
		ev_obj_remove.rpc(oid, state.coins, state.plans_bought)
	else:
		_send_obj(oid)

## 0.9.21: Kiste oder Tablett in den Händen [V vI 0:47:40 „Freund anschauen zum Bedienen“, R „selbst trinken“].
## peer = Freund, dem man reicht; 0 = selbst trinken. Der Server prüft Abstand und Bauch.
@rpc("any_peer", "call_local", "reliable")
func req_serve(peer: int) -> void:
	if not is_server():
		return
	var s := _sender()
	var pname := name_of(s)
	var oid := state.held_of(pname)
	if pname == "" or oid < 0 or str(state.held[oid].o.type) != "tablett":
		return
	var o: Dictionary = state.held[oid].o
	var tpeer := s if peer == 0 else peer
	var tname := name_of(tpeer)
	var me := player_node(s)
	var them := player_node(tpeer)
	if tname == "" or me == null or them == null:
		return
	if tpeer != s and me.global_position.distance_to(them.global_position) > Cfg.SERVE_REACH + Cfg.SERVER_REACH_TOLERANCE:
		return
	var why := HerdSim.drink(state, tname, o, tpeer != s)
	if why != "":
		ev_toast.rpc_id(s, why)
		return
	_send_inv(tname)
	ev_drank.rpc_id(tpeer, str(o.drink), str(o.fx), float(o.q))
	if tpeer != s:
		ev_toast.rpc_id(tpeer, "%s reicht dir %s." % [pname, HerdSim.serve_noun(o)])
		ev_toast.rpc_id(s, "Du reichst %s %s." % [tname, HerdSim.serve_noun(o)])
	ev_sfx.rpc("burp" if HerdSim.is_crate(o) else "pour", them.global_position)
	if int(o.left) <= 0:
		state.held.erase(oid)   # leer: verschwindet aus den Händen wie am Boden
		ev_held_gone.rpc(oid)
	else:
		ev_held_obj.rpc(oid, o)

## Inhalt eines getragenen Gebäudes hat sich geändert (Flaschen in der Kiste)
@rpc("authority", "call_local", "reliable")
func ev_held_obj(oid: int, d: Dictionary) -> void:
	if not synced or is_server():
		return
	if state.held.has(oid):
		state.held[oid].o = d

## Getragenes Gebäude ist weg (leere Kiste)
@rpc("authority", "call_local", "reliable")
func ev_held_gone(oid: int) -> void:
	if not synced or is_server():
		return
	state.held.erase(oid)

## Nur beim Trinkenden: sofortige Wirkung (Hitze ist lokal) und Meldung
@rpc("authority", "call_local", "reliable")
func ev_drank(drink: String, fx: String, q: float) -> void:
	if local_player and fx == "dattelkuehle":
		local_player.cool(Cfg.DRINK_COOL_NOW)
	if drink == HerdSim.BRAUSE:
		notify.emit("%s · %s · *Rüüülps*" % [Cfg.BRAUSE.name, Cfg.BRAUSE.fx])
		blessings_changed.emit()
		return
	var msg := "%s · %s" % [HerdSim.drink_name(drink), HerdSim.grade_text(q)]
	if drink == HerdSim.MYSTERY:
		msg += " · " + (str(Cfg.HERD_RECIPES[fx].fx) if Cfg.HERD_RECIPES.has(fx) else "nichts passiert")
	if q < Cfg.HERD_SIDE_BELOW:
		msg += " · Nebenwirkung: %s" % Cfg.DRINK_SIDE.name
	notify.emit(msg)
	blessings_changed.emit()

func _tick_herd(delta: float) -> void:
	var r := HerdSim.tick(state, delta)
	for oid in r.changed:
		if state.objects.has(oid):
			_send_obj(oid)
	for oid in r.done:
		var o: Dictionary = state.objects[oid]
		ev_sfx.rpc("buy", o.pos)
		ev_feed.rpc("Die Teeküche ist fertig: %s – E nimmt das Tablett." % HerdSim.drink_name(str(o.drink)))

## Bastet [V]: streicheln, dann schnurrt sie und Formen in der Nähe trocknen schneller
@rpc("any_peer", "call_local", "reliable")
func req_pet(oid: int) -> void:
	if not is_server() or not state.objects.has(oid):
		return
	var s := _sender()
	var o: Dictionary = state.objects[oid]
	if name_of(s) == "" or o.type != "bastet" or not _near(s, o.pos):
		return
	o.purr_until = state.play_time + Cfg.BASTET_TIME
	_send_obj(oid)
	ev_sfx.rpc("purr", o.pos)

## Palmenschleuder [V]: der Spieler fliegt selbst (Client-Physik), alle sehen die Palme schnellen
@rpc("any_peer", "call_local", "reliable")
func req_palm(oid: int) -> void:
	if not is_server() or not state.objects.has(oid):
		return
	var s := _sender()
	if name_of(s) == "" or state.objects[oid].type != "palmenschleuder" or not _near(s, state.objects[oid].pos):
		return
	_pose_grace(s, Cfg.PALM_FLIGHT + 1.5, true)   # der Flug ist schneller als die Sprunggrenze
	ev_palm.rpc(oid)

@rpc("authority", "call_local", "reliable")
func ev_palm(oid: int) -> void:
	if views.has(oid):
		views[oid].palm_fire()
		Sfx.play_at("whip", views[oid].global_position + Vector3(0, 2, 0), self)

# ============================================================== Schrägaufzug
var _lift_until := {}   # oid -> Spielzeit, bis der Käfig wieder unten ist (nur Server, nicht gespeichert)

@rpc("any_peer", "call_local", "reliable")
func req_lift(oid: int) -> void:
	if not is_server() or not state.objects.has(oid):
		return
	var s := _sender()
	var o: Dictionary = state.objects[oid]
	if name_of(s) == "" or o.type != "schlittenaufzug" or not _near(s, o.pos, Cfg.INTERACT_REACH + 1.0):
		return
	if float(_lift_until.get(oid, 0.0)) > state.play_time:
		ev_toast.rpc_id(s, "Der Käfig ist gerade unterwegs.")
		return
	var top := state.lift_top(o.pos, float(o.rot))
	if top.z < 1:
		ev_toast.rpc_id(s, "Vor dem Aufzug ist noch keine Stufe fertig – er fährt nur über gesetzte Ziegel.")
		return
	var dur := WorldState.lift_time(top.z)
	_lift_until[oid] = state.play_time + dur * 2.0
	_pose_grace(s, dur + 1.0)
	ev_lift.rpc(oid, s, BeltSim.tile_center(state, BeltSim.key(top.x, top.y, top.z)), top.z, dur)

## Käfig fährt hinauf und leer zurück; der Fahrgast fährt mit (Bewegung macht sein eigener Rechner)
@rpc("authority", "call_local", "reliable")
func ev_lift(oid: int, peer: int, target: Vector3, steps: int, dur: float) -> void:
	if views.has(oid):
		views[oid].lift_ride(steps, dur)
		Sfx.play_at("crank", views[oid].global_position + Vector3(0, 1, 0), self)
	if peer == multiplayer.get_unique_id() and local_player and views.has(oid):
		(local_player as Player).ride(views[oid].global_position + Vector3(0, 0.25, 0), target + Vector3(0, 0.05, 0), dur, steps)

## Landepunkt der Palmenschleuder: oberste fertige Stufe der Pyramide auf der Seite der Palme
func palm_target(from: Vector3) -> Vector3:
	var lay := state.layout
	var l := clampi(state.current_layer(), 1, lay.layers - 1)
	var hw := lay.side(l - 1) * Cfg.BRICK * 0.5 - Cfg.BRICK * 0.5
	var d := Vector2(from.x - lay.center.x, from.z - lay.center.z)
	if d.length() < 0.1:
		d = Vector2(0, -1)
	d = d / maxf(absf(d.x), absf(d.y)) * hw
	return Vector3(lay.center.x + d.x, l * Cfg.BRICK + 0.3, lay.center.z + d.y)

# ============================================================== Spielende
signal layer_done(l: int, bonus: int, top: String, top_n: int)
signal summit_changed
signal crowned_now

var summit := []            # Namen der Spieler auf dem Gipfel (für die Anzeige „ZUM GIPFEL“)
var summit_total := 0
var _summit_t := 0.0
var _cap_announced := false
var _ship_t := 0.0
var mothership: Node3D
signal packed_now

## Fertige Schichten melden, Gipfel zählen, Schlussstein ankündigen (nur Server).
func _tick_summit(delta: float) -> void:
	# Tribok und Taubenschlag: Flug zeigen, Ziegel kommt nach der Flugzeit bei allen an
	while not state.pending_throws.is_empty():
		var th: Array = state.pending_throws.pop_front()
		ev_throw.rpc(int(th[0]), int(th[1]), int(th[2]))
		var cell := int(th[1])
		var mat := int(th[2])
		get_tree().create_timer(Cfg.THROW_FLIGHT).timeout.connect(func():
			if state and int(state.placed[cell]) == mat:
				ev_placed.rpc(cell, mat, state.coins, 0)
				ev_coins.rpc(state.coins))
	while not state.pending_layers.is_empty():
		var e: Array = state.pending_layers.pop_front()
		var top := state.layer_top(int(e[0]))
		ev_coins.rpc(state.coins)
		ev_layer_done.rpc(int(e[0]), int(e[1]), str(top[0]), int(top[1]))
	while not state.pending_ms.is_empty():
		var m: Array = state.pending_ms.pop_front()
		ev_coins.rpc(state.coins)
		ev_feed.rpc("%d Ziegel verbaut – das Team erhält %d Münzen!" % [int(m[0]), int(m[1])])
	if state.packup_active():
		_ship_t += delta
		if _ship_t >= Cfg.SHIP_BEAM_INTERVAL:
			_ship_t = 0.0
			var nx := state.packup_next()
			if not nx.is_empty():
				_beam(str(nx[0]), int(nx[1]))
	if not state.capstone_ready():
		return
	if not _cap_announced:
		_cap_announced = true
		ev_feed.rpc("Der Schlussstein wartet – alle auf den Gipfel!")
	_summit_t += delta
	if _summit_t < 0.5:
		return
	_summit_t = 0.0
	var up := []
	for id in roster:
		if _at_summit(id):
			up.append(str(roster[id].name))
	up.sort()
	if up != summit or roster.size() != summit_total:
		ev_summit.rpc(up, roster.size())

## Steht der Spieler oben auf der Pyramide (vorletzte Schicht) nahe der Spitze?
func _at_summit(id: int) -> bool:
	var p := player_node(id)
	if p == null:
		return false
	var top := state.layout.id_center(state.capstone_id())
	var flat := Vector2(p.global_position.x - top.x, p.global_position.z - top.z).length()
	return flat <= Cfg.SUMMIT_RADIUS and p.global_position.y >= top.y - Cfg.BRICK * 1.6

@rpc("authority", "call_local", "reliable")
func ev_layer_done(l: int, bonus: int, top: String, top_n: int) -> void:
	layer_done.emit(l, bonus, top, top_n)
	Sfx.play("buy")

@rpc("authority", "call_local", "reliable")
func ev_summit(up: Array, total: int) -> void:
	summit = up
	summit_total = total
	summit_changed.emit()

## Krönen [V]: alle auf dem Gipfel, Name wählen, KRÖNEN! – der oberste Ziegel des Stapels wird zum Schlussstein.
@rpc("any_peer", "call_local", "reliable")
func req_crown(pyr_name: String) -> void:
	if not is_server():
		return
	var s := _sender()
	var pname := name_of(s)
	if pname == "" or not state.capstone_ready():
		return
	if not _at_summit(s):
		ev_toast.rpc_id(s, "Zum Krönen musst du ganz oben stehen.")
		return
	var up := 0
	for id in roster:
		if _at_summit(id):
			up += 1
	if up < roster.size():
		ev_toast.rpc_id(s, "Noch nicht alle auf dem Gipfel (%d / %d)." % [up, roster.size()])
		return
	var p := state.ensure_player(pname)
	if (p.stack as Array).is_empty():
		ev_toast.rpc_id(s, "Du brauchst einen Ziegel in den Händen – er wird zum Schlussstein.")
		return
	var n := pyr_name.strip_edges().left(40)
	if n == "":
		n = Cfg.PYRAMID_NAMES[2]
	var mat: int = (p.stack as Array).pop_back()
	var cap := state.capstone_id()
	var reward := state.apply_place(cap, mat, pname)
	state.stat_add(pname, "hand", 1)
	if mat == Cfg.MAT_GOLD:
		state.stat_add(pname, "gold", 1)
	state.crowned = {"name": n, "by": pname, "date": Time.get_date_string_from_system(), "time": state.play_time, "cap": mat,
		"packed": false, "things0": state.packup_things()}
	state.crowned.prestige = Prestige.compute(state)
	_send_inv(pname)
	ev_placed.rpc(cap, mat, state.coins, reward)
	ev_crowned.rpc(state.crowned)
	ev_feed.rpc("%s krönt die Pyramide „%s“!" % [pname, n])
	ev_feed.rpc("Das Mutterschiff beamt das Lager hoch – hilf mit!")
	save_now()

@rpc("authority", "call_local", "reliable")
func ev_crowned(c: Dictionary) -> void:
	if not is_server():
		state.crowned = Prestige.crowned_from(c)
	_ensure_ship()
	crowned_now.emit()
	# 0.9.70: wer bei einer normalen Pyramide dabei war, darf danach die Große Pyramide bauen [B vR]
	if state.layout.layers == Cfg.LAYERS_CLASSIC and not Settings.grand_unlocked:
		Settings.grand_unlocked = true
		Settings.save_settings()
		notify.emit("GROSSE PYRAMIDE FREIGESCHALTET – NEUE WELT IM HAUPTMENÜ")

# --- Lager abbauen: Mutterschiff [V v2 74:30–75:30] --------------------------------
func _ensure_ship() -> void:
	if not state.packup_active() and mothership != null:   # nach „zurueck“ (Konsole) auf einen Stand vor dem Abbau
		mothership.queue_free()
		mothership = null
	if state.packup_active() and mothership == null:
		mothership = Mothership.new()
		add_child(mothership)
		mothership.global_position = Vector3(0, 55, WorldState.CAMP_Z)

## Spieler lenkt den Strahl: Linksklick halten auf Gebäude, Bänder, Wellen, lose Ziegel oder Shabti.
@rpc("any_peer", "call_local", "reliable")
func req_beam(kind: String, id: int) -> void:
	if not is_server() or not state.packup_active():
		return
	var s := _sender()
	var pos := _beam_pos(kind, id)
	if name_of(s) == "" or pos == Vector3.INF or not _near(s, pos, Cfg.BEAM_REACH):
		return
	_beam(kind, id)

## Position eines Dings fürs Hochbeamen, Vector3.INF wenn es das nicht (mehr) gibt.
func _beam_pos(kind: String, id: int) -> Vector3:
	match kind:
		"object":
			if state.objects.has(id) and not WorldState.is_monument(str(state.objects[id].type)):
				return state.objects[id].pos
		"belt":
			if state.belts.has(id):
				return BeltSim.tile_center(state, id)
		"shaft":
			if state.shafts.has(id):
				return BeltSim.tile_center(state, id)
		"loose":
			if state.loose.has(id):
				return loose_nodes[id].global_position if loose_nodes.has(id) else state.loose[id].pos
		"shabti":
			if state.shabti.has(id):
				return state.shabti[id].pos
	return Vector3.INF

## Entfernt ein Ding ohne Rückerstattung und ohne Trümmer; bei 0 übrig ist das Lager abgebaut (nur Server).
func _beam(kind: String, id: int) -> void:
	var pos := _beam_pos(kind, id)
	if pos == Vector3.INF:
		return
	match kind:
		"object":
			for sid in state.shabti:
				if int(state.shabti[sid].job) == id:
					state.shabti[sid].job = -1
			state.remove_object(id)
			ev_obj_remove.rpc(id, state.coins, state.plans_bought)
		"belt":
			BeltSim.remove_tile(state, id)
			ev_belt_remove.rpc(id, state.coins)
		"shaft":
			PowerSim.remove_piece(state, id)
			ev_shaft_remove.rpc(id, state.coins)
			_power_t = 1.0
		"loose":
			state.loose.erase(id)
			ev_loose_remove.rpc(id)
		"shabti":
			for pn in state.players:
				var c: Array = state.players[pn].get("carried", [])
				if id in c:
					c.erase(id)
					_send_inv(pn)
			state.shabti.erase(id)
			ev_shabti_remove.rpc(id)
	ev_beam_fx.rpc(pos)
	if state.packup_things() == 0:
		state.crowned.packed = true
		ev_packed.rpc()
		ev_feed.rpc("Das Lager ist abgebaut. Das Mutterschiff hebt ab …")
		save_now()

@rpc("authority", "call_local", "reliable")
func ev_shabti_remove(sid: int) -> void:
	if not synced:
		return
	state.shabti.erase(sid)
	if shabti_views.has(sid):
		shabti_views[sid].queue_free()
		shabti_views.erase(sid)
	inventory_changed.emit()

@rpc("authority", "call_local", "unreliable")
func ev_beam_fx(pos: Vector3) -> void:
	_ensure_ship()
	if mothership:
		mothership.beam_to(pos)
	Sfx.play_at("ready", pos, self)
	pyramid_changed.emit()

@rpc("authority", "call_local", "reliable")
func ev_packed() -> void:
	state.crowned.packed = true
	pyramid_changed.emit()
	packed_now.emit()

func _broadcast_loose() -> void:
	var ids := PackedInt32Array()
	var ps := PackedVector3Array()
	var rs := PackedVector3Array()
	for lid in loose_nodes.keys():
		var b: RigidBody3D = loose_nodes[lid]
		if b.global_position.y < -30.0:
			state.loose.erase(lid)
			ev_loose_remove.rpc(lid)
			continue
		if not b.sleeping:
			ids.append(lid); ps.append(b.global_position); rs.append(b.rotation)
			b.set_meta("was_sleeping", false)
		elif not bool(b.get_meta("was_sleeping", false)):
			b.set_meta("was_sleeping", true)
			state.loose[lid].pos = b.global_position
			state.loose[lid].rot = b.rotation
			ev_loose_settle.rpc(lid, b.global_position, b.rotation)
	if ids.size() > 0:
		ev_loose_poses.rpc(ids, ps, rs)

# ============================================================== Blockade-Anzeige [V v2 1:11:52]
var _block_mm: MultiMeshInstance3D
var _block_oids: Array = []

## Rote Säulen über blockierten Plätzen der Schicht l, blockierende Gebäude rot (nur Anzeige, jeder Rechner selbst)
func show_blockers(l: int) -> void:
	var info := state.layer_blockers(l) if l < state.layout.layers else {"cells": [], "list": []}
	var oids := []
	for e in info.list:
		if str(e[0]) == "object":
			oids.append(int(e[1]))
	for oid in _block_oids:
		if views.has(oid) and not oids.has(oid):
			views[oid].set_blocked(false)
	for oid in oids:
		if views.has(oid):
			views[oid].set_blocked(true)
	_block_oids = oids
	if _block_mm == null:
		_block_mm = MultiMeshInstance3D.new()
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		var bm := BoxMesh.new()
		bm.size = Vector3(Cfg.BRICK * 0.9, Cfg.BRICK * 1.6, Cfg.BRICK * 0.9)
		var mat := StandardMaterial3D.new()
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = Color(1.0, 0.15, 0.1, 0.28)
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		bm.material = mat
		mm.mesh = bm
		_block_mm.multimesh = mm
		_block_mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_block_mm)
	var cells: Array = info.cells
	var mm2 := _block_mm.multimesh
	mm2.instance_count = cells.size()
	for i in cells.size():
		mm2.set_instance_transform(i, Transform3D(Basis(), state.layout.id_center(int(cells[i])) + Vector3(0, Cfg.BRICK * 0.3, 0)))

func _interpolate_loose(delta: float) -> void:
	for v in views.values():
		if v.has_meta("target_pos"):
			v.position = v.position.lerp(v.get_meta("target_pos"), minf(1.0, delta * 12.0))
			v.rotation.y = lerp_angle(v.rotation.y, v.get_meta("target_yaw"), minf(1.0, delta * 12.0))
			if str(v.data.get("pusher", "")) == "":
				v.remove_meta("target_pos")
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
		feed.emit("Spiel gespeichert.")
	return ok
