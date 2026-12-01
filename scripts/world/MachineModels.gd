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
	var stacks := Node3D.new()
	stacks.name = "Stacks"
	v.add_child(stacks)

static func _polierrad(v: WorldObjectView) -> void:
	# Polierrad [V]: liegender Schleifstein mit Speichen zum Schieben, schwarzer Eingangskasten, Ablage
	v._cyl(1.05, 1.15, 0.35, Vector3(0, 0.18, 0), Color(0.66, 0.60, 0.50))
	v._spin = Node3D.new()
	v._spin.position = Vector3(0, 0.55, 0)
	v.add_child(v._spin)
	v._cyl(0.95, 0.95, 0.3, Vector3.ZERO, STONE, v._spin)
	v._cyl(0.18, 0.18, 1.3, Vector3(0, 0.45, 0), WorldObjectView.WOOD_DARK, v._spin)
	for i in 4:
		var a := TAU * i / 4.0
		var bar := v._part(Vector3(0.14, 0.14, 2.6), Vector3(0, 0.95, 0), WorldObjectView.WOOD, v._spin)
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

## Ein- und Ausgang als kleine Ziegelstapel anzeigen.
static func apply(v: WorldObjectView) -> void:
	if v.type == "schreiberbank":
		v._polish_brick.visible = int(v.data.brick) != 0
		if int(v.data.brick) != 0:
			v._polish_brick.material_override = WorldBuilder.brick_material(int(v.data.brick))
		return
	var root: Node3D = v.get_node("Stacks")
	for c in root.get_children():
		c.queue_free()
	var zin := -1.5 if v.type == "polierrad" else -1.3
	var zout := 1.5 if v.type == "polierrad" else 1.4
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
	if v.type != "polierrad" or (v.data.inp as Array).is_empty():
		return PowerSim.rpm_of(ws, v.oid)
	return maxf(PowerSim.rpm_of(ws, v.oid), MachineSim.polierrad_tempo(ws, v.oid) * 10.0)

static func tip(v: WorldObjectView, ws: WorldState, t: Dictionary, tool: int, stack: Array) -> void:
	var d := v.data
	if v.type == "schreiberbank":
		match int(d.brick):
			0:
				t.sub = "Leer"
				if tool == Player.TOOL_HANDS and stack.size() > 0:
					t.lines.append(["Linksklick", "Ziegel auflegen"])
			Cfg.MAT_PLAIN:
				t.sub = "Schnitzen %d %%" % int(float(d.progress) * 100)
				t.lines.append(["E GEDRÜCKT HALTEN + MAUS", "Schnitzen"])
				t.lines.append(["Linksklick", "Ziegel nehmen"])
			_:
				t.sub = "Fertig: geschnitzter Ziegel (×3 wert)"
				t.lines.append(["Linksklick", "Ziegel nehmen"])
		return
	if not ws.objects.has(v.oid):
		return
	t.notes = MachineSim.status_lines(ws, v.oid)
	if v.type == "polierrad":
		t.title = "%s · LEVEL %d/8" % [t.title, MachineSim.total_level(ws.objects[v.oid]) + 1]
		if PowerSim.rpm_of(ws, v.oid) <= 0.0:
			t.notes.append("Keine Wellenkraft · ihr schwarzer Eingangskasten ist frei")
	t.sub = "%s → %s" % [Cfg.MAT_NAMES[MachineSim.accepts(v.type)], Cfg.MAT_NAMES[MachineSim.produces(v.type)]]
	if tool == Player.TOOL_HANDS:
		var want := MachineSim.accepts(v.type)
		if stack.size() > 0 and int(stack[-1]) == want:
			t.lines.append(["Linksklick", "%s einlegen" % Cfg.MAT_NAMES[want]])
		elif (d.out as Array).size() > 0:
			t.lines.append(["Linksklick", "Fertige Ziegel nehmen (%d bereit)" % (d.out as Array).size()])
	if v.type == "polierrad":
		t.lines.append(["F", "Upgrades"])
