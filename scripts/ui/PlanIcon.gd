class_name PlanIcon
extends Control
## Selbst gezeichnetes Bild für eine Bauplan-Karte (A-016, von Claude überarbeitet).
## plan = Schlüssel aus Cfg.PLANS. Alle Maße in einer 64×64-Fläche um die Mitte,
## sie wachsen mit der Größe des Controls mit.

const HOLZ := Color(0.62, 0.42, 0.24)
const HOLZ_HELL := Color(0.78, 0.60, 0.38)
const HOLZ_DUNKEL := Color(0.42, 0.28, 0.16)
const BLAU := Color(0.16, 0.30, 0.70)
const GOLD := Color(0.95, 0.76, 0.25)
const LEHM := Color(0.40, 0.28, 0.18)
const TON := Color(0.72, 0.38, 0.20)
const STEIN := Color(0.66, 0.58, 0.48)
const FEUER := Color(1.0, 0.50, 0.10)
const WASSER := Color(0.25, 0.55, 0.85)
const ZIEGEL := Color(0.80, 0.52, 0.32)
const GRAU := Color(0.55, 0.55, 0.58)
const TUERKIS := Color(0.15, 0.62, 0.70)
const NACHT := Color(0.18, 0.14, 0.12)
const TUCH := Color(0.93, 0.89, 0.78)
const SCHILF := Color(0.72, 0.62, 0.34)
const SAND := Color(0.86, 0.72, 0.48)
const GRUEN := Color(0.30, 0.55, 0.22)
## Für dunkle Figuren: die Karten sind selbst dunkel, NACHT nur für Öffnungen auf hellem Grund.
const FELL := Color(0.40, 0.37, 0.44)

## Pläne mit eigenem Bild (alle anderen bekommen in den Karten keins).
## Seit 0.9.16 hat jeder sichtbare Bauplan eins.
const PLANS := ["rack", "fan", "hopper", "lehmhaufen", "schlammrad", "tonschoepfer", "blasebalg", "brennofen", "sonnenobelisk",
	"polierstein", "polierrad", "schreiberbank", "glasurofen", "druckpresse",
	"siebschale", "goldtiegel", "goldtruhe", "wiegesieb",
	"karren", "arbeitsposten", "crate", "lager", "nilkai", "rollsteig", "zahnradhand",
	"schilfband", "rampe", "splitter", "merger", "sortierer",
	"welle", "getriebe", "handkurbel", "tretrad", "wellenaufsatz", "tempo", "wasserrad",
	"ziegeltribok", "steinrampe", "geruest", "geruest_breit", "schlittenaufzug", "meissel",
	"obelisk", "anubis", "tempel", "sphinx", "koloss",
	"hantelbank", "laufband", "sonnensegel", "wasserkrug", "schilfliege", "herd", "garderobe", "schattenhuette",
	"peitsche", "horn", "saenfte", "bastet", "palmenschleuder", "conga", "tonkatapult", "taubenschlag"]

## Reiter mit eigenem Symbol (0.9.15), gezeichnet unter dem Schlüssel "cat_<id>".
const CATS := ["recent", "ton", "transport", "foerder", "antrieb", "veredeln", "gold", "pyramide", "monumente", "ausruhen", "spass"]

var plan := ""
var _c := Vector2.ZERO
var _k := 1.0

static func has_icon(id: String) -> bool:
	return id in PLANS

static func has_cat_icon(cat: String) -> bool:
	return cat in CATS

