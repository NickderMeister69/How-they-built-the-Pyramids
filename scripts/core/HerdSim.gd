class_name HerdSim
## Teeküche [V v2 0:55:46–0:56:50]: zwei Zutaten aus dem Teamvorrat ins Glas gießen, am Feuer brauen
## (Rechtsklick facht an), fertig gibt es ein Tablett mit vier Gläsern. Jedes Glas wirkt auf den, der es trinkt.
## Reine Logik ohne Nodes und Autoloads. Werte in Cfg (HERD_*, DRINK_*).
##
## Teeküche (Objekt "herd"):  stage "" | "brau" | "fertig", drink, q, prog, heat, fx, a, b, share
## Tablett  (Objekt "tablett"): drink, q, fx, left, a, b, share
## Spieler: drinks = {Wirkung: bis play_time}, belly = [bis play_time, …]

const SIDE := "wackel"
const MYSTERY := "raetsel"
const BRAUSE := "brause"   # Perlbrause aus der Proviant-Kiste (0.9.18)

## Rezept für zwei Zutaten (Reihenfolge egal), sonst "" (= Rätselbrühe)
static func recipe_for(a: String, b: String) -> String:
	for rid in Cfg.HERD_RECIPES:
		var r: Dictionary = Cfg.HERD_RECIPES[rid]
		if (r.a == a and r.b == b) or (r.a == b and r.b == a):
			return rid
	return ""

## Anteil der ersten Rezeptzutat, den das Musterglas zeigt (Rätselbrühe: halb und halb)
static func target_share(rid: String) -> float:
	return float(Cfg.HERD_RECIPES[rid].mix) if Cfg.HERD_RECIPES.has(rid) else 0.5

## share_a = Anteil von Zutat a am Gegossenen; umgerechnet auf die erste Zutat des Rezepts
static func recipe_share(rid: String, a: String, share_a: float) -> float:
	if Cfg.HERD_RECIPES.has(rid) and str(Cfg.HERD_RECIPES[rid].a) != a:
		return 1.0 - share_a
	return share_a

## Farbe des Getränks: Mischung der beiden Zutatenfarben
static func mix_color(a: String, b: String, share_a: float) -> Color:
	var ca: Color = Cfg.HERD_INGREDIENTS.get(a, {"col": Color.GRAY}).col
	var cb: Color = Cfg.HERD_INGREDIENTS.get(b, {"col": Color.GRAY}).col
	return cb.lerp(ca, clampf(share_a, 0.0, 1.0))

## Farbe 0..1: wie nah das Mischverhältnis am Musterglas liegt
static func colour_score(rid: String, a: String, share_a: float) -> float:
	var d := absf(recipe_share(rid, a, share_a) - target_share(rid))
	return clampf(1.0 - d / Cfg.HERD_COLOUR_TOL, 0.0, 1.0)

## Füllung 0..1: bis zum Strich (1,0) zählt jeder Anteil, darüber gibt es Abzug [A]
static func fill_score(fill: float) -> float:
	if fill <= 1.0:
		return clampf(fill, 0.0, 1.0)
	return clampf(1.0 - (fill - 1.0) * 3.0, 0.0, 1.0)

static func quality(fill: float, colour: float) -> float:
	return clampf(Cfg.HERD_W_FILL * fill_score(fill) + (1.0 - Cfg.HERD_W_FILL) * colour, 0.0, 1.0)

static func grade(q: float) -> String:
	for g in Cfg.HERD_GRADES:
		if q < float(g[0]):
			return str(g[1])
	return str(Cfg.HERD_GRADES[-1][1])

static func grade_text(q: float) -> String:
	return "%s – %d %%" % [grade(q), int(round(q * 100.0))]

