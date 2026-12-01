class_name Cfg
## Zentrale Spielkonstanten.
## [V] = aus den Gameplay-Videos abgelesen (docs/REFERENZ_VIDEOS.md)
## [B] = aus Text-Quellen belegt · [A] = Annahme (im Original nicht ablesbar)

const GAME_VERSION := "0.9.1"
const SAVE_VERSION := 7
const NET_PROTOCOL := 17

# --- Pyramide -----------------------------------------------------------
const LAYERS_CLASSIC := 26          # [V] 26 Schichten, 23.426 Ziegel
const LAYERS_GRAND := 43            # [B] Große Pyramide 105.995 Ziegel
const BRICK := 2.5                  # [V] Schichthöhe 2,5 m ("2.5 m up")
const PYRAMID_CENTER := Vector3(0, 0, 0)
const CAPSTONE_VALUE := 100         # [V] Schicht 26: "Ziegel im Wert von 100"
const LAYER_BONUS_SHARE := 0.8       # [V v2 72:30–73:20] Schicht fertig: +80 % ihres Ziegelwerts (121×7×0,8 = 678, 49×8 → 314, 9×10 → 72)
const SHIP_BEAM_INTERVAL := 2.0      # [A] so oft beamt das Mutterschiff von selbst etwas hoch
const BEAM_REACH := 40.0             # [A] so weit reicht der Strahl, den ein Spieler lenkt
const SUMMIT_RADIUS := 7.0           # [A] so nah müssen alle an der Spitze stehen, um zu krönen
## Namensvorschläge für die Pyramide [V: „The Leaning Tower of Giza“, „The Great Pyramid of Rizzo“, „Mud Mountain“]
const PYRAMID_NAMES := ["Der Schiefe Turm von Gizeh", "Die Große Pyramide von %s", "Schlammberg", "Ziegelgipfel", "Das Achte Weltwunder",
	"Lehm und Ehre", "Die Treppe zu Ra", "Haus der Ewigen Ziegel", "Der Stolz des Nils", "Sandburg Deluxe", "Der Rücken tut weh", "Pharaos Kletterwand"]

## [V] Ziegelwert je Schicht: 1,1^(Schicht-1) gerundet – passt auf alle abgelesenen Werte.
static func layer_value(l: int, layers: int) -> int:
	if l >= layers - 1:
		return CAPSTONE_VALUE
	return maxi(1, int(round(pow(1.1, l))))

# --- Materialien --------------------------------------------------------
const MAT_NONE := 0
const MAT_PLAIN := 1
const MAT_POLISHED := 2
const MAT_GLAZED := 3
const MAT_GOLD := 4
const MAT_CARVED := 5
const MAT_COIN_MULT := {1: 1, 2: 2, 3: 5, 4: 30, 5: 3}   # [B]; geschnitzt ×3 [V Schreiberbank]
const MAT_NAMES := {1: "Lehmziegel", 2: "polierter Ziegel", 3: "glasierter Ziegel", 4: "goldener Ziegel", 5: "geschnitzter Ziegel", 9: "Tonklumpen"}
## Ton auf Bändern [V Lehmhaufen „Bänder füllen es und tragen ihn ab“]: ein Klumpen = CLAY_LUMP_G Gramm [A]. Kein Ziegel – nie in Stapel oder Pyramide.
const MAT_CLAY := 9
const CLAY_LUMP_G := 1000
const MAT_COLORS := {
	1: Color(0.86, 0.70, 0.45),
	2: Color(0.93, 0.82, 0.60),
	3: Color(0.30, 0.66, 0.66),
	4: Color(1.0, 0.80, 0.25),
	5: Color(0.78, 0.58, 0.36),
	9: Color(0.42, 0.28, 0.18),
}

# --- Lehm und Formen ----------------------------------------------------
const MOLD_CLAY_G := 600            # [B] Form braucht 600 g
const MOLDS_PER_RACK := 4           # [V] "Formenregal ×4"
const DRY_TIME := 20.0              # [A]
const BLOW_MULT := 3.0              # [A] Pusten (RMB) – "damit es schneller trocknet" [V]
const FAN_DRY_BONUS := 1.0          # [V] "Standventilator +100 %"
const FAN_RANGE := 5.0              # [A]
const HOPPER_CAP_G := 20000         # [V] „Schluckt 20 kg Ton“, Tooltip „Ton 5.8 / 20 kg“
const LEHMHAUFEN_CAP_G := 40000     # [V] „Lagert 40 kg Ton“
const TONSCHOEPFER_G_PER_REV := 1500  # [A] Ton je Umdrehung (Schlammrad 600)
const TONSCHOEPFER_BANK := 9.0       # [A] wie das Schlammrad
const HOPPER_RANGE := 3.5           # [B]
const HOPPER_FEED_G_PER_S := 300.0  # [A]
const CRATE_CAP := 40               # [V] „Lagert 40 Ziegel“
const LAGER_CAP := 400              # [V] „Ein Speicher für 400 Ziegel“
const CRATE_RACK_RANGE := 3.8       # [A] „fertige Formen daneben werfen ihre rein“
const TROLLEY_CAP := 90             # [V] "Pushing · Royal Trolley 42/90"
const TROLLEY_SPEED_MULT := 0.85    # [A]
const POLISH_MAX_RATE := 0.4        # [A] Polierfortschritt pro Sekunde (≈2,5 s pro Ziegel)

## Lehmschale/Amphore je Stufe: Kapazität g, Schöpfmenge g, Intervall s. [V] Stufe 2: 8 kg, 600 g / 0,14 s
const BOWL_LEVELS := [
	[1000, 150, 0.25], [3000, 300, 0.2], [8000, 600, 0.14], [12000, 800, 0.12],
	[16000, 1000, 0.1], [24000, 1300, 0.1], [32000, 1600, 0.1]]

# --- Spieler ------------------------------------------------------------
const INTERACT_REACH := 4.0
const SERVER_REACH_TOLERANCE := 4.0
const WALK_SPEED := 5.5             # [A]
const SPRINT_MULT := 1.5            # [A]
const CLIMB_SPEED := 2.6            # [A] Klettern an Ziegelstufen
const JUMP_VELOCITY := 5.0
const GRAVITY := 16.0
const BASE_STACK := 4               # [A]
const STACK_PER_STRENGTH := 2       # [A]
const SPEED_PER_LEVEL := 0.08       # [A]
const THROW_SPEED := 11.0           # [A] reicht für ~9 m [V]
const THROW_PER_REACH_LVL := 1.6    # [A] "Weite Reichweite": 9 → 12 m

static func stack_capacity(strength: int) -> int:
	return BASE_STACK + STACK_PER_STRENGTH * strength

static func xp_needed(level: int) -> int:
	return int(round(100.0 * pow(1.22, level)))   # [V] Lv 1 → 122 XP

