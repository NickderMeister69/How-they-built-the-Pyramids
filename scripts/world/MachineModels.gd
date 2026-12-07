class_name MachineModels
## 3D-Modelle, Anzeige und Tooltip der Veredelungsmaschinen (Polierrad, Glasurofen, Druckerpresse, Schreiberbank).
## Ausgelagert aus WorldObjectView, damit diese Datei übersichtlich bleibt.

const STONE := Color(0.80, 0.77, 0.70)
const BLACK_BOX := Color(0.12, 0.11, 0.10)
const TURQ := Color(0.20, 0.62, 0.64)

static func build(v: WorldObjectView) -> void:
	match v.type:
		"polierrad": _polierrad(v)
		"glasurofen": _glasurofen(v)
		"druckpresse": _presse(v)
		"schreiberbank": _schreiberbank(v)
		"siebschale": _siebschale(v)
		"wiegesieb": _wiegesieb(v)
		"goldtiegel": _goldtiegel(v)
		"goldtruhe": _goldtruhe(v)
	var stacks := Node3D.new()
	stacks.name = "Stacks"
	v.add_child(stacks)

static func _polierrad(v: WorldObjectView) -> void:
	# Polierrad [V]: liegender Schleifstein mit Speichen zum Schieben, schwarzer Eingangskasten, Ablage
	# 0.9.84: niedriger gebaut – die Balken liegen auf Schulterhöhe der (kleinen) Shabti, ≈ 0,65 m (vorher 1,5 m)
	v._cyl(1.05, 1.15, 0.25, Vector3(0, 0.125, 0), Color(0.66, 0.60, 0.50))
	v._spin = Node3D.new()
	v._spin.position = Vector3(0, 0.4, 0)
	v.add_child(v._spin)
	v._cyl(0.95, 0.95, 0.3, Vector3.ZERO, STONE, v._spin)
	v._cyl(0.18, 0.18, 0.6, Vector3(0, 0.2, 0), WorldObjectView.WOOD_DARK, v._spin)
	for i in 4:
		var a := TAU * i / 4.0
		var bar := v._part(Vector3(0.14, 0.14, 2.6), Vector3(0, 0.25, 0), WorldObjectView.WOOD, v._spin)
		bar.rotation.y = a * 0.5   # 4 Balken → 8 Speichenenden zum Schieben
	v._spin_axis = Vector3.UP
	var inbox := v._part(Vector3(0.9, 0.6, 0.9), Vector3(0, 0.3, -1.5), BLACK_BOX)
	inbox.name = "Inbox"
	v._band(v, Vector3(0, 0.3, -1.98), 0.22)
	v._part(Vector3(0.9, 0.25, 0.9), Vector3(0, 0.12, 1.5), WorldObjectView.WOOD_DARK)
	v._collider(Vector3(2.3, 1.4, 2.3), Vector3(0, 0.7, 0))

static func _glasurofen(v: WorldObjectView) -> void:
	# Glasurofen: türkis glasierte Ofenkuppel mit Glut
	v._cyl(1.0, 1.1, 0.5, Vector3(0, 0.25, 0), Color(0.62, 0.44, 0.30))
	var dome := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.95
	sm.height = 1.9
	sm.is_hemisphere = true
	dome.mesh = sm
	dome.material_override = WorldBuilder.mat(TURQ)
	dome.position.y = 0.5
	v.add_child(dome)
	v._cyl(0.14, 0.18, 0.7, Vector3(0, 1.7, 0), Color(0.50, 0.34, 0.22))
	v._smoke = Fx.smoke(v, Vector3(0, 2.1, 0), true)
	var glow := v._part(Vector3(0.55, 0.4, 0.1), Vector3(0, 0.75, 0.93), Color(1.0, 0.55, 0.15))
	var gm := glow.material_override as StandardMaterial3D
	gm.emission_enabled = true
	gm.emission = Color(1.0, 0.5, 0.15)
	gm.emission_energy_multiplier = 2.5
	v._part(Vector3(0.8, 0.5, 0.6), Vector3(0, 0.25, -1.3), BLACK_BOX)
	v._part(Vector3(0.8, 0.2, 0.6), Vector3(0, 0.1, 1.4), WorldObjectView.WOOD_DARK)
	v._collider(Vector3(2.0, 1.6, 2.0), Vector3(0, 0.8, 0))

