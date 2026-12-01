extends Node
## Automatischer Netzwerk-Integrationstest mit zwei echten Spielinstanzen (Host + Client).
## Der Client spielt den kompletten Kreislauf über das Netzwerk durch:
## Lehm schöpfen → Form füllen → trocknen → Ziegel nehmen → setzen, werfen → aufheben → setzen,
## Kiste bauen/befüllen/leeren, Training kaufen, Chat. Danach vergleicht der Host die Zustände
## und prüft Speichern/Laden.

var world: World
var args := {}
var _log := []
var _fails := 0

func _ready() -> void:
	if args.has("joinonly"):
		_join_only()
		return
	if world.is_server():
		Engine.time_scale = 1.0
		multiplayer.peer_disconnected.connect(_host_on_client_left)
		get_tree().create_timer(120.0, true, false, true).timeout.connect(func():
			print("HOST TIMEOUT"); get_tree().quit(3))
	else:
		world.synced_changed.connect(_client_run, CONNECT_ONE_SHOT)

func check(cond: bool, what: String) -> void:
	var line := ("PASS " if cond else "FAIL ") + what
	print(line)
	_log.append(line)
	if not cond:
		_fails += 1

func wait(t: float) -> void:
	await get_tree().create_timer(t).timeout

func me() -> Player:
	return world.local_player

func inv() -> Dictionary:
	return world.state.ensure_player(world.my_name())

func goto(p: Vector3) -> void:
	me().global_position = p
	me().velocity = Vector3.ZERO
	await wait(0.3)

func _first(type: String) -> int:
	for oid in world.state.objects:
		if world.state.objects[oid].type == type:
			return oid
	return -1

func _clay_pos() -> Vector3:
	for n in world.get_node("Environment").get_children():
		if n.has_meta("kind") and n.get_meta("kind") == "clay":
			return n.global_position
	return Vector3.ZERO

func _make_brick(mold: int) -> bool:
	var clay := _clay_pos()
	await goto(clay + Vector3(0, 0.2, 2.2))
	for i in 3:
		world.req_scoop.rpc_id(1, clay)
		await wait(0.4)
	check(int(inv().bowl) == Cfg.BOWL_CAP_G, "Lehmschale gefüllt (%d g)" % int(inv().bowl))
	world.req_scoop.rpc_id(1, clay)
	await wait(0.3)
	check(int(inv().bowl) == Cfg.BOWL_CAP_G, "Volle Schale nimmt keinen Lehm mehr an")
	var mpos: Vector3 = world.state.objects[mold].pos
	await goto(mpos + Vector3(0, 0.1, 2.0))
	world.req_pour.rpc_id(1, mold)
	await wait(0.4)
	check(int(world.state.objects[mold].state) == WorldState.MOLD_DRYING, "Form trocknet nach dem Eingießen")
	check(int(inv().bowl) == 0, "Schale nach dem Eingießen leer")
	var t := 0.0
	while int(world.state.objects[mold].state) != WorldState.MOLD_READY and t < Cfg.DRY_TIME + 8.0:
		await wait(0.5)
		t += 0.5
	check(int(world.state.objects[mold].state) == WorldState.MOLD_READY, "Ziegel trocken nach %.1f s" % t)
	var before := (inv().stack as Array).size()
	world.req_collect.rpc_id(1, mold)
	await wait(0.4)
	check((inv().stack as Array).size() == before + 1, "Ziegel aufgenommen (Stapel %d)" % (inv().stack as Array).size())
	return true

