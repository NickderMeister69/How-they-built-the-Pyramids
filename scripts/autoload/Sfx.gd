extends Node
## Prozedural erzeugte Soundeffekte (keine fremden Audiodateien nötig).
## 0.9.3: weicher klingende Neufassung – gefiltertes statt rohes Rauschen, Glocken- statt Piepstöne,
## automatisches Ein-/Ausblenden gegen Knacken und einheitliche Pegel (jeder Sound wird auf PEAK normiert).
## 0.9.9: noch weicher (Wunsch von Nick) – längeres Einblenden (ATTACK), Tiefpass gegen harte Höhen (SOFT),
## leisere Pegel bei Schlaggeräuschen und neue, dunklere Schritte im Sand.
## Effekte laufen über den Bus „SFX“, Brabbel-Stimmen über „Stimmen“ (Lautstärke in den Einstellungen → Audio).

const RATE := 22050
const BUS_SFX := "SFX"
const BUS_VOICE := "Stimmen"
const BUS_MUSIC := "Musik"            # 0.9.72: Hintergrundmusik (MusicGen), eigener Regler
const MUSIC_SEED := 1972
var _music: AudioStreamPlayer
var _music_thread: Thread
## Zielpegel je Sound (0–1). Häufige Sounds (Schritte, Klicks) bewusst leise.
const PEAK := {
	"scoop": 0.36, "pour": 0.30, "place": 0.40, "coin": 0.28, "throw": 0.26,
	"crank": 0.26, "gear": 0.22, "belt": 0.20, "water": 0.28, "kiln": 0.26,
	"thud": 0.36, "step": 0.09, "click": 0.16, "buy": 0.32, "error": 0.28, "ready": 0.28,
	"whip": 0.38, "horn": 0.40, "gong": 0.30, "drum": 0.40, "purr": 0.28, "burp": 0.26,
}
## Einblendzeit in Sekunden (länger = weicherer Anschlag). Standard 8 ms.
const ATTACK := {"purr": 0.04, "step": 0.025, "place": 0.012, "thud": 0.014, "drum": 0.010, "scoop": 0.012, "click": 0.015, "gear": 0.010, "coin": 0.012, "buy": 0.012, "ready": 0.012}
## Tiefpass nach dem Erzeugen (0–1, kleiner = dunkler/weicher). Standard 0,5 ≈ 2,4 kHz.
const SOFT := {"step": 0.14, "thud": 0.25, "place": 0.3, "drum": 0.35, "coin": 0.6, "buy": 0.6, "ready": 0.6, "click": 0.4, "whip": 0.4, "burp": 0.3}
var _streams := {}
var _pool: Array[AudioStreamPlayer] = []
var _lp := 0.0
var _lp2 := 0.0
## Eigener Zufall mit festem Startwert: Die Klänge sind bei jedem Start gleich (Tests schwanken nicht, 0.9.10).
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	ensure_buses()
	_build_all()
	for i in 8:
		var p := AudioStreamPlayer.new()
		p.bus = BUS_SFX
		add_child(p)
		_pool.append(p)
	# Musik: Berechnung dauert einige Sekunden, darum im Hintergrund; ohne Bildschirm (Tests) gar nicht
	if DisplayServer.get_name() != "headless":
		_music = AudioStreamPlayer.new()
		_music.bus = BUS_MUSIC
		add_child(_music)
		_music_thread = Thread.new()
		_music_thread.start(_music_build)

func _music_build() -> void:
	_music_ready.call_deferred(MusicGen.render(MUSIC_SEED))

func _music_ready(buf: PackedFloat32Array) -> void:
	_music_thread.wait_to_finish()
	_music_thread = null
	var data := PackedByteArray()
	data.resize(buf.size() * 2)
	for i in buf.size():
		data.encode_s16(i * 2, int(clampf(buf[i], -1.0, 1.0) * 32000.0))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = MusicGen.RATE
	s.stereo = false
	s.data = data
	s.loop_mode = AudioStreamWAV.LOOP_FORWARD
	s.loop_begin = 0
	s.loop_end = buf.size()
	_music.stream = s
	_music.play()

func _exit_tree() -> void:
	if _music_thread != null and _music_thread.is_started():
		_music_thread.wait_to_finish()

