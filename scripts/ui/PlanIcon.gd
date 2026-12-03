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

## Pläne mit eigenem Bild (alle anderen bekommen in den Karten keins).
const PLANS := ["rack", "fan", "hopper", "lehmhaufen", "schlammrad", "tonschoepfer", "blasebalg", "brennofen", "sonnenobelisk",
	"polierstein", "polierrad", "schreiberbank", "glasurofen", "druckpresse",
	"siebschale", "goldtiegel", "goldtruhe", "wiegesieb"]

## Reiter mit eigenem Symbol (0.9.15), gezeichnet unter dem Schlüssel "cat_<id>".
const CATS := ["recent", "ton", "transport", "foerder", "antrieb", "veredeln", "gold", "pyramide", "monumente", "ausruhen", "spass"]

var plan := ""
var _c := Vector2.ZERO
var _k := 1.0

static func has_icon(id: String) -> bool:
	return id in PLANS

static func has_cat_icon(cat: String) -> bool:
	return cat in CATS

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