# --- Hitze --------------------------------------------------------------
const HEAT_SUN_IDLE := 0.06          # [A] pro Sekunde (0.8.3: noch langsamer, Spielerwunsch)
const HEAT_SUN_WORK := 0.2           # [A] ≈ 8 min Arbeit in der Sonne bis zum Umkippen
const HEAT_SHADE := -5.0             # [A]
const HEAT_HUT_SIT := -10.0          # [A] sitzen in der Schattenhütte (Ventilator)
const HUT_SEATS := 3
# --- Nil-Kai und Nilhändler [V v5 2:26–2:28] ------------------------------------------
const TRADER_AWAY := 120.0           # [V] „Nächster Händler in ca. 2 Minuten“
const TRADER_STAY := 240.0           # [V] „Ein Händler legt am Nil-Kai an – 4 Min. zum Handeln!“
const TRADER_UNLOCK := 2000          # [A] ab so vielen Ziegeln kommen Händler
const TRADER_NAMES := ["Händlerin Tiye", "Kapitän Ahmose"]   # [V]
const TRADER_PRICE_VAR := 0.2        # [A] „Die Preise ändern sich bei jedem Besuch“ (±20 %)
## Karten: coins = Münzen beim Annehmen; need = Waren, die zum Kai gebracht werden müssen
## (m<Sorte> = Ziegel dieser Sorte, gold = Goldplättchen, clay = Gramm Ton). Texte und Grundpreise [V].
const TRADER_CARDS := {
	"goldhandschuhe": {"name": "Vergoldete Handschuhe", "kind": "HANDSCHUHE · FÜRS TEAM", "icon": "gloves",
		"desc": "SELTEN! Die vergoldeten Handschuhe des Pharaos höchstpersönlich, mit Fayence-Skarabäus. Jeder Klick setzt 4 Ziegel – und sie funkeln.",
		"coins": 2400, "need": {"gold": 50, "m3": 75}},
	"ras_almanach": {"name": "Ras Almanach", "kind": "TEAM-UPGRADE · FÜR ALLE", "icon": "book",
		"desc": "Team-Upgrade Sonnentrocknungs-Wissen +1 (für alle). Das alte Trocknungswissen des Südens …",
		"coins": 3200, "need": {}},
	"sonnenobelisk": {"name": "Sonnenobelisk", "kind": "BAUPLAN · FÜRS TEAM", "icon": "obelisk",
		"desc": "Ein vergoldeter Obelisk, der Ras Hitze aufsaugt: Jede Form im Umkreis von 7 m trocknet 60 % schneller. Mit dem Hammer zu bauen, sobald du den Bauplan besitzt.",
		"coins": 1850, "need": {"m4": 15, "clay": 75000}},
}
const GLOVES_PER_CLICK := 4          # [V] Vergoldete Handschuhe
const SONNENOBELISK_RANGE := 7.0     # [V]
const SONNENOBELISK_MULT := 1.6      # [V] „trocknet 60 % schneller“
# Peitsche des Aufsehers [V v5 2:22:45: Werkzeug 4 „Peitsche des Aufsehers“]; Wirkung im Video nicht erklärt → [A]
const WHIP_REACH := 8.0              # [A] m
const WHIP_TIME := 8.0               # [A] s angetrieben
const WHIP_BOOST := 1.5              # [A] Shabti arbeiten und laufen 50 % schneller
const WHIP_COOLDOWN := 0.8           # [A] s
## [V v5 0:54 „Übertreib es: Sie protestieren.“] – ab so vielen Hieben in kurzer Zeit legen sie die Arbeit nieder
const WHIP_PROTEST_COUNT := 4         # [A]
const WHIP_PROTEST_WINDOW := 30.0     # [A] s
const WHIP_PROTEST_TIME := 20.0       # [A] s Protest
const PROTEST_LINES := ["Genug gepeitscht!", "Wir protestieren!", "So nicht, Aufseher!", "Das reicht jetzt!"]
## Spaß und Chaos [V v5 0:54]: Horn des Pharaos, Bastet, Palmenschleuder – Wirkung und Dauer [A]
const HORN_TIME := 60.0               # [A] s Wirkung für das ganze Team
const HORN_COOLDOWN := 180.0          # [A] s bis zum nächsten Stoß
const HORN_DRY_MULT := 1.25           # [A] Formen trocknen schneller
const HORN_WALK_MULT := 1.15          # [A] alle laufen schneller
const BASTET_TIME := 30.0             # [A] s Schnurren nach dem Streicheln
const BASTET_RANGE := 6.0             # [A] m
const BASTET_MULT := 1.5              # [A] Formen in der Nähe trocknen schneller
## Wurfmaschinen [V Kartentexte v5 0:25/0:54; Werte A]
const TONKATAPULT_CAP_G := 40000      # [A] fasst 40 kg Ton
const TONKATAPULT_INTERVAL := 6.0     # [A] s zwischen zwei Würfen
const TONKATAPULT_RANGE := 10.0       # [A] m
const TRIBOK_CAP := 20                # [A] Ziegel im Korb
const TRIBOK_INTERVAL := 5.0          # [A] s zwischen zwei Salven
const TRIBOK_SALVO := 5               # [A] Ziegel pro Salve
const TRIBOK_RANGE := 30.0            # [A] m
const TAUBEN_CAP := 20                # [A] Ziegel im Schlag
const TAUBEN_INTERVAL := 2.0          # [A] s pro Taube
const TAUBEN_RANGE := 45.0            # [A] m
const THROW_FLIGHT := 0.8             # s Flugzeit (nur Anzeige)
const PALM_FLIGHT := 2.4
const CONGA_RANGE := 10.0             # [A] m: so weit hören die Shabti die Trommel
const CONGA_GAP := 1.5                # [A] m Abstand in der Polonaise
const CONGA_SPEED := 5.0              # [A] m/s
## Garderobe [V „Probier deine Schuhe und Handschuhe an einem Bronzespiegel an.“] – Farben [A]
const GLOVE_COLORS := [["Lehm", Color(0.72, 0.52, 0.36)], ["Gold", Color(0.92, 0.72, 0.25)], ["Lapis", Color(0.18, 0.3, 0.75)],
	["Karneol", Color(0.75, 0.2, 0.15)], ["Leinen", Color(0.95, 0.93, 0.86)], ["Ebenholz", Color(0.12, 0.1, 0.09)]]
const SHOE_COLORS := [["Barfuß", Color(0, 0, 0, 0)], ["Schilf", Color(0.85, 0.75, 0.45)], ["Leder", Color(0.45, 0.28, 0.15)],
	["Gold", Color(0.92, 0.72, 0.25)], ["Karneol", Color(0.75, 0.2, 0.15)], ["Lapis", Color(0.18, 0.3, 0.75)]]              # [A] s Flugzeit bis auf die Pyramide
# Zurufe des Aufsehers (Rechtsklick mit der Peitsche) und Antworten der Shabti [eigene Texte]
const SHOUT_LINES := ["Weiter so!", "Hopp, hopp, Ziegel für Pharao!", "Gute Arbeit, Leute!", "Pause ist vorbei!",
	"Die Pyramide baut sich nicht von allein!", "Noch eine Schicht, dann gibt's Brot!", "Für Ra und für die Rente!", "Wer trödelt, schleppt doppelt!"]
