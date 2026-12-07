class_name ShabtiSim
## Server-Simulation der Shabti-Helfer (reine Logik auf WorldState, keine Nodes).
## Jobs [V/W]: Arbeitsposten (Sammeln / Bauen), Polierstein, Hantelbank, Laufband.
## Lohn je Minute aus der Teamkasse; leere Kasse → alle streiken [B].
##
## Shabti-Datensatz: name, tier, str, spd, sta, skl, traits[], price, job (oid|-1), carried_by,
## pos, target, status, task, load[] (Ziegel), clay (g), timer, tgt (oid|zelle), xp

const TICK := 0.1
const BANK_Z := -103.0   # = WorldBuilder.BANK_Z (Nilufer mit Lehmhaufen)

static func _rng() -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.randomize()
	return r

# --- Namen (0.9.76, Nick: „kein Name zweimal“) -------------------------------------
const NAME_SUFFIX := ["II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X"]

## Ist der Name schon vergeben (an einen anderen Shabti als except_sid oder an ein offenes Angebot)?
static func name_taken(ws: WorldState, nm: String, except_sid := -1) -> bool:
	for sid in ws.shabti:
		if int(sid) != except_sid and str(ws.shabti[sid].get("name", "")) == nm:
			return true
	for o in ws.offers:
		if not is_sold(o) and str(o.get("name", "")) == nm:
			return true
	return false

## Name, der noch nicht vergeben ist: base selbst, sonst „base II“, „base III“ … (wie bei Pharaonen).
static func dedupe(ws: WorldState, base: String, except_sid := -1) -> String:
	if not name_taken(ws, base, except_sid):
		return base
	for r in NAME_SUFFIX:
		if not name_taken(ws, "%s %s" % [base, r], except_sid):
			return "%s %s" % [base, r]
	var k := NAME_SUFFIX.size() + 2
	while name_taken(ws, "%s %d" % [base, k], except_sid):
		k += 1
	return "%s %d" % [base, k]

## Zufälliger freier Name aus der Liste; sind alle vergeben, mit Zählung.
static func unique_name(ws: WorldState, rng: RandomNumberGenerator) -> String:
	var free: Array = Cfg.SHABTI_NAMES.filter(func(n): return not name_taken(ws, n))
	if not free.is_empty():
		return free[rng.randi() % free.size()]
	return dedupe(ws, Cfg.SHABTI_NAMES[rng.randi() % Cfg.SHABTI_NAMES.size()])

## Alte Spielstände: doppelte Namen nachträglich durchnummerieren (der erste behält seinen Namen).
static func dedupe_all(ws: WorldState) -> void:
	var seen := {}
	var ids: Array = ws.shabti.keys()
	ids.sort()
	for sid in ids:
		var nm := str(ws.shabti[sid].get("name", ""))
		if seen.has(nm):
			nm = dedupe(ws, nm, int(sid))
			ws.shabti[sid].name = nm
		seen[nm] = true

# --- Markt ------------------------------------------------------------------------
static func gen_offer(ws: WorldState, rng: RandomNumberGenerator) -> Dictionary:
	# Materialien frei gemischt, ohne Freischaltung [V v2 0:09:41]; Häufigkeit [A]
	var roll := rng.randf()
	var tier := 0
	var acc := 0.0
	for i in Cfg.SHABTI_TIER_WEIGHTS.size():
		acc += float(Cfg.SHABTI_TIER_WEIGHTS[i])
		if roll < acc:
			tier = i
			break
	var rg: Array = Cfg.SHABTI_STAT_RANGE[tier]
	var o := {"name": unique_name(ws, rng), "tier": tier,
		"str": rng.randi_range(rg[0], rg[1]), "spd": rng.randi_range(rg[0], rg[1]),
		"sta": rng.randi_range(rg[0], rg[1]), "skl": rng.randi_range(rg[0], rg[1]), "traits": []}
	# Jedes Angebot hat ein Spezialgebiet, dazu 0..Stufe weitere Eigenschaften
	var specs := spec_traits()
	o.traits.append(specs[rng.randi() % specs.size()])
	var keys := []
	for k in Cfg.SHABTI_TRAITS:
		if not bool(Cfg.SHABTI_TRAITS[k].get("spec", false)) and not bool(Cfg.SHABTI_TRAITS[k].get("swap", false)):
			keys.append(k)
	# Gold: nur gute Eigenschaften, drei insgesamt [V Profile]; sonst 0..Stufe beliebige
	var gold := tier == Cfg.SHABTI_TIERS.size() - 1
	if gold:
		keys = keys.filter(func(k): return bool(Cfg.SHABTI_TRAITS[k].good))
	var n := 2 if gold else rng.randi_range(0, tier)
	for i in n * 4:
		if o.traits.size() > n:
			break
		var t: String = keys[rng.randi() % keys.size()]
		if not t in o.traits and not str(Cfg.SHABTI_TRAITS[t].get("opp", "")) in o.traits:
			o.traits.append(t)
	o.price = offer_price(ws, tier)
	return o

## Preis = Grundpreis × 1,18^(bisher gekaufte Shabti) [B aus 8 Preisen]
static func offer_price(ws: WorldState, tier: int) -> int:
	return int(round(float(Cfg.SHABTI_BASE_PRICE[tier]) * pow(Cfg.SHABTI_PRICE_GROWTH, ws.shabti_bought)))

## Nach jedem Kauf werden alle offenen Angebote neu bepreist.
static func reprice(ws: WorldState) -> void:
	for o in ws.offers:
		if not is_sold(o):
			o.price = offer_price(ws, int(o.tier))

static func is_sold(o: Dictionary) -> bool:
	return bool(o.get("sold", false))

## Gong: 40 Münzen, je Läuten ×1,5 [V vT 0:17:49 „40“, 0:19:24 „60“]
## Mit dem Segen „Feilscherglück“ gratis [V vR 0:45:20 „frei“].
static func gong_cost(ws: WorldState) -> int:
	if ws.boon_on("segen_haendler"):
		return 0
	return int(round(Cfg.SHABTI_GONG_COST * pow(Cfg.SHABTI_GONG_GROWTH, ws.gong_n)))

## Neue Gesichter auf Gongschlag; der Erneuerungs-Timer läuft weiter [A].
## Ein freier Schlag macht den nächsten bezahlten nicht teurer [A].
static func ring_gong(ws: WorldState) -> void:
	var t := ws.offer_t
	refresh_offers(ws)
	ws.offer_t = t
	if not ws.boon_on("segen_haendler"):
		ws.gong_n += 1

## Shabti-Tausch beim Händler: wird zum Gold-Shabti mit „Blattgold“ [B vR 0:40:36];
## Werte mindestens wie ein Gold-Shabti vom Markt, schlechte Eigenschaften fallen weg (Gold hat nur gute [V Profile]) [A].
static func make_gold(sh: Dictionary) -> void:
	var tier := Cfg.SHABTI_TIERS.size() - 1
	sh.tier = tier
	for k in ["str", "spd", "sta", "skl"]:
		sh[k] = maxi(int(sh[k]), int(Cfg.SHABTI_STAT_RANGE[tier][0]))
	sh.traits = (sh.get("traits", []) as Array).filter(func(t): return bool(Cfg.SHABTI_TRAITS.get(t, {}).get("good", true)))
	if not has_trait(sh, Cfg.SWAP_TRAIT):
		sh.traits.append(Cfg.SWAP_TRAIT)

## Name säubern: Leerraum weg, höchstens SHABTI_NAME_MAX Zeichen; "" = ungültig.
static func clean_name(s: String) -> String:
	return s.strip_edges().replace("\n", " ").left(Cfg.SHABTI_NAME_MAX).strip_edges()

static func spec_traits() -> Array:
	var out := []
	for k in Cfg.SHABTI_TRAITS:
		if bool(Cfg.SHABTI_TRAITS[k].get("spec", false)):
			out.append(k)
	return out