static func _presse(v: WorldObjectView) -> void:
	# Druckerpresse: Holzrahmen, Stempelplatte bewegt sich mit der Welle
	v._part(Vector3(2.0, 0.5, 1.6), Vector3(0, 0.25, 0), WorldObjectView.WOOD_DARK)
	for x in [-0.85, 0.85]:
		v._part(Vector3(0.25, 2.6, 0.25), Vector3(x, 1.5, 0), WorldObjectView.WOOD)
	v._part(Vector3(2.0, 0.3, 0.4), Vector3(0, 2.8, 0), WorldObjectView.WOOD_DARK)
	v._part(Vector3(0.9, 0.12, 0.9), Vector3(0, 0.56, 0), STONE)
	v._pump = Node3D.new()
	v._pump.position = Vector3(0, 1.9, 0)
	v.add_child(v._pump)
	v._part(Vector3(0.9, 0.3, 0.9), Vector3.ZERO, Color(0.45, 0.38, 0.30), v._pump)
	v._cyl(0.1, 0.1, 0.9, Vector3(0, 0.5, 0), Color(0.55, 0.45, 0.32), v._pump)
	v._part(Vector3(0.5, 0.5, 0.6), Vector3(0, 0.5, -1.0), WorldObjectView.WOOD_DARK)
	v._band(v, Vector3(0, 0.5, -1.33), 0.22)
	v._collider(Vector3(2.0, 3.0, 1.6), Vector3(0, 1.5, 0))

static func _schreiberbank(v: WorldObjectView) -> void:
	# Schreiberbank: niedrige Werkbank mit Meißel und Hieroglyphen-Tafel
	v._part(Vector3(2.0, 0.12, 1.0), Vector3(0, 0.8, 0), WorldObjectView.WOOD)
	for x in [-0.85, 0.85]:
		for z in [-0.4, 0.4]:
			v._part(Vector3(0.12, 0.8, 0.12), Vector3(x, 0.4, z), WorldObjectView.WOOD_DARK)
	var chisel := v._part(Vector3(0.06, 0.06, 0.5), Vector3(0.65, 0.9, 0.2), Color(0.55, 0.50, 0.42))
	chisel.rotation.y = 0.6
	v._part(Vector3(0.6, 0.5, 0.06), Vector3(-0.55, 1.12, -0.42), Color(0.86, 0.78, 0.60))
	v._polish_brick = v._part(Vector3(0.8, 0.8, 0.8), Vector3(0.1, 1.26, 0), Cfg.MAT_COLORS[1])
	v._collider(Vector3(2.0, 1.1, 1.0), Vector3(0, 0.55, 0))

const GOLD := Color(1.0, 0.80, 0.25)
const WATER := Color(0.55, 0.78, 0.80)

static func _gold_mat() -> StandardMaterial3D:
	var m := WorldBuilder.mat(GOLD)
	m.metallic = 0.8
	m.roughness = 0.3
	return m

