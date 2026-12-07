class_name MachineSim
## Veredelungsmaschinen mit Eingang und Ausgang [V]: Polierrad (Shabti-Mannschaft, optional Welle),
## Glasurofen (polierte → glasierte Ziegel ×5), Druckerpresse (angetrieben, Lehmziegel → geschnitzt ×3).
## Bänder füllen den Eingang und leeren den Ausgang (BeltSim), Spieler legen mit Linksklick ein und nehmen heraus.

const _MATS_TEXT := "Plätze zum Knien vor dem gefüllten Monument. Wer hier betet, macht den Segen stärker."
const _MATS_OBELISK := {"name": "Gebetsmatten", "text": _MATS_TEXT, "levels": Cfg.MONUMENT_MATS, "costs": [300, 900], "fmt": "mats"}
const _MATS_ANUBIS := {"name": "Gebetsmatten", "text": _MATS_TEXT, "levels": Cfg.MONUMENT_MATS, "costs": [800, 2400], "fmt": "mats"}
const _MATS_TEMPEL := {"name": "Gebetsmatten", "text": _MATS_TEXT, "levels": Cfg.MONUMENT_MATS, "costs": [1500, 4500], "fmt": "mats"}
const _MATS_SPHINX := {"name": "Gebetsmatten", "text": _MATS_TEXT, "levels": Cfg.MONUMENT_MATS, "costs": [3000, 9000], "fmt": "mats"}
const _MATS_KOLOSS := {"name": "Gebetsmatten", "text": _MATS_TEXT, "levels": Cfg.MONUMENT_MATS, "costs": [6000, 18000], "fmt": "mats"}

const MACHINES := ["polierrad", "glasurofen", "druckpresse", "goldtiegel"]

## Hauptmaterial, das die Maschine annimmt (für Texte).
static func accepts(type: String) -> int:
	match type:
		"polierrad", "druckpresse", "goldtiegel": return Cfg.MAT_PLAIN
		"glasurofen": return Cfg.MAT_POLISHED
	return 0

## Alle Materialien, die die Maschine annimmt. Der Tiegel vergoldet jeden Ziegel außer goldenen [A].
static func accepts_mat(type: String, mat: int) -> bool:
	if type == "goldtiegel":
		return Cfg.base_of(mat) != Cfg.MAT_GOLD and mat != Cfg.MAT_NONE and mat != Cfg.MAT_CLAY
	return mat == accepts(type)

static func produces(type: String) -> int:
	match type:
		"polierrad": return Cfg.MAT_POLISHED
		"glasurofen": return Cfg.MAT_GLAZED
		"druckpresse": return Cfg.MAT_CARVED
		"goldtiegel": return Cfg.MAT_GOLD
	return 0

static func capacity(o: Dictionary) -> int:
	match str(o.type):
		"polierrad": return Cfg.POLIERRAD_BIN_BASE * int(Cfg.POLIERRAD_BIN[int(o.up.bin)])
		"glasurofen": return int(level_value(o, "charge"))
		"druckpresse": return Cfg.PRESSE_CAP
		"goldtiegel": return Cfg.TIEGEL_BIN_BASE * int(level_value(o, "bin"))
	return 0

## Platz im Ausgang. Nur der Glasurofen hat einen größeren Ausgang [V „Poliert 20 / 20 → glasiert 0 / 60“].
static func out_capacity(o: Dictionary) -> int:
	if str(o.type) == "glasurofen":
		return capacity(o) * Cfg.GLASUROFEN_OUT_MULT
	return capacity(o)

## Shabti-Plätze eines Arbeitsplatzes: mit Mannschafts-Upgrade die aktuelle Stufe, sonst fest.
static func slots(o: Dictionary) -> int:
	if UPGRADES.get(str(o.type), {}).has("crew"):
		return seats(o)
	return ShabtiSim.job_slots(str(o.type))

static func can_take(o: Dictionary, mat: int) -> bool:
	return MACHINES.has(o.type) and accepts_mat(o.type, mat) and (o.inp as Array).size() < capacity(o)

## Ziegel in den Eingang legen. true bei Erfolg.
static func put(o: Dictionary, mat: int) -> bool:
	if not can_take(o, mat):
		return false
	(o.inp as Array).append(mat)
	return true

## XP für einen Treffer im Trainings-Minispiel (combo 1..10): Bronzehanteln × Trainingsgewinn der Station [V].
static func train_xp(ws: WorldState, o: Dictionary, combo: int) -> int:
	return int(round(6 * clampi(combo, 1, 10) * ws.xp_mult() * float(level_value(o, "xp"))))

