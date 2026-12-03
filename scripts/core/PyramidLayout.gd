class_name PyramidLayout
extends RefCounted
## Reine Geometrie der Stufenpyramide.
## Ebene L (0-basiert) ist ein Quadrat mit Seitenlänge 2*(layers-L)-1 Ziegeln.
## Jede Ebene ist gegenüber der darunterliegenden um einen Ziegel nach innen versetzt.
## Klassisch (26 Ebenen): 51² + 49² + ... + 1² = 23.426 Ziegel.

var layers: int
var total: int = 0
var offsets := PackedInt32Array()
var base_side: int
var center := Vector3.ZERO

func _init(layer_count: int = Cfg.LAYERS_CLASSIC) -> void:
	layers = layer_count
	base_side = 2 * layers - 1
	# Größere Pyramiden werden vom Nilufer weg verschoben, damit Start-Werkplatz frei bleibt.
	center = Cfg.PYRAMID_CENTER + Vector3(0, 0, maxf(0.0, (base_side * Cfg.BRICK) * 0.5 - 63.75))
	var acc := 0
	for l in layers:
		offsets.append(acc)
		var s := side(l)
		acc += s * s
	total = acc

func side(l: int) -> int:
	return 2 * (layers - l) - 1

func layer_size(l: int) -> int:
	var s := side(l)
	return s * s

func cell_id(l: int, x: int, z: int) -> int:
	return offsets[l] + z * side(l) + x

func is_valid(l: int, x: int, z: int) -> bool:
	if l < 0 or l >= layers:
		return false
	var s := side(l)
	return x >= 0 and z >= 0 and x < s and z < s

## Liefert Vector3i(layer, x, z) für eine Zell-ID.
func decode(id: int) -> Vector3i:
	var lo := 0
	var hi := layers - 1
	while lo < hi:
		var mid := (lo + hi + 1) >> 1
		if offsets[mid] <= id:
			lo = mid
		else:
			hi = mid - 1
	var s := side(lo)
	var local := id - offsets[lo]
	return Vector3i(lo, local % s, local / s)

## Mittelpunkt des Ziegels in Weltkoordinaten.
func cell_center(l: int, x: int, z: int) -> Vector3:
	var half := (base_side - 1) * 0.5
	var gx := float(x + l) - half
	var gz := float(z + l) - half
	return center + Vector3(gx * Cfg.BRICK, l * Cfg.BRICK + Cfg.BRICK * 0.5, gz * Cfg.BRICK)

func id_center(id: int) -> Vector3:
	var c := decode(id)
	return cell_center(c.x, c.y, c.z)

## Zelle, die einen Weltpunkt enthält, oder -1. inward: siehe unten (Zielen auf die Oberseite am Stufenrand).
func world_to_cell(p: Vector3, inward := false) -> int:
	var rel := p - center
	var l := int(floor(rel.y / Cfg.BRICK))
	if l < 0 or l >= layers:
		return -1
	var half := (base_side - 1) * 0.5
	var gx := int(round(rel.x / Cfg.BRICK + half))
	var gz := int(round(rel.z / Cfg.BRICK + half))
	var x := gx - l
	var z := gz - l
	if inward and l > 0:
		# 0.9.11: Oberseite eines Randziegels → die Ebene darüber beginnt einen Ziegel weiter innen.
		# Statt „kein Ziel“ rastet der Ziegel dort ein (nur, wenn er höchstens einen Ziegel übersteht).
		var s := side(l)
		if x >= -1 and x <= s and z >= -1 and z <= s:
			x = clampi(x, 0, s - 1)
			z = clampi(z, 0, s - 1)
	if not is_valid(l, x, z):
		return -1
	return cell_id(l, x, z)

## Eine Zelle ist gestützt, wenn sie auf dem Boden liegt oder der Ziegel darunter gesetzt ist.
func is_supported(placed: PackedByteArray, id: int) -> bool:
	var c := decode(id)
	if c.x == 0:
		return true
	return placed[cell_id(c.x - 1, c.y + 1, c.z + 1)] != 0

## Wert einer Schicht für die Münzberechnung [V].
func layer_value(l: int) -> int:
	return Cfg.layer_value(l, layers)

func height_m() -> float:
	return layers * Cfg.BRICK