static func refresh_offers(ws: WorldState) -> void:
	var rng := _rng()
	ws.offers = []
	for i in Cfg.SHABTI_OFFERS:
		ws.offers.append(gen_offer(ws, rng))
	ws.offer_t = 0.0

## Übernimmt Angebot idx als neuen Shabti des Teams (Bezahlung macht der Aufrufer).
## Mit Käufer bleibt der Platz bis zur Erneuerung „verkauft“ [V v2 0:10:27], sonst kommt sofort ein neues Angebot.
static func buy(ws: WorldState, idx: int, pos: Vector3, by := "") -> int:
	if idx < 0 or idx >= ws.offers.size() or is_sold(ws.offers[idx]):
		return -1
	var o: Dictionary = ws.offers[idx]
	var sid := ws.new_id()
	var sh: Dictionary = o.duplicate(true)
	ws.shabti_bought += 1
	sh.merge({"job": -1, "carried_by": "", "pos": pos, "target": pos, "status": "Ohne Aufgabe – stell einen Arbeitsposten oder ein Gebäude mit Mannschaft auf",
		"task": "", "load": [], "clay": 0, "timer": 0.0, "tgt": -1, "xp": 0, "wxp": 0, "strike": false, "act": "",
		"no": ws.shabti_bought, "by": by, "paid": int(o.price)})
	ws.shabti[sid] = sh
	if by != "":
		ws.offers[idx] = {"sold": true, "by": by, "name": str(o.name), "tier": int(o.tier)}
	else:
		ws.offers[idx] = gen_offer(ws, _rng())
	sh.name = dedupe(ws, str(sh.name), sid)   # erst nach dem Ersetzen: das gekaufte Angebot zählt nicht mehr mit
	reprice(ws)
	return sid

# --- Werte ----------------------------------------------------------------------
static func has_trait(sh: Dictionary, t: String) -> bool:
	return t in sh.get("traits", [])

static func speed(ws: WorldState, sh: Dictionary) -> float:
	var s := Cfg.SHABTI_SPEED * (1.0 + 0.06 * int(sh.spd))
	s *= 1.0 + float(Cfg.TEAM_UPGRADES.shabti_zauber.vals[ws.team_lvl("shabti_zauber")]) / 100.0
	if has_trait(sh, "flinke_fuesse"):
		s *= Cfg.TRAIT_SWIFT_RUN
	if has_trait(sh, "kurze_beine"):
		s *= Cfg.TRAIT_SHORT_RUN
	if has_trait(sh, "trittsicher") and float((sh.pos as Vector3).y) > 0.5:
		s *= Cfg.TRAIT_STEPS
	var mode := _job_mode(ws, sh)
	if has_trait(sh, "laufbursche") and mode in ["schleppen", "bauen"]:
		s *= 1.4
	if has_trait(sh, "lehmgraeber") and mode in ["schlammen", "siebschale"]:
		s *= 1.3
	return s

## Art des aktuellen Jobs: schleppen / bauen / schlammen beim Arbeitsposten, sonst der Gebäudetyp
static func _job_mode(ws: WorldState, sh: Dictionary) -> String:
	var j := int(sh.get("job", -1))
	if j < 0 or not ws.objects.has(j):
		return ""
	var o: Dictionary = ws.objects[j]
	if o.type != "arbeitsposten":
		return str(o.type)
	var m := str(o.get("mode", ""))
	return m if m in ["bauen", "schlammen"] else "schleppen"

static func carry_cap(ws: WorldState, sh: Dictionary) -> int:
	var c := 2 + int(sh.str) / 2 + (Cfg.TRAIT_OX_BRICKS if has_trait(sh, "lastentraeger") else 0)
	if has_trait(sh, "meistermaurer") and _job_mode(ws, sh) == "bauen":
		c *= 2
	return int(c * (1.0 + float(Cfg.TEAM_UPGRADES.shabti_zauber.vals[ws.team_lvl("shabti_zauber")]) / 100.0))

static func clay_cap(ws: WorldState, sh: Dictionary) -> int:
	var c := Cfg.MOLD_CLAY_G * (1 + int(sh.sta) / 2) * (1.0 + float(Cfg.TEAM_UPGRADES.shabti_zauber.vals[ws.team_lvl("shabti_zauber")]) / 100.0)
	if has_trait(sh, "krugtraeger"):
		c *= 1.5
	if has_trait(sh, "lastentraeger"):
		c += Cfg.TRAIT_OX_CLAY_G
	if has_trait(sh, "wasserscheu"):
		c *= Cfg.TRAIT_WET_CLAY
	return int(c)

## Zeit zum Lehm-/Tonschöpfen an der Grube (Lehmgräber: doppelt so schnell)
static func scoop_time(sh: Dictionary) -> float:
	return Cfg.SHABTI_SCOOP_TIME * (0.5 if has_trait(sh, "lehmgraeber") else 1.0) / trait_mult(sh, "schoepfen")

## Arbeit lässt Ausdauer und Fähigkeit wachsen [V: "Rest wächst mit der Arbeit"].
## Erfahrung in halben Punkten (2 je Arbeitsschritt), damit „50 % schneller“ ganzzahlig bleibt.
static func work_done(ws: WorldState, sh: Dictionary, ev: Array, sid: int) -> void:
	sh.wxp = int(sh.get("wxp", 0)) + int(round(2.0 * learn_trait(sh))) * learn_mult(ws)
	var stat := work_stat(sh)
	if int(sh.wxp) * Cfg.SHABTI_WORK_XP >= 2 * Cfg.shabti_xp_need(int(sh[stat])):   # 0.9.54: dieselbe Kurve wie das Training
		sh.wxp = 0
		sh[stat] = int(sh[stat]) + 1
		ev.append(["feed", "%s: %s %d" % [sh.name, "Fähigkeit" if stat == "skl" else "Ausdauer", int(sh[stat])]])

## Welcher Wert als Nächstes durch Arbeit wächst (der kleinere, bei Gleichstand Fähigkeit).
static func work_stat(sh: Dictionary) -> String:
	return "skl" if int(sh.skl) <= int(sh.sta) else "sta"

## Arbeits-Erfahrung in XP (wxp zählt halbe Arbeitsschritte).
static func work_xp(sh: Dictionary) -> int:
	return int(sh.get("wxp", 0)) * Cfg.SHABTI_WORK_XP / 2

## Segen vom Händler: Shabti lernen doppelt so schnell [V].
static func learn_mult(ws: WorldState) -> int:
	return Cfg.BOON_THOTH_XP if ws.boon_on("segen_thoth") else 1

## Lerntempo aus den Eigenschaften [V]: Begriffsstutzig ×0,5, Wissbegierig ×1,5.
static func learn_trait(sh: Dictionary) -> float:
	if has_trait(sh, "dickkopf"):
		return Cfg.TRAIT_LEARN[0]
	return Cfg.TRAIT_LEARN[2] if has_trait(sh, "gelehrig") else Cfg.TRAIT_LEARN[1]

## Wirkung der Eigenschaften an einem Arbeitsplatz (Art = Gebäudetyp) [V].
static func trait_mult(sh: Dictionary, kind: String) -> float:
	var m := Cfg.SWAP_GOLD_WORK if has_trait(sh, Cfg.SWAP_TRAIT) else 1.0   # Blattgold: überall [B vR]
	if has_trait(sh, "feine_haende") and kind in ["polierstein", "polierrad", "glasurofen", "goldtiegel"]:
		m *= Cfg.TRAIT_FINE
	if has_trait(sh, "thoths_hand") and kind == "schreiberbank":
		m *= Cfg.TRAIT_CARVE
	if has_trait(sh, "lastentraeger") and kind in ["polierrad", "wiegesieb", "siebschale"]:
		m *= Cfg.TRAIT_OX_WORK
	if has_trait(sh, "schwerer_bau") and kind in ["handkurbel", "polierrad"]:
		m *= Cfg.TRAIT_HEAVY
	if kind in ["glasurofen", "goldtiegel"]:
		if has_trait(sh, "unermuedlich"):
			m *= 1.0 + Cfg.TRAIT_STOKE
		if has_trait(sh, "traege"):
			m *= 1.0 - Cfg.TRAIT_STOKE
	if has_trait(sh, "vergesslich") and (kind in MachineSim.MACHINES or kind in GoldSim.SIEVES):
		m *= Cfg.TRAIT_FORGET_WORK
	if has_trait(sh, "wasserscheu") and kind in ["wasserrad", "schlammrad", "siebschale", "wiegesieb"]:
		m *= Cfg.TRAIT_WET_WORK
	if has_trait(sh, "falkenauge") and kind in Cfg.SIEGE_TYPES:
		m *= Cfg.TRAIT_SIEGE
	return m