# --- Polierrad -----------------------------------------------------------------------
static func seats(o: Dictionary) -> int:
	if upgrade_levels(str(o.type), "crew").is_empty():
		return 0
	return int(level_value(o, "crew"))

## Beitrag eines Shabti: Fähigkeit macht ihn geschickter [A], dazu seine Eigenschaften [V] und die Stimmung am Platz.
static func shabti_factor(sh: Dictionary, type := "polierrad", crew: Array = []) -> float:
	var f := clampf(0.55 + 0.09 * int(sh.skl), 0.4, 1.4)
	f *= ShabtiSim.trait_mult(sh, type) * ShabtiSim.crew_mood(sh, crew)
	if type == "polierrad" and ShabtiSim.has_trait(sh, "meisterpolierer"):
		f *= 2.0
	if type in GoldSim.SIEVES and ShabtiSim.has_trait(sh, "goldwaescher"):
		f *= 2.0
	return f

## Mannschaft: stärkster Shabti voll, jeder weitere weniger [V „×1, +0,6, +0,4, …“]. Ergebnis als Faktor (1,38 = +138 %).
static func crew_bonus(ws: WorldState, oid: int) -> float:
	var fs := []
	var crew := PowerSim._shabti_at(ws, oid)
	crew = crew.slice(0, mini(crew.size(), seats(ws.objects[oid])))   # nur wer einen Platz hat
	for sh in crew:
		fs.append(shabti_factor(sh, str(ws.objects[oid].type), crew))
	fs.sort()
	fs.reverse()
	var b := 0.0
	for i in mini(fs.size(), Cfg.POLIERRAD_SEAT_WEIGHT.size()):
		b += float(fs[i]) * float(Cfg.POLIERRAD_SEAT_WEIGHT[i])
	return b

## Tempo des Polierrads: Mannschaft plus Wellenkraft.
static func polierrad_tempo(ws: WorldState, oid: int) -> float:
	return crew_bonus(ws, oid) + PowerSim.rpm_of(ws, oid) * Cfg.POLIERRAD_RPM_TEMPO

## Fayenceofen mit Welle [V vI]: 1 + U/min / 32, ab 32 U/min doppelt so schnell; ohne Welle ×1.
static func kiln_shaft_mult(rpm: float) -> float:
	return 1.0 + clampf(rpm, 0.0, Cfg.GLASUROFEN_RPM_FULL) / Cfg.GLASUROFEN_RPM_FULL

static func seconds_per_brick(ws: WorldState, oid: int) -> float:
	return _raw_spb(ws, oid) / ws.refine_mult()

static func _raw_spb(ws: WorldState, oid: int) -> float:
	var o: Dictionary = ws.objects[oid]
	match str(o.type):
		"polierrad":
			var t := polierrad_tempo(ws, oid)
			return INF if t <= 0.0 else float(Cfg.POLIERRAD_TIME[int(o.up.zeit)]) / t
		"glasurofen":
			# Mannschaft beschleunigt [A], der Ofen brennt aber auch allein
			var boon := Cfg.BOON_KILN_MULT if ws.boon_on("segen_ra") else 1.0
			return float(level_value(o, "zeit")) / (1.0 + crew_bonus(ws, oid)) / boon / kiln_shaft_mult(PowerSim.rpm_of(ws, oid))
		"druckpresse":
			var rpm := PowerSim.rpm_of(ws, oid)
			return INF if rpm <= 0.0 else Cfg.PRESSE_TIME_16 * 16.0 / rpm / float(level_value(o, "speed"))
	return INF

## Server-Schritt. Gibt geänderte Objekt-IDs zurück.
static func tick(ws: WorldState, dt: float) -> Array:
	var changed := []
	for oid in ws.objects:
		var o: Dictionary = ws.objects[oid]
		if not MACHINES.has(o.type) or o.type == "goldtiegel" or (o.inp as Array).is_empty():
			continue
		if (o.out as Array).size() >= out_capacity(o):
			continue   # Ausgang voll
		var spb := seconds_per_brick(ws, oid)
		if spb == INF:
			continue
		o.prog = float(o.prog) + dt / spb
		var made := false
		while float(o.prog) >= 1.0 and not (o.inp as Array).is_empty() and (o.out as Array).size() < out_capacity(o):
			o.prog = float(o.prog) - 1.0
			var src := int((o.inp as Array).pop_front())
			if o.type == "druckpresse":
				var q := press_quality(ws, o)
				(o.out as Array).append(Cfg.carved_mat(src, q))
				ws.add_carving(q)
			else:
				(o.out as Array).append(produces(o.type))
			made = true
		if (o.inp as Array).is_empty():
			o.prog = 0.0
		if made:
			changed.append(oid)
	return changed

