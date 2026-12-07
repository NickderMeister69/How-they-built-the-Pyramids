class_name WorldState
extends RefCounted
## Vollständiger, serialisierbarer Spielzustand (ohne Nodes).
## Der Server ist die einzige Instanz, die Spielregeln anwendet;
## Clients übernehmen nur die vom Server gesendeten Ergebnisse.

const MOLD_EMPTY := 0
const MOLD_DRYING := 1
const MOLD_READY := 2

## Tutorial "AB INS FITNESSSTUDIO" [V]
const TUT_SCOOP := 1
const TUT_POUR := 2
const TUT_BLOW := 4
const TUT_COLLECT := 8
const TUT_PLACE := 16
const TUT_TRAIN := 32
const TUT_ALL := 63

var world_name := "Neue Welt"
var layout: PyramidLayout
var placed := PackedByteArray()
var placed_count := 0
var layer_counts := PackedInt32Array()
var coins := 0
var play_time := 0.0
var next_id := 1
var objects := {}       # int -> Dictionary
var players := {}       # Spielername -> Dictionary
var ids := {}           # Spieler-Kennung (Settings.player_id) -> Schlüssel in players; nur auf dem Host (0.9.10)
var loose := {}         # int -> {mat, pos, rot}
var plans_bought := {}  # plan_id -> Anzahl
var team := {}          # Team-Verbesserung -> Stufe
var blessings := {}     # Monument-Typ -> Qualität (vollendet; 1.0 = nur Lehmziegel)
var shabti := {}        # int -> Dictionary (siehe ShabtiSim)
var offers := []        # Angebote des Shabti-Markts ({sold, by, name, tier} = verkaufter Platz)
var wage_t := 0.0
var offer_t := 0.0
var shabti_bought := 0  # bisher gekaufte Shabti (Preisformel, #N im Profil)
var gong_n := 0         # so oft wurde der Markt-Gong geläutet
var belts := {}         # Feldschlüssel -> {t, d, u?, rule?, rr, t0} (siehe BeltSim)
var belt_items := {}    # Feldschlüssel -> [[p, mat], …]
var shafts := {}        # Feldschlüssel -> {t, d, r?, st?, t0} (siehe PowerSim)
var shaft_alias := {}   # oberes Feld eines Wellenaufsatzes -> Feldschlüssel
var power := {"s": {}, "o": {}}   # Ergebnis von PowerSim.solve (nicht gespeichert)
# abgeleitete Caches (nicht gespeichert): Felder → Objekt, Objekt → Ausgangsbänder, blockierte Pyramidenzellen
var obj_tiles := {}
var obj_out := {}
var blocked := {}
var held := {}           # getragene Gebäude: Objekt-ID -> {by, o}; o.pos/o.rot = alter Platz (nicht in objects)
var decks := {}          # Feld eines Baugerüst-Decks -> Objekt-ID (das Feld zählt als Boden)
var deck_anchors := {}   # Pyramidenzelle, an der ein Gerüst hängt -> Objekt-ID (nicht wegmeißeln)
var obj_ver := 0         # zählt bei jedem rebuild_caches hoch (Shabti-Wegsuche, nicht gespeichert)
var nav := {}            # Shabti-Wegsuche (0.9.80): Ziel-Feld -> {Feld: nächstes Feld | false}; nicht gespeichert
var nav_block := {}      # Shabti-Wegsuche: Feld (Vector2i, ohne Ebene) -> Objekt-ID
var nav_ver := -1

func _init(layer_count: int = Cfg.LAYERS_CLASSIC) -> void:
	layout = PyramidLayout.new(layer_count)
	placed.resize(layout.total)
	placed.fill(0)
	layer_counts.resize(layout.layers)
	layer_counts.fill(0)

func new_id() -> int:
	next_id += 1
	return next_id - 1

# --- Neues Spiel ---------------------------------------------------------
const CAMP_Z := -84.0

func setup_new_world(name: String) -> void:
	world_name = name
	coins = 0
	add_object("rack", Vector3(-3.0, 0.0, CAMP_Z - 4.0), 0.0, true)
	add_object("crate", Vector3(4.0, 0.0, CAMP_Z - 3.0), 0.0, true)
	add_object("basar", Vector3(14.0, 0.0, CAMP_Z + 2.0), -PI * 0.5, true)
	add_object("hantelbank", Vector3(-16.0, 0.0, CAMP_Z + 4.0), 0.0, true)
	add_object("laufband", Vector3(-21.0, 0.0, CAMP_Z + 4.0), 0.0, true)
	add_object("sonnensegel", Vector3(-18.5, 0.0, CAMP_Z + 4.0), 0.0, true)
	add_object("wasserkrug", Vector3(8.0, 0.0, CAMP_Z - 6.0), 0.0, true)
	add_object("schabti_markt", MARKET_POS, -PI * 0.5, true)   # links neben dem Ziegelbasar
	add_object("schattenhuette", HUT_POS, PI * 0.5, true)   # gratis von Anfang an, rechts neben dem Ziegelbasar
	# Der Nil-Kai ist seit 0.9.36 ein Bauplan (1.500, frei bei 2.000) [V vI 0:46:42]

const HUT_POS := Vector3(14.0, 0.0, CAMP_Z + 8.5)       # rechts neben dem Ziegelbasar (vom Lager aus)
const MARKET_POS := Vector3(14.0, 0.0, CAMP_Z - 4.5)    # links neben dem Ziegelbasar
const KAI_POS := Vector3(44.0, 0.0, -101.5)              # früherer fester Platz des Nil-Kais (Migration, Tests)
const KAI_BANK := 3.0                                    # [A] so nah muss der Kai am Ufer stehen

func add_object(type: String, pos: Vector3, rot: float, starter := false) -> int:
	var id := new_id()
	objects[id] = new_object_data(type, pos, rot, play_time, starter)
	rebuild_caches()
	return id

## Frischer Datensatz eines Objekts ohne Spielzustand (0.9.25: auch für die Bau-Vorschau).
static func new_object_data(type: String, pos: Vector3, rot: float, t := 0.0, starter := false) -> Dictionary:
	var o := {"type": type, "pos": pos, "rot": rot, "t": t, "starter": starter}
	match type:
		"rack":
			var molds := []
			for i in Cfg.MOLDS_PER_RACK:
				molds.append({"clay": 0, "state": MOLD_EMPTY, "t_left": 0.0})
			o["molds"] = molds
			o["blow_until"] = 0.0
			o["blow_mult"] = 1.0
		"crate", "lager":
			o["bricks"] = []
		"hopper", "lehmhaufen":
			o["clay"] = 0
		"conga":
			o["by"] = ""
		"tonkatapult":
			o["clay"] = 0
			o["fired"] = 0.0
		"ziegeltribok", "taubenschlag":
			o["bricks"] = []
			o["fired"] = 0.0
		"tonschoepfer", "schlammrad":
			o["acc"] = 0.0        # Ton im Trog (g)
			o["wt"] = 0.0         # Zeit seit dem letzten Wurf
			o["dv"] = 0.0         # Fahrer-Faktor (Shabti/Spieler), vom Server gepflegt
		"obelisk", "anubis", "tempel", "sphinx", "koloss":
			o["filled"] = 0
			o["qsum"] = 0.0        # Summe der Qualitätsfaktoren der eingesetzten Ziegel
		"polierstein":
			o["mud"] = 0          # Lehmziegel auf dem Stein [V „Lehm 9 / 20“]
			o["pol"] = 0          # fertig polierte Ziegel [V „poliert 0 / 40“]
			o["progress"] = 0.0   # Fortschritt am obersten Ziegel
		"schreiberbank":
			o["inp"] = []         # Eingangsfach (ungeschnitzt, oberster wird bearbeitet)
			o["out"] = []         # Ausgangsfach (geschnitzt)
			o["progress"] = 0.0
		"polierrad", "glasurofen", "druckpresse", "goldtiegel":
			o["inp"] = []         # Eingang (Ziegel, die verarbeitet werden)
			o["out"] = []         # Ausgang (fertige Ziegel)
			o["prog"] = 0.0
			if type == "goldtiegel":
				o["chips"] = 0        # Goldsplitter in der Schale
				o["liq"] = 0.0        # flüssiges Gold im Topf
				o["heat"] = 0.0       # 0..1
		"siebschale", "wiegesieb":
			o["ton"] = 0          # Ton in g
			o["charge"] = 0       # Ton bei der letzten Füllung (für „% washed“)
			o["pan"] = 0          # Goldplättchen in der Schale
			o["acc"] = 0.0        # angefangene Goldplättchen
			o["fever"] = 0.0      # GOLDFIEBER bis (play_time)
			o["user"] = ""        # wer gerade siebt
		"goldtruhe":
			o["gold"] = 0
		"karren":
			o["bricks"] = []
			o["pusher"] = ""
		"arbeitsposten":
			o["mode"] = "schleppen"
			o["area"] = Cfg.POST_AREA_START   # [V] neuer Posten: Arbeitsbereich 6 m; alte Spielstände ohne Feld behalten den vollen Radius
		"herd":
			# Teeküche: stage "" = frei, "brau" = auf dem Feuer, "fertig" = Tablett wartet
			o.merge({"stage": "", "drink": "", "q": 0.0, "prog": 0.0, "heat": 0.0, "fx": "", "a": "", "b": "", "share": 0.5})
		"tablett":
			o.merge({"drink": "", "q": 0.0, "fx": "", "left": 0, "a": "", "b": "", "share": 0.5})
		"saenfte":
			o.merge({"rider": "", "speed": 0.0})   # wer drinsitzt, Tempo in m/s (vom Server)
	if MachineSim.UPGRADES.has(type):
		o["up"] = MachineSim.default_up(type)   # Stufen-Indizes, alle starten auf LEVEL 1
	return o

# --- Gebäude tragen (E halten) [V] --------------------------------------------
## Diese Gebäude bleiben stehen: Monumente, Händlerstände, Karren und Trommel (haben eigenes Tragen/Schieben).
## Der Nil-Kai lässt sich seit 0.9.41 versetzen [V vI 0:46:46 „B Move“]; absetzen nur am Ufer (World.place_spot).
const NOT_CARRYABLE := ["basar", "schabti_markt", "karren", "conga"]

static func can_carry_type(type: String) -> bool:
	return not is_monument(type) and not type in NOT_CARRYABLE

## Objekt-ID, die dieser Spieler trägt, sonst -1
func held_of(pname: String) -> int:
	for oid in held:
		if str(held[oid].by) == pname:
			return oid
	return -1

## Aufheben: Gebäude verlässt die Welt (Inhalt bleibt im Eintrag erhalten)
func pick_up(oid: int, pname: String) -> void:
	held[oid] = {"by": pname, "o": objects[oid]}
	objects.erase(oid)
	rebuild_caches()

## Absetzen an pos/rot (ohne Prüfung – die macht World.place_spot)
func put_down(oid: int, pos: Vector3, rot: float) -> Dictionary:
	var o: Dictionary = held[oid].o
	o.pos = pos
	o.rot = rot
	held.erase(oid)
	objects[oid] = o
	rebuild_caches()
	return o

func remove_object(oid: int) -> void:
	objects.erase(oid)
	rebuild_caches()

static func footprint(type: String) -> float:
	match type:
		"obelisk", "anubis", "tempel", "sphinx", "koloss": return 4.0
		"lager", "wasserrad": return 3.8
		"tretrad", "schlammrad", "tonschoepfer": return 2.2
		"lehmhaufen": return 2.0
		"basar", "sonnensegel", "schabti_markt", "schattenhuette", "nilkai": return 3.0
		"sonnenobelisk": return 1.5
		"herd": return 1.8
		"tablett": return 0.6
		"saenfte": return 2.0
		"ziegeltribok", "tonkatapult", "taubenschlag": return 2.4
		"rack": return 2.2
		"steinrampe": return 1.25   # Abstand zur Mitte; die Länge prüft ramp_ok über die Felder
	return 1.6

