class_name MusicGen
## Hintergrundmusik, komplett berechnet (0.9.72): ruhiger Loop aus Grundton-Bordun, gezupfter Melodie
## in Hijaz-Tonleiter auf D und leiser Rahmentrommel. Eigene Komposition, keine fremden Dateien.
## Im Original gibt es Musik, sie ist aber nicht ausgewertet – Stil und Werte sind eigene Wahl [A].
## Reine Logik ohne Nodes und Autoloads: Sfx.gd macht daraus einen AudioStreamWAV.

const RATE := 22050
const BPM := 72.0
const BARS := 16                      # 16 Takte à 4 Schläge ≈ 53 s, dann beginnt der Loop von vorn
const ROOT_HZ := 146.832              # D3
const HIJAZ := [0, 1, 4, 5, 7, 8, 10] # Halbtöne der Tonleiter (D Es Fis G A B C)
const PEAK := 0.5                     # Zielpegel; die eigentliche Lautstärke regelt der Bus „Musik“
## Rhythmusmuster je Takt in Schlägen; negative Werte sind Pausen.
const PATTERNS := [[1.0, 1.0, 1.0, 1.0], [2.0, 1.0, 1.0], [1.5, 0.5, 2.0], [1.0, 0.5, 0.5, 2.0], [3.0, -1.0], [1.0, 1.0, 2.0]]
## Trommel je Takt (Schlag, tief?): dum – tek – tek – dum – tek
const DRUM := [[0.0, true], [0.5, false], [1.5, false], [2.0, true], [3.0, false]]

static func beat_len() -> float:
	return 60.0 / BPM

static func loop_len(bars := BARS) -> float:
	return bars * 4 * beat_len()

## Halbtöne über D3 für eine Tonleiterstufe (0 = D3, 7 = D4, …).
static func semitone(deg: int) -> int:
	return 12 * int(floor(deg / 7.0)) + int(HIJAZ[posmod(deg, 7)])

static func freq(deg: int) -> float:
	return ROOT_HZ * pow(2.0, semitone(deg) / 12.0)

## Melodie als Liste {b: Startschlag, d: Dauer in Schlägen, deg: Stufe, v: Lautstärke}.
## Aufbau A B A' B': die zweite Hälfte wiederholt die erste leicht verändert; der letzte Takt endet auf dem Grundton.
static func melody(seed: int, bars := BARS) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var half := maxi(bars / 2, 1)
	var first := []
	var deg := 4                       # Start auf A3
	for bar in half:
		var pat: Array = PATTERNS[rng.randi() % PATTERNS.size()]
		var b := float(bar * 4)
		for step in pat:
			var d := absf(float(step))
			if float(step) > 0.0 and rng.randf() > 0.12:
				deg = clampi(deg + [-2, -1, -1, 1, 1, 2, 0][rng.randi() % 7], 0, 11)
				first.append({"b": b, "d": d, "deg": deg, "v": rng.randf_range(0.7, 1.0)})
			b += d
	var out := first.duplicate(true)
	for n in first:   # zweite Hälfte: gleiche Phrase, hier und da eine Stufe versetzt
		var m: Dictionary = (n as Dictionary).duplicate()
		m.b = float(m.b) + half * 4
		if rng.randf() < 0.3:
			m.deg = clampi(int(m.deg) + (1 if rng.randf() < 0.5 else -1), 0, 11)
		out.append(m)
	# Schluss: letzter Takt nur der Grundton, zwei Schläge lang, danach Ruhe bis zum Loop
	var last := float((bars - 1) * 4)
	out = out.filter(func(x): return float(x.b) < last)
	out.append({"b": last, "d": 2.0, "deg": 0 if bars > 1 else 7, "v": 0.9})
	return out

## Ganzen Loop berechnen (Mono, Werte -PEAK…PEAK). Was über das Ende hinausklingt, läuft am Anfang weiter,
## Bordun und Schwellen haben ganze Schwingungen je Loop – so springt nichts an der Nahtstelle.
static func render(seed: int, bars := BARS, rate := RATE) -> PackedFloat32Array:
	var n := int(round(loop_len(bars) * rate))
	var buf := PackedFloat32Array()
	buf.resize(n)
	var L := float(n) / rate
	# Bordun: D2 und A2, leicht anschwellend
	var fd: float = round(ROOT_HZ * 0.5 * L) / L
	var fa: float = round(ROOT_HZ * 0.75 * L) / L
	var fl := maxf(round(L / 13.0), 1.0) / L
	for i in n:
		var t := float(i) / rate
		var sw := 0.75 + 0.25 * sin(TAU * fl * t)
		buf[i] = sw * (0.16 * sin(TAU * fd * t) + 0.05 * sin(TAU * 2.0 * fd * t) + 0.09 * sin(TAU * fa * t))
	# Melodie: gezupfte Saite (4 Obertöne, höhere klingen schneller ab)
	var bl := beat_len()
	for note in melody(seed, bars):
		var f := freq(int(note.deg))
		var s0 := int(float(note.b) * bl * rate)
		var len := int(minf(float(note.d) * bl + 1.2, 3.0) * rate)
		for k in len:
			var t := float(k) / rate
			var v := 0.0
			for h in range(1, 5):
				v += sin(TAU * f * h * t) * exp(-t * (2.2 + 1.3 * h)) / pow(h, 1.5)
			buf[(s0 + k) % n] += 0.30 * float(note.v) * v * minf(t / 0.006, 1.0)
	# Trommel: tiefes „dum“ (fallender Sinus) und leises „tek“ (gefiltertes Rauschen)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed + 7
	for bar in bars:
		for hit in DRUM:
			var s0 := int((bar * 4 + float(hit[0])) * bl * rate)
			if hit[1]:
				var ph := 0.0
				for k in int(0.35 * rate):
					var t := float(k) / rate
					ph += TAU * (58.0 + 50.0 * exp(-t * 18.0)) / rate
					buf[(s0 + k) % n] += 0.22 * sin(ph) * exp(-t * 9.0) * minf(t / 0.004, 1.0)
			else:
				var y := 0.0
				for k in int(0.07 * rate):
					var t := float(k) / rate
					y = lerpf(y, rng.randf_range(-1.0, 1.0), 0.35)
					buf[(s0 + k) % n] += 0.07 * y * exp(-t * 55.0) * minf(t / 0.002, 1.0)
	var mx := 0.0
	for i in n:
		mx = maxf(mx, absf(buf[i]))
	var g := PEAK / mx if mx > 0.0 else 0.0
	for i in n:
		buf[i] *= g
	return buf
