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
		world.chat_received.connect(_host_test_hooks)
		# Seit 0.9.8 trocknet mit 1 : 400 ein goldener Ziegel (×30 Münzen). Das machte den Basar-Test zufällig rot
		# (31 statt 2 Münzen). Goldene Ziegel prüft TEST_GOLDEN gezielt. Verzögert, weil der Zustand erst nach _ready kommt.
		(func(): world.state.golden_chance = 0.0).call_deferred()
		get_tree().create_timer(380.0, true, false, true).timeout.connect(func():
			print("HOST TIMEOUT"); get_tree().quit(3))
	else:
		world.synced_changed.connect(_client_run, CONNECT_ONE_SHOT)
		world.notify.connect(func(t): print("  (Meldung: %s)" % t))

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
	await wait(0.5)   # Positions-Sync zum Server abwarten (bei Last sonst „zu weit weg“)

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

func _fill_bowl() -> void:
	var clay := _clay_pos()
	await goto(clay + Vector3(0, 0.2, 2.6))
	var cap := int(world.state.bowl_level(world.my_name())[0])
	for i in 12:
		if int(inv().bowl) >= cap:
			break
		world.req_scoop.rpc_id(1, clay)
		await wait(0.3)
	check(int(inv().bowl) == cap, "Lehmschale gefüllt (%d g)" % int(inv().bowl))

func _rack_pos(rack: int) -> Vector3:
	return (world.state.objects[rack].pos as Vector3) + Vector3(0, 0.1, 2.8)

## Wartet, bis mindestens n Formen fertig sind; pustet dabei optional.
func _wait_ready(rack: int, n: int, blow: bool) -> float:
	var t := 0.0
	while world.state.rack_ready_count(rack) < n and t < Cfg.DRY_TIME + 10.0:
		if blow:
			world.req_blow.rpc_id(1, rack, me().global_position + Vector3(0, 1.6, 0), Vector3(0, 0, -1))
		await wait(0.2)
		t += 0.2
	return t

func _client_run() -> void:
	await wait(1.0)
	check(world.state != null and world.state.layout.total == 23426, "Snapshot empfangen, Pyramide hat 23.426 Zellen")
	check(world.roster.size() == 2 and world.players_root.get_child_count() == 2, "Beide Spieler im Roster und gespawnt")
	# 0.9.10: Gast tritt mit eigener Kennung bei (--pid), bekommt aber keine Kennungen geschickt
	check(world.my_name() == "Gast" and world.state.ids.is_empty() and Settings.player_id == "gast_autotest", "Kennung: Gast heißt Gast, keine Kennungen im Snapshot")
	var rack := _first("rack")
	# 1. Ziegel: schöpfen, gießen, pusten, nehmen, setzen
	await _fill_bowl()
	await goto(_rack_pos(rack))
	world.req_pour.rpc_id(1, rack)
	await wait(0.4)
	var molds: Array = world.state.objects[rack].molds
	check(int(molds[0].state) == WorldState.MOLD_DRYING and int(molds[1].clay) == 400 and int(inv().bowl) == 0, "1 kg füllt Form 1, 400 g in Form 2")
	var t: float = await _wait_ready(rack, 1, true)
	check(t < Cfg.DRY_TIME * 0.6, "Pusten: Ziegel nach %.1f s trocken (ohne: %d s)" % [t, int(Cfg.DRY_TIME)])
	world.req_collect.rpc_id(1, rack)
	await wait(0.4)
	check((inv().stack as Array).size() == 1, "Ziegel eingesammelt")
	var c0 := world.state.layout.id_center(0)
	await goto(Vector3(c0.x - 3.0, 0.1, c0.z - 3.0))
	world.req_place.rpc_id(1, 0)
	await wait(0.4)
	check(world.state.placed[0] == Cfg.MAT_PLAIN and world.state.coins == 1, "Ziegel 0 gesetzt, 1 Münze")
	# 2./3. Ziegel ohne Pusten
	await _fill_bowl()
	await goto(_rack_pos(rack))
	world.req_pour.rpc_id(1, rack)
	await wait(0.4)
	t = await _wait_ready(rack, 2, false)
	check(world.state.rack_ready_count(rack) == 2, "Zwei Formen fertig nach %.1f s" % t)
	world.req_collect.rpc_id(1, rack)
	await wait(0.4)
	check((inv().stack as Array).size() == 2, "Zwei Ziegel auf einmal eingesammelt")
	await goto(Vector3(c0.x - 3.0, 0.1, c0.z - 3.0))
	# Werfen + Aufheben
	world.req_throw.rpc_id(1, me().global_position + Vector3(0, 1.6, 0), Vector3(1, 0.3, 0).normalized(), 0.6)
	await wait(0.5)
	check((inv().stack as Array).size() == 1 and world.state.loose.size() == 1, "Ziegel geworfen")
	await wait(3.0)
	var lid: int = world.state.loose.keys()[0]
	var lpos: Vector3 = world.loose_nodes[lid].global_position
	check(lpos.distance_to(me().global_position) > 2.5, "Geworfener Ziegel flog %.1f m" % lpos.distance_to(me().global_position))
	await goto(lpos + Vector3(-2.5, 0, 0))
	world.req_pickup.rpc_id(1, lid)
	await wait(0.4)
	check((inv().stack as Array).size() == 2 and world.state.loose.is_empty(), "Geworfenen Ziegel aufgehoben")
	await goto(Vector3(c0.x - 3.0, 0.1, c0.z - 3.0))
	# Seit 0.8.5: Spieler setzen auch auf Schicht 2, ohne dass Schicht 1 darunter fertig ist
	var upper := world.state.layout.cell_id(1, 0, 0)
	world.req_place.rpc_id(1, upper)
	await wait(0.4)
	check(world.state.placed[upper] != 0, "Ziegel auf Schicht 2 auch ohne fertige Schicht darunter gesetzt")
	world.req_place.rpc_id(1, 0)
	await wait(0.4)
	check(world.state.placed_count == 2 and (inv().stack as Array).size() == 1, "Belegte Zelle abgelehnt, Ziegel bleibt im Stapel")
	# Kiste
	var crate := _first("crate")
	await goto((world.state.objects[crate].pos as Vector3) + Vector3(0, 0.1, 2.5))
	world.req_store.rpc_id(1, crate)
	await wait(0.4)
	check((world.state.objects[crate].bricks as Array).size() == 1 and (inv().stack as Array).is_empty(), "Ziegel in Kiste gelagert")
	world.req_collect.rpc_id(1, crate)
	await wait(0.4)
	check((inv().stack as Array).size() == 1, "Ziegel aus Kiste genommen")
	# Fitnessstudio
	var bench := _first("hantelbank")
	await goto((world.state.objects[bench].pos as Vector3) + Vector3(0, 0.1, 2.5))
	for combo in [1, 2, 3]:
		world.req_train_hit.rpc_id(1, bench, combo)
		await wait(0.3)
	check(int(inv().str_xp) == 36 and int(inv().tut) & WorldState.TUT_TRAIN, "Kombo-Training: 6+12+18 = %d XP" % int(inv().str_xp))
	# Basar ohne Geld
	var coins_before := world.state.coins
	world.req_buy_upgrade.rpc_id(1, "pers", "handfaecher")
	await wait(0.4)
	check(world.state.pers_lvl(world.my_name(), "handfaecher") == 0 and world.state.coins == coins_before, "Basar: Kauf ohne genug Münzen abgelehnt")
	world.req_chat.rpc_id(1, "TEST_COINS")
	await wait(0.5)
	check(world.state.coins >= 2000, "Testmünzen erhalten (%d)" % world.state.coins)
	world.req_buy_upgrade.rpc_id(1, "pers", "handfaecher")
	world.req_buy_upgrade.rpc_id(1, "team", "sonnentrocknung")
	await wait(0.5)
	check(world.state.pers_lvl(world.my_name(), "handfaecher") == 1 and world.state.team_lvl("sonnentrocknung") == 1, "Basar: Handfächer und Trockenkunde gekauft")
	# Bauen mit dem Hammer
	var site := Vector3(20, 0, -78)
	await goto(site + Vector3(0, 0.1, -4))
	var n_racks: int = world.state.plans_bought.get("rack", 0)
	world.req_build.rpc_id(1, "rack", site, 0.0)
	await wait(0.4)
	check(int(world.state.plans_bought.get("rack", 0)) == int(n_racks) + 1, "Formgestell ×4 gebaut")
	world.req_build.rpc_id(1, "obelisk", Vector3(30, 0, -88), 0.0)
	await wait(0.4)
	var ob := _first("obelisk")
	check(ob >= 0, "Sonnensäule gebaut")
	world.req_build.rpc_id(1, "obelisk", Vector3(-30, 0, -88), 0.0)
	await wait(0.4)
	check(int(world.state.plans_bought.get("obelisk", 0)) == 1, "Nur ein Obelisk pro Team")
	world.req_chat.rpc_id(1, "TEST_MONUMENT")
	await wait(0.5)
	await goto((world.state.objects[ob].pos as Vector3) + Vector3(0, 0.1, 5.0))
	world.req_monument_add.rpc_id(1, ob)
	await wait(0.5)
	check(world.state.blessings.has("obelisk") and is_equal_approx(world.state.dry_mult(), 1.2 * 1.25), "Obelisk vollendet: Segen des Ra auf dem Client aktiv")
	check(is_equal_approx(float(world.state.blessings.obelisk), 1.0) and WorldState.blessing_text("obelisk", world.state.blessings.obelisk) == "Sonnengunst · Trocknet +25 %", "Segensstärke (Qualität ×1.0) auf dem Client: „Sonnengunst · Trocknet +25 %“")
	# 0.9.34: Gebetsmatten am Monument kaufen
	var coins_m := world.state.coins
	world.req_machine_upgrade.rpc_id(1, ob, "crew")
	await wait(0.5)
	check(int(world.state.objects[ob].up.crew) == 1 and world.state.coins == coins_m - 300 and MachineSim.slots(world.state.objects[ob]) == 3,
		"Gebetsmatte gekauft: 3 Matten am Obelisken, 300 aus der Teamkasse")
	# Polierstein
	world.req_chat.rpc_id(1, "TEST_POLISH")
	await wait(0.6)
	var ps := _first("polierstein")
	var kr := _first("karren")
	check(ps >= 0 and kr >= 0 and (inv().stack as Array).size() == 4, "Polierstein, Karren und 4 Testziegel vorhanden")
	await goto((world.state.objects[ps].pos as Vector3) + Vector3(0, 0.1, 2.4))
	world.req_polish_put.rpc_id(1, ps)
	await wait(0.4)
	check(int(world.state.objects[ps].mud) == 4 and (inv().stack as Array).is_empty(), "Alle 4 Lehmziegel auf den Polierstein gelegt")
	world.req_polish.rpc_id(1, ps, 10.0)
	await wait(0.3)
	check(int(world.state.objects[ps].pol) <= 1 and int(world.state.objects[ps].mud) >= 3, "Server begrenzt das Schrubben (%d poliert)" % int(world.state.objects[ps].pol))
	for i in 60:
		if int(world.state.objects[ps].pol) == 4:
			break
		world.req_polish.rpc_id(1, ps, 0.3)
		await wait(0.1)
	check(int(world.state.objects[ps].pol) == 4 and int(world.state.objects[ps].mud) == 0, "Alle 4 Ziegel poliert")
	world.req_polish_take.rpc_id(1, ps)
	await wait(0.4)
	check((inv().stack as Array).size() == 4 and int((inv().stack as Array)[-1]) == Cfg.MAT_POLISHED and int(world.state.objects[ps].pol) == 0, "4 polierte Ziegel genommen")
	# 0.9.44: Schnitz-Minispiel – Server nimmt das Ergebnis nur nach Beginn an und begrenzt es nach der Zeit
	world.req_chat.rpc_id(1, "TEST_CARVE")
	await wait(0.6)
	var rb := _first("schreiberbank")
	check(rb >= 0 and world.state.objects[rb].inp == [Cfg.MAT_GOLD], "Ritzbank mit goldenem Ziegel steht")
	await goto((world.state.objects[rb].pos as Vector3) + Vector3(0, 0.1, 2.4))
	# 0.9.45: alle 4 polierten aus der Hand ins Eingangsfach, dann einzeln zurücknehmen
	world.req_polish_put.rpc_id(1, rb)
	await wait(0.4)
	check((world.state.objects[rb].inp as Array).size() == 5 and (inv().stack as Array).is_empty(), "Ritzbank: 4 Ziegel auf einmal ins Eingangsfach (5 / 6)")
	for i in 4:
		world.req_polish_take.rpc_id(1, rb)
	await wait(0.5)
	check((inv().stack as Array).size() == 4 and world.state.objects[rb].inp == [Cfg.MAT_GOLD], "Ritzbank: 4 Ziegel einzeln zurückgenommen, der vorderste bleibt")
	world.req_carve.rpc_id(1, rb, 1.0)
	await wait(0.4)
	check(world.state.objects[rb].inp == [Cfg.MAT_GOLD], "Ohne Beginn nimmt der Server kein Schnitzergebnis an")
	world.req_carve_begin.rpc_id(1, rb)
	await wait(2.0)
	world.req_carve.rpc_id(1, rb, 1.0)
	await wait(0.4)
	var cb := int((world.state.objects[rb].out as Array).back()) if not (world.state.objects[rb].out as Array).is_empty() else 0
	check(Cfg.is_carved(cb) and Cfg.base_of(cb) == Cfg.MAT_GOLD and Cfg.carve_quality(cb) <= 0.4,
		"Server begrenzt die Schnitzqualität nach der Zeit (%d %% nach gut 2 s)" % int(Cfg.carve_quality(cb) * 100.0))
	# Königlicher Karren
	var kpos: Vector3 = world.state.objects[kr].pos
	await goto(kpos + Vector3(0, 0.1, 3.0))
	world.req_trolley_load.rpc_id(1, kr)
	await wait(0.4)
	check((world.state.objects[kr].bricks as Array).size() == 4 and (inv().stack as Array).is_empty(), "4 Ziegel in den Karren geladen")
	world.req_trolley_grab.rpc_id(1, kr)
	await wait(0.4)
	check(str(world.state.objects[kr].pusher) == world.my_name(), "Karren wird geschoben")
	var c2 := world.state.layout.id_center(world.state.layout.cell_id(0, 2, 0))
	me().global_position = Vector3(c2.x - 1.0, 0.1, c2.z - 5.0)
	me().rotation.y = 0.0
	me()._yaw = 0.0
	await wait(1.2)
	var moved: float = (world.state.objects[kr].pos as Vector3).distance_to(kpos)
	check(moved > 5.0, "Karren folgt dem Schieber (%.0f m, auf dem Client sichtbar)" % moved)
	var placed_before := world.state.placed_count
	world.req_place.rpc_id(1, world.state.layout.cell_id(0, 2, 0))
	await wait(0.4)
	check(world.state.placed_count == placed_before + 1 and (world.state.objects[kr].bricks as Array).size() == 3, "Ziegel direkt aus dem Karren gesetzt")
	world.req_trolley_grab.rpc_id(1, -1)
	await wait(0.4)
	check(str(world.state.objects[kr].pusher) == "", "Karren losgelassen")
	await _shabti_run()
	await _belt_run()
	await _power_run()
	await _refine_run()
	await _gold_run()
	await _dredge_run()
	await _upgrade098_run()
	await _station_run()
	await _trader_run()
	await _reroll_run()
	await _fun_run()
	await _herd_run()
	await _litter_run()
	await _ramp_run()
	await _crown_run()
	await _deck_run()
	await _carry_lift_run()
	await _plans_menu_run()
	await _console_run()
	await _pack_run()
	world.req_chat.rpc_id(1, "Hallo vom Testclient")
	await wait(0.5)
	print("CLIENT_HASH %d placed=%d coins=%d fails=%d" % [world.state.state_hash(), world.state.placed_count, world.state.coins, _fails])
	await wait(0.5)
	get_tree().quit(1 if _fails > 0 else 0)

