class_name DocsGen
## Erzeugt die Spielerdoku in docs/ aus den Spieldaten (seit 0.9.10, vorher von Hand gepflegt).
## Aufruf: tools\docs.ps1 – ein Logik-Test prüft, dass die Dateien zu den Daten passen.
## Keine Autoloads: Die Tastenbelegung kommt aus den Konstanten von Settings.gd.

const FILES := {
	"docs/BAUPLAENE.md": "plans_md",
	"docs/MASCHINEN.md": "machines_md",
	"docs/MONUMENTE.md": "monuments_md",
	"docs/SHABTI.md": "shabti_md",
	"docs/STEUERUNG.md": "controls_md",
	"docs/UPGRADES.md": "upgrades_md",
}
const SETTINGS_PATH := "res://scripts/autoload/Settings.gd"

## Pfad → erzeugter Text für alle Dateien.
static func all() -> Dictionary:
	var out := {}
	for path in FILES:
		out[path] = Callable(DocsGen, FILES[path]).call()
	return out

static func _fmt(n: int) -> String:
	var s := str(absi(n))
	var r := ""
	while s.length() > 3:
		r = "." + s.right(3) + r
		s = s.left(s.length() - 3)
	return ("-" if n < 0 else "") + s + r

static func _footer() -> String:
	return "\nErzeugt aus den Spieldaten, Version %s (`tools\\docs.ps1`). Nicht von Hand ändern.\n" % Cfg.GAME_VERSION

static func _unlock_text(p: Dictionary) -> String:
	if p.get("trader", false):
		return "Bauplan vom Nilhändler"
	return "sofort" if int(p.unlock) == 0 else _fmt(int(p.unlock))

static func _step_text(p: Dictionary) -> String:
	if p.has("mult"):
		return "+%d %%" % int(round((float(p.mult) - 1.0) * 100.0))
	return "+" + _fmt(int(p.step))

# --- Baupläne --------------------------------------------------------------------

static func plans_md() -> String:
	var t := "# Baupläne\n\nÖffnen mit dem Baumeisterhammer (3 oder B) und Rechtsklick. Bezahlt wird aus der Teamkasse.\n"
	for c in Cfg.CATEGORIES:
		if c[0] == "recent":
			continue
		var rows := ""
		for id in Cfg.PLANS:
			var p: Dictionary = Cfg.PLANS[id]
			if p.get("hidden", false) or not (p.cat == c[0] or p.get("also", "") == c[0]):
				continue
			rows += "| %s | %s | %s | %s | %s |\n" % [p.name, _fmt(int(p.cost)), _step_text(p), _unlock_text(p), str(p.get("short", ""))]
		if rows == "":
			continue
		t += "\n## %s\n| Name | Preis | jedes weitere | frei ab (Ziegel) | Kurz |\n|---|---|---|---|---|\n%s" % [c[1], rows]
	t += "\nDie Monumente stehen ausführlich in `docs/MONUMENTE.md`, die Maschinen-Upgrades in `docs/MASCHINEN.md`.\n"
	return t + _footer()

# --- Maschinen-Upgrades ----------------------------------------------------------

static func machines_md() -> String:
	var t := "# Maschinen-Upgrades\n\nSchau eine Maschine an und drück F. Upgrades zahlt die Teamkasse, sie gelten nur für diese eine Maschine. Jede Spalte steigt für sich auf.\n"
	for type in MachineSim.UPGRADES:
		t += "\n## %s\n| Upgrade | Was es ändert | Stufen | Kosten |\n|---|---|---|---|\n" % Cfg.PLANS[type].name
		for key in MachineSim.UPGRADES[type]:
			var d: Dictionary = MachineSim.UPGRADES[type][key]
			var vals := []
			for i in (d.levels as Array).size():
				vals.append(MachineSim.value_text(type, key, i))
			var costs := []
			for c in d.costs:
				costs.append(_fmt(int(c)))
			t += "| %s | %s | %s | %s |\n" % [d.name, d.text, " → ".join(vals), " / ".join(costs)]
	return t + _footer()