## Upgrade-Stufen je Maschine [V Polierrad v5 1:37:50, Goldschmiedetiegel v5 2:07:50]:
## Jede Spalte steigt für sich auf, bezahlt aus der Teamkasse. „costs[i]“ = Preis von Stufe i auf i+1.
const UPGRADES := {
	"polierrad": {
		"zeit": {"name": "Polierzeit", "text": "Wie lange ein Ziegel am Rad braucht.", "levels": Cfg.POLIERRAD_TIME, "costs": Cfg.POLIERRAD_TIME_COST, "fmt": "s"},
		"bin": {"name": "Behälter", "text": "Ziegel, die Ein- und Ausgang fassen.", "levels": Cfg.POLIERRAD_BIN, "costs": Cfg.POLIERRAD_BIN_COST, "fmt": "x"},
		"crew": {"name": "Mannschaft", "text": CREW_TEXT, "levels": Cfg.POLIERRAD_SEATS, "costs": Cfg.POLIERRAD_SEAT_COST, "fmt": "seats"},
	},
	"goldtiegel": {
		"tiegel": {"name": "Schmelztopf", "text": "Wie viel flüssiges Gold im Topf Platz hat und wie viele Splitter oben in der Mulde warten können.", "levels": [40, 80, 160], "costs": [800, 2400], "fmt": "chips"},   # [V 40 → 80, 800; V max 160 (vR2 lgNkG_Y2yrs); Zwischenstufen/2.400 A]
		"guss": {"name": "Vergoldedauer", "text": "So lange dauert es, bis ein Ziegel seinen Goldüberzug hat.", "levels": [2.0, 1.5, 1.0], "costs": [1000, 4000], "fmt": "s"},   # [V vT 0:06:12 2 → 1,5 für 1.000; V 1,5 → 1 für 4.000]
		"hitze": {"name": "Hitzeverlust", "text": "Hitze, die das Feuer jede Sekunde verliert.", "levels": [0.04, 0.03, 0.02], "costs": [600, 2500], "fmt": "pct"},   # [V 4 → 3 %/s für 600; V 3 → 2 %/s für 2.500 v5 2:19:24]
		"bin": {"name": "Ziegelablage", "text": "Platz für Ziegel vor dem Vergolden und für fertige Goldziegel.", "levels": [1, 2, 4], "costs": [500, 2000], "fmt": "x"},   # [V vT 0:06:12 ×1 → ×2 für 500; V ×2 → ×4 für 2.000]
		"crew": {"name": "Mannschaft", "text": CREW_TEXT, "levels": [2, 3, 4], "costs": [1500, 4000], "fmt": "seats"},   # [V 2 → 3 für 1.500; A Rest]
	},
	# [V v5 1:55:30] Werte und Preise in Cfg, Texte eigen
	"glasurofen": {
		"zeit": {"name": "Brenndauer", "text": "Wie lange ein Ziegel im Feuer bleibt.", "levels": Cfg.GLASUROFEN_TIME, "costs": Cfg.GLASUROFEN_TIME_COST, "fmt": "s"},
		"charge": {"name": "Ladung", "text": "Polierte Ziegel, die auf einmal hineinpassen (der Ausgang fasst das Dreifache).", "levels": Cfg.GLASUROFEN_CHARGE, "costs": Cfg.GLASUROFEN_CHARGE_COST, "fmt": "bricks"},
		"crew": {"name": "Mannschaft", "text": CREW_TEXT, "levels": Cfg.GLASUROFEN_SEATS, "costs": Cfg.GLASUROFEN_SEAT_COST, "fmt": "seats"},
	},
	# [V v2 0:58:27]
	"druckpresse": {
		"speed": {"name": "Takt", "text": "Ziegel pro Minute bei gleicher Drehzahl.", "levels": Cfg.PRESSE_SPEED, "costs": Cfg.PRESSE_SPEED_COST, "fmt": "mult"},
		"plate": {"name": "Prägeplatte", "text": "Schlechteste Qualität, die die Platte prägt – die beste ist immer 100 %.", "levels": Cfg.PRESSE_PLATE, "costs": Cfg.PRESSE_PLATE_COST, "fmt": "q"},
	},
	# [V vI 1:13:13]
	"siebschale": {
		"wash": {"name": "Waschtempo", "text": "Wie schnell der Schlamm beim vollen Schwenk fortgespült wird.", "levels": Cfg.SIEB_WASH, "costs": Cfg.SIEB_WASH_COST, "fmt": "mult"},
		"gold": {"name": "Goldgehalt", "text": "Goldsplitter, die ein Kilo Ton im Schnitt hergibt.", "levels": Cfg.SIEB_GOLD, "costs": Cfg.SIEB_GOLD_COST, "fmt": "perkg"},
		"bin": {"name": "Tonbehälter", "text": "Ton, der aufs Waschen wartet.", "levels": Cfg.SIEB_BIN_KG, "costs": Cfg.SIEB_BIN_COST, "fmt": "kg"},
		"bowl": {"name": "Schale", "text": "Goldsplitter, die hineinpassen, bevor das Waschen stoppt.", "levels": Cfg.SIEB_BOWL, "costs": Cfg.SIEB_BOWL_COST, "fmt": "chips"},
		"crew": {"name": "Mannschaft", "text": CREW_TEXT, "levels": Cfg.SIEB_SEATS, "costs": Cfg.SIEB_SEAT_COST, "fmt": "seats"},
	},
	# [V v5 2:17:14]
	"wiegesieb": {
		"rock": {"name": "Schaukeltempo", "text": "Wie schnell die Wiege schaukelt und den Ton wäscht.", "levels": Cfg.WIEGE_ROCK, "costs": Cfg.WIEGE_ROCK_COST, "fmt": "mult"},
		"gold": {"name": "Goldgehalt", "text": "Goldsplitter, die ein Kilo Ton im Schnitt hergibt.", "levels": Cfg.WIEGE_GOLD, "costs": Cfg.WIEGE_GOLD_COST, "fmt": "perkg"},
		"bin": {"name": "Tonbehälter", "text": "Ton, der aufs Waschen wartet.", "levels": Cfg.WIEGE_BIN_KG, "costs": Cfg.WIEGE_BIN_COST, "fmt": "kg"},
		"bowl": {"name": "Schale", "text": "Goldsplitter, die hineinpassen, bevor das Waschen stoppt.", "levels": Cfg.WIEGE_BOWL, "costs": Cfg.WIEGE_BOWL_COST, "fmt": "chips"},
		"crew": {"name": "Mannschaft", "text": CREW_TEXT, "levels": Cfg.WIEGE_SEATS, "costs": Cfg.WIEGE_SEAT_COST, "fmt": "seats"},
	},
	# [V v5 2:54:50] Lehmbagger (Original: Tonschöpfer): vier Werte, Mannschaft fest 2 Plätze (ShabtiSim.job_slots)
	"tonschoepfer": {
		"dig": {"name": "Grabkraft", "text": "Wie viel Ton er bei gleicher Drehzahl holt (×1 = 1,2 kg/s bei 16 U/min).", "levels": Cfg.TONSCHOEPFER_DIG, "costs": Cfg.TONSCHOEPFER_DIG_COST, "fmt": "mult"},
		"trog": {"name": "Tonkasten", "text": "So viel gegrabener Ton wartet darin auf den nächsten Wurf.", "levels": Cfg.TONSCHOEPFER_TROG_KG, "costs": Cfg.TONSCHOEPFER_TROG_COST, "fmt": "kg"},
		"weite": {"name": "Wurfweite", "text": "Bis zu dieser Entfernung erreicht sein Ton Formen und Lehmtrichter.", "levels": Cfg.TONSCHOEPFER_RANGE, "costs": Cfg.TONSCHOEPFER_RANGE_COST, "fmt": "m"},
		"takt": {"name": "Wurftakt", "text": "Pause zwischen zwei Würfen aus dem Kasten.", "levels": Cfg.TONSCHOEPFER_INTERVAL, "costs": Cfg.TONSCHOEPFER_INTERVAL_COST, "fmt": "s"},
	},
	# [V v5 2:38:11, LEVEL 2/11] Schlammschöpfrad: vier Werte, Läufer fest 2 Plätze (ShabtiSim.job_slots)
	"schlammrad": {
		"dig": {"name": "Schöpfleistung", "text": "Wie viel Lehm es schöpft (×1 = 250 g/s wie gekauft).", "levels": Cfg.SCHLAMMRAD_DIG, "costs": Cfg.SCHLAMMRAD_DIG_COST, "fmt": "mult"},
		"trog": {"name": "Trog", "text": "So viel geschöpfter Lehm wartet darin auf den nächsten Wurf.", "levels": Cfg.SCHLAMMRAD_TROG_KG, "costs": Cfg.SCHLAMMRAD_TROG_COST, "fmt": "kg"},
		"weite": {"name": "Wurfweite", "text": "Bis zu dieser Entfernung erreicht sein Lehm die Formen.", "levels": Cfg.SCHLAMMRAD_REACH, "costs": Cfg.SCHLAMMRAD_REACH_COST, "fmt": "m"},
		"takt": {"name": "Wurftakt", "text": "Pause zwischen zwei Würfen aus dem Trog.", "levels": Cfg.SCHLAMMRAD_INTERVAL, "costs": Cfg.SCHLAMMRAD_INTERVAL_COST, "fmt": "s"},
	},
	# 0.9.31 [V vG 1:51:12 „LEVEL 1/9“] – Texte eigen
	"hopper": {
		"cap": {"name": "Fassung", "text": "So viel Ton passt in den Trichter.", "levels": Cfg.HOPPER_CAP_KG, "costs": Cfg.HOPPER_CAP_COST, "fmt": "kg"},
		"takt": {"name": "Wurftakt", "text": "Pause zwischen zwei Tonwürfen – je kürzer, desto schneller füllen sich die Formen.", "levels": Cfg.HOPPER_INTERVAL, "costs": Cfg.HOPPER_INTERVAL_COST, "fmt": "s"},
		"weite": {"name": "Wurfweite", "text": "Bis zu dieser Entfernung erreicht der Ton leere Formen.", "levels": Cfg.HOPPER_REACH, "costs": Cfg.HOPPER_REACH_COST, "fmt": "m"},
	},
	# 0.9.57 [V v5 2:47:25–32 „LEVEL 3/7“] – Texte eigen
	# 0.9.93 [V vG 2:02:52] – Texte eigen
	"brennofen": {
		"heat": {"name": "Glut", "text": "Wie stark der Ofen die Formen ringsum beschleunigt.", "levels": Cfg.BRENNOFEN_HEAT, "costs": Cfg.BRENNOFEN_HEAT_COST, "fmt": "dry"},
		"radius": {"name": "Wärmekreis", "text": "Wie weit seine Wärme reicht.", "levels": Cfg.BRENNOFEN_RADIUS, "costs": Cfg.BRENNOFEN_RADIUS_COST, "fmt": "mult"},
	},
	"fan": {
		"power": {"name": "Fächerkraft", "text": "Zusätzliches Trockentempo für Formen im Luftstrom.", "levels": Cfg.FAN_POWER, "costs": Cfg.FAN_POWER_COST, "fmt": "dry"},
		"range": {"name": "Windreichweite", "text": "Wie weit der Luftstrom reicht.", "levels": Cfg.FAN_RANGES, "costs": Cfg.FAN_RANGE_COST, "fmt": "m"},
	},
	# 0.9.32 [V vT 0:29:00] – Texte eigen
	"blasebalg": {
		"draft": {"name": "Luftstrom", "text": "Wie kräftig er pustet: mehr Trockenbonus für die Formen vor ihm und schnellere Glut im Schmelztiegel.", "levels": Cfg.BLASEBALG_DRAFT, "costs": Cfg.BLASEBALG_DRAFT_COST, "fmt": "mult"},
		"cone": {"name": "Reichweite", "text": "Wie weit sein Luftstoß reicht.", "levels": Cfg.BLASEBALG_CONE, "costs": Cfg.BLASEBALG_CONE_COST, "fmt": "m"},
	},
	# Gebetsmatten (0.9.34): Schlüssel "crew", damit Plätze und Mannschaftsleiste wie bei Maschinen funktionieren
	"obelisk": {"crew": _MATS_OBELISK},
	"anubis": {"crew": _MATS_ANUBIS},
	"tempel": {"crew": _MATS_TEMPEL},
	"sphinx": {"crew": _MATS_SPHINX},
	"koloss": {"crew": _MATS_KOLOSS},
	# 0.9.39 [V v5 1:18:12 „Polierstein · LEVEL 1/5“]
	"polierstein": {
		"bin": {"name": "Behälter", "text": "Wie viele Ziegel auf dem Stein und im fertigen Stapel Platz haben.", "levels": Cfg.POLIERSTEIN_BIN, "costs": Cfg.POLIERSTEIN_BIN_COST, "fmt": "x"},
		"zeit": {"name": "Schrubbzeit", "text": "Wie lange du an einem Ziegel reibst, bis er glänzt.", "levels": Cfg.POLIERSTEIN_SCRUB, "costs": Cfg.POLIERSTEIN_SCRUB_COST, "fmt": "s"},
	},
	# 0.9.52 [V vG 0:41:01 „LEVEL 1/6“] – Texte eigen
	"arbeitsposten": {
		"crew": {"name": "Plätze", "text": "Wie viele Shabti von diesem Posten aus arbeiten.", "levels": Cfg.POST_SEATS, "costs": Cfg.POST_SEAT_COST, "fmt": "seats"},
		"radius": {"name": "Arbeitsradius", "text": "Wie weit sich seine Shabti vom Posten entfernen.", "levels": Cfg.POST_RADIUS, "costs": Cfg.POST_RADIUS_COST, "fmt": "m"},
	},
	# 0.9.51 [V vS 0:48:04 „LEVEL 1/9“] – Texte eigen
	"ziegeltribok": {
		"cap": {"name": "Korb", "text": "So viele Ziegel nimmt er auf.", "levels": Cfg.TRIBOK_CAP_MULT, "costs": Cfg.TRIBOK_CAP_COST, "fmt": "mult"},
		"salve": {"name": "Salve", "text": "Ziegel, die er auf einmal schleudert.", "levels": Cfg.TRIBOK_SALVO_MULT, "costs": Cfg.TRIBOK_SALVO_COST, "fmt": "mult"},
		"crew": {"name": "Schützen", "text": "Shabti, die ihn bedienen und schneller nachladen. Der erste zählt voll, jeder weitere etwas weniger (×1, +0,6, +0,4, …).", "levels": Cfg.TRIBOK_SEATS, "costs": Cfg.TRIBOK_SEAT_COST, "fmt": "seats"},
		"weite": {"name": "Reichweite", "text": "Wie weit seine Salven fliegen.", "levels": Cfg.TRIBOK_RANGE_MULT, "costs": Cfg.TRIBOK_RANGE_COST, "fmt": "mult"},
	},
	# 0.9.59 [V vI 1:44:03 „LEVEL 3/5“] – Texte eigen
	"taubenschlag": {
		"schwarm": {"name": "Schwarm", "text": "Wie oft seine Tauben losfliegen.", "levels": Cfg.TAUBEN_FLOCK, "costs": Cfg.TAUBEN_FLOCK_COST, "fmt": "mult"},
		"cap": {"name": "Fassung", "text": "So viele Ziegel hält der Turm.", "levels": Cfg.TAUBEN_CAP_MULT, "costs": Cfg.TAUBEN_CAP_COST, "fmt": "mult"},
		"weite": {"name": "Flugweite", "text": "Wie weit seine Tauben die Ziegel tragen.", "levels": Cfg.TAUBEN_RANGE_MULT, "costs": Cfg.TAUBEN_RANGE_COST, "fmt": "mult"},
	},
	"karren": {
		"cap": {"name": "Ladefläche", "text": "So viele Ziegel passen in den Wagen.", "levels": Cfg.TROLLEY_CAP, "costs": Cfg.TROLLEY_CAP_COST, "fmt": "bricks"},
		"wheels": {"name": "Räder", "text": "Wie flott du ihn schiebst.", "levels": Cfg.TROLLEY_WHEELS, "costs": Cfg.TROLLEY_WHEELS_COST, "fmt": "mult"},
	},
	# 0.9.31 [V vG 1:30:24 „80 kg“, B vI 0:15:36]
	"lehmhaufen": {
		"cap": {"name": "Fassung", "text": "So viel Ton der Haufen hält.", "levels": Cfg.LEHMHAUFEN_CAP_KG, "costs": Cfg.LEHMHAUFEN_CAP_COST, "fmt": "kg"},
	},
	# 0.9.95 [V vG 1:03:30 „LEVEL 1/4“, 1:03:38 „LEVEL 1/5“] – Texte eigen
	"hantelbank": {
		"xp": {"name": "Trainingsgewinn", "text": "Wie viel Erfahrung jede Wiederholung bringt – für Spieler und Shabti.", "levels": Cfg.GYM_XP, "costs": Cfg.GYM_XP_COST, "fmt": "mult"},
	},
	"laufband": {
		"xp": {"name": "Trainingsgewinn", "text": "Wie viel Erfahrung jede Runde bringt – für Spieler und Shabti.", "levels": Cfg.GYM_XP, "costs": Cfg.GYM_XP_COST, "fmt": "mult"},
		"crew": {"name": "Bahnen", "text": "Wie viele Shabti zugleich darauf laufen, einer hinter dem anderen.", "levels": Cfg.TREAD_LANES, "costs": Cfg.TREAD_LANES_COST, "fmt": "seats"},
	},
	# 0.9.119 [V vHA 0:34:17 „LEVEL 1/2“] – Text eigen
	"tretrad": {
		"crew": {"name": "Läufer", "text": "Shabti laufen nebeneinander in der Trommel. Der schnellste zählt voll, jeder weitere etwas weniger (×1, +0,6, +0,4).", "levels": Cfg.TRETRAD_RUNNERS, "costs": Cfg.TRETRAD_RUNNERS_COST, "fmt": "seats"},
	},
	# 0.9.94 [V vG 0:54:49 „LEVEL 1/6“] – Texte eigen
	"crate": {
		"cap": {"name": "Fassung", "text": "So viele Ziegel passen in die Kiste.", "levels": Cfg.CRATE_CAP_LV, "costs": Cfg.CRATE_CAP_COST, "fmt": "bricks"},
		"radius": {"name": "Fangweite", "text": "Bis zu dieser Entfernung fängt sie fertige Ziegel aus den Formgestellen.", "levels": Cfg.CRATE_RADIUS, "costs": Cfg.CRATE_RADIUS_COST, "fmt": "m"},
	},
	# 0.9.31 [V v5 1:18:00]
	"lager": {
		"cap": {"name": "Fassung", "text": "So viele Ziegel passen in den Speicher.", "levels": Cfg.LAGER_CAP_LV, "costs": Cfg.LAGER_CAP_COST, "fmt": "bricks"},
	},
}
const CREW_TEXT := "Wie viele Shabti mitarbeiten können. Der erste zählt voll, jeder weitere etwas weniger (×1, +0,6, +0,4, …)."