## Nur für den Test: Host gibt auf Chat-Befehl Münzen bzw. füllt das Monument bis auf einen Ziegel.
func _host_test_hooks(sender: String, text: String, _c: Color) -> void:
	if not world.is_server() or sender == "":
		return
	if text == "TEST_CONSOLE_ON":
		world.set_console(true)
	elif text == "TEST_CONSOLE_OFF":
		world.set_console(false)
	elif text == "TEST_CONSOLE_HOST":
		# 0.9.11: Der Host darf die Konsole auch benutzen, wenn sie für Gäste aus ist
		if not world.console_on:
			world.req_console("geld 321")
	elif text == "TEST_COINS":
		world.state.coins += 2000
		world.ev_coins.rpc(world.state.coins)
	elif text == "TEST_GOLDEN":
		# 0.9.8: in der ersten Form liegt ein goldener Ziegel (wie nach dem Trocknen mit Glück)
		var rk := -1
		for k in world.state.objects:
			if world.state.objects[k].type == "rack":
				rk = k
				break
		var m: Dictionary = world.state.objects[rk].molds[0]
		m.state = WorldState.MOLD_READY
		m.clay = Cfg.MOLD_CLAY_G
		m.t_left = 0.0
		m["gold"] = true
		world.state.golden_caught.append(rk)
		world._send_obj(rk)
		var gp2 := world.state.ensure_player(sender)
		gp2.stack = []
		world._send_inv(sender)
	elif text == "TEST_STACK_CLEAR":
		world.state.ensure_player(sender).stack = []
		world._send_inv(sender)
	elif text == "TEST_LITTER":
		# vier neue Shabti als Träger an die erste Sänfte, direkt an ihre Plätze
		var lit := -1
		for oid in world.state.objects:
			if world.state.objects[oid].type == "saenfte":
				lit = oid
		if lit >= 0:
			ShabtiSim.refresh_offers(world.state)
			for i in Cfg.LITTER_BEARERS:
				var sid := ShabtiSim.buy(world.state, 0, ShabtiSim.litter_spot(world.state.objects[lit], i))
				world.state.shabti[sid].job = lit
				world.ev_shabti_add.rpc(sid, world.state.shabti[sid], world.state.coins, world.state.offers)
	elif text == "TEST_SHIP_HOLD":
		world._ship_t = -600.0   # Mutterschiff wartet (nach der Krönung holt es sonst laufend Dinge ab)
	elif text == "TEST_SHIP_GO":
		world._ship_t = 0.0
	elif text == "TEST_POLISH":
		for t in [["polierstein", Vector3(24, 0, -92)], ["karren", Vector3(-28, 0, -78)]]:
			var oid := world.state.add_object(t[0], t[1], 0.0)
			world.ev_obj_add.rpc(oid, world.state.objects[oid], world.state.coins, world.state.plans_bought)
		for id in world.roster:
			if world.roster[id].name == sender:
				world.state.ensure_player(sender).stack = [1, 1, 1, 1]
				world.state.ensure_player(sender).strength = maxi(1, int(world.state.ensure_player(sender).strength))   # 0.9.102: Stapel 3 + Stärke, Stärke 1 = 4 Ziegel
				world._send_inv(sender)
	elif text == "TEST_PAN":
		# 0.9.47: 6 Goldsplitter in die erste Waschpfanne – ein Band soll sie zur Goldtruhe fahren
		for oid in world.state.objects:
			if world.state.objects[oid].type == "siebschale":
				world.state.objects[oid].pan = 6
				world._send_obj(oid)
				break
	elif text == "TEST_CARVE":
		var rb := world.state.add_object("schreiberbank", Vector3(34, 0, -92), 0.0)
		world.state.objects[rb].inp = [Cfg.MAT_GOLD]
		world.ev_obj_add.rpc(rb, world.state.objects[rb], world.state.coins, world.state.plans_bought)
	elif text == "TEST_PWORKER":
		# freien Shabti an den Polierstein stellen (Arbeitsplatz und Blickrichtung kommen vom Server)
		var pst := -1
		for oid in world.state.objects:
			if world.state.objects[oid].type == "polierstein":
				pst = oid
		for s in world.state.shabti:
			var sh: Dictionary = world.state.shabti[s]
			if pst >= 0 and int(sh.job) < 0 and str(sh.carried_by) == "" and str(sh.get("conga", "")) == "":
				sh.job = pst
				sh.pos = (world.state.objects[pst].pos as Vector3) + Vector3(0, 0, 3)
				world.ev_shabti.rpc(s, sh)
				break
	elif text == "TEST_NAP":
		# 0.9.19: alle arbeitenden Shabti nicken beim nächsten Schritt ein
		for s in world.state.shabti:
			if int(world.state.shabti[s].job) >= 0:
				world.state.shabti[s].awake = 1e6
	elif text == "TEST_SHABTI":
		world.state.coins += 5000
		var lay := world.state.layout
		var n := 0
		for z in range(10, lay.side(0)):
			for x in lay.side(0):
				var cell := lay.cell_id(0, x, z)
				if world.state.placed[cell] == 0 and n < Cfg.SHABTI_MARKET_UNLOCK:
					world.state.apply_place(cell, 1)
					world.ev_placed.rpc(cell, 1, world.state.coins, 0)
					n += 1
		var edge := lay.center.z - lay.base_side * Cfg.BRICK * 0.5
		var cr := world.state.add_object("crate", Vector3(-6.0, 0, edge - 4.0), 0.0)
		world.state.objects[cr].bricks = [1, 1, 1, 1, 1, 1]
		world.ev_obj_add.rpc(cr, world.state.objects[cr], world.state.coins, world.state.plans_bought)
		world.ev_coins.rpc(world.state.coins)
	elif text == "TEST_BELT":
		world.state.coins += 3000
		var lay2 := world.state.layout
		for z in range(10, lay2.side(0)):
			for x in lay2.side(0):
				var cell := lay2.cell_id(0, x, z)
				if world.state.placed[cell] == 0 and world.state.placed_count < 1300:
					world.state.apply_place(cell, 1)
					world.ev_placed.rpc(cell, 1, world.state.coins, 0)
		world.ev_coins.rpc(world.state.coins)
		world.state.ensure_player(sender).stack = [1, 1]
		world._send_inv(sender)
	elif text == "TEST_POWER":
		world.state.coins += 8000
		var lay3 := world.state.layout
		for l in 2:
			for z in lay3.side(l):
				for x in lay3.side(l):
					var cell := lay3.cell_id(l, x, z)
					if world.state.placed_count < 3600 and world.state.can_place(cell, true):
						world.state.apply_place(cell, 1)
						world.ev_placed.rpc(cell, 1, world.state.coins, 0)
		world.ev_coins.rpc(world.state.coins)
	elif text == "TEST_REFINE":
		world.state.coins += 6000
		world.ev_coins.rpc(world.state.coins)
		world.state.ensure_player(sender).stack = [1, 1, 1, 1]
		world._send_inv(sender)
	elif text == "TEST_GOLD":
		world.state.coins += 5000
		var lay4 := world.state.layout
		for l in 3:
			for z in lay4.side(l):
				for x in lay4.side(l):
					var cell := lay4.cell_id(l, x, z)
					if world.state.placed_count < 5002 and world.state.can_place(cell, true):
						world.state.apply_place(cell, 1)
						world.ev_placed.rpc(cell, 1, world.state.coins, 0)
		world.ev_coins.rpc(world.state.coins)
		var gp := world.state.ensure_player(sender)
		gp.bowl = 3000
		gp.stack = [1]
		world._send_inv(sender)
	elif text == "TEST_DREDGE":
		# 0.9.12: 6.000 Ziegel für den Lehmbagger und Geld für Bau und Upgrade
		world.state.coins += 12000
		var lay5 := world.state.layout
		for l in 5:
			for z in lay5.side(l):
				for x in lay5.side(l):
					var cell := lay5.cell_id(l, x, z)
					if world.state.placed_count < 6000 and world.state.can_place(cell, true):
						world.state.apply_place(cell, 1)
						world.ev_placed.rpc(cell, 1, world.state.coins, 0)
		world.ev_coins.rpc(world.state.coins)
	elif text == "TEST_TRADER":
		world.state.coins += 10000
		world.ev_coins.rpc(world.state.coins)
		if not bool(world.state.trader.here):
			world.state.trader.t = 0.05
		world.state.forced_offers = ["segen_thoth", "sonnenobelisk", "goldhandschuhe"]   # 0.9.17: sonst zufällig; 0.9.115 Schreiber-Segen statt Sonnenkalender (der braucht jetzt Lehmziegel)
		var tp := world.state.ensure_player(sender)
		tp.stack = [Cfg.MAT_GOLD, Cfg.MAT_GOLD]
		world._send_inv(sender)
	elif text == "TEST_SWAP":
		# 0.9.67: Shabti in die Arme des Gasts, Shabti-Tausch als angenommene Karte
		var sp := world.state.ensure_player(sender)
		ShabtiSim.refresh_offers(world.state)   # Platz 0 kann schon verkauft sein
		var sid := ShabtiSim.buy(world.state, 0, WorldState.KAI_POS)
		world.state.shabti[sid].carried_by = sender
		(sp.carried as Array).append(sid)
		world.ev_shabti_add.rpc(sid, world.state.shabti[sid], world.state.coins, world.state.offers)
		world._send_inv(sender)
		world.state.trader.merge({"here": true, "t": Cfg.TRADER_ORDER_STAY, "offers": [{"id": "shabti_tausch", "coins": 1300, "need": {"shabti": 1}}], "active": 0, "got": {}}, true)
		world.ev_trader.rpc(world.state.trader)
	elif text == "TEST_FAVOR":
		world.state.trader_grant("segen_haendler")
		world.ev_trader_reward.rpc("segen_haendler", world.state.trader_perks())
	elif text == "TEST_FINISH":
		# Alles außer der Spitze setzen (auch unter Gebäuden), Host-Spieler auf den Gipfel stellen
		var ws := world.state
		# 0.9.20: 30 geschnitzte Ziegel um eine Ecke auf Schicht 6 → Zierband auf der Tafel
		var r5 := Prestige.ring_ids(ws.layout, 5)
		for k in range(25, 55):
			if int(ws.placed[r5[k]]) == 0:
				ws.apply_place(r5[k], Cfg.MAT_CARVED)
		for id in ws.layout.total:
			if int(ws.placed[id]) == 0 and id != ws.capstone_id():
				ws.apply_place(id, Cfg.MAT_GLAZED)
		var fp := ws.ensure_player(sender)
		fp.stack = [Cfg.MAT_GOLD]
		var hp := world.player_node(1)
		if hp:
			hp.global_position = ws.layout.id_center(ws.capstone_id()) + Vector3(2.5, -Cfg.BRICK * 0.5 + 0.2, 0)
		world.pyramid.setup(ws.layout, ws.placed, ws.layer_counts)
		world.ev_snapshot.rpc(ws.to_dict(), world.roster)
	elif text == "TEST_PACK":
		# Alles außer einem Gebäude hochbeamen (das letzte holt der Client selbst)
		var guard := 0
		while world.state.packup_things() > 1 and guard < 5000:
			guard += 1
			var nx := world.state.packup_next()
			world._beam(str(nx[0]), int(nx[1]))
		# 0.9.18: Das Mutterschiff beamt sonst alle SHIP_BEAM_INTERVAL Sekunden selbst – je nach Takt holte es das
		# letzte Ding, bevor der Gast nachsehen konnte (Zeitrennen im Test). 30 s Pause reichen für den Gast-Teil.
		world._ship_t = -30.0
	elif text == "TEST_BELLY":
		world.state.ensure_player(sender).belly = []   # 0.9.18: Bauch leeren, damit der Gast noch trinken kann
		world._send_inv(sender)
	elif text == "TEST_TRIP":
		for sid in world.state.shabti:   # 0.9.23: ersten Shabti stolpern lassen
			var sh: Dictionary = world.state.shabti[sid]
			sh.nap_until = world.state.play_time + Cfg.SHABTI_STUMBLE_TIME
			sh.status = "Gestolpert – der Korb ist umgekippt"
			sh.pose = "trip"
			world.ev_shabti.rpc(sid, sh)
			break
	elif text == "TEST_CRATE1":
		var hid := world.state.held_of(sender)   # 0.9.21: Kiste in der Hand auf eine Flasche setzen
		if hid >= 0:
			world.state.held[hid].o.left = 1
			world.ev_held_obj.rpc(hid, world.state.held[hid].o)
	elif text == "TEST_MONUMENT":
		for oid in world.state.objects:
			if world.state.objects[oid].type == "obelisk":
				world.state.objects[oid].filled = int(Cfg.PLANS.obelisk.need) - 1
				world.state.objects[oid].qsum = float(Cfg.PLANS.obelisk.need) - 1.0
				world._send_obj(oid)