## Legt die Busse „SFX“, „Stimmen“ und „Musik“ unter Master an (einmalig).
static func ensure_buses() -> void:
	for b in [BUS_SFX, BUS_VOICE, BUS_MUSIC]:
		if AudioServer.get_bus_index(b) < 0:
			AudioServer.add_bus()
			var i := AudioServer.bus_count - 1
			AudioServer.set_bus_name(i, b)
			AudioServer.set_bus_send(i, "Master")

func _build_all() -> void:
	_rng.seed = 20261203
	# Lehm schöpfen: nasses Schmatzen (gefiltertes Rauschen + fallender tiefer Ton)
	_add("scoop", 0.24, func(t, d): return _lpn(0.22) * exp(-t * 13.0) + _sweep(t, 300.0, 110.0, d) * 0.6 * exp(-t * 18.0))
	# Gießen: weiches Gluckern
	_add("pour", 0.5, func(t, d): return _lpn(0.12) * sin(PI * t / d) * (0.65 + 0.35 * sin(TAU * 13.0 * t)) + sin(TAU * (380.0 + 160.0 * sin(TAU * 6.0 * t)) * t) * 0.18 * sin(PI * t / d))
	# Ziegel setzen: hölzern-steinernes „Tock“ mit kurzem Nachklang
	_add("place", 0.2, func(t, d): return _sweep(t, 190.0, 120.0, d) * exp(-t * 26.0) + _lpn(0.35) * 0.5 * exp(-t * 45.0))
	# Münze: kleine Glocke (unharmonische Teiltöne klingen metallisch, nicht piepsig)
	_add("coin", 0.55, func(t, d): return _bell(t, 1046.0, 7.0))
	# Werfen: Luftzug (Rauschen, dessen Filter auf- und wieder zugeht)
	_add("throw", 0.3, func(t, d): return _lpn(0.04 + 0.3 * sin(PI * t / d)) * sin(PI * t / d))
	# Antrieb und Bänder
	_add("crank", 0.35, func(t, d): return _lpn(0.12) * (0.55 + 0.45 * sin(TAU * 11.0 * t)))
	_add("gear", 0.16, func(t, d): return _gear(t))
	_add("belt", 0.5, func(t, d): return _lpn(0.06) * (0.8 + 0.2 * sin(TAU * 6.0 * t)))
	_add("water", 0.8, func(t, d): return _water(t))
	_add("kiln", 0.7, func(t, d): return _lpn(0.08) * (0.6 + 0.4 * sin(TAU * 3.0 * t)) + _crackle(0.004))
	# dumpfer Aufprall (Ziegel fällt, Karren beladen)
	_add("thud", 0.2, func(t, d): return sin(TAU * 75.0 * t) * exp(-t * 20.0) + _lpn(0.18) * 0.6 * exp(-t * 30.0))
	# Schritt im Sand: weiches, dunkles Rascheln ohne harten Anschlag (0.9.9)
	_add("step", 0.16, func(t, d): return _lpn(0.05) * sin(PI * minf(t / d, 1.0)) * exp(-t * 14.0) + sin(TAU * 70.0 * t) * 0.12 * sin(PI * t / d))
	# Menü-Klick: leiser Holz-Tick
	_add("click", 0.08, func(t, d): return sin(TAU * 900.0 * t) * exp(-t * 55.0) + _lpn(0.3) * 0.2 * exp(-t * 80.0))
	# Kaufen: zwei Glockentöne aufwärts (E5 → H5)
	_add("buy", 0.6, func(t, d): return _bell(t, 659.0, 7.0) + _bell(t - 0.11, 988.0, 7.0) * float(t >= 0.11))
	# Fehler: zwei weiche, tiefe Töne abwärts statt Schnarren
	_add("error", 0.34, func(t, d): return _soft(t, 330.0, 16.0) + _soft(t - 0.13, 247.0, 14.0) * float(t >= 0.13))
	# fertig (Ziegel getrocknet o. Ä.): heller Einzelton
	_add("ready", 0.4, func(t, d): return _bell(t, 880.0, 9.0))
	# Markt-Gong (0.9.35): tiefer, schwebender Metallton mit langem Nachhall
	_add("gong", 1.8, func(t, d): return (_bell(t, 196.0, 1.6) + _bell(t, 203.0, 1.9) * 0.6) * clampf((d - t) / 0.5, 0.0, 1.0))
	# Peitsche: Zischen, dann Knall
	_add("whip", 0.32, func(t, d): return _whip(t))
	# Weckhorn: warmer, tiefer Blechton mit Vibrato, langsam ein- und ausgeblendet
	_add("horn", 1.6, func(t, d): return _horn(t) * minf(t / 0.15, 1.0) * clampf((d - t) / 0.4, 0.0, 1.0))
	# Tanztrommel: zwei Schläge
	_add("drum", 0.5, func(t, d): return _sweep(t, 180.0, 110.0, 0.3) * exp(-t * 9.0) + sin(TAU * 95.0 * maxf(0.0, t - 0.18)) * exp(-maxf(0.0, t - 0.18) * 14.0) * float(t > 0.18))
	# Miu (Tempelkatze): Schnurren
	_add("purr", 1.2, func(t, d): return (sin(TAU * 26.0 * t) * 0.5 + 0.5) * (_lpn(0.1) + sin(TAU * 55.0 * t) * 0.4))
	# Rülpser nach der Perlbrause (0.9.18): tiefer, rauer Ton, der leicht absinkt und flattert
	_add("burp", 0.45, func(t, d): return (_sweep(t, 120.0, 85.0, d) * (0.6 + 0.4 * sin(TAU * 28.0 * t)) + _lpn(0.08) * 0.5) * sin(PI * t / d))
	# Brabbel-Silben für Zurufe (tiefer = Aufseher, höher = Shabti)
	for k in 6:
		_streams["syl%d" % k] = _make(0.11, func(t, d): return _syl(t, d, k), 0.32)