## Qualität eines gepressten Ziegels: gleichmäßig zwischen Prägeplatte und 100 % [V „85 bis 100 %“, Verteilung A].
static func press_quality(ws: WorldState, o: Dictionary) -> float:
	var lo := float(level_value(o, "plate"))
	return lo + ws.rng.randf() * (1.0 - lo)

static func default_up(type: String) -> Dictionary:
	var d := {}
	for k in UPGRADES.get(type, {}):
		d[k] = 0
	return d

static func upgrade_def(type: String, key: String) -> Dictionary:
	return UPGRADES.get(type, {}).get(key, {})

static func upgrade_levels(type: String, key: String) -> Array:
	return upgrade_def(type, key).get("levels", [])

static func level_value(o: Dictionary, key: String):
	return level_value_of(str(o.type), o, key)

## Wie level_value, aber mit ausdrücklichem Typ (Ansichtsdaten tragen nicht immer „type“).
static func level_value_of(type: String, o: Dictionary, key: String):
	var lv := upgrade_levels(type, key)
	return lv[clampi(int(o.get("up", {}).get(key, 0)), 0, lv.size() - 1)]

## Ton, der in Lehmhaufen, Tontrichter oder Tonkatapult passt (g); 0 = nimmt keinen Ton.
static func clay_cap_g(type: String, o: Dictionary) -> int:
	match type:
		"lehmhaufen", "hopper": return int(level_value_of(type, o, "cap")) * 1000
		"tonkatapult": return Cfg.TONKATAPULT_CAP_G
	return 0