func _shabti_run() -> void:
	var market := _first("schabti_markt")
	var mpos: Vector3 = world.state.objects[market].pos
	await goto(mpos + Vector3(-3.0, 0.1, 0))
	world.req_shabti_buy.rpc_id(1, 0)
	await wait(0.4)
	check(world.state.shabti.is_empty(), "Shabti-Markt vor 400 Ziegeln geschlossen")
	world.req_chat.rpc_id(1, "TEST_SHABTI")
	await wait(1.0)
	check(world.state.placed_count >= Cfg.SHABTI_MARKET_UNLOCK and world.state.offers.size() == 3, "Markt offen, 3 Angebote auf dem Client (%d Ziegel)" % world.state.placed_count)
	var price := int(world.state.offers[0].price)
	var tier1 := int(world.state.offers[1].tier)
	var coins0 := world.state.coins
	world.req_shabti_buy.rpc_id(1, 0)
	await wait(0.5)
	check(world.state.shabti.size() == 1 and world.state.coins == coins0 - price and world.shabti_views.size() == 1,
		"Shabti gekauft (-%d), Figur angelegt [n=%d coins %d→%d views=%d]" % [price, world.state.shabti.size(), coins0, world.state.coins, world.shabti_views.size()])
	var sid: int = world.state.shabti.keys()[0]
	# 0.9.35: gleich in den Armen, Platz verkauft, Preise +18 %, #1 mit Käufer [V v2 0:10:27]
	check((inv().get("carried", []) as Array).size() == 1 and str(world.state.shabti[sid].carried_by) == world.my_name() \
		and not world.shabti_views[sid].visible, "Gekaufter Shabti liegt sofort in den Armen")
	check(ShabtiSim.is_sold(world.state.offers[0]) and str(world.state.offers[0].by) == world.my_name() and world.state.shabti_bought == 1
		and int(world.state.offers[1].price) == int(round(Cfg.SHABTI_BASE_PRICE[tier1] * Cfg.SHABTI_PRICE_GROWTH)),
		"Platz bleibt verkauft, die anderen Angebote kosten 18 % mehr (beim Gast)")
	check(int(world.state.shabti[sid].no) == 1 and str(world.state.shabti[sid].by) == world.my_name() and int(world.state.shabti[sid].paid) == price,
		"Profil: #1, Käufer und Preis gespeichert")
	world.req_shabti_buy.rpc_id(1, 0)
	await wait(0.4)
	check(world.state.shabti.size() == 1, "Verkauften Platz kann man nicht noch einmal kaufen")
	world.req_shabti_rename.rpc_id(1, sid, "  Nebka der Starke  ")
	await wait(0.4)
	check(str(world.state.shabti[sid].name) == "Nebka der Starke" and world.shabti_views[sid].data.name == "Nebka der Starke", "Shabti umbenannt, beim Gast angekommen")
	world.req_shabti_drop.rpc_id(1, mpos + Vector3(-3.0, 0, 0))
	await wait(0.4)
	# Arbeitsposten an der Pyramide bauen
	var edge := world.state.layout.center.z - world.state.layout.base_side * Cfg.BRICK * 0.5
	var post_pos := Vector3(-10.0, 0, edge - 2.5)
	await goto(post_pos + Vector3(0, 0.1, -4))
	world.req_build.rpc_id(1, "arbeitsposten", post_pos, 0.0)
	await wait(0.5)
	var post := _first("arbeitsposten")
	check(post >= 0 and str(world.state.objects[post].mode) == "schleppen", "Arbeitsposten gebaut (Modus Schleppen)")
	world.req_post_mode.rpc_id(1, post)
	await wait(0.4)
	check(str(world.state.objects[post].mode) == "schlammen", "E: Schleppen → Schlammen")
	world.req_post_mode.rpc_id(1, post)
	await wait(0.4)
	check(str(world.state.objects[post].mode) == "bauen", "E: Schlammen → Bauen")
	# 0.9.52: Arbeitsradius 14 → 18 m für 300 [V vG 0:41:01]
	world.req_chat.rpc_id(1, "TEST_COINS")
	await wait(0.4)
	var cp := world.state.coins
	check(is_equal_approx(ShabtiSim.post_range(world.state.objects[post]), 6.0), "Neuer Arbeitsposten: Arbeitsbereich 6 m beim Gast [V]")
	world.req_post_area.rpc_id(1, post, 99.0)   # voller Radius, damit der Upgrade-Schritt sichtbar wird
	world.req_machine_upgrade.rpc_id(1, post, "radius")
	await wait(0.6)
	world.req_post_area.rpc_id(1, post, 99.0)
	await wait(0.4)
	check(is_equal_approx(ShabtiSim.post_range(world.state.objects[post]), 18.0) and world.state.coins == cp - 300,
		"Arbeitsposten-Radius aufgerüstet: Gast sieht 18 m, Teamkasse −300 (%d)" % (cp - world.state.coins))
	# 0.9.54: Regler Arbeitsbereich [V] – Server begrenzt auf 4 m bis Radius
	world.req_post_area.rpc_id(1, post, 2.0)
	await wait(0.4)
	var a_lo := ShabtiSim.post_range(world.state.objects[post])
	world.req_post_area.rpc_id(1, post, 99.0)
	await wait(0.4)
	check(is_equal_approx(a_lo, 4.0) and is_equal_approx(ShabtiSim.post_range(world.state.objects[post]), 18.0),
		"Arbeitsbereich-Regler: 2 m → 4 m, 99 m → 18 m (%.0f)" % a_lo)
	# Shabti aufheben und zuweisen
	await goto((world.state.shabti[sid].pos as Vector3) + Vector3(0, 0.1, 1.5))
	world.req_shabti_pick.rpc_id(1, sid)
	await wait(0.4)
	check((inv().get("carried", []) as Array).size() == 1 and str(world.state.shabti[sid].carried_by) == world.my_name() \
		and not world.shabti_views[sid].visible, "Shabti aufgehoben (wird als Figur getragen)")
	await goto(post_pos + Vector3(0, 0.1, -2.5))
	world.req_shabti_assign.rpc_id(1, post)
	await wait(0.4)
	check(int(world.state.shabti[sid].job) == post and (inv().carried as Array).is_empty(), "Shabti an den Arbeitsposten gesetzt")
	var placed0 := world.state.placed_count
	var saw_bow := false   # 0.9.28: Arbeitsbewegung beim Setzen kommt beim Gast an
	var t_end := Time.get_ticks_msec() + 14000   # jedes Bild prüfen: die Beuge ist kürzer als 0,5 s (EXE-Test 0.9.55)
	while Time.get_ticks_msec() < t_end:
		await get_tree().process_frame
		if world.shabti_views.has(sid) and str(world.shabti_views[sid].data.get("act", "")) == "bow":
			saw_bow = true
	check(saw_bow, "Shabti beugt sich beim Setzen auch beim Gast (Arbeitsbewegung bow)")
	var built := world.state.placed_count - placed0
	check(built >= 3, "Shabti baut selbstständig %d Ziegel aus der Kiste, auf dem Client sichtbar" % built)
	check(world.shabti_views[sid].position.distance_to(post_pos) < 14.0 and str(world.state.shabti[sid].status) != "", "Shabti-Position und Status synchronisiert (%s)" % world.state.shabti[sid].status)
	# 0.9.19: Nickerchen kommt beim Gast an und endet wieder
	world.req_chat.rpc_id(1, "TEST_NAP")
	await wait(0.6)
	check(str(world.state.shabti[sid].status).contains("eingenickt") and ShabtiSim.paused(world.state, world.state.shabti[sid]),
		"Shabti nickt ein, der Gast sieht es (%s)" % world.state.shabti[sid].status)
	check(str(world.shabti_views[sid].data.get("act", "")) == "" and ShabtiView.work_act(world.shabti_views[sid].data, false) == "",
		"Eingenickt: keine Arbeitsbewegung beim Gast")
	await wait(Cfg.SHABTI_NAP_TIME + 1.0)
	check(not str(world.state.shabti[sid].status).contains("eingenickt"), "Nach dem Nickerchen arbeitet er weiter (%s)" % world.state.shabti[sid].status)
	# wieder aufheben und absetzen
	await goto((world.state.shabti[sid].pos as Vector3) + Vector3(0, 0.6, 1.2))
	world.req_shabti_pick.rpc_id(1, sid)
	await wait(0.4)
	var drop := me().global_position + Vector3(1, 0, 0)
	world.req_shabti_drop.rpc_id(1, drop)
	await wait(0.4)
	check(int(world.state.shabti[sid].job) == -1 and str(world.state.shabti[sid].carried_by) == "", "Shabti abgesetzt, ohne Job")
	# Peitsche des Aufsehers und Zurufe
	await wait(0.5)
	var shp: Vector3 = world.state.shabti[sid].pos
	var dir := shp - me().global_position
	world.req_whip.rpc_id(1, me().global_position + Vector3(0, 1.6, 0), dir.normalized())
	await wait(0.4)
	check(float(world.state.shabti[sid].get("whip_until", 0.0)) <= world.state.play_time, "Ohne gekaufte Peitsche knallt nichts")
	var coins_w := world.state.coins
	world.req_buy_plan.rpc_id(1, "peitsche")
	await wait(0.5)
	check(world.state.has_whip(me().player_name) and world.state.coins == coins_w - Cfg.plan_price("peitsche", 0), "Eigene Peitsche gekauft (Teamkasse)")
	await wait(Cfg.WHIP_COOLDOWN)
	var got := []
	world.whipped.connect(func(peer, sids): got.append([peer, sids]), CONNECT_ONE_SHOT)
	world.req_whip.rpc_id(1, me().global_position + Vector3(0, 1.6, 0), dir.normalized())
	await wait(0.5)
	check(got.size() == 1 and sid in (got[0][1] as Array) and float(world.state.shabti[sid].get("whip_until", 0.0)) > world.state.play_time,
		"Peitsche knallt: Shabti angetrieben, auf dem Client sichtbar")
	check(world.shabti_views[sid].has_node("Bubble"), "Shabti antwortet mit Sprechblase")
	# 0.9.23: Haltung nach dem Stolpern kommt beim Gast an, die Figur kippt
	world.req_chat.rpc_id(1, "TEST_TRIP")
	await wait(0.8)
	check(str(world.shabti_views[sid].data.get("pose", "")) == "trip" and world.shabti_views[sid]._fig.rotation.x > 0.8,
		"Gestolperter Shabti liegt auch beim Gast (Haltung %s, Neigung %.2f)" % [str(world.shabti_views[sid].data.get("pose", "")), world.shabti_views[sid]._fig.rotation.x])
	await wait(1.0)
	world.req_shout.rpc_id(1, 2)
	await wait(0.4)
	check(me().has_node("Bubble") and (me().get_node("Bubble") as Label3D).text == Cfg.SHOUT_LINES[2], "Zuruf erscheint als Sprechblase über dem Aufseher")