const WHIP_LINES := ["Jawohl, Aufseher!", "Au! Schon gut, schon gut!", "Ich lauf ja schon!", "Mein Rücken …", "Schneller geht's nicht!", "Das melde ich dem Pharao!"]
const CHEER_LINES := ["Für den Pharao!", "Wird gemacht!", "Ziegel um Ziegel!", "Hau ruck!", "Danke, Chef!", "Wir schaffen das!"]
const STRIKE_LINES := ["Erst Lohn, dann Arbeit!", "Ohne Münzen kein Ziegel!", "Wir streiken!"]
const HEAT_JUG := -20.0              # [A] Spielerwunsch 0.8.6: ein Schluck = −20 % Hitze
const DRINK_COOLDOWN := 120.0        # [A] Spielerwunsch 0.8.6: nur alle 2 Minuten trinken
const HEAT_RESTED_MULT := 0.8        # [V] "Ausgeruht · Hitzeaufnahme -20 %"
const RESTED_TIME := 120.0           # [A]

# --- Baupläne (Hammer) ------------------------------------------------------
## [V] Kategorien in Original-Reihenfolge
const CATEGORIES := [
	["recent", "Kürzlich"], ["ton", "Ton und Formen"], ["transport", "Transportieren"],
	["foerder", "Förderbänder"], ["antrieb", "Antrieb"], ["veredeln", "Veredeln"], ["gold", "Gold"],
	["pyramide", "Pyramide"], ["monumente", "Monumente"], ["ausruhen", "Ausruhen & Trainieren"], ["spass", "Spaß und Chaos"]]