## Taktgeber und Miesepeter wirken auf alle anderen am selben Platz [V]. crew: Shabti-Datensätze am Platz.
static func crew_mood(sh: Dictionary, crew: Array) -> float:
	var m := 1.0
	for other in crew:
		if is_same(other, sh):
			continue
		if has_trait(other, "vorsaenger"):
			m *= 1.0 + Cfg.TRAIT_MOOD
		if has_trait(other, "noergler"):
			m *= 1.0 - Cfg.TRAIT_MOOD
	return m

## Glückskäfer: mehr Goldsplitter [V], am Schüttelsieb sobald einer in der Mannschaft ist [A].
static func scarab_mult(crew: Array) -> float:
	for sh in crew:
		if has_trait(sh, "skarabaeus"):
			return Cfg.TRAIT_SCARAB
	return 1.0

## Sekunden zwischen zwei Nickerchen, je Shabti leicht verschieden [A].
static func nap_every(sh: Dictionary, sid: int) -> float:
	var e := Cfg.SHABTI_NAP_EVERY * (0.8 + 0.4 * fposmod(float(sid) * 0.618, 1.0))
	for t in Cfg.SHABTI_NAP_MULT:
		if has_trait(sh, t):
			e *= float(Cfg.SHABTI_NAP_MULT[t])
	return e

## Was Gäste sehen müssen: ändert sich davon etwas, geht der Shabti neu an alle.
static func _sync_key(sh: Dictionary) -> String:
	return str(sh.get("status", "")) + str(sh.get("load", [])) + str(sh.get("clay", 0)) + str(sh.get("pose", "")) + str(sh.get("act", "")) \
		+ str(sh.get("face", ""))

## Ist der Shabti gerade eingenickt, gestolpert oder in Gedanken? Dann zählt er nirgends mit.
static func paused(ws: WorldState, sh: Dictionary) -> bool:
	return float(sh.get("nap_until", 0.0)) > ws.play_time

## Nickerchen und Schusseligkeit [V Eigenschaften, A Zeiten]. true = diesen Schritt aussetzen.
static func _idle_check(ws: WorldState, sid: int, sh: Dictionary, dt: float) -> bool:
	if paused(ws, sh):
		return true
	if str(sh.get("pose", "")) != "":
		sh.pose = ""   # Haltung der Figur (0.9.23): wieder aufrecht
	var j := int(sh.job)
	if j < 0 or not ws.objects.has(j) or ws.objects[j].type == "saenfte":
		return false   # Träger der Sänfte schlafen nicht ein
	sh.awake = float(sh.get("awake", 0.0)) + dt
	if float(sh.awake) >= nap_every(sh, sid):
		sh.awake = 0.0
		sh.nap_until = ws.play_time + Cfg.SHABTI_NAP_TIME
		sh.status = "Ist im Stehen eingenickt"
		sh.pose = "nap"
		return true
	if has_trait(sh, "vergesslich"):
		sh.fgt = float(sh.get("fgt", 0.0)) + dt
		if float(sh.fgt) >= Cfg.SHABTI_FORGET_EVERY:
			sh.fgt = 0.0
			sh.nap_until = ws.play_time + Cfg.SHABTI_FORGET_TIME
			sh.status = "Hält inne – was wollte er gleich noch?"
			sh.pose = "think"
			return true
	return false

## Stolpern mit vollem Korb [V Tollpatsch ×3, Standfest nie; A Häufigkeit]. true = Ladung verschüttet.
static func _stumble(ws: WorldState, sh: Dictionary) -> bool:
	if has_trait(sh, "trittsicher"):
		return false
	var every := Cfg.SHABTI_STUMBLE_TRIPS / (Cfg.SHABTI_STUMBLE_CLUMSY if has_trait(sh, "tollpatsch") else 1)
	sh.trips = int(sh.get("trips", 0)) + 1
	if int(sh.trips) < every:
		return false
	sh.trips = 0
	sh.nap_until = ws.play_time + Cfg.SHABTI_STUMBLE_TIME
	sh.status = "Gestolpert – der Korb ist umgekippt"
	sh.pose = "trip"
	return true

## "AM BESTEN IN" des Profils: Eignung je Tätigkeit in %, ohne Deckel (0.9.106).
## [B vPT 0:26:49/1:26:30/1:28:30/2:23:30] Mittel der 3 Werte ≈ 100·√(Schnitt S,T,A,G / 8) (4 Profile, ±3 %);
## Blattgold „alles +20 %“ steckt in der Zahl (154 = 1,2·128). Gewichtung je Tätigkeit [A].
static func aptitudes(sh: Dictionary) -> Array:
	var st := float(sh.str)
	var sp := float(sh.spd)
	var sa := float(sh.sta)
	var sk := float(sh.skl)
	var mean := (st + sp + sa + sk) / 4.0
	var g := trait_mult(sh, "")   # nur Blattgold wirkt auf alles
	var a := [
		["Polieren", sk * 0.7 + sa * 0.3, trait_mult(sh, "polierstein") * (2.0 if has_trait(sh, "meisterpolierer") else 1.0)],
		["Schleppen", st * 0.6 + sp * 0.4, g * (Cfg.TRAIT_OX_WORK if has_trait(sh, "lastentraeger") else 1.0) * (1.4 if has_trait(sh, "laufbursche") else 1.0)],
		["Lehm tragen", sa * 0.6 + sp * 0.4, g * (2.0 if has_trait(sh, "lehmgraeber") else 1.5 if has_trait(sh, "krugtraeger") else 1.0)],
		["Bauen", sk * 0.5 + st * 0.3 + sp * 0.2, g * (1.5 if has_trait(sh, "meistermaurer") else 1.0)],
	]
	var out := []
	for e in a:
		var m: float = mean * Cfg.APT_MEAN_SHARE + float(e[1]) * (1.0 - Cfg.APT_MEAN_SHARE)
		out.append([e[0], maxi(1, int(round(100.0 * sqrt(maxf(m, 0.0) / Cfg.APT_BASE_LEVEL) * float(e[2]))))])
	out.sort_custom(func(x, y): return x[1] > y[1])
	return out

static func work_mult(ws: WorldState, sid: int) -> float:
	var sh: Dictionary = ws.shabti[sid]
	var m := 1.0 + 0.05 * int(sh.skl)
	var crew := []
	for other in ws.shabti:
		if int(ws.shabti[other].job) == int(sh.job) and not paused(ws, ws.shabti[other]):
			crew.append(ws.shabti[other])
	return m * crew_mood(sh, crew)

## Lohn je Minute [A Stufe]; Genügsam halb, Vielfraß doppelt [V „Ration“].
static func wage(sh: Dictionary) -> int:
	var w := float(Cfg.SHABTI_WAGE[int(sh.tier)])
	if has_trait(sh, "spatz"):
		w *= Cfg.TRAIT_WAGE[0]
	if has_trait(sh, "brotbauch"):
		w *= Cfg.TRAIT_WAGE[2]
	return int(ceil(w))

static func wage_total(ws: WorldState) -> int:
	var t := 0
	for sh in ws.shabti.values():
		t += wage(sh)
	return t