func _belt_run() -> void:
	world.req_chat.rpc_id(1, "TEST_BELT")
	await wait(1.0)
	check(world.state.placed_count >= 1000 and (inv().stack as Array).size() == 2, "Testziegel und 1.300 Ziegel für die Freischaltungen")
	var a := BeltSim.key(-20, -27, 0)
	var b := BeltSim.key(-16, -27, 0)
	await goto(BeltSim.tile_center(world.state, a) + Vector3(0, 0.1, -3.0))
	var coins0 := world.state.coins
	world.req_belt_line.rpc_id(1, "schilfband", a, b, 1)
	await wait(0.5)
	check(world.state.belts.size() == 5 and world.state.coins == coins0 - 15 and world.belts.tiles.size() == 5, "Binsenband ×5 verlegt (-15), auf dem Client sichtbar")
	world.req_build.rpc_id(1, "crate", BeltSim.tile_center(world.state, BeltSim.key(-15, -27, 0)) + Vector3(0.4, 0, 0.3), 0.0)
	await wait(0.5)
	var cr := -1
	for oid in world.state.objects:
		var o: Dictionary = world.state.objects[oid]
		if o.type == "crate" and BeltSim.world_to_tile(world.state, o.pos) == BeltSim.key(-15, -27, 0):
			cr = oid
	check(cr >= 0, "Ziegelkiste am Bandende eingerastet")
	world.req_belt_put.rpc_id(1, a)
	await wait(1.2)
	world.req_belt_put.rpc_id(1, a)
	await wait(0.6)
	check((inv().stack as Array).is_empty() and BeltSim.item_count(world.state) >= 1, "Ziegel auf das Band gelegt, Client sieht sie fahren (%d)" % BeltSim.item_count(world.state))
	await wait(10.0)
	check(cr >= 0 and (world.state.objects[cr].bricks as Array).size() == 2 and BeltSim.item_count(world.state) == 0, "Band hat beide Ziegel in die Kiste gebracht")
	var sk := BeltSim.key(-20, -25, 0)
	world.req_belt_line.rpc_id(1, "sortierer", sk, sk, 0)
	await wait(0.4)
	world.req_sorter_rule.rpc_id(1, sk, Cfg.MAT_POLISHED)
	await wait(0.4)
	check(world.state.belts.has(sk) and int(world.state.belts[sk].rule.get(str(Cfg.MAT_POLISHED), 0)) == 1, "Sortierer gebaut und auf 'polierte → links' gestellt")
	var c1 := world.state.coins
	world.req_belt_remove.rpc_id(1, b)
	await wait(0.4)
	check(not world.state.belts.has(b) and world.state.coins == c1 + 3, "Band entfernt (+3 zurück)")
	var lpos := Vector3(-35, 0, -78)
	await goto(lpos + Vector3(0, 0.1, 5))
	world.req_build.rpc_id(1, "lager", lpos, 0.0)
	await wait(0.5)
	check(_first("lager") >= 0, "Ziegelspeicher gebaut")
	# 0.9.31: Upgrade-Reihe am Ziegelspeicher [V 400 → 1.000 für 800]
	var lg := _first("lager")
	var c2 := world.state.coins
	world.req_machine_upgrade.rpc_id(1, lg, "cap")
	await wait(0.6)
	check(lg >= 0 and BeltSim.cap_of("lager", world.state.objects[lg]) == 1000 and world.state.coins == c2 - 800,
		"Ziegelspeicher aufgerüstet: Gast sieht 1.000 Plätze, Teamkasse −800 (%d)" % (c2 - world.state.coins))

func _power_run() -> void:
	world.req_chat.rpc_id(1, "TEST_POWER")
	for i in 40:
		await wait(0.25)
		if world.state.placed_count >= 3600:
			break
	check(world.state.placed_count >= 3600, "3.600 Ziegel für die Antriebs-Freischaltungen (%d)" % world.state.placed_count)
	await wait(1.5)   # Tausende ev_placed belegen die Leitung; Positionspakete brauchen danach etwas
	var j := -40
	var kt := BeltSim.key(-30, j, 0)
	await goto(BeltSim.tile_center(world.state, kt) + Vector3(2.0, 0.1, 3.5))
	world.req_build.rpc_id(1, "handkurbel", BeltSim.tile_center(world.state, kt), 0.0)
	world.req_shaft_line.rpc_id(1, "welle", BeltSim.key(-29, j, 0), BeltSim.key(-27, j, 0), 1)
	world.req_build.rpc_id(1, "schlammrad", BeltSim.tile_center(world.state, BeltSim.key(-26, j, 0)), 0.0)
	world.req_build.rpc_id(1, "rack", BeltSim.tile_center(world.state, BeltSim.key(-26, j + 1, 0)) + Vector3(0, 0, 1.2), 0.0)
	await wait(0.8)
	var crank := -1
	var wheel := -1
	var rack := -1
	for oid in world.state.objects:
		var o: Dictionary = world.state.objects[oid]
		match str(o.type):
			"handkurbel": crank = oid
			"schlammrad": wheel = oid
			"rack":
				if (o.pos as Vector3).distance_to(BeltSim.tile_center(world.state, BeltSim.key(-26, j + 1, 0))) < 2.0:
					rack = oid
	check(crank >= 0 and wheel >= 0 and rack >= 0 and world.state.shafts.size() == 3 and world.power_view.pieces.size() == 3,
		"Handkurbel, 3 Wellen, Schlammschöpfrad und Regal gebaut, Wellen auf dem Client sichtbar [%d %d %d %d]" % [crank, wheel, rack, world.state.shafts.size()])
	if crank < 0 or wheel < 0 or rack < 0:
		return
	await wait(0.5)
	check(PowerSim.rpm_of(world.state, wheel) == 0.0, "Ohne Kurbeln steht alles still")
	for i in 40:
		world.req_crank.rpc_id(1, crank)
		await wait(0.25)
	var pw: Array = world.state.power.get("o", {}).get(wheel, [0, 0, 0, 0])
	check(absf(float(pw[0]) - 8.0) < 0.01 and absf(float(pw[1]) - 48.0) < 0.01, "Kurbeln: Client sieht 8 U/min, 48 von 64 Belastung")
	var poured := 0
	for m in world.state.objects[rack].molds:
		if int(m.state) != WorldState.MOLD_EMPTY or int(m.clay) > 0:
			poured += 1
	check(poured >= 1, "Schlammschöpfrad hat Lehm in die Formen geschleudert (%d)" % poured)
	# 0.9.22: selbst im Schlammrad laufen (E) und Upgrade kaufen (F)
	world.req_crank.rpc_id(1, wheel)
	await wait(0.6)
	check(float(world.state.objects[wheel].get("crank_until", 0.0)) > world.state.play_time - 1.0 and absf(float(world.state.objects[wheel].get("dv", 0.0)) - 2.5) < 0.01,
		"Gast läuft im Schlammrad: Läufer-Faktor ×2,5 kommt an (%s)" % str(world.state.objects[wheel].get("dv", 0.0)))
	check(world.state.objects[wheel].has("up") and "Läufer" in str(PowerSim.dredger_lines(world.state, wheel)), "Schlammrad hat Upgrades und Läufer-Zeile beim Gast")
	var mid := BeltSim.key(-28, j, 0)
	world.req_shaft_remove.rpc_id(1, mid)
	await wait(0.3)
	world.req_shaft_line.rpc_id(1, "tempo", mid, mid, 1)
	for i in 8:
		world.req_crank.rpc_id(1, crank)
		await wait(0.25)
	pw = world.state.power.get("o", {}).get(wheel, [0, 0, 0, 0])
	check(world.state.shafts.has(mid) and world.state.shafts[mid].t == "tempo" and int(pw[3]) == 1, "Übersetzungsrad ×2 → überlastet, gestoppt")
	world.req_gear_ratio.rpc_id(1, mid, 0.5)
	for i in 8:
		world.req_crank.rpc_id(1, crank)
		await wait(0.25)
	pw = world.state.power.get("o", {}).get(wheel, [0, 0, 0, 0])
	check(absf(float(world.state.shafts[mid].r) - 0.5) < 0.001 and absf(float(pw[0]) - 4.0) < 0.01, "Drehzahlräder auf ÷2: läuft wieder mit 4 U/min")

func _refine_run() -> void:
	world.req_chat.rpc_id(1, "TEST_REFINE")
	await wait(0.6)
	var kt := BeltSim.key(-20, -34, 0)
	var pos := BeltSim.tile_center(world.state, kt)
	await goto(pos + Vector3(0, 0.1, 3.0))
	world.req_build.rpc_id(1, "polierrad", pos, 0.0)
	await wait(0.6)
	var rad := -1
	for oid in world.state.objects:
		if world.state.objects[oid].type == "polierrad":
			rad = oid
	check(rad >= 0 and world.views.has(rad), "Schleifrad gebaut und auf dem Client sichtbar")
	if rad < 0:
		return
	world.req_machine.rpc_id(1, rad)
	await wait(0.5)
	var pinv := inv()
	check((world.state.objects[rad].inp as Array).size() == 4 and (pinv.stack as Array).is_empty(), "Linksklick legt 4 Lehmziegel in den Eingang")
	var coins := world.state.coins
	world.req_machine_upgrade.rpc_id(1, rad, "crew")
	await wait(0.5)
	check(int(world.state.objects[rad].up.crew) == 1 and world.state.coins == coins - 2500, "Mannschaft-Upgrade aus der Teamkasse (-2.500)")
	# Ohne Mannschaft passiert nichts; ein Shabti an die Speichen
	var sid := -1
	for s in world.state.shabti:
		sid = s
	if sid >= 0:
		await goto(world.state.shabti[sid].pos + Vector3(1.0, 0.1, 0))
		world.req_shabti_pick.rpc_id(1, sid)
		await wait(0.4)
		await goto(pos + Vector3(0, 0.1, 2.5))
		world.req_shabti_assign.rpc_id(1, rad)
		for i in 30:
			await wait(0.3)
			if (world.state.objects[rad].out as Array).size() >= 1:
				break
	check((world.state.objects[rad].out as Array).size() >= 1, "Shabti schiebt, Schleifrad poliert (%d fertig)" % (world.state.objects[rad].out as Array).size())
	await goto(pos + Vector3(0, 0.1, 2.5))
	world.req_machine.rpc_id(1, rad)
	await wait(0.5)
	check((inv().stack as Array).size() >= 1 and int(inv().stack[0]) == Cfg.MAT_POLISHED, "Polierte Ziegel mit Linksklick entnommen")

## 0.9.12: Lehmbagger (Original: Tonschöpfer) – bauen, mit E antreiben, Kurbel über ÷2, wirft Ton ins Regal, Upgrade.
func _dredge_run() -> void:
	world.req_chat.rpc_id(1, "TEST_DREDGE")
	for i in 40:
		await wait(0.25)
		if world.state.placed_count >= 6000:
			break
	check(world.state.placed_count >= 6000, "6.000 Ziegel für den Lehmbagger (%d)" % world.state.placed_count)
	await wait(1.5)
	var j := -40
	var kc := BeltSim.key(-17, j, 0)
	await goto(BeltSim.tile_center(world.state, BeltSim.key(-14, j, 0)) + Vector3(0, 0.1, 3.5))
	var c0 := world.state.coins
	world.req_build.rpc_id(1, "handkurbel", BeltSim.tile_center(world.state, kc), 0.0)
	world.req_shaft_line.rpc_id(1, "welle", BeltSim.key(-16, j, 0), BeltSim.key(-16, j, 0), 1)
	world.req_shaft_line.rpc_id(1, "tempo", BeltSim.key(-15, j, 0), BeltSim.key(-15, j, 0), 1)
	world.req_build.rpc_id(1, "tonschoepfer", BeltSim.tile_center(world.state, BeltSim.key(-14, j, 0)), 0.0)
	world.req_build.rpc_id(1, "rack", BeltSim.tile_center(world.state, BeltSim.key(-14, j + 1, 0)) + Vector3(0, 0, 1.2), 0.0)
	await wait(0.8)
	var crank := -1
	var bag := -1
	var rack := -1
	for oid in world.state.objects:
		var o: Dictionary = world.state.objects[oid]
		if o.type == "tonschoepfer":
			bag = oid
		elif o.type == "handkurbel" and (o.pos as Vector3).distance_to(BeltSim.tile_center(world.state, kc)) < 1.0:
			crank = oid
		elif o.type == "rack" and (o.pos as Vector3).distance_to(BeltSim.tile_center(world.state, BeltSim.key(-14, j + 1, 0))) < 2.0:
			rack = oid
	check(bag >= 0 and crank >= 0 and rack >= 0 and world.views.has(bag), "Lehmbagger, Kurbel und Regal gebaut, Bagger auf dem Client sichtbar [%d %d %d]" % [bag, crank, rack])
	if bag < 0 or crank < 0 or rack < 0:
		return
	check(c0 - world.state.coins >= 3000, "Lehmbagger kostet 3.000 (%d ausgegeben)" % (c0 - world.state.coins))
	world.req_gear_ratio.rpc_id(1, BeltSim.key(-15, j, 0), 0.5)
	await wait(0.3)
	check(float(world.state.objects[bag].get("dv", 0.0)) == 0.0, "Ohne Fahrer: Faktor 0 (steht still)")
	world.req_crank.rpc_id(1, bag)   # E: selbst antreiben
	await wait(0.6)
	check(float(world.state.objects[bag].get("dv", 0.0)) >= 1.0, "E am Lehmbagger: Client sieht den Fahrer-Faktor ×1")
	# Regal steht 3,7 m entfernt: erst mit Wurfweite 4,5 m erreichbar
	check(PowerSim.dredger_targets(world.state, bag).is_empty(), "Regal in 3,7 m liegt außerhalb der 3,5 m Wurfweite")
	var c1 := world.state.coins
	world.req_machine_upgrade.rpc_id(1, bag, "weite")
	await wait(0.6)
	check(int(world.state.objects[bag].up.weite) == 1 and c1 - world.state.coins == 300, "Upgrade Wurfweite 3,5 → 4,5 m für 300, auf dem Client sichtbar")
	for i in 48:
		world.req_crank.rpc_id(1, crank)
		await wait(0.25)
	var pw: Array = world.state.power.get("o", {}).get(bag, [0, 0, 0, 0])
	check(absf(float(pw[0]) - 4.0) < 0.01 and int(pw[3]) == 0, "Kurbel über ÷2: Bagger dreht mit 4 U/min, nicht überlastet (%s)" % str(pw))
	var poured := 0
	for m in world.state.objects[rack].molds:
		if int(m.state) != WorldState.MOLD_EMPTY or int(m.clay) > 0:
			poured += 1
	check(poured >= 1, "Mit 4,5 m wirft der Lehmbagger Ton ins Regal (%d Formen)" % poured)
	var tip := PowerSim.dredger_lines(world.state, bag)
	check("4,5 m" in str(tip), "Tooltip zeigt die neue Wurfweite %s" % str(tip))