## Grundriss eines Modells in Weltkoordinaten (umschließendes Rechteck bei Drehung rot): Rect2 in x/z.
static func build_rect(type: String, pos: Vector3, rot: float) -> Rect2:
	var f := footprint(type) - 0.5
	var r: Array = Cfg.BUILD_RECT.get(type, [-f, f, -f, f])
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for x in [r[0], r[1]]:
		for z in [r[2], r[3]]:
			var w := Vector3(float(x), 0, float(z)).rotated(Vector3.UP, rot)
			lo = lo.min(Vector2(w.x, w.z))
			hi = hi.max(Vector2(w.x, w.z))
	return Rect2(lo + Vector2(pos.x, pos.z), hi - lo)

## Stoßen zwei Modelle aneinander (mit Mindestlücke, außer beide dürfen bündig stehen)? Höhenunterschied ab 2 m: nein.
static func build_overlap(ta: String, pa: Vector3, ra: float, tb: String, pb: Vector3, rb: float) -> bool:
	if absf(pa.y - pb.y) >= 2.0:
		return false
	var gap := 0.0 if (ta in Cfg.BUILD_FLUSH and tb in Cfg.BUILD_FLUSH) else Cfg.BUILD_GAP
	# 1 cm Spiel, damit bündig gesetzte Gestelle nicht an Rundungsfehlern scheitern
	return build_rect(ta, pa, ra).grow(gap * 0.5 - 0.005).intersects(build_rect(tb, pb, rb).grow(gap * 0.5 - 0.005))

## Erstes Gebäude, das einem neuen Modell im Weg steht (-1 = keins). Gerüste und Steinrampen prüfen sich selbst.
func build_blocker(type: String, pos: Vector3, rot: float) -> int:
	for oid in objects:
		var o: Dictionary = objects[oid]
		if is_deck(o.type) or o.type == "steinrampe":
			continue
		if build_overlap(type, pos, rot, o.type, o.pos, float(o.get("rot", 0.0))):
			return oid
	return -1

## Steinrampe: Blickrichtung (BeltSim.DIRS-Index) = Richtung, in die sie ansteigt.
static func ramp_dir(rot: float) -> int:
	return BeltSim.dir_from_yaw(rot)

## Drehwinkel (yaw) zu einer Rasterrichtung – Gegenstück zu BeltSim.dir_from_yaw.
static func yaw_of_dir(d: int) -> float:
	return [PI, -PI * 0.5, 0.0, PI * 0.5][d]

## Felder der Steinrampe: Mittelfeld und je eins davor und dahinter, alle auf derselben Stufe.
func ramp_tiles(pos: Vector3, rot: float) -> Array:
	var c := BeltSim.unkey(BeltSim.world_to_tile(self, pos))
	var dv: Vector2i = BeltSim.DIRS[ramp_dir(rot)]
	var out := []
	for s in range(-(Cfg.RAMP_LEN / 2), Cfg.RAMP_LEN - Cfg.RAMP_LEN / 2):
		out.append(BeltSim.key(c.x + dv.x * s, c.y + dv.y * s, c.z))
	return out

## Darf hier eine Steinrampe liegen? Alle Felder frei (keine Ziegel, Bänder, Wellen, Gebäude)
## und gestützt (Boden oder ein Ziegel darunter). ignore = Objekt, das nicht zählt (die Rampe selbst).
func ramp_ok(pos: Vector3, rot: float, ignore := -1) -> bool:
	for k in ramp_tiles(pos, rot):
		var c := BeltSim.unkey(k)
		if belts.has(k) or shafts.has(k) or shaft_alias.has(k):
			return false
		if obj_tiles.has(k) and int(obj_tiles[k]) != ignore:
			return false
		if BeltSim.solid(self, c.x, c.y, c.z):
			return false
		if not BeltSim.has_floor(self, c.x, c.y, c.z):
			return false
	return true

# --- Baugerüste --------------------------------------------------------------
## Baugerüst-Typ? (Holzdeck an einer Stufenkante, Größe in Cfg.DECK_SIZE)
static func is_deck(type: String) -> bool:
	return Cfg.DECK_SIZE.has(type)

## Richtung „nach außen“ für ein Feld: die Achse, auf der es weiter von der Mitte weg liegt.
## An einer Ecke (|i| = |j|) entscheidet der Drehwinkel (hint), sonst die erste Möglichkeit.
static func deck_outward(i: int, j: int, hint: int) -> int:
	var cand: Array = []
	if absi(i) >= absi(j):
		cand.append(1 if i > 0 else 3)
	if absi(j) >= absi(i):
		cand.append(0 if j > 0 else 2)
	return hint if cand.has(hint) else int(cand[0])

## Felder eines Gerüsts. pos = Mitte des Felds an der Stufenkante (Reihe 0, Spalte 0) auf Deckhöhe,
## rot = Blick nach außen. Reihen gehen nach außen, Spalten nach links (BeltSim.left_of).
func deck_tiles(type: String, pos: Vector3, rot: float) -> Array:
	var c := BeltSim.unkey(BeltSim.world_to_tile(self, pos))
	var d := BeltSim.dir_from_yaw(rot)
	var dv: Vector2i = BeltSim.DIRS[d]
	var pv: Vector2i = BeltSim.DIRS[BeltSim.left_of(d)]
	var sz: Vector2i = Cfg.DECK_SIZE[type]
	var out := []
	for r in sz.y:
		for a in sz.x:
			out.append(BeltSim.key(c.x + dv.x * r + pv.x * a, c.y + dv.y * r + pv.y * a, c.z))
	return out

## Darf das Gerüst hier hängen? "" = ja, sonst der Grund. Regeln: Deck auf Höhe einer Stufenoberkante,
## alle Felder außerhalb der Schicht darunter (es ragt über die Kante), die innere Reihe auf ganzer
## Länge an gesetzten Ziegeln, nichts im Weg (auf dem Deck und direkt darunter).
func deck_check(type: String, pos: Vector3, rot: float, ignore := -1) -> String:
	var tiles := deck_tiles(type, pos, rot)
	var lvl := BeltSim.unkey(tiles[0]).z
	if lvl < 1:
		return "Ein Baugerüst gehört an die Kante einer Pyramidenstufe."
	var dv: Vector2i = BeltSim.DIRS[BeltSim.dir_from_yaw(rot)]
	var sx: int = Cfg.DECK_SIZE[type].x
	for n in tiles.size():
		var k: int = tiles[n]
		var c := BeltSim.unkey(k)
		if BeltSim.pyramid_cell(self, c.x, c.y, lvl - 1) >= 0:
			return "Das Gerüst muss über die Stufenkante hinausragen."
		if belts.has(k) or shafts.has(k) or shaft_alias.has(k) or (obj_tiles.has(k) and int(obj_tiles[k]) != ignore) 				or (decks.has(k) and int(decks[k]) != ignore):
			return "Da ist etwas im Weg."
		var below := BeltSim.key(c.x, c.y, lvl - 1)
		if obj_tiles.has(below) and int(obj_tiles[below]) != ignore:
			return "Unter dem Gerüst steht etwas im Weg."
		if n < sx and not BeltSim.solid(self, c.x - dv.x, c.y - dv.y, lvl - 1):
			return "Das Gerüst braucht auf ganzer Länge eine fertige Stufenkante."
	return ""

## Aus dem Zielpunkt des Hammers (leicht von der Oberfläche weg versetzt) die Lage des Gerüsts bestimmen.
## Zielt man auf eine Stufenoberseite, hängt das Deck an deren Außenkante; zielt man auf eine Stufenwand
## oder den Boden davor, hängt es oben an dieser Stufe. Gibt {pos, rot} oder {err} zurück.
func deck_place(type: String, aim: Vector3, rot_hint: float) -> Dictionary:
	var c := BeltSim.unkey(BeltSim.world_to_tile(self, aim))
	var anchors: Array = []
	if c.z >= 1 and BeltSim.solid(self, c.x, c.y, c.z - 1) and not BeltSim.solid(self, c.x, c.y, c.z):
		anchors.append(Vector3i(c.x, c.y, c.z))
	else:
		for dv in BeltSim.DIRS:
			if BeltSim.solid(self, c.x - dv.x, c.y - dv.y, c.z) and not BeltSim.solid(self, c.x - dv.x, c.y - dv.y, c.z + 1):
				anchors.append(Vector3i(c.x - dv.x, c.y - dv.y, c.z + 1))
	if anchors.is_empty():
		return {"err": "Zeig auf die Kante einer Pyramidenstufe."}
	var sx: int = Cfg.DECK_SIZE[type].x
	# Versatz entlang der Kante: zuerst mittig um das Zielfeld, dann zu den Seiten
	var shifts: Array = []
	for s in range(sx / 2 - 1, -1, -1):
		shifts.append(s)
	for s in range(sx / 2, sx):
		shifts.append(s)
	var err := ""
	for an: Vector3i in anchors:
		var d := deck_outward(an.x, an.y, BeltSim.dir_from_yaw(rot_hint))
		var dv: Vector2i = BeltSim.DIRS[d]
		var pv: Vector2i = BeltSim.DIRS[BeltSim.left_of(d)]
		for s in shifts:
			var pos := BeltSim.tile_center(self, BeltSim.key(an.x + dv.x - pv.x * s, an.y + dv.y - pv.y * s, an.z))
			var rot := yaw_of_dir(d)
			var why := deck_check(type, pos, rot)
			if why == "":
				return {"pos": pos, "rot": rot}
			if err == "":
				err = why
	return {"err": err}

## Zielpunkt fürs Gerüst aus einem Strahltreffer: auf einer Oberseite ein Stück darüber; auf einer
## senkrechten Wand (Stufenwand) oben auf den Ziegel dahinter – das Gerüst kommt dann an diese Stufe.
static func deck_aim(hit_pos: Vector3, normal: Vector3) -> Vector3:
	if absf(normal.y) < 0.5:
		return hit_pos - normal * 0.3 + Vector3(0, Cfg.BRICK, 0)
	return hit_pos + normal * 0.3

# --- Schrägaufzug ------------------------------------------------------------
## Lage aus dem Zielpunkt: ein Feld auf dem Boden direkt vor der untersten Schicht, Blick zur Pyramide.
## Gibt {pos, rot} oder {err} zurück.
func lift_place(aim: Vector3) -> Dictionary:
	var c := BeltSim.unkey(BeltSim.world_to_tile(self, aim))
	if c.z != 0:
		return {"err": "Der Aufzug gehört unten an den Fuß der Pyramide."}
	var out := deck_outward(c.x, c.y, -1)
	var din: Vector2i = -BeltSim.DIRS[out]
	if BeltSim.pyramid_cell(self, c.x, c.y, 0) >= 0 or BeltSim.pyramid_cell(self, c.x + din.x, c.y + din.y, 0) < 0:
		return {"err": "Stell den Aufzug direkt vor die unterste Schicht."}
	var k := BeltSim.key(c.x, c.y, 0)
	if belts.has(k) or shafts.has(k) or shaft_alias.has(k) or obj_tiles.has(k):
		return {"err": "Da ist etwas im Weg."}
	return {"pos": BeltSim.tile_center(self, k), "rot": yaw_of_dir((out + 2) % 4)}

## Oberste Stufe, die der Käfig von hier erreicht: die Schräge hinauf, solange jede Stufe fertig ist.
## Vector3i(i, j, stufe); stufe 0 = noch keine.
func lift_top(pos: Vector3, rot: float) -> Vector3i:
	var c := BeltSim.unkey(BeltSim.world_to_tile(self, pos))
	var dv: Vector2i = BeltSim.DIRS[BeltSim.dir_from_yaw(rot)]
	var top := Vector3i(c.x, c.y, 0)
	for k in range(1, layout.layers + 1):
		var t := Vector2i(c.x + dv.x * k, c.y + dv.y * k)
		if not BeltSim.solid(self, t.x, t.y, k - 1):
			break
		top = Vector3i(t.x, t.y, k)
	return top

## Fahrzeit für eine Fahrt bis zur Stufe lvl (Weg entlang der 45°-Schräge).
static func lift_time(lvl: int) -> float:
	return maxf(Cfg.LIFT_MIN_TIME, lvl * Cfg.BRICK * sqrt(2.0) / Cfg.LIFT_SPEED)

## Mitte des Decks relativ zu pos in lokalen Koordinaten (für Vorschau und Modell).
static func deck_center_local(type: String) -> Vector3:
	var sz: Vector2i = Cfg.DECK_SIZE[type]
	return Vector3(-(sz.x - 1) * 0.5 * Cfg.BRICK, 0.0, -(sz.y - 1) * 0.5 * Cfg.BRICK)