## Tontrichter: Reichweite (m) und Füllrate (g/s) nach Stufe [V Intervall 0,6 → 0,45 s, A: Rate ∝ 1 / Intervall].
## Ziegeltribok nach Stufe: Korb, Salve, Reichweite; Schützen verkürzen die Pause [A wie Glasurofen, wirft auch allein].
static func tribok_cap(o: Dictionary) -> int:
	return int(round(Cfg.TRIBOK_CAP * float(level_value_of("ziegeltribok", o, "cap"))))

static func tribok_salvo(o: Dictionary) -> int:
	return int(round(Cfg.TRIBOK_SALVO * float(level_value_of("ziegeltribok", o, "salve"))))

static func tribok_range(o: Dictionary) -> float:
	return Cfg.TRIBOK_RANGE * float(level_value_of("ziegeltribok", o, "weite"))

## Brieftaubenturm nach Stufe: Fassung und Takt (Schwarm ×n = n-mal so oft).
static func tauben_cap(o: Dictionary) -> int:
	return int(round(Cfg.TAUBEN_CAP * float(level_value_of("taubenschlag", o, "cap"))))

static func tauben_interval(o: Dictionary) -> float:
	return Cfg.TAUBEN_INTERVAL / float(level_value_of("taubenschlag", o, "schwarm"))