func _gold_run() -> void:
	world.req_chat.rpc_id(1, "TEST_GOLD")
	for i in 40:
		await wait(0.25)
		if world.state.placed_count >= 5002:
			break
	check(world.state.placed_count >= 5002, "5.002 Ziegel für die Gold-Baupläne (%d)" % world.state.placed_count)
	await wait(1.5)
	var sk := BeltSim.key(-14, -34, 0)
	var spos := BeltSim.tile_center(world.state, sk)
	await goto(spos + Vector3(0, 0.1, 3.0))
	world.req_build.rpc_id(1, "siebschale", spos, 0.0)
	world.req_build.rpc_id(1, "goldtiegel", BeltSim.tile_center(world.state, BeltSim.key(-12, -34, 0)), 0.0)
	await wait(0.6)
	var sb := -1
	var tg := -1
	for oid in world.state.objects:
		match str(world.state.objects[oid].type):
			"siebschale": sb = oid
			"goldtiegel": tg = oid
	check(sb >= 0 and tg >= 0 and world.views.has(sb) and world.views.has(tg), "Waschpfanne und Goldschmelze gebaut und sichtbar")
	if sb < 0 or tg < 0:
		return
	world.req_pour.rpc_id(1, sb)
	await wait(0.4)
	check(int(world.state.objects[sb].ton) == 3000, "Lehmschale in die Waschpfanne gegossen (3 kg)")
	for i in 14:
		world.req_sieve_hit.rpc_id(1, sb, 3, i + 1)
		await wait(0.22)
	await wait(0.3)
	var pan := int(world.state.objects[sb].pan)
	check(pan > 0 and int(world.state.objects[sb].ton) < 3000, "Sieben im Takt: %d Goldplättchen in der Schale" % pan)
	world.req_gold_take.rpc_id(1, sb)
	await wait(0.4)
	check(int(inv().gold) == pan and int(world.state.objects[sb].pan) == 0, "Schale genommen: %d Gold in den Händen" % int(inv().gold))
	world.req_gold_put.rpc_id(1, tg)
	await wait(0.4)
	check(int(inv().gold) == 0 and int(world.state.objects[tg].chips) == pan, "Goldsplitter in den Tiegel gelegt")
	world.req_machine.rpc_id(1, tg)
	await wait(0.4)
	check((world.state.objects[tg].inp as Array).size() == 1, "Ziegel zum Vergolden eingelegt")
	for i in 14:
		world.req_tiegel_blow.rpc_id(1, tg)
		await wait(0.22)
	check(float(world.state.objects[tg].heat) > 0.5, "Pusten heizt den Tiegel auf (%d %%), Client sieht es" % int(float(world.state.objects[tg].heat) * 100))
	# 0.9.47: Band von der Waschpfanne zur Goldtruhe fährt Goldsplitter [V v5 1:47:41]
	# nach −z, weg vom Tiegel und den Objekten der früheren Abläufe
	world.req_belt_line.rpc_id(1, "schilfband", BeltSim.key(-14, -35, 0), BeltSim.key(-14, -37, 0), 2)
	world.req_build.rpc_id(1, "goldtruhe", BeltSim.tile_center(world.state, BeltSim.key(-14, -38, 0)), 0.0)
	await wait(0.6)
	var gt := _first("goldtruhe")
	check(gt >= 0 and world.state.belts.has(BeltSim.key(-14, -35, 0)), "Band und Goldtruhe gebaut")
	if gt < 0:
		return
	world.req_chat.rpc_id(1, "TEST_PAN")
	var seen_chip := false
	for i in 40:
		await wait(0.25)
		for items in world.state.belt_items.values():
			for it in items:
				seen_chip = seen_chip or int(it[1]) == Cfg.MAT_GOLDCHIP
		if int(world.state.objects[gt].gold) >= 6:
			break
	check(seen_chip, "Client sieht Goldsplitter auf dem Band")
	check(int(world.state.objects[gt].gold) == 6 and int(world.state.objects[sb].pan) == 0,
		"Band fährt 6 Goldsplitter aus der Waschpfanne in die Goldtruhe (%d), Client sieht es" % int(world.state.objects[gt].gold))
	# wieder abräumen – der Platz gehört späteren Abläufen (Truhe erst leeren)
	await goto((world.state.objects[gt].pos as Vector3) + Vector3(2.5, 0.1, 0))
	world.req_gold_take.rpc_id(1, gt)
	await wait(0.4)
	check(int(inv().gold) == 6, "6 Goldsplitter aus der Truhe genommen (%d)" % int(inv().gold))
	for j in range(-35, -38, -1):
		world.req_belt_remove.rpc_id(1, BeltSim.key(-14, j, 0))
	world.req_sell.rpc_id(1, gt)
	await wait(0.5)
	check(_first("goldtruhe") < 0 and not world.state.belts.has(BeltSim.key(-14, -36, 0)), "Band und Goldtruhe wieder abgeräumt")

func _trader_run() -> void:
	# 0.9.36: der Kai ist ein Bauplan – erst bauen, nur direkt am Ufer
	check(_first("nilkai") < 0, "Kein Nil-Kai von Anfang an")
	world.req_chat.rpc_id(1, "TEST_TRADER")   # Münzen für den Kai
	await wait(0.4)
	var kp := WorldState.KAI_POS
	await goto(kp + Vector3(0, 0.1, 6.0))
	world.req_build.rpc_id(1, "nilkai", kp + Vector3(0, 0, 8.0), 0.0)
	await wait(0.4)
	check(_first("nilkai") < 0, "Nil-Kai weg vom Ufer abgelehnt")
	var c0 := world.state.coins
	world.req_build.rpc_id(1, "nilkai", kp, 0.0)
	await wait(0.5)
	check(_first("nilkai") >= 0 and world.state.coins == c0 - 1500, "Nil-Kai am Ufer gebaut (-1.500)")
	world.req_chat.rpc_id(1, "TEST_TRADER")   # Händler sofort kommen lassen
	for i in 20:
		await wait(0.25)
		if bool(world.state.trader.here):
			break
	check(bool(world.state.trader.here) and (world.state.trader.offers as Array).size() >= 2, "Händler am Nil-Kai, Angebote auf dem Client (%d)" % (world.state.trader.offers as Array).size())
	var ia := -1
	var io := -1
	for i in (world.state.trader.offers as Array).size():
		match str(world.state.trader.offers[i].id):
			"segen_thoth": ia = i
			"sonnenobelisk": io = i
	# 0.9.41: Kai versetzen [V „B Move“]; solange er getragen wird, bleibt das Boot, Annehmen wird abgelehnt (Münzen bleiben)
	var kai0 := _first("nilkai")
	world.req_carry.rpc_id(1, kai0)
	await wait(0.5)
	var c1 := world.state.coins
	world.req_trade.rpc_id(1, ia, true)
	await wait(0.5)
	check(_first("nilkai") < 0 and bool(world.state.trader.here) and world.state.coins == c1 and int(world.state.trader.active) == -1,
		"Kai getragen: Boot bleibt, Annehmen abgelehnt, keine Münzen weg")
	world.req_put.rpc_id(1, kp, 0.0)
	await wait(0.5)
	check(_first("nilkai") >= 0, "Kai wieder am Ufer abgesetzt")
	world.req_trade.rpc_id(1, ia, true)
	await wait(0.6)
	check(ia >= 0 and world.state.boons.has("segen_thoth") and int(world.state.trader.active) == -1, "Gunst des Schreibers angenommen: Segen auf dem Client")
	for i in (world.state.trader.offers as Array).size():
		if str(world.state.trader.offers[i].id) == "sonnenobelisk":
			io = i
	world.req_trade.rpc_id(1, io, true)
	await wait(0.5)
	check(float(world.state.trader.t) > Cfg.TRADER_ORDER_STAY - 30.0, "Annehmen verlängert die Abfahrt auf etwa 6 Min. (Client %d s)" % int(world.state.trader.t))
	var kai := _first("nilkai")
	await goto((world.state.objects[kai].pos as Vector3) + Vector3(0, 0.1, 3.0))
	world.req_kai_deliver.rpc_id(1, kai)
	await wait(0.5)
	check(int(world.state.trader.active) >= 0 and int(world.state.trader.got.get("m4", 0)) == 2 and (inv().stack as Array).is_empty(),
		"Glutnadel angenommen, 2 goldene Ziegel von Hand am Kai abgegeben")
	# 0.9.67: Shabti-Tausch – der Shabti in den Armen wird am Kai zum Gold-Shabti
	world.req_chat.rpc_id(1, "TEST_SWAP")
	await wait(0.6)
	var carried: Array = inv().get("carried", [])
	var ss := int(carried[0]) if carried.size() > 0 else -1
	world.req_kai_deliver.rpc_id(1, kai)
	await wait(0.6)
	check(ss >= 0 and world.state.shabti.has(ss) and int(world.state.shabti[ss].tier) == Cfg.SHABTI_TIERS.size() - 1
		and ShabtiSim.has_trait(world.state.shabti[ss], Cfg.SWAP_TRAIT) and int(world.state.trader.active) == -1
		and (inv().get("carried", []) as Array).has(ss) and shabti_views_tier(ss) == Cfg.SHABTI_TIERS.size() - 1,
		"Shabti-Tausch am Kai: Gold-Shabti mit Blattgold beim Gast, Handel fertig, Figur neu gebaut (sid %d, Stufe %s, aktiv %d, Arme %s, Figur %d)"
		% [ss, str(world.state.shabti.get(ss, {}).get("tier", "-")), int(world.state.trader.active), str(inv().get("carried", [])), shabti_views_tier(ss)])
	world.req_shabti_drop.rpc_id(1, (world.state.objects[kai].pos as Vector3) + Vector3(2.0, 0, 3.0))
	await wait(0.4)

func shabti_views_tier(sid: int) -> int:
	return int(world.shabti_views[sid].data.get("tier", -1)) if world.shabti_views.has(sid) else -1

func _reroll_run() -> void:
	var m := _first("schabti_markt")
	await goto((world.state.objects[m].pos as Vector3) + Vector3(0, 0.1, 3.0))
	var c0 := world.state.coins
	var before := str(world.state.offers)
	var gong0 := world.state.gong_n
	var cost := ShabtiSim.gong_cost(world.state)
	world.req_shabti_gong.rpc_id(1)
	await wait(0.6)
	var spec_ok := world.state.offers.size() == Cfg.SHABTI_OFFERS
	for o in world.state.offers:
		var n := 0
		for t in o.traits:
			if bool(Cfg.SHABTI_TRAITS[t].get("spec", false)):
				n += 1
		spec_ok = spec_ok and n == 1
	check(world.state.coins == c0 - cost and str(world.state.offers) != before and spec_ok and world.state.gong_n == gong0 + 1
		and ShabtiSim.gong_cost(world.state) == int(round(cost * Cfg.SHABTI_GONG_GROWTH)),
		"Gong geläutet: −%d Münzen, 3 neue Gesichter mit Spezialgebiet, nächstes Läuten teurer (beim Gast)" % cost)
	# 0.9.67: Feilscherglück – 10 Minuten Gong gratis
	world.req_chat.rpc_id(1, "TEST_FAVOR")
	await wait(0.5)
	var c1 := world.state.coins
	var g1 := world.state.gong_n
	var before2 := str(world.state.offers)
	var free0 := ShabtiSim.gong_cost(world.state)
	world.req_shabti_gong.rpc_id(1)
	await wait(0.6)
	check(free0 == 0 and world.state.coins == c1 and world.state.gong_n == g1 and str(world.state.offers) != before2,
		"Feilscherglück: Gong gratis, neue Gesichter, Preis steigt nicht (beim Gast)")

