class_name Prestige
## Prestige-Wertung der fertigen Pyramide (Tafel „DIE PYRAMIDE VON …“) [V v2 73:30–74:20].
## Posten, Auszeichnungen, Multiplikatoren und Endsumme wie im Original:
##   Summe aller Posten × Handarbeit × Flotte Dynastie = Prestige (Video: 2.386.956 × 1,15 × 1,25 = 3.431.249).
## Werte mit [V] stehen so im Video, [A] sind Schätzungen, wo das Video nur das Ergebnis zeigt.

const MASONRY := {Cfg.MAT_PLAIN: 10, Cfg.MAT_POLISHED: 20, Cfg.MAT_GLAZED: 50, Cfg.MAT_CARVED: 20, Cfg.MAT_GOLD: 10}   # [A ≈ Video ±3 %]
const GOLD_EACH := 300            # [V] 1.616 goldene Ziegel → +484.800
const RING_EACH := 48             # [A ≈ Video] je Ziegel eines lückenlos veredelten Außenrings
## Hieroglyphen-Galerie [V „2,010 carvings · average quality 93“]: je Schnitzerei 3 × Durchschnittsqualität (ws.carve_avg).
const GILDED_CAP := 7500          # [V] goldener Schlussstein
## Zierband (Original „Frieze Master“): „30 frieze bricks in a row on layer 6“ +7.500 [V v2 1:14:04].
## Friesziegel = geschnitzter Ziegel [B: orange Glyphenziegel bilden Bänder, v2 1:03:59]. Die Reihe läuft am
## Außenring einer Schicht und darf um Ecken biegen [B: leuchtendes L-förmiges Band auf der Pyramide].
## Fester Wert und Mindestlänge sind [A] (im Video nur ein Fall mit 30 Ziegeln).
const FRIEZE_BONUS := 250         # [V] je Ziegel der Reihe: „+250 pro Ziegel“, 336 Ziegel → +84.000 [vR 0:48:14]; 30 Ziegel → 7.500 [v2 1:14:04]
const FRIEZE_MIN := 20            # [A]
## Ganze Ringe [V vR 0:48:14/0:48:54, Architektentisch bei 12.038 Ziegeln]: Posten nennen „Lage 1 · 336 Ziegel rundherum“.
## Bedeutung [A]: der ganze Außenring einer Schicht besteht aus einem Material; es zählt nur die tiefste solche Schicht
## (der Posten nennt eine Lage). Kommt zusätzlich zu Zierband und Gold in den Mauern (Video zeigt beide nebeneinander).
const CARVED_RING_EACH := 180     # [V] Gravierter Fries: +60.480 = 336 × 180
const GOLD_RING_EACH := 160       # [A] Goldener Ring: Video +54.260 bei 336 Ziegeln (≈ 161,5 je Ziegel, nicht ganzzahlig herleitbar)
const HANDMADE_SHARE := 0.9       # [V] „90 % von Hand gesetzt“
const HANDMADE_MULT := 1.15       # [V]
## Weitere Multiplikatoren [V vR 0:49:00, Tafel „Handgemacht ×1.15 braucht 90 %, Shabti haben alles gemacht ×1.05 braucht 70 %,
## Belagerungstechnik ×1.1 braucht 25 %, Taubenpost ×1.05 braucht 15 %“]; sie werden multipliziert [B vR 0:48:07–0:49:11].
const SHABTI_SHARE := 0.7
const SHABTI_MULT := 1.05
const SIEGE_SHARE := 0.25
const SIEGE_MULT := 1.1
const POST_SHARE := 0.15
const POST_MULT := 1.05
## Zeitfaktor nach Bauzeit (ws.play_time) und Spielerzahl (0.9.120), Staffel in Sekunden je Spielerzahl:
## [Grenze ×1,5, Grenze ×1,25, Grenze ×1,0]; darüber ×0,9.
## [V Leitfaden F4llen 0.44.0, Drittquelle/Spielerangabe] 1 Sp. 8:00/16:00/30:00, 2 Sp. 5:39/11:19/21:13,
## 3 Sp. 4:37/9:14/17:19, 4 Sp. 4:00/8:00/15:00; langsamer ×0,9.
## [V Stream s12 ≈ 8504 s] 2 Spieler, 10 h 28 min → ×1,25 (passt). [V älteres Video] 9 h 11 min → ×1,25.
## [A] Stufen statt Übergang; genau auf der Grenze zählt die bessere Stufe; 5+ Spieler wie 4; 0 Spieler wie 1.
const TIME_TIERS := {
	1: [8 * 3600, 16 * 3600, 30 * 3600],
	2: [5 * 3600 + 39 * 60, 11 * 3600 + 19 * 60, 21 * 3600 + 13 * 60],
	3: [4 * 3600 + 37 * 60, 9 * 3600 + 14 * 60, 17 * 3600 + 19 * 60],
	4: [4 * 3600, 8 * 3600, 15 * 3600],
}
const TIME_MULTS := [1.5, 1.25, 1.0]   # [V]
const SLOW_MULT := 0.9                 # [V] langsamer als die dritte Grenze