func _client_run() -> void:
	await wait(1.0)
	check(world.state != null and world.state.layout.total == 23426, "Snapshot empfangen, Pyramide hat 23.426 Zellen")
	check(world.roster.size() == 2, "Beide Spieler im Roster (%d)" % world.roster.size())
	check(world.players_root.get_child_count() == 2, "Beide Spielfiguren gespawnt")
	var mold := _first("mold")
	await _make_brick(mold)
	# Ziegel auf Zelle 0 setzen
	var c0 := world.state.layout.id_center(0)
	await goto(Vector3(c0.x - 1.8, 0.1, c0.z - 1.8))
	world.req_place.rpc_id(1, 0)
	await wait(0.4)
	check(world.state.placed[0] == Cfg.MAT_PLAIN, "Ziegel 0 gesetzt")
	check(world.state.coins == 1, "Münze für Ebene 1 erhalten (%d)" % world.state.coins)
	# Ungestützte Platzierung muss abgelehnt werden
	await _make_brick(mold)
	var upper := world.state.layout.cell_id(1, 0, 0)
	world.req_place.rpc_id(1, upper)
	await wait(0.4)
	check(world.state.placed[upper] == 0, "Ungestützter Ziegel auf Ebene 2 abgelehnt")
	# Werfen + Aufheben
	await goto(Vector3(c0.x - 6.0, 0.1, c0.z - 6.0))
	world.req_throw.rpc_id(1, me().global_position + Vector3(0, 1.6, 0), Vector3(1, 0.3, 0), 0.5)
	await wait(0.5)
	check((inv().stack as Array).is_empty() and world.state.loose.size() == 1, "Ziegel geworfen (lose Ziegel: %d)" % world.state.loose.size())
	await wait(3.0)
	var lid: int = world.state.loose.keys()[0]
	var lpos: Vector3 = world.loose_nodes[lid].global_position
	check(lpos.distance_to(me().global_position) > 1.5, "Geworfener Ziegel ist physikalisch geflogen (%.1f m)" % lpos.distance_to(me().global_position))
	await goto(lpos + Vector3(-1.5, 0, 0))
	world.req_pickup.rpc_id(1, lid)
	await wait(0.4)
	check((inv().stack as Array).size() == 1 and world.state.loose.is_empty(), "Geworfenen Ziegel wieder aufgehoben")
	await goto(Vector3(c0.x - 1.8, 0.1, c0.z - 1.8))
	world.req_place.rpc_id(1, 1)
	await wait(0.4)
	check(world.state.placed_count == 2 and world.state.coins == 2, "Zweiter Ziegel gesetzt (Münzen %d)" % world.state.coins)
	# Kiste: Startkiste befüllen und leeren
	var crate := _first("crate")
	await _make_brick(mold)
	await goto((world.state.objects[crate].pos as Vector3) + Vector3(0, 0.1, 2.0))
	world.req_store.rpc_id(1, crate)
	await wait(0.4)
	check((world.state.objects[crate].bricks as Array).size() == 1, "Ziegel in Kiste gelagert")
	world.req_collect.rpc_id(1, crate)
	await wait(0.4)
	check((inv().stack as Array).size() == 1, "Ziegel aus Kiste genommen")
	await goto(Vector3(c0.x - 1.8, 0.1, c0.z - 1.8))
	world.req_place.rpc_id(1, 2)
	await wait(0.4)
	# Training (3 Münzen reichen nicht -> Ablehnung testen)
	var coins_before := world.state.coins
	world.req_train.rpc_id(1, "strength")
	await wait(0.4)
	check(int(inv().strength) == 0 and world.state.coins == coins_before, "Training ohne genug Münzen abgelehnt")
	# Doppelte Platzierung derselben Zelle (Konflikt) muss abgelehnt werden
	await _make_brick(mold)
	await goto(Vector3(c0.x - 1.8, 0.1, c0.z - 1.8))
	world.req_place.rpc_id(1, 0)
	await wait(0.4)
	check(world.state.placed_count == 3 and (inv().stack as Array).size() == 1, "Belegte Zelle: Platzierung abgelehnt, Ziegel bleibt im Stapel")
	world.req_chat.rpc_id(1, "Hallo vom Testclient")
	await wait(0.4)
	print("CLIENT_HASH %d placed=%d coins=%d fails=%d" % [world.state.state_hash(), world.state.placed_count, world.state.coins, _fails])
	await wait(0.5)
	get_tree().quit(1 if _fails > 0 else 0)

func _host_on_client_left(_id: int) -> void:
	await wait(0.3)
	print("HOST_HASH %d placed=%d coins=%d" % [world.state.state_hash(), world.state.placed_count, world.state.coins])
	var ok := world.save_now()
	check(ok, "Host speichert Welt")
	var loaded := SaveSystem.load_world(world.state.world_name)
	check(loaded != null and loaded.state_hash() == world.state.state_hash(), "Speichern/Laden ergibt identischen Zustand")
	check(loaded != null and loaded.players.size() == 2, "Spielerinventare im Spielstand (%d)" % (loaded.players.size() if loaded else 0))
	get_tree().quit(1 if _fails > 0 else 0)

## Mehrspieler-Test: Host wartet, Clients treten bei, laufen umher und setzen je einen Ziegel per Debug-Stapel.
var _max_roster := 0
func _join_only() -> void:
	if world.is_server():
		for i in 40:
			await wait(0.5)
			_max_roster = maxi(_max_roster, world.roster.size())
		print("HOST_MAX_ROSTER %d placed=%d" % [_max_roster, world.state.placed_count])
		get_tree().quit()
		return
	await world.synced_changed
	await wait(2.0)
	var idx := int(str(args.get("name", "C0")).substr(1))
	await goto(world.state.layout.id_center(idx * 10) + Vector3(-1.5, -0.5, -1.8))
	for i in 20:
		me().global_position += Vector3(0.05, 0, 0)
		await wait(0.05)
	print("CLIENT %s roster=%d players=%d" % [world.my_name(), world.roster.size(), world.players_root.get_child_count()])
	await wait(4.0)
	get_tree().quit()