func _add(name: String, duration: float, fn: Callable) -> void:
	_lp = 0.0   # Filter nicht vom vorigen Klang erben
	_lp2 = 0.0
	_streams[name] = _make(duration, fn, float(PEAK.get(name, 0.3)), float(ATTACK.get(name, 0.008)), float(SOFT.get(name, 0.5)))

# --- Bausteine -------------------------------------------------------------------

func _noise() -> float:
	return _rng.randf() * 2.0 - 1.0

## Tiefpass-gefiltertes Rauschen: a klein = dunkel/weich, a groß = hell. Pegel wird später normiert.
func _lpn(a: float) -> float:
	_lp = lerpf(_lp, _noise(), clampf(a, 0.001, 1.0))
	return _lp

## Zweiter, unabhängiger Filter (für Knistern o. Ä.).
func _crackle(p: float) -> float:
	_lp2 = lerpf(_lp2, (_noise() if _rng.randf() < p else 0.0) * 3.0, 0.5)
	return _lp2

## Sinus, dessen Tonhöhe in d Sekunden von f0 nach f1 gleitet (phasenrichtig).
func _sweep(t: float, f0: float, f1: float, d: float) -> float:
	var k := (f1 - f0) / maxf(d, 0.001)
	return sin(TAU * (f0 * t + 0.5 * k * t * t))

## Glocke: Grundton plus unharmonische Teiltöne, die schneller verklingen; 2 ms Anschlag.
func _bell(t: float, f: float, decay: float) -> float:
	if t < 0.0:
		return 0.0
	var a := minf(t / 0.002, 1.0)
	return a * exp(-t * decay) * (sin(TAU * f * t) + 0.45 * sin(TAU * f * 2.76 * t) * exp(-t * 6.0) + 0.2 * sin(TAU * f * 5.4 * t) * exp(-t * 12.0))

## Weicher Ton (Sinus + etwas Oktave), kurz angeschlagen.
func _soft(t: float, f: float, decay: float) -> float:
	if t < 0.0:
		return 0.0
	return minf(t / 0.01, 1.0) * exp(-t * decay) * (sin(TAU * f * t) + 0.25 * sin(TAU * f * 2.0 * t))

## Zahnrad: drei gedämpfte Holzklicks.
func _gear(t: float) -> float:
	var v := 0.0
	for c in [0.0, 0.05, 0.10]:
		var x: float = t - c
		if x >= 0.0 and x < 0.05:
			v += (sin(TAU * 700.0 * x) * 0.7 + _lpn(0.3) * 0.3) * exp(-x * 90.0)
	return v

## Plätschern: leises Rauschen und fünf kurze „Blubb“-Töne.
func _water(t: float) -> float:
	var v := _lpn(0.15) * 0.35
	for b in [[0.06, 520.0], [0.19, 380.0], [0.33, 690.0], [0.47, 450.0], [0.6, 600.0]]:
		var x: float = t - float(b[0])
		if x >= 0.0 and x < 0.06:
			v += sin(TAU * (float(b[1]) + 700.0 * x) * x) * exp(-x * 60.0)
	return v