## Platz auf Hantelbank/Laufband; mit zwei Bahnen laufen sie hintereinander [V „einer hinter dem anderen“].
static func train_spot(o: Dictionary, lane: int) -> Vector3:
	if MachineSim.slots(o) < 2:
		return o.pos
	return (o.pos as Vector3) + Vector3(0, 0, Cfg.TREAD_LANE_GAP * (1.0 if lane == 0 else -1.0)).rotated(Vector3.UP, float(o.get("rot", 0.0)))

static func _crew_index(ws: WorldState, sid: int, oid: int) -> int:
	var i := 0
	for other in ws.shabti:
		if other == sid:
			return i
		if int(ws.shabti[other].job) == oid:
			i += 1
	return i

## Platz der i-ten Gebetsmatte: eine Reihe vor dem Monument (Vorderseite = +Z gedreht um rot) [A]
## Fester Arbeitsplatz i an einer Maschine (Cfg.WORK_SPOTS); ohne Eintrag die Maschinenmitte.
static func work_spot(o: Dictionary, i: int) -> Vector3:
	var spots: Array = Cfg.WORK_SPOTS.get(str(o.type), [])
	if i < 0 or i >= spots.size():
		return o.pos
	return (o.pos as Vector3) + (spots[i] as Vector3).rotated(Vector3.UP, float(o.get("rot", 0.0)))

## Auf den Arbeitsplatz treten und zur Maschine blicken; false, solange der Shabti noch hinläuft.
static func _take_spot(ws: WorldState, sh: Dictionary, o: Dictionary, i: int, dt: float) -> bool:
	var spot := work_spot(o, i)
	if not _move(ws, sh, spot, dt, 0.3):
		return false
	sh.pos = spot
	var to := (o.pos as Vector3) - spot
	if o.type == "polierrad":
		to = Vector3(-to.z, 0.0, to.x)   # in Drehrichtung des Rads schieben (Rad dreht positiv um +Y)
	sh.face = atan2(to.x, to.z)   # wie ShabtiView: rotation.y = atan2(x, z)
	if str(o.type) in Cfg.WORK_SEATED:
		sh.sit = true
	elif Cfg.WORK_STEP.has(str(o.type)):
		sh.step = float(Cfg.WORK_STEP[str(o.type)])   # steht auf dem Podest
	return true

static func mat_spot(o: Dictionary, i: int) -> Vector3:
	var r := WorldState.footprint(str(o.type)) + 0.8
	return (o.pos as Vector3) + Vector3((float(i) - 1.5) * 1.1, 0.0, r).rotated(Vector3.UP, float(o.rot))

static func job_count(ws: WorldState, oid: int) -> int:
	var n := 0
	for sh in ws.shabti.values():
		if int(sh.job) == oid:
			n += 1
	return n

static func job_slots(type: String) -> int:
	match type:
		"arbeitsposten": return Cfg.SHABTI_POST_SLOTS   # Höchstzahl; die tatsächlichen Plätze: MachineSim.slots
		"polierstein": return 2   # Höchstzahl; die tatsächlichen Plätze: MachineSim.slots
		"schreiberbank", "hantelbank", "laufband", "handkurbel": return 1
		"tretrad": return 3   # Höchstzahl; die tatsächlichen Plätze: MachineSim.slots
		"polierrad", "goldtiegel", "wiegesieb", "ziegeltribok": return 4   # Höchstzahl; die tatsächlichen Plätze: MachineSim.slots
		"glasurofen": return 3
		"wasserrad": return 2
		"siebschale": return 2
		"tonschoepfer": return 2   # [V „MANNSCHAFT 0/2“]
		"schlammrad": return Cfg.SCHLAMMRAD_RUNNERS   # [V „setz zwei Shabti ein“]
		"saenfte": return Cfg.LITTER_BEARERS
		"obelisk", "anubis", "tempel", "sphinx", "koloss": return 4   # Höchstzahl der Gebetsmatten
	return 0

## Pyramidenoberfläche (Höhe), damit Shabti die Stufen hinauflaufen.
static func surface_height(ws: WorldState, p: Vector3) -> float:
	var lay := ws.layout
	var rel := p - lay.center
	var half := (lay.base_side - 1) * 0.5
	var gx := int(round(rel.x / Cfg.BRICK + half))
	var gz := int(round(rel.z / Cfg.BRICK + half))
	for l in range(lay.layers - 1, -1, -1):
		var x := gx - l
		var z := gz - l
		if lay.is_valid(l, x, z) and ws.placed[lay.cell_id(l, x, z)] != 0:
			return (l + 1) * Cfg.BRICK
	return 0.0

