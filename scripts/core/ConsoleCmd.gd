class_name ConsoleCmd
## Konsole (0.9.9, Wunsch von Nick – im Original nicht vorhanden): Hilfsbefehle für den Fall, dass etwas
## verbuggt ist. Sie wirkt nur, wenn der Host sie in den Einstellungen erlaubt (Prüfung in World.req_console).
## Reine Logik ohne Nodes und ohne Autoloads: Befehle, die nur den Spielzustand ändern, führt run() selbst aus.
## Befehle, die Netz, Spielerfigur oder Dateien brauchen, meldet run() als "action"; die erledigt World.gd.
## Die Befehlsliste steht auch in docs/KONSOLE.md und in Einstellungen → Spiel (beide aus COMMANDS).

## [Befehl, Argumente, Beschreibung] – Reihenfolge = Anzeige
const COMMANDS := [
	["hilfe", "", "Zeigt alle Befehle."],
	["geld", "<Zahl>", "Legt Münzen in die Teamkasse, negativ nimmt welche heraus (höchstens 1.000.000 auf einmal)."],
	["karten", "", "Listet die Händlerkarten mit ihrem Kürzel."],
	["karte", "<Kürzel>", "Gibt dem Team eine Händlerkarte gratis, z. B. „karte goldhandschuhe“."],
	["haendler", "", "Holt den Händler sofort an den Nil-Kai."],
	["befreien", "", "Setzt dich zurück ins Lager, wenn du irgendwo feststeckst."],
	["speichern", "", "Speichert das Spiel sofort."],
	["zurueck", "", "Lädt den zuletzt gespeicherten Stand. Alles seit dem letzten Speichern geht verloren."],
	["zurueck sicherung", "", "Lädt den Stand davor (die Sicherungskopie vom vorletzten Speichern)."],
]

## Zerlegt eine Eingabe: Kleinbuchstaben, „/“ vorne erlaubt, Umlaute wie „zurück“ oder „händler“ gehen auch.
static func parse(line: String) -> Dictionary:
	var parts := line.strip_edges().to_lower().split(" ", false)
	if parts.is_empty():
		return {"cmd": "", "args": []}
	var cmd := parts[0].trim_prefix("/").replace("ä", "ae").replace("ö", "oe").replace("ü", "ue")
	var args := []
	for i in range(1, parts.size()):
		args.append(parts[i])
	return {"cmd": cmd, "args": args}

## Führt einen Befehl aus. Rückgabe: {ok, text, cmd} und je nach Befehl
## sync ("coins" | "trader") = was World verteilen muss, id = Kartenkürzel,
## action ("free" | "save" | "reload" | "trader_call") = was World selbst erledigen muss, backup = Sicherung laden.
static func run(ws: WorldState, line: String) -> Dictionary:
	var p := parse(line)
	var cmd: String = p.cmd
	var args: Array = p.args
	match cmd:
		"":
			return _r(cmd, false, "")
		"hilfe", "help", "?":
			return _r(cmd, true, help_text())
		"geld":
			if args.is_empty() or not str(args[0]).is_valid_int():
				return _r(cmd, false, "So geht es: geld <Zahl>, z. B. geld 5000")
			var n := clampi(int(args[0]), -Cfg.CONSOLE_MAX_COINS, Cfg.CONSOLE_MAX_COINS)
			var before := ws.coins
			ws.coins = maxi(0, ws.coins + n)
			var r := _r(cmd, true, "Teamkasse: %s → %s Münzen" % [fmt(before), fmt(ws.coins)])
			r.sync = "coins"
			return r
		"karten":
			var lines := ["Händlerkarten (Kürzel – Name):"]
			for id in Cfg.TRADER_CARDS:
				lines.append("  %s – %s" % [id, Cfg.TRADER_CARDS[id].name])
			return _r(cmd, true, "\n".join(lines))
		"karte":
			if args.is_empty():
				return _r(cmd, false, "So geht es: karte <Kürzel>. Die Kürzel zeigt „karten“.")
			var id := str(args[0])
			if not Cfg.TRADER_CARDS.has(id):
				return _r(cmd, false, "Diese Karte gibt es nicht: „%s“. Die Kürzel zeigt „karten“." % id)
			if id == "shabti_tausch":   # wirkt erst beim Abliefern des Shabti am Kai, per Befehl gäbe es nichts
				return _r(cmd, false, "„%s“ wirkt nur beim Handel am Kai (Shabti abliefern)." % Cfg.TRADER_CARDS[id].name)
			if not ws.trader_grant(id):
				return _r(cmd, false, "„%s“ hat das Team schon (oder auf höchster Stufe)." % Cfg.TRADER_CARDS[id].name)
			var r2 := _r(cmd, true, "„%s“ gratis bekommen." % Cfg.TRADER_CARDS[id].name)
			r2.sync = "trader"
			r2.id = id
			return r2
		"haendler", "befreien", "speichern":
			var r3 := _r(cmd, true, "")
			r3.action = {"haendler": "trader_call", "befreien": "free", "speichern": "save"}[cmd]
			return r3
		"zurueck":
			var r4 := _r(cmd, true, "")
			r4.action = "reload"
			r4.backup = not args.is_empty() and str(args[0]) in ["sicherung", "backup"]
			return r4
	return _r(cmd, false, "Unbekannter Befehl „%s“. „hilfe“ zeigt alle Befehle." % cmd)

static func _r(cmd: String, ok: bool, text: String) -> Dictionary:
	return {"cmd": cmd, "ok": ok, "text": text}

## Zählt der Befehl als Eingriff ins Spiel? Dann sehen ihn alle im Ereignisfeld (Hilfe und Listen nicht).
static func is_visible_to_all(cmd: String) -> bool:
	return not cmd in ["", "hilfe", "help", "?", "karten"]

## Befehlsliste als Klartext (Konsole).
static func help_text() -> String:
	var lines := ["Befehle:"]
	for c in COMMANDS:
		lines.append("  %s – %s" % [(c[0] + " " + c[1]).strip_edges(), c[2]])
	return "\n".join(lines)

## Befehlsliste mit BBCode (Einstellungen und Hilfe).
static func help_bbcode() -> String:
	var t := ""
	for c in COMMANDS:
		t += "[color=#f3c45a]%s[/color] – %s\n" % [(c[0] + " " + c[1]).strip_edges().replace("[", "[lb]"), c[2]]
	return t

## Zahl mit Tausenderpunkt (ohne Ui, damit es unter -s läuft).
static func fmt(n: int) -> String:
	var s := str(absi(n))
	var out := ""
	while s.length() > 3:
		out = "." + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return ("-" if n < 0 else "") + s + out