## Auszeichnungen für einzelne Spieler [V Name + Wert, Beschreibung teils A]: [Schlüssel, Name, Wert, Statistik, Text]
const AWARDS := [
	["architekt", "Chefarchitekt", 2500, "hand", "%s Ziegel von Hand gesetzt. Der Rücken tut weh."],
	["midas", "Midas", 2500, "gold", "%s goldene Ziegel gesetzt. Alles, was er anfasst …"],
	["schreiber", "Der Schreiber", 2000, "carved", "%s geschnitzte Ziegel verbaut."],
	["schlamm", "Schlammschleuderer", 1500, "clay_kg", "%s kg Lehm geschöpft."],
	["manager", "Mittleres Management", 1500, "hired", "%s Shabti angeheuert. Alles delegiert."],
	["basar", "Stammkunde", 1000, "bazaar", "%s Münzen in der Werkbude ausgegeben."],
	["karren", "Karrenkapitän", 1000, "trolley", "%s Ziegel direkt aus dem Karren gesetzt."],
]

## Rang nach Prestige [S und Titel V, übrige Stufen A]
const RANKS := [
	[3000000, "S", "Buchstäblich aus dem All sichtbar"],
	[1500000, "A", "Ein Weltwunder"],
	[600000, "B", "Der Stolz des Pharaos"],
	[200000, "C", "Ein solides Grabmal"],
	[0, "D", "Ein Haufen Ziegel"],
]