# --- Monumente -------------------------------------------------------------------

static func monuments_md() -> String:
	var t := "# Monumente\n\nJedes Monument gibt es einmal pro Team. Füllt es mit Ziegeln; ist es voll, bekommt das ganze Team für immer seinen Segen.\n\n"
	t += "| Monument | Preis | frei ab (Ziegel) | braucht Ziegel | Segen | Wirkung mit Lehmziegeln |\n|---|---|---|---|---|---|\n"
	for id in Cfg.PLANS:
		var p: Dictionary = Cfg.PLANS[id]
		if p.cat != "monumente":
			continue
		var eff := str(p.effect)
		eff = eff % int(p.base) if eff.contains("%d") else eff
		t += "| %s | %s | %s | %s | %s | %s |\n" % [p.name, _fmt(int(p.cost)), _unlock_text(p), _fmt(int(p.need)), p.blessing, eff]
	t += "\n## Bessere Ziegel, stärkerer Segen\n\nDer Segen wird mit dem Durchschnitt der eingesetzten Ziegel multipliziert:\n\n| Ziegelsorte | Faktor |\n|---|---|\n"
	for m in Cfg.MONUMENT_QUALITY:
		t += "| %s | ×%s |\n" % [Cfg.MAT_NAMES[m], str(Cfg.MONUMENT_QUALITY[m]).replace(".", ",")]
	return t + _footer()

# --- Upgrades in der Werkbude (seit 0.9.14, vorher von Hand und veraltet) ---------

static func _upg_val(v) -> String:
	if typeof(v) == TYPE_FLOAT and absf(v - round(v)) > 0.01:
		return str(v).replace(".", ",")
	return str(int(v))

static func _upg_section(title: String, intro: String, table: Dictionary) -> String:
	var t := "\n## %s\n\n%s\n" % [title, intro]
	for id in table:
		var u: Dictionary = table[id]
		t += "\n### %s\n" % u.name
		var v0 = u.vals[0]
		if float(v0) != 0.0:
			t += "Ohne Upgrade: %s\n\n" % (str(u.text) % [_upg_val(v0)])
		t += "| Stufe | Preis | Wirkung |\n|---|---|---|\n"
		for i in int(u.max):
			t += "| %s | %s | %s |\n" % [Cfg.ROMAN[i + 1], _fmt(int(u.costs[i])), str(u.text) % [_upg_val(u.vals[i + 1])]]
	return t

static func upgrades_md() -> String:
	var t := "# Upgrades in der Werkbude\n\nDie Werkbude hat zwei Reihen: Team-Verbesserungen gelten für alle, eigene Upgrades nur für dich.\n"
	t += _upg_section("Team-Verbesserungen", "Bezahlt aus der Teamkasse.", Cfg.TEAM_UPGRADES)
	t += _upg_section("Eigene Upgrades", "Jeder kauft sie für sich selbst; sie bleiben an deiner Spieler-Kennung.", Cfg.PERSONAL_UPGRADES)
	return t + _footer()

# --- Shabti ----------------------------------------------------------------------

