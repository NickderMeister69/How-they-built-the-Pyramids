class_name GoldSim
## Gold [V v5 1:47–2:20, 3:01]:
## Siebschale (A/D-Minispiel „Wirbel“, GOLDFIEBER, Nuggets) und Wiegesieb (mit Welle) waschen Goldplättchen aus Ton.
## Spieler tragen bis zu 100 Goldplättchen; die Goldtruhe bewahrt sie auf.
## Der Goldschmiedetiegel schmilzt Splitter (Hitze!) und vergoldet damit Ziegel (×30).

const SIEVES := ["siebschale", "wiegesieb"]
const QUALITY_MULT := [0.0, 0.6, 1.0, 1.5]          # Verfehlt / zu früh-spät / GOOD / PERFECT [A]
const QUALITY_TEXT := ["MISS", "OKAY", "GOOD", "PERFECT"]

# --- Ton und Schale -----------------------------------------------------------------
static func ton_cap(o: Dictionary) -> int:
	return Cfg.WIEGE_TON_CAP_G if o.type == "wiegesieb" else Cfg.SIEB_TON_CAP_G

static func pan_cap(o: Dictionary) -> int:
	return Cfg.WIEGE_PAN_CAP if o.type == "wiegesieb" else Cfg.SIEB_PAN_CAP

## Ton eingießen. Gibt die verbrauchten Gramm zurück.
static func pour(o: Dictionary, grams: int) -> int:
	var used := mini(grams, ton_cap(o) - int(o.ton))
	if used <= 0:
		return 0
	o.charge = (int(o.charge) if int(o.ton) > 0 else 0) + used
	o.ton = int(o.ton) + used
	return used

## „% washed“ der aktuellen Füllung [V].
static func washed_pct(o: Dictionary) -> int:
	if int(o.charge) <= 0:
		return 0
	return int(round(100.0 * (1.0 - float(o.ton) / float(o.charge))))

## Wäscht bis zu `grams` Ton. Gibt die gewonnenen Goldplättchen zurück.
static func wash(o: Dictionary, grams: float, flakes_per_kg: float, mult: float) -> int:
	if int(o.ton) <= 0 or int(o.pan) >= pan_cap(o):
		return 0
	var g := minf(grams, float(o.ton))
	o.ton = int(o.ton) - int(ceil(g))
	if int(o.ton) <= 0:
		o.ton = 0
	o.acc = float(o.acc) + g / 1000.0 * flakes_per_kg * mult
	var gained := 0
	while float(o.acc) >= 1.0 and int(o.pan) < pan_cap(o):
		o.acc = float(o.acc) - 1.0
		o.pan = int(o.pan) + 1
		gained += 1
	return gained

static func fever_on(ws: WorldState, o: Dictionary) -> bool:
	return float(o.get("fever", 0.0)) > ws.play_time

## Ein Schwenk im Minispiel. quality 0..3, combo ab 1. Ergebnis für die Anzeige beim Spieler.
static func sieve_hit(ws: WorldState, oid: int, quality: int, combo: int, strength: int, rng: RandomNumberGenerator) -> Dictionary:
	var o: Dictionary = ws.objects[oid]
	var res := {"flakes": 0, "nugget": false, "fever": false, "washed": 0}
	if int(o.ton) <= 0 or int(o.pan) >= pan_cap(o):
		return res
	quality = clampi(quality, 0, 3)
	var grams := Cfg.SIEB_HIT_G * (1.0 + 0.05 * strength)       # [A] Stärke wäscht mehr Ton pro Schwenk
	var mult: float = QUALITY_MULT[quality] * (1.0 + 0.01 * clampi(combo, 0, 50))
	if fever_on(ws, o):
		mult *= 2.0
	var before := int(o.ton)
	res.flakes = wash(o, grams, Cfg.SIEB_FLAKES_PER_KG, mult)
	res.washed = before - int(o.ton)
	if quality >= 2 and rng.randf() < Cfg.SIEB_NUGGET_CHANCE:
		var n := mini(Cfg.SIEB_NUGGET, pan_cap(o) - int(o.pan))
		o.pan = int(o.pan) + n
		res.flakes = int(res.flakes) + n
		res.nugget = true
	if quality >= 1 and not fever_on(ws, o) and rng.randf() < Cfg.SIEB_FEVER_CHANCE:
		o.fever = ws.play_time + Cfg.SIEB_FEVER_TIME
		res.fever = true
	return res