## Was liegt noch auf dem Gerüst? "" = leer. Ob ein Spieler darauf steht, prüft World (dort sind die Positionen).
func deck_busy(oid: int) -> String:
	if not objects.has(oid) or not is_deck(objects[oid].type):
		return ""
	var tiles := object_tiles(objects[oid])
	for k in tiles:
		if belts.has(k) or shafts.has(k) or shaft_alias.has(k):
			return "Räum zuerst das Gerüst ab – da liegt noch ein Band oder eine Welle."
	for o2 in objects:
		if o2 == oid or is_deck(objects[o2].type):
			continue
		for k in object_tiles(objects[o2]):
			if tiles.has(k):
				return "Räum zuerst das Gerüst ab – %s steht noch darauf." % _plan_name(objects[o2].type)
	for lid in loose:
		if tiles.has(BeltSim.world_to_tile(self, loose[lid].pos)):
			return "Räum zuerst das Gerüst ab – da liegen noch Ziegel."
	return ""

static func _plan_name(type: String) -> String:
	return str(Cfg.PLANS[type].name) if Cfg.PLANS.has(type) else type

## Rasterfelder, die ein Objekt belegt (für Bänder und blockierte Pyramidenzellen).
func object_tiles(o: Dictionary) -> Array:
	if o.type == "steinrampe":
		return ramp_tiles(o.pos, float(o.get("rot", 0.0)))
	if is_deck(o.type):
		return deck_tiles(o.type, o.pos, float(o.get("rot", 0.0)))
	var rel: Vector3 = (o.pos as Vector3) - layout.center
	var lvl := maxi(0, int(floor((rel.y + 0.3) / Cfg.BRICK)))
	var r := footprint(o.type) * 0.7
	var out := []
	var ci := int(round(rel.x / Cfg.BRICK))
	var cj := int(round(rel.z / Cfg.BRICK))
	for i in range(ci - 2, ci + 3):
		for j in range(cj - 2, cj + 3):
			if absf(i * Cfg.BRICK - rel.x) <= r and absf(j * Cfg.BRICK - rel.z) <= r:
				out.append(BeltSim.key(i, j, lvl))
	if out.is_empty():
		out.append(BeltSim.key(ci, cj, lvl))
	# Feste Arbeitsplätze (Hocker mit Stufen, bis 0,8 m nach außen) belegen ihre Felder mit, damit kein Band
	# und kein Gebäude durch den Sitz läuft (0.9.40); Stehplätze ohne Hocker belegen nichts (0.9.42)
	var built := str(o.type) in Cfg.WORK_SEATED or Cfg.WORK_STEP.has(str(o.type))   # Hocker oder Podest
	for i in (Cfg.WORK_SPOTS.get(str(o.type), []) if built else []).size():
		var sp := ShabtiSim.work_spot(o, i) - layout.center
		var outw := (sp - rel) * Vector3(1, 0, 1)
		for p in [sp, sp + outw.normalized() * 0.8]:
			var k := BeltSim.key(int(round(p.x / Cfg.BRICK)), int(round(p.z / Cfg.BRICK)), lvl)
			if not out.has(k):
				out.append(k)
	return out

func rebuild_caches() -> void:
	obj_ver += 1
	obj_tiles.clear()
	obj_out.clear()
	blocked.clear()
	decks.clear()
	deck_anchors.clear()
	for oid in objects:
		if objects[oid].type == "karren":
			continue
		if is_deck(objects[oid].type):
			# Gerüstfelder sind Boden, kein belegtes Feld: Bänder und Gebäude dürfen darauf
			var o: Dictionary = objects[oid]
			var dts := object_tiles(o)
			var dv: Vector2i = BeltSim.DIRS[BeltSim.dir_from_yaw(float(o.get("rot", 0.0)))]
			for n in dts.size():
				decks[dts[n]] = oid
				if n < int(Cfg.DECK_SIZE[o.type].x):
					var c0 := BeltSim.unkey(dts[n])
					var cell := BeltSim.pyramid_cell(self, c0.x - dv.x, c0.y - dv.y, c0.z - 1)
					if cell >= 0:
						deck_anchors[cell] = oid
			continue
		for k in object_tiles(objects[oid]):
			obj_tiles[k] = oid
	shaft_alias.clear()
	for k in shafts:
		if shafts[k].t == "wellenaufsatz":
			var ca := BeltSim.unkey(k)
			shaft_alias[BeltSim.key(ca.x, ca.y, ca.z + 1)] = k
	for k in belts.keys() + shafts.keys():
		var c := BeltSim.unkey(k)
		var cell := BeltSim.pyramid_cell(self, c.x, c.y, c.z)
		if cell >= 0:
			blocked[cell] = true
	for k in obj_tiles:
		var c := BeltSim.unkey(k)
		var cell := BeltSim.pyramid_cell(self, c.x, c.y, c.z)
		if cell >= 0:
			blocked[cell] = true
		var oid: int = obj_tiles[k]
		if not (objects[oid].has("bricks") or objects[oid].has("out") or objects[oid].type in ["lehmhaufen", "polierstein", "schreiberbank", "siebschale", "wiegesieb"]) \
				or objects[oid].type == "karren":
			continue
		for d in 4:
			var nk := BeltSim.neighbor(k, d)
			if belts.has(nk) and int(belts[nk].d) == d and belts[nk].t != "rollsteig" and not obj_tiles.has(nk) \
					and BeltSim.in_level(belts[nk], c.z) == c.z:
				if not obj_out.has(oid):
					obj_out[oid] = []
				if not (obj_out[oid] as Array).has(nk):
					(obj_out[oid] as Array).append(nk)

## Ziegel der aktuellen Schicht, die von Lagern, Bändern oder Gebäuden blockiert sind.
func blocked_in_layer(l: int) -> int:
	var n := 0
	for cell in blocked:
		if placed[cell] == 0 and layout.decode(cell).x == l:
			n += 1
	return n

## Wer blockiert Ziegelplätze der Schicht l? [V v2 1:07:26, 1:11:52, 1:12:09]
## {"cells": [Zellen], "free": freie, nicht blockierte Plätze, "list": [[art, id, anzahl], …] (meiste zuerst)}
## art: "object" (Objekt-ID), "belt"/"shaft" (Feldschlüssel)
func layer_blockers(l: int) -> Dictionary:
	var counts := {}
	var cells := []
	var add := func(kind: String, id: int, k: int) -> void:
		var c := BeltSim.unkey(k)
		var cell := BeltSim.pyramid_cell(self, c.x, c.y, c.z)
		if cell < 0 or placed[cell] != 0 or layout.decode(cell).x != l or cells.has(cell):
			return
		cells.append(cell)
		var key := "%s:%d" % [kind, id]
		counts[key] = [kind, id, int(counts.get(key, [kind, id, 0])[2]) + 1]
	for k in obj_tiles:
		add.call("object", int(obj_tiles[k]), k)
	for k in belts:
		add.call("belt", k, k)
	for k in shafts:
		add.call("shaft", k, k)
	var list := counts.values()
	list.sort_custom(func(a, b): return int(a[2]) > int(b[2]))
	var free := layout.layer_size(l) - layer_counts[l] - cells.size() if l < layout.layers else 0
	return {"cells": cells, "free": free, "list": list}

## Anzeigename eines Blockers aus layer_blockers
func blocker_name(e: Array) -> String:
	match str(e[0]):
		"object":
			return _plan_name(str(objects[int(e[1])].type)) if objects.has(int(e[1])) else "Gebäude"
		"belt":
			return _plan_name(str(belts[int(e[1])].t)) if belts.has(int(e[1])) else "Band"
		"shaft":
			return _plan_name(str(shafts[int(e[1])].t)) if shafts.has(int(e[1])) else "Welle"
	return "?"

## Warnzeile unter der Schicht-Leiste (eigene Texte); carry_key = Taste fürs Aufheben. "" = nichts blockiert
func blocker_text(l: int, carry_key: String) -> String:
	if l >= layout.layers:
		return ""
	var info := layer_blockers(l)
	var list: Array = info.list
	if list.is_empty():
		return ""
	var first: Array = list[0]
	var name := blocker_name(first)
	var total: int = (info.cells as Array).size()
	var how := "%s halten zum Versetzen" % carry_key if str(first[0]) == "object" else "mit dem Hammer Q halten zum Abreißen"
	if int(info.free) <= 0:
		if list.size() == 1:
			return "%s steht auf den letzten %d Plätzen von Schicht %d – %s, damit die Schicht fertig wird" % [name, total, l + 1, how]
		return "%s und %d weitere Dinge stehen auf den letzten %d Plätzen von Schicht %d – weg damit, damit die Schicht fertig wird" % [name, list.size() - 1, total, l + 1]
	var t := "%s blockiert %d Ziegel auf Schicht %d – %s" % [name, int(first[2]), l + 1, how]
	if list.size() > 1:
		t += " (%d Ziegel durch %d Dinge blockiert)" % [total, list.size()]
	return t

static func is_monument(type: String) -> bool:
	return Cfg.PLANS.has(type) and Cfg.PLANS[type].cat == "monumente"

# --- Spieler ---------------------------------------------------------------
## Peitsche [V]: jeder kauft seine eigene; der Zähler in plans_bought bestimmt den nächsten Preis
func has_whip(pname: String) -> bool:
	return players.has(pname) and int(players[pname].get("whip", 0)) > 0

func give_whip(pname: String) -> void:
	ensure_player(pname)["whip"] = 1
	plans_bought["peitsche"] = int(plans_bought.get("peitsche", 0)) + 1

func ensure_player(pname: String) -> Dictionary:
	if not players.has(pname):
		players[pname] = {"bowl": 0, "stack": [], "strength": 0, "speed": 0, "str_xp": 0, "spd_xp": 0,
			"upgrades": {}, "tut": 0, "placed": 0, "carried": [], "gold": 0, "st": {}, "look": {"g": 0, "s": 0},
			"pos": Vector3(randf_range(-4, 4), 1.0, CAMP_Z + 6.0)}
	return players[pname]

## Eigener Fortschritt hängt an der Spieler-Kennung, nicht am Namen (Wunsch Nick, 0.9.10).
## pid: Kennung des Spielers ("" = unbekannt), wanted: gewünschter Name, online: Namen, die gerade im Spiel sind.
## Gibt den Namen zurück, unter dem der Spieler in players geführt wird:
## - bekannte Kennung mit neuem Namen → Eintrag samt Upgrades zieht auf den neuen Namen um
## - Name gehört einer anderen Kennung oder ist gerade im Spiel → Zahl anhängen (Nick → Nick2)
## - alter Eintrag ohne Kennung (Spielstände vor 0.9.10) → wer zuerst mit dem Namen kommt, übernimmt ihn
func claim_player(pid: String, wanted: String, online: Array) -> String:
	var base := wanted.strip_edges().substr(0, 20)
	if base == "":
		base = "Spieler"
	var owner := {}   # Name -> Kennung
	for k in ids:
		owner[ids[k]] = k
	var old := str(ids.get(pid, "")) if pid != "" else ""
	if old in online:
		old = ""   # dieselbe Kennung ist schon im Spiel (zweites Fenster am selben PC): wie ohne Kennung
		pid = ""
	var final := base
	var n := 2
	# Beim Umziehen auch alte Einträge ohne Kennung nicht überschreiben
	while final != old and (final in online or (owner.has(final) and owner[final] != pid)
			or (old != "" and players.has(final) and not owner.has(final))):
		final = "%s%d" % [base, n]
		n += 1
	if old != "" and old != final and players.has(old):
		players[final] = players[old]
		players.erase(old)
		for oid in objects:
			var o: Dictionary = objects[oid]
			if str(o.get("pusher", "")) == old:
				o.pusher = ""
			if str(o.get("rider", "")) == old:
				o.rider = ""
		for oid in held:
			if str(held[oid].by) == old:
				held[oid].by = final
	if pid != "":
		ids[pid] = final
	ensure_player(final)
	return final

func pers_lvl(pname: String, id: String) -> int:
	return int(ensure_player(pname).upgrades.get(id, 0))

func team_lvl(id: String) -> int:
	return int(team.get(id, 0))

func stack_cap(pname: String) -> int:
	return Cfg.stack_capacity(int(ensure_player(pname).strength)) + int(round(blessing_value("koloss")))