static func _hdist(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()

## Bewegt den Shabti Richtung Ziel; true bei Ankunft.
static func _move(ws: WorldState, sh: Dictionary, target: Vector3, dt: float, reach := 1.6) -> bool:
	var pos: Vector3 = sh.pos
	var d := Vector2(target.x - pos.x, target.z - pos.z)
	if d.length() < reach:
		return true
	var aim := nav_aim(ws, pos, target)
	var a := Vector2(aim.x - pos.x, aim.z - pos.z)
	var step := minf(a.length(), speed(ws, sh) * dt)
	var n := a.normalized() * step
	pos.x += n.x
	pos.z += n.y
	pos.y = surface_height(ws, pos)
	sh.pos = pos
	sh.target = target
	return false

# --- Wegsuche (0.9.80): Shabti gehen um Gebäude herum statt hindurch [A] ------------
# Raster = Pyramidenfelder (2,5 m), Gebäudefelder aus ws.obj_tiles ohne Ebene. Start- und Zielgebäude sind
# begehbar. Ohne Weg geht es wie früher geradeaus.
const NAV_PAD := 8   # so viele Felder darf der Umweg seitlich über Start/Ziel hinausgehen

static func nav_tile(ws: WorldState, p: Vector3) -> Vector2i:
	var rel := p - ws.layout.center
	return Vector2i(int(round(rel.x / Cfg.BRICK)), int(round(rel.z / Cfg.BRICK)))

static func _nav_sync(ws: WorldState) -> void:
	if ws.nav_ver == ws.obj_ver:
		return
	ws.nav_ver = ws.obj_ver
	ws.nav.clear()
	ws.nav_block.clear()
	for k in ws.obj_tiles:
		var c := BeltSim.unkey(k)
		ws.nav_block[Vector2i(c.x, c.y)] = ws.obj_tiles[k]

static func _nav_free(ws: WorldState, t: Vector2i, ok: Array) -> bool:
	var oid: int = ws.nav_block.get(t, -1)
	return oid == -1 or oid in ok

## Gerade Strecke frei? (Probe etwa jeden Meter)
static func _nav_line(ws: WorldState, a: Vector3, b: Vector3, ok: Array) -> bool:
	var n := int(Vector2(b.x - a.x, b.z - a.z).length()) + 1
	for i in range(1, n + 1):
		if not _nav_free(ws, nav_tile(ws, a.lerp(b, float(i) / n)), ok):
			return false
	return true

## Wohin der Shabti jetzt laufen soll: das Ziel selbst oder die Mitte des nächsten Feldes auf dem Umweg.
static func nav_aim(ws: WorldState, pos: Vector3, target: Vector3) -> Vector3:
	_nav_sync(ws)
	if ws.nav_block.is_empty():
		return target
	var s := nav_tile(ws, pos)
	var g := nav_tile(ws, target)
	var ok := [ws.nav_block.get(s, -1), ws.nav_block.get(g, -1)]
	if s == g or _nav_line(ws, pos, target, ok):
		return target
	if ws.nav.size() > 64:
		ws.nav.clear()
	var m: Dictionary = ws.nav.get(g, {})
	ws.nav[g] = m
	if not m.has(s):
		var lo := Vector2i(mini(s.x, g.x), mini(s.y, g.y)) - Vector2i(NAV_PAD, NAV_PAD)
		var hi := Vector2i(maxi(s.x, g.x), maxi(s.y, g.y)) + Vector2i(NAV_PAD, NAV_PAD)
		var ag := AStarGrid2D.new()
		ag.region = Rect2i(lo, hi - lo + Vector2i.ONE)
		ag.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
		ag.update()
		for t in ws.nav_block:
			if ag.is_in_boundsv(t) and not _nav_free(ws, t, ok):
				ag.set_point_solid(t)
		var path := ag.get_id_path(s, g)
		m[s] = false   # kein Weg: geradeaus
		for i in path.size() - 1:
			m[path[i]] = path[i + 1]
	var nx = m[s]
	if not nx is Vector2i:
		return target
	var aim := ws.layout.center + Vector3(nx.x * Cfg.BRICK, 0.0, nx.y * Cfg.BRICK)
	# Abseits der Feldmitte würde der Schrägschritt eine Gebäudeecke schneiden: erst zur Mitte des eigenen Feldes
	var mid := ws.layout.center + Vector3(s.x * Cfg.BRICK, 0.0, s.y * Cfg.BRICK)
	if Vector2(pos.x - mid.x, pos.z - mid.z).length() > 0.1 and not _nav_line(ws, pos, aim, ok):
		return mid
	return aim

const STORES := ["crate", "lager"]

static func _store_free(o: Dictionary) -> bool:
	return (o.bricks as Array).size() < BeltSim.cap_of(str(o.type), o)

static func _store_has(o: Dictionary) -> bool:
	return (o.bricks as Array).size() > 0

## center: Arbeitsposten (dann gilt sein Radius) oder ein Punkt (fester Radius).
static func _nearest(ws: WorldState, from: Vector3, center, types, pred: Callable) -> int:
	var best := -1
	var bd := 1e9
	var tl: Array = types if types is Array else [types]
	var cpos: Vector3 = center.pos if center is Dictionary else center
	var rng: float = post_range(center) if center is Dictionary else Cfg.SHABTI_POST_RANGE
	for oid in ws.objects:
		var o: Dictionary = ws.objects[oid]
		if not o.type in tl or _hdist(o.pos, cpos) > rng or not pred.call(o):
			continue
		var dd := _hdist(o.pos, from)
		if dd < bd:
			bd = dd
			best = oid
	return best

static func _rack_ready(o: Dictionary) -> bool:
	for m in o.molds:
		if int(m.state) == WorldState.MOLD_READY:
			return true
	return false

static func _rack_needs_clay(o: Dictionary) -> bool:
	for m in o.molds:
		if int(m.state) == WorldState.MOLD_EMPTY:
			return true
	return false

## Nächste setzbare Zelle in Reichweite des Postens (unterste Schichten zuerst).
## Schwindelkopf (0.9.49): Arbeitsplatz liegt höher als Schicht 3 [A].
static func too_high(sh: Dictionary, o: Dictionary) -> bool:
	return has_trait(sh, "schwindelkopf") and (o.pos as Vector3).y > Cfg.TRAIT_HEIGHT_LAYERS * Cfg.BRICK + 0.5

## Schreckhaft (0.9.71): geht nicht an Wurfmaschinen [V v3 0:30:06]; Abstand drumherum nicht belegt [A: nur der Platz selbst].
static func gun_shy(sh: Dictionary, o: Dictionary) -> bool:
	return has_trait(sh, "schreckhaft") and str(o.type) in Cfg.SIEGE_TYPES

## Arbeitsradius eines Arbeitsposten nach Stufe [V vG 0:41:01 „14 m → 18 m“],
## per Regler „Arbeitsbereich“ (area) auf 4 m bis dahin verkleinerbar [V]; ohne Regler der volle Radius.
static func post_range(post: Dictionary) -> float:
	var mx := float(MachineSim.level_value_of("arbeitsposten", post, "radius"))
	var a := float(post.get("area", 0.0))
	return clampf(a, Cfg.POST_AREA_MIN, mx) if a > 0.0 else mx

static func find_build_cell(ws: WorldState, post: Vector3, from: Vector3, max_layers := 999, rng: float = Cfg.SHABTI_POST_RANGE) -> int:
	var lay := ws.layout
	var start := ws.current_layer()
	for l in range(start, mini(mini(start + 4, lay.layers), max_layers)):
		var best := -1
		var bd := 1e9
		var s := lay.side(l)
		for z in s:
			for x in s:
				var id := lay.cell_id(l, x, z)
				if ws.placed[id] != 0:
					continue
				var c := lay.cell_center(l, x, z)
				if _hdist(c, post) > rng or not ws.can_place(id, true):
					continue
				var dd := _hdist(c, from)
				if dd < bd:
					bd = dd
					best = id
		if best >= 0:
			return best
	return -1

# --- Simulation ---------------------------------------------------------------
## Rückgabe: Ereignisse [["shabti", sid], ["obj", oid], ["placed", cell, mat], ["coins"], ["feed", text]]
static func tick(ws: WorldState, dt: float) -> Array:
	var ev := []
	# Lohn
	# Lohnuhr läuft nur, solange es Shabti gibt (erster Lohn eine Minute nach dem Kauf)
	ws.wage_t = ws.wage_t + dt if ws.shabti.size() > 0 else 0.0
	if ws.wage_t >= 60.0:
		ws.wage_t = 0.0
		var total := wage_total(ws)
		var striking := ws.coins < total
		if not striking:
			ws.coins -= total
			ev.append(["coins"])
		for sid in ws.shabti:
			if bool(ws.shabti[sid].strike) != striking:
				ws.shabti[sid].strike = striking
				ev.append(["shabti", sid])
		if striking:
			ev.append(["feed", "Die Shabti streiken – die Teamkasse kann %d Münzen Lohn nicht zahlen!" % total])
	# Markt
	ws.offer_t += dt
	if ws.offer_t >= Cfg.SHABTI_OFFER_REFRESH or ws.offers.size() < Cfg.SHABTI_OFFERS:
		refresh_offers(ws)
	for sid in ws.shabti:
		var sh: Dictionary = ws.shabti[sid]
		if str(sh.carried_by) != "" or bool(sh.strike) or str(sh.get("conga", "")) != "":
			continue
		if float(sh.get("protest_until", 0.0)) > ws.play_time:
			if str(sh.status) != "Protestiert gegen die Peitsche":
				sh.status = "Protestiert gegen die Peitsche"
				sh.act = ""
				ev.append(["shabti", sid])
			continue
		var before := _sync_key(sh)
		if _idle_check(ws, sid, sh, dt):
			sh.act = ""   # wer döst oder gestolpert ist, arbeitet nicht
			if _sync_key(sh) != before:
				ev.append(["shabti", sid])
			continue
		var whipped := float(sh.get("whip_until", 0.0)) > ws.play_time
		_tick_one(ws, sid, sh, dt * (Cfg.WHIP_BOOST if whipped else 1.0), ev)
		if _sync_key(sh) != before:
			ev.append(["shabti", sid])
	return ev

## Peitsche: Shabti in Reichweite vor dem Aufseher werden angetrieben. Gibt die getroffenen IDs zurück.
## extra: IDs, die auf jeden Fall getroffen werden (die Träger der Sänfte, in der der Aufseher sitzt)
static func whip(ws: WorldState, origin: Vector3, dir: Vector3, extra: Array = []) -> Array:
	var hit := []
	var d := Vector3(dir.x, 0, dir.z).normalized()
	for sid in ws.shabti:
		var sh: Dictionary = ws.shabti[sid]
		if str(sh.carried_by) != "":
			continue
		var to: Vector3 = (sh.pos as Vector3) - origin
		to.y = 0
		if not sid in extra and (to.length() > Cfg.WHIP_REACH or (to.length() > 1.2 and d.dot(to.normalized()) < 0.55)):
			continue
		hit.append(sid)
		if bool(sh.strike) or float(sh.get("protest_until", 0.0)) > ws.play_time:
			continue
		# Übertreib es: Sie protestieren [V]
		var log: Array = []
		for t in sh.get("whip_log", []):
			if ws.play_time - float(t) < Cfg.WHIP_PROTEST_WINDOW:
				log.append(float(t))
		log.append(ws.play_time)
		if log.size() >= Cfg.WHIP_PROTEST_COUNT:
			sh.protest_until = ws.play_time + Cfg.WHIP_PROTEST_TIME
			sh.whip_until = 0.0
			log = []
		else:
			sh.whip_until = ws.play_time + Cfg.WHIP_TIME
		sh.whip_log = log
	return hit

# --- Sänfte [V Karte: vier Shabti tragen dich, die Peitsche treibt sie an; Rest A] ----------------
## Platz des i-ten Trägers an den Tragstangen (Welt)
static func litter_spot(o: Dictionary, i: int) -> Vector3:
	return (o.pos as Vector3) + (Cfg.LITTER_POLES[i] as Vector3).rotated(Vector3.UP, float(o.rot))

## Standplatz des i-ten Trägers, während jemand mitfährt (0.9.78): Auf der Pyramide steht jeder auf der Stufe
## unter seinem Platz (vorne eine höher, hinten eine tiefer), sonst auf der Höhe der Sänfte [A, Klettern der Sänfte nicht im Video].
static func litter_bearer_pos(ws: WorldState, o: Dictionary, i: int) -> Vector3:
	var spot := litter_spot(o, i)
	if surface_height(ws, o.pos) > 0.0:
		spot.y = surface_height(ws, spot)
	return spot

## Träger der Sänfte in fester Reihenfolge (höchstens vier)
static func litter_bearers(ws: WorldState, oid: int) -> Array:
	var out := []
	for sid in ws.shabti:
		if int(ws.shabti[sid].job) == oid and str(ws.shabti[sid].carried_by) == "" and out.size() < Cfg.LITTER_BEARERS:
			out.append(sid)
	return out

## Warum die Sänfte nicht losgehen kann ("" = bereit)
static func litter_block(ws: WorldState, oid: int) -> String:
	var o: Dictionary = ws.objects[oid]
	var b := litter_bearers(ws, oid)
	if b.size() < Cfg.LITTER_BEARERS:
		return "Braucht %d Shabti als Träger (%d/%d) – setz sie mit Linksklick an die Sänfte." % [Cfg.LITTER_BEARERS, b.size(), Cfg.LITTER_BEARERS]
	for sid in b:
		var sh: Dictionary = ws.shabti[sid]
		if bool(sh.strike):
			return "Die Träger streiken – erst Lohn, dann Sänfte."
		if float(sh.get("protest_until", 0.0)) > ws.play_time:
			return "Die Träger protestieren gegen die Peitsche."
		if str(sh.get("conga", "")) != "":
			return "Die Träger tanzen gerade Polonaise."
	if str(o.get("rider", "")) == "":
		for i in b.size():
			var to: Vector3 = (ws.shabti[b[i]].pos as Vector3) - litter_spot(o, i)
			to.y = 0.0
			if to.length() > Cfg.LITTER_READY_DIST:
				return "Die Träger sind noch auf dem Weg zur Sänfte."
	return ""

## Tempo der Sänfte in m/s: Der langsamste Träger gibt es vor; angetriebene laufen schneller [A]
static func litter_speed(ws: WorldState, oid: int) -> float:
	if litter_block(ws, oid) != "":
		return 0.0
	var v := INF
	for sid in litter_bearers(ws, oid):
		var sh: Dictionary = ws.shabti[sid]
		var whipped := float(sh.get("whip_until", 0.0)) > ws.play_time
		v = minf(v, speed(ws, sh) * (Cfg.WHIP_BOOST if whipped else 1.0))
	return v

## Antwort-Art eines Shabti auf die Peitsche: 0 angetrieben, 1 Streik, 2 Protest
static func whip_kind(ws: WorldState, sh: Dictionary) -> int:
	if bool(sh.strike):
		return 1
	return 2 if float(sh.get("protest_until", 0.0)) > ws.play_time else 0

## Arbeitsbewegung der Figur (0.9.28, nur Anzeige, eigenes Aussehen): "" steht/läuft, "bow" beugt sich
## im Takt vor (schöpfen, schüren, polieren, setzen, kurbeln), "rock" schaukelt (Sieb, Wiege), "push" stemmt sich
## gegen etwas (Schleifrad, Tretrad, Laufband), "scrub" sitzt auf dem Hocker und schrubbt (Polierstein).
## Wird in jedem Schritt neu bestimmt, ebenso "face" (Blickrichtung am festen Arbeitsplatz, sonst fehlt das Feld).
const ACTS := ["", "bow", "rock", "push", "scrub"]

static func _tick_one(ws: WorldState, sid: int, sh: Dictionary, dt: float, ev: Array) -> void:
	sh.act = ""
	sh.erase("face")
	sh.erase("sit")
	sh.erase("step")
	var job := int(sh.job)
	if ws.held.has(job):
		sh.status = "Wartet – der Posten wird gerade getragen"
		return
	if job < 0 or not ws.objects.has(job):
		sh.job = -1
		sh.status = "Ohne Aufgabe – stell einen Arbeitsposten oder ein Gebäude mit Mannschaft auf"
		return
	var o: Dictionary = ws.objects[job]
	sh.timer = float(sh.timer) - dt
	match o.type:
		"arbeitsposten":
			match str(o.mode):
				"bauen": _job_build(ws, sid, sh, o, dt, ev)
				"schlammen": _job_mud(ws, sid, sh, o, dt, ev)
				_: _job_haul(ws, sid, sh, o, dt, ev)
		"polierstein":
			_job_polierstein(ws, sid, sh, job, o, dt, ev)
		"schreiberbank":
			_job_polish(ws, sid, sh, job, o, dt, ev)
		"polierrad":
			if int(job) >= 0 and _crew_index(ws, sid, job) >= MachineSim.seats(o):
				sh.status = "Kein Platz mehr an den Speichen"
				return
			if not _take_spot(ws, sh, o, _crew_index(ws, sid, job), dt):
				sh.status = "Läuft zum Schleifrad"
				return
			sh.status = "Schiebt das Schleifrad" if not (o.inp as Array).is_empty() else "Wartet am Schleifrad auf Lehmziegel"
			sh.act = "push" if not (o.inp as Array).is_empty() else ""
		"goldtiegel":
			if int(job) >= 0 and _crew_index(ws, sid, job) >= MachineSim.seats(o):
				sh.status = "Kein Platz mehr am Tiegel"
				return
			if not _move(ws, sh, o.pos, dt):
				sh.status = "Läuft zur Goldschmelze"
				return
			sh.status = "Hält das Feuer heiß (%d %%)" % int(round(float(o.heat) * 100.0))
			sh.act = "bow"
		"siebschale":
			if int(job) >= 0 and _crew_index(ws, sid, job) >= MachineSim.seats(o):
				sh.status = "Kein Platz mehr an der Waschpfanne"
				return
			_job_sieve(ws, sid, sh, o, dt, ev)
		"glasurofen", "wiegesieb":
			if int(job) >= 0 and _crew_index(ws, sid, job) >= MachineSim.seats(o):
				sh.status = "Kein Platz mehr am %s" % Cfg.PLANS[o.type].name
				return
			if not _move(ws, sh, o.pos, dt):
				sh.status = "Läuft zum %s" % Cfg.PLANS[o.type].name
				return
			if o.type == "glasurofen":
				sh.status = "Schürt das Feuer" if not (o.inp as Array).is_empty() else "Wartet am Ofen auf polierte Ziegel"
				sh.act = "bow" if not (o.inp as Array).is_empty() else ""
			else:
				sh.status = "Schaukelt die Wiege" if int(o.ton) > 0 else "Wartet am Schüttelsieb auf Ton"
				sh.act = "rock" if int(o.ton) > 0 else ""
		"obelisk", "anubis", "tempel", "sphinx", "koloss":
			var mi := _crew_index(ws, sid, job)
			if mi >= MachineSim.seats(o):
				sh.status = "Keine Gebetsmatte mehr frei"
				return
			if not _move(ws, sh, mat_spot(o, mi), dt):
				sh.status = "Läuft zur Gebetsmatte"
				return
			if not ws.blessings.has(str(o.type)):
				sh.status = "Wartet, bis das Monument gefüllt ist"
				sh.act = ""
				return
			sh.status = "Betet vor %s" % Cfg.PLANS[o.type].name
			sh.act = "bow"
		"saenfte":
			var i := _crew_index(ws, sid, job)
			if i >= Cfg.LITTER_BEARERS:
				sh.status = "Kein Platz mehr an den Tragstangen"
				return
			var spot := litter_spot(o, i)
			if str(o.get("rider", "")) != "":
				sh.pos = litter_bearer_pos(ws, o, i)   # die Träger gehen mit, auf der Pyramide Stufe für Stufe
				sh.status = "Trägt %s in der Sänfte" % str(o.rider)
			elif _move(ws, sh, spot, dt):
				sh.pos = spot          # die letzten Schritte: an die Tragstange treten
				sh.status = "Wartet an der Sänfte"
			else:
				sh.status = "Läuft zur Sänfte"
		"tretrad":
			var lane := _crew_index(ws, sid, job)
			if lane >= MachineSim.slots(o):
				sh.status = "Kein Platz mehr im Tretrad"
				return
			var at: Vector3 = (o.pos as Vector3) + Vector3([0.0, -0.7, 0.7][mini(lane, 2)], 0.0, 0.0).rotated(Vector3.UP, float(o.rot))   # nebeneinander auf der Achse
			if not _move(ws, sh, at, dt):
				sh.status = "Läuft zum Tretrad"
				return
			sh.pos = at
			sh.status = "Läuft im Tretrad (%s U/min)" % PowerSim._n(PowerSim.shabti_rpm(sh))
			sh.act = "push"
		"handkurbel", "wasserrad":
			if not _move(ws, sh, o.pos, dt):
				sh.status = "Läuft zum %s" % Cfg.PLANS[o.type].name
				return
			sh.status = {"handkurbel": "Kurbelt", "wasserrad": "Pflegt das Strömungsrad"}[o.type]
			sh.act = {"handkurbel": "bow", "wasserrad": ""}[o.type]
		"hantelbank", "laufband":
			var lane := _crew_index(ws, sid, job)
			if lane >= MachineSim.slots(o):
				sh.status = "Kein Platz mehr auf dem Laufband"
				return
			var at := train_spot(o, lane)
			if not _move(ws, sh, at, dt):
				sh.status = "Läuft zum Training"
				return
			sh.pos = at
			var stat := "str" if o.type == "hantelbank" else "spd"
			sh.xp = int(sh.xp) + maxi(1, int(round(1.0 * dt * work_mult(ws, sid) * 10.0 * (2.0 if has_trait(sh, "kraftsportler") else 1.0) * learn_mult(ws) * learn_trait(sh) * float(MachineSim.level_value(o, "xp")))))
			var need := Cfg.shabti_xp_need(int(sh[stat])) * 10   # intern ×10, Anzeige in XP
			if int(sh.xp) >= need:
				sh.xp = 0
				sh[stat] = int(sh[stat]) + 1
				ev.append(["feed", "%s: %s %d" % [sh.name, "Stärke" if stat == "str" else "Tempo", int(sh[stat])]])
			sh.status = "Trainiert %s (%d %%)" % ["Stärke" if stat == "str" else "Tempo", int(100.0 * float(sh.xp) / need)]
			sh.act = "bow" if stat == "str" else "push"

## Schleppen [V]: fertige Ziegel aus Formen in Kisten und Lager.
static func _job_haul(ws: WorldState, sid: int, sh: Dictionary, post: Dictionary, dt: float, ev: Array) -> void:
	var load: Array = sh.load
	var rack := _nearest(ws, sh.pos, post,"rack", _rack_ready)
	if load.size() > 0 and (load.size() >= carry_cap(ws, sh) or rack < 0):
		var cr := _nearest(ws, sh.pos, post,STORES, _store_free)
		if cr < 0:
			sh.status = "Keine freie Kiste und kein Lager in Reichweite"
			return
		if not _move(ws, sh, ws.objects[cr].pos, dt):
			sh.status = "Bringt %d Ziegel %s" % [load.size(), "ins Lager" if ws.objects[cr].type == "lager" else "zur Kiste"]
			return
		if _stumble(ws, sh):
			load.clear()
			return
		var c: Dictionary = ws.objects[cr]
		while load.size() > 0 and _store_free(c):
			(c.bricks as Array).append(load.pop_back())
		work_done(ws, sh, ev, sid)
		ev.append(["obj", cr])
		return
	if rack < 0:
		sh.status = "Wartet: keine fertigen Ziegel in Reichweite" if _nearest(ws, sh.pos, post,"rack", func(_r): return true) >= 0 else "Kein Formgestell in Reichweite"
		return
	if not _move(ws, sh, ws.objects[rack].pos, dt):
		sh.status = "Holt fertige Ziegel"
		return
	var cap := carry_cap(ws, sh)
	for m in ws.objects[rack].molds:
		if int(m.state) == WorldState.MOLD_READY and load.size() < cap:
			load.append(WorldState.take_mold(m))
	ev.append(["obj", rack])

## Schlammen [V]: Lehm an der Tongrube holen und in leere Formen gießen.
static func _job_mud(ws: WorldState, sid: int, sh: Dictionary, post: Dictionary, dt: float, ev: Array) -> void:
	var need := _nearest(ws, sh.pos, post,"rack", _rack_needs_clay)
	if int(sh.clay) <= 0:
		if need < 0:
			sh.status = "Wartet: alle Formen voll" if _nearest(ws, sh.pos, post,"rack", func(_r): return true) >= 0 else "Kein Formgestell in Reichweite"
			return
		var bank := Vector3(clampf(sh.pos.x, -36.0, 36.0), 0.0, BANK_Z + 2.0)
		if not _move(ws, sh, bank, dt):
			sh.status = "Läuft zur Tongrube"
			sh.timer = scoop_time(sh)
			return
		sh.status = "Schöpft Lehm"
		sh.act = "bow"
		if float(sh.timer) <= 0.0:
			sh.clay = clay_cap(ws, sh)
		return
	if need < 0:
		sh.status = "Wartet mit %.1f kg Lehm: alle Formen voll" % (int(sh.clay) / 1000.0)
		return
	if not _move(ws, sh, ws.objects[need].pos, dt):
		sh.status = "Trägt %.1f kg Lehm zur Form" % (int(sh.clay) / 1000.0)
		return
	if int(sh.clay) >= clay_cap(ws, sh) and _stumble(ws, sh):   # nur mit vollem Korb, einmal je Gang
		sh.clay = 0
		return
	var used := ws.pour_into_rack(need, int(sh.clay))
	sh.clay = int(sh.clay) - used
	if used > 0:
		work_done(ws, sh, ev, sid)
	ev.append(["obj", need])

## Siebschale [V „ein Shabti siebt auch, langsamer“]: holt Ton an der Grube, gießt ihn ein und wiegt die Schale.
static func _job_sieve(ws: WorldState, sid: int, sh: Dictionary, o: Dictionary, dt: float, ev: Array) -> void:
	var oid := int(sh.job)
	if int(o.ton) <= 0 and int(sh.clay) <= 0:
		var bank := Vector3(clampf(sh.pos.x, -36.0, 36.0), 0.0, BANK_Z + 2.0)
		if not _move(ws, sh, bank, dt):
			sh.status = "Holt Ton für die Waschpfanne"
			sh.timer = scoop_time(sh)
			return
		sh.status = "Schöpft Ton"
		sh.act = "bow"
		if float(sh.timer) <= 0.0:
			sh.clay = clay_cap(ws, sh)
		return
	if not _take_spot(ws, sh, o, _crew_index(ws, sid, oid), dt):
		sh.status = "Trägt %s kg Ton zur Waschpfanne" % PowerSim._n(int(sh.clay) / 1000.0) if int(sh.clay) > 0 else "Läuft zur Waschpfanne"
		return
	if int(sh.clay) > 0:
		sh.clay = int(sh.clay) - GoldSim.pour(o, int(sh.clay))
		ev.append(["obj", oid])
	if int(o.pan) >= GoldSim.pan_cap(o):
		sh.status = "Schale voll – nimm die Goldplättchen heraus"
		return
	# zweiter Platz bringt etwas weniger [V „×1, +0,6, …“]
	var seat_w: float = Cfg.POLIERRAD_SEAT_WEIGHT[clampi(_crew_index(ws, sid, sh.job), 0, Cfg.POLIERRAD_SEAT_WEIGHT.size() - 1)]
	var got := GoldSim.wash(o, Cfg.SIEB_SHABTI_G_PER_S * seat_w * GoldSim.wash_mult(o) * work_mult(ws, sid) * trait_mult(sh, "siebschale") * (2.0 if has_trait(sh, "goldwaescher") else 1.0) * dt,
		GoldSim.flakes_per_kg(o) * scarab_mult([sh]), 1.0)
	sh.status = "Siebt Ton (%d %% gewaschen)" % GoldSim.washed_pct(o)
	sh.act = "rock"
	if got > 0:
		work_done(ws, sh, ev, sid)
		ev.append(["obj", oid])

static func _job_build(ws: WorldState, sid: int, sh: Dictionary, post: Dictionary, dt: float, ev: Array) -> void:
	var load: Array = sh.load
	if load.is_empty():
		var cr := _nearest(ws, sh.pos, post,STORES, _store_has)
		if cr < 0:
			sh.status = "Keine Ziegel in Kisten oder Lagern in Reichweite"
			return
		if not _move(ws, sh, ws.objects[cr].pos, dt):
			sh.status = "Holt Ziegel aus %s" % ("dem Lager" if ws.objects[cr].type == "lager" else "der Kiste")
			return
		var c: Dictionary = ws.objects[cr]
		var cap := carry_cap(ws, sh)
		while (c.bricks as Array).size() > 0 and load.size() < cap:
			load.append((c.bricks as Array).pop_back())
		sh.tgt = -1
		ev.append(["obj", cr])
		return
	var cell := int(sh.tgt)
	if cell < 0 or not ws.can_place(cell, true):
		var dizzy := has_trait(sh, "schwindelkopf")
		cell = find_build_cell(ws, post.pos, sh.pos, Cfg.TRAIT_HEIGHT_LAYERS if dizzy else 999, post_range(post))
		sh.tgt = cell
		if cell < 0:
			sh.status = "Traut sich nicht höher als Schicht %d" % Cfg.TRAIT_HEIGHT_LAYERS if dizzy and ws.current_layer() >= Cfg.TRAIT_HEIGHT_LAYERS \
				else "Keine freie Stelle der Pyramide in Reichweite – Posten näher an die Pyramide stellen"
			return
	var cpos := ws.layout.id_center(cell)
	if _hdist(sh.pos, cpos) > 3.2:
		_move(ws, sh, cpos, dt)
		sh.status = "Trägt %d Ziegel zur Pyramide" % load.size()
		return
	sh.status = "Setzt Ziegel"
	sh.act = "bow"
	if float(sh.timer) > 0.0:
		return
	sh.timer = Cfg.SHABTI_PLACE_INTERVAL / work_mult(ws, sid) / (1.5 if has_trait(sh, "meistermaurer") else 1.0) / trait_mult(sh, "bauen")
	var mat: int = load.pop_back()
	ws.apply_place(cell, mat)
	ws.shabti_placed += 1
	work_done(ws, sh, ev, sid)
	sh.tgt = -1
	ev.append(["placed", cell, mat])

## Polierstein (0.9.39): fertige Ziegel in die Kiste, sonst schrubben, sonst Lehmziegel aus der Kiste holen.
## Langsamer als ein Spieler [V Karte „poliert langsam von allein“; Tempo A].
static func _job_polierstein(ws: WorldState, sid: int, sh: Dictionary, oid: int, o: Dictionary, dt: float, ev: Array) -> void:
	var seat := _crew_index(ws, sid, oid)
	if seat >= MachineSim.slots(o):
		sh.status = "Kein Platz mehr am Polierstein"
		return
	if not _take_spot(ws, sh, o, seat, dt):
		sh.status = "Läuft zum Polierstein"
		return
	var crate := _nearest(ws, sh.pos, o.pos, STORES, func(_c): return true)
	if int(o.pol) > 0 and crate >= 0 and _store_free(ws.objects[crate]):
		(ws.objects[crate].bricks as Array).append(Cfg.MAT_POLISHED)
		o.pol = int(o.pol) - 1
		work_done(ws, sh, ev, sid)
		ev.append(["obj", oid])
		ev.append(["obj", crate])
		return
	if int(o.mud) > 0 and int(o.pol) < int(WorldState.polish_caps(o)[1]):
		var m := 0.6 * work_mult(ws, sid) * trait_mult(sh, "polierstein") * (2.0 if has_trait(sh, "meisterpolierer") else 1.0)
		ws.add_polish(oid, Cfg.POLISH_MAX_RATE * m * dt)
		sh.status = "Poliert (%d %%)" % int(float(o.progress) * 100)
		sh.act = "scrub"
		ev.append(["obj", oid])
		return
	if int(o.pol) > 0:
		sh.status = "Kiste voll oder fehlt – polierte Ziegel liegen bereit"
		return
	if crate < 0:
		sh.status = "Keine Ziegelkiste in der Nähe für Nachschub"
		return
	var bricks: Array = ws.objects[crate].bricks
	var idx := bricks.rfind(Cfg.MAT_PLAIN)
	if idx < 0:
		sh.status = "Wartet auf Lehmziegel in der Kiste"
		return
	bricks.remove_at(idx)
	o.mud = int(o.mud) + 1
	ev.append(["obj", oid])
	ev.append(["obj", crate])

static func _job_polish(ws: WorldState, sid: int, sh: Dictionary, oid: int, o: Dictionary, dt: float, ev: Array) -> void:
	if not _move(ws, sh, o.pos, dt):
		sh.status = "Läuft zur Ritzbank"
		return
	# Ritzbank (0.9.45): Ausgangsfach in die Kiste leeren, sonst schnitzen, sonst Lehmziegel holen [A Reihenfolge]
	var crate := _nearest(ws, sh.pos, o.pos, STORES, func(_c): return true)
	var out: Array = o.out
	if not out.is_empty() and crate >= 0 and _store_free(ws.objects[crate]):
		(ws.objects[crate].bricks as Array).append(out.pop_back())
		work_done(ws, sh, ev, sid)
		ev.append(["obj", oid])
		ev.append(["obj", crate])
	elif WorldState.carve_piece(o) != 0 and out.size() < Cfg.CARVE_OUT:
		var m := work_mult(ws, sid) * trait_mult(sh, str(o.type)) * (2.0 if has_trait(sh, "meisterpolierer") else 1.0)
		ws.add_polish(oid, m * dt / (Cfg.SHABTI_CARVE_TIME * Cfg.SCHREIBER_RATE))   # add_polish rechnet × SCHREIBER_RATE
		sh.status = "Schnitzt (%d %%)" % int(float(o.progress) * 100)
		sh.act = "bow"
		ev.append(["obj", oid])
	elif not out.is_empty():
		sh.status = "Kiste voll oder fehlt – Ausgangsfach ist voll"
	elif crate < 0:
		sh.status = "Keine Ziegelkiste in der Nähe für Nachschub"
	else:
		var bricks: Array = ws.objects[crate].bricks
		var idx := bricks.rfind(Cfg.MAT_PLAIN)
		if idx < 0:
			sh.status = "Wartet auf Lehmziegel in der Kiste"
			return
		bricks.remove_at(idx)
		(o.inp as Array).append(Cfg.MAT_PLAIN)
		ev.append(["obj", oid])
		ev.append(["obj", crate])