static func shabti_md() -> String:
	var t := "# Shabti\n\nDer Shabti-Markt öffnet ab %s Ziegeln. Er hat %d Angebote und wechselt sie alle %d Minuten. " % [_fmt(Cfg.SHABTI_MARKET_UNLOCK), Cfg.SHABTI_OFFERS, int(Cfg.SHABTI_OFFER_REFRESH / 60.0)]
	t += "Der Gong am Stand bringt sofort drei neue Gesichter; das erste Läuten kostet %d Münzen, jedes weitere das %s-Fache. " % [Cfg.SHABTI_GONG_COST, str(Cfg.SHABTI_GONG_GROWTH).replace(".", ",")]
	t += "Linksklick auf eine Figur kauft sie, F zeigt ihr Profil. Der gekaufte Shabti landet sofort in deinen Armen; sein Platz bleibt bis zur nächsten Erneuerung verkauft. "
	t += "Jeder Kauf macht alle weiteren Shabti %d %% teurer. Jedes Angebot kann eine Sache besonders gut (★ Spezialgebiet). Im Profil lassen sich eigene Shabti umbenennen.\n" % int(round((Cfg.SHABTI_PRICE_GROWTH - 1.0) * 100.0))
	t += "\n## Materialien\n| Material | Werte (von–bis) | Grundpreis | Lohn pro Minute |\n|---|---|---|---|\n"
	for i in Cfg.SHABTI_TIERS.size():
		var w := int(Cfg.SHABTI_WAGE[i])
		t += "| %s | %d – %d | %s | %d %s |\n" % [Cfg.SHABTI_TIERS[i], Cfg.SHABTI_STAT_RANGE[i][0], Cfg.SHABTI_STAT_RANGE[i][1], _fmt(Cfg.SHABTI_BASE_PRICE[i]), w, "Münze" if w == 1 else "Münzen"]
	t += "\n## Eigenschaften\n| Eigenschaft | Art | Wirkung |\n|---|---|---|\n"
	var spec := ""
	for k in Cfg.SHABTI_TRAITS:
		var d: Dictionary = Cfg.SHABTI_TRAITS[k]
		if d.get("spec", false):
			spec += "| %s | %s. |\n" % [d.name, d.desc]
		else:
			t += "| %s | %s | %s. |\n" % [d.name, "gut" if d.good else "schlecht", d.desc]
	t += "\n## Spezialgebiete\n| Spezialgebiet | Wirkung |\n|---|---|\n" + spec
	return t + _footer()

# --- Steuerung -------------------------------------------------------------------

static func controls_md() -> String:
	var s: GDScript = load(SETTINGS_PATH)
	var keys: Dictionary = s.DEFAULT_KEYS
	var t := "# Steuerung\n\nDas ist die Standardbelegung. Im Spiel kannst du jede Taste unter Einstellungen → Steuerung ändern; unter Einstellungen → Hilfe steht alles zum Nachlesen.\n"
	t += "\n## Tasten\n| Aktion | Taste |\n|---|---|\n"
	for pair in s.BINDABLE:
		t += "| %s | %s |\n" % [pair[1], s.code_name(int(keys[pair[0]]))]
	t += "\n## Gut zu wissen\n"
	t += "- Mit Ziegeln in der Hand zeigt eine Vorschau, wo der Ziegel auf der Pyramide landet.\n"
	t += "- „Ansicht wechseln“ schaltet durch: Ego, Third-Person von hinten, Third-Person von vorne.\n"
	t += "- Gebäude versetzen: %s auf einem Gebäude gedrückt halten (mit jedem Werkzeug), dann trägst du es samt Inhalt. Eine Vorschau zeigt den neuen Platz (grün frei, rot blockiert). %s setzt es ab, %s dreht, %s gedrückt halten packt es ein. Monumente, Händlerstände, Karren und Trommel bleiben stehen.\n" % [s.code_name(int(keys.carry)), s.code_name(int(keys.primary)), s.code_name(int(keys.rotate)), s.code_name(int(keys.demolish))]
	t += "- Kiste oder Tablett in den Händen: Schau einen Freund an (bis %d m) und reich ihm mit %s eine Flasche oder ein Glas. Mit %s trinkst du selbst, mit %s oder %s ins Leere stellst du sie ab.\n" % [int(Cfg.SERVE_REACH), s.code_name(int(keys.primary)), s.code_name(int(keys.rotate)), s.code_name(int(keys.carry)), s.code_name(int(keys.primary))]
	t += "- Die Konsole (%s) darf der Host immer öffnen, Gäste nur, wenn er sie unter Einstellungen → Spiel freigibt. Befehle stehen in `docs/KONSOLE.md`.\n" % s.code_name(int(keys.console))
	return t + _footer()
