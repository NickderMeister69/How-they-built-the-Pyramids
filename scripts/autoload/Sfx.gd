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
	_streams["thud"] = _make(0.18, func(t, d): return (sin(TAU * 70.0 * t) + _noise() * 0.4) * exp(-t * 22.0) * 0.8)
	_streams["click"] = _make(0.05, func(t, d): return sin(TAU * 900.0 * t) * exp(-t * 80.0) * 0.4)
	_streams["buy"] = _make(0.3, func(t, d): return sin(TAU * (660.0 if t < 0.12 else 990.0) * t) * exp(-t * 6.0) * 0.4)
	_streams["error"] = _make(0.2, func(t, d): return sign(sin(TAU * 140.0 * t)) * 0.15 * (1.0 - t / d))
	_streams["ready"] = _make(0.25, func(t, d): return sin(TAU * 520.0 * t) * exp(-t * 10.0) * 0.4)
	for i in 8:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_pool.append(p)

func _noise() -> float:
	return randf() * 2.0 - 1.0

func _env(t: float, d: float, attack: float) -> float:
	return minf(t / attack, 1.0)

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