static func _siebschale(v: WorldObjectView) -> void:
	# Siebschale [V]: Holzgestell mit flacher Schale über Wasser, Ton-Trichter am Rand
	for x in [-0.8, 0.8]:
		for z in [-0.6, 0.6]:
			v._part(Vector3(0.12, 0.8, 0.12), Vector3(x, 0.4, z), WorldObjectView.WOOD_DARK)
	v._pump = Node3D.new()
	v._pump.position = Vector3(0, 0.85, 0)
	v.add_child(v._pump)
	v._part(Vector3(1.9, 0.1, 1.4), Vector3.ZERO, WorldObjectView.WOOD, v._pump)
	for z in [-0.68, 0.68]:
		v._part(Vector3(1.9, 0.22, 0.08), Vector3(0, 0.12, z), WorldObjectView.WOOD_DARK, v._pump)
	var water := v._part(Vector3(1.7, 0.04, 1.2), Vector3(0, 0.08, 0), WATER, v._pump)
	water.name = "Water"
	v._part(Vector3(0.6, 0.5, 0.6), Vector3(-1.2, 1.1, 0), WorldObjectView.WOOD_DARK)
	v._collider(Vector3(2.0, 1.2, 1.5), Vector3(0, 0.6, 0))
	# Ziegelpodest je Platz [V vT 0:19:48, eigenes Aussehen]: Block mit einer Stufe nach außen;
	# das zweite erscheint erst mit Mannschaft 2 (über _mats in apply)
	var h: float = Cfg.WORK_STEP.siebschale
	for sp in Cfg.WORK_SPOTS.siebschale:
		var pod := Node3D.new()
		pod.position = sp
		v.add_child(pod)
		var out := signf(sp.x)
		v._part(Vector3(0.6, h, 0.6), Vector3(0, h * 0.5, 0), Cfg.MAT_COLORS[1].darkened(0.08), pod)
		v._part(Vector3(0.25, h * 0.5, 0.6), Vector3(out * 0.425, h * 0.25, 0), Cfg.MAT_COLORS[1], pod)
		v._mats.append(pod)

static func _wiegesieb(v: WorldObjectView) -> void:
	# Wiegesieb [V]: großer Siebtisch, die Welle wiegt ihn hin und her
	v._part(Vector3(2.6, 0.2, 2.0), Vector3(0, 0.1, 0), WorldObjectView.WOOD_DARK)
	for x in [-1.1, 1.1]:
		v._part(Vector3(0.2, 1.0, 0.2), Vector3(x, 0.6, 0), WorldObjectView.WOOD_DARK)
	v._pump = Node3D.new()
	v._pump.position = Vector3(0, 1.1, 0)
	v.add_child(v._pump)
	v._part(Vector3(2.4, 0.12, 1.8), Vector3.ZERO, WorldObjectView.WOOD, v._pump)
	for z in [-0.88, 0.88]:
		v._part(Vector3(2.4, 0.3, 0.1), Vector3(0, 0.15, z), WorldObjectView.WOOD_DARK, v._pump)
	var water := v._part(Vector3(2.2, 0.04, 1.6), Vector3(0, 0.1, 0), WATER, v._pump)
	water.name = "Water"
	v._part(Vector3(0.8, 0.5, 1.0), Vector3(1.6, 1.3, 0), WorldObjectView.WOOD_DARK)
	v._part(Vector3(0.5, 0.5, 0.6), Vector3(0, 0.5, -1.3), WorldObjectView.WOOD_DARK)
	v._band(v, Vector3(0, 0.5, -1.62), 0.22)
	v._collider(Vector3(2.6, 1.5, 2.0), Vector3(0, 0.75, 0))

