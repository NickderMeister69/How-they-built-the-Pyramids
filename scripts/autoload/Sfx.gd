extends Node
## Prozedural erzeugte Soundeffekte (keine fremden Audiodateien nötig).

const RATE := 22050
var _streams := {}
var _pool: Array[AudioStreamPlayer] = []

func _ready() -> void:
	_streams["scoop"] = _make(0.18, func(t, d): return _noise() * _env(t, d, 0.01) * 0.5 * (1.0 - t / d))
	_streams["pour"] = _make(0.4, func(t, d): return _noise() * 0.35 * sin(PI * t / d) * (0.6 + 0.4 * sin(t * 90.0)))
	_streams["place"] = _make(0.22, func(t, d): return (sin(TAU * (90.0 - t * 150.0) * t) * 0.9 + _noise() * 0.25) * exp(-t * 18.0))
	_streams["coin"] = _make(0.35, func(t, d): return (sin(TAU * 1320.0 * t) * 0.5 + sin(TAU * 1980.0 * t) * 0.3) * exp(-t * 9.0) * (0.0 if t < 0.0 else 1.0))
	_streams["throw"] = _make(0.25, func(t, d): return _noise() * 0.3 * sin(PI * t / d))
	# Antrieb und Bänder (A-002, von OpenCode begonnen, von Claude fertiggestellt)
	_streams["crank"] = _make(0.35, func(t, d): return _crank(t) * _env(t, d, 0.02) * _fade(t, d, 0.05))
	_streams["gear"] = _make(0.15, func(t, d): return _gear(t) * _fade(t, d, 0.03))
	_streams["belt"] = _make(0.5, func(t, d): return _belt(t) * _env(t, d, 0.05) * _fade(t, d, 0.1))
	_streams["water"] = _make(0.8, func(t, d): return _water(t) * _env(t, d, 0.08) * _fade(t, d, 0.12))
	_streams["kiln"] = _make(0.7, func(t, d): return _kiln(t) * _env(t, d, 0.05) * _fade(t, d, 0.12))
	_streams["thud"] = _make(0.18, func(t, d): return (sin(TAU * 70.0 * t) + _noise() * 0.4) * exp(-t * 22.0) * 0.8)
	_streams["click"] = _make(0.05, func(t, d): return sin(TAU * 900.0 * t) * exp(-t * 80.0) * 0.4)
	_streams["buy"] = _make(0.3, func(t, d): return sin(TAU * (660.0 if t < 0.12 else 990.0) * t) * exp(-t * 6.0) * 0.4)
	_streams["error"] = _make(0.2, func(t, d): return sign(sin(TAU * 140.0 * t)) * 0.15 * (1.0 - t / d))
	_streams["ready"] = _make(0.25, func(t, d): return sin(TAU * 520.0 * t) * exp(-t * 10.0) * 0.4)
	# Peitschenknall: kurzer, scharfer Rauschimpuls mit Pfeifen davor
	_streams["whip"] = _make(0.32, func(t, d): return _whip(t) * _fade(t, d, 0.05))
	# Horn des Pharaos: tiefer Blechton mit Vibrato; Bastet: Schnurren (tiefes, pulsierendes Rauschen)
	_streams["horn"] = _make(1.6, func(t, d): return _horn(t) * _env(t, d, 0.12) * _fade(t, d, 0.35))
	_streams["drum"] = _make(0.5, func(t, d): return (sin(TAU * (180.0 - 120.0 * t) * t) * exp(-t * 9.0) + sin(TAU * 95.0 * maxf(0.0, t - 0.18)) * exp(-maxf(0.0, t - 0.18) * 14.0) * float(t > 0.18)) * 0.6)
	_streams["purr"] = _make(1.2, func(t, d): return (sin(TAU * 26.0 * t) * 0.5 + 0.5) * (_noise() * 0.35 + sin(TAU * 55.0 * t) * 0.3) * _fade(t, d, 0.2))
	# Brabbel-Silben für Zurufe (tiefer = Aufseher, höher = Shabti)
	for k in 6:
		_streams["syl%d" % k] = _make(0.11, func(t, d): return _syl(t, d, k))
	for i in 8:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_pool.append(p)

func _horn(t: float) -> float:
	var f := 110.0 * (1.0 + 0.012 * sin(TAU * 5.5 * t))
	var v := 0.0
	for h in range(1, 7):
		v += sin(TAU * f * h * t) / h
	return clampf(v * 0.45, -0.8, 0.8)

func _noise() -> float:
	return randf() * 2.0 - 1.0

func _env(t: float, d: float, attack: float) -> float:
	return minf(t / attack, 1.0)

## Ausblenden zum Ende, damit nichts knackt.
func _fade(t: float, d: float, release: float) -> float:
	return clampf((d - t) / release, 0.0, 1.0)