const PLANS := {
	"rack":   {"name": "Formenregal ×4", "cat": "ton", "cost": 65, "step": 5, "unlock": 0,
		"short": "Vier Formen für je einen Ziegel.", "desc": "Gieß 600 g Lehm in jede Form. Puste drauf (Rechtsklick), damit sie schneller trocknet."},
	"fan":    {"name": "Standventilator", "cat": "ton", "cost": 150, "step": 50, "unlock": 50,
		"short": "Trocknung +100 % vor ihm.", "desc": "Ein Windrad mit Papyrusflügeln. Formen vor ihm trocknen doppelt so schnell."},
	"hopper": {"name": "Tontrichter", "cat": "ton", "cost": 400, "step": 150, "unlock": 300,
		"short": "Schluckt 20 kg Ton und schleudert ihn in nahe Formen.", "desc": "Fasst 20 kg Ton und schleudert ihn selbstständig in leere Formen im Umkreis von 3,5 m. Füll ihn mit der Lehmschale oder über ein Band mit Tonklumpen."},
	"lehmhaufen": {"name": "Lehmhaufen", "cat": "ton", "cost": 150, "step": 50, "unlock": 400,
		"short": "Lagert 40 kg Ton; Bänder füllen es und tragen ihn ab.",
		"desc": "Ein Tonlager [V]. Mit der Lehmschale Ton hineinkippen oder herausnehmen. Bänder, die hineinführen, liefern Tonklumpen (je 1 kg); Bänder, die von ihm wegführen, tragen ihn als Klumpen ab – zum Beispiel zu einem Tontrichter. Preis [A]."},
	"polierstein": {"name": "Polierstein", "cat": "veredeln", "cost": 80, "step": 40, "unlock": 300,
		"short": "Poliert Lehmziegel von Hand: ×2 wert.", "desc": "Leg einen Lehmziegel auf den Stein und reib ihn blank: E halten und die Maus bewegen. Polierte Ziegel zahlen auf der Pyramide doppelt."},
	"polierrad": {"name": "Polierrad", "cat": "veredeln", "cost": 1640, "step": 200, "unlock": 1500, "grid": true, "power": true,
		"short": "Poliert Lehmziegel von allein, solange Shabti schieben.",
		"desc": "Setz Shabti an die Speichen: Je mehr Mannschaft, desto schneller (jeder weitere bringt etwas weniger). Eine Welle am Eingangskasten treibt es zusätzlich an. Bänder füllen den Eingang mit Lehmziegeln und leeren den Ausgang. F öffnet die Upgrades."},
	"schreiberbank": {"name": "Schreiberbank", "cat": "veredeln", "cost": 900, "step": 100, "unlock": 1000,
		"short": "Schnitz Ziegel von Hand (oder lass einen gemütlichen Shabti ran): ×3 für einen Meißel voll Arbeit.",
		"desc": "Leg einen Lehmziegel auf (Linksklick) und schnitz ihn: E gedrückt halten und die Maus bewegen. Geschnitzte Ziegel zahlen auf der Pyramide dreifach. Ein Shabti an der Bank schnitzt von selbst."},
	"glasurofen": {"name": "Glasurofen", "cat": "veredeln", "cost": 2800, "step": 400, "unlock": 2601, "grid": true,
		"short": "Brennt polierte Ziegel zu türkisfarbener Glasur: ×5.",
		"desc": "Leg polierte Ziegel hinein (Linksklick) oder lass sie per Band einfahren. Der Ofen brennt sie nacheinander zu glasierten Ziegeln, die fünffach zahlen."},
	"druckpresse": {"name": "Druckerpresse", "cat": "veredeln", "cost": 4000, "step": 500, "unlock": 6000, "grid": true, "power": true,
		"short": "Eine angetriebene Presse, die feine Schnitzereien schnell einprägt.",
		"desc": "Eine angetriebene Presse, die jedem Ziegel einen Hieroglyphenfries einprägt, alle 10 s einen bei 16 rpm. Braucht eine Welle. Nimmt Lehmziegel, gibt geschnitzte Ziegel (×3) aus."},
	# --- Gold [V v5 1:47:20 / 1:52:50]: Texte und Preise wie im Original; 2. Exemplar 312 / 2.100 / 180 [V] ---
	"siebschale": {"name": "Siebschale", "cat": "gold", "cost": 250, "step": 62, "unlock": 5002, "grid": true,
		"short": "Wiege den Ton im Takt des Wassers, um Gold zu waschen.",
		"desc": "Kipp Ton rein und wiege die Schale mit A / D im Takt des Wassers: Goldsplitter tauchen auf. Ton per Band hinein, Splitter hinaus; ein Shabti siebt auch, langsamer."},
	"goldtiegel": {"name": "Goldschmiedetiegel", "cat": "gold", "cost": 1500, "step": 600, "unlock": 5002, "grid": true,
		"short": "Vergoldet Ziegel mit flüssigem Gold: gesetzt ×30 wert.",
		"desc": "Leg Goldsplitter in die Schale und Ziegel in den Korb. Halt das Feuer heiß (Rechtsklick pustet, Shabti halten es bis 75 %): Das Gold schmilzt und vergoldet einen Ziegel nach dem anderen. Weißglut ab 85 % spart 25 % Gold. F öffnet die Upgrades."},
	"goldtruhe": {"name": "Goldtruhe", "cat": "gold", "cost": 150, "step": 30, "unlock": 5002, "grid": true,
		"short": "Eine robuste Truhe, in der deine Goldplättchen sicher sind.",
		"desc": "Linksklick mit Gold in den Händen legt alles hinein, mit leeren Händen nimmst du dir bis zu 100 Goldplättchen heraus."},
	"wiegesieb": {"name": "Wiegesieb", "cat": "gold", "cost": 2500, "step": 300, "unlock": 9236, "grid": true, "power": true,
		"short": "Siebt Ton nach Gold, ganz ohne dich, solange Shabti es wiegen.",
		"desc": "Ein angetriebenes Sieb: Mit einer Welle wiegt es den Ton von selbst, 100 g/s bei 16 U/min, am schnellsten bei 32 U/min. Gieß Ton hinein und nimm die Goldplättchen aus der Schale."},
	"karren": {"name": "Königlicher Karren", "cat": "transport", "cost": 250, "step": 100, "unlock": 0,
		"short": "Schieb 90 Ziegel auf einmal.", "desc": "E schiebt den Karren. Lade Ziegel hinein (Linksklick) und setz sie direkt aus dem Karren auf die Pyramide. Eingesammelte Ziegel landen beim Schieben im Karren."},
	"arbeitsposten": {"name": "Arbeitsposten", "cat": "transport", "cost": 260, "step": 40, "unlock": 400,
		"short": "Gib deinen Shabti einen Job: schleppen, schlammen oder bauen – sogar oben auf der Pyramide.",
		"desc": "Setz bis zu 4 Shabti an den Posten. E wechselt die Aufgabe: Schleppen (fertige Ziegel aus Formen in Kisten und Lager), Schlammen (Lehm in leere Formen) oder Bauen (Ziegel aus Kisten und Lagern auf die Pyramide). Lässt sich auch auf die Pyramide stellen."},
	"crate":  {"name": "Ziegelkiste", "cat": "transport", "cost": 40, "step": 4, "unlock": 0, "grid": true,
		"short": "Lagert 40 Ziegel; fertige Formen daneben werfen ihre rein.", "desc": "Linksklick legt Ziegel ab, E nimmt sie wieder. Fertige Formen direkt daneben werfen ihre Ziegel selbst hinein. Förderbänder füllen und leeren sie."},
	"lager": {"name": "Lagerhaus", "cat": "transport", "cost": 400, "step": 20, "unlock": 1000, "grid": true,
		"short": "Ein Speicher für 400 Ziegel, den Förderbänder füllen und leeren.",
		"desc": "Bänder, die hineinzeigen, füllen es; Bänder, die von ihm wegführen, leeren es. Linksklick legt Ziegel ab, E nimmt sie. Darf auf der Pyramide stehen – blockiert dort aber die Ziegel darunter."},
	"rollsteig": {"name": "Königlicher Rollsteig", "cat": "transport", "cost": 20, "step": 0, "unlock": 200, "line": true,
		"short": "Ein Laufband: Tritt drauf und gleite in Pfeilrichtung davon.", "desc": "Zieh eine Linie (linke Maustaste gedrückt halten und ziehen). Wer draufsteht, gleitet in Pfeilrichtung. R dreht den Pfeil, Strg kehrt ihn um."},
	# --- Antrieb [V v5 1:06:20 / 1:31:50] ---------------------------------------
	"welle": {"name": "Welle", "cat": "antrieb", "cost": 4, "step": 0, "unlock": 1500, "line": true, "shaft": true,
		"short": "Leg sie von einer Kurbel oder einem Rad zum Kasten einer Maschine.",
		"desc": "Linke Maustaste halten und ziehen zum Verlegen · R dreht · Q gedrückt halten entfernt. Wellen übertragen Drehbewegungen auf Maschinen."},
	"getriebe": {"name": "Getriebe", "cat": "antrieb", "cost": 30, "step": 0, "unlock": 1500, "shaft": true,
		"short": "Lenkt eine Welle um die Ecke oder verzweigt sie.",
		"desc": "Lenkt eine Wellenleitung um die Ecke oder verzweigt sie (alle vier Seiten). Wellen übertragen Drehbewegungen auf Maschinen."},
	"handkurbel": {"name": "Handkurbel", "cat": "antrieb", "cost": 120, "step": 12, "unlock": 1500, "grid": true, "power": true,
		"short": "Kurble los: Dreht eine Welle mit 8 U/min bei 64 Belastung.",
		"desc": "Linke Maustaste gedrückt halten zum Kurbeln (oder ein Shabti kurbelt). Erzeugt 8 U/min und 64 Belastung, solange jemand kurbelt."},
	"tretrad": {"name": "Tretrad", "cat": "antrieb", "cost": 700, "step": 100, "unlock": 2500, "grid": true, "power": true,
		"short": "Lauf drin: dreht eine Welle mit 6–28 rpm, bis zu 560 Stress.",
		"desc": "Linke Maustaste gedrückt halten zum Laufen – oder setz einen Shabti hinein. Je mehr Tempo der Läufer hat, desto schneller dreht es (6–28 U/min, 20 Belastung je U/min)."},
	"wellenaufsatz": {"name": "Wellenaufsatz", "cat": "antrieb", "cost": 40, "step": 0, "unlock": 1500, "shaft": true,
		"short": "Trägt Wellenkraft hinauf zu den Pyramidenstufen.",
		"desc": "Vor eine Pyramidenstufe setzen, mit R zur Stufe drehen: Die Welle läuft eine Stufe hinauf."},
	"tempo": {"name": "Tempo-Zahnräder", "cat": "antrieb", "cost": 80, "step": 0, "unlock": 2000, "shaft": true,
		"short": "×2 Tempo, ÷2 Kraft; mit [F] verschiebst du die Übersetzung (×8 aufgerüstet).",
		"desc": "Sie holen sich Kraft von dem Ende, an dem sie ankommt. F öffnet die DREHZAHLRÄDER: Übersetzung von ÷2 bis ×3, mit Verbesserungen bis ×8."},
	"wasserrad": {"name": "Nil-Wasserrad", "cat": "antrieb", "cost": 1600, "step": 400, "unlock": 3500, "grid": true, "power": true,
		"short": "Am Flussufer: dreht eine Welle mit 8 rpm, 256 Stress.",
		"desc": "Gratis-Strom, Tag und Nacht: Bau es am Flussufer, und es liefert 256 Stress bei 8 rpm. Zwei Shabti-Pfleger bringen bis zu 40 % mehr."},
	# Maschinen, die Antrieb brauchen
	"schlammrad": {"name": "Nil-Schlammrad", "cat": "ton", "cost": 977, "step": 200, "unlock": 2000, "grid": true, "power": true,
		"short": "Schöpft Grubenlehm von allein und schleudert ihn in Formen.",
		"desc": "Am Flussufer bauen und per Welle antreiben: schleudert Lehm in Formen im Umkreis von 3,5 m. Braucht 6 Belastung je U/min – schnellere Welle, schnelleres Rad."},
	"tonschoepfer": {"name": "Tonschöpfer", "cat": "ton", "cost": 2400, "step": 400, "unlock": 6000, "grid": true, "power": true,
		"short": "Der große Bruder des Schlammrads: antreiben und eine Fabrik füttern.",
		"desc": "Am Flussufer bauen und per Welle antreiben: schöpft Ton und legt ihn als Klumpen (1 kg) auf Bänder, die von ihm wegführen. Braucht 12 Belastung je U/min. Werte [A]."},
	"blasebalg": {"name": "Topfblasebalg", "cat": "ton", "cost": 900, "step": 150, "unlock": 2500, "grid": true, "power": true,
		"short": "Braucht eine drehende Welle: Formen in seinem Kegel trocknen schneller.",
		"desc": "Per Welle antreiben. Formen in seinem Kegel (5 m) trocknen schneller – bei 8 U/min doppelt so schnell. 4 Belastung je U/min."},
	"brennofen": {"name": "Brennofen", "cat": "ton", "cost": 1200, "step": 200, "unlock": 2000, "grid": true,
		"short": "Formen im Umkreis von 2,4 m trocknen 4× so schnell.",
		"desc": "Ein bollernder kleiner Ofen: Formen im Umkreis von 2,4 m trocknen 4× so schnell. Addiert sich mit Fächern (je weniger)."},
	"zahnradhand": {"name": "Zahnradhand", "cat": "transport", "cost": 1800, "step": 200, "unlock": 3000, "grid": true, "power": true,
		"short": "Eine angetriebene Klaue, die Ziegel aus den Formen vor ihr pflückt.",
		"desc": "Per Welle antreiben. Pflückt fertige Ziegel aus dem Formenregal vor ihr und legt sie hinter sich ab: auf ein Band, in eine Kiste oder ein Lager. 8 Belastung je U/min."},
	"schilfband": {"name": "Schilfband", "cat": "foerder", "cost": 3, "step": 0, "unlock": 400, "line": true,
		"short": "Zieh eine Linie; Ziegel fahren darauf mit.", "desc": "Linke Maustaste halten und ziehen zum Verlegen · R Pfeil · Strg umkehren. Ein Band nimmt nur von hinten auf; zum Zusammenführen gibt es den Merger. Ziegel am Bandende warten, bis vorne Platz ist (Kiste, Lager oder nächstes Band)."},
	"rampe": {"name": "Förderrampe", "cat": "foerder", "cost": 15, "step": 0, "unlock": 600,
		"short": "Trägt ein Band eine Pyramidenstufe hoch oder runter.", "desc": "Vor eine Stufe setzen und mit R in Fahrtrichtung drehen: zeigt sie auf die Stufe, geht es hinauf; zeigt sie von der Stufe weg, geht es hinunter."},
	"splitter": {"name": "Splitter", "cat": "foerder", "cost": 40, "step": 0, "unlock": 800,
		"short": "Verteilt die Ziegel eines Bands nach vorne, links und rechts.", "desc": "Nimmt von hinten auf und gibt reihum nach vorne, links und rechts ab – wo gerade Platz ist."},
	"merger": {"name": "Merger", "cat": "foerder", "cost": 40, "step": 0, "unlock": 800,
		"short": "Führt bis zu drei Bänder abwechselnd zu einem zusammen.", "desc": "Nimmt von hinten, links und rechts auf – immer abwechselnd – und gibt nach vorne ab."},
	"sortierer": {"name": "Sortierer", "cat": "foerder", "cost": 90, "step": 0, "unlock": 1200,
		"short": "Schickt jede Sorte zu dem Ausgang, den du wählst.", "desc": "E stellt für die Ziegelsorte in deiner Hand (sonst polierte Ziegel) den Ausgang um: vorne, links oder rechts."},
	# Monumente [V v2 28:50, v5 2:27:20]: mit Ziegeln füllen; der Segen hängt von der Qualität der Ziegel ab
	"obelisk": {"name": "Obelisk des Ra", "cat": "monumente", "cost": 300, "step": 0, "unlock": 0, "unique": true, "need": 151,
		"blessing": "Ras Segen", "effect": "Trocknet +%d %%", "base": 25.0,
		"short": "Füll ihn mit Ziegeln: Formen trocknen für immer schneller.",
		"desc": "Eine Steinnadel für den Sonnengott, 23 m hoch. Füll ihn mit 151 Ziegeln: vollendet gibt er dem ganzen Team für immer Trocknung +25 %. Bessere Ziegel segnen mehr – nur polierte +34 %, nur glasierte +60 %, nur goldene +279 %. Einer pro Team."},
	"anubis": {"name": "Statue des Anubis", "cat": "monumente", "cost": 800, "step": 0, "unlock": 0, "unique": true, "need": 228,
		"blessing": "Flinkheit des Anubis", "effect": "Gehen & Klettern +%d %%", "base": 12.0,
		"short": "Füll sie mit Ziegeln: das Team läuft und klettert schneller.",
		"desc": "Der Schakalgott wacht über die Baustelle. Füll ihn mit 228 Ziegeln: das ganze Team läuft und klettert für immer 12 % schneller. Bessere Ziegel segnen mehr. Einer pro Team."},
	"tempel": {"name": "Tempel des Ptah", "cat": "monumente", "cost": 1500, "step": 0, "unlock": 3000, "unique": true, "need": 407,
		"blessing": "Handwerk des Ptah", "effect": "Veredeln +%d %%", "base": 25.0,
		"short": "Füll ihn mit Ziegeln: Veredeln läuft für immer schneller.",
		"desc": "Ein Tor-Tempel für den Gott der Handwerker. Füll ihn mit 407 Ziegeln: Polieren, Schnitzen, Glasieren und Prägen laufen für immer 25 % schneller. Bessere Ziegel segnen mehr. Einer pro Team."},
	"sphinx": {"name": "Große Sphinx", "cat": "monumente", "cost": 2500, "step": 0, "unlock": 6000, "unique": true, "need": 460,
		"blessing": "Gunst der Sphinx", "effect": "Münzen pro Pyramidenziegel +%d %%", "base": 15.0,
		"short": "Füll sie mit Ziegeln: Pyramidenziegel bringen mehr Münzen.",
		"desc": "Ein liegender Löwe mit Pharaonenkopf. Füll ihn mit 460 Ziegeln: jeder Ziegel auf der Pyramide bringt für immer 15 % mehr Münzen. Bessere Ziegel segnen mehr. Einer pro Team."},
	"koloss": {"name": "Koloss des Ramses", "cat": "monumente", "cost": 4000, "step": 0, "unlock": 10000, "unique": true, "need": 755,
		"blessing": "Stärke des Ramses", "effect": "+%d Ziegel pro Stapel", "base": 3.0,
		"short": "Füll ihn mit Ziegeln: alle tragen mehr Ziegel.",
		"desc": "Ein sitzender Pharao aus Stein. Füll ihn mit 755 Ziegeln: jeder trägt für immer 3 Ziegel mehr, mit nur goldenen Ziegeln sogar 33. Einer pro Team."},
	"hantelbank": {"name": "Hantelbank", "cat": "ausruhen", "cost": 120, "step": 40, "unlock": 0,
		"short": "Trainiert Stärke.", "desc": "E: Kombo-Training. Stärke erhöht, wie viele Ziegel du tragen kannst."},
	"laufband": {"name": "Laufband", "cat": "ausruhen", "cost": 120, "step": 40, "unlock": 0,
		"short": "Trainiert Tempo.", "desc": "E: Kombo-Training. Tempo erhöht deine Laufgeschwindigkeit."},
	"sonnensegel": {"name": "Sonnensegel", "cat": "ausruhen", "cost": 30, "step": 10, "unlock": 0,
		"short": "Schatten auf vier Pfosten: Stell dich drunter und kühl dich ab.", "desc": "Darunter kühlst du ab. Arbeiten in der Sonne heizt dich auf."},
	"wasserkrug": {"name": "Wasserkrug", "cat": "ausruhen", "cost": 25, "step": 10, "unlock": 0,
		"short": "E: Ein Schluck senkt die Hitze um 20 %.", "desc": "Ein kühler Schluck senkt deine Hitze sofort um 20 % – trinken kannst du alle 2 Minuten."},
	"schilfliege": {"name": "Schilfliege", "cat": "ausruhen", "cost": 45, "step": 15, "unlock": 0,
		"short": "E: Nickerchen – ausgeruht.", "desc": "Ein kurzes Nickerchen kühlt dich ganz ab. Danach bist du ausgeruht: Hitzeaufnahme −20 %."},
	"garderobe": {"name": "Garderobe", "cat": "ausruhen", "cost": 150, "step": 50, "unlock": 0,
		"short": "Probier deine Schuhe und Handschuhe an einem Bronzespiegel an.",
		"desc": "E: Vor den Bronzespiegel treten und Handschuh- und Schuhfarbe wählen. Alle sehen, was du trägst."},
	# --- Spaß und Chaos [V v5 0:54: Name, Preis, Kurztext] -----------------------------------
	"horn": {"name": "Horn des Pharaos", "cat": "spass", "cost": 350, "step": 100, "unlock": 0,
		"short": "Ein Stoß: Das ganze Team trocknet und läuft schneller.",
		"desc": "E: hineinblasen. Eine Minute lang trocknen alle Formen 25 % schneller und alle laufen 15 % schneller; danach braucht das Horn 3 Minuten Pause (Werte geschätzt)."},
	"bastet": {"name": "Bastet, die Tempelkatze", "cat": "spass", "cost": 150, "step": 50, "unlock": 0,
		"short": "Streichel die Katze; ihr Schnurren trocknet Formen in der Nähe schneller.",
		"desc": "E: streicheln. 30 Sekunden lang schnurrt sie, und Formen in 6 m trocknen 50 % schneller (Werte geschätzt)."},
	"palmenschleuder": {"name": "Palmenschleuder", "cat": "spass", "cost": 120, "step": 40, "unlock": 0,
		"short": "Spring rein und lass dich samt Ziegeln auf die Pyramide schleudern.",
		"desc": "E: einsteigen. Die gebogene Palme schleudert dich mit allem, was du trägst, hoch auf die Pyramide."},
	"conga": {"name": "Conga-Trommel", "cat": "spass", "cost": 60, "step": 20, "unlock": 0,
		"short": "Schlag die Trommel, und die Shabti tanzen in einer Polonaise hinter dir her.",
		"desc": "Eine Darbuka. Heb sie mit [E] auf und spiel sie mit [LMB]: Shabti in der Nähe lassen alles fallen und tanzen Polonaise hinter dir. Nochmal [LMB], und sie bleiben stehen."},
	"tonkatapult": {"name": "Tonkatapult", "cat": "spass", "cost": 700, "step": 200, "unlock": 0,
		"short": "Klatscht Ton auf einen Schwung leerer Formen auf einmal – oder in ein Sieb.",
		"desc": "Fasst 40 kg Ton (Lehmschale oder Band mit Tonklumpen). Alle 6 s füllt es auf einen Schlag alle leeren Formen in 10 m – findet es keine, wirft es den Ton in eine Siebschale oder ein Wiegesieb (Werte geschätzt)."},
	"taubenschlag": {"name": "Taubenschlag", "cat": "spass", "cost": 2800, "step": 800, "unlock": 3000,
		"short": "Tauben fliegen Ziegel einzeln auf die Pyramide.",
		"desc": "Fasst 20 Ziegel (von Hand, Band oder Zahnradhand). Alle 2 s trägt eine Taube einen Ziegel auf die nächste freie Stelle der Pyramide in 45 m (Werte geschätzt)."},
	# --- Pyramide [V v5 0:25:00] --------------------------------------------------------------
	"ziegeltribok": {"name": "Ziegeltribok", "cat": "pyramide", "also": "spass", "cost": 1400, "step": 400, "unlock": 1200,
		"short": "Schleudert Ziegelsalven direkt auf die Pyramide.",
		"desc": "Fasst 20 Ziegel (von Hand, Band oder Zahnradhand). Alle 5 s schleudert es eine Salve aus 5 Ziegeln auf freie Stellen der Pyramide in 30 m (Werte geschätzt)."},
	"meissel": {"name": "Maurermeißel", "cat": "pyramide", "cost": 150, "step": 0, "unlock": 0, "unique": true, "tool": true,
		"short": "Schlag einen Ziegel wieder heraus, kostenlos. Der Ziegel ist verloren.",
		"desc": "Einmal kaufen, dann mit dem Hammer auswählen: Linksklick auf einen Pyramidenziegel schlägt ihn heraus. Nur Ziegel, auf denen nichts liegt."},
	# Eigene Ergänzung auf Spielerwunsch (nicht im Original belegt)
	"nilkai": {"name": "Nil-Kai", "cat": "transport", "cost": 0, "step": 0, "unlock": 0, "unique": true, "hidden": true,
		"short": "Hier legen die Händlerboote an.", "desc": "Anlegestelle am Nil: Alle paar Minuten kommt ein Händler mit drei Angeboten. Nimm eine Karte an und bring die Waren per Förderband oder von Hand zum Kai. Das Boot wartet nicht!"},
	"sonnenobelisk": {"name": "Sonnenobelisk", "cat": "ton", "cost": 600, "step": 200, "unlock": 0, "trader": true,
		"short": "Jede Form im Umkreis von 7 m trocknet 60 % schneller.",
		"desc": "Ein vergoldeter Obelisk, der Ras Hitze aufsaugt [V]. Nur baubar, wenn ihr den Bauplan beim Nilhändler gekauft habt. Baupreis [A]."},
	"schattenhuette": {"name": "Schattenhütte", "cat": "ausruhen", "cost": 90, "step": 30, "unlock": 0,
		"short": "E: Hinsetzen – Schatten und Ventilator.", "desc": "Ein kleiner Lehmraum mit Dach, Sitzbank und Fächer. Drinnen bist du im Schatten; wer sich setzt, kühlt doppelt so schnell ab. Platz für 3."},
}
const SELL_FULL_REFUND_S := 60.0    # [B]