## Berechnet die Tafel. Ergebnis: {items: [{key, name, who, value, mult, desc}], sum, prestige, rank, title, stats}
static func compute(ws: WorldState) -> Dictionary:
	var count := {}
	for m in [Cfg.MAT_PLAIN, Cfg.MAT_POLISHED, Cfg.MAT_GLAZED, Cfg.MAT_GOLD, Cfg.MAT_CARVED]:
		count[m] = 0
	for id in ws.layout.total:
		var m := Cfg.kind(int(ws.placed[id]))
		if m != 0:
			count[m] = int(count.get(m, 0)) + 1
	var items := []
	var masonry := 0
	for m in count:
		masonry += int(count[m]) * int(MASONRY.get(m, 10))
	items.append(_item("mauerwerk", "Mauerwerk", "", masonry, 1.0, "%s Blöcke · %s poliert · %s glasiert" % [
		fmt(ws.placed_count), fmt(int(count[Cfg.MAT_POLISHED])), fmt(int(count[Cfg.MAT_GLAZED]))]))
	if int(count[Cfg.MAT_GOLD]) > 0:
		items.append(_item("gold", "Gold in den Mauern", "", int(count[Cfg.MAT_GOLD]) * GOLD_EACH, 1.0,
			"%s goldene Ziegel, die in der Sonne glänzen" % fmt(int(count[Cfg.MAT_GOLD]))))
	var rings := dressed_rings(ws)
	if rings[0] > 0:
		items.append(_item("ringe", "Verkleidete Ringe ×%d" % rings[0], "", int(rings[1]) * RING_EACH, 1.0,
			"Schichten, deren Außenring ganz aus veredelten Ziegeln besteht"))
	if int(ws.placed[ws.capstone_id()]) == Cfg.MAT_GOLD:
		items.append(_item("spitze", "Goldene Spitze", "", GILDED_CAP, 1.0, "Ein goldener Schlussstein, wie es die Tradition verlangt"))
	if int(count[Cfg.MAT_CARVED]) > 0:
		var avg := int(round(ws.carve_avg() * 100.0))
		items.append(_item("galerie", "Hieroglyphen-Galerie", "", int(count[Cfg.MAT_CARVED]) * 3 * avg, 1.0,
			"%s Schnitzereien in den Mauern · Qualität im Schnitt %d" % [fmt(int(count[Cfg.MAT_CARVED])), avg]))
	var fr := frieze(ws)
	if int(fr.len) >= FRIEZE_MIN:
		items.append(_item("zierband", "Zierband", "", int(fr.len) * FRIEZE_BONUS, 1.0,
			"%d geschnitzte Ziegel am Stück rund um Schicht %d" % [int(fr.len), int(fr.layer) + 1]))
	var cr := full_ring(ws, Cfg.MAT_CARVED)
	if cr >= 0:
		var n := ring_ids(ws.layout, cr).size()
		items.append(_item("fries", "Gravierter Fries", "", n * CARVED_RING_EACH, 1.0,
			"Schicht %d · alle %s Randziegel mit Schnitzwerk" % [cr + 1, fmt(n)]))
	var gr := full_ring(ws, Cfg.MAT_GOLD)
	if gr >= 0:
		var n := ring_ids(ws.layout, gr).size()
		items.append(_item("goldring", "Goldener Ring", "", n * GOLD_RING_EACH, 1.0,
			"Schicht %d · %s Goldziegel um die ganze Kante" % [gr + 1, fmt(n)]))
	for a in AWARDS:
		var best := _best(ws, str(a[3]))
		if best[0] != "":
			items.append(_item(str(a[0]), str(a[1]), str(best[0]), int(a[2]), 1.0, str(a[4]) % fmt(int(best[1]))))
	var sum := 0
	for it in items:
		sum += int(it.value)
	var hand := 0
	for pn in ws.players:
		hand += ws.stat(pn, "hand") + ws.stat(pn, "trolley")
	var built := hand + ws.shabti_placed + ws.machine_placed
	var mult := 1.0
	if built > 0 and float(hand) / built >= HANDMADE_SHARE:
		mult *= HANDMADE_MULT
		items.append(_item("handarbeit", "Handarbeit", "", 0, HANDMADE_MULT, "%d %% von Hand gesetzt. Kunsthandwerk." % int(floor(100.0 * hand / built))))
	if built > 0 and float(ws.shabti_placed) / built >= SHABTI_SHARE:
		mult *= SHABTI_MULT
		items.append(_item("shabtiwerk", "Gesindewerk", "", 0, SHABTI_MULT, "%d %% von Shabti gesetzt." % int(floor(100.0 * ws.shabti_placed / built))))
	if built > 0 and float(ws.tribok_placed) / built >= SIEGE_SHARE:
		mult *= SIEGE_MULT
		items.append(_item("belagerung", "Schleuderkunst", "", 0, SIEGE_MULT, "%d %% von Ziegelbliden geschleudert." % int(floor(100.0 * ws.tribok_placed / built))))
	if built > 0 and float(ws.tauben_placed) / built >= POST_SHARE:
		mult *= POST_MULT
		items.append(_item("taubenpost", "Federpost", "", 0, POST_MULT, "%d %% von Brieftauben geliefert." % int(floor(100.0 * ws.tauben_placed / built))))
	var tm := time_mult(ws.play_time, ws.players.size())
	mult *= tm
	if tm > 1.0:
		items.append(_item("flott", "Flotte Dynastie", "", 0, tm, "Gebaut in %s" % duration(ws.play_time)))
	elif tm < 1.0:
		items.append(_item("gemaechlich", "Gemächliche Dynastie", "", 0, tm, "Gebaut in %s" % duration(ws.play_time)))
	var prestige := int(round(sum * mult))
	var rank: Array = RANKS[RANKS.size() - 1]
	for r in RANKS:
		if prestige >= int(r[0]):
			rank = r
			break
	var crew := ws.players.keys()
	crew.sort()
	return {"items": items, "sum": sum, "prestige": prestige, "rank": rank[1], "title": rank[2],
		"stats": {"time": ws.play_time, "bricks": ws.placed_count, "golden": int(count[Cfg.MAT_GOLD]),
			"carved": int(count[Cfg.MAT_CARVED]), "shabti": ws.shabti_placed}, "crew": crew}

## Zeitfaktor der Krönungswertung nach Bauzeit in Sekunden und Spielerzahl (Staffel TIME_TIERS).
static func time_mult(play_time_s: float, players: int) -> float:
	var tiers: Array = TIME_TIERS[clampi(players, 1, 4)]
	for i in tiers.size():
		if play_time_s <= float(tiers[i]):
			return float(TIME_MULTS[i])
	return SLOW_MULT

static func _item(key: String, name: String, who: String, value: int, mult: float, desc: String) -> Dictionary:
	return {"key": key, "name": name, "who": who, "value": value, "mult": mult, "desc": desc}

## Bester Spieler einer Statistik: [Name, Wert] (bei Gleichstand alphabetisch der erste)
static func _best(ws: WorldState, key: String) -> Array:
	var names := ws.players.keys()
	names.sort()
	var best := ["", 0]
	for pn in names:
		var v := ws.stat(pn, "clay_g") / 1000 if key == "clay_kg" else ws.stat(pn, key)
		if v > int(best[1]):
			best = [str(pn), v]
	return best