# --- Wiegesieb ---------------------------------------------------------------------
## Tempo aus der Wellendrehzahl [V: 8 U/min → ×0,5, 32 U/min → ×2, „max at 32 U/min“].
static func wiege_tempo(rpm: float) -> float:
	return minf(rpm, Cfg.WIEGE_RPM_MAX) / Cfg.WIEGE_RPM_FULL

# --- Goldschmiedetiegel -------------------------------------------------------------
static func liq_cap(o: Dictionary) -> int:
	return int(MachineSim.level_value(o, "tiegel"))

static func chip_cap(o: Dictionary) -> int:
	return int(liq_cap(o) * 1.5)              # [V 40 → Schale 60]

static func heat_loss(o: Dictionary) -> float:
	return float(MachineSim.level_value(o, "hitze"))

static func cast_time(o: Dictionary) -> float:
	return float(MachineSim.level_value(o, "guss"))

static func tiegel_tempo(ws: WorldState, oid: int) -> float:
	return (1.0 + Cfg.TIEGEL_CREW_TEMPO * MachineSim.crew_bonus(ws, oid)) * ws.refine_mult()

static func melt_rate(ws: WorldState, oid: int) -> float:
	var o: Dictionary = ws.objects[oid]
	var hf := clampf((float(o.heat) - Cfg.TIEGEL_MELT_FROM) / 0.5, 0.0, 1.2)
	return Cfg.TIEGEL_MELT * tiegel_tempo(ws, oid) * hf

static func gold_per_brick(o: Dictionary) -> int:
	if float(o.heat) >= Cfg.GOLD_WHITE_HOT:
		return int(round(Cfg.GOLD_PER_BRICK * (1.0 - Cfg.GOLD_WHITE_SAVE)))
	return Cfg.GOLD_PER_BRICK

## Goldsplitter in die Schale legen. Gibt die abgelegte Anzahl zurück.
static func put_chips(o: Dictionary, n: int) -> int:
	var used := mini(n, chip_cap(o) - int(o.chips))
	if used > 0:
		o.chips = int(o.chips) + used
	return maxi(used, 0)

static func blow(o: Dictionary) -> void:
	o.heat = minf(1.0, float(o.heat) + Cfg.TIEGEL_BLOW_HEAT)

## Server-Schritt für alle Tiegel und Wiegesiebe. Gibt geänderte Objekt-IDs zurück.
static func tick(ws: WorldState, dt: float) -> Array:
	var changed := []
	for oid in ws.objects:
		var o: Dictionary = ws.objects[oid]
		match str(o.type):
			"goldtiegel":
				if _tick_tiegel(ws, oid, o, dt):
					changed.append(oid)
			"wiegesieb":
				var rpm := PowerSim.rpm_of(ws, oid)
				if rpm > 0.0 and wash(o, Cfg.WIEGE_G_PER_S * wiege_tempo(rpm) * dt, Cfg.WIEGE_FLAKES_PER_KG, 1.0) > 0:
					changed.append(oid)
	return changed

static func _tick_tiegel(ws: WorldState, oid: int, o: Dictionary, dt: float) -> bool:
	var before := [int(o.chips), int(float(o.liq)), (o.out as Array).size(), int(float(o.heat) * 20.0)]
	# Hitze: verliert jede Sekunde [V 4 %/s], die Mannschaft hält sie bis 75 % [V]
	var heat := float(o.heat) - heat_loss(o) * dt
	if PowerSim._shabti_at(ws, oid).size() > 0 and heat < Cfg.TIEGEL_CREW_HEAT:
		heat = minf(Cfg.TIEGEL_CREW_HEAT, heat + (Cfg.TIEGEL_CREW_HEAT_RATE + heat_loss(o)) * dt)
	o.heat = clampf(heat, 0.0, 1.0)
	# Schmelzen
	var melt := minf(melt_rate(ws, oid) * dt, minf(float(o.chips) + float(o.get("cacc", 0.0)), float(liq_cap(o)) - float(o.liq)))
	if melt > 0.0:
		var cacc := float(o.get("cacc", 0.0)) - melt     # angefangene Splitter
		while cacc < 0.0 and int(o.chips) > 0:
			o.chips = int(o.chips) - 1
			cacc += 1.0
		o.cacc = maxf(cacc, 0.0)
		o.liq = float(o.liq) + melt
	# Vergolden
	var cost := gold_per_brick(o)
	if (o.inp as Array).size() > 0 and float(o.liq) >= float(cost) and (o.out as Array).size() < MachineSim.capacity(o):
		o.prog = float(o.prog) + dt * tiegel_tempo(ws, oid) / cast_time(o)
		if float(o.prog) >= 1.0:
			o.prog = 0.0
			o.liq = float(o.liq) - cost
			(o.inp as Array).pop_front()
			(o.out as Array).append(Cfg.MAT_GOLD)
	else:
		o.prog = 0.0
	return before != [int(o.chips), int(float(o.liq)), (o.out as Array).size(), int(float(o.heat) * 20.0)]

