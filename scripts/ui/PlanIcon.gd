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

## Pläne mit eigenem Bild (alle anderen bekommen in den Karten keins).
const PLANS := ["rack", "fan", "hopper", "lehmhaufen", "schlammrad", "tonschoepfer", "blasebalg", "brennofen", "sonnenobelisk"]

var plan := ""
var _c := Vector2.ZERO
var _k := 1.0

static func has_icon(id: String) -> bool:
	return id in PLANS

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