static func _goldtiegel(v: WorldObjectView) -> void:
	# Goldschmiedetiegel [V]: Ziegelofen mit Tontopf, Splitterschale vorne, Korb für Ziegel daneben
	v._part(Vector3(1.8, 0.3, 1.6), Vector3(0, 0.15, 0), Color(0.84, 0.72, 0.52))
	v._part(Vector3(0.3, 1.8, 1.4), Vector3(-0.75, 1.2, 0), Color(0.86, 0.75, 0.55))
	v._part(Vector3(0.3, 1.8, 1.4), Vector3(0.75, 1.2, 0), Color(0.86, 0.75, 0.55))
	v._part(Vector3(1.8, 0.35, 1.5), Vector3(0, 2.25, 0), Color(0.82, 0.70, 0.50))
	v._cyl(0.25, 0.3, 0.8, Vector3(0, 2.8, -0.2), Color(0.70, 0.40, 0.22))
	v._smoke = Fx.smoke(v, Vector3(0, 3.25, -0.2))
	v._glitter = Fx.sparkle(v, Vector3(0, 0.7, 1.3), 0.4)
	var pot := v._cyl(0.42, 0.3, 0.5, Vector3(0, 1.1, 0), Color(0.72, 0.42, 0.22))
	pot.name = "Pot"
	var melt := v._cyl(0.36, 0.36, 0.04, Vector3(0, 1.36, 0), GOLD)
	melt.material_override = _gold_mat()
	melt.name = "Melt"
	var glow := v._part(Vector3(1.1, 0.3, 0.1), Vector3(0, 0.55, 0.7), Color(1.0, 0.45, 0.1))
	glow.name = "Glow"
	var gm := glow.material_override as StandardMaterial3D
	gm.emission_enabled = true
	gm.emission = Color(1.0, 0.5, 0.15)
	gm.emission_energy_multiplier = 0.2
	var light := OmniLight3D.new()
	light.name = "Light"
	light.light_color = Color(1.0, 0.6, 0.2)
	light.light_energy = 0.0
	light.omni_range = 3.5
	light.position = Vector3(0, 0.9, 1.0)
	v.add_child(light)
	var dish := v._cyl(0.35, 0.25, 0.12, Vector3(0.6, 0.4, 1.05), Color(0.72, 0.42, 0.22))
	dish.name = "Dish"
	v._cyl(0.45, 0.35, 0.45, Vector3(-1.3, 0.22, 0.3), Color(0.80, 0.66, 0.40))   # Korb für Ziegel
	v._collider(Vector3(1.8, 2.5, 1.6), Vector3(0, 1.25, 0))

static func _goldtruhe(v: WorldObjectView) -> void:
	# Goldtruhe: robuste Holztruhe mit blauem Deckel und Goldbeschlägen
	v._part(Vector3(1.3, 0.7, 0.85), Vector3(0, 0.35, 0), WorldObjectView.WOOD)
	v._part(Vector3(1.35, 0.25, 0.9), Vector3(0, 0.82, 0), WorldObjectView.BLUE)
	for x in [-0.55, 0.55]:
		var b := v._part(Vector3(0.08, 0.95, 0.92), Vector3(x, 0.48, 0), GOLD)
		b.material_override = _gold_mat()
	var heap := v._cyl(0.3, 0.45, 0.2, Vector3(0, 1.0, 0), GOLD)
	heap.material_override = _gold_mat()
	heap.name = "Heap"
	v._glitter = Fx.sparkle(v, Vector3(0, 1.1, 0), 0.5)
	v._collider(Vector3(1.3, 1.0, 0.85), Vector3(0, 0.5, 0))