## 0.9.3 Steinrampe: bauen (Richtung rastet ein), Figur steht auf der Schräge, nichts darf auf die Rampe.
func _ramp_run() -> void:
	var ws := world.state
	var half := int(ws.layout.base_side / 2)
	var k := BeltSim.key(-6, -(half + 4), 0)
	var c := BeltSim.tile_center(ws, k)
	await goto(c + Vector3(3.0, 0.1, -4.0))
	world.req_build.rpc_id(1, "steinrampe", c + Vector3(0.4, 0, -0.3), WorldState.yaw_of_dir(0) + 0.3)
	await wait(0.6)
	var r := _first("steinrampe")
	check(r >= 0, "Stufenrampe gebaut (Client)")
	if r < 0:
		return
	var o: Dictionary = ws.objects[r]
	check((o.pos as Vector3).distance_to(c) < 0.01 and WorldState.ramp_dir(float(o.rot)) == 0 and ws.ramp_tiles(o.pos, o.rot).all(func(t): return ws.obj_tiles.get(t, -1) == r),
		"Rampe rastet aufs Raster und in Richtung ein, belegt 3 Felder (Client)")
	# Figur fällt auf die Mitte bzw. kurz vor das obere Ende: steht auf der Schräge
	var L := Cfg.BRICK * Cfg.RAMP_LEN
	await goto(c + Vector3(0, 4.0, 0))
	await wait(1.0)
	var y_mid := me().global_position.y - c.y
	check(me().is_on_floor() and absf(y_mid - Cfg.BRICK * 0.5) < 0.5, "Figur steht auf der Rampenmitte (%.2f m über Grund)" % y_mid)
	await goto(c + Vector3(0, 5.0, L * 0.5 - 0.6))
	await wait(1.0)
	var y_top := me().global_position.y - c.y
	check(me().is_on_floor() and absf(y_top - Cfg.BRICK * (L - 0.6) / L) < 0.5, "Figur steht oben auf der Rampe (%.2f m, Stufe %.1f m)" % [y_top, Cfg.BRICK])
	# Kiste auf ein Rampenfeld: abgelehnt
	await goto(c + Vector3(3.0, 0.1, 0))
	var n0 := ws.objects.size()
	world.req_build.rpc_id(1, "crate", BeltSim.tile_center(ws, BeltSim.neighbor(k, 0)), 0.0)
	await wait(0.5)
	check(ws.objects.size() == n0, "Keine Kiste auf der Rampe")

## 0.9.4 Baugerüste (nach der Krönung, alle Schichten fertig): bauen, Preis +8 %, draufstehen, Gebäude darauf,
## Abriss erst leer und ohne Spieler darauf, breites Gerüst 4×2.
func _deck_run() -> void:
	var ws := world.state
	world.req_chat.rpc_id(1, "TEST_COINS")
	await wait(0.5)
	var half := int(ws.layout.base_side / 2)
	var L := 10
	var edge := -(half - L + 1)          # Stufenoberseite von Stufe L an der Südseite
	var anchor := BeltSim.tile_center(ws, BeltSim.key(4, edge, L))
	await goto(anchor + Vector3(0, 0.2, 0))
	var c0 := ws.coins
	world.req_build.rpc_id(1, "geruest", WorldState.deck_aim(anchor, Vector3.UP), WorldState.yaw_of_dir(2))
	var dk := -1
	for i in 15:   # bis 3 s: unter Last kam die Antwort einmal nicht in 0,6 s (0.9.96)
		await wait(0.2)
		dk = _first("geruest")
		if dk >= 0:
			break
	if dk < 0 or ws.coins != c0 - 40:
		print("  (Gerüst-Diagnose: dk=%d Münzen %d→%d, Figur %s, Ziel %s)" % [dk, c0, ws.coins, me().global_position, anchor])
	check(dk >= 0 and ws.coins == c0 - 40, "Baugerüst gebaut für 40 (Client)")
	if dk < 0:
		return
	var o: Dictionary = ws.objects[dk]
	var tiles := ws.deck_tiles("geruest", o.pos, o.rot)
	check((o.pos as Vector3).distance_to(BeltSim.tile_center(ws, BeltSim.key(4, edge - 1, L))) < 0.01 and ws.decks.size() == 4,
		"Gerüst hängt außen an der Stufenkante, 4 Deckfelder (Client)")
	# draufstellen
	var mid := (o.pos as Vector3) + Basis(Vector3.UP, float(o.rot)) * WorldState.deck_center_local("geruest")
	await goto(mid + Vector3(0, 2.0, 0))
	await wait(1.0)
	var dy := me().global_position.y - mid.y
	check(me().is_on_floor() and absf(dy) < 0.4, "Figur steht auf dem Deck (%.2f m über Deckhöhe)" % dy)
	# Gebäude auf das Deck (abseits der Pyramide ginge ein Ventilator hier nicht)
	world.req_build.rpc_id(1, "fan", BeltSim.tile_center(ws, tiles[3]), 0.0)
	await wait(0.6)
	var fan := _first("fan")
	check(fan >= 0 and absf((ws.objects[fan].pos as Vector3).y - mid.y) < 0.05, "Wedelständer steht auf dem Gerüst (Client)")
	world.req_sell.rpc_id(1, dk)
	await wait(0.5)
	check(ws.objects.has(dk), "Gerüst mit Gebäude darauf lässt sich nicht abreißen")
	if fan >= 0:
		world.req_sell.rpc_id(1, fan)
		await wait(0.5)
	check(_first("fan") < 0 and ws.deck_busy(dk) == "", "Ventilator abgerissen, Gerüst ist leer (Client)")
	world.req_sell.rpc_id(1, dk)
	await wait(0.5)
	check(ws.objects.has(dk), "Gerüst lässt sich nicht abreißen, solange jemand darauf steht")
	# zweites Gerüst kostet 43
	var anchor2 := BeltSim.tile_center(ws, BeltSim.key(-6, edge, L))
	await goto(anchor2 + Vector3(0, 0.2, 0))
	# Preis direkt prüfen: der Kassenstand schwankt in der Wartezeit durch Löhne und Würfe (EXE-Test 0.9.55)
	var price2 := Cfg.plan_price("geruest", int(ws.plans_bought.get("geruest", 0)))
	world.req_build.rpc_id(1, "geruest", WorldState.deck_aim(anchor2, Vector3.UP), WorldState.yaw_of_dir(2))
	await wait(0.6)
	check(price2 == 43 and int(ws.plans_bought.get("geruest", 0)) == 2, "Zweites Baugerüst kostet 43 (+8 %%) (Client, %d)" % price2)
	# breites Gerüst
	var anchor3 := BeltSim.tile_center(ws, BeltSim.key(14, edge, L))
	await goto(anchor3 + Vector3(0, 0.2, 0))
	world.req_build.rpc_id(1, "geruest_breit", WorldState.deck_aim(anchor3, Vector3.UP), WorldState.yaw_of_dir(2))
	await wait(0.6)
	var wide := _first("geruest_breit")
	check(wide >= 0 and ws.decks.size() == 16, "Breites Baugerüst: 8 weitere Deckfelder (Client)")
	# alles wieder abreißen – jeweils von der Stufe daneben (Server prüft Reichweite und ob jemand darauf steht)
	for pair in [[wide, anchor3], [_first("geruest"), anchor], [-1, anchor2]]:
		var id: int = pair[0] if pair[0] >= 0 else _first("geruest")
		if id >= 0:
			await goto((pair[1] as Vector3) + Vector3(0, 0.2, 0))
			world.req_sell.rpc_id(1, id)
			await wait(0.5)
	check(_first("geruest") < 0 and _first("geruest_breit") < 0 and ws.decks.is_empty(), "Leere Gerüste abgerissen, Deckfelder weg (Client)")

## 0.9.5: Gebäude tragen (E halten) und Schrägaufzug – läuft nach der Krönung (alle Schichten fertig)
func _carry_lift_run() -> void:
	var ws := world.state
	world.req_chat.rpc_id(1, "TEST_SHIP_HOLD")
	world.req_chat.rpc_id(1, "TEST_COINS")
	await wait(0.5)
	var half := int(ws.layout.base_side / 2)
	var spot := BeltSim.tile_center(ws, BeltSim.key(20, -(half + 5), 0))
	var spot2 := BeltSim.tile_center(ws, BeltSim.key(23, -(half + 5), 0))
	await goto(spot + Vector3(0, 0.5, 2.5))
	world.req_build.rpc_id(1, "fan", spot, 0.0)
	await wait(0.6)
	var fan := -1
	for oid in ws.objects:
		if ws.objects[oid].type == "fan" and (ws.objects[oid].pos as Vector3).distance_to(spot) < 1.0:
			fan = oid
	check(fan >= 0, "Ventilator zum Tragen gebaut (Client)")
	if fan < 0:
		return
	world.req_carry.rpc_id(1, fan)
	await wait(0.5)
	check(ws.held_of(world.my_name()) == fan and not ws.objects.has(fan) and not world.views.has(fan), "E gehalten: Ventilator getragen, steht nicht mehr in der Welt (Client)")
	var bas := _first("basar")
	world.req_carry.rpc_id(1, bas)
	await wait(0.4)
	check(ws.objects.has(bas) and ws.held_of(world.my_name()) == fan, "Zweites Gebäude geht nicht – Hände voll; Basar bleibt stehen")
	world.req_put.rpc_id(1, spot2, PI * 0.5)
	await wait(0.5)
	check(ws.objects.has(fan) and ws.held.is_empty() and (ws.objects[fan].pos as Vector3).distance_to(spot2) < 1.0 and absf(float(ws.objects[fan].rot) - PI * 0.5) < 0.01 and world.views.has(fan),
		"Absetzen: Ventilator steht am neuen Platz, gedreht (Client)")
	# Schrägaufzug am Fuß der Südseite
	var foot := BeltSim.tile_center(ws, BeltSim.key(20, -(half + 1), 0))
	await goto(foot + Vector3(0, 0.5, -2.5))
	var c0 := ws.coins
	world.req_build.rpc_id(1, "schlittenaufzug", foot, 0.0)
	await wait(0.6)
	var lift := _first("schlittenaufzug")
	check(lift >= 0 and ws.coins == c0 - 200 and BeltSim.dir_from_yaw(float(ws.objects[lift].rot)) == 0, "Schrägaufzug gebaut für 200, zeigt zur Pyramide (Client)")
	if lift < 0:
		return
	var top := ws.lift_top(ws.objects[lift].pos, float(ws.objects[lift].rot))
	check(top.z == 6, "Aufzug am Rand: fährt bis Stufe 6 (Pyramide wird nach oben schmaler)")
	# Ventilator aufheben und mitfahren
	await goto(spot2 + Vector3(0, 0.5, 2.5))
	world.req_carry.rpc_id(1, fan)
	await wait(0.5)
	await goto(foot + Vector3(0, 0.5, 0))
	world.req_lift.rpc_id(1, lift)
	await wait(0.3)
	check(me().riding(), "E am Aufzug: Figur fährt (Client)")
	await wait(WorldState.lift_time(top.z) + 0.6)
	var goal := BeltSim.tile_center(ws, BeltSim.key(top.x, top.y, top.z))
	check(not me().riding() and me().global_position.distance_to(goal) < 1.0 and ws.held_of(world.my_name()) == fan,
		"Oben angekommen (%.1f m daneben), Ventilator noch in der Hand" % me().global_position.distance_to(goal))
	world.req_put.rpc_id(1, goal + Vector3(0, 0, Cfg.BRICK), 0.0)
	await wait(0.5)
	check(ws.held_of(world.my_name()) == fan, "Ventilator lässt sich nicht frei auf die Pyramide stellen (nur auf ein Gerüst)")
	var c1 := ws.coins
	world.req_pack.rpc_id(1)
	await wait(0.6)
	check(not ws.objects.has(fan) and ws.held.is_empty() and ws.coins > c1, "Q gehalten: eingepackt, Münzen zurück (+%d) (Client)" % (ws.coins - c1))
	await goto(foot + Vector3(0, 0.5, -2.5))
	world.req_sell.rpc_id(1, lift)
	await wait(0.5)
	check(_first("schlittenaufzug") < 0, "Aufzug wieder abgerissen (Client)")
	world.req_chat.rpc_id(1, "TEST_SHIP_GO")
	await wait(0.3)

## 0.9.7 Sänfte: vier Träger, einsteigen, sie folgt dem Fahrgast, Peitsche treibt an, aussteigen
func _litter_run() -> void:
	var ws := world.state
	await goto(Vector3(-52.0, 0.1, -77.0))
	world.req_build.rpc_id(1, "saenfte", Vector3(-52, 0, -80), 0.0)
	await wait(0.6)
	var lit := _first("saenfte")
	check(lit >= 0, "Sänfte gebaut (Client)")
	if lit < 0:
		return
	world.req_litter.rpc_id(1, lit)
	await wait(0.4)
	check(str(ws.objects[lit].rider) == "", "Ohne Träger kein Einsteigen")
	world.req_chat.rpc_id(1, "TEST_LITTER")
	await wait(0.8)
	check(ShabtiSim.litter_bearers(ws, lit).size() == 4, "Vier Träger an der Sänfte (Client)")
	world.req_litter.rpc_id(1, lit)
	await wait(0.5)
	check(str(ws.objects[lit].rider) == world.my_name() and float(ws.objects[lit].speed) > 0.0,
		"Eingestiegen, Tempo %.2f m/s vom Server (Client)" % float(ws.objects[lit].speed))
	var v0 := float(ws.objects[lit].speed)
	await goto(Vector3(-56.0, 0.1, -72.0))
	await wait(0.4)
	var lp: Vector3 = ws.objects[lit].pos
	check(Vector2(lp.x + 56.0, lp.z + 72.0).length() < 1.0, "Die Sänfte folgt dem Fahrgast (Client)")
	world.req_whip.rpc_id(1, me().global_position + Vector3(0, 1.6, 0), Vector3(0, 0, 1))
	await wait(0.5)
	check(float(ws.objects[lit].speed) > v0 * 1.3, "Peitschenknall aus der Sänfte: schneller (%.2f → %.2f m/s)" % [v0, float(ws.objects[lit].speed)])
	world.req_litter.rpc_id(1, lit)
	await wait(0.5)
	check(str(ws.objects[lit].rider) == "" and ws.litter_of(world.my_name()) < 0, "Ausgestiegen (Client)")