# --- Tooltips (Texte wie im Original [V]) ------------------------------------------
static func tiegel_lines(ws: WorldState, oid: int) -> Array:
	var o: Dictionary = ws.objects[oid]
	var heat := int(round(float(o.heat) * 100.0))
	var lines := []
	lines.append("Hitze %d %% · %s" % [heat, "schmilzt" if float(o.heat) >= Cfg.TIEGEL_MELT_FROM else "zu kalt zum Schmelzen"])
	lines.append("Splitter %d / %d · flüssiges Gold %d / %d" % [int(o.chips), chip_cap(o), int(float(o.liq)), liq_cap(o)])
	var tempo := tiegel_tempo(ws, oid)
	if float(o.heat) >= Cfg.TIEGEL_MELT_FROM:
		lines.append("Schmilzt %s Goldplättchen pro Sekunde · ×%s Tempo" % [PowerSim._n(melt_rate(ws, oid)), PowerSim._n(tempo)])
	else:
		lines.append("Schmilzt bis zu %s Goldplättchen pro Sekunde" % PowerSim._n(Cfg.TIEGEL_MELT * tempo))
	lines.append("%d to gild · %d golden ready · next %d Goldplättchen" % [(o.inp as Array).size(), (o.out as Array).size(), gold_per_brick(o)])
	lines.append("Weißglut ab %d %% spart %d %% Gold" % [int(Cfg.GOLD_WHITE_HOT * 100), int(Cfg.GOLD_WHITE_SAVE * 100)])
	if int(o.chips) == 0 and float(o.liq) < gold_per_brick(o):
		lines.append("Braucht Goldsplitter – siebe Ton an einem Siebtisch")
	var crew := PowerSim._shabti_at(ws, oid)
	if crew.size() > 0:
		var names := []
		for i in mini(crew.size(), MachineSim.seats(o)):
			names.append(str(crew[i].name))
		lines.append("Mannschaft %d/%d: %s · +%d %% · up to %d %%" % [names.size(), MachineSim.seats(o), ", ".join(names),
			int(round(MachineSim.crew_bonus(ws, oid) * 100.0)), int(Cfg.TIEGEL_CREW_HEAT * 100)])
	return lines

static func sieve_lines(ws: WorldState, oid: int) -> Array:
	var o: Dictionary = ws.objects[oid]
	var lines := ["Schale %d / %d Goldplättchen" % [int(o.pan), pan_cap(o)],
		"Ton %s / %s kg · %d %% washed" % [PowerSim._n(int(o.ton) / 1000.0), PowerSim._n(ton_cap(o) / 1000.0), washed_pct(o)]]
	if o.type == "wiegesieb":
		var rpm := PowerSim.rpm_of(ws, oid)
		var t := wiege_tempo(rpm)
		lines.append("Wiegen · %d g/s · ×%s" % [int(round(Cfg.WIEGE_G_PER_S * t)), PowerSim._n(t)])
		if rpm > 0.0:
			var l := "Welle %s U/min → ×%s Tempo" % [PowerSim._n(rpm), PowerSim._n(t)]
			if rpm > Cfg.WIEGE_RPM_MAX:
				l += " · max at %d U/min" % int(Cfg.WIEGE_RPM_MAX)
			lines.append(l)
		lines.append_array(PowerSim.status_lines(ws, oid))
	elif fever_on(ws, o):
		lines.append("GOLDFIEBER!")
	return lines