## Ein- und Ausgang als kleine Ziegelstapel anzeigen.
static func apply(v: WorldObjectView) -> void:
	var d := v.data
	match v.type:
		"siebschale", "wiegesieb":
			var root: Node3D = v.get_node("Stacks")
			for c in root.get_children():
				c.queue_free()
			if int(d.ton) > 0:
				var f := clampf(float(d.ton) / GoldSim.ton_cap(d), 0.1, 1.0)
				var mud := v._part(Vector3(1.0 * f + 0.2, 0.12, 0.7 * f + 0.2), Vector3(-0.3, 0.98 if v.type == "siebschale" else 1.26, 0), WorldObjectView.CLAY_WET, root)
				mud.name = "Mud"
			if int(d.pan) > 0:
				var g := v._cyl(0.25, 0.3, 0.06, Vector3(0.55, 0.98 if v.type == "siebschale" else 1.26, 0), GOLD, root)
				g.material_override = _gold_mat()
			return
		"goldtruhe":
			v.get_node("Heap").visible = int(d.gold) > 0
			v._glitter.emitting = int(d.gold) > 0
			return
		"goldtiegel":
			var heat := float(d.heat)
			(v.get_node("Glow").material_override as StandardMaterial3D).emission_energy_multiplier = 0.2 + 3.5 * heat
			(v.get_node("Light") as OmniLight3D).light_energy = 2.0 * heat
			v.get_node("Melt").visible = float(d.liq) > 0.5
			v._smoke.emitting = heat > 0.2
			v._glitter.emitting = (d.out as Array).size() > 0
			v.get_node("Melt").position.y = 1.2 + 0.18 * clampf(float(d.liq) / GoldSim.liq_cap(d), 0.0, 1.0)
	if v.type == "glasurofen" and v._smoke:
		v._smoke.emitting = (d.inp as Array).size() > 0
	if v.type == "schreiberbank":
		var pb := WorldState.carve_piece(v.data)
		v._polish_brick.visible = pb != 0
		if pb != 0:
			v._polish_brick.material_override = WorldBuilder.brick_material(pb)
		return
	var root: Node3D = v.get_node("Stacks")
	for c in root.get_children():
		c.queue_free()
	var zin := -1.5 if v.type == "polierrad" else -1.3
	var zout := 1.5 if v.type == "polierrad" else 1.4
	if v.type == "goldtiegel":
		zin = 0.3
		zout = 1.3
	var y0 := 0.6 if v.type == "polierrad" else 0.5
	var ni := mini((v.data.inp as Array).size(), 4)
	for i in ni:
		var b := v._part(Vector3(0.36, 0.3, 0.36), Vector3(-0.2 + (i % 2) * 0.4, y0 + 0.15 + (i / 2) * 0.32, zin), Cfg.MAT_COLORS[1], root)
		b.material_override = WorldBuilder.brick_material(int(v.data.inp[i]))
	var no := mini((v.data.out as Array).size(), 4)
	for i in no:
		var b := v._part(Vector3(0.36, 0.3, 0.36), Vector3(-0.2 + (i % 2) * 0.4, 0.4 + (i / 2) * 0.32, zout), Cfg.MAT_COLORS[1], root)
		b.material_override = WorldBuilder.brick_material(int(v.data.out[i]))

## Drehzahl für die Animation (Polierrad dreht auch, wenn nur Shabti schieben).
static func anim_rpm(v: WorldObjectView, ws: WorldState) -> float:
	if v.type == "siebschale":
		return 30.0 if str(v.data.get("user", "")) != "" or ShabtiSim.job_count(ws, v.oid) > 0 and int(v.data.ton) > 0 else 0.0
	if v.type != "polierrad" or (v.data.inp as Array).is_empty():
		return PowerSim.rpm_of(ws, v.oid)
	return maxf(PowerSim.rpm_of(ws, v.oid), MachineSim.polierrad_tempo(ws, v.oid) * 10.0)