static func tauben_range(o: Dictionary) -> float:
	return Cfg.TAUBEN_RANGE * float(level_value_of("taubenschlag", o, "weite"))

static func tribok_interval(ws: WorldState, oid: int) -> float:
	return Cfg.TRIBOK_INTERVAL / (1.0 + crew_bonus(ws, oid))

static func hopper_reach(o: Dictionary) -> float:
	return float(level_value_of("hopper", o, "weite"))

static func hopper_rate(o: Dictionary) -> float:
	return Cfg.HOPPER_FEED_G_PER_S * float(Cfg.HOPPER_INTERVAL[0]) / float(level_value_of("hopper", o, "takt"))

static func upgrade_cost(type: String, key: String, lvl: int) -> int:
	var costs: Array = upgrade_def(type, key).get("costs", [])
	return int(costs[lvl]) if lvl >= 0 and lvl < costs.size() else -1

static func value_text(type: String, key: String, lvl: int) -> String:
	var d := upgrade_def(type, key)
	var v = d.levels[lvl]
	match str(d.fmt):
		"s": return "%s s/Ziegel" % PowerSim._n(v) if type in ["polierrad", "glasurofen"] else "%s s" % PowerSim._n(v)
		"mult": return "×%s" % PowerSim._n(v)
		"q": return "%d %%" % int(round(float(v) * 100.0))
		"kg": return "%d kg" % int(v)
		"perkg": return "%s Splitter/kg" % PowerSim._n(v)
		"bricks": return "%d Ziegel" % int(v)
		"x": return "×%d" % int(v)
		"seats": return ("%d Platz" if int(v) == 1 else "%d Plätze") % int(v)
		"mats": return ("%d Matte" if int(v) == 1 else "%d Matten") % int(v)
		"pct": return "%d %%/s" % int(round(float(v) * 100.0))
		"dry": return "+%d %% Trocknen" % int(round(float(v) * 100.0))
		"m": return "%s m" % PowerSim._n(v)
		"chips": return "%d Goldsplitter" % int(v)
	return str(v)