## Amphore je Stufe; Fassung wächst mit der Stärke (Cfg.CLAY_PER_STR).
func bowl_level(pname: String) -> Array:
	var l: Array = Cfg.BOWL_LEVELS[pers_lvl(pname, "amphore")].duplicate()
	l[0] = int(round(float(l[0]) * (1.0 + Cfg.CLAY_PER_STR * int(ensure_player(pname).strength))))
	return l

func place_reach(pname: String) -> float:
	var r := float(Cfg.PERSONAL_UPGRADES.lange_arme.vals[pers_lvl(pname, "lange_arme")]) + 1.5 * team_lvl("weite_reichweite")
	return r * HerdSim.reach_mult(self, pname)

func throw_speed() -> float:
	return Cfg.THROW_SPEED + Cfg.THROW_PER_REACH_LVL * team_lvl("weite_reichweite")

func bricks_per_click(pname: String) -> int:
	var g := Cfg.GLOVES_PER_CLICK if gloves else (Cfg.LEATHER_PER_CLICK if leather else (Cfg.LINEN_PER_CLICK if linen else 1))
	return maxi(1 + pers_lvl(pname, "zus_haende"), g)

func fan_hand_mult(pname: String) -> float:
	return float(Cfg.PERSONAL_UPGRADES.handfaecher.vals[pers_lvl(pname, "handfaecher")])

func fan_hand_range(pname: String) -> float:
	return float(Cfg.FAN_HAND_RANGE[pers_lvl(pname, "handfaecher")])

## Palmwedel: Formgestelle vor dem Spieler, nächste zuerst, bis die Formengrenze der Stufe erreicht ist.
func fan_hand_targets(pname: String, origin: Vector3, dir: Vector3) -> Array:
	var lvl := pers_lvl(pname, "handfaecher")
	var d := Vector3(dir.x, 0, dir.z).normalized()
	var cands := []
	for rid in objects:
		var r: Dictionary = objects[rid]
		if r.type != "rack" or not rack_has_drying(rid):
			continue
		var to: Vector3 = (r.pos as Vector3) - origin
		to.y = 0
		if to.length() <= float(Cfg.FAN_HAND_RANGE[lvl]) and (to.length() < 1.5 or d.dot(to.normalized()) > 0.6):
			cands.append([to.length(), rid])
	cands.sort()
	var out := []
	var molds := 0
	for c in cands:
		var n := 0
		for m in objects[c[1]].molds:
			if int(m.state) == MOLD_DRYING:
				n += 1
		if molds > 0 and molds + n > int(Cfg.FAN_HAND_MOLDS[lvl]):
			break
		molds += n
		out.append(c[1])
	return out

func move_mult(pname: String) -> float:
	var m := Cfg.speed_mult(int(ensure_player(pname).speed))
	m *= 1.0 + blessing_value("anubis") / 100.0
	if horn_until > play_time:
		m *= Cfg.HORN_WALK_MULT
	if shoes:
		m *= Cfg.SHOES_WALK_MULT
	m *= maxf(Cfg.CARRY_SHABTI_MIN, 1.0 - Cfg.CARRY_SHABTI_SLOW * arms_weight(pname))
	return m * HerdSim.walk_mult(self, pname)

## Gewicht der getragenen Shabti: jeder zählt 1, Kräftiger Bau zählt 2 [V].
func arms_weight(pname: String) -> float:
	var w := 0.0
	for sid in ensure_player(pname).get("carried", []):
		if shabti.has(int(sid)):
			w += Cfg.TRAIT_HEAVY_ARMS if ShabtiSim.has_trait(shabti[int(sid)], "schwerer_bau") else 1.0
	return w

func xp_mult() -> int:
	return int(Cfg.TEAM_UPGRADES.bronzehanteln.vals[team_lvl("bronzehanteln")])

func dry_mult() -> float:
	var m := 1.0 + float(Cfg.TEAM_UPGRADES.sonnentrocknung.vals[team_lvl("sonnentrocknung")]) / 100.0
	m *= 1.0 + blessing_value("obelisk") / 100.0
	if boon_on("segen_nil"):
		m *= 1.25   # Flutsegen [V vHK 3:23:42]
	return m

# --- Monumente und Segen ------------------------------------------------------
## Qualität eines Monuments: Durchschnitt der Ziegelfaktoren [V „Qualität ×1.0“].
static func monument_quality(o: Dictionary) -> float:
	return float(o.get("qsum", 0.0)) / float(o.filled) if int(o.get("filled", 0)) > 0 else 1.0

## Wirkung eines vollendeten Monuments (Prozent bzw. Ziegel), 0 wenn nicht vollendet.
func blessing_value(type: String) -> float:
	if not blessings.has(type):
		return 0.0
	return float(Cfg.PLANS[type].base) * float(blessings[type]) * (1.0 + prayer_bonus(type))

## Betende Shabti vor dem Monument: Mannschaftsbonus / 10 [V „+189 % · Segen +19 %“]
func prayer_bonus(type: String) -> float:
	if not blessings.has(type):
		return 0.0
	for oid in objects:
		if objects[oid].type == type:
			return MachineSim.crew_bonus(self, oid) / Cfg.PRAYER_DIV
	return 0.0

## Anzahl betender Shabti vor einem Monument-Typ
func praying(type: String) -> int:
	for oid in objects:
		if objects[oid].type == type:
			return mini(PowerSim._shabti_at(self, oid).size(), MachineSim.seats(objects[oid]))
	return 0

static func blessing_text(type: String, quality: float) -> String:
	var p: Dictionary = Cfg.PLANS[type]
	return "%s · %s" % [p.blessing, str(p.effect) % int(round(float(p.base) * quality))]

## Tempel des Ptah: Veredeln schneller.
func refine_mult() -> float:
	return 1.0 + blessing_value("tempel") / 100.0

## Trainings-XP gutschreiben. stat: "strength" oder "speed". Gibt true zurück, wenn eine Stufe erreicht wurde.
func add_xp(pname: String, stat: String, amount: int) -> bool:
	var p := ensure_player(pname)
	var key := "str_xp" if stat == "strength" else "spd_xp"
	p[key] = int(p[key]) + amount
	var up := false
	while int(p[key]) >= Cfg.xp_needed(int(p[stat]), stat):
		p[key] = int(p[key]) - Cfg.xp_needed(int(p[stat]), stat)
		p[stat] = int(p[stat]) + 1
		up = true
	return up

# --- Pyramide --------------------------------------------------------------
## Spieler dürfen überall im Pyramidenbereich setzen, auch wenn die Schicht darunter noch Lücken hat
## (Wunsch Nick, 0.8.5). Shabti und Massentests bauen weiter von unten nach oben (need_support = true).
func can_place(id: int, need_support := false) -> bool:
	if id < 0 or id >= layout.total:
		return false
	if placed[id] != 0 or blocked.has(id) or id == capstone_id():
		return false
	return not need_support or layout.is_supported(placed, id)

var _coin_frac := 0.0   # Münz-Bruchteile aus der Gunst der Sphinx (nur Server)

# --- Nilhändler ---------------------------------------------------------------------
## here: liegt ein Boot an; t: Sekunden bis Ankunft bzw. Abfahrt; offers: [{id, coins, need}]; active: angenommene Karte (-1);
## got: bereits gelieferte Waren der aktiven Karte.
var trader := {"here": false, "t": Cfg.TRADER_AWAY, "name": "", "offers": [], "active": -1, "got": {}, "visits": 0}
var gloves := false          # Vergoldete Handschuhe (fürs Team)
var linen := false           # Leinenhandschuhe (fürs Team, 2 Ziegel je Klick) – 0.9.17
var leather := false         # Lederhandschuhe (fürs Team, 3 Ziegel je Klick) – 0.9.110
var shoes := false           # Schuhwerk vom Händler (fürs Team, Laufen +5 %) – 0.9.17
var pantry := {}             # Teeküchen-Zutaten vom Händler (id → true) – 0.9.17
var boons := {}              # Segen vom Händler: Karten-ID → play_time, bis wann er wirkt – 0.9.17
var recipes: Array = _start_recipes()   # Teeküche: Rezepte, die das Team kennt [V „ein bekanntes Rezept“]
var horn_until := 0.0       # Horn des Pharaos: bis wann das Team schneller ist
var trader_dirty := false    # Server: Bänder haben geliefert → Fortschritt senden
var blueprints := {}         # vom Händler gekaufte Baupläne
var carve_q := 0.0           # Summe der Qualitäten aller geschnitzten/gepressten Ziegel (Hieroglyphen-Galerie)
var carve_n := 0             # Anzahl dazu
var golden_chance := Cfg.GOLDEN_MOLD_CHANCE   # Tests setzen sie hoch
var forced_offers := []      # Tests: nur diese Händlerkarten anbieten (nicht gespeichert)
var provisions_new := []     # Server: gerade abgestellte Proviant-Kisten (Objekt-IDs) → an alle senden
var golden_caught := []      # Server: Formenregale, in denen gerade ein goldener Ziegel getrocknet ist → Meldung
var rng := RandomNumberGenerator.new()

## Händlerzustand aus JSON (Zahlen kommen als float zurück).
static func trader_from(tr: Dictionary) -> Dictionary:
	var offers := []
	for o in tr.get("offers", []):
		var need := {}
		for k in o.need:
			need[str(k)] = int(o.need[k])
		offers.append({"id": str(o.id), "coins": int(o.coins), "need": need})
	var got := {}
	for k in tr.get("got", {}):
		got[str(k)] = int(tr.got[k])
	return {"here": bool(tr.here), "t": float(tr.t), "name": str(tr.get("name", "")), "offers": offers,
		"active": int(tr.get("active", -1)), "got": got, "visits": int(tr.get("visits", 0))}

func plan_available(id: String) -> bool:
	return not Cfg.PLANS[id].get("trader", false) or blueprints.has(id)

## Server: Händler kommt und geht. Gibt "arrive"/"leave"/"" zurück.
func trader_tick(dt: float, rng: RandomNumberGenerator) -> String:
	if kai_id() < 0 and _kai_held():
		return ""   # Kai wird gerade versetzt: Boot und Zähler warten [A]
	if kai_id() < 0:
		# Kai abgerissen: ein wartendes Boot legt ab, der Zähler beginnt neu
		var was_here := bool(trader.here)
		trader.merge({"here": false, "t": Cfg.TRADER_AWAY, "offers": [], "active": -1, "got": {}}, true)
		return "leave" if was_here else ""
	if placed_count < Cfg.TRADER_UNLOCK:
		return ""
	trader.t = float(trader.t) - dt
	if float(trader.t) > 0.0:
		return ""
	if bool(trader.here):
		trader.here = false
		trader.t = Cfg.TRADER_AWAY
		trader.offers = []
		trader.active = -1
		trader.got = {}
		return "leave"
	trader.here = true
	trader.t = Cfg.TRADER_STAY
	trader.visits = int(trader.visits) + 1
	trader.name = Cfg.TRADER_NAMES[int(trader.visits) % Cfg.TRADER_NAMES.size()]
	trader.offers = trader_offers(rng)
	trader.active = -1
	trader.got = {}
	return "arrive"

## Kann das Team diese Karte noch brauchen? (Einmalige Dinge, die es schon hat, bietet der Händler nicht mehr an.)
func trader_card_useful(id: String) -> bool:
	id = Cfg.trader_base(id)   # 0.9.122: Münzvariante zählt wie ihre Karte
	match id:
		"goldhandschuhe":
			return not gloves
		"leinenhandschuhe":
			return not gloves and not linen and not leather
		"lederhandschuhe":
			return not gloves and not leather
		"schilflaeufer":
			return not shoes
		"sonnenobelisk":
			return not blueprints.has(id)
		"ras_almanach":
			return team_lvl("sonnentrocknung") < int(Cfg.TEAM_UPGRADES.sonnentrocknung.max)
		"montu_gewichte":
			return team_lvl("bronzehanteln") < int(Cfg.TEAM_UPGRADES.bronzehanteln.max)
		"belebungsrolle":
			return team_lvl("shabti_zauber") < int(Cfg.TEAM_UPGRADES.shabti_zauber.max)
		"shabti_tausch":
			return _swap_candidates() > 0   # nur, wenn das Team einen Shabti hat, der noch kein Blattgold trägt [A]
	if Cfg.TRADER_CARDS[id].has("herd"):
		return not pantry.has(str(Cfg.TRADER_CARDS[id].herd))
	if Cfg.TRADER_CARDS[id].get("provision", false):
		return kai_id() >= 0   # die Kiste braucht einen Kai, an dem sie steht
	return true   # Segen gehen immer