static func tip(v: WorldObjectView, ws: WorldState, t: Dictionary, tool: int, stack: Array) -> void:
	var d := v.data
	var my_gold := int(t.get("_gold", 0))
	match v.type:
		"siebschale", "wiegesieb":
			t.notes = GoldSim.sieve_lines(ws, v.oid)
			_upgrade_tip(v, ws, t)
			if tool == Player.TOOL_BOWL:
				t.lines.append(["Linksklick", "Ton hineingießen"])
			elif tool == Player.TOOL_HANDS:
				if v.type == "siebschale":
					t.lines.append(["E", "Sieben (A / D)"])
				if int(d.pan) > 0:
					t.lines.append(["Linksklick", "%d nehmen Goldplättchen (%d in der Schale)" % [mini(int(d.pan), Cfg.GOLD_CARRY_CAP - my_gold), int(d.pan)]])
			t.lines.append(["F", _upgrade_key(v, ws)])
			return
		"goldtruhe":
			t.sub = "%d / %d Goldplättchen" % [int(d.gold), Cfg.TRUHE_CAP]
			if tool == Player.TOOL_HANDS:
				if my_gold > 0:
					t.lines.append(["Linksklick", "%d Goldplättchen hineinlegen" % my_gold])
				elif int(d.gold) > 0:
					t.lines.append(["Linksklick", "Goldplättchen nehmen"])
			return
		"goldtiegel":
			t.notes = GoldSim.tiegel_lines(ws, v.oid)
			_upgrade_tip(v, ws, t)
			if tool == Player.TOOL_HANDS:
				t.lines.append(["Rechtsklick", "In das Feuer pusten"])
				if my_gold > 0:
					t.lines.append(["Linksklick", "%d Goldsplitter in die Schale" % my_gold])
				elif (d.out as Array).size() > 0:
					t.lines.append(["Linksklick", "%d goldene Ziegel nehmen (%d bereit)" % [(d.out as Array).size(), (d.out as Array).size()]])
				elif stack.size() > 0 and MachineSim.accepts_mat(v.type, int(stack[-1])):
					t.lines.append(["Linksklick", "Ziegel zum Vergolden einlegen"])
			t.lines.append(["F", _upgrade_key(v, ws)])
			return
	if v.type == "schreiberbank":
		var inp: Array = d.inp
		var out: Array = d.out
		var b := WorldState.carve_piece(d)
		t.sub = "Eingang %d / %d · Ausgang %d / %d geschnitzt" % [inp.size(), Cfg.CARVE_IN, out.size(), Cfg.CARVE_OUT]
		if b == 0 and out.is_empty():
			t.notes = ["Leer · nimmt jede Ziegelart außer Ton"]
		if not out.is_empty():
			var last := int(out[-1])
			t.notes = ["Zuletzt: %s (×%s wert)" % [Cfg.mat_name(last), str(snappedf(Cfg.carve_factor(Cfg.carve_quality(last)), 0.1)).replace(".", ",")]]
		if tool != Player.TOOL_HANDS:
			return
		if b != 0:
			t.lines.append(["E", "%s schnitzen (Vorlage nachfahren)" % Cfg.mat_name(b).capitalize() if out.size() < Cfg.CARVE_OUT else "Ausgangsfach voll"])
		var fit := 0
		for i in range(stack.size() - 1, -1, -1):
			if inp.size() + fit >= Cfg.CARVE_IN or not WorldState.carve_accepts(d, int(stack[i])):
				break
			fit += 1
		if fit > 0:
			t.lines.append(["Linksklick", "%d Ziegel einlegen (Eingang %d / %d)" % [fit, inp.size() + fit, Cfg.CARVE_IN]])
		elif not out.is_empty() or not inp.is_empty():
			t.lines.append(["Linksklick", "1 Ziegel nehmen"])
		return
	if not ws.objects.has(v.oid):
		return
	t.notes = MachineSim.status_lines(ws, v.oid)
	_upgrade_tip(v, ws, t)
	if v.type == "polierrad" and PowerSim.rpm_of(ws, v.oid) <= 0.0:
		t.notes.append("Ohne Welle – der schwarze Anschluss ist noch frei")
	t.sub = "%s → %s" % [Cfg.mat_name(MachineSim.accepts(v.type)), Cfg.MAT_NAMES[MachineSim.produces(v.type)]]
	if tool == Player.TOOL_HANDS:
		var want := MachineSim.accepts(v.type)
		if stack.size() > 0 and int(stack[-1]) == want:
			t.lines.append(["Linksklick", "%s einlegen" % Cfg.MAT_NAMES[want]])
		elif (d.out as Array).size() > 0:
			t.lines.append(["Linksklick", "Fertige Ziegel nehmen (%d bereit)" % (d.out as Array).size()])
	if MachineSim.UPGRADES.has(v.type):
		t.lines.append(["F", _upgrade_key(v, ws)])

## Titel mit Gesamtstufe [V „Glasurofen · LEVEL 1/8“].
static func _upgrade_tip(v: WorldObjectView, ws: WorldState, t: Dictionary) -> void:
	if MachineSim.UPGRADES.has(v.type) and ws.objects.has(v.oid):
		t.title = "%s · Stufe %d/%d" % [t.title, MachineSim.total_level(ws.objects[v.oid]) + 1, MachineSim.max_level(v.type)]

## „Upgrades (2 bezahlbar)“ [V].
static func _upgrade_key(v: WorldObjectView, ws: WorldState) -> String:
	var n := MachineSim.affordable(ws.objects[v.oid], ws.coins) if ws.objects.has(v.oid) else 0
	return "Upgrades (%d bezahlbar)" % n if n > 0 else "Upgrades"