static func plan_price(plan_id: String, owned: int) -> int:
	var p: Dictionary = PLANS[plan_id]
	return int(p.cost) + int(p.step) * owned

# --- Ziegelbasar ------------------------------------------------------------
## [V] Namen, Texte und erste Preise aus dem Original; spätere Stufenpreise [A].
const TEAM_UPGRADES := {
	"bronzehanteln": {"name": "Bronzehanteln", "max": 5, "costs": [600, 1500, 4000, 10000, 25000],
		"text": "Trainings-XP für alle ×%s.", "vals": [1, 2, 5, 10, 20, 40]},
	"sonnentrocknung": {"name": "Sonnentrocknungs-Wissen", "max": 5, "costs": [200, 500, 1200, 3000, 7500],
		"text": "Jede Form trocknet %s %% schneller.", "vals": [0, 20, 40, 60, 80, 100]},
	"shabti_zauber": {"name": "Shabti-Zauber", "max": 3, "costs": [600, 1800, 5000],
		"text": "Shabti laufen und tragen %s %% mehr.", "vals": [0, 25, 50, 75]},
	"geschmierte_rollen": {"name": "Geschmierte Rollen", "max": 3, "costs": [400, 1200, 3600],
		"text": "Jedes Förderband läuft %s %% schneller.", "vals": [0, 25, 50, 75]},
	"weite_reichweite": {"name": "Weite Reichweite", "max": 4, "costs": [300, 800, 2000, 5000],
		"text": "Ziegel bis %s m Entfernung zuwerfen · 1,5 m weiter platzieren.", "vals": [9, 12, 15, 18, 21]},
}
const PERSONAL_UPGRADES := {
	"handfaecher": {"name": "Papyrus-Handfächer", "max": 2, "costs": [15, 150],
		"text": "Halte die rechte Maustaste, um jeder trocknenden Form vor dir mit %s-fachem Tempo Luft zuzufächeln.", "vals": [0, 2.5, 4]},
	"amphore": {"name": "Amphore", "max": 6, "costs": [60, 250, 900, 2500, 6000, 15000],
		"text": "Trag %s kg Ton.", "vals": [1, 3, 8, 12, 16, 24, 32]},
	"lange_arme": {"name": "Lange Arme", "max": 4, "costs": [25, 200, 800, 3000],
		"text": "Setze Ziegel aus %s m Entfernung.", "vals": [6, 10, 13, 16, 20]},
	"zus_haende": {"name": "Zusätzliche Hände", "max": 4, "costs": [300, 1200, 4000, 12000],
		"text": "Jeder Klick setzt %s Ziegel auf einmal (nur deine eigenen).", "vals": [1, 2, 3, 4, 5]},
}
const ROMAN := ["", "I", "II", "III", "IV", "V", "VI"]