## Objekt-ID des Nil-Kais (es gibt höchstens einen [V]), sonst -1
func kai_id() -> int:
	for oid in objects:
		if objects[oid].type == "nilkai":
			return oid
	return -1

func _kai_held() -> bool:
	for oid in held:
		if str(held[oid].o.type) == "nilkai":
			return true
	return false

## Segen aktiv? (Karten-ID wie in Cfg.TRADER_CARDS)
func boon_on(id: String) -> bool:
	return float(boons.get(id, 0.0)) > play_time

## Drei Angebote aus allen brauchbaren Karten [V drei Karten je Besuch], Preise schwanken bei jedem Besuch.
func trader_offers(rng: RandomNumberGenerator) -> Array:
	var ids := []
	for id in Cfg.TRADER_CARDS:
		if trader_card_useful(id) and (forced_offers.is_empty() or id in forced_offers):
			ids.append(id)
	# Zufällig mischen (mit dem Server-Zufall, damit Tests wiederholbar bleiben)
	for i in range(ids.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp = ids[i]
		ids[i] = ids[j]
		ids[j] = tmp
	# 0.9.122: je Besuch höchstens eine Fassung derselben Karte (Waren- oder Münzvariante)
	var pick := []
	var bases := {}
	for id in ids:
		if pick.size() >= Cfg.TRADER_OFFERS:
			break
		var b := Cfg.trader_base(id)
		if not bases.has(b):
			bases[b] = true
			pick.append(id)
	var out := []
	for id in pick:
		var c: Dictionary = Cfg.TRADER_CARDS[id]
		var v := float(c.get("var", Cfg.TRADER_PRICE_VAR))
		var f := 1.0 + rng.randf_range(-v, v)
		var need := {}
		var coins := float(c.coins) * f * trader_price_scale(int(c.z))
		var mix: bool = (c.need as Dictionary).has("m1")
		if mix:
			var mixed := trader_mix(c, f * trader_price_scale(int(c.z)), rng)
			coins = float(mixed.coins)
			need.merge(mixed.need)
		for k in c.need:
			if mix and k in ["m1", "clay"]:
				continue
			need[k] = maxi(1, int(round(float(c.need[k]) * f / (1000.0 if k == "clay" else 1.0))) * (1000 if k == "clay" else 1))
		out.append({"id": id, "coins": maxi(10, int(round(coins / 10.0)) * 10), "need": need})
	return out

## Gesamtwert einer Karte mit Lehmziegeln je Besuch neu in Münzen, Ton und Lehmziegel aufteilen [V/A, Cfg.TRADER_CLAY_*].
## mult = Preisschwankung × Fortschrittsfaktor. Gibt {"coins": float, "need": {"m1", ggf. "clay" in Gramm}} zurück.
static func trader_mix(c: Dictionary, mult: float, rng: RandomNumberGenerator) -> Dictionary:
	var kg := float(c.need.get("clay", 0)) / 1000.0
	var wares := float(c.need.m1) + kg * Cfg.TRADER_CLAY_KG_VALUE
	var total := (float(c.coins) + wares) * mult
	var share := clampf(float(c.coins) / (float(c.coins) + wares) + rng.randf_range(-Cfg.TRADER_SHARE_VAR, Cfg.TRADER_SHARE_VAR), 0.1, 0.95)
	var rest := total * (1.0 - share)
	var need := {}
	if rng.randf() < Cfg.TRADER_CLAY_CHANCE and rest * Cfg.TRADER_CLAY_SHARE >= 5.0 * Cfg.TRADER_CLAY_KG_VALUE:
		var ckg := maxi(5, int(round(rest * Cfg.TRADER_CLAY_SHARE / Cfg.TRADER_CLAY_KG_VALUE / 5.0)) * 5)   # Ton in 5-kg-Schritten [B 40/45/75 kg]
		need["clay"] = ckg * 1000
		rest -= ckg * Cfg.TRADER_CLAY_KG_VALUE
	need["m1"] = maxi(5, int(round(rest / 5.0)) * 5)
	return {"coins": total * share, "need": need}

## Preisfaktor einer Karte, die bei z gesetzten Ziegeln „coins“ kostete [A, Cfg.TRADER_M0].
func trader_price_scale(z: int) -> float:
	return (Cfg.TRADER_M0 + Cfg.TRADER_M_PER_BRICK * placed_count) / (Cfg.TRADER_M0 + Cfg.TRADER_M_PER_BRICK * z)

## Was von der aktiven Karte noch fehlt (Schlüssel wie need).
func trader_missing() -> Dictionary:
	var out := {}
	if int(trader.active) < 0:
		return out
	var need: Dictionary = trader.offers[int(trader.active)].need
	for k in need:
		var m := int(need[k]) - int(trader.got.get(k, 0))
		if m > 0:
			out[k] = m
	return out

## Ware zum Kai liefern. Gibt die angenommene Menge zurück.
func trader_deliver(key: String, amount: int) -> int:
	var miss := trader_missing()
	if not miss.has(key) or amount <= 0:
		return 0
	var n := mini(amount, int(miss[key]))
	trader.got[key] = int(trader.got.get(key, 0)) + n
	return n

func _swap_candidates() -> int:
	var n := 0
	for sid in shabti:
		if not ShabtiSim.has_trait(shabti[sid], Cfg.SWAP_TRAIT):
			n += 1
	return n

## Shabti-Tausch am Kai: der nächste Shabti in den Armen (ohne Blattgold) wird zum Gold-Shabti und bleibt in den Armen.
## Gibt seine ID zurück, -1 wenn die aktive Karte keinen Shabti braucht oder keiner zu tauschen ist.
func trader_swap_shabti(pname: String) -> int:
	if not trader_missing().has("shabti"):
		return -1
	for sid in ensure_player(pname).get("carried", []):
		if shabti.has(int(sid)) and not ShabtiSim.has_trait(shabti[int(sid)], Cfg.SWAP_TRAIT):
			trader_deliver("shabti", 1)
			ShabtiSim.make_gold(shabti[int(sid)])
			return int(sid)
	return -1

## Belohnung der aktiven Karte vergeben, wenn alles geliefert ist. Gibt die Karten-ID zurück ("" wenn noch nicht fertig).
func trader_complete() -> String:
	if int(trader.active) < 0 or not trader_missing().is_empty():
		return ""
	var id: String = trader.offers[int(trader.active)].id
	trader_grant(id)
	trader.offers.remove_at(int(trader.active))
	trader.active = -1
	trader.got = {}
	return id

## Wirkung einer Händlerkarte vergeben (Handel abgeschlossen oder Konsole). false, wenn das Team sie schon voll hat.
func trader_grant(id: String) -> bool:
	if not Cfg.TRADER_CARDS.has(id) or not trader_card_useful(id):
		return false
	id = Cfg.trader_base(id)   # 0.9.122: Münzvariante wirkt wie ihre Karte (Segen läuft unter derselben ID)
	var c: Dictionary = Cfg.TRADER_CARDS[id]
	match id:
		"goldhandschuhe":
			gloves = true
		"leinenhandschuhe":
			linen = true
		"lederhandschuhe":
			leather = true
		"schilflaeufer":
			shoes = true
		"ras_almanach":
			team["sonnentrocknung"] = team_lvl("sonnentrocknung") + 1
		"montu_gewichte":
			team["bronzehanteln"] = team_lvl("bronzehanteln") + 1
		"belebungsrolle":
			team["shabti_zauber"] = team_lvl("shabti_zauber") + 1
		"sonnenobelisk":
			blueprints[id] = true
		"shabti_tausch":
			pass   # die Wirkung kam schon beim Abliefern (trader_swap_shabti)
		_:
			if c.get("provision", false):
				var kai := kai_id()
				if kai < 0:
					return false
				var ko: Dictionary = objects[kai]
				var pos: Vector3 = (ko.pos as Vector3) + Cfg.PROVISION_OFFSET.rotated(Vector3.UP, float(ko.rot))
				var oid := add_object("tablett", pos, float(ko.rot))
				objects[oid].merge(HerdSim.provision_crate(), true)
				provisions_new.append(oid)
			elif c.has("herd"):
				pantry[str(c.herd)] = true
			elif str(c.kind).begins_with("SEGEN"):
				# Ein zweiter Kauf verlängert ab dem jetzigen Ende [A]
				boons[id] = maxf(float(boons.get(id, 0.0)), play_time) + Cfg.BOON_TIME
			else:
				return false
	return true

## Alles, was Händlerkarten dauerhaft oder auf Zeit freischalten – so geht es an die Gäste.
func trader_perks() -> Dictionary:
	return {"gloves": gloves, "linen": linen, "leather": leather, "shoes": shoes, "pantry": pantry.duplicate(), "boons": boons.duplicate(),
		"blueprints": blueprints.duplicate(), "team": team.duplicate()}

func set_trader_perks(d: Dictionary) -> void:
	gloves = bool(d.get("gloves", false))
	linen = bool(d.get("linen", false))
	leather = bool(d.get("leather", false))
	shoes = bool(d.get("shoes", false))
	pantry = {}
	for k in d.get("pantry", {}):
		pantry[str(k)] = true
	boons = {}
	for k in d.get("boons", {}):
		boons[str(k)] = float(d.boons[k])
	blueprints = {}
	for k in d.get("blueprints", {}):
		blueprints[str(k)] = true
	team = {}
	for k in d.get("team", {}):
		team[str(k)] = int(d.team[k])

## by: Spielername (von Hand oder aus dem Karren) – zählt für „Fleißigste Bauer“ der Schicht.
func apply_place(id: int, mat: int, by := "") -> int:
	placed[id] = mat
	placed_count += 1
	var l := layout.decode(id).x
	layer_counts[l] += 1
	if by != "":
		var lb: Dictionary = layer_by.get(l, {})
		lb[by] = int(lb.get(by, 0)) + 1
		layer_by[l] = lb
	if layer_complete(l) and l < layout.layers - 1 and not layers_paid.has(l):
		layers_paid[l] = true
		var bonus := layer_bonus(l)
		coins += bonus
		pending_layers.append([l, bonus])
	if placed_count > ms_paid:
		ms_paid = placed_count
		var mb := milestone_bonus(placed_count)
		if mb > 0:
			coins += mb
			pending_ms.append([placed_count, mb])
	if holes.has(id):   # „Ein wieder gefülltes Loch bringt keine Münzen“ [V vR 0:43:32]
		holes.erase(id)
		return 0
	# Bruchteile sammeln (Schnitz-Faktor, Sphinx +15 %), damit auch kleine Ziegel auf Dauer genau zählen
	var f := Cfg.layer_value(l, layout.layers) * Cfg.coin_mult(mat)
	if blessings.has("sphinx"):
		f *= 1.0 + blessing_value("sphinx") / 100.0
	f += _coin_frac
	var reward := int(floor(f + 1e-6))
	_coin_frac = maxf(0.0, f - reward)
	coins += reward
	return reward

## Karren, den dieser Spieler gerade schiebt (oder -1).
func trolley_cap(o: Dictionary) -> int:
	return int(MachineSim.level_value_of("karren", o, "cap"))

func pushed_trolley(pname: String) -> int:
	for oid in objects:
		var o: Dictionary = objects[oid]
		if o.type == "karren" and str(o.pusher) == pname:
			return oid
	return -1

## Fassung des Poliersteins: [Eingang, Ausgang] je Behälter-Stufe [V 20 / 40 bei ×1].
static func polish_caps(o: Dictionary) -> Array:
	var b := int(MachineSim.level_value_of("polierstein", o, "bin"))
	return [Cfg.POLIERSTEIN_IN * b, Cfg.POLIERSTEIN_OUT * b]

## Polierfortschritt hinzufügen (in Ziegeln; ein Ziegel = 1.0); gibt true zurück, wenn mindestens ein Ziegel fertig wurde.
func add_polish(oid: int, amount: float) -> bool:
	var o: Dictionary = objects[oid]
	if o.type == "polierstein":
		if int(o.mud) <= 0 or int(o.pol) >= int(polish_caps(o)[1]):
			o.progress = 0.0
			return false
		o.progress = float(o.progress) + amount * refine_mult()
		var done := false
		while float(o.progress) >= 1.0 and int(o.mud) > 0 and int(o.pol) < int(polish_caps(o)[1]):
			o.progress = float(o.progress) - 1.0
			o.mud = int(o.mud) - 1
			o.pol = int(o.pol) + 1
			done = true
		if int(o.mud) <= 0 or int(o.pol) >= int(polish_caps(o)[1]):
			o.progress = 0.0
		return done
	# Ritzbank: Shabti schnitzen den vordersten Ziegel im Eingangsfach mit fester Qualität [V 62 %], Spieler per Minispiel (carve_brick)
	if o.type != "schreiberbank" or carve_piece(o) == 0 or (o.out as Array).size() >= Cfg.CARVE_OUT:
		return false
	o.progress = minf(1.0, float(o.progress) + amount * Cfg.SCHREIBER_RATE * refine_mult())
	return float(o.progress) >= 1.0 and carve_brick(oid, Cfg.CARVE_SHABTI_QUALITY)

## Ziegel, der auf der Ritzbank gerade geschnitzt wird (vorderster im Eingangsfach, 0 = keiner). Nachlegen und Herausnehmen geschehen hinten.
static func carve_piece(o: Dictionary) -> int:
	var inp: Array = o.get("inp", [])
	return 0 if inp.is_empty() else int(inp[0])

## Nimmt die Ritzbank diesen Ziegel ins Eingangsfach? Jede Ziegelart außer Ton und schon geschnitzten [V golden, poliert].
static func carve_accepts(o: Dictionary, mat: int) -> bool:
	return mat != 0 and mat != Cfg.MAT_CLAY and not Cfg.is_carved(mat) and (o.inp as Array).size() < Cfg.CARVE_IN

## Vordersten Ziegel im Eingangsfach mit Qualität q (0..1) fertig schnitzen und ins Ausgangsfach legen; false, wenn keiner da oder das Ausgangsfach voll ist.
func carve_brick(oid: int, q: float) -> bool:
	var o: Dictionary = objects.get(oid, {})
	if o.get("type", "") != "schreiberbank" or carve_piece(o) == 0 or (o.out as Array).size() >= Cfg.CARVE_OUT:
		return false
	var m := Cfg.carved_mat(int((o.inp as Array).pop_front()), q)
	(o.out as Array).append(m)
	add_carving(Cfg.carve_quality(m))
	o.progress = 0.0
	return true

func layer_complete(l: int) -> bool:
	return layer_counts[l] >= layout.layer_size(l)

func current_layer() -> int:
	for l in layout.layers:
		if not layer_complete(l):
			return l
	return layout.layers

func is_finished() -> bool:
	return placed_count >= layout.total

# --- Spielende: Schicht-Bonus, Schlussstein, Krönung --------------------------------
var layer_by := {}        # Schicht -> {Spielername: gesetzte Ziegel}
var machine_placed := 0   # von Tribok und Taubenschlag gesetzte Ziegel
var tribok_placed := 0    # davon vom Ziegeltribok (Belagerungstechnik, Prestige)
var tauben_placed := 0    # davon vom Taubenschlag (Taubenpost, Prestige)
var pending_throws := []  # Server: [maschine, zelle, material] → Flug-Anzeige und ev_placed
var shabti_placed := 0    # von Shabti gesetzte Pyramidenziegel
var crowned := {}         # leer bis zur Krönung: {name, by, date, time, cap, prestige}
var holes := {}           # ausgemeißelte Zellen -> true: wieder gefüllt bringen sie keine Münzen [V vR 0:43:32] (0.9.86)
var layers_paid := {}     # Schichten, deren Fertig-Bonus schon gezahlt ist (kein zweiter Bonus nach Meißeln) (0.9.86)
var pending_layers := []  # Server: frisch fertige Schichten [schicht, bonus] → Banner
var ms_paid := 0          # höchste Ziegelzahl, deren Meilenstein-Prämie gezahlt ist (Meißeln + Nachfüllen zahlt nicht doppelt)
var pending_ms := []      # Server: erreichte Meilensteine [N, prämie] → Meldung

## Lager abbauen [V v2 74:30]: nach der Krönung beamt das Mutterschiff alles hoch, was im Lager steht.
func packup_active() -> bool:
	return not crowned.is_empty() and not bool(crowned.get("packed", false))

## „N Dinge übrig“: Gebäude (ohne Monumente), Band- und Wellenfelder, lose Ziegel, Shabti
func packup_things() -> int:
	var n := belts.size() + shafts.size() + loose.size() + shabti.size()
	for oid in objects:
		if not is_monument(str(objects[oid].type)):
			n += 1
	return n

## Nächstes Ding fürs Mutterschiff: [art, id] oder [] (lose Ziegel und Bänder zuerst, Gebäude zuletzt)
func packup_next() -> Array:
	for lid in loose:
		return ["loose", lid]
	for k in belts:
		return ["belt", k]
	for k in shafts:
		return ["shaft", k]
	for sid in shabti:
		return ["shabti", sid]
	for oid in objects:
		if not is_monument(str(objects[oid].type)):
			return ["object", oid]
	return []

## Bis zu n freie, gestützte Zellen in Reichweite, nächste zuerst (unterste Schichten zuerst).
func throw_targets(from: Vector3, rng: float, n: int) -> Array:
	var out := []
	var start := current_layer()
	for l in range(start, layout.layers - 1):
		var found := []
		var s := layout.side(l)
		for z in s:
			for x in s:
				var id := layout.cell_id(l, x, z)
				if placed[id] != 0 or not can_place(id, true):
					continue
				var c := layout.cell_center(l, x, z)
				var dd := Vector2(c.x - from.x, c.z - from.z).length()
				if dd <= rng:
					found.append([dd, id])
		found.sort_custom(func(a, b): return a[0] < b[0])
		for f in found:
			if out.size() >= n:
				return out
			out.append(int(f[1]))
		if not out.is_empty():
			return out
	return out

## Maurermeißel [V]: schlägt einen Ziegel heraus (verloren). Nur, wenn nichts darauf liegt.
func can_chisel(id: int) -> bool:
	if id < 0 or id >= layout.total or placed[id] == 0:
		return false
	if id == capstone_id() and not crowned.is_empty():
		return false
	if deck_anchors.has(id):
		return false   # daran hängt ein Baugerüst
	var c := layout.decode(id)
	if c.x + 1 < layout.layers and layout.is_valid(c.x + 1, c.y - 1, c.z - 1) and placed[layout.cell_id(c.x + 1, c.y - 1, c.z - 1)] != 0:
		return false
	return true

func chisel(id: int) -> bool:
	if not can_chisel(id):
		return false
	placed[id] = 0
	placed_count -= 1
	layer_counts[layout.decode(id).x] -= 1
	holes[id] = true
	return true

## Bonus für eine fertige Schicht: Teamfaktor × Ziegelzahl × Ziegelwert [V/B, Cfg.TEAM_FACTOR_BY_PLAYERS].
## Spielerzahl im Moment des Abschlusses [A].
func layer_bonus(l: int) -> int:
	return int(round(Cfg.team_factor(players.size()) * layout.layer_size(l) * Cfg.layer_value(l, layout.layers)))

## Meilenstein-Prämie, wenn der n-te Ziegel liegt (0 = kein Meilenstein) [V vHK, vSE].
func milestone_bonus(n: int) -> int:
	var b := 0
	for m in Cfg.MILESTONES:
		if int(m[0]) == n:
			b = int(m[1])
	if n >= Cfg.MILESTONE_MID_FROM and n <= Cfg.MILESTONE_MID_TO and n % 500 == 0:
		b = Cfg.MILESTONE_MID_B
	if n >= Cfg.MILESTONE_HI_FROM and n < layout.total and n % 1000 == 0:
		var acc := 0
		var l := 0
		while acc + layout.layer_size(l) < n:   # Schicht, in der der n-te Ziegel liegt
			acc += layout.layer_size(l)
			l += 1
		b = Cfg.MILESTONE_HI_B * Cfg.layer_value(l, layout.layers)
	return int(round(Cfg.team_factor(players.size()) * b))

func capstone_id() -> int:
	return layout.cell_id(layout.layers - 1, 0, 0)

## Nur noch der Schlussstein fehlt – er wird nicht normal gesetzt, sondern beim Krönen.
func capstone_ready() -> bool:
	return crowned.is_empty() and placed[capstone_id()] == 0 and placed_count >= layout.total - 1

## Fleißigster Bauer einer Schicht: [Name, Anzahl] oder ["", 0]
func layer_top(l: int) -> Array:
	var best := ["", 0]
	var lb: Dictionary = layer_by.get(l, {})
	var names := lb.keys()
	names.sort()
	for n in names:
		if int(lb[n]) > int(best[1]):
			best = [str(n), int(lb[n])]
	return best

## Zähler je Spieler für die Prestige-Auszeichnungen (hand, trolley, gold, carved, clay_g, hired, bazaar)
func stat_add(pname: String, key: String, n: int) -> void:
	var p := ensure_player(pname)
	var st: Dictionary = p.get("st", {})
	st[key] = int(st.get(key, 0)) + n
	p.st = st

func stat(pname: String, key: String) -> int:
	return int(ensure_player(pname).get("st", {}).get(key, 0))

# --- Formen ------------------------------------------------------------------
## Trocknung durch Ventilatoren, Topfblasebälge und Brennöfen. Mehrere Quellen addieren sich
## „je weniger“ [V Brennofen]: die stärkste voll, jede weitere halb so stark wie die vorige.
func rack_fan_rate(rack_id: int) -> float:
	return fan_rate_at(objects[rack_id].pos)

## Trockenfaktor durch Ventilatoren, Blasebalg und Brennofen an einer Stelle (auch für die Bauvorschau).
func fan_rate_at(pos: Vector3) -> float:
	var rate := 1.0
	for s in dry_sources(pos):
		rate += float(s[1])
	return rate

## Trocknungsquellen an einer Stelle, stärkste zuerst: [[typ, wirksamer Bonus], …] (für Rate und Tooltip [V vG 2:04:01]).
func dry_sources(pos: Vector3) -> Array:
	var bonuses := []
	for oid in objects:
		var o: Dictionary = objects[oid]
		var to: Vector3 = pos - o.pos
		to.y = 0
		match str(o.type):
			"fan", "blasebalg":
				if _in_cone(o, pos):
					if o.type == "fan":
						bonuses.append(["fan", float(MachineSim.level_value_of("fan", o, "power"))])
					else:
						var rpm := PowerSim.rpm_of(self, oid)
						if rpm > 0.0:
							bonuses.append(["blasebalg", Cfg.BLASEBALG_BONUS_PER_RPM * rpm * float(MachineSim.level_value_of("blasebalg", o, "draft"))])
			"brennofen":
				if to.length() <= kiln_range(o):
					bonuses.append(["brennofen", float(MachineSim.level_value_of("brennofen", o, "heat"))])
	bonuses.sort_custom(func(a, b): return float(a[1]) > float(b[1]))
	for i in bonuses.size():
		bonuses[i][1] = float(bonuses[i][1]) * pow(0.5, i)
	return bonuses

## Sprunggrenze (0.9.96): ist der Weg zwischen zwei Positionsmeldungen eines Gasts zu weit für die Zeit dazwischen? Fallen ist frei.
static func pose_jump(from: Vector3, to: Vector3, dt: float) -> bool:
	var d := to - from
	return Vector2(d.x, d.z).length() + maxf(d.y, 0.0) > Cfg.POSE_MAX_SPEED * minf(dt, Cfg.POSE_MAX_DT) + Cfg.POSE_SLACK

## Fängt die Kiste die fertigen Ziegel dieses Formgestells? Fangweite [V 2,2 m] von der Kistenmitte bis zum Gestellrand [A].
static func crate_reaches(c: Dictionary, r: Dictionary) -> bool:
	if absf(c.pos.y - r.pos.y) > 1.0:
		return false
	var rect := build_rect("rack", r.pos, float(r.get("rot", 0.0)))
	var p := Vector2(c.pos.x, c.pos.z)
	return p.distance_to(p.clamp(rect.position, rect.end)) <= float(MachineSim.level_value_of("crate", c, "radius"))

## Wer ein Formgestell leert und wer es befüllt (Typen, je einmal) – fürs Tooltip [V vG 2:04:01].
## Reichweiten wie in tick_racks und PowerSim.dredger_targets.
func rack_links(rack_id: int) -> Dictionary:
	var r: Dictionary = objects[rack_id]
	var out := {"collect": [], "feed": []}
	for oid in objects:
		var o: Dictionary = objects[oid]
		var flat := Vector2(o.pos.x - r.pos.x, o.pos.z - r.pos.z).length()
		var key := ""
		match str(o.type):
			"crate":
				if crate_reaches(o, r):
					key = "collect"
			"hopper":
				if (r.pos as Vector3).distance_to(o.pos) <= MachineSim.hopper_reach(o):
					key = "feed"
			"tonkatapult":
				if (r.pos as Vector3).distance_to(o.pos) <= Cfg.TONKATAPULT_RANGE:
					key = "feed"
			"schlammrad", "tonschoepfer":
				if flat <= PowerSim.dredger_reach(o):
					key = "feed"
		if key != "" and not (out[key] as Array).has(o.type):
			(out[key] as Array).append(o.type)
	return out

## Wärmeradius eines Brennofens in m (Grundwert × Upgrade „Wärmekreis“).
static func kiln_range(o: Dictionary) -> float:
	return Cfg.BRENNOFEN_RANGE * float(MachineSim.level_value_of("brennofen", o, "radius"))

## Formgestelle in Reichweite eines Brennofens (Anzeige im Tooltip, Original zählt dort die Formen).
func kiln_racks(kiln_id: int) -> int:
	var n := 0
	for oid in objects:
		var o: Dictionary = objects[oid]
		if o.type == "rack":
			var to: Vector3 = o.pos - objects[kiln_id].pos
			to.y = 0
			if to.length() <= kiln_range(objects[kiln_id]):
				n += 1
	return n

## Liegt pos im Luftkegel eines Ventilators oder Topfblasebalgs?
func _in_cone(o: Dictionary, pos: Vector3) -> bool:
	var to: Vector3 = pos - o.pos
	to.y = 0
	if to.length() > (float(MachineSim.level_value_of("blasebalg", o, "cone")) if o.type == "blasebalg" else float(MachineSim.level_value_of("fan", o, "range"))):
		return false
	return to.length() < 0.5 or Vector3(sin(o.rot), 0, cos(o.rot)).dot(to.normalized()) > Cfg.FAN_CONE_DOT

## Luftzug des stärksten angetriebenen Topfblasebalgs, der auf diese Stelle bläst (0 = keiner).
## [V vT 0:28:33 „Hitze auf 100 % · 1 Schmelztiegel“; Luftzug wirkt auch auf die Tiegelhitze V vT 0:29:01]
func bellows_draft(pos: Vector3) -> float:
	var best := 0.0
	for oid in objects:
		var o: Dictionary = objects[oid]
		if o.type == "blasebalg" and _in_cone(o, pos) and PowerSim.rpm_of(self, oid) > 0.0:
			best = maxf(best, float(MachineSim.level_value_of("blasebalg", o, "draft")))
	return best

func rack_rate(rack_id: int) -> float:
	var r: Dictionary = objects[rack_id]
	var rate := rack_fan_rate(rack_id) * dry_mult()
	# Sonnenobelisk [V]: Formen im Umkreis von 7 m trocknen 60 % schneller
	for oid in objects:
		var so: Dictionary = objects[oid]
		if so.type == "sonnenobelisk" and Vector2(so.pos.x - r.pos.x, so.pos.z - r.pos.z).length() <= Cfg.SONNENOBELISK_RANGE:
			rate *= Cfg.SONNENOBELISK_MULT
			break
	if float(r.get("blow_until", 0.0)) > play_time:
		rate *= float(r.get("blow_mult", 1.0))
	# Horn des Pharaos [V]: ganzes Team; Bastet [V]: Formen in der Nähe der schnurrenden Katze
	if horn_until > play_time:
		rate *= Cfg.HORN_DRY_MULT
	for oid in objects:
		var bo: Dictionary = objects[oid]
		if bo.type == "bastet" and float(bo.get("purr_until", 0.0)) > play_time \
				and Vector2(bo.pos.x - r.pos.x, bo.pos.z - r.pos.z).length() <= Cfg.BASTET_RANGE:
			rate *= Cfg.BASTET_MULT
			break
	return rate

## Gießt Lehm in die erste nicht volle Form. Gibt die verbrauchte Menge zurück.
func pour_into_rack(rack_id: int, grams: int) -> int:
	var used := 0
	for m in objects[rack_id].molds:
		if grams - used <= 0:
			break
		if int(m.state) != MOLD_EMPTY:
			continue
		var amount: int = mini(grams - used, Cfg.MOLD_CLAY_G - int(m.clay))
		m.clay = int(m.clay) + amount
		used += amount
		if int(m.clay) >= Cfg.MOLD_CLAY_G:
			m.state = MOLD_DRYING
			m.t_left = Cfg.DRY_TIME
	return used

## Fertigen Ziegel aus einer Form nehmen: leert sie und gibt das Material zurück (golden oder Lehm).
static func take_mold(m: Dictionary) -> int:
	var mat := Cfg.MAT_GOLD if bool(m.get("gold", false)) else Cfg.MAT_PLAIN
	m.state = MOLD_EMPTY
	m.clay = 0
	m.t_left = 0.0
	m.erase("gold")
	return mat

## Hieroglyphen-Galerie: Qualität jedes geschnitzten Ziegels merken [V „average quality 93“].
func add_carving(q: float) -> void:
	carve_q += q
	carve_n += 1

func carve_avg() -> float:
	return carve_q / float(carve_n) if carve_n > 0 else Cfg.CARVE_HAND_QUALITY

func rack_ready_count(rack_id: int) -> int:
	var n := 0
	for m in objects[rack_id].molds:
		if int(m.state) == MOLD_READY:
			n += 1
	return n

func rack_has_drying(rack_id: int) -> bool:
	for m in objects[rack_id].molds:
		if int(m.state) == MOLD_DRYING:
			return true
	return false

## Gibt die IDs der Objekte zurück, deren Zustand sich geändert hat.
func tick(dt: float) -> Array:
	play_time += dt
	var changed := []
	for oid in objects:
		var o: Dictionary = objects[oid]
		if o.type == "rack":
			var rate := -1.0
			for m in o.molds:
				if int(m.state) != MOLD_DRYING:
					continue
				if rate < 0.0:
					rate = rack_rate(oid)
				m.t_left = float(m.t_left) - dt * rate
				if float(m.t_left) <= 0.0:
					m.t_left = 0.0
					m.state = MOLD_READY
					if golden_chance > 0.0 and rng.randf() < golden_chance:
						m["gold"] = true          # [V „Eine Kiste hat einen GOLDENEN Ziegel gefangen!“]
						golden_caught.append(oid)
					if not changed.has(oid):
						changed.append(oid)
			# „fertige Formen daneben werfen ihre rein“ [V]
			if rack_ready_count(oid) > 0:
				for cid in objects:
					var c: Dictionary = objects[cid]
					if c.type != "crate" or not crate_reaches(c, o):
						continue
					for m in o.molds:
						if int(m.state) == MOLD_READY and (c.bricks as Array).size() < BeltSim.cap_of("crate", c):
							(c.bricks as Array).append(take_mold(m))
							for x in [oid, cid]:
								if not changed.has(x):
									changed.append(x)
		elif o.type == "tonkatapult" and int(o.clay) > 0:
			# Klatscht Ton auf einen Schwung leerer Formen auf einmal – oder in ein Sieb [V]
			o.wt = float(o.get("wt", 0.0)) + dt
			if float(o.wt) >= Cfg.TONKATAPULT_INTERVAL:
				o.wt = 0.0
				var hit := false
				for rid in objects:
					var r: Dictionary = objects[rid]
					if int(o.clay) <= 0 or r.type != "rack" or (r.pos as Vector3).distance_to(o.pos) > Cfg.TONKATAPULT_RANGE:
						continue
					var used := pour_into_rack(rid, int(o.clay))
					if used > 0:
						o.clay = int(o.clay) - used
						hit = true
						changed.append(rid)
				if not hit:
					for sid in objects:
						var sv: Dictionary = objects[sid]
						if sv.type in GoldSim.SIEVES and (sv.pos as Vector3).distance_to(o.pos) <= Cfg.TONKATAPULT_RANGE:
							var used2 := GoldSim.pour(sv, int(o.clay))
							if used2 > 0:
								o.clay = int(o.clay) - used2
								hit = true
								changed.append(sid)
								break
				if hit:
					o.fired = play_time
					changed.append(oid)
		elif o.type in ["ziegeltribok", "taubenschlag"] and not (o.bricks as Array).is_empty():
			# Tribok: Salven auf die Pyramide; Taubenschlag: einzelne Ziegel [V]
			var tribok: bool = o.type == "ziegeltribok"
			o.wt = float(o.get("wt", 0.0)) + dt
			if float(o.wt) >= (MachineSim.tribok_interval(self, oid) if tribok else MachineSim.tauben_interval(o)):
				o.wt = 0.0
				var n := mini((o.bricks as Array).size(), MachineSim.tribok_salvo(o) if tribok else 1)
				var cells := throw_targets(o.pos, MachineSim.tribok_range(o) if tribok else MachineSim.tauben_range(o), n)
				for cell in cells:
					var mat: int = (o.bricks as Array).pop_back()
					apply_place(cell, mat)
					machine_placed += 1
					if tribok:
						tribok_placed += 1
					else:
						tauben_placed += 1
					pending_throws.append([oid, cell, mat])
				if not cells.is_empty():
					o.fired = play_time
					changed.append(oid)
		elif o.type == "hopper" and int(o.clay) > 0:
			var budget := int(MachineSim.hopper_rate(o) * dt + 0.5)
			var reach := MachineSim.hopper_reach(o)
			for rid in objects:
				if budget <= 0 or int(o.clay) <= 0:
					break
				var r: Dictionary = objects[rid]
				if r.type != "rack" or (r.pos as Vector3).distance_to(o.pos) > reach:
					continue
				var used := pour_into_rack(rid, mini(budget, int(o.clay)))
				if used > 0:
					o.clay = int(o.clay) - used
					budget -= used
					for x in [rid, oid]:
						if not changed.has(x):
							changed.append(x)
	return changed

# --- Serialisierung ----------------------------------------------------------
static func _v3(v: Vector3) -> Array:
	return [snappedf(v.x, 0.001), snappedf(v.y, 0.001), snappedf(v.z, 0.001)]

static func _to_v3(a) -> Vector3:
	if a is Vector3:
		return a
	return Vector3(float(a[0]), float(a[1]), float(a[2]))

func to_dict() -> Dictionary:
	var objs := {}
	for oid in objects:
		var o: Dictionary = objects[oid].duplicate(true)
		o.pos = _v3(o.pos)
		objs[str(oid)] = o
	# Getragene Gebäude stehen im Spielstand an ihrem alten Platz; held_by braucht nur ein beitretender Gast
	var held_by := {}
	for oid in held:
		var o: Dictionary = (held[oid].o as Dictionary).duplicate(true)
		o.pos = _v3(o.pos)
		objs[str(oid)] = o
		held_by[str(oid)] = str(held[oid].by)
	var pls := {}
	for pn in players:
		var p: Dictionary = players[pn].duplicate(true)
		p.pos = _v3(p.pos)
		pls[pn] = p
	var ls := {}
	for lid in loose:
		var b: Dictionary = loose[lid]
		ls[str(lid)] = {"mat": b.mat, "pos": _v3(b.pos), "rot": _v3(b.rot)}
	return {
		"save_version": Cfg.SAVE_VERSION,
		"game_version": Cfg.GAME_VERSION,
		"world_name": world_name,
		"layers": layout.layers,
		"placed": Marshalls.raw_to_base64(placed.compress(FileAccess.COMPRESSION_DEFLATE)),
		"placed_size": placed.size(),
		"coins": coins,
		"play_time": play_time,
		"next_id": next_id,
		"objects": objs,
		"held_by": held_by,
		"players": pls,
		"ids": ids.duplicate(),
		"loose": ls,
		"plans_bought": plans_bought.duplicate(),
		"team": team.duplicate(),
		"trader": trader.duplicate(true),
		"gloves": gloves,
		"linen": linen,
		"leather": leather,
		"shoes": shoes,
		"pantry": pantry.duplicate(),
		"boons": boons.duplicate(),
		"blueprints": blueprints.duplicate(),
		"blessings": blessings,
		"shabti": _shabti_out(),
		"offers": offers.duplicate(true),
		"wage_t": wage_t,
		"offer_t": offer_t,
		"shabti_bought": shabti_bought,
		"gong_n": gong_n,
		"horn_until": horn_until,
		"recipes": recipes.duplicate(),
		"carve_q": carve_q,
		"carve_n": carve_n,
		"layer_by": _layer_by_out(),
		"shabti_placed": shabti_placed,
		"machine_placed": machine_placed,
		"tribok_placed": tribok_placed,
		"tauben_placed": tauben_placed,
		"crowned": crowned.duplicate(true),
		"holes": holes.keys(),
		"layers_paid": layers_paid.keys(),
		"ms_paid": ms_paid,
		"belts": _belts_out(),
		"shafts": _shafts_out(),
	}

func _layer_by_out() -> Dictionary:
	var out := {}
	for l in layer_by:
		out[str(l)] = (layer_by[l] as Dictionary).duplicate()
	return out

func _shafts_out() -> Dictionary:
	var out := {}
	for k in shafts:
		out[str(k)] = shafts[k].duplicate(true)
	return out

func _belts_out() -> Dictionary:
	var out := {}
	for k in belts:
		var t: Dictionary = belts[k].duplicate(true)
		t.items = belt_items.get(k, []).duplicate(true)
		out[str(k)] = t
	return out

func _shabti_out() -> Dictionary:
	var out := {}
	for sid in shabti:
		var sh: Dictionary = shabti[sid].duplicate(true)
		sh.pos = _v3(sh.pos)
		sh.target = _v3(sh.get("target", Vector3.ZERO))
		out[str(sid)] = sh
	return out

static func _ints(a) -> Array:
	var out := []
	for x in a:
		out.append(int(x))
	return out

## Spielstand für Gäste: ohne Spieler-Kennungen (sonst könnte jemand eine fremde Kennung abschreiben).
func to_client_dict() -> Dictionary:
	var d := to_dict()
	d.erase("ids")
	return d

static func from_dict(d: Dictionary) -> WorldState:
	var ws := WorldState.new(int(d.get("layers", Cfg.LAYERS_CLASSIC)))
	ws.world_name = str(d.get("world_name", "Welt"))
	var raw := Marshalls.base64_to_raw(str(d.placed)).decompress(int(d.placed_size), FileAccess.COMPRESSION_DEFLATE)
	if raw.size() == ws.layout.total:
		ws.placed = raw
	ws.placed_count = 0
	ws.layer_counts.fill(0)
	for i in ws.placed.size():
		if ws.placed[i] != 0:
			ws.placed_count += 1
			ws.layer_counts[ws.layout.decode(i).x] += 1
	ws.coins = int(d.get("coins", 0))
	ws.play_time = float(d.get("play_time", 0.0))
	ws.next_id = int(d.get("next_id", 1))
	for k in d.get("objects", {}):
		var o: Dictionary = d.objects[k].duplicate(true)
		o.pos = _to_v3(o.pos)
		if o.has("qsum"):
			o.qsum = float(o.qsum)
		elif o.has("filled"):
			o.qsum = float(o.filled)   # alte Spielstände: alles Lehmziegel
		for key in ["clay", "filled"]:
			if o.has(key):
				o[key] = int(o[key])
		if o.has("bricks"):
			o.bricks = _ints(o.bricks)
		if o.has("pusher"):
			o.pusher = ""
		if str(o.get("mode", "")) == "sammeln":
			o.mode = "schleppen"
		for key in ["inp", "out"]:
			if o.has(key):
				o[key] = _ints(o[key])
		if MachineSim.UPGRADES.has(str(o.type)):
			# ältere Spielstände: Maschinen ohne Upgrades (oder ohne neue Werte) starten auf LEVEL 1
			var up: Dictionary = MachineSim.default_up(str(o.type))
			for uk in o.get("up", {}):
				if up.has(uk):
					up[uk] = clampi(int(o.up[uk]), 0, MachineSim.upgrade_levels(str(o.type), uk).size() - 1)
			o["up"] = up
		for key in ["chips", "ton", "charge", "pan", "gold"]:
			if o.has(key):
				o[key] = int(o[key])
		for key in ["liq", "heat", "acc", "fever"]:
			if o.has(key):
				o[key] = float(o[key])
		if o.has("user"):
			o.user = ""
		if str(o.type) == "schreiberbank":
			o.progress = float(o.get("progress", 0.0))
		if o.has("mud"):
			o.mud = int(o.mud)
			o.pol = int(o.pol)
			o.progress = float(o.progress)
		if o.has("molds"):
			for m in o.molds:
				m.clay = int(m.clay)
				m.state = int(m.state)
				m.t_left = float(m.t_left)
		ws.objects[int(k)] = o
	for k in d.get("ids", {}):
		ws.ids[str(k)] = str(d.ids[k])
	for pn in d.get("players", {}):
		var p: Dictionary = d.players[pn].duplicate(true)
		p.pos = _to_v3(p.pos)
		for key in ["bowl", "strength", "speed", "str_xp", "spd_xp", "tut", "placed", "gold"]:
			p[key] = int(p.get(key, 0))
		p.stack = _ints(p.get("stack", []))
		p.carried = _ints(p.get("carried", []))
		var ups := {}
		for u in p.get("upgrades", {}):
			ups[u] = int(p.upgrades[u])
		p.upgrades = ups
		var st := {}
		for k in p.get("st", {}):
			st[str(k)] = int(p.st[k])
		p.st = st
		var lk: Dictionary = p.get("look", {})
		p.look = {"g": int(lk.get("g", 0)), "s": int(lk.get("s", 0))}
		ws.players[pn] = p
	for k in d.get("loose", {}):
		var b: Dictionary = d.loose[k]
		ws.loose[int(k)] = {"mat": int(b.mat), "pos": _to_v3(b.pos), "rot": _to_v3(b.rot)}
	for k in d.get("plans_bought", {}):
		ws.plans_bought[k] = int(d.plans_bought[k])
	for k in d.get("team", {}):
		ws.team[k] = int(d.team[k])
	ws.gloves = bool(d.get("gloves", false))
	ws.linen = bool(d.get("linen", false))
	ws.leather = bool(d.get("leather", false))
	ws.shoes = bool(d.get("shoes", false))
	for k in d.get("pantry", {}):
		ws.pantry[str(k)] = true
	for k in d.get("boons", {}):
		ws.boons[str(k)] = float(d.boons[k])
	for k in d.get("blueprints", {}):
		ws.blueprints[str(k)] = true
	var tr = d.get("trader", {})
	if tr is Dictionary and tr.has("here"):
		ws.trader = trader_from(tr)
	var bl = d.get("blessings", {})
	if bl is Dictionary:
		for b in bl:
			ws.blessings[str(b)] = float(bl[b])
		bl = []
	for b in bl:
		ws.blessings[str(b)] = 1.0   # alte Spielstände (Liste)
	for k in d.get("shabti", {}):
		var sh: Dictionary = d.shabti[k].duplicate(true)
		sh.pos = _to_v3(sh.pos)
		sh.target = _to_v3(sh.get("target", [0, 0, 0]))
		for key in ["tier", "str", "spd", "sta", "skl", "job", "clay", "price", "xp", "wxp", "tgt", "no", "paid"]:
			sh[key] = int(sh.get(key, 0))
		sh.load = _ints(sh.get("load", []))
		sh.carried_by = ""   # nach dem Laden trägt niemand mehr Shabti
		ws.shabti[int(k)] = sh
	ws.offers = d.get("offers", []).duplicate(true)
	for o in ws.offers:
		for key in ["tier", "str", "spd", "sta", "skl", "price"]:
			if o.has(key):
				o[key] = int(o[key])
	ws.wage_t = float(d.get("wage_t", 0.0))
	ws.offer_t = float(d.get("offer_t", 0.0))
	ws.shabti_bought = int(d.get("shabti_bought", ws.shabti.size()))   # alte Stände: so viele, wie da sind
	ws.gong_n = int(d.get("gong_n", 0))
	ShabtiSim.reprice(ws)   # alte Spielstände hatten Preise nach Werten
	ws.horn_until = float(d.get("horn_until", 0.0))
	ws.recipes = (d.get("recipes", _start_recipes()) as Array).duplicate()
	ws.carve_q = float(d.get("carve_q", 0.0))
	ws.carve_n = int(d.get("carve_n", 0))
	for l in d.get("layer_by", {}):
		var lb := {}
		for n in d.layer_by[l]:
			lb[str(n)] = int(d.layer_by[l][n])
		ws.layer_by[int(l)] = lb
	ws.shabti_placed = int(d.get("shabti_placed", 0))
	ws.machine_placed = int(d.get("machine_placed", 0))
	ws.tribok_placed = int(d.get("tribok_placed", 0))
	ws.tauben_placed = int(d.get("tauben_placed", 0))
	ws.crowned = Prestige.crowned_from(d.get("crowned", {}))
	for h in d.get("holes", []):
		ws.holes[int(h)] = true
	if d.has("layers_paid"):
		for l in d.layers_paid:
			ws.layers_paid[int(l)] = true
	else:   # Spielstände vor 0.9.86: jede fertige Schicht hat ihren Bonus schon bekommen
		for l in ws.layout.layers:
			if ws.layer_complete(l):
				ws.layers_paid[l] = true
	ws.ms_paid = int(d.get("ms_paid", ws.placed_count))   # ältere Stände: keine Prämien rückwirkend
	# Bis 0.8.6 ließ sich die Spitze frei setzen: ohne Krönung wieder herausnehmen, damit man krönen kann
	var cap := ws.capstone_id()
	if ws.crowned.is_empty() and int(ws.placed[cap]) != 0:
		ws.placed[cap] = 0
		ws.placed_count -= 1
		ws.layer_counts[ws.layout.layers - 1] -= 1
	for pn in ws.players:
		ws.players[pn].carried = []
	for k in d.get("belts", {}):
		var t: Dictionary = d.belts[k].duplicate(true)
		var items := []
		for it in t.get("items", []):
			items.append([float(it[0]), int(it[1])])
		t.erase("items")
		t.d = int(t.d)
		t.rr = int(t.get("rr", 0))
		if t.has("rule"):
			var r := {}
			for m in t.rule:
				r[str(m)] = int(t.rule[m])
			t.rule = r
		ws.belts[int(k)] = t
		if t.t != "rollsteig":
			ws.belt_items[int(k)] = items
	for k in d.get("shafts", {}):
		var t: Dictionary = d.shafts[k].duplicate(true)
		t.d = int(t.d)
		if t.has("st"):
			t.st = int(t.st)
		if t.has("r"):
			t.r = float(t.r)
		ws.shafts[int(k)] = t
	ws.rebuild_caches()
	# 0.9.36: der früher geschenkte Kai zählt als gebaut, sonst ginge ein zweiter
	if ws.kai_id() >= 0 and int(ws.plans_bought.get("nilkai", 0)) == 0:
		ws.plans_bought["nilkai"] = 1
	PowerSim.solve(ws)
	return ws

## Prüfsumme für Synchronisations-Tests.
func state_hash() -> int:
	var bk := blessings.keys()
	bk.sort()
	return hash([hash(placed), coins, placed_count, objects.size(), loose.size(), team, bk, shabti.size(), belts.size(), BeltSim.item_count(self), shafts.size()])

static func _start_recipes() -> Array:
	var out := []
	for rid in Cfg.HERD_RECIPES:
		if Cfg.HERD_RECIPES[rid].get("known", false):
			out.append(rid)
	return out

## Sänfte, in der dieser Spieler sitzt, sonst -1
func litter_of(pname: String) -> int:
	for oid in objects:
		if objects[oid].type == "saenfte" and str(objects[oid].get("rider", "")) == pname:
			return oid
	return -1