## Peitsche: Zischen (0–0,2 s), dann Knall bei 0,2 s.
func _whip(t: float) -> float:
	var v := 0.0
	if t < 0.2:
		v = _lpn(0.5) * 0.25 * (t / 0.2)
	var x := t - 0.2
	if x >= 0.0:
		v += (_lpn(0.7) + sin(TAU * 1500.0 * x) * 0.2) * exp(-x * 50.0)
	return v

func _horn(t: float) -> float:
	var f := 98.0 * (1.0 + 0.01 * sin(TAU * 5.0 * t))
	var v := 0.0
	for h in range(1, 6):
		v += sin(TAU * f * h * t) / pow(h, 1.5)
	return v

## Eine Silbe: Grundton mit zwei Obertönen (wie ein Vokal), weich ein- und ausgeblendet.
func _syl(t: float, d: float, k: int) -> float:
	var f0: float = [150.0, 170.0, 135.0, 190.0, 160.0, 145.0][k]
	var vow: float = [2.0, 3.0, 2.5, 3.5, 2.2, 2.8][k]
	var e := sin(PI * t / d)
	return (sin(TAU * f0 * t) * 0.5 + sin(TAU * f0 * vow * t) * 0.25 + sin(TAU * f0 * 2.0 * t) * 0.15) * e

## Erzeugt den Klang, blendet weich ein (attack, Sinus-Kurve) und 30 ms aus, glättet ihn mit einem
## Tiefpass (soft: 1 = aus) und normiert auf peak.
func _make(duration: float, fn: Callable, peak := 0.3, attack := 0.008, soft := 0.5) -> AudioStreamWAV:
	_lp = 0.0
	_lp2 = 0.0
	var n := int(duration * RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var mx := 0.0
	var y := 0.0
	for i in n:
		var t := float(i) / RATE
		var v := float(fn.call(t, duration))
		var a := minf(t / maxf(attack, 0.001), 1.0)
		v *= (0.5 - 0.5 * cos(PI * a)) * clampf((duration - t) / 0.03, 0.0, 1.0)
		y = lerpf(y, v, clampf(soft, 0.01, 1.0))
		buf[i] = y
		mx = maxf(mx, absf(y))
	var g := peak / mx if mx > 0.0 else 0.0
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in n:
		data.encode_s16(i * 2, int(clampf(buf[i] * g, -1.0, 1.0) * 32000.0))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = RATE
	s.stereo = false
	s.data = data
	return s

# --- Abspielen -------------------------------------------------------------------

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
	p.bus = BUS_SFX
	p.pitch_scale = 1.0 + randf_range(-0.08, 0.08)
	p.max_distance = 40.0
	parent.add_child(p)
	p.global_position = pos
	p.finished.connect(p.queue_free)
	p.play()

## Brabbel-Stimme: so viele Silben wie die Zeile lang ist (max. 9), räumlich.
func play_voice(pos: Vector3, parent: Node, chars: int, high: bool) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var n := clampi(chars / 4, 2, 9)
	var base := randf_range(1.35, 1.6) if high else randf_range(0.9, 1.05)
	for i in n:
		var p := AudioStreamPlayer3D.new()
		p.stream = _streams["syl%d" % (randi() % 6)]
		p.bus = BUS_VOICE
		p.pitch_scale = base * randf_range(0.92, 1.1)
		p.max_distance = 30.0
		p.unit_size = 4.0
		parent.add_child(p)
		p.global_position = pos
		p.finished.connect(p.queue_free)
		get_tree().create_timer(i * 0.1).timeout.connect(func(): if is_instance_valid(p): p.play())

## Alle Sounds als WAV-Dateien speichern (zum Probehören), z. B. nach build/sounds.
func export_wavs(dir: String) -> int:
	DirAccess.make_dir_recursive_absolute(dir)
	var n := 0
	for k in _streams:
		if (_streams[k] as AudioStreamWAV).save_to_wav(dir.path_join(k + ".wav")) == OK:
			n += 1
	return n

## Höchster Pegel eines Sounds (0–1), für Tests.
func peak_of(name: String) -> float:
	var d: PackedByteArray = (_streams[name] as AudioStreamWAV).data
	var mx := 0
	for i in range(0, d.size(), 2):
		mx = maxi(mx, absi(d.decode_s16(i)))
	return mx / 32000.0