# --- Shabti --------------------------------------------------------------------
const SHABTI_MARKET_UNLOCK := 400       # [V] "OPENS AT 400 BRICKS"
const SHABTI_TIERS := ["Ton", "Faience", "Lapis"]   # [V] Clay/Faience/Lapis Shabti
const SHABTI_TIER_COLORS := [Color(0.72, 0.42, 0.25), Color(0.25, 0.72, 0.66), Color(0.18, 0.28, 0.75)]
const SHABTI_STAT_RANGE := [[1, 4], [3, 6], [5, 8]]  # [A]
const SHABTI_BASE_PRICE := [60, 500, 900]           # [A] ergibt ~120 / ~860 / ~1.400 [V]
const SHABTI_PRICE_PER_STAT := [5, 30, 30]          # [A]
const SHABTI_WAGE := [1, 3, 6]                      # [A] Münzen pro Minute je Shabti, bewusst niedrig (Wunsch Nick) [B: Lohn je Minute]
const SHABTI_OFFERS := 3
const SHABTI_OFFER_REFRESH := 300.0                 # [A] Sekunden
const SHABTI_SPEED := 2.6                           # [A] m/s
const SHABTI_POST_RANGE := 12.0                     # [A]
const SHABTI_POST_SLOTS := 4                        # [A]
const SHABTI_PLACE_INTERVAL := 0.8                  # [A] Sekunden pro Ziegel
const SHABTI_SCOOP_TIME := 1.2                      # [A]
# --- Förderbänder -------------------------------------------------------------
const BELT_SPEED := 0.6        # [A] Felder (2,5 m) pro Sekunde
const BELT_GAP := 0.5          # [A] Abstand zwischen Ziegeln (Feldanteile) → 2 Ziegel pro Feld
const BELT_REFUND_FULL := true
const ROLLSTEIG_SPEED := 4.0   # [A] m/s
# --- Antrieb ---------------------------------------------------------------------
const SHAFT_KINDS := ["welle", "getriebe", "wellenaufsatz", "tempo"]
## Quellen: U/min und Belastbarkeit [V]
const POWER_SOURCES := {
	"handkurbel": {"rpm": 8.0, "cap": 64.0},
	"wasserrad": {"rpm": 8.0, "cap": 256.0},
	"tretrad": {"rpm": 6.0, "cap_per_rpm": 20.0, "rpm_max": 28.0},
}
## Verbraucher: Belastung je U/min [V Schlammrad 48 bei 8 U/min, sonst A]
const POWER_USE := {"tonschoepfer": 12.0, "schlammrad": 6.0, "blasebalg": 4.0, "zahnradhand": 8.0, "polierrad": 4.0, "druckpresse": 6.0, "wiegesieb": 6.0}  # Wiegesieb [V 48 bei 8 U/min]
const GEAR_RATIOS := [[0.5, 1.0, 2.0, 3.0], [0.25, 1.0 / 3.0, 0.5, 1.0, 2.0, 3.0, 4.0, 5.0],
	[0.125, 0.25, 1.0 / 3.0, 0.5, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 8.0]]   # Stufe 1/2/3 [V ÷2…×3, ×5, ×8]