## Werte eines Getränks: Rezept, Perlbrause oder Rätselbrühe ({name, fx, time})
static func drink_def(drink: String) -> Dictionary:
	if Cfg.HERD_RECIPES.has(drink):
		return Cfg.HERD_RECIPES[drink]
	if drink == BRAUSE:
		return Cfg.BRAUSE
	return Cfg.HERD_MYSTERY

static func drink_name(drink: String) -> String:
	return str(drink_def(drink).name)

static func drink_fx(drink: String) -> String:
	return str(drink_def(drink).fx)

## Proviant-Kiste vom Händler: Daten für ein Objekt "tablett" mit sechs Flaschen [V]
static func provision_crate() -> Dictionary:
	return {"drink": BRAUSE, "q": 1.0, "fx": BRAUSE, "left": Cfg.PROVISION_BOTTLES, "a": "", "b": "", "share": 0.5}

static func is_crate(tray: Dictionary) -> bool:
	return str(tray.get("drink", "")) == BRAUSE

## Was man einem Freund reicht: „eine Flasche Perlbrause“ oder „ein Glas Dattelkühle“
static func serve_noun(tray: Dictionary) -> String:
	if is_crate(tray):
		return "eine Flasche %s" % Cfg.BRAUSE.name
	return "ein Glas %s" % drink_name(str(tray.get("drink", "")))

## Zutat im Teamvorrat? Händlerware erst, wenn das Team sie beim Nilhändler gekauft hat [V „Trader“ ausgegraut].
static func in_pantry(ws: WorldState, id: String) -> bool:
	if not Cfg.HERD_INGREDIENTS.has(id):
		return false
	return not Cfg.HERD_INGREDIENTS[id].get("trader", false) or ws.pantry.has(id)

static func known(ws: WorldState, rid: String) -> bool:
	return ws.recipes.has(rid)

# --- Brauen ----------------------------------------------------------------------
## Gießen fertig: Getränk ansetzen. Gibt {err} oder {drink, q, new} zurück.
## mystery_pick: welche Wirkung eine Rätselbrühe hat ("" = keine) – der Server würfelt sie.
static func start_brew(ws: WorldState, o: Dictionary, a: String, b: String, fill: float, share_a: float, mystery_pick := "") -> Dictionary:
	if str(o.get("stage", "")) != "":
		return {"err": "Auf dem Feuer steht schon etwas." if str(o.stage) == "brau" else "Erst das Tablett nehmen."}
	if not in_pantry(ws, a) or not in_pantry(ws, b):
		return {"err": "Diese Zutat gibt es nur beim Händler."}
	fill = clampf(fill, 0.0, Cfg.HERD_FILL_MAX)
	share_a = clampf(share_a, 0.0, 1.0)
	var rid := recipe_for(a, b)
	var q := quality(fill, colour_score(rid, a, share_a))
	o.stage = "brau"
	o.drink = rid if rid != "" else MYSTERY
	o.fx = rid if rid != "" else mystery_pick
	o.q = q
	o.prog = 0.0
	o.heat = Cfg.HERD_HEAT_START
	o.a = a
	o.b = b
	o.share = share_a
	var is_new := rid != "" and not ws.recipes.has(rid)
	if is_new:
		ws.recipes.append(rid)
	return {"drink": str(o.drink), "q": q, "new": is_new}

static func blow(o: Dictionary) -> void:
	if str(o.get("stage", "")) == "brau":
		o.heat = minf(1.0, float(o.heat) + Cfg.HERD_BLOW_HEAT)

## Server-Schritt. Gibt {changed: [oid], done: [oid]} zurück.
static func tick(ws: WorldState, dt: float) -> Dictionary:
	var changed := []
	var done := []
	for oid in ws.objects:
		var o: Dictionary = ws.objects[oid]
		if str(o.type) != "herd" or str(o.get("stage", "")) != "brau":
			continue
		var before := [int(float(o.prog) * 20.0), int(float(o.heat) * 20.0)]
		o.prog = minf(1.0, float(o.prog) + dt * float(o.heat) / Cfg.HERD_BREW_TIME)
		o.heat = maxf(0.0, float(o.heat) - Cfg.HERD_HEAT_LOSS * dt)
		if float(o.prog) >= 1.0:
			o.stage = "fertig"
			o.heat = 0.0
			done.append(oid)
			changed.append(oid)
		elif before != [int(float(o.prog) * 20.0), int(float(o.heat) * 20.0)]:
			changed.append(oid)
	return {"changed": changed, "done": done}