## 0.9.7 Teeküche: brauen, pusten, Tablett nehmen, abstellen, trinken – alles als Gast
func _herd_run() -> void:
	var ws := world.state
	await goto(Vector3(-42.0, 0.1, -88.5))
	world.req_build.rpc_id(1, "herd", Vector3(-42, 0, -91), 0.0)
	await wait(0.6)
	var herd := _first("herd")
	check(herd >= 0, "Teeküche gebaut (Client)")
	if herd < 0:
		return
	world.req_herd_brew.rpc_id(1, herd, "wasser", "datteln", 1.0, 0.6)
	await wait(0.5)
	check(str(ws.objects[herd].stage) == "brau" and ws.recipes.has("dattelkuehle"), "Dattelkühle auf dem Feuer, Rezept im Buch (Client)")
	var t := 0.0
	while str(ws.objects[herd].stage) == "brau" and t < 20.0:
		world.req_herd_blow.rpc_id(1, herd)
		await wait(0.2)
		t += 0.2
	check(str(ws.objects[herd].stage) == "fertig", "Mit Pusten fertig gebraut nach %.1f s (Client)" % t)
	world.req_herd_tray.rpc_id(1, herd)
	await wait(0.5)
	var tray := ws.held_of(world.my_name())
	check(tray >= 0 and str(ws.held[tray].o.type) == "tablett" and str(ws.objects[herd].stage) == "", "Tablett in den Händen, Herd wieder frei (Client)")
	if tray < 0:
		return
	world.req_put.rpc_id(1, Vector3(-38.5, 0, -88.5), 0.0)
	await wait(0.5)
	check(ws.objects.has(tray) and ws.held_of(world.my_name()) < 0, "Tablett abgestellt (Client)")
	for i in 3:
		world.req_tray_drink.rpc_id(1, tray)
		await wait(0.4)
	check(ws.objects.has(tray) and int(ws.objects[tray].left) == 2 and HerdSim.belly(ws, world.my_name()) == 2,
		"Zwei Gläser getrunken, beim dritten ist der Bauch voll (Client)")
	check(is_equal_approx(HerdSim.heat_mult(ws, world.my_name()), Cfg.DRINK_HEAT_MULT), "Dattelkühle wirkt beim Gast: Hitze ×0,5")

func _fun_run() -> void:
	await goto(Vector3(-31.5, 0.1, -86.0))
	world.req_build.rpc_id(1, "horn", Vector3(-30, 0, -90), 0.0)
	world.req_build.rpc_id(1, "bastet", Vector3(-33, 0, -90), 0.0)
	await wait(0.6)
	var horn := _first("horn")
	var cat := _first("bastet")
	check(horn >= 0 and cat >= 0, "Weckhorn und Miu gebaut")
	if horn < 0 or cat < 0:
		return
	await goto(Vector3(-30, 0.1, -88.0))
	world.req_horn.rpc_id(1, horn)
	await wait(0.5)
	var until := world.state.horn_until
	check(until > world.state.play_time and float(world.state.objects[horn].get("ready_at", 0.0)) > world.state.play_time, "Ins Horn geblasen: Team angetrieben (Client)")
	world.req_horn.rpc_id(1, horn)
	await wait(0.4)
	check(is_equal_approx(world.state.horn_until, until), "Zweiter Stoß erst nach der Pause")
	await goto(Vector3(-33, 0.1, -88.0))
	world.req_pet.rpc_id(1, cat)
	await wait(0.5)
	check(float(world.state.objects[cat].get("purr_until", 0.0)) > world.state.play_time, "Miu gestreichelt: sie schnurrt (Client)")
	# Conga-Trommel: aufheben, Shabti tanzen Polonaise, wieder anhalten
	world.req_build.rpc_id(1, "conga", Vector3(-36, 0, -90), 0.0)
	await wait(0.6)
	var drum := _first("conga")
	var sid0 := -1
	for sid in world.state.shabti:
		if str(world.state.shabti[sid].carried_by) == "":
			sid0 = sid
			break
	check(drum >= 0 and sid0 >= 0, "Tanztrommel gebaut, ein Shabti zum Tanzen da")
	if drum >= 0 and sid0 >= 0:
		await goto(Vector3(-36, 0.1, -88.0))
		world.req_conga_take.rpc_id(1, drum)
		await wait(0.5)
		check(str(world.state.objects[drum].by) == world.my_name(), "Trommel aufgehoben (Client)")
		await goto((world.state.shabti[sid0].pos as Vector3) + Vector3(2.0, 0.1, 0))
		world.req_conga_play.rpc_id(1)
		await wait(0.6)
		check(str(world.state.shabti[sid0].get("conga", "")) == world.my_name() and (world.state.shabti[sid0].load as Array).is_empty(), "Trommeln: Shabti lässt alles fallen und tanzt Polonaise (Client)")
		var p0: Vector3 = world.state.shabti[sid0].pos
		await goto(me().global_position + Vector3(6.0, 0, 0))
		await wait(1.5)
		check((world.state.shabti[sid0].pos as Vector3).distance_to(p0) > 1.0, "Der Tänzer folgt dem Trommler")
		world.req_conga_play.rpc_id(1)
		await wait(0.5)
		check(str(world.state.shabti[sid0].get("conga", "")) == "" and int(world.state.shabti[sid0].job) == -1, "Nochmal trommeln: Shabti bleibt stehen")
		world.req_conga_take.rpc_id(1, drum)
		await wait(0.4)
		check(str(world.state.objects[drum].by) == "", "Trommel abgestellt")
	# Polierstein-Arbeitsplatz: Gast bekommt Platz und Blickrichtung vom Server
	world.req_chat.rpc_id(1, "TEST_PWORKER")
	var pst := _first("polierstein")
	var pw := -1
	for i in 40:
		await wait(0.2)
		for s in world.state.shabti:
			if int(world.state.shabti[s].job) == pst and world.state.shabti[s].has("face"):
				pw = s
		if pw >= 0:
			break
	if pw >= 0:
		await wait(0.5)   # Positionen kommen 5×/s getrennt
	var psp := ShabtiSim.work_spot(world.state.objects[pst], 0) if pst >= 0 else Vector3.ZERO
	var pto := (world.state.objects[pst].pos as Vector3) - psp if pst >= 0 else Vector3.ZERO
	check(pw >= 0 and (world.state.shabti[pw].pos as Vector3).distance_to(psp) < 0.05 \
		and absf(angle_difference(float(world.state.shabti[pw].face), atan2(pto.x, pto.z))) < 0.01 and world.state.shabti[pw].get("sit", false),
		"Polierstein-Shabti: Gast sieht festen Platz, Blick zum Stein und Sitzen (Client)")
	# Garderobe
	world.req_look.rpc_id(1, 2, 3)
	await wait(0.4)
	check(world.state.ensure_player(world.my_name()).look == {"g": 2, "s": 3}, "Spiegelecke: Lapis-Handschuhe und Goldschuhe (Client)")
	# Ziegeltribok: von Hand befüllen, Salve landet beim Gast auf der Pyramide
	var edge := world.state.layout.center.z - world.state.layout.base_side * Cfg.BRICK * 0.5
	await goto(Vector3(22, 0.1, edge - 4.0))
	world.req_build.rpc_id(1, "ziegeltribok", Vector3(20, 0, edge - 7.0), 0.0)
	await wait(0.6)
	var tri := _first("ziegeltribok")
	check(tri >= 0, "Ziegelblide gebaut")
	if tri >= 0:
		world.req_chat.rpc_id(1, "TEST_REFINE")
		await wait(0.4)
		await goto(Vector3(20, 0.1, edge - 5.2))
		var p0 := world.state.placed_count
		world.req_store.rpc_id(1, tri)
		await wait(0.4)
		check((world.state.objects[tri].bricks as Array).size() == 4, "4 Ziegel in den Tribok gelegt (Client) [%d im Tribok, %d im Stapel, Abstand %.1f]" % [(world.state.objects[tri].bricks as Array).size(), (inv().stack as Array).size(), (me().global_position + Vector3(0, 1.6, 0)).distance_to(world.state.objects[tri].pos)])
		await wait(Cfg.TRIBOK_INTERVAL + Cfg.THROW_FLIGHT + 1.0)
		check(world.state.placed_count >= p0 + 4 and (world.state.objects[tri].bricks as Array).is_empty(), "Tribok-Salve beim Gast auf der Pyramide (+%d)" % (world.state.placed_count - p0))
		# 0.9.51: Tribok-Upgrade „Salve“ für 600 aus der Teamkasse [V vS 0:48:04]
		world.req_chat.rpc_id(1, "TEST_COINS")
		await wait(0.4)
		var ct := world.state.coins
		world.req_machine_upgrade.rpc_id(1, tri, "salve")
		await wait(0.6)
		check(int(world.state.objects[tri].up.salve) == 1 and MachineSim.tribok_salvo(world.state.objects[tri]) == 18 and world.state.coins == ct - 600,
			"Tribok-Salve aufgerüstet: Gast sieht Salve aus 8, Teamkasse −600 (%d)" % (ct - world.state.coins))
	# Maurermeißel: obersten Ziegel herausschlagen
	var top := -1
	var lay := world.state.layout
	for id in lay.total:
		if int(world.state.placed[id]) != 0 and world.state.can_chisel(id) and Vector2(lay.id_center(id).x - 20, lay.id_center(id).z - (edge - 4.0)).length() < 6.0:
			top = id
			break
	check(top >= 0, "Ziegel für den Meißel gefunden")
	if top >= 0:
		await goto(Vector3(lay.id_center(top).x, lay.id_center(top).y + Cfg.BRICK, lay.id_center(top).z - 2.0))
		var c0 := world.state.coins
		var n0 := world.state.placed_count
		world.req_chisel.rpc_id(1, top)
		await wait(0.5)
		check(int(world.state.placed[top]) == 0 and world.state.coins <= c0 - int(Cfg.PLANS.meissel.cost)
			and int(world.state.plans_bought.get("meissel", 0)) == 1, "Meißel gekauft (150) und Ziegel herausgeschlagen (Client)")

func _crown_run() -> void:
	var banners := [0]
	world.layer_done.connect(func(_l, _b, _t, _n): banners[0] += 1)
	world.req_chat.rpc_id(1, "TEST_FINISH")
	for i in 80:
		await wait(0.25)
		if world.state.capstone_ready():
			break
	check(world.state.capstone_ready() and not world.state.can_place(world.state.capstone_id()), "Nur noch der Schlussstein fehlt – normal setzen geht nicht")
	await wait(1.0)
	check(banners[0] >= 1, "Schicht-Banner auf dem Client angekommen (%d)" % banners[0])
	var cap := world.state.capstone_id()
	world.req_place.rpc_id(1, cap)
	await wait(0.4)
	check(int(world.state.placed[cap]) == 0, "Schlussstein per Linksklick abgelehnt")
	await goto(world.state.layout.id_center(cap) + Vector3(-2.5, -Cfg.BRICK * 0.5 + 0.2, 0))
	for i in 20:
		await wait(0.25)
		if world.summit_total == 2 and world.summit.size() == 2:
			break
	check(world.summit_total == 2 and world.summit.size() == 2, "ZUM GIPFEL 2 / 2 auf dem Client (%d / %d)" % [world.summit.size(), world.summit_total])
	world.req_crown.rpc_id(1, "Testberg")
	await wait(1.0)
	var c: Dictionary = world.state.crowned
	check(not c.is_empty() and str(c.name) == "Testberg" and world.state.is_finished() and int(world.state.placed[cap]) == Cfg.MAT_GOLD
		and int(c.prestige.prestige) > 0, "Pyramide gekrönt: „Testberg“, goldene Spitze, Prestige %s" % Prestige.fmt(int(c.get("prestige", {}).get("prestige", 0))))
	var zb := {}
	for it in c.get("prestige", {}).get("items", []):
		if str(it.key) == "zierband":
			zb = it
	check(not zb.is_empty() and int(zb.value) == int(Prestige.frieze(world.state).len) * Prestige.FRIEZE_BONUS and "Schicht 6" in str(zb.desc) and int(Prestige.frieze(world.state).len) >= Prestige.FRIEZE_MIN,
		"Zierband auf der Tafel des Clients: %s" % str(zb.get("desc", "fehlt")))