const GEAR_UPGRADE_COST := [250, 750]      # [V 250, A]
const SCHLAMMRAD_G_PER_REV := 600           # [A] Lehm je Umdrehung
const SCHLAMMRAD_RANGE := 3.5               # [V]
const SCHLAMMRAD_BANK := 9.0                # [A] max. Abstand zum Flussufer
const BLASEBALG_BONUS_PER_RPM := 0.125      # [A] +100 % bei 8 U/min
const BRENNOFEN_RANGE := 2.4                # [V]
const BRENNOFEN_BONUS := 3.0                # [V] ×4
const ZAHNRADHAND_REVS_PER_BRICK := 1.0     # [A]
const WASSERRAD_PFLEGER_BONUS := 0.2        # [V] zwei Pfleger bis +40 %
const CRANK_HOLD := 0.6
# --- Veredeln [V v5 1:37:50 Polierrad-Upgrades] -------------------------------------
const POLIERRAD_TIME := [2.0, 1.4, 0.9, 0.6]          # s pro Ziegel je Stufe [V 1.4→0.9, A Rest]
const POLIERRAD_TIME_COST := [1200, 2500, 4000]       # [V 2.500, A]
const POLIERRAD_BIN := [1, 2, 4]                      # Behälter-Faktor [V ×2→×4]
const POLIERRAD_BIN_BASE := 40                        # [V 160 bei ×4]
const POLIERRAD_BIN_COST := [600, 1200]               # [V 1.200, A]
const POLIERRAD_SEATS := [2, 3, 4]                    # [V „2 seats → 3 Plätze“, „up to 4“]
const POLIERRAD_SEAT_COST := [2500, 5000]             # [V 2.500, A]
const POLIERRAD_SEAT_WEIGHT := [1.0, 0.6, 0.4, 0.3]   # [V „×1, +0,6, +0,4, …“]
const POLIERRAD_POWER_USE := 4.0                      # [A] Belastung je U/min
const POLIERRAD_RPM_TEMPO := 0.06                     # [A] +6 % Tempo je U/min
const SCHREIBER_RATE := 0.5                           # [A] Schnitzen halb so schnell wie Polieren
const GLASUROFEN_CAP := 8                             # [A]
const GLASUROFEN_TIME := 6.0                          # [A] s pro Ziegel
const PRESSE_CAP := 20                                # [A]
const PRESSE_TIME_16 := 10.0                          # [V] alle 10 s einen bei 16 rpm
const PRESSE_POWER_USE := 6.0                         # [A]
# Monument-Qualität je Ziegelsorte [V Obelisk: poliert 34/25, glasiert 60/25, golden 279/25; geschnitzt A]
const MONUMENT_QUALITY := {1: 1.0, 2: 1.36, 3: 2.4, 4: 11.16, 5: 1.8}
# --- Gold [V v5 1:47–2:20, 3:01] ------------------------------------------------------
const GOLD_CARRY_CAP := 100                    # [V „Gold · 31 / 100“]
const GOLD_PER_BRICK := 20                     # [V „next 20 Goldplättchen“]
const GOLD_WHITE_HOT := 0.85                   # [V „White-hot at 85 % saves 25 % gold“]
const GOLD_WHITE_SAVE := 0.25
const SIEB_TON_CAP_G := 6000                   # [V „Ton 6 / 6 kg“]
const SIEB_PAN_CAP := 60                       # [V „Schale 0 / 60 Goldplättchen“]
const SIEB_HIT_G := 250                        # [A] Ton je Schwenk
const SIEB_FLAKES_PER_KG := 3.0                # [A]
const SIEB_NUGGET := 8                         # [V „hat ein Nugget gefunden! (+8 Splitter)“]
const SIEB_NUGGET_CHANCE := 0.02               # [A]
const SIEB_FEVER_CHANCE := 0.03                # [A] GOLDFIEBER je Schwenk
const SIEB_FEVER_TIME := 12.0                  # [A]
const SIEB_SHABTI_G_PER_S := 40.0              # [A] „ein Shabti siebt auch, langsamer“
const TRUHE_CAP := 500                         # [A]
const WIEGE_TON_CAP_G := 12000                 # [V „Ton 12 / 12 kg“]
const WIEGE_PAN_CAP := 120                     # [V „Schale 0 / 120“]
const WIEGE_G_PER_S := 100.0                   # [V 200 g/s bei ×2, 50 g/s bei ×0,5]
const WIEGE_RPM_FULL := 16.0                   # [V 8 U/min → ×0,5, 36 U/min → ×2]
const WIEGE_RPM_MAX := 32.0                    # [V „max at 32 U/min“]
const WIEGE_FLAKES_PER_KG := 2.0               # [A]
const TIEGEL_MELT := 3.0                       # [V „Schmilzt bis zu 3.0 Goldplättchen pro Sekunde“]
const TIEGEL_MELT_FROM := 0.4                  # [A] darunter „zu kalt zum Schmelzen“
const TIEGEL_CREW_HEAT := 0.75                 # [V „Mannschaft … up to 75 %“]
const TIEGEL_CREW_HEAT_RATE := 0.10            # [A] je Sekunde
const TIEGEL_BLOW_HEAT := 0.06                 # [A] je Pusten
const TIEGEL_BIN_BASE := 10                    # [V „40 to gild“ bei ×4]
const TIEGEL_CREW_TEMPO := 0.6                 # [V +127 % Mannschaft → ×1,76 Tempo]                     # s, solange gilt ein Kurbel-Impuls
const BELT_KINDS := ["schilfband", "rampe", "splitter", "merger", "sortierer", "rollsteig"]
const SHABTI_WORK_XP := 12                          # [A] Arbeitsschritte je Ausdauer/Fähigkeit-Punkt (×Stufe)
const SHABTI_NAMES := ["Kha", "Iti", "Tamit", "Webkhet", "Ahmose", "Nefer", "Meritaten", "Sennefer", "Hapu", "Ipi",
	"Bener", "Djehuti", "Khui", "Nakht", "Merit", "Paser", "Teti", "Sitre", "Henut", "Rumathra", "Kawab", "Hesy", "Neferu", "Satamun"]