## Holzknarzen: gefiltertes Rauschen mit langsamem Reiben (Spitze ≤ 0,45).
var _crank_lp := 0.0
func _crank(t: float) -> float:
	_crank_lp = lerpf(_crank_lp, _noise(), 0.15)
	return _crank_lp * 1.6 * (0.55 + 0.45 * sin(TAU * 11.0 * t)) * 0.28 / 0.5

## Zahnrad-Klackern: drei kurze Klicks bei 0 / 0,05 / 0,10 s (Spitze ≤ 0,5).
func _gear(t: float) -> float:
	var v := 0.0
	for c in [0.0, 0.05, 0.10]:
		var x: float = t - c
		if x >= 0.0 and x < 0.04:
			v += (sin(TAU * 1250.0 * x) * 0.6 + _noise() * 0.4) * exp(-x * 120.0) * 0.5
	return v

## Holzband: leises Rumpeln (Spitze ≤ 0,3).
var _belt_lp := 0.0
func _belt(t: float) -> float:
	_belt_lp = lerpf(_belt_lp, _noise(), 0.08)
	return _belt_lp * 2.0 * 0.4 * (0.8 + 0.2 * sin(TAU * 6.0 * t))

## Plätschern: leises Rauschen und fünf kurze „Blubb“-Töne (Spitze ≤ 0,5).
func _water(t: float) -> float:
	var v := _noise() * 0.12
	var blips := [[0.06, 520.0], [0.19, 380.0], [0.33, 690.0], [0.47, 450.0], [0.6, 600.0]]
	for b in blips:
		var x: float = t - float(b[0])
		if x >= 0.0 and x < 0.05:
			v += sin(TAU * (float(b[1]) + 900.0 * x) * x) * exp(-x * 70.0) * 0.38
	return v

## Feuer-Bollern: Rauschen plus tiefes, langsam schwankendes Bollern um 90 Hz (Spitze ≤ 0,55).
func _kiln(t: float) -> float:
	var swell := 0.6 + 0.4 * sin(TAU * 3.0 * t)
	return _noise() * 0.2 + sin(TAU * 90.0 * t) * 0.3 * swell

## Peitsche: Zischen (0–0,2 s), dann Knall bei 0,2 s (Spitze ≤ 0,85).
func _whip(t: float) -> float:
	var v := 0.0
	if t < 0.2:
		v = _noise() * 0.18 * (t / 0.2)
	var x := t - 0.2
	if x >= 0.0:
		v += (_noise() * 0.7 + sin(TAU * 1900.0 * x) * 0.25) * exp(-x * 55.0)
	return v

## Eine Silbe: Grundton mit zwei Obertönen (wie ein Vokal), weich ein- und ausgeblendet.
func _syl(t: float, d: float, k: int) -> float:
	var f0: float = [150.0, 170.0, 135.0, 190.0, 160.0, 145.0][k]
	var vow: float = [2.0, 3.0, 2.5, 3.5, 2.2, 2.8][k]
	var e := sin(PI * t / d)
	return (sin(TAU * f0 * t) * 0.5 + sin(TAU * f0 * vow * t) * 0.25 + sin(TAU * f0 * 2.0 * t) * 0.15) * e * 0.6

## Brabbel-Stimme: so viele Silben wie die Zeile lang ist (max. 9), räumlich.
func play_voice(pos: Vector3, parent: Node, chars: int, high: bool) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var n := clampi(chars / 4, 2, 9)
	var base := randf_range(1.35, 1.6) if high else randf_range(0.9, 1.05)
	for i in n:
		var p := AudioStreamPlayer3D.new()
		p.stream = _streams["syl%d" % (randi() % 6)]
		p.pitch_scale = base * randf_range(0.92, 1.1)
		p.max_distance = 30.0
		p.unit_size = 4.0
		parent.add_child(p)
		p.global_position = pos
		p.finished.connect(p.queue_free)
		get_tree().create_timer(i * 0.1).timeout.connect(func(): if is_instance_valid(p): p.play())

func _make(duration: float, fn: Callable) -> AudioStreamWAV:
	var n := int(duration * RATE)
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in n:
		var t := float(i) / RATE
		var v := clampf(float(fn.call(t, duration)), -1.0, 1.0)
		data.encode_s16(i * 2, int(v * 32000.0))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = RATE
	s.stereo = false
	s.data = data
	return s

func play(name: String, pitch_var := 0.08) -> void:
	if not _streams.has(name):
		return
	for p in _pool:
		if not p.playing:
			p.stream = _streams[name]
			p.pitch_scale = 1.0 + randf_range(-pitch_var, pitch_var)
			p.play()
			return

## Räumlicher Sound an einer Weltposition.
func play_at(name: String, pos: Vector3, parent: Node) -> void:
	if not _streams.has(name) or parent == null or not parent.is_inside_tree():
		return
	var p := AudioStreamPlayer3D.new()
	p.stream = _streams[name]
	p.pitch_scale = 1.0 + randf_range(-0.08, 0.08)
	p.max_distance = 40.0
	parent.add_child(p)
	p.global_position = pos
	p.finished.connect(p.queue_free)
	p.play()