func _pack_run() -> void:
	check(world.state.packup_active() and world.mothership != null, "Lager abbauen läuft, Mutterschiff auf dem Client")
	var basar := _first("basar")
	var n0 := world.state.packup_things()
	await goto((world.state.objects[basar].pos as Vector3) + Vector3(0, 0.1, 6.0))
	world.req_beam.rpc_id(1, "object", basar)
	await wait(0.6)
	check(not world.state.objects.has(basar) and world.state.packup_things() < n0, "Basar hochgebeamt (%d → %d Dinge)" % [n0, world.state.packup_things()])
	world.req_chat.rpc_id(1, "TEST_PACK")
	for i in 40:
		await wait(0.25)
		if world.state.packup_things() <= 1:
			break
	var nx := world.state.packup_next()
	check(world.state.packup_things() == 1 and not nx.is_empty(), "Nur noch ein Ding übrig (%d)" % world.state.packup_things())
	if not nx.is_empty():
		await goto(world._beam_pos(str(nx[0]), int(nx[1])) + Vector3(0, 0.1, 4.0))
		world.req_beam.rpc_id(1, str(nx[0]), int(nx[1]))
		await wait(0.8)
	check(bool(world.state.crowned.get("packed", false)) and world.state.packup_things() == 0, "Lager abgebaut – Abflug auf dem Client")

func _station_run() -> void:
	var hb := _first("hantelbank")
	await goto(world.state.objects[hb].pos + Vector3(1.5, 0.1, 1.5))
	world.req_station.rpc_id(1, hb)
	await wait(0.5)
	var me := multiplayer.get_unique_id()
	check(int(world.stations.get(me, -1)) == hb and me().station_oid == hb, "Auf die Hantelbank gelegt (Station auf dem Client gesetzt)")
	world.req_train_hit.rpc_id(1, hb, 3)
	await wait(0.4)
	world.req_station.rpc_id(1, -1)
	await wait(0.5)
	check(not world.stations.has(me) and me().station_oid == -1, "Wieder aufgestanden")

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
		for i in 80:   # 40 s: sieben Gäste laden gleichzeitig
			await wait(0.5)
			_max_roster = maxi(_max_roster, world.roster.size())
		print("HOST_MAX_ROSTER %d placed=%d layers=%d" % [_max_roster, world.state.placed_count, world.state.layout.layers])
		get_tree().quit()
		return
	await world.synced_changed
	await wait(2.0)
	var idx := int(str(args.get("name", "C0")).substr(1))
	await goto(world.state.layout.id_center(idx * 10) + Vector3(-1.5, -0.5, -1.8))
	for i in 20:
		me().global_position += Vector3(0.05, 0, 0)
		await wait(0.05)
	print("CLIENT %s roster=%d players=%d layers=%d total=%d placed=%d" % [world.my_name(), world.roster.size(), world.players_root.get_child_count(),
		world.state.layout.layers, world.state.layout.total, world.state.placed.size()])
	await wait(4.0)
	get_tree().quit()

## 0.9.8: Maschinen-Upgrade über das Netz, goldener Ziegel aus der Form.
func _upgrade098_run() -> void:
	var sb := _first("siebschale")
	if sb < 0:
		check(false, "Waschpfanne für den Upgrade-Test fehlt")
		return
	var coins0 := world.state.coins
	world.req_machine_upgrade.rpc_id(1, sb, "bowl")
	await wait(0.6)
	var o: Dictionary = world.state.objects[sb]
	check(int(o.up.bowl) == 1 and GoldSim.pan_cap(o) == 120 and world.state.coins == coins0 - 150,
		"Waschpfanne: Schale für 150 auf 120 verbessert, Client sieht es (%d Münzen weniger)" % (coins0 - world.state.coins))
	var rack := _first("rack")
	world.req_chat.rpc_id(1, "TEST_GOLDEN")
	await wait(0.8)
	check(bool(world.state.objects[rack].molds[0].get("gold", false)), "Goldener Ziegel liegt in der Form, Client sieht ihn")
	await goto(_rack_pos(rack))
	world.req_collect.rpc_id(1, rack)
	await wait(0.5)
	check((inv().stack as Array).has(Cfg.MAT_GOLD) and not world.state.objects[rack].molds[0].has("gold"), "Goldenen Ziegel aus der Form genommen")
	world.req_chat.rpc_id(1, "TEST_STACK_CLEAR")
	await wait(0.4)

## 0.9.9: Baumenü behält beim Suchen seine Größe (Rückmeldung von Nick: wuchs und schrumpfte je Buchstabe)
func _plans_menu_run() -> void:
	var hud: HUD = get_parent().hud
	var pm := PlansMenu.new()
	pm.world = world
	pm.hud = hud
	hud.add_child(pm)
	await wait(0.3)
	var sizes := []
	for q in ["", "s", "st", "sta", "z", "ziegel", "xyzq", ""]:
		pm._search.text = q
		pm._search.text_changed.emit(q)
		await get_tree().process_frame
		await get_tree().process_frame
		sizes.append(pm._panel.size)
	var same := true
	for sz in sizes:
		same = same and sz == sizes[0]
	check(same, "Baumenü bleibt beim Suchen gleich groß %s" % [sizes[0] if same else sizes])
	pm.close()
	await wait(0.2)

## 0.9.9: Konsole – nur der Host schaltet sie an; Geld, Händlerkarte, befreien, speichern, zurück
var _console_last := ""
var _console_ok := false
func _console_run() -> void:
	world.console_reply.connect(func(t, ok): _console_last = t; _console_ok = ok)
	var c0 := world.state.coins
	world.req_console.rpc_id(1, "geld 500")
	await wait(0.5)
	check(not _console_ok and world.state.coins < c0 + 500 and _console_last.contains("aus"), "Konsole aus: Befehl abgelehnt, keine 500 gutgeschrieben")
	check(not world.console_on, "Gast sieht: Konsole ist aus")
	world.req_console.rpc_id(1, "TEST_CONSOLE_ON")   # kein Befehl – Gäste können sie nicht einschalten
	world.set_console(true)                          # Gast ruft die Host-Funktion auf: wirkt nicht
	await wait(0.4)
	check(not world.console_on, "Gast kann die Konsole nicht einschalten")
	world.req_chat.rpc_id(1, "TEST_CONSOLE_ON")
	await wait(0.5)
	check(world.console_on, "Host schaltet die Konsole ein, Gast sieht es")
	world.req_console.rpc_id(1, "geld 1234")
	await wait(0.5)
	# Der Minutenlohn der Shabti kann genau in dieses Fenster fallen
	var dgeld := world.state.coins - c0
	check(_console_ok and (dgeld == 1234 or dgeld == 1234 - ShabtiSim.wage_total(world.state)), "geld 1234 kommt in der Teamkasse an (%d)" % (world.state.coins - c0))
	world.req_console.rpc_id(1, "karte sonnenobelisk")
	await wait(0.5)
	check(world.state.blueprints.has("sonnenobelisk"), "Händlerkarte gratis, Gast hat den Bauplan")
	# 0.9.17: neue Karten kommen beim Gast an
	var mv0 := world.state.move_mult(world.my_name())
	world.req_console.rpc_id(1, "karte schilflaeufer")
	world.req_console.rpc_id(1, "karte segen_strom")
	world.req_console.rpc_id(1, "karte zutat_ziegenmilch")
	await wait(0.6)
	check(world.state.shoes and is_equal_approx(world.state.move_mult(world.my_name()), mv0 * Cfg.SHOES_WALK_MULT), "Binsensohlen: Gast läuft 5 % schneller")
	check(world.state.boon_on("segen_strom") and HerdSim.in_pantry(world.state, "ziegenmilch"), "Segen Rückenwind läuft beim Gast, Ziegenmilch im Vorrat")
	# 0.9.18: Proviant-Kiste erscheint am Kai, der Gast trinkt eine Flasche
	world.req_console.rpc_id(1, "karte proviant_brause")
	await wait(0.6)
	var crate := -1
	for oid in world.state.objects:
		if HerdSim.is_crate(world.state.objects[oid]):
			crate = oid
	check(crate >= 0 and int(world.state.objects[crate].left) == Cfg.PROVISION_BOTTLES and world.views.has(crate), "Proviant-Kiste mit 6 Flaschen steht beim Gast am Kai")
	if crate >= 0:
		world.req_chat.rpc_id(1, "TEST_BELLY")
		me().global_position = (world.state.objects[crate].pos as Vector3) + Vector3(0, 1, 1.2)
		await wait(0.5)
		world.req_tray_drink.rpc_id(1, crate)
		await wait(0.6)
		check(world.state.objects.has(crate) and int(world.state.objects[crate].left) == Cfg.PROVISION_BOTTLES - 1
			and is_equal_approx(HerdSim.scoop_mult(world.state, world.my_name()), Cfg.BRAUSE_SCOOP), "Gast trinkt Perlbrause: noch 5 Flaschen, Schöpfen +25 %")
		# 0.9.21: Kiste in die Hand, selbst trinken (R) und den Host bedienen [V vI 0:47:40]
		world.req_carry.rpc_id(1, crate)
		await wait(0.6)
		check(world.state.held_of(world.my_name()) == crate, "Gast trägt die Kiste")
		world.req_serve.rpc_id(1, 0)
		await wait(0.6)
		var held_left := func() -> int:
			return int(world.state.held[crate].o.left) if world.state.held.has(crate) else -1
		check(held_left.call() == Cfg.PROVISION_BOTTLES - 2 and HerdSim.belly(world.state, world.my_name()) == 2, "Selbst trinken aus der Hand: noch 4, Bauch 2")
		var host_name := world.name_of(1)
		var hp := world.player_node(1)
		if hp:
			me().global_position = hp.global_position + Vector3(1.5, 0.5, 0)
			await wait(0.6)
			world.req_serve.rpc_id(1, 1)
			await wait(0.5)
			world.req_serve.rpc_id(1, 1)
			await wait(0.6)
			check(held_left.call() == Cfg.PROVISION_BOTTLES - 4 and HerdSim.belly(world.state, host_name) == 2
				and HerdSim.active(world.state, host_name, HerdSim.BRAUSE), "Gast reicht dem Host zwei Flaschen: Host hat die Wirkung, noch 2")
			world.req_serve.rpc_id(1, 1)
			await wait(0.6)
			check(held_left.call() == Cfg.PROVISION_BOTTLES - 4, "Host ist satt: keine Flasche weg")
		world.req_chat.rpc_id(1, "TEST_BELLY")
		world.req_chat.rpc_id(1, "TEST_CRATE1")
		await wait(0.6)
		check(held_left.call() == 1, "Kiste in der Hand: Flaschenzahl kommt beim Gast an")
		world.req_serve.rpc_id(1, 0)
		await wait(0.6)
		check(world.state.held_of(world.my_name()) < 0 and not world.state.held.has(crate) and not world.state.objects.has(crate), "Letzte Flasche getrunken: Kiste ist aus der Hand verschwunden")
	me().global_position = Vector3(30, 1, 30)
	world.req_console.rpc_id(1, "befreien")
	await wait(0.5)
	check(me().global_position.distance_to(Cfg.CONSOLE_FREE_POS) < 3.0, "befreien setzt mich ins Lager")
	# 0.9.96 Sprunggrenze: wer sich weit wegmeldet und sofort handelt, wird kurz abgewiesen
	var bench := _first("hantelbank")
	if bench >= 0:
		await wait(1.2)   # Schonfrist von „befreien“ (1,5 s) abwarten
		await goto(Vector3(150, 1, 150))
		me().global_position = (world.state.objects[bench].pos as Vector3) + Vector3(1.2, 0.2, 0)
		await wait(0.12)
		world.req_station.rpc_id(1, bench)
		await wait(0.15)
		var refused: bool = me().station_oid < 0
		await wait(0.5)
		world.req_station.rpc_id(1, bench)
		await wait(0.4)
		check(refused and me().station_oid == bench, "Sprunggrenze: direkt nach dem Sprung abgewiesen, kurz danach erlaubt")
		world.req_station.rpc_id(1, -1)
		await wait(0.4)
	world.req_console.rpc_id(1, "speichern")
	await wait(0.6)
	check(_console_ok, "speichern über die Konsole")
	var saved := world.state.coins
	world.req_console.rpc_id(1, "geld 777")
	await wait(0.5)
	check(world.state.coins == saved + 777, "Nach dem Speichern noch 777 dazu")
	world.req_console.rpc_id(1, "zurück")
	await wait(1.5)
	check(_console_ok and world.state.coins == saved and world.synced, "zurück: gespeicherter Stand geladen, Gast hat ihn (%d)" % world.state.coins)
	world.req_console.rpc_id(1, "quatsch")
	await wait(0.4)
	check(not _console_ok and _console_last.contains("hilfe"), "Unbekannter Befehl: Hinweis")
	world.req_chat.rpc_id(1, "TEST_CONSOLE_OFF")
	await wait(0.5)
	check(not world.console_on, "Host schaltet die Konsole wieder aus")
	var c1 := world.state.coins
	world.req_chat.rpc_id(1, "TEST_CONSOLE_HOST")
	await wait(0.6)
	check(not world.console_on and world.state.coins == c1 + 321, "Host benutzt die Konsole, obwohl sie für Gäste aus ist (%d)" % (world.state.coins - c1))
	world.req_console.rpc_id(1, "geld 5")
	await wait(0.4)
	check(not _console_ok and world.state.coins == c1 + 321, "Gast bleibt bei ausgeschalteter Konsole gesperrt")