## [V] Namen aus dem Original, Wirkung [A] wo nicht ablesbar
const SHABTI_TRAITS := {
	"feine_haende": {"name": "Feine Hände", "good": true, "desc": "Poliert 30 % schneller"},
	"vorsaenger": {"name": "Arbeitslied-Vorsänger", "good": true, "desc": "Jeder andere Shabti am selben Arbeitsplatz arbeitet 10 % besser"},
	"thoths_hand": {"name": "Thoths Hand", "good": true, "desc": "Fähigkeit wächst doppelt so schnell"},
	"lastentraeger": {"name": "Lastenträger", "good": true, "desc": "Trägt 2 Ziegel mehr"},
	"flinke_fuesse": {"name": "Flinke Füße", "good": true, "desc": "Läuft 20 % schneller"},
	"brotbauch": {"name": "Brotbauch", "good": false, "desc": "Will 30 % mehr Lohn"},
	"traege": {"name": "Träge", "good": false, "desc": "Arbeitet 15 % langsamer"},
	# Spezialgebiete [A, Spielerwunsch 0.8.6]: jedes Marktangebot kann eine Sache besonders gut
	"lehmgraeber": {"name": "Lehmgräber", "good": true, "spec": true, "desc": "Schöpft Lehm und Ton 100 % schneller und läuft dabei 30 % flinker"},
	"krugtraeger": {"name": "Krugträger", "good": true, "spec": true, "desc": "Trägt 50 % mehr Lehm pro Gang"},
	"meistermaurer": {"name": "Meistermaurer", "good": true, "spec": true, "desc": "Trägt beim Bauen doppelt so viele Ziegel und setzt sie 50 % schneller"},
	"laufbursche": {"name": "Laufbursche", "good": true, "spec": true, "desc": "Läuft beim Schleppen und Bauen 40 % schneller"},
	"goldwaescher": {"name": "Goldwäscher", "good": true, "spec": true, "desc": "Siebt Gold 100 % schneller"},
	"meisterpolierer": {"name": "Meisterpolierer", "good": true, "spec": true, "desc": "Poliert 100 % schneller (Polierstein und Polierrad)"},
	"kraftsportler": {"name": "Kraftsportler", "good": true, "spec": true, "desc": "Trainiert an Hantelbank und Laufband 100 % schneller"},
	"tretradlaeufer": {"name": "Tretradläufer", "good": true, "spec": true, "desc": "Dreht das Tretrad 50 % schneller"},
}
const SHABTI_REROLL_COST := 100                     # [A, Spielerwunsch] neue Angebote im Schabti-Markt