## Fertiges Getränk vom Herd nehmen: Daten für ein neues Tablett; der Herd ist wieder frei.
static func take_tray(o: Dictionary) -> Dictionary:
	if str(o.get("stage", "")) != "fertig":
		return {}
	var t := {"drink": str(o.drink), "q": float(o.q), "fx": str(o.fx), "left": Cfg.HERD_GLASSES,
		"a": str(o.a), "b": str(o.b), "share": float(o.share)}
	o.stage = ""
	o.prog = 0.0
	o.heat = 0.0
	return t

# --- Trinken -----------------------------------------------------------------------
static func belly(ws: WorldState, pname: String) -> int:
	var n := 0
	for u in ws.ensure_player(pname).get("belly", []):
		if float(u) > ws.play_time:
			n += 1
	return n

static func active(ws: WorldState, pname: String, fx: String) -> bool:
	return float(ws.ensure_player(pname).get("drinks", {}).get(fx, 0.0)) > ws.play_time

## Ein Glas vom Tablett trinken. Gibt "" oder den Grund zurück, warum nicht.
## friend = true: jemand anderes reicht es pname (die Meldung geht an den, der reicht).
static func drink(ws: WorldState, pname: String, tray: Dictionary, friend := false) -> String:
	if int(tray.get("left", 0)) <= 0:
		return "Die Kiste ist leer." if is_crate(tray) else "Das Tablett ist leer."
	if belly(ws, pname) >= Cfg.BELLY_MAX:
		if friend:
			return "%s hat den Bauch schon voll." % pname
		return "Dein Bauch ist voll – warte, bis ein Getränk verdaut ist."
	var p := ws.ensure_player(pname)
	var drinks: Dictionary = p.get("drinks", {}).duplicate()
	var bel := []
	for u in p.get("belly", []):
		if float(u) > ws.play_time:
			bel.append(float(u))
	# abgelaufene Wirkungen aufräumen
	for k in drinks.keys():
		if float(drinks[k]) <= ws.play_time:
			drinks.erase(k)
	var drink_id := str(tray.drink)
	var fx := str(tray.get("fx", drink_id))
	var dur := float(drink_def(drink_id).time)
	if fx != "":
		drinks[fx] = ws.play_time + dur
	if float(tray.q) < Cfg.HERD_SIDE_BELOW:
		drinks[SIDE] = ws.play_time + float(Cfg.DRINK_SIDE.time)
	bel.append(ws.play_time + dur)
	p.drinks = drinks
	p.belly = bel
	tray.left = int(tray.left) - 1
	return ""

# --- Wirkungen (für WorldState) ----------------------------------------------------
static func walk_mult(ws: WorldState, pname: String) -> float:
	var m := 1.0
	if active(ws, pname, "sirupsprung"):
		m *= Cfg.DRINK_WALK_MULT
	if active(ws, pname, "honigwasser"):
		m *= Cfg.DRINK_HONEY_WALK
	if active(ws, pname, SIDE):
		m *= Cfg.DRINK_SIDE_WALK
	if active(ws, pname, BRAUSE) and not (ws.ensure_player(pname).get("stack", []) as Array).is_empty():
		m *= Cfg.BRAUSE_CARRY_WALK   # nur mit Ziegeln in der Hand [V]
	return m

