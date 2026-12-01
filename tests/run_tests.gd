extends SceneTree
## Logik-Tests ohne Grafik:  godot --headless --path . --script res://tests/run_tests.gd

var fails := 0

func check(cond: bool, what: String) -> void:
	print(("PASS " if cond else "FAIL ") + what)
	if not cond:
		fails += 1

func _initialize() -> void:
	# Pyramidengeometrie
	var c := PyramidLayout.new(Cfg.LAYERS_CLASSIC)
	check(c.total == 23426, "Klassisch: 23.426 Ziegel (%d)" % c.total)
	check(c.layer_size(0) == 2601 and c.layer_size(1) == 2401, "Ebene 1 = 2.601, Ebene 2 = 2.401")
	check(c.layer_size(0) + c.layer_size(1) == 5002, "Ebene 1+2 = 5.002 (Freischaltschwelle)")
	check(c.side(25) == 1, "Spitze ist ein einzelner Ziegel")
	var g := PyramidLayout.new(Cfg.LAYERS_GRAND)
	check(g.total == 105995, "Groß: 105.995 Ziegel (%d)" % g.total)
	var ok := true
	for id in [0, 1, 2600, 2601, 5001, 23425, 12345]:
		var d := c.decode(id)
		if c.cell_id(d.x, d.y, d.z) != id or c.world_to_cell(c.id_center(id)) != id:
			ok = false
	check(ok, "decode/cell_id/world_to_cell sind konsistent")
	# Stützregel
	var ws := WorldState.new()
	var up := c.cell_id(1, 0, 0)
	check(ws.can_place(0) and not ws.can_place(up), "Ebene 2 braucht Stütze")
	ws.apply_place(c.cell_id(0, 1, 1), Cfg.MAT_PLAIN)
	check(ws.can_place(up), "Gestützte Zelle auf Ebene 2 erlaubt")
	check(not ws.can_place(c.cell_id(0, 1, 1)), "Belegte Zelle nicht erneut belegbar")
	var r := ws.apply_place(up, Cfg.MAT_GOLD)
	check(r == 2 * 30, "Münzen = Ebenenwert x Materialfaktor (%d)" % r)
	# Trocknung + Ventilator
	ws.setup_new_world("Test")
	var mold := -1
	for oid in ws.objects:
		if ws.objects[oid].type == "mold":
			mold = oid
			break
	ws.start_drying(mold)
	ws.tick(Cfg.DRY_TIME * 0.5)
	check(int(ws.objects[mold].state) == WorldState.MOLD_DRYING, "Form trocknet nach halber Zeit noch")
	ws.tick(Cfg.DRY_TIME * 0.6)
	check(int(ws.objects[mold].state) == WorldState.MOLD_READY, "Form nach Trocknungszeit fertig")
	var mpos: Vector3 = ws.objects[mold].pos
	ws.add_object("fan", mpos - Vector3(0, 0, 2), 0.0)
	check(ws.mold_dry_rate(mold) > 1.0, "Ventilator beschleunigt Trocknung (x%.2f)" % ws.mold_dry_rate(mold))
	# Trichter füllt Formen
	var h := ws.add_object("hopper", mpos + Vector3(1.5, 0, 0), 0.0)
	ws.objects[h].clay = 5000
	ws.objects[mold].state = WorldState.MOLD_EMPTY
	ws.objects[mold].clay = 0
	for i in 10:
		ws.tick(0.5)
	check(int(ws.objects[mold].state) != WorldState.MOLD_EMPTY, "Lehmtrichter hat Form automatisch gefüllt")
	# Serialisierung
	ws.ensure_player("Anna").stack = [1, 1]
	ws.loose[99] = {"mat": 1, "pos": Vector3(1, 2, 3), "rot": Vector3.ZERO}
	var json := JSON.stringify(ws.to_dict())
	var ws2 := WorldState.from_dict(JSON.parse_string(json))
	check(ws2.state_hash() == ws.state_hash(), "JSON-Roundtrip erhält Zustand")
	check((ws2.players["Anna"].stack as Array).size() == 2, "Inventar bleibt erhalten")
	check(ws2.placed_count == ws.placed_count and ws2.layer_counts[1] == 1, "Ebenenzähler korrekt rekonstruiert")
	# Join-Codes
	var code := JoinCode.encode("203.0.113.77", 24680)
	var dec := JoinCode.decode(code)
	check(dec.ip == "203.0.113.77" and int(dec.port) == 24680, "Join-Code Roundtrip (%s)" % code)
	check(JoinCode.decode(code.to_lower()).ip == "203.0.113.77", "Join-Code unabhängig von Groß-/Kleinschreibung")
	check(JoinCode.decode("10.0.0.5:1234").port == 1234, "IP:Port wird akzeptiert")
	check(JoinCode.decode("XXXXX").is_empty(), "Ungültiger Code wird erkannt")
	# Speichern/Laden mit Backup
	ws.world_name = "unittest_welt"
	check(SaveSystem.save(ws), "Speichern")
	check(SaveSystem.save(ws), "Zweites Speichern erzeugt Backup")
	var f := FileAccess.open(SaveSystem.path_for("unittest_welt"), FileAccess.WRITE)
	f.store_string("{kaputt")
	f.close()
	var lw := SaveSystem.load_world("unittest_welt")
	check(lw != null and lw.state_hash() == ws.state_hash(), "Defekter Spielstand → Backup wird geladen")
	# Performance: komplette Pyramide setzen
	var t0 := Time.get_ticks_msec()
	var full := WorldState.new()
	for id in full.layout.total:
		full.apply_place(id, Cfg.MAT_PLAIN)
	check(full.is_finished(), "Komplette Pyramide setzbar (%d ms)" % (Time.get_ticks_msec() - t0))
	t0 = Time.get_ticks_msec()
	var d := full.to_dict()
	var size := JSON.stringify(d).length()
	check(size < 200000, "Spielstand kompakt (%d Bytes, %d ms)" % [size, Time.get_ticks_msec() - t0])
	print("ERGEBNIS: %d Fehler" % fails)
	quit(1 if fails > 0 else 0)