static func total_level(o: Dictionary) -> int:
	var n := 0
	for k in o.get("up", {}):
		n += int(o.up[k])
	return n

## Wie viele nächste Stufen sich das Team gerade leisten kann.
static func affordable(o: Dictionary, coins: int) -> int:
	var n := 0
	for k in UPGRADES.get(str(o.type), {}):
		var c := upgrade_cost(str(o.type), k, int(o.get("up", {}).get(k, 0)))
		if c >= 0 and c <= coins:
			n += 1
	return n

static func max_level(type: String) -> int:
	var n := 1
	for k in UPGRADES.get(type, {}):
		n += upgrade_levels(type, k).size() - 1
	return n

## Kurzer Status für Tooltip/Übersicht [V „Lehm 160 / 160 → poliert 1 / 160 · Alle 1.02 s ein Ziegel · Tempo ×1.38“].
static func status_lines(ws: WorldState, oid: int) -> Array:
	var o: Dictionary = ws.objects[oid]
	if o.type == "goldtiegel":
		return GoldSim.tiegel_lines(ws, oid)
	var cap := capacity(o)
	var lines := ["%s %d / %d → %s %d / %d" % [{"glasurofen": "Poliert"}.get(o.type, "Lehm"), (o.inp as Array).size(), cap,
		{"polierrad": "poliert", "glasurofen": "glasiert", "druckpresse": "geschnitzt"}[o.type], (o.out as Array).size(), out_capacity(o)]]
	var spb := seconds_per_brick(ws, oid)
	match str(o.type):
		"polierrad":
			var t := polierrad_tempo(ws, oid)
			lines.append(("Alle %s s ein Ziegel · Tempo ×%s" % [PowerSim._n(spb), PowerSim._n(t)]) if spb != INF else "Steht still – setz Shabti an die Speichen oder leg eine Welle an")
			lines.append("Mannschaft %d / %d · +%d %%" % [mini(PowerSim._shabti_at(ws, oid).size(), seats(o)), seats(o), int(round(crew_bonus(ws, oid) * 100.0))])
			if PowerSim.rpm_of(ws, oid) > 0.0:
				lines.append("Wellenkraft %s U/min" % PowerSim._n(PowerSim.rpm_of(ws, oid)))
		"glasurofen":
			lines.append("Brennt alle %s s einen Ziegel" % PowerSim._n(spb))
			var krpm := PowerSim.rpm_of(ws, oid)
			if krpm > 0.0:
				lines.append("Welle %s U/min → Tempo ×%s · braucht %s Belastung" % [PowerSim._n(krpm), PowerSim._n(kiln_shaft_mult(krpm)), PowerSim._n(krpm * float(Cfg.POWER_USE.glasurofen))])
			elif bool(ws.power.get("o", {}).get(oid, [0, 0, 0, 0])[3]):
				lines.append("Welle überlastet – brennt ohne Antrieb weiter")
			else:
				lines.append("Ohne Welle · mit Antrieb brennt er schneller")
			var n := mini(PowerSim._shabti_at(ws, oid).size(), seats(o))
			if n > 0:
				lines.append("Mannschaft %d / %d · +%d %%" % [n, seats(o), int(round(crew_bonus(ws, oid) * 100.0))])
		"druckpresse":
			lines.append_array(PowerSim.status_lines(ws, oid))
			if spb != INF:
				lines.append("Alle %s s ein Ziegel · Prägung %d–100 %%" % [PowerSim._n(spb), int(round(float(level_value(o, "plate")) * 100.0))])
	return lines