## Lehm je Schöpfer ×1,25 mit Perlbrause [V „Schöpfen +25 %“]
static func scoop_mult(ws: WorldState, pname: String) -> float:
	var m := Cfg.BRAUSE_SCOOP if active(ws, pname, BRAUSE) else 1.0
	return m * (Cfg.DRINK_BARLEY_SCOOP if active(ws, pname, "gerstentrunk") else 1.0)

static func jump_mult(ws: WorldState, pname: String) -> float:
	return Cfg.DRINK_JUMP_MULT if active(ws, pname, "sirupsprung") else 1.0

## Klettern (Hochziehen an Stufen und Wänden) mit Zwiebelwasser [A, 0.9.122]; wirkt zusätzlich zum Lauftempo
static func climb_mult(ws: WorldState, pname: String) -> float:
	return Cfg.DRINK_ONION_CLIMB if active(ws, pname, "zwiebelwasser") else 1.0

static func reach_mult(ws: WorldState, pname: String) -> float:
	return Cfg.DRINK_REACH_MULT if active(ws, pname, "schattentee") else 1.0

static func heat_mult(ws: WorldState, pname: String) -> float:
	var m := Cfg.DRINK_HEAT_MULT if active(ws, pname, "dattelkuehle") else 1.0
	return m * (Cfg.DRINK_MILK_HEAT if active(ws, pname, "milchtee") else 1.0)

static func no_faint(ws: WorldState, pname: String) -> bool:
	return active(ws, pname, "schattentee")

## Zeilen für die Segensleiste: [Name, Wirkung, Restsekunden, Nebenwirkung?]
static func drink_rows(ws: WorldState, pname: String) -> Array:
	var rows := []
	var drinks: Dictionary = ws.ensure_player(pname).get("drinks", {})
	for fx in drinks:
		var left := float(drinks[fx]) - ws.play_time
		if left <= 0.0:
			continue
		if fx == SIDE:
			rows.append([str(Cfg.DRINK_SIDE.name), str(Cfg.DRINK_SIDE.fx), left, true])
		elif Cfg.HERD_RECIPES.has(fx) or fx == BRAUSE:
			rows.append([drink_name(fx), drink_fx(fx), left, false])
	return rows

# --- Tooltips (eigene Texte) ---------------------------------------------------------
static func herd_lines(o: Dictionary) -> Array:
	match str(o.get("stage", "")):
		"brau":
			var lines := ["%s · %s" % [drink_name(str(o.drink)), grade_text(float(o.q))],
				"Fortschritt %d %% · Hitze %d %%" % [int(float(o.prog) * 100.0), int(round(float(o.heat) * 100.0))]]
			if float(o.heat) < Cfg.HERD_HEAT_LOW:
				lines.append("Braucht Hitze – ins Feuer pusten")
			return lines
		"fertig":
			return ["Fertig: %s · %s" % [drink_name(str(o.drink)), grade_text(float(o.q))]]
	return []

static func tray_lines(tray: Dictionary) -> Array:
	if is_crate(tray):
		var n := int(tray.left)
		return ["%s · noch %d %s" % [Cfg.BRAUSE.name, n, "Flasche" if n == 1 else "Flaschen"], str(Cfg.BRAUSE.fx), "Nebenwirkung: Rülpsen"]
	var lines := ["%s · %s" % [drink_name(str(tray.drink)), grade_text(float(tray.q))]]
	var fx := str(tray.get("fx", ""))
	if Cfg.HERD_RECIPES.has(fx) and str(tray.drink) != MYSTERY:
		lines.append(str(Cfg.HERD_RECIPES[fx].fx))
	else:
		lines.append(str(Cfg.HERD_MYSTERY.fx))
	if float(tray.q) < Cfg.HERD_SIDE_BELOW:
		lines.append("Nebenwirkung: %s (%s)" % [Cfg.DRINK_SIDE.name, Cfg.DRINK_SIDE.fx])
	lines.append("Noch %d %s" % [int(tray.left), "Glas" if int(tray.left) == 1 else "Gläser"])
	return lines