## [Anzahl Ringe, Ziegel in diesen Ringen]: Schichten (ohne Spitze), deren Außenring nur veredelte Ziegel hat
static func dressed_rings(ws: WorldState) -> Array:
	var n := 0
	var bricks := 0
	for l in ws.layout.layers - 1:
		var s := ws.layout.side(l)
		var ok := true
		var ring := 0
		for z in s:
			for x in s:
				if x != 0 and z != 0 and x != s - 1 and z != s - 1:
					continue
				ring += 1
				var m := int(ws.placed[ws.layout.cell_id(l, x, z)])
				if m == 0 or m == Cfg.MAT_PLAIN:
					ok = false
					break
			if not ok:
				break
		if ok:
			n += 1
			bricks += ring
	return [n, bricks]

## Zell-IDs des Außenrings einer Schicht, der Reihe nach rundherum (Ecken je einmal).
static func ring_ids(layout: PyramidLayout, l: int) -> PackedInt32Array:
	var s := layout.side(l)
	var ids := PackedInt32Array()
	if s == 1:
		ids.append(layout.cell_id(l, 0, 0))
		return ids
	for x in s:
		ids.append(layout.cell_id(l, x, 0))
	for z in range(1, s):
		ids.append(layout.cell_id(l, s - 1, z))
	for x in range(s - 2, -1, -1):
		ids.append(layout.cell_id(l, x, s - 1))
	for z in range(s - 2, 0, -1):
		ids.append(layout.cell_id(l, 0, z))
	return ids

## Tiefste Schicht (ohne Spitze), deren ganzer Außenring aus Material `kind` (Cfg.kind) besteht; sonst -1.
static func full_ring(ws: WorldState, kind: int) -> int:
	for l in ws.layout.layers - 1:
		var ok := true
		for id in ring_ids(ws.layout, l):
			if Cfg.kind(int(ws.placed[id])) != kind:
				ok = false
				break
		if ok:
			return l
	return -1

## Längste lückenlose Reihe geschnitzter Ziegel am Außenring einer Schicht (ohne Spitze), auch über Ecken
## und über den Anfang des Rings hinweg. Ergebnis: {len, layer, ids}; bei Gleichstand gilt die tiefere Schicht.
static func frieze(ws: WorldState) -> Dictionary:
	var best := {"len": 0, "layer": -1, "ids": PackedInt32Array()}
	for l in ws.layout.layers - 1:
		var ring := ring_ids(ws.layout, l)
		var n := ring.size()
		var run := 0
		var start := 0
		for k in 2 * n:
			if Cfg.is_carved(int(ws.placed[ring[k % n]])):
				if run == 0:
					start = k
				run += 1
				if run >= n:
					run = n
				if run > int(best.len):
					var ids := PackedInt32Array()
					for j in run:
						ids.append(ring[(start + j) % n])
					best = {"len": run, "layer": l, "ids": ids}
				if run == n:
					break
			else:
				run = 0
	return best

static func duration(sec: float) -> String:
	var m := int(sec / 60.0)
	return "%d Std. %d Min." % [m / 60, m % 60] if m >= 60 else "%d Min." % m

## Krönungsdaten aus JSON (Zahlen kommen als float zurück)
static func crowned_from(d: Dictionary) -> Dictionary:
	if d.is_empty():
		return {}
	var c := d.duplicate(true)
	c.cap = int(c.get("cap", 0))
	c.packed = bool(c.get("packed", false))
	c.things0 = int(c.get("things0", 0))
	c.time = float(c.get("time", 0.0))
	var p: Dictionary = c.get("prestige", {})
	if not p.is_empty():
		p.sum = int(p.sum)
		p.prestige = int(p.prestige)
		for it in p.get("items", []):
			it.value = int(it.value)
			it.mult = float(it.mult)
		var st: Dictionary = p.get("stats", {})
		for k in st:
			st[k] = float(st[k]) if k == "time" else int(st[k])
	return c

## Zahl mit Tausendertrennung wie im HUD (ohne Ui, damit die Logik-Tests ohne Autoloads laufen)
static func fmt(n: int) -> String:
	var s := str(absi(n))
	var out := ""
	while s.length() > 3:
		out = "," + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return ("-" if n < 0 else "") + s + out

## Zufälliger Name für die Pyramide; „%s“ im Vorschlag wird durch den Spielernamen ersetzt.
static func roll_name(rng: RandomNumberGenerator, player: String) -> String:
	var n: String = Cfg.PYRAMID_NAMES[rng.randi() % Cfg.PYRAMID_NAMES.size()]
	return n % player if "%s" in n else n
