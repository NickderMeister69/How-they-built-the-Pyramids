class_name CarveGlyph
## 0.9.44: Schnitz-Minispiel an der Ritzbank [V v2 0:57:14–0:57:50]: blasse Vorlage mit gedrückter Maustaste nachfahren,
## Mausrad wechselt breiten/feinen Meißel, Hinweis nennt die nächste fehlende Linie, Randlinien oben und unten gehören dazu.
## Die Zeichen sind eigene Linienzüge im Einheitsquadrat (x, y von 0 bis 1, y nach unten). Reine Logik, keine Nodes.

const STEP := 0.025      # [A] Abstand der Prüfpunkte entlang einer Linie
const BROAD := 0.065     # [A] Radius breiter Meißel
const FINE := 0.035      # [A] Radius feiner Meißel
const STRAY := 0.045     # [A] weiter weg von jeder Linie zählt ein Schnitt als Ausrutscher
const STRAY_PENALTY := 0.5   # [A] Anteil der Ausrutscher an allen Schnitten zieht so viel ab

const BORDER := [["die Randlinie oben", [Vector2(0.05, 0.06), Vector2(0.95, 0.06)]],
	["die Randlinie unten", [Vector2(0.05, 0.94), Vector2(0.95, 0.94)]]]

static func _ring(c: Vector2, rx: float, ry: float, n := 20) -> Array:
	var pts := []
	for i in n + 1:
		var a := TAU * i / n
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	return pts

static func _wave(y: float) -> Array:
	var pts := []
	for i in 9:
		pts.append(Vector2(0.15 + 0.0875 * i, y + (0.05 if i % 2 == 1 else -0.05)))
	return pts

## Alle Zeichen: Name und Linien [Bezeichnung, Punkte].
static func glyphs() -> Array:
	var sun := [["den Sonnenkreis", _ring(Vector2(0.5, 0.5), 0.17, 0.17)]]
	for i in 8:
		var d := Vector2.from_angle(TAU * i / 8.0)
		sun.append(["einen Strahl", [Vector2(0.5, 0.5) + d * 0.25, Vector2(0.5, 0.5) + d * 0.36]])
	return [
		{"name": "das Lebenszeichen", "lines": [["die Schleife", _ring(Vector2(0.5, 0.3), 0.13, 0.15)],
			["den Querbalken", [Vector2(0.26, 0.5), Vector2(0.74, 0.5)]],
			["den Stamm", [Vector2(0.5, 0.45), Vector2(0.5, 0.86)]]] + BORDER},
		{"name": "das Wasser", "lines": [["die obere Welle", _wave(0.3)], ["die mittlere Welle", _wave(0.5)],
			["die untere Welle", _wave(0.7)]] + BORDER},
		{"name": "die Sonne", "lines": sun + BORDER},
	]

## Prüfpunkte eines Zeichens: {"p": PackedVector2Array, "line": PackedInt32Array (Linie je Punkt)}.
static func samples(g: int) -> Dictionary:
	var p := PackedVector2Array()
	var li := PackedInt32Array()
	var lines: Array = glyphs()[g].lines
	for k in lines.size():
		var pts: Array = lines[k][1]
		for i in range(1, pts.size()):
			var a: Vector2 = pts[i - 1]
			var b: Vector2 = pts[i]
			var n := maxi(1, ceili(a.distance_to(b) / STEP))
			for j in range(0 if i == 1 else 1, n + 1):
				p.append(a.lerp(b, float(j) / n))
				li.append(k)
	return {"p": p, "line": li}

## Ein Schnitt bei pos mit Meißelradius r: markiert getroffene Prüfpunkte in hit; gibt true zurück, wenn er ein Ausrutscher war.
static func cut(s: Dictionary, hit: Array, pos: Vector2, r: float) -> bool:
	var best := INF
	var pts: PackedVector2Array = s.p
	for i in pts.size():
		var d := pts[i].distance_to(pos)
		best = minf(best, d)
		if d <= r:
			hit[i] = 1
	return best > STRAY

## Schnitzqualität 0..1: Anteil geritzter Prüfpunkte minus Strafe für Ausrutscher.
static func quality(hit: Array, cuts: int, strays: int) -> float:
	if hit.is_empty():
		return 0.0
	var done := 0
	for h in hit:
		done += h
	return clampf(float(done) / hit.size() - STRAY_PENALTY * float(strays) / maxf(1.0, float(cuts)), 0.0, 1.0)

## Bezeichnung der ersten Linie, die noch nicht ganz geritzt ist ("" wenn alles fertig).
static func missing_line(g: int, s: Dictionary, hit: Array) -> String:
	var li: PackedInt32Array = s.line
	for i in hit.size():
		if hit[i] == 0:
			return str(glyphs()[g].lines[li[i]][0])
	return ""

## Bewertung in Worten [eigene Texte; Stufen-Grenzen nach den Videowerten 24/47/72/99 % gesetzt, A].
static func grade(q: float) -> String:
	if q < 0.01:
		return "noch nicht geritzt"
	if q < 0.4:
		return "grobe Arbeit"
	if q < 0.65:
		return "ordentliche Arbeit"
	if q < 0.95:
		return "saubere Arbeit"
	return "Meisterwerk"
