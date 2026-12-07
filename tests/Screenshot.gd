extends Node
## Hilfswerkzeug für Dokumentation/QA: optional Pyramide vorbefüllen (--demo <Ziegel>),
## Kamera positionieren (--cam x,y,z,yaw_deg,pitch_deg) und ein Bildschirmfoto speichern (--shot <png>).

var world: World
var args := {}

func _ready() -> void:
	if world == null:
		await get_tree().create_timer(2.0).timeout
		get_viewport().get_texture().get_image().save_png(str(args.shot))
		print("SHOT gespeichert: ", args.shot)
		get_tree().quit()
		return
	if world.synced:
		_run()
	else:
		world.synced_changed.connect(_run, CONNECT_ONE_SHOT)

func _run() -> void:
	if args.has("demo") and world.is_server():
		var n := mini(int(args.demo), world.state.layout.total)
		var id := 0
		var done := 0
		while done < n and id < world.state.layout.total:
			if world.state.can_place(id, true):
				world.state.apply_place(id, Cfg.MAT_PLAIN)
				done += 1
			id += 1
		world._apply_full_state()
	if args.has("spawn") and world.is_server():
		var i := 0
		for t in str(args.spawn).split(","):
			var oid := world.state.add_object(t, Vector3(-4 + i * 5, 0, -72), PI, false)
			if t == "karren":
				world.state.objects[oid].bricks = [1, 1, 1, 2, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]
			if t == "polierstein":
				world.state.objects[oid].mud = 9
				world.state.objects[oid].progress = 0.6
				if args.has("pworker"):   # echter Shabti am Polierstein: der Server setzt die Arbeitsbewegung selbst
					world.state.coins = 100000   # sonst streiken sie beim ersten Lohn
					ShabtiSim.refresh_offers(world.state)
					var nw := clampi(int(args.pworker), 1, 2)   # --pworker 2: Mannschaft 2, zwei Shabti
					world.state.objects[oid].up.crew = nw - 1
					for k in nw:
						var psid := ShabtiSim.buy(world.state, k, world.state.objects[oid].pos + Vector3(0, 0, 1.5 + k))
						world.state.shabti[psid].job = oid
			if t == "tretrad" and args.has("tworker"):   # 0.9.121: --tworker N (1–3) Shabti laufen nebeneinander im Tretrad
				world.state.coins = 100000
				var tn := clampi(int(args.tworker), 1, 3)
				world.state.objects[oid].up.crew = tn - 1
				for k in tn:
					ShabtiSim.refresh_offers(world.state)
					var tsid := ShabtiSim.buy(world.state, 0, world.state.objects[oid].pos + Vector3(0, 0, 2.0 + k))
					world.state.shabti[tsid].job = oid
			if t == "siebschale" and args.has("sworker"):   # 0.9.42: --sworker N (1–2) Shabti auf den Podesten
				world.state.objects[oid].ton = 5000
				world.state.coins = 100000
				var sn := clampi(int(args.sworker), 1, 2)
				world.state.objects[oid].up.crew = sn - 1
				for k in sn:
					ShabtiSim.refresh_offers(world.state)
					var ssid := ShabtiSim.buy(world.state, 0, world.state.objects[oid].pos + Vector3(0, 0, 2.5 + k))
					world.state.shabti[ssid].job = oid
			if t == "polierrad" and args.has("rworker"):   # 0.9.42: --rworker N (1–4) Shabti an den Speichen, Rad mit Ziegeln
				world.state.objects[oid].inp = [1, 1, 1]
				world.state.coins = 100000   # sonst streiken sie (Lohn)
				var rn := clampi(int(args.rworker), 1, 4)
				world.state.objects[oid].up.crew = maxi(0, rn - 2)
				for k in rn:
					ShabtiSim.refresh_offers(world.state)
					var rsid := ShabtiSim.buy(world.state, 0, world.state.objects[oid].pos + Vector3(0, 0, 2.5 + k))
					world.state.shabti[rsid].job = oid
			i += 1
		world._apply_full_state()
	# 0.9.3: Steinrampen im Zickzack am Südrand (mit --demo 7300 für drei fertige Schichten)
	if args.has("ramps") and world.is_server():
		var ws := world.state
		var half := int(ws.layout.base_side / 2)
		var i0 := -4
		ws.add_object("steinrampe", BeltSim.tile_center(ws, BeltSim.key(i0, -(half + 1), 0)), WorldState.yaw_of_dir(1))
		ws.add_object("steinrampe", BeltSim.tile_center(ws, BeltSim.key(i0, -half, 1)), WorldState.yaw_of_dir(3))
		ws.add_object("steinrampe", BeltSim.tile_center(ws, BeltSim.key(i0, -half + 1, 2)), WorldState.yaw_of_dir(1))
		var kr := ws.add_object("karren", BeltSim.tile_center(ws, BeltSim.key(i0 - 3, -(half + 2), 0)), PI * 0.5)
		ws.objects[kr].bricks = [1, 1, 2, 1, 1, 1, 2, 1, 1, 1]
		world._apply_full_state()
		# 0.9.92: --rampcart 1 – Spieler unten an der ersten Rampe, Blick bergauf, schiebt den Karren
		if args.has("rampcart"):
			var dv: Vector2i = BeltSim.DIRS[1]
			var up := Vector3(dv.x, 0, dv.y)
			var pl: Node3D = world.player_node(multiplayer.get_unique_id())
			pl.global_position = BeltSim.tile_center(ws, BeltSim.key(i0, -(half + 1), 0)) - up * 3.2 + Vector3(0, 0.3, 0)
			pl.set("_yaw", atan2(-up.x, -up.z))
			ws.objects[kr].pusher = world.my_name()
			await get_tree().create_timer(1.5).timeout
			print("RAMPCART spieler=", pl.global_position, " karren=", ws.objects[kr].pos)
	# 0.9.5: Ziegelgröße prüfen – N Ziegel in der Hand, ein Formenregal und lose Ziegel vor der Kamera (Kamera bei 0,1.6,-60 Blick -z)
	if args.has("bricks") and world.is_server():
		var ws := world.state
		var st: Array = []
		for i in int(args.bricks):
			st.append(Cfg.MAT_PLAIN)
		ws.ensure_player(world.my_name()).stack = st
		ws.add_object("rack", Vector3(-2.5, 0, -66), 0.0, false)
		for i in 3:
			ws.loose[ws.new_id()] = {"mat": Cfg.MAT_PLAIN, "pos": Vector3(1.0 + i * 1.6, Cfg.LOOSE_BRICK * 0.5, -65.0 - i * 0.7), "rot": Vector3(0, 0.3 * i, 0)}
		world._apply_full_state()
	# 0.9.8: Formenregal mit einem goldenen Ziegel in der ersten Form, die zweite normal getrocknet (Kamera z. B. 0,1.6,-61 Blick -z)
	if args.has("goldmold") and world.is_server():
		var ws := world.state
		var rk := ws.add_object("rack", Vector3(-1.0, 0, -66), 0.0, false)
		for i in 2:
			var m: Dictionary = ws.objects[rk].molds[i]
			m.state = WorldState.MOLD_READY
			m.clay = Cfg.MOLD_CLAY_G
			m.t_left = 0.0
			if i == 0:
				m["gold"] = true
		world._apply_full_state()
	# 0.9.7: Teeküche – eine braut mit heißer Glut, eine ist fertig, daneben ein Tablett; eigene Getränke in der Segensleiste
	if args.has("herd") and world.is_server():
		var ws := world.state
		var h1 := ws.add_object("herd", Vector3(-9, 0, -93), 0.0)
		HerdSim.start_brew(ws, ws.objects[h1], "wasser", "tee", 1.0, 0.7)
		ws.objects[h1].heat = 0.9
		ws.objects[h1].prog = 0.55
		var h2 := ws.add_object("herd", Vector3(-4, 0, -93), 0.0)
		ws.pantry["sirup"] = true
		HerdSim.start_brew(ws, ws.objects[h2], "tee", "sirup", 1.0, 0.5)
		ws.objects[h2].prog = 1.0
		HerdSim.tick(ws, 0.1)
		var tid := ws.add_object("tablett", Vector3(-6.5, 0, -90.5), 0.0)
		ws.objects[tid].merge({"drink": "dattelkuehle", "q": 0.82, "fx": "dattelkuehle", "left": 3, "a": "wasser", "b": "datteln", "share": 0.6}, true)
		if str(args.get("menu", "")) == "herd":   # 0.9.66: freie Teeküche fürs Menü, alle Zutaten und Rezepte da
			for z in ["honig", "gerste", "ziegenmilch"]:
				ws.pantry[z] = true
			for rid in Cfg.HERD_RECIPES:
				if not ws.recipes.has(rid):
					ws.recipes.append(rid)
			var hp := Vector3(1.5, 0, -93)
			if world.local_player != null:   # 0.9.122: nahe am Spieler, sonst schließt sich das Menü (> 7 m)
				hp = world.local_player.global_position + Vector3(0, 0, -3)
				hp.y = 0.0
			ws.add_object("herd", hp, 0.0)
		var me := ws.ensure_player(world.my_name())
		me.drinks = {"sirupsprung": ws.play_time + 106.0, HerdSim.SIDE: ws.play_time + 37.0}
		me.belly = [ws.play_time + 106.0]
		world._apply_full_state()
	# 0.9.18: Proviant-Kiste (volle und angebrochene) vor der Kamera, Perlbrause in der Segensleiste
	if args.has("brause") and world.is_server():
		var ws := world.state
		var c1 := ws.add_object("tablett", Vector3(-3.0, 0, -90.5), 0.3)
		ws.objects[c1].merge(HerdSim.provision_crate(), true)
		var c2 := ws.add_object("tablett", Vector3(-1.6, 0, -90.8), -0.2)
		ws.objects[c2].merge(HerdSim.provision_crate(), true)
		ws.objects[c2].left = 2
		var me2 := ws.ensure_player(world.my_name())
		me2.drinks = {HerdSim.BRAUSE: ws.play_time + 95.0}
		me2.belly = [ws.play_time + 95.0]
		world._apply_full_state()
	# 0.9.21: Kiste mit 4 Flaschen in der Hand (--serve 1), dazu ein Freund vor der Kamera (--serve 2)
	if args.has("serve") and world.is_server():
		var ws := world.state
		var c3 := ws.add_object("tablett", Vector3(0, 0, -88), 0.0)
		ws.objects[c3].merge(HerdSim.provision_crate(), true)
		ws.objects[c3].left = 4
		ws.pick_up(c3, world.my_name())
		world._apply_full_state()
	# 0.9.24: Gebäude in der Hand, durchscheinendes Modell als Vorschau (--carry <typ>)
	if args.has("carry") and world.is_server():
		var ws := world.state
		var co := ws.add_object(str(args.carry), Vector3(6, 0, -88), 0.0)
		ws.pick_up(co, world.my_name())
		world._apply_full_state()
	# 0.9.91: --footprints 1 misst die Modellgröße jedes Bauplans (halbe Ausdehnung x/z) gegen WorldState.footprint
	if args.has("footprints") and world.is_server():
		var ws := world.state
		var ids := {}
		var i := 0
		for t in Cfg.PLANS:
			if WorldState.is_deck(t) or t in ["steinrampe"] or Cfg.PLANS[t].get("belt", false):
				continue
			ids[t] = ws.add_object(t, Vector3(-150 + (i % 12) * 14, 0, -150 + (i / 12) * 14), 0.0)
			i += 1
		world._apply_full_state()
		await get_tree().create_timer(1.0).timeout
		for t in ids:
			var v: Node3D = world.views.get(ids[t])
			if v == null:
				print("FP ", t, " keine Ansicht")
				continue
			var box := AABB()
			var first := true
			for n in v.find_children("*", "MeshInstance3D", true, false):
				var mi := n as MeshInstance3D
				if not mi.is_visible_in_tree():
					continue
				if (mi.global_transform * mi.get_aabb()).position.y - ws.objects[ids[t]].pos.y > 0.8:
					continue   # nur Teile, die bis zum Boden reichen (Trichterköpfe, Arme dürfen überragen)
				var bb := mi.global_transform * mi.get_aabb()
				box = bb if first else box.merge(bb)
				first = false
			var c: Vector3 = ws.objects[ids[t]].pos
			print("FP %s x=%.2f..%.2f z=%.2f..%.2f" % [t, box.position.x - c.x, box.end.x - c.x, box.position.z - c.z, box.end.z - c.z])
	# 0.9.90: --dryshow 1 stellt Formgestell (mit Lehm), Brennofen, Ziegelkiste, Lehmtrichter und Ventilator zusammen (Tooltips 0.9.87–0.9.89)
	if args.has("dryshow") and world.is_server():
		var ws := world.state
		var rk := ws.add_object("rack", Vector3(0, 0, -80), 0.0)
		ws.add_object("brennofen", Vector3(2.4, 0, -80), 0.0)
		ws.add_object("crate", Vector3(-2.2, 0, -80), 0.0)
		ws.add_object("hopper", Vector3(0, 0, -82.6), 0.0)
		ws.add_object("fan", Vector3(-2.2, 0, -83), 0.0)
		ws.pour_into_rack(rk, 2400)
		world._apply_full_state()
	# 0.9.82: --carryshabti T trägt einen Shabti aus Material T (0–3) in den Händen
	if args.has("carryshabti") and world.is_server():
		var ws := world.state
		ShabtiSim.refresh_offers(ws)
		var csid := ShabtiSim.buy(ws, 0, Vector3(6, 0, -88))
		ws.shabti[csid].tier = clampi(int(args.carryshabti), 0, 3)
		ws.shabti[csid].carried_by = world.my_name()
		(ws.ensure_player(world.my_name()).carried as Array).append(csid)
		world._apply_full_state()
	# 0.9.83: --freeshabti T stellt einen Shabti ohne Arbeit aus Material T bei (0, 0, -84) hin
	if args.has("freeshabti") and world.is_server():
		var ws := world.state
		ws.coins = 100000   # sonst Streik beim ersten Lohn
		ShabtiSim.refresh_offers(ws)
		var fsid := ShabtiSim.buy(ws, 0, Vector3(0, 0, -84))
		ws.shabti[fsid].tier = clampi(int(args.freeshabti), 0, 3)
		ws.shabti[fsid].strike = args.has("strikeshabti")   # 0.9.98: --strikeshabti 1 zeigt die Streik-Faust
		world._apply_full_state()
	# 0.9.7: Sänfte mit vier Trägern an den Stangen
	if args.has("litter") and world.is_server():
		var ws := world.state
		# 0.9.78: --climb S stellt die Sänfte 3 m vor die Pyramidenkante (Blick zur Mitte) und fährt S Sekunden darauf zu
		var lpos := ws.layout.center + Vector3(0, 0, -(ws.layout.base_side * Cfg.BRICK * 0.5 + 3.0)) if args.has("climb") else Vector3(-2, 0, -92)
		var lit := ws.add_object("saenfte", Vector3(lpos.x, 0, lpos.z), PI if args.has("climb") else 0.4)
		ShabtiSim.refresh_offers(ws)
		for i in Cfg.LITTER_BEARERS:
			var sid := ShabtiSim.buy(ws, 0, ShabtiSim.litter_spot(ws.objects[lit], i))
			ws.shabti[sid].job = lit
		# 0.9.26: --ride 1 setzt die eigene Figur hinein (Sitzhaltung prüfen, mit --tp 1/2)
		if args.has("ride"):
			ws.objects[lit].rider = world.my_name()
			if world.local_player:
				world.local_player.global_position = ws.objects[lit].pos
				world.local_player._yaw = float(ws.objects[lit].rot)
				world.local_player.rotation.y = float(ws.objects[lit].rot)
		world._apply_full_state()
	# 0.9.6: Blockade-Hinweis – Lagerhaus und Band auf der aktuellen Schicht (mit --demo 7300: Schicht 4)
	if args.has("block") and world.is_server():
		var ws := world.state
		ws.add_object("lager", BeltSim.tile_center(ws, BeltSim.key(5, -20, 3)), 0.0)
		BeltSim.add_tile(ws, BeltSim.key(-2, -21, 3), "schilfband", 1)
		world._apply_full_state()
	# 0.9.5: Schrägaufzug am Fuß der Südseite (mit --demo 7300) und ein getragener Ventilator in den Händen
	if args.has("lift") and world.is_server():
		var ws := world.state
		var half := int(ws.layout.base_side / 2)
		var lp := ws.lift_place(BeltSim.tile_center(ws, BeltSim.key(6, -(half + 1), 0)))
		if not lp.has("err"):
			ws.add_object("schlittenaufzug", lp.pos, lp.rot)
		var fid := ws.add_object("fan", Vector3(40, 0, -80), 0.0)
		ws.pick_up(fid, world.my_name())
		world._apply_full_state()
	# 0.9.4: Baugerüste an der Südseite (mit --demo 7300): klein auf Stufe 2 mit Band, breit auf Stufe 3 mit Lager
	if args.has("decks") and world.is_server():
		var ws := world.state
		var half := int(ws.layout.base_side / 2)
		var south := WorldState.yaw_of_dir(2)
		ws.add_object("geruest", BeltSim.tile_center(ws, BeltSim.key(-8, -half, 2)), south)
		ws.add_object("geruest_breit", BeltSim.tile_center(ws, BeltSim.key(4, -(half - 1), 3)), south)
		for i in [-8, -9]:
			BeltSim.add_tile(ws, BeltSim.key(i, -half - 1, 2), "schilfband", 1)
		ws.add_object("lager", BeltSim.tile_center(ws, BeltSim.key(3, -(half - 1), 3)), 0.0)
		world._apply_full_state()
		print("DECKS lager=", BeltSim.tile_center(ws, BeltSim.key(3, -(half - 1), 3)))
	# 0.9.35: Shabti-Markt mit Schildern, Gong und einem verkauften Platz (--market 1)
	if args.has("market") and world.is_server():
		ShabtiSim.refresh_offers(world.state)
		world.state.offers[0] = {"name": "Iti", "tier": 3, "str": 10, "spd": 9, "sta": 11, "skl": 8, "traits": ["feine_haende", "vorsaenger", "spatz"], "price": 0}
		ShabtiSim.buy(world.state, 1, Vector3(10, 0, -86), "Nick")
		world.state.offer_t = 133.0
		world._send_offers()
		world._apply_full_state()
	if args.has("shabti") and world.is_server():
		ShabtiSim.refresh_offers(world.state)
		world.state.offers[0] = {"name": "Iti", "tier": 1, "str": 6, "spd": 5, "sta": 4, "skl": 6, "traits": ["feine_haende", "vorsaenger"], "price": 865}
		for k in int(args.shabti):
			var sid := ShabtiSim.buy(world.state, 0 if k == 0 else 1, Vector3(-6 + k * 2.2, 0, -70))
			world.state.shabti[sid].job = -1 if k % 2 == 0 else 0
		if args.has("traits") and not world.state.shabti.is_empty():   # 0.9.19: Eigenschaften im Profil zeigen (mit „+“ getrennt)
			world.state.shabti[world.state.shabti.keys()[0]].traits = Array(str(args.traits).split("+"))
		if args.has("poses"):   # 0.9.23: Nickerchen, Innehalten, Stolpern nebeneinander
			var ks: Array = world.state.shabti.keys()
			for k in mini(ks.size(), 3):
				var sh: Dictionary = world.state.shabti[ks[k]]
				sh.pose = ["nap", "think", "trip"][k]
				sh.nap_until = 99999.0
		if args.has("sload"):   # 0.9.75: jeder zweite Shabti trägt Ziegel, die anderen Lehm (Armhaltung)
			var k2 := 0
			for sid in world.state.shabti:
				world.state.shabti[sid].job = -1
				if k2 % 2 == 0:
					world.state.shabti[sid].load = [1, 1]
				else:
					world.state.shabti[sid].clay = 1
				k2 += 1
		world._send_offers()
		world._apply_full_state()
	if args.has("armgold") and world.is_server() and not world.state.shabti.is_empty():   # 0.9.67: erster Shabti in den Armen, 1 = als Gold-Shabti mit Blattgold
		var gid: int = world.state.shabti.keys()[0]
		if int(args.armgold) == 1:
			ShabtiSim.make_gold(world.state.shabti[gid])
		(world.state.ensure_player(world.my_name()).carried as Array).append(gid)
		world._apply_full_state()
	if args.has("belts") and world.is_server():
		var ws := world.state
		var c := ws.add_object("crate", BeltSim.tile_center(ws, BeltSim.key(10, -30, 0)), 0.0)
		for i in 30:
			ws.objects[c].bricks.append(2 if i % 3 == 0 else 1)
		for i in range(11, 16):
			BeltSim.add_tile(ws, BeltSim.key(i, -30, 0), "schilfband", 1)
		BeltSim.add_tile(ws, BeltSim.key(16, -30, 0), "splitter", 1)
		for i in range(17, 20):
			BeltSim.add_tile(ws, BeltSim.key(i, -30, 0), "schilfband", 1)
		ws.add_object("lager", BeltSim.tile_center(ws, BeltSim.key(21, -30, 0)), 0.0)
		for j in range(-31, -35, -1):
			BeltSim.add_tile(ws, BeltSim.key(16, j, 0), "schilfband", 2)
		BeltSim.add_tile(ws, BeltSim.key(16, -35, 0), "sortierer", 2)
		for j in range(-29, -26):
			BeltSim.add_tile(ws, BeltSim.key(16, j, 0), "schilfband", 0)
		BeltSim.add_tile(ws, BeltSim.key(16, -26, 0), "rampe", 0)
		for j in range(-25, -21):
			BeltSim.add_tile(ws, BeltSim.key(16, j, 1), "schilfband", 0)
		for i in range(4, 9):
			BeltSim.add_tile(ws, BeltSim.key(i, -27, 0), "rollsteig", 1)
		for t in 120:
			BeltSim.tick(ws, 0.1, true)
		world._apply_full_state()
	if args.has("refine") and world.is_server():
		var ws := world.state
		var rad := ws.add_object("polierrad", BeltSim.tile_center(ws, BeltSim.key(12, -30, 0)), 0.0)
		for i in 14:
			ws.objects[rad].inp.append(1)
		ws.objects[rad].out = [2, 2, 2]
		ws.objects[rad].up = {"zeit": 1, "bin": 1, "crew": 0}
		ws.offers = [
			{"name": "Renef", "tier": 1, "str": 4, "spd": 4, "sta": 4, "skl": 5, "traits": [], "price": 100},
			{"name": "Matteo", "tier": 0, "str": 3, "spd": 3, "sta": 3, "skl": 3, "traits": [], "price": 100}]
		for k in 2:
			var sid := ShabtiSim.buy(ws, k, ws.objects[rad].pos + Vector3(1.4 if k == 0 else -1.4, 0, 0.6))
			ws.shabti[sid].job = rad
		var ofen := ws.add_object("glasurofen", BeltSim.tile_center(ws, BeltSim.key(16, -30, 0)), 0.0)
		ws.objects[ofen].inp = [2, 2]
		ws.objects[ofen].out = [3, 3, 3]
		var pr := ws.add_object("druckpresse", BeltSim.tile_center(ws, BeltSim.key(20, -30, 0)), 0.0)
		ws.objects[pr].inp = [1, 1, 1]
		ws.objects[pr].out = [5, 5]
		var kur := ws.add_object("handkurbel", BeltSim.tile_center(ws, BeltSim.key(20, -27, 0)), 0.0)
		for j in range(-29, -27):
			PowerSim.add_piece(ws, BeltSim.key(20, j, 0), "welle", 0)
		ws.objects[kur].crank_until = 99999.0
		var bank := ws.add_object("schreiberbank", BeltSim.tile_center(ws, BeltSim.key(24, -30, 0)), 0.0)
		ws.objects[bank].inp = [1, 1, 1]
		ws.objects[bank].out = [Cfg.carved_mat(Cfg.MAT_PLAIN, 0.9)]
		ws.objects[bank].progress = 0.4
		ws.rebuild_caches()
		PowerSim.solve(ws)
		world._apply_full_state()
	if args.has("gold") and world.is_server():
		var ws := world.state
		var sb := ws.add_object("siebschale", BeltSim.tile_center(ws, BeltSim.key(12, -30, 0)), 0.0)
		ws.objects[sb].ton = 4000
		ws.objects[sb].charge = 6000
		ws.objects[sb].pan = 24
		var tg := ws.add_object("goldtiegel", BeltSim.tile_center(ws, BeltSim.key(16, -30, 0)), 0.0)
		var g: Dictionary = ws.objects[tg]
		g.chips = 31
		g.liq = 12.0
		g.heat = 0.75
		g.inp = [1, 1, 1]
		g.out = [4]
		g.up = {"tiegel": 0, "guss": 1, "hitze": 0, "bin": 1, "crew": 0}
		var tr := ws.add_object("goldtruhe", BeltSim.tile_center(ws, BeltSim.key(19, -30, 0)), 0.0)
		ws.objects[tr].gold = 120
		# 0.9.47: Band von der Waschpfanne zu einer zweiten Truhe, Splitter unterwegs
		for j in range(-31, -34, -1):
			BeltSim.add_tile(ws, BeltSim.key(12, j, 0), "schilfband", 2)
		ws.add_object("goldtruhe", BeltSim.tile_center(ws, BeltSim.key(12, -34, 0)), 0.0)
		for j in range(-31, -34, -1):
			BeltSim.put(ws, BeltSim.key(12, j, 0), Cfg.MAT_GOLDCHIP)
		var wg := ws.add_object("wiegesieb", BeltSim.tile_center(ws, BeltSim.key(23, -30, 0)), 0.0)
		ws.objects[wg].ton = 9000
		ws.objects[wg].charge = 12000
		ws.objects[wg].pan = 40
		var kur := ws.add_object("handkurbel", BeltSim.tile_center(ws, BeltSim.key(23, -27, 0)), 0.0)
		for j in range(-29, -27):
			PowerSim.add_piece(ws, BeltSim.key(23, j, 0), "welle", 0)
		ws.objects[kur].crank_until = 99999.0
		ws.rebuild_caches()
		PowerSim.solve(ws)
		var me := ws.ensure_player(world.my_name())
		me.gold = int(args.get("handgold", 0))
		world._apply_full_state()
		world._send_inv(world.my_name())
	if args.has("monuments") and world.is_server():
		# Alle fünf Monumente nebeneinander: vollendet und halb gefüllt
		var ws := world.state
		var x := -24.0
		var fill := float(args.get("monuments", "1"))
		for t in ["obelisk", "anubis", "tempel", "sphinx", "koloss"]:
			var m := ws.add_object(t, Vector3(x, 0, -100), PI)
			ws.objects[m].filled = int(round(float(Cfg.PLANS[t].need) * fill))
			ws.objects[m].qsum = float(ws.objects[m].filled) * 1.36
			if fill >= 1.0:
				ws.blessings[t] = 1.36
			x += 12.0
		world._apply_full_state()
		world.blessings_changed.emit()
	if args.has("clay") and world.is_server():
		# Lehmhaufen → Band → Tontrichter, daneben ein Tonschöpfer am Ufer
		var ws := world.state
		var t0 := BeltSim.world_to_tile(ws, Vector3(-14, 0, -96))
		var c := BeltSim.unkey(t0)
		var heap := ws.add_object("lehmhaufen", BeltSim.tile_center(ws, t0), 0.0)
		ws.objects[heap].clay = 26000
		for i in range(1, 5):
			BeltSim.add_tile(ws, BeltSim.key(c.x + i, c.y, 0), "schilfband", 1)
		var hop := ws.add_object("hopper", BeltSim.tile_center(ws, BeltSim.key(c.x + 5, c.y, 0)), 0.0)
		ws.objects[hop].clay = 9000
		for i in range(1, 4):
			BeltSim.put(ws, BeltSim.key(c.x + i, c.y, 0), Cfg.MAT_CLAY)
		var bag := ws.add_object("tonschoepfer", Vector3(-24, 0, -100), 0.0)
		ws.objects[bag].acc = 28000.0   # Kasten zu 70 % voll (0.9.12)
		ws.add_object("rack", Vector3(-24, 0, -96.5), 0.0)
		ws.rebuild_caches()
		world._apply_full_state()
	if args.has("mudwheel") and world.is_server():
		# 0.9.22: Schlammschöpfrad am Ufer mit halbvollem Trog und Formenregal daneben
		var ws2: WorldState = world.state
		var mw := ws2.add_object("schlammrad", Vector3(-10, 0, -100), 0.0)
		ws2.objects[mw].acc = 6000.0
		ws2.objects[mw].dv = 1.0
		ws2.add_object("rack", Vector3(-7, 0, -100), 0.0)
		ws2.rebuild_caches()
		world._apply_full_state()
	if args.has("hut") and world.is_server():
		# Schattenhütte mit zwei sitzenden Figuren (Öffnung zur Kamera)
		var hp := Vector3(-4.0, 0, -96.0)
		world.state.add_object("schattenhuette", hp, PI)
		world._apply_full_state()
		for i in 2:
			var a := Avatar.new()
			a.setup(["Nick", "Sterzik"][i], [Color(0.16, 0.30, 0.70), Color(0.7, 0.2, 0.2)][i])
			world.add_child(a)
			a.global_position = hp + Vector3((i - 1) * 1.1, 0.0, 0.85).rotated(Vector3.UP, PI)
			a.rotation.y = PI
			a.set_station("sit")
	if args.has("trader") and world.is_server():
		# Händler sofort anlegen lassen (Boot fährt ein)
		world.state.placed_count = maxi(world.state.placed_count, Cfg.TRADER_UNLOCK)
		var rng := RandomNumberGenerator.new()
		rng.seed = 3
		if args.has("offers"):   # 0.9.17: bestimmte Karten zeigen, z. B. --offers segen_ra+zutat_sirup+schilflaeufer
			world.state.forced_offers = Array(str(args.offers).split("+"))
		if world.state.kai_id() < 0:   # 0.9.36: der Kai ist ein Bauplan
			var kid := world.state.add_object("nilkai", WorldState.KAI_POS, 0.0)
			world.ev_obj_add.rpc(kid, world.state.objects[kid], world.state.coins, world.state.plans_bought)
		world.state.trader_tick(Cfg.TRADER_AWAY + 1.0, rng)
		if args.has("order"):   # 0.9.36: erste Karte mit Waren annehmen → Lieferkarte im HUD
			for i in (world.state.trader.offers as Array).size():
				if not (world.state.trader.offers[i].need as Dictionary).is_empty():
					world.state.trader.active = i
					world.state.trader.t = Cfg.TRADER_ORDER_STAY
					var k0: String = (world.state.trader.offers[i].need as Dictionary).keys()[0]
					world.state.trader.got[k0] = int(world.state.trader.offers[i].need[k0]) / 3
					break
		world.ev_trader.rpc(world.state.trader)
		if args.has("delivered") and int(world.state.trader.active) >= 0:   # 0.9.37: „GELIEFERT!“ (mit --delay 1)
			await get_tree().create_timer(1.0).timeout
			world.state.trader.got = (world.state.trader.offers[int(world.state.trader.active)].need as Dictionary).duplicate()
			world._trader_check()
	if (args.has("finish") or args.has("ending")) and world.is_server():
		# Pyramide bis auf die Spitze füllen (glasiert, Außenringe golden), Statistik für die Tafel
		var ws := world.state
		if args.has("fries"):
			# 0.9.20: 30 geschnitzte Ziegel um eine Ecke auf Schicht 6 (wie das Band im Video)
			var r5 := Prestige.ring_ids(ws.layout, 5)
			for k in range(98, 128):   # Vorderseite (zur Kamera) und um die Ecke bei Ringplatz 120
				if int(ws.placed[r5[k]]) == 0:
					ws.apply_place(r5[k], Cfg.MAT_CARVED)
		for id in ws.layout.total:
			if int(ws.placed[id]) == 0 and id != ws.capstone_id():
				var c := ws.layout.decode(id)
				var s2 := ws.layout.side(c.x)
				var edge := c.y == 0 or c.z == 0 or c.y == s2 - 1 or c.z == s2 - 1
				ws.apply_place(id, Cfg.MAT_GOLD if edge and c.x % 5 == 2 else (Cfg.MAT_CARVED if id % 11 == 0 else Cfg.MAT_GLAZED))
		ws.pending_layers.clear()
		ws.play_time = 9 * 3600.0 + 660.0
		var me := world.my_name()
		ws.stat_add(me, "hand", 21000)
		ws.stat_add(me, "gold", 900)
		ws.stat_add(me, "hired", 23)
		ws.stat_add("Sterzik", "clay_g", 420000)
		ws.stat_add("Sterzik", "trolley", 1800)
		ws.stat_add("Sterzik", "bazaar", 12500)
		ws.shabti_placed = 600
		ws.ensure_player(me).stack = [Cfg.MAT_GOLD]
		world._apply_full_state()
		if args.has("ending"):
			var cap := ws.capstone_id()
			ws.apply_place(cap, Cfg.MAT_GOLD, me)
			ws.crowned = {"name": str(args.get("pname", "Lehmgebirge")), "by": me, "date": "2026-12-01", "time": ws.play_time, "cap": Cfg.MAT_GOLD}
			ws.crowned.prestige = Prestige.compute(ws)
			world._apply_full_state()
			world.ev_crowned.rpc(ws.crowned)
			if args.has("packup"):
				await get_tree().process_frame
				for c in get_parent().hud.get_children():
					if c is EndingView:
						c.close()
				for nm in ["basar", "schabti_markt"]:
					for oid in ws.objects.keys():
						if ws.objects[oid].type == nm:
							world._beam("object", oid)
							break
				world.mothership.global_position = Vector3(8, 40, WorldState.CAMP_Z - 2)
				world.mothership.beam_to(Vector3(-12, 0, -78))
			if args.has("fries"):
				await get_tree().process_frame
				for c in get_parent().hud.get_children():
					if c is EndingView:
						for it in ws.crowned.prestige.items:
							c._reveal(it)
							c._idx += 1
							if str(it.key) == "zierband":
								break
						c._wait = 999.0
			if args.has("instant"):
				await get_tree().process_frame
				for c in get_parent().hud.get_children():
					if c is EndingView:
						c._show_final()
	if args.has("prestige") and world.is_server():
		# 0.9.68: Ring Schicht 1 geschnitzt, Ring Schicht 2 golden, dann Tafel sofort (Fries/Goldring pruefen)
		var ws := world.state
		for id in Prestige.ring_ids(ws.layout, 0):
			ws.apply_place(id, Cfg.MAT_CARVED)
		for id in Prestige.ring_ids(ws.layout, 1):
			ws.apply_place(id, Cfg.MAT_GOLD)
		var me := world.my_name()
		ws.play_time = 9 * 3600.0
		ws.crowned = {"name": "Lehmgebirge", "by": me, "date": "2026-12-01", "time": ws.play_time, "cap": Cfg.MAT_GOLD}
		ws.crowned.prestige = Prestige.compute(ws)
		world._apply_full_state()
		world.ev_crowned.rpc(ws.crowned)
		await get_tree().process_frame
		for c in get_parent().hud.get_children():
			if c is EndingView:
				for it in ws.crowned.prestige.items:
					c._reveal(it)
					c._idx += 1
				c._wait = 999.0
	if args.has("banner"):
		get_parent().hud._on_layer_done(22, 314, "Nick", 49)
	if args.has("avatar"):
		# Vorschau der Spielerfigur: stehend, mit Ziegeln, auf der Hantelbank, auf dem Laufband
		var cols := [Color(0.16, 0.30, 0.70), Color(0.7, 0.2, 0.2), Color(0.2, 0.55, 0.3), Color(0.55, 0.3, 0.7)]
		var poses := [["Sterzik", "", 0], ["Nick", "", 4], ["Bank", "bench", 0], ["Lauf", "tread", 0]]
		var bench := Vector3.ZERO
		var tread := Vector3.ZERO
		for o in world.state.objects:
			if world.state.objects[o].type == "hantelbank":
				bench = world.state.objects[o].pos
			if world.state.objects[o].type == "laufband":
				tread = world.state.objects[o].pos
		for i in poses.size():
			var a := Avatar.new()
			a.setup(poses[i][0], cols[i])
			world.add_child(a)
			match str(poses[i][1]):
				"bench":
					a.global_position = bench
				"tread":
					a.global_position = tread + Vector3(0, 0, 0.3)
				_:
					a.global_position = Vector3(-12.0 + i * 1.6, 0, -78.0)
					a.rotation.y = PI
			a.set_station(str(poses[i][1]))
			a.set_carry(int(poses[i][2]), 1)
	await get_tree().create_timer(1.0).timeout
	if args.has("overview"):
		get_parent().hud._overview.visible = true
		get_parent().hud._overview._refresh()
	if args.has("cam") and world.local_player:
		var c := str(args.cam).split(",")
		var p: Player = world.local_player
		p.global_position = Vector3(float(c[0]), float(c[1]), float(c[2]))
		p._yaw = deg_to_rad(float(c[3]))
		p._pitch = deg_to_rad(float(c[4]))
		if args.has("fly"):
			p.set_physics_process(false)
			p.rotation.y = p._yaw
			p.head.rotation.x = p._pitch
	if args.has("serve") and int(args.serve) >= 2 and world.local_player:
		# Freund „Bodo“ als Attrappe (kein echter Gast) 2,2 m vor der Kamera, zu uns gedreht
		var lp: Player = world.local_player
		world.roster[99] = {"name": "Bodo", "color": 2}
		world._sync_player_nodes()
		await get_tree().process_frame
		var f := world.player_node(99)
		if f:
			f.set_physics_process(false)
			f.global_position = lp.global_position + Vector3(0, 0, -2.2).rotated(Vector3.UP, lp._yaw)
			f.rotation.y = lp._yaw + PI
	if args.has("tp") and world.local_player:
		world.local_player.set_view_mode(int(args.tp))
		await get_tree().create_timer(0.3).timeout
	if args.has("tool") and world.local_player:
		world.local_player.set_tool(int(args.tool))
	# 0.9.25: Hammer mit gewähltem Bauplan – Modell als Vorschau (--plan <id>, zusammen mit --tool 3)
	if args.has("coins") and world.is_server():
		world.state.coins = int(args.coins)
		world._apply_full_state()
	if args.has("plan") and world.local_player:
		world.local_player.interaction.start_build(str(args.plan))
		await get_tree().create_timer(0.5).timeout   # Vorschau entsteht erst im nächsten Zielstrahl
	if args.has("menu"):
		var oid := -1
		for o in world.state.objects:
			if world.state.objects[o].type == "hantelbank":
				oid = o
		if str(args.menu) in ["polierrad", "sieve", "carve"]:
			var want := str(args.get("target", {"polierrad": "polierrad", "sieve": "siebschale", "carve": "schreiberbank"}[str(args.menu)]))
			for o in world.state.objects:
				if world.state.objects[o].type == want:
					oid = o
			if world.state.objects.has(oid) and world.state.objects[oid].type != want and world.is_server():   # 0.9.33: fehlt das Ziel, aufstellen
				oid = world.state.add_object(want, world.local_player.global_position + Vector3(0, 0, -4), 0.0)
				if want == "schreiberbank":
					world.state.objects[oid].inp = [Cfg.MAT_GOLD]
				world._apply_full_state()
		if str(args.menu) == "herd":
			for o in world.state.objects:
				if world.state.objects[o].type == "herd" and str(world.state.objects[o].get("stage", "")) == "":
					oid = o
		if str(args.menu) == "shabti_profile" and not world.state.shabti.is_empty():
			oid = world.state.shabti.keys()[0]
		world.ui_request.emit(str(args.menu), oid)
		if str(args.menu) == "carve":   # 0.9.44: gut halb nachgefahren zeigen
			await get_tree().process_frame
			for m in get_parent().hud.get_children():
				if m is CarveGame:
					var pts: PackedVector2Array = m._s.p
					for i in pts.size() * 6 / 10:
						m._cut_at(pts[i])
		if args.has("tab"):
			await get_tree().process_frame
			for m in get_parent().hud.get_children():
				if m is PlansMenu:
					m._set_cat(str(args.tab))
		if args.has("search"):   # 0.9.9: Suche im Baumenü (Fenster muss gleich groß bleiben)
			await get_tree().process_frame
			for m in get_parent().hud.get_children():
				if m is PlansMenu:
					m._search.text = str(args.search)
					m._search.text_changed.emit(m._search.text)
	if args.has("console") and world.is_server():   # 0.9.9: Konsole an, öffnen, Befehle mit „;“ getrennt
		world.set_console(true)
		var hud: HUD = get_parent().hud
		hud.console.open()
		for c in str(args.console).split(";"):
			hud.console._submit(c.replace("_", " "))
			await get_tree().create_timer(0.3).timeout
	if args.has("crown"):
		world.summit = [world.my_name()]
		world.summit_total = 1
		get_parent().hud._on_summit()
		world.ui_request.emit("crown", -1)
	if args.has("settings"):
		var sm := SettingsMenu.new()
		sm.open_tab = str(args.settings)
		get_parent().hud.add_child(sm)
		await get_tree().process_frame
	if args.has("pause"):
		var ev := InputEventAction.new()
		ev.action = "pause"
		ev.pressed = true
		Input.parse_input_event(ev)
	if args.has("work"):   # 0.9.28: Arbeitsbewegungen nebeneinander (nur in der Anzeige, kurz vor der Aufnahme)
		var ks: Array = world.state.shabti.keys()
		var acts: Array = ["bow", "rock", "push"] if str(args.work) == "1" else Array(str(args.work).split(","))   # z. B. --work scrub,bow
		for k in mini(ks.size(), acts.size()):
			if world.shabti_views.has(ks[k]):
				world.shabti_views[ks[k]].data.act = acts[k]
	if args.has("climb") and world.local_player:   # 0.9.78: Sänfte fährt (Taste vorwärts gehalten) die Stufen hinauf
		var lp: Player = world.local_player
		if not args.has("litter"):   # 0.9.79: zu Fuß 3 m vor der Pyramidenkante, Blick zur Mitte
			lp.global_position = world.state.layout.center + Vector3(0, 0.1, -(world.state.layout.base_side * Cfg.BRICK * 0.5 + 3.0))
			lp._yaw = PI
			lp.rotation.y = PI
			await get_tree().create_timer(0.5).timeout
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		var y0 := lp.global_position.y
		Input.action_press("move_forward")
		var t := 0.0
		var log := []   # Zeitpunkte, an denen eine neue Stufe erreicht ist
		var last_y := y0
		while t < float(args.climb):
			await get_tree().physics_frame
			t += get_physics_process_delta_time()
			if not lp._mantle.is_empty() and float(lp._mantle.t) <= get_physics_process_delta_time():
				log.append("Start %.2fs" % t)
			if lp.global_position.y > last_y + 1.0 and lp._mantle.is_empty():
				log.append("oben %.2fs y=%.2f" % [t, lp.global_position.y])
				last_y = lp.global_position.y
			if args.has("midshot") and not lp._mantle.is_empty() and float(lp._mantle.t) > Cfg.MANTLE_RISE * 0.8:
				break   # Bild mitten im Aufschwingen (Kamera nickt)
		Input.action_release("move_forward")
		print("CLIMB_LOG ", log)
		var ys := []
		var li := world.state.litter_of(world.my_name())
		if li >= 0:
			for sid in ShabtiSim.litter_bearers(world.state, li):
				ys.append(snappedf(world.shabti_views[sid].global_position.y, 0.01))
		print("LITTER_CLIMB start_y=%.2f end_y=%.2f rider=%s traeger_y=%s" % [y0, world.local_player.global_position.y, li >= 0, str(ys)])
	await get_tree().create_timer(float(args.get("delay", 2.5))).timeout
	if args.has("dumpui"):
		var hud = get_parent().hud
		print("TUT ", hud._tut.visible, " ", hud._tut.get_global_rect(), " size ", get_viewport().get_visible_rect())
	var img := get_viewport().get_texture().get_image()
	img.save_png(str(args.shot))
	print("SHOT gespeichert: ", args.shot)
	get_tree().quit()