## 0.9.16: Schriftgröße für einen Kartentitel (17 bis 12). Ein langes Einzelwort wie
## „Ziegelschubkarre“ soll nicht mitten im Wort umbrechen, deshalb wird die Schrift kleiner,
## bis das breiteste Wort in max_w passt.
static func title_size(text: String, font: Font, max_w: float) -> int:
	var fs := 17
	if font == null:
		return fs
	while fs > 12:
		var widest := 0.0
		for w in text.split(" "):
			widest = maxf(widest, font.get_string_size(w, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
		if widest <= max_w:
			break
		fs -= 1
	return fs

func _draw() -> void:
	_c = size * 0.5
	_k = minf(size.x, size.y) / 64.0
	match plan:
		"rack":
			_box(-26, 6, 52, 6, HOLZ_DUNKEL)
			_box(-24, 12, 4, 12, HOLZ_DUNKEL)
			_box(20, 12, 4, 12, HOLZ_DUNKEL)
			for i in 4:
				var x := -24.0 + i * 12.5
				_box(x, -2, 10, 8, HOLZ)
				_box(x + 2, 0, 6, 5, LEHM)
		"fan":
			_box(-2, -6, 4, 30, HOLZ_DUNKEL)
			_box(-12, 22, 24, 4, HOLZ_DUNKEL)
			for i in 5:
				var a := -PI * 0.5 + (i - 2) * 0.32
				_poly([Vector2(0, -6), Vector2(cos(a - 0.14), sin(a - 0.14)) * 24 + Vector2(0, -6), Vector2(cos(a + 0.14), sin(a + 0.14)) * 24 + Vector2(0, -6)], BLAU if i % 2 == 0 else BLAU.lightened(0.25))
			_circ(0, -6, 3, GOLD)
		"hopper":
			_box(-16, 6, 3, 20, HOLZ_DUNKEL)
			_box(13, 6, 3, 20, HOLZ_DUNKEL)
			_poly([Vector2(-22, -14), Vector2(22, -14), Vector2(5, 10), Vector2(-5, 10)], HOLZ)
			_poly([Vector2(-19, -14), Vector2(19, -14), Vector2(12, -20), Vector2(-12, -20)], LEHM)
			_box(-4, 10, 8, 6, HOLZ_DUNKEL)
		"lehmhaufen":
			_box(-26, 4, 52, 16, HOLZ_DUNKEL)
			_box(-22, 8, 44, 3, HOLZ)
			_box(-22, 14, 44, 3, HOLZ)
			_poly([Vector2(-24, 4), Vector2(-14, -8), Vector2(-2, -14), Vector2(10, -11), Vector2(22, -2), Vector2(24, 4)], LEHM)
		"schlammrad":
			_box(-26, 18, 52, 6, LEHM)
			_wheel(Vector2(0, -2), 22, HOLZ_HELL, TON)
		"tonschoepfer":
			_wheel(Vector2(-6, -6), 20, HOLZ_DUNKEL, TON)
			_box(4, 8, 24, 16, HOLZ_DUNKEL)
			_frame(4, 8, 24, 16, GOLD)
			_box(7, 11, 18, 5, LEHM)
		"blasebalg":
			_poly([Vector2(-22, -4), Vector2(2, -4), Vector2(6, 22), Vector2(-26, 22)], TON)
			_box(-24, -8, 28, 5, TON.darkened(0.25))
			_poly([Vector2(6, 4), Vector2(26, -4), Vector2(26, 18)], HOLZ)
			_box(4, 8, 6, 6, HOLZ_DUNKEL)
			_line(Vector2(26, -4), Vector2(30, -12), HOLZ_DUNKEL, 3)
		"brennofen":
			_poly([Vector2(-24, 24), Vector2(24, 24), Vector2(18, -10), Vector2(-18, -10)], STEIN)
			_box(-6, -24, 12, 15, STEIN.darkened(0.15))
			for y: float in [0.0, 12.0]:
				_line(Vector2(-22, y), Vector2(22, y), STEIN.darkened(0.3), 1)
			_poly([Vector2(-10, 24), Vector2(10, 24), Vector2(10, 8), Vector2(0, 2), Vector2(-10, 8)], Color(0.15, 0.1, 0.08))
			_poly([Vector2(-7, 24), Vector2(7, 24), Vector2(4, 14), Vector2(0, 8), Vector2(-3, 15)], FEUER)
		"sonnenobelisk":
			for i in 8:
				var a := TAU * i / 8.0
				_line(Vector2(cos(a), sin(a)) * 12 + Vector2(0, -16), Vector2(cos(a), sin(a)) * 18 + Vector2(0, -16), GOLD.lightened(0.3), 2)
			_poly([Vector2(-6, 24), Vector2(6, 24), Vector2(4, -14), Vector2(-4, -14)], GOLD)
			_poly([Vector2(-4, -14), Vector2(4, -14), Vector2(0, -24)], GOLD.lightened(0.4))
			_box(-10, 22, 20, 4, STEIN)
		# --- Reiter „Veredeln“ (0.9.15) ---
		"polierstein":
			_poly([Vector2(-26, 24), Vector2(26, 24), Vector2(22, 8), Vector2(-22, 8)], GRAU)
			_line(Vector2(-22, 8), Vector2(22, 8), GRAU.lightened(0.3), 2)
			_box(-14, -6, 28, 14, ZIEGEL)
			_frame(-14, -6, 28, 14, ZIEGEL.darkened(0.3))
			for i in 3:
				_line(Vector2(-10 + i * 8, -2), Vector2(-6 + i * 8, -2), Color(1, 1, 1, 0.7), 1.5)
			_line(Vector2(16, -14), Vector2(22, -20), Color(1, 1, 0.8), 2)
			_line(Vector2(19, -12), Vector2(26, -14), Color(1, 1, 0.8), 2)
		"polierrad":
			_box(-26, 20, 52, 5, HOLZ_DUNKEL)
			_poly([Vector2(-22, 20), Vector2(-16, 20), Vector2(-2, -4), Vector2(-6, -4)], HOLZ)
			_poly([Vector2(22, 20), Vector2(16, 20), Vector2(2, -4), Vector2(6, -4)], HOLZ)
			_circ(0, -4, 20, GRAU)
			_circ(0, -4, 16, GRAU.lightened(0.15))
			for i in 4:
				var a := TAU * i / 4.0 + 0.4
				_line(Vector2(cos(a), sin(a)) * 6 + Vector2(0, -4), Vector2(cos(a), sin(a)) * 14 + Vector2(0, -4), GRAU.darkened(0.2), 1.5)
			_circ(0, -4, 4, HOLZ_DUNKEL)
		"schreiberbank":
			_box(-26, 6, 52, 6, HOLZ)
			_box(-24, 12, 5, 12, HOLZ_DUNKEL)
			_box(19, 12, 5, 12, HOLZ_DUNKEL)
			_box(-14, -10, 28, 16, ZIEGEL)
			for i in 3:
				_line(Vector2(-10, -6 + i * 4), Vector2(6 - i * 4, -6 + i * 4), ZIEGEL.darkened(0.45), 1.5)
			_line(Vector2(14, -22), Vector2(22, -6), HOLZ_DUNKEL, 3)
			_line(Vector2(14, -22), Vector2(12, -26), GRAU, 2)
		"glasurofen":
			_poly([Vector2(-22, 24), Vector2(22, 24), Vector2(18, -2), Vector2(-18, -2)], ZIEGEL.darkened(0.15))
			for y: float in [6.0, 14.0]:
				_line(Vector2(-20, y), Vector2(20, y), ZIEGEL.darkened(0.45), 1)
			_poly([Vector2(-8, 24), Vector2(8, 24), Vector2(8, 14), Vector2(0, 9), Vector2(-8, 14)], Color(0.15, 0.1, 0.08))
			_poly([Vector2(-5, 24), Vector2(5, 24), Vector2(2, 16), Vector2(-2, 17)], FEUER)
			_poly([Vector2(-12, -2), Vector2(12, -2), Vector2(14, -14), Vector2(-14, -14)], TUERKIS)
			_box(-9, -20, 18, 6, TUERKIS.darkened(0.2))
			_line(Vector2(-10, -10), Vector2(10, -10), TUERKIS.lightened(0.4), 1.5)
		"druckpresse":
			_box(-24, -24, 6, 48, HOLZ_DUNKEL)
			_box(18, -24, 6, 48, HOLZ_DUNKEL)
			_box(-26, -26, 52, 7, HOLZ)
			_box(-2, -19, 4, 12, GRAU)
			_box(-12, -7, 24, 7, HOLZ_HELL)
			_box(-14, 10, 28, 12, ZIEGEL)
			for i in 3:
				_circ(-7 + i * 7, 16, 2, ZIEGEL.darkened(0.4))
			_box(-26, 22, 52, 3, HOLZ_DUNKEL)
		# --- Reiter „Gold“ (0.9.15) ---
		"siebschale":
			_poly([Vector2(-28, -2), Vector2(28, -2), Vector2(16, 16), Vector2(-16, 16)], HOLZ)
			_poly([Vector2(-24, 0), Vector2(24, 0), Vector2(15, 12), Vector2(-15, 12)], WASSER)
			_line(Vector2(-16, 4), Vector2(-4, 4), WASSER.lightened(0.4), 1.5)
			for q: Vector2 in [Vector2(-6, 8), Vector2(3, 6), Vector2(9, 9)]:
				_circ(q.x, q.y, 2.2, GOLD)
			_box(-26, 20, 52, 4, LEHM)
		"goldtiegel":
			_poly([Vector2(-22, 24), Vector2(22, 24), Vector2(18, -2), Vector2(-18, -2)], STEIN)
			_line(Vector2(-20, 10), Vector2(20, 10), STEIN.darkened(0.3), 1)
			_poly([Vector2(-9, 24), Vector2(9, 24), Vector2(9, 12), Vector2(0, 7), Vector2(-9, 12)], Color(0.15, 0.1, 0.08))
			_poly([Vector2(-6, 24), Vector2(6, 24), Vector2(3, 15), Vector2(0, 10), Vector2(-2, 16)], FEUER)
			_poly([Vector2(-14, -2), Vector2(14, -2), Vector2(16, -18), Vector2(-16, -18)], GRAU.darkened(0.25))
			_box(-14, -20, 28, 5, GOLD)
			_circ(-4, -21, 2, GOLD.lightened(0.4))
			_circ(5, -22, 1.5, GOLD.lightened(0.4))
		"goldtruhe":
			_box(-24, -2, 48, 26, HOLZ)
			_poly([Vector2(-24, -2), Vector2(24, -2), Vector2(20, -12), Vector2(-20, -12)], HOLZ_HELL)
			for q: Vector2 in [Vector2(-10, -14), Vector2(-2, -17), Vector2(6, -15), Vector2(13, -13), Vector2(2, -12)]:
				_circ(q.x, q.y, 4, GOLD)
			_frame(-24, -2, 48, 26, GOLD.darkened(0.15))
			_box(-24, 8, 48, 3, GOLD.darkened(0.15))
			_box(-4, 4, 8, 9, GOLD)
			_circ(0, 9, 1.5, HOLZ_DUNKEL)
		"wiegesieb":
			_line(Vector2(-18, 0), Vector2(-22, 24), HOLZ_DUNKEL, 3)
			_line(Vector2(18, -10), Vector2(22, 24), HOLZ_DUNKEL, 3)
			_poly([Vector2(-26, -2), Vector2(26, -14), Vector2(26, -8), Vector2(-26, 4)], HOLZ.darkened(0.1))
			for i in 6:
				var x := -20.0 + i * 8.0
				var s := (x + 26.0) * 12.0 / 52.0
				_line(Vector2(x, -2 - s), Vector2(x, 4 - s), GRAU, 1)
			_line(Vector2(-26, 1), Vector2(26, -11), GRAU.lightened(0.2), 1)
			_poly([Vector2(-16, 14), Vector2(16, 14), Vector2(10, 24), Vector2(-10, 24)], HOLZ)
			_circ(-3, 15, 2, GOLD)
			_circ(4, 16, 2, GOLD)
		# --- Reiter „Transport“ (0.9.16) ---
		"karren":
			_box(-28, 24, 56, 3, LEHM)
			_line(Vector2(6, -4), Vector2(30, -16), HOLZ_DUNKEL, 3)
			_line(Vector2(2, 8), Vector2(8, 23), HOLZ_DUNKEL, 3)
			_box(-20, -18, 12, 8, ZIEGEL)
			_box(-6, -18, 12, 8, ZIEGEL.darkened(0.12))
			_box(-13, -26, 12, 8, ZIEGEL.darkened(0.05))
			_poly([Vector2(-26, -10), Vector2(10, -10), Vector2(4, 8), Vector2(-20, 8)], HOLZ)
			_line(Vector2(-24, -4), Vector2(8, -4), HOLZ_DUNKEL, 1.5)
			_circ(-18, 16, 9, HOLZ_DUNKEL)
			_circ(-18, 16, 4, HOLZ_HELL)
		"arbeitsposten":
			_box(-28, 20, 56, 5, LEHM)
			_box(-3, -22, 6, 42, HOLZ_DUNKEL)
			_box(-22, -22, 44, 17, HOLZ_HELL)
			_frame(-22, -22, 44, 17, HOLZ_DUNKEL)
			_box(-16, -16, 11, 6, ZIEGEL)
			_line(Vector2(4, -8), Vector2(14, -17), HOLZ_DUNKEL, 2)
			_box(10, -21, 9, 5, GRAU)
			_box(8, 10, 16, 10, ZIEGEL)
			_frame(8, 10, 16, 10, ZIEGEL.darkened(0.4))
			_box(-22, 12, 14, 8, ZIEGEL.darkened(0.1))
		"crate":
			_box(-20, -14, 12, 10, ZIEGEL)
			_box(-6, -17, 12, 13, ZIEGEL.darkened(0.12))
			_box(8, -13, 12, 9, ZIEGEL)
			_box(-24, -4, 48, 28, HOLZ)
			for y: float in [5.0, 14.0]:
				_line(Vector2(-24, y), Vector2(24, y), HOLZ_DUNKEL, 1.5)
			_frame(-24, -4, 48, 28, HOLZ_DUNKEL)
		"nilkai":   # Steg über dem Wasser mit Pfählen, Krug und Sack
			_box(-31, 12, 62, 14, Color(WASSER, 0.85))
			for x: float in [-24.0, -6.0, 12.0, 26.0]:
				_box(x, 2, 4, 20, HOLZ_DUNKEL)
			_box(-30, -2, 60, 6, HOLZ)
			for x: float in [-18.0, -6.0, 6.0, 18.0]:
				_line(Vector2(x, -2), Vector2(x, 4), HOLZ_DUNKEL, 1)
			_ellipse(-14, -10, 6, 8, TON)
			_box(-17, -20, 6, 3, TON.darkened(0.2))
			_ellipse(8, -8, 9, 6, TUCH)
			_line(Vector2(8, -14), Vector2(8, -10), SCHILF, 2)
		"lager":
			_box(-26, -8, 52, 32, HOLZ)
			_poly([Vector2(-31, -6), Vector2(0, -27), Vector2(31, -6)], HOLZ_DUNKEL)
			_box(-20, -2, 40, 26, Color(0.25, 0.18, 0.12))
			for r in 3:
				for c in 3:
					_box(-17 + c * 12, 15 - r * 8, 10, 6, ZIEGEL.darkened(0.1 * ((r + c) % 2)))
		"rollsteig":
			_box(-28, 20, 56, 4, LEHM)
			for i in 5:
				_circ(-22 + i * 11, 14, 5, HOLZ)
				_circ(-22 + i * 11, 14, 1.5, HOLZ_DUNKEL)
			_box(-20, 4, 32, 5, HOLZ_HELL)
			_box(-15, -9, 22, 13, ZIEGEL)
			_frame(-15, -9, 22, 13, ZIEGEL.darkened(0.4))
			_arrow(Vector2(14, -6), Vector2(30, -6), HOLZ_DUNKEL)
		"zahnradhand":
			_box(-28, 18, 30, 7, STEIN)
			_gear(Vector2(-14, 10), 10, 8, HOLZ_DUNKEL)
			_line(Vector2(-14, 10), Vector2(0, -16), HOLZ_DUNKEL, 5)
			_line(Vector2(0, -16), Vector2(18, -4), HOLZ_DUNKEL, 4)
			_circ(0, -16, 3.5, GRAU)
			_line(Vector2(18, -4), Vector2(13, 7), GRAU, 2.5)
			_line(Vector2(18, -4), Vector2(25, 7), GRAU, 2.5)
			_box(13, 6, 12, 8, ZIEGEL)
		# --- Reiter „Förderbänder“ (0.9.16) ---
		"schilfband":
			_box(-28, 12, 56, 3, HOLZ_DUNKEL)
			_box(-24, 15, 4, 10, HOLZ_DUNKEL)
			_box(20, 15, 4, 10, HOLZ_DUNKEL)
			_box(-28, 2, 56, 10, SCHILF)
			for i in 8:
				_line(Vector2(-25 + i * 7, 2), Vector2(-25 + i * 7, 12), SCHILF.darkened(0.35), 1)
			_box(-9, -11, 18, 13, ZIEGEL)
			_frame(-9, -11, 18, 13, ZIEGEL.darkened(0.4))
		"rampe":
			_box(-28, 23, 56, 3, LEHM)
			_line(Vector2(0, 2), Vector2(0, 24), HOLZ_DUNKEL, 3)
			_line(Vector2(20, -10), Vector2(20, 24), HOLZ_DUNKEL, 3)
			_poly([Vector2(-28, 14), Vector2(26, -18), Vector2(28, -10), Vector2(-26, 22)], SCHILF)
			for i in 6:
				var x := -22.0 + i * 9.0
				var y := 14.0 - (x + 28.0) * 32.0 / 54.0
				_line(Vector2(x, y), Vector2(x + 2, y + 8), SCHILF.darkened(0.35), 1)
			_poly([Vector2(-12, 4.5), Vector2(0, -2.6), Vector2(-5.1, -11.2), Vector2(-17.1, -4.1)], ZIEGEL)
		"splitter":   # ein Eingang, drei Ausgänge
			_line(Vector2(-30, 4), Vector2(30, 4), SCHILF, 8)
			_arrow(Vector2(18, 4), Vector2(30, 4), NACHT)
			_line(Vector2(-4, 4), Vector2(28, -17), SCHILF, 10)
			_line(Vector2(-4, 4), Vector2(28, 25), SCHILF, 10)
			_box(-10, -4, 14, 16, HOLZ_DUNKEL)
			_arrow(Vector2(-27, 4), Vector2(-13, 4), NACHT)
			_arrow(Vector2(7, -2.7), Vector2(19, -10.7), NACHT)
			_arrow(Vector2(7, 10.7), Vector2(19, 18.7), NACHT)
		"merger":   # drei Eingänge, ein Ausgang
			_line(Vector2(-30, 4), Vector2(30, 4), SCHILF, 8)
			_arrow(Vector2(-30, 4), Vector2(-18, 4), NACHT)
			_line(Vector2(-28, -17), Vector2(4, 4), SCHILF, 10)
			_line(Vector2(-28, 25), Vector2(4, 4), SCHILF, 10)
			_line(Vector2(4, 4), Vector2(30, 4), SCHILF, 10)
			_box(-2, -4, 14, 16, HOLZ_DUNKEL)
			_arrow(Vector2(-19, -10.7), Vector2(-7, -2.7), NACHT)
			_arrow(Vector2(-19, 18.7), Vector2(-7, 10.7), NACHT)
			_arrow(Vector2(14, 4), Vector2(28, 4), NACHT)
		"sortierer":
			_line(Vector2(-30, 4), Vector2(-4, 4), SCHILF, 10)
			_line(Vector2(-4, 4), Vector2(28, -17), SCHILF, 10)
			_line(Vector2(-4, 4), Vector2(28, 25), SCHILF, 10)
			_box(-12, -6, 16, 20, HOLZ_DUNKEL)
			_frame(-12, -6, 16, 20, GOLD)
			_box(-8, -2, 4, 4, ZIEGEL)
			_box(-2, 6, 4, 4, TUERKIS)
			_box(-26, -6, 8, 6, ZIEGEL)
			_box(-20, -7, 6, 6, TUERKIS)
			_poly([Vector2(14, -16), Vector2(21, -21), Vector2(25, -15), Vector2(18, -10)], ZIEGEL)
			_poly([Vector2(14, 12), Vector2(21, 17), Vector2(18, 23), Vector2(11, 18)], TUERKIS)
		# --- Reiter „Antrieb“ (0.9.16) ---
		"welle":
			_box(-28, 21, 56, 3, LEHM)
			for x: float in [-16.0, 16.0]:
				_box(x - 4, 0, 8, 21, STEIN)
			_box(-30, -3, 60, 6, HOLZ)
			_line(Vector2(-30, -1.5), Vector2(30, -1.5), HOLZ_HELL, 1.5)
			for x: float in [-16.0, 16.0]:
				_box(x - 6, -6, 12, 12, STEIN.darkened(0.2))
			draw_arc(_p(Vector2(26, 0)), 9 * _k, -PI * 0.8, PI * 0.2, 12, HOLZ_DUNKEL, maxf(1.0, 2.0 * _k))
		"getriebe":
			_box(-30, -3, 60, 6, HOLZ)
			_box(-3, -30, 6, 30, HOLZ)
			_box(-13, -13, 26, 26, HOLZ_DUNKEL)
			_gear(Vector2.ZERO, 10, 8, HOLZ_HELL)
			_frame(-13, -13, 26, 26, GOLD.darkened(0.2))
			_box(-26, 20, 52, 5, STEIN)
		"handkurbel":
			_box(-28, 22, 56, 3, LEHM)
			_box(4, -11, 26, 6, HOLZ)
			_box(-6, -6, 12, 28, HOLZ_DUNKEL)
			_circ(0, -8, 12, HOLZ)
			_circ(0, -8, 3, HOLZ_DUNKEL)
			_line(Vector2(0, -8), Vector2(-14, -22), GRAU, 4)
			_box(-20, -28, 7, 11, HOLZ_HELL)
		"tretrad":
			_line(Vector2(-22, 26), Vector2(0, -2), HOLZ_DUNKEL, 3)
			_line(Vector2(22, 26), Vector2(0, -2), HOLZ_DUNKEL, 3)
			for i in 8:
				var a := TAU * i / 8.0
				_line(Vector2(0, -2), Vector2(cos(a), sin(a)) * 24 + Vector2(0, -2), HOLZ_HELL, 1.5)
			draw_arc(_p(Vector2(0, -2)), 25 * _k, 0, TAU, 40, HOLZ, maxf(2.0, 4.0 * _k))
			_circ(0, -2, 3, HOLZ_DUNKEL)
			_circ(0, 7, 3, TUCH)
			_line(Vector2(0, 10), Vector2(0, 16), TUCH, 2.5)
			_line(Vector2(0, 16), Vector2(-4, 21), TUCH, 2)
			_line(Vector2(0, 16), Vector2(4, 21), TUCH, 2)
			_line(Vector2(0, 12), Vector2(5, 15), TUCH, 2)
		"wellenaufsatz":
			_box(-30, 22, 30, 4, LEHM)   # Welle unten, eine Stufe hoch, Welle oben weiter
			_box(2, -6, 28, 32, STEIN)
			_line(Vector2(2, -6), Vector2(30, -6), STEIN.lightened(0.25), 2)
			_box(-30, 13, 26, 5, HOLZ)
			_box(-7, -15, 5, 32, HOLZ)
			_box(-4, -15, 34, 5, HOLZ)
			_box(-10, 10, 11, 11, HOLZ_DUNKEL)
			_box(-10, -18, 11, 11, HOLZ_DUNKEL)
			_arrow(Vector2(-18, 6), Vector2(-18, -14), FEUER.darkened(0.2))
		"tempo":
			_gear(Vector2(-8, 5), 19, 12, HOLZ)
			_gear(Vector2(16, -13), 10, 7, HOLZ_DUNKEL)
			_circ(-8, 5, 4, HOLZ_DUNKEL)
			_circ(16, -13, 3, HOLZ_HELL)
		"wasserrad":
			for i in 8:
				var a := TAU * i / 8.0
				var d := Vector2(cos(a), sin(a))
				_line(Vector2(0, -4) + d * 4, Vector2(0, -4) + d * 18, HOLZ_HELL, 1.5)
				_line(Vector2(0, -4) + d * 16, Vector2(0, -4) + d * 26, HOLZ_DUNKEL, 6)
			draw_arc(_p(Vector2(0, -4)), 17 * _k, 0, TAU, 32, HOLZ, maxf(1.5, 3.0 * _k))
			_circ(0, -4, 4, HOLZ_DUNKEL)
			_box(-31, 14, 62, 12, Color(WASSER, 0.85))
			for x: float in [-22.0, -4.0, 14.0]:
				_line(Vector2(x, 18), Vector2(x + 8, 18), WASSER.lightened(0.45), 1.5)
		# --- Reiter „Pyramide“ (0.9.16) ---
		"ziegeltribok":
			_box(-28, 20, 56, 5, HOLZ_DUNKEL)
			_line(Vector2(-14, 20), Vector2(0, -6), HOLZ, 4)
			_line(Vector2(14, 20), Vector2(0, -6), HOLZ, 4)
			_line(Vector2(-16, 7), Vector2(22, -24), HOLZ_DUNKEL, 4)
			_box(-23, 6, 14, 12, STEIN)
			_frame(-23, 6, 14, 12, STEIN.darkened(0.4))
			_line(Vector2(22, -24), Vector2(26, -12), GRAU, 1.5)
			_box(22, -12, 9, 6, ZIEGEL)
			_circ(0, -6, 3, GRAU)
		"steinrampe":
			_box(4, -10, 28, 34, STEIN.darkened(0.25))   # Stufe der Pyramide, davor der schräge Weg
			_line(Vector2(4, 7), Vector2(32, 7), STEIN.darkened(0.45), 1)
			_poly([Vector2(-30, 24), Vector2(4, 24), Vector2(4, -10)], STEIN)
			_line(Vector2(-30, 24), Vector2(4, -10), STEIN.lightened(0.3), 2)
			for x: float in [-16.0, -5.0]:
				_line(Vector2(x, 24 - (x + 30)), Vector2(x, 24), STEIN.darkened(0.3), 1)
			_box(-14, 3, 9, 6, ZIEGEL)
			_box(-31, 24, 63, 3, LEHM)
		"geruest":
			_box(-20, -26, 4, 50, HOLZ_DUNKEL)
			_box(16, -26, 4, 50, HOLZ_DUNKEL)
			_line(Vector2(-17, 20), Vector2(17, -2), HOLZ, 2)
			_line(Vector2(-17, -2), Vector2(17, -20), HOLZ, 2)
			_box(-24, -4, 48, 5, HOLZ)
			_box(-24, -24, 48, 5, HOLZ)
			_box(-8, -10, 12, 6, ZIEGEL)
			_box(-28, 24, 56, 3, LEHM)
		"geruest_breit":
			for x: float in [-28.0, -2.0, 24.0]:
				_box(x, -24, 4, 48, HOLZ_DUNKEL)
			_line(Vector2(-25, 20), Vector2(-1, 0), HOLZ, 2)
			_line(Vector2(1, 20), Vector2(25, 0), HOLZ, 2)
			_box(-30, -2, 60, 5, HOLZ)
			_box(-30, -22, 60, 5, HOLZ)
			_box(-20, -8, 10, 6, ZIEGEL)
			_box(8, -8, 10, 6, ZIEGEL.darkened(0.1))
			_box(-30, 24, 60, 3, LEHM)
		"schlittenaufzug":
			_box(22, -22, 4, 46, HOLZ_DUNKEL)
			_line(Vector2(-28, 24), Vector2(22, -20), HOLZ_DUNKEL, 4)
			_line(Vector2(-22, 26), Vector2(26, -16), HOLZ, 2)
			_poly([Vector2(-10, 8), Vector2(4, -4.25), Vector2(-2.6, -11.75), Vector2(-16.6, 0.5)], ZIEGEL)
			_line(Vector2(-13.3, 4.2), Vector2(0.7, -8), ZIEGEL.darkened(0.4), 1)
			_line(Vector2(0, -9), Vector2(22, -24), GRAU, 1.5)
			_circ(24, -22, 5, GRAU)
			_circ(24, -22, 2, HOLZ_DUNKEL)
		"meissel":
			_box(-24, 2, 36, 20, ZIEGEL)
			_frame(-24, 2, 36, 20, ZIEGEL.darkened(0.4))
			_line(Vector2(2, 2), Vector2(-4, 10), NACHT, 1.5)
			_line(Vector2(-4, 10), Vector2(0, 16), NACHT, 1.5)
			_line(Vector2(-4, 10), Vector2(-12, 14), NACHT, 1.5)
			_line(Vector2(3, 0), Vector2(14, -18), GRAU, 4)
			_line(Vector2(14, -18), Vector2(17, -23), GRAU.darkened(0.3), 5)
			_line(Vector2(22, -10), Vector2(28, -24), HOLZ, 3)
			_box(20, -30, 12, 8, HOLZ_DUNKEL)
			for q: Vector2 in [Vector2(-6, -6), Vector2(10, -4), Vector2(-2, -10)]:
				_line(Vector2(3, 0), q, GOLD, 1.5)
		"peitsche":   # Griff mit Goldkappe, geschwungener Riemen, Knallfunken
			_line(Vector2(-22, 22), Vector2(-10, 6), HOLZ_DUNKEL, 5)
			_circ(-10, 6, 3.5, GOLD)
			var pts := [Vector2(-9, 4), Vector2(0, -10), Vector2(12, -16), Vector2(22, -10), Vector2(18, 2), Vector2(24, 10)]
			for i in pts.size() - 1:
				_line(pts[i], pts[i + 1], HOLZ, 2.5 - i * 0.3)
			for q: Vector2 in [Vector2(30, 6), Vector2(30, 16), Vector2(22, 18)]:
				_line(Vector2(24, 10), q, GOLD, 1.5)
		# --- Reiter „Monumente“ (0.9.16) ---
		"obelisk":
			_box(-15, 22, 30, 5, STEIN.darkened(0.3))
			_box(-7, -14, 14, 36, STEIN)
			for x: float in [-3.0, 2.0]:
				_line(Vector2(x, -12), Vector2(x, 20), STEIN.darkened(0.25), 1)
			_box(-11, -18, 22, 5, STEIN.darkened(0.15))
			_circ(0, -24, 7, GOLD)
			_circ(0, -24, 4, GOLD.lightened(0.35))
		"anubis":
			_box(-28, 14, 56, 11, STEIN.darkened(0.25))
			_line(Vector2(-28, 17), Vector2(28, 17), GOLD.darkened(0.2), 1.5)
			var body := [Vector2(-24, 14), Vector2(18, 14), Vector2(16, 4), Vector2(4, 0), Vector2(-16, 1), Vector2(-24, 7)]
			var head := [Vector2(8, 4), Vector2(18, 6), Vector2(20, -8), Vector2(28, -8), Vector2(28, -11), Vector2(20, -15),
				Vector2(19, -26), Vector2(15, -17), Vector2(12, -24), Vector2(10, -14)]
			_line(Vector2(-23, 10), Vector2(-29, 13), FELL, 3)
			_poly(body, FELL)
			_poly(head, FELL)
			_outline(body, GOLD.darkened(0.3))
			_outline(head, GOLD.darkened(0.3))
			_line(Vector2(10, -4), Vector2(19, -4), GOLD, 2)
			_circ(21, -12, 1.2, GOLD)
		"tempel":
			_poly([Vector2(-30, 24), Vector2(-7, 24), Vector2(-10, -18), Vector2(-27, -18)], STEIN)
			_poly([Vector2(30, 24), Vector2(7, 24), Vector2(10, -18), Vector2(27, -18)], STEIN)
			_box(-28, -22, 19, 4, STEIN.darkened(0.25))
			_box(9, -22, 19, 4, STEIN.darkened(0.25))
			_box(-7, 0, 14, 24, NACHT)
			_box(-10, -6, 20, 6, STEIN.darkened(0.3))
			_circ(0, -11, 3.5, GOLD)
			for x: float in [-18.0, 18.0]:
				_line(Vector2(x, -10), Vector2(x, 16), STEIN.darkened(0.3), 1.5)
		"sphinx":
			_box(-28, 14, 56, 11, STEIN.darkened(0.25))
			_poly([Vector2(-26, 14), Vector2(14, 14), Vector2(14, 4), Vector2(-18, 2), Vector2(-26, 8)], SAND)
			_box(8, 9, 20, 5, SAND)
			_poly([Vector2(4, 8), Vector2(20, 8), Vector2(19, -10), Vector2(12, -17), Vector2(5, -10)], GOLD.darkened(0.1))
			for y: float in [-4.0, 1.0, 6.0]:
				_line(Vector2(5, y), Vector2(19, y), BLAU, 1.5)
			_box(10, -12, 8, 11, SAND.darkened(0.1))
			_circ(16, -8, 1, NACHT)
		"koloss":
			_box(-19, -4, 38, 28, STEIN.darkened(0.3))
			_box(-9, -16, 18, 20, STEIN)
			_box(-10, 4, 8, 20, STEIN)
			_box(2, 4, 8, 20, STEIN)
			_line(Vector2(-9, -12), Vector2(-11, 4), STEIN.darkened(0.15), 4)
			_line(Vector2(9, -12), Vector2(11, 4), STEIN.darkened(0.15), 4)
			_box(-5, -25, 10, 10, STEIN)
			_poly([Vector2(-6, -25), Vector2(6, -25), Vector2(4, -31), Vector2(-4, -31)], GOLD)
		# --- Reiter „Ausruhen“ (0.9.16) ---
		"hantelbank":
			_box(-28, 23, 56, 3, LEHM)
			_box(-15, -14, 3, 18, HOLZ_DUNKEL)
			_box(12, -14, 3, 18, HOLZ_DUNKEL)
			_box(-22, 4, 40, 5, HOLZ)
			_box(-20, 9, 4, 14, HOLZ_DUNKEL)
			_box(12, 9, 4, 14, HOLZ_DUNKEL)
			_line(Vector2(-30, -14), Vector2(30, -14), GRAU, 2.5)
			_box(-27, -22, 5, 16, GRAU)
			_box(22, -22, 5, 16, GRAU)
			_box(-21, -19, 3, 10, GRAU.darkened(0.25))
			_box(18, -19, 3, 10, GRAU.darkened(0.25))
		"laufband":
			_box(-28, 23, 56, 3, LEHM)
			_line(Vector2(-22, 20), Vector2(-22, 23), HOLZ_DUNKEL, 3)
			_line(Vector2(14, 20), Vector2(14, 23), HOLZ_DUNKEL, 3)
			_line(Vector2(16, 12), Vector2(22, -16), GRAU, 3)
			_line(Vector2(22, -16), Vector2(6, -18), GRAU, 3)
			_box(-26, 12, 44, 8, FELL)
			_circ(-26, 16, 4, GRAU)
			_circ(18, 16, 4, GRAU)
			for i in 5:
				_line(Vector2(-20 + i * 8, 12), Vector2(-20 + i * 8, 14), GRAU, 1)
		"sonnensegel":
			_poly([Vector2(-26, 21), Vector2(24, 19), Vector2(20, 25), Vector2(-22, 25)], Color(0, 0, 0, 0.22))
			_line(Vector2(-14, -4), Vector2(-14, 20), HOLZ_DUNKEL.darkened(0.2), 2)   # hintere Pfosten
			_line(Vector2(28, -12), Vector2(28, 19), HOLZ_DUNKEL.darkened(0.2), 2)
			_line(Vector2(-22, -10), Vector2(-22, 24), HOLZ_DUNKEL, 3)
			_line(Vector2(22, -18), Vector2(22, 24), HOLZ_DUNKEL, 3)
			_poly([Vector2(-28, -10), Vector2(28, -20), Vector2(26, -8), Vector2(-26, 0)], TUCH)
			for i in 3:
				var x := -18.0 + i * 16.0
				_line(Vector2(x, -11.5 - i * 2.8), Vector2(x + 2, -1.5 - i * 2.8), FEUER.darkened(0.15), 3)
			_circ(-22, -10, 2, HOLZ_DUNKEL)
			_circ(22, -18, 2, HOLZ_DUNKEL)
		"wasserkrug":
			draw_arc(_p(Vector2(13, -2)), 8 * _k, -PI * 0.5, PI * 0.5, 12, TON.darkened(0.25), maxf(1.0, 3.0 * _k))
			_circ(0, 7, 16, TON)
			_box(-6, -16, 12, 12, TON)
			_box(-9, -19, 18, 4, TON.darkened(0.25))
			_line(Vector2(-14, 4), Vector2(14, 4), TON.darkened(0.3), 2)
			_line(Vector2(-8, 0), Vector2(-4, -2), TON.lightened(0.3), 2)
			_circ(-20, -20, 2.5, WASSER)
			_circ(-24, -12, 2, WASSER)
		"schilfliege":
			_poly([Vector2(-30, 22), Vector2(30, 22), Vector2(22, 4), Vector2(-22, 4)], SCHILF)
			for i in 7:
				var t := (i + 1) / 8.0
				_line(Vector2(lerpf(-22, 22, t), 4), Vector2(lerpf(-30, 30, t), 22), SCHILF.darkened(0.3), 1)
			_line(Vector2(-26, 13), Vector2(26, 13), SCHILF.darkened(0.3), 1)
			_ellipse(-14, 6, 9, 5, TUCH)
			_line(Vector2(-20, 6), Vector2(-8, 6), TUCH.darkened(0.15), 1)
		"herd":
			_box(-24, 18, 48, 7, STEIN)
			_poly([Vector2(-10, 18), Vector2(10, 18), Vector2(6, 10), Vector2(0, 14), Vector2(-5, 9)], FEUER)
			_poly([Vector2(-16, -6), Vector2(16, -6), Vector2(12, 12), Vector2(-12, 12)], GRAU.darkened(0.35))
			_box(-18, -9, 36, 4, GRAU)
			_line(Vector2(-12, 2), Vector2(12, 2), GRAU.darkened(0.55), 1.5)
			for x: float in [-7.0, 1.0, 9.0]:
				_line(Vector2(x, -12), Vector2(x - 3, -18), Color(1, 1, 1, 0.75), 2)
				_line(Vector2(x - 3, -18), Vector2(x, -25), Color(1, 1, 1, 0.75), 2)
		"garderobe":
			_line(Vector2(0, 14), Vector2(-10, 26), HOLZ_DUNKEL, 3)
			_line(Vector2(0, 14), Vector2(10, 26), HOLZ_DUNKEL, 3)
			_ellipse(0, -6, 15, 22, HOLZ_DUNKEL)
			_ellipse(0, -6, 11, 18, Color(0.86, 0.62, 0.34))   # Bronzespiegel
			_line(Vector2(-6, -16), Vector2(2, -22), Color(1, 1, 1, 0.9), 2)
			_line(Vector2(-6, -9), Vector2(5, -18), Color(1, 1, 1, 0.7), 1.5)
			_circ(0, -28, 3, GOLD)
		"schattenhuette":
			_box(-30, 23, 60, 3, LEHM)
			_box(-20, 0, 40, 24, LEHM.lightened(0.3))
			_box(-5, 8, 10, 16, NACHT)
			_poly([Vector2(-30, 4), Vector2(0, -24), Vector2(30, 4)], SCHILF)
			for i in 5:
				var x := -24.0 + i * 12.0
				_line(Vector2(0, -22), Vector2(x, 4), SCHILF.darkened(0.3), 1)
		# --- Reiter „Spaß“ (0.9.16) ---
		"horn":
			var outer := []
			var inner := []
			var m := Vector2(0, 20)   # flacher Bogen, wird zum Schallbecher hin weit
			for i in 11:
				var t := i / 10.0
				var a := PI * (1.12 + t * 0.7)
				var d := Vector2(cos(a), sin(a))
				var w := 1.5 + t * t * 9.0
				outer.append(m + d * (24 + w))
				inner.push_front(m + d * (24 - w))
			_poly(outer + inner, GOLD.darkened(0.1))
			var e := m + Vector2(cos(PI * 1.82), sin(PI * 1.82)) * 24
			_circ(e.x, e.y, 10, GOLD.darkened(0.3))
			_circ(e.x, e.y, 6.5, HOLZ_DUNKEL)
			var s := m + Vector2(cos(PI * 1.12), sin(PI * 1.12)) * 24
			_circ(s.x, s.y, 3, GOLD.darkened(0.4))
			for t: float in [0.3, 0.6]:
				var a := PI * (1.12 + t * 0.7)
				var d := Vector2(cos(a), sin(a))
				var w := 1.5 + t * t * 9.0
				_line(m + d * (24 - w), m + d * (24 + w), GOLD.darkened(0.45), 1.5)
			_line(s + Vector2(2, 3), e + Vector2(-4, 9), HOLZ_DUNKEL, 1.5)
		"saenfte":
			_box(-14, -10, 28, 22, FEUER.darkened(0.35))
			_frame(-14, -10, 28, 22, GOLD)
			_box(-6, -5, 12, 13, NACHT)
			_poly([Vector2(-18, -10), Vector2(18, -10), Vector2(12, -20), Vector2(-12, -20)], GOLD.darkened(0.1))
			_circ(0, -22, 3, GOLD)
			_line(Vector2(-31, 9), Vector2(31, 9), HOLZ_DUNKEL, 3)
			_line(Vector2(-12, 12), Vector2(-14, 20), HOLZ_DUNKEL, 2)
			_line(Vector2(12, 12), Vector2(14, 20), HOLZ_DUNKEL, 2)
		"bastet":
			_line(Vector2(10, 22), Vector2(20, 14), FELL, 3)
			_line(Vector2(20, 14), Vector2(18, 4), FELL, 3)
			var cat := [Vector2(-11, 24), Vector2(12, 24), Vector2(10, 4), Vector2(5, -6), Vector2(-6, -6), Vector2(-12, 6)]
			_poly(cat, FELL)
			_outline(cat, GOLD.darkened(0.3))
			_poly([Vector2(-8, -15), Vector2(-2, -18), Vector2(-7, -25)], FELL)
			_poly([Vector2(8, -15), Vector2(2, -18), Vector2(7, -25)], FELL)
			_circ(0, -12, 8, FELL)
			_circ(-3, -12, 1.4, GOLD)
			_circ(3, -12, 1.4, GOLD)
			_line(Vector2(-5, -3), Vector2(5, -3), GOLD, 2)
		"palmenschleuder":
			_box(-30, 23, 60, 3, LEHM)
			var tr := [Vector2(-12, 24), Vector2(-11, 12), Vector2(-7, 1), Vector2(0, -8), Vector2(10, -14)]
			for i in 4:
				_line(tr[i], tr[i + 1], HOLZ, 5 - i * 0.6)
				_line(tr[i + 1] + Vector2(-2, 1), tr[i + 1] + Vector2(2, -1), HOLZ_DUNKEL, 1)
			for a: float in [-2.6, -2.0, -1.2, -0.5, 0.2]:
				_line(Vector2(10, -14), Vector2(10, -14) + Vector2(cos(a), sin(a)) * 16, GRUEN, 4)
			_circ(8, -11, 2.5, HOLZ_DUNKEL)
			_circ(12, -11, 2.5, HOLZ_DUNKEL)
			_line(Vector2(-12, 22), Vector2(16, 22), HOLZ_DUNKEL, 2)
		"conga":
			_poly([Vector2(-14, -14), Vector2(14, -14), Vector2(10, 22), Vector2(-10, 22)], HOLZ)
			for i in 6:
				var x := -12.0 + i * 4.8
				_line(Vector2(x, -12), Vector2(x * 0.75 + 2, 6), HOLZ_DUNKEL, 1)
			_line(Vector2(-13, 6), Vector2(13, 6), GOLD.darkened(0.2), 2.5)
			_line(Vector2(-11, 18), Vector2(11, 18), GOLD.darkened(0.2), 2.5)
			_ellipse(0, -14, 15, 4.5, TUCH)
			_circ(20, -22, 3, TUCH)
			_line(Vector2(22.5, -22), Vector2(22.5, -32), TUCH, 1.5)
			_circ(-21, -18, 2.5, TUCH)
			_line(Vector2(-19, -18), Vector2(-19, -27), TUCH, 1.5)
		"tonkatapult":
			_box(-24, 10, 40, 6, HOLZ_DUNKEL)
			_circ(-16, 18, 6, HOLZ_DUNKEL)
			_circ(-16, 18, 2.5, HOLZ_HELL)
			_circ(10, 18, 6, HOLZ_DUNKEL)
			_circ(10, 18, 2.5, HOLZ_HELL)
			_line(Vector2(0, 10), Vector2(0, -4), HOLZ, 3)
			_line(Vector2(-14, 10), Vector2(18, -20), HOLZ, 4)
			_ellipse(19, -21, 6, 3.5, HOLZ_DUNKEL)
			_circ(19, -25, 4.5, LEHM)
			_circ(-22, -16, 3, LEHM)
			_line(Vector2(-19, -18), Vector2(-12, -21), LEHM.lightened(0.3), 1)
		"taubenschlag":
			_poly([Vector2(-12, 24), Vector2(12, 24), Vector2(9, -12), Vector2(-9, -12)], LEHM.lightened(0.35))
			_poly([Vector2(-14, -12), Vector2(14, -12), Vector2(0, -27)], HOLZ_DUNKEL)
			for r in 3:
				for c in 2:
					_circ(-4 + c * 8, -4 + r * 9, 2.2, NACHT)
			_ellipse(21, -16, 6, 3.5, TUCH)
			_circ(26, -18, 2.5, TUCH)
			_poly([Vector2(17, -17), Vector2(22, -28), Vector2(24, -17)], GRAU.lightened(0.35))
			_poly([Vector2(28, -18), Vector2(31, -17), Vector2(28, -16)], GOLD)
		# --- Reiter-Symbole (0.9.15): auf hellem Knopf, deshalb kräftige Farben mit dunklem Rand ---
		"cat_recent":
			_circ(0, 0, 26, HOLZ_DUNKEL)
			_circ(0, 0, 21, Color(0.98, 0.94, 0.84))
			for i in 4:
				var a := TAU * i / 4.0
				_line(Vector2(cos(a), sin(a)) * 16, Vector2(cos(a), sin(a)) * 20, HOLZ_DUNKEL, 3)
			_line(Vector2(0, 0), Vector2(0, -15), HOLZ_DUNKEL, 4)
			_line(Vector2(0, 0), Vector2(11, 6), FEUER.darkened(0.2), 4)
			_circ(0, 0, 3.5, HOLZ_DUNKEL)
		"cat_ton":
			_box(-28, -10, 56, 26, HOLZ_DUNKEL)
			_box(-24, -6, 22, 18, LEHM)
			_box(2, -6, 22, 18, ZIEGEL)
			_frame(2, -6, 22, 18, ZIEGEL.darkened(0.4))
			_poly([Vector2(-22, -6), Vector2(-14, -16), Vector2(-6, -12), Vector2(-4, -6)], LEHM)
		"cat_transport":
			_poly([Vector2(-24, -14), Vector2(14, -14), Vector2(10, 8), Vector2(-20, 8)], HOLZ_DUNKEL)
			_poly([Vector2(-20, -10), Vector2(10, -10), Vector2(7, 4), Vector2(-17, 4)], HOLZ)
			_box(-16, -20, 12, 8, ZIEGEL)
			_box(-2, -20, 12, 8, ZIEGEL.darkened(0.1))
			_line(Vector2(14, -12), Vector2(28, -22), HOLZ_DUNKEL, 4)
			_circ(-6, 16, 9, HOLZ_DUNKEL)
			_circ(-6, 16, 4, HOLZ_HELL)
		"cat_foerder":
			_box(-28, 0, 56, 10, Color(0.25, 0.2, 0.16))
			for i in 4:
				_circ(-21 + i * 14, 5, 3.5, GRAU.lightened(0.2))
			_box(-12, -14, 22, 13, ZIEGEL)
			_frame(-12, -14, 22, 13, ZIEGEL.darkened(0.4))
			_line(Vector2(14, -8), Vector2(26, -8), HOLZ_DUNKEL, 3)
			_poly([Vector2(26, -14), Vector2(32, -8), Vector2(26, -2)], HOLZ_DUNKEL)
			_box(-24, 10, 4, 14, HOLZ_DUNKEL)
			_box(20, 10, 4, 14, HOLZ_DUNKEL)
		"cat_antrieb":
			var pts := []
			for i in 8:
				var a := TAU * i / 8.0
				for d: float in [-0.22, -0.13, 0.13, 0.22]:
					var r := 18.0 if absf(d) > 0.2 else 26.0
					pts.append(Vector2(cos(a + d), sin(a + d)) * r)
			_poly(pts, HOLZ_DUNKEL)
			_circ(0, 0, 14, HOLZ)
			_circ(0, 0, 6, HOLZ_DUNKEL)
		"cat_veredeln":
			_box(-24, -6, 40, 22, TUERKIS)
			_frame(-24, -6, 40, 22, TUERKIS.darkened(0.45))
			_line(Vector2(-18, 0), Vector2(-4, 0), Color(1, 1, 1, 0.8), 2)
			_poly([Vector2(18, -26), Vector2(21, -17), Vector2(30, -14), Vector2(21, -11), Vector2(18, -2), Vector2(15, -11), Vector2(6, -14), Vector2(15, -17)], GOLD.darkened(0.1))
		"cat_gold":
			for q: Vector2 in [Vector2(-10, 12), Vector2(10, 12), Vector2(0, -4)]:
				_poly([Vector2(q.x - 14, q.y + 8), Vector2(q.x + 14, q.y + 8), Vector2(q.x + 9, q.y - 6), Vector2(q.x - 9, q.y - 6)], GOLD.darkened(0.35))
				_poly([Vector2(q.x - 11, q.y + 5), Vector2(q.x + 11, q.y + 5), Vector2(q.x + 7, q.y - 4), Vector2(q.x - 7, q.y - 4)], GOLD)
			_line(Vector2(18, -20), Vector2(24, -26), GOLD.darkened(0.2), 2)
		"cat_pyramide":
			for i in 4:
				var w := 54.0 - i * 13.0
				_box(-w * 0.5, 14 - i * 11, w, 11, STEIN.darkened(0.1 + 0.05 * (i % 2)))
				_frame(-w * 0.5, 14 - i * 11, w, 11, STEIN.darkened(0.45))
			_poly([Vector2(-5, -19), Vector2(5, -19), Vector2(0, -27)], GOLD)
		"cat_monumente":
			_poly([Vector2(-8, 20), Vector2(8, 20), Vector2(5, -18), Vector2(-5, -18)], STEIN.darkened(0.15))
			_poly([Vector2(-5, -18), Vector2(5, -18), Vector2(0, -28)], GOLD)
			_line(Vector2(0, -10), Vector2(0, 12), STEIN.darkened(0.45), 2)
			_box(-18, 20, 36, 7, STEIN.darkened(0.4))
		"cat_ausruhen":
			_box(-16, -3, 32, 6, HOLZ_DUNKEL)
			for s: float in [-1.0, 1.0]:
				_box(s * 16 - 5 + s * 3, -14, 10, 28, GRAU.darkened(0.3))
				_box(s * 27 - 3, -9, 6, 18, GRAU.darkened(0.1))
		"cat_spass":
			_line(Vector2(-16, 16), Vector2(16, 16), HOLZ_DUNKEL, 3)
			_circ(-16, -2, 8, FEUER.darkened(0.1))
			_circ(0, -16, 8, BLAU)
			_circ(16, -2, 8, TUERKIS.darkened(0.1))
			draw_arc(_p(Vector2(0, 0)), 18 * _k, PI * 1.1, PI * 1.9, 16, HOLZ_DUNKEL.lightened(0.2), maxf(1.0, 1.5 * _k))
		_:
			_box(-14, -12, 28, 24, Color(0.86, 0.7, 0.45))
			_frame(-14, -12, 28, 24, Color(0.5, 0.38, 0.22))

# --- Hilfen: Koordinaten in der 64er-Fläche, Mitte = (0, 0) ---------------------
func _p(v: Vector2) -> Vector2:
	return _c + v * _k

func _box(x: float, y: float, w: float, h: float, col: Color) -> void:
	draw_rect(Rect2(_p(Vector2(x, y)), Vector2(w, h) * _k), col)

func _frame(x: float, y: float, w: float, h: float, col: Color) -> void:
	draw_rect(Rect2(_p(Vector2(x, y)), Vector2(w, h) * _k), col, false, maxf(1.0, 2.0 * _k))

func _circ(x: float, y: float, r: float, col: Color) -> void:
	draw_circle(_p(Vector2(x, y)), r * _k, col)

func _line(a: Vector2, b: Vector2, col: Color, w: float) -> void:
	draw_line(_p(a), _p(b), col, maxf(1.0, w * _k))

func _poly(pts: Array, col: Color) -> void:
	var arr := PackedVector2Array()
	for v: Vector2 in pts:
		arr.append(_p(v))
	draw_colored_polygon(arr, col)

func _outline(pts: Array, col: Color) -> void:
	var arr := PackedVector2Array()
	for v: Vector2 in pts:
		arr.append(_p(v))
	arr.append(arr[0])
	draw_polyline(arr, col, maxf(1.0, 1.5 * _k))

func _ellipse(x: float, y: float, rx: float, ry: float, col: Color) -> void:
	var pts := []
	for i in 24:
		var a := TAU * i / 24.0
		pts.append(Vector2(x + cos(a) * rx, y + sin(a) * ry))
	_poly(pts, col)

## Pfeil von a nach b mit dreieckiger Spitze.
func _arrow(a: Vector2, b: Vector2, col: Color) -> void:
	var d := (b - a).normalized()
	var n := Vector2(-d.y, d.x)
	_line(a, b - d * 4, col, 2)
	_poly([b, b - d * 6 + n * 4, b - d * 6 - n * 4], col)

## Zahnrad mit n Zähnen (Außenradius r), heller Scheibe und dunkler Nabe.
func _gear(m: Vector2, r: float, n: int, col: Color) -> void:
	var pts := []
	var s := TAU / n
	for i in n:
		var a := s * i
		for f: float in [-0.3, -0.17, 0.17, 0.3]:
			pts.append(m + Vector2(cos(a + f * s), sin(a + f * s)) * (r * 0.74 if absf(f) > 0.2 else r))
	_poly(pts, col)
	_circ(m.x, m.y, r * 0.5, col.lightened(0.2))
	_circ(m.x, m.y, r * 0.2, col.darkened(0.4))

## Rad mit Ring, 6 Speichen, Nabe und 8 Töpfen am Rand.
func _wheel(m: Vector2, r: float, col: Color, pot: Color) -> void:
	for i in 6:
		var a := TAU * i / 6.0
		_line(m, m + Vector2(cos(a), sin(a)) * r, col, 2.5)
	draw_arc(_p(m), r * _k, 0, TAU, 32, col, maxf(1.5, 3.0 * _k))
	_circ(m.x, m.y, 3.5, col.darkened(0.3))
	for i in 8:
		var a := TAU * (i + 0.5) / 8.0
		var q := m + Vector2(cos(a), sin(a)) * r
		_circ(q.x, q.y, 3.5, pot)
