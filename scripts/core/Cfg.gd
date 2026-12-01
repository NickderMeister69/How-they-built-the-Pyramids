class_name Cfg
## Zentrale Spielkonstanten.
## [V] = aus den Gameplay-Videos abgelesen (docs/REFERENZ_VIDEOS.md)
## [B] = aus Text-Quellen belegt · [A] = Annahme (im Original nicht ablesbar)

const GAME_VERSION := "0.5.0"
const SAVE_VERSION := 3
const NET_PROTOCOL := 5

# --- Pyramide -----------------------------------------------------------
const LAYERS_CLASSIC := 26          # [V] 26 Schichten, 23.426 Ziegel
const LAYERS_GRAND := 43            # [B] Große Pyramide 105.995 Ziegel
const BRICK := 2.5                  # [V] Schichthöhe 2,5 m ("2.5 m up")
const PYRAMID_CENTER := Vector3(0, 0, 0)
const CAPSTONE_VALUE := 100         # [V] Schicht 26: "Ziegel im Wert von 100"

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
const MAT_COIN_MULT := {1: 1, 2: 2, 3: 5, 4: 30}   # [B]
const MAT_NAMES := {1: "Lehmziegel", 2: "polierter Ziegel", 3: "glasierter Ziegel", 4: "goldener Ziegel"}
const MAT_COLORS := {
	1: Color(0.86, 0.70, 0.45),
	2: Color(0.93, 0.82, 0.60),
	3: Color(0.30, 0.66, 0.66),
	4: Color(1.0, 0.80, 0.25),
}

# --- Lehm und Formen ----------------------------------------------------
const MOLD_CLAY_G := 600            # [B] Form braucht 600 g
const MOLDS_PER_RACK := 4           # [V] "Formenregal ×4"
const DRY_TIME := 20.0              # [A]
const BLOW_MULT := 3.0              # [A] Pusten (RMB) – "damit es schneller trocknet" [V]
const FAN_DRY_BONUS := 1.0          # [V] "Standventilator +100 %"
const FAN_RANGE := 5.0              # [A]
const HOPPER_CAP_G := 40000         # [B]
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
const HEAT_SUN_IDLE := 0.25          # [A] pro Sekunde
const HEAT_SUN_WORK := 0.8           # [A]
const HEAT_SHADE := -5.0             # [A]
const HEAT_JUG := -60.0              # [A]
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
		"short": "Vier Formen für je einen Ziegel.", "desc": "Gieß 600 g Lehm in jede Form. Puste drauf (RMB), damit sie schneller trocknet."},
	"fan":    {"name": "Standventilator", "cat": "ton", "cost": 150, "step": 50, "unlock": 50,
		"short": "Trocknung +100 % vor ihm.", "desc": "Ein Windrad mit Papyrusflügeln. Formen vor ihm trocknen doppelt so schnell."},
	"hopper": {"name": "Tontrichter", "cat": "ton", "cost": 400, "step": 150, "unlock": 300,
		"short": "Füllt Formen in 3,5 m automatisch.", "desc": "Fasst 40 kg Lehm und gießt ihn selbstständig in leere Formen im Umkreis von 3,5 m."},
	"polierstein": {"name": "Polierstein", "cat": "veredeln", "cost": 80, "step": 40, "unlock": 300,
		"short": "Poliert Lehmziegel von Hand: ×2 wert.", "desc": "Leg einen Lehmziegel auf den Stein und reib ihn blank: E halten und die Maus bewegen. Polierte Ziegel zahlen auf der Pyramide doppelt."},
	"karren": {"name": "Königlicher Karren", "cat": "transport", "cost": 250, "step": 100, "unlock": 0,
		"short": "Schieb 90 Ziegel auf einmal.", "desc": "E schiebt den Karren. Lade Ziegel hinein (LMB) und setz sie direkt aus dem Karren auf die Pyramide. Eingesammelte Ziegel landen beim Schieben im Karren."},
	"arbeitsposten": {"name": "Arbeitsposten", "cat": "transport", "cost": 260, "step": 40, "unlock": 400,
		"short": "Gib deinen Shabti einen Job: schleppen, schlammen oder bauen – sogar oben auf der Pyramide.",
		"desc": "Setz bis zu 4 Shabti an den Posten. E wechselt die Aufgabe: Schleppen (fertige Ziegel aus Formen in Kisten und Lager), Schlammen (Lehm in leere Formen) oder Bauen (Ziegel aus Kisten und Lagern auf die Pyramide). Lässt sich auch auf die Pyramide stellen."},
	"crate":  {"name": "Ziegelkiste", "cat": "transport", "cost": 40, "step": 4, "unlock": 0, "grid": true,
		"short": "Lagert 40 Ziegel; fertige Formen daneben werfen ihre rein.", "desc": "LMB legt Ziegel ab, E nimmt sie wieder. Fertige Formen direkt daneben werfen ihre Ziegel selbst hinein. Förderbänder füllen und leeren sie."},
	"lager": {"name": "Lagerhaus", "cat": "transport", "cost": 400, "step": 20, "unlock": 1000, "grid": true,
		"short": "Ein Speicher für 400 Ziegel, den Förderbänder füllen und leeren.",
		"desc": "Bänder, die hineinzeigen, füllen es; Bänder, die von ihm wegführen, leeren es. LMB legt Ziegel ab, E nimmt sie. Darf auf der Pyramide stehen – blockiert dort aber die Ziegel darunter."},
	"rollsteig": {"name": "Königlicher Rollsteig", "cat": "transport", "cost": 20, "step": 0, "unlock": 200, "line": true,
		"short": "Ein Laufband: Tritt drauf und gleite in Pfeilrichtung davon.", "desc": "Zieh eine Linie (LMB gedrückt halten). Wer draufsteht, gleitet in Pfeilrichtung. R dreht den Pfeil, Strg kehrt ihn um."},
	"schilfband": {"name": "Schilfband", "cat": "foerder", "cost": 3, "step": 0, "unlock": 400, "line": true,
		"short": "Zieh eine Linie; Ziegel fahren darauf mit.", "desc": "LMB ziehen zum Verlegen · R Pfeil · Strg umkehren. Ein Band nimmt nur von hinten auf; zum Zusammenführen gibt es den Merger. Ziegel am Bandende warten, bis vorne Platz ist (Kiste, Lager oder nächstes Band)."},
	"rampe": {"name": "Förderrampe", "cat": "foerder", "cost": 15, "step": 0, "unlock": 600,
		"short": "Trägt ein Band eine Pyramidenstufe hoch oder runter.", "desc": "Vor eine Stufe setzen und mit R in Fahrtrichtung drehen: zeigt sie auf die Stufe, geht es hinauf; zeigt sie von der Stufe weg, geht es hinunter."},
	"splitter": {"name": "Splitter", "cat": "foerder", "cost": 40, "step": 0, "unlock": 800,
		"short": "Verteilt die Ziegel eines Bands nach vorne, links und rechts.", "desc": "Nimmt von hinten auf und gibt reihum nach vorne, links und rechts ab – wo gerade Platz ist."},
	"merger": {"name": "Merger", "cat": "foerder", "cost": 40, "step": 0, "unlock": 800,
		"short": "Führt bis zu drei Bänder abwechselnd zu einem zusammen.", "desc": "Nimmt von hinten, links und rechts auf – immer abwechselnd – und gibt nach vorne ab."},
	"sortierer": {"name": "Sortierer", "cat": "foerder", "cost": 90, "step": 0, "unlock": 1200,
		"short": "Schickt jede Sorte zu dem Ausgang, den du wählst.", "desc": "E stellt für die Ziegelsorte in deiner Hand (sonst polierte Ziegel) den Ausgang um: vorne, links oder rechts."},
	"obelisk": {"name": "Obelisk des Ra", "cat": "monumente", "cost": 300, "step": 0, "unlock": 0, "unique": true, "need": 151,
		"blessing": "Segen des Ra · Trocknung +25 %", "short": "Füll ihn mit Ziegeln: Formen trocknen für immer schneller.",
		"desc": "Eine Steinnadel für den Sonnengott, 23 m hoch. Füll ihn mit 151 Ziegeln: vollendet gibt er dem ganzen Team für immer Trocknung +25 %. Einer pro Team."},
	"anubis": {"name": "Statue des Anubis", "cat": "monumente", "cost": 800, "step": 0, "unlock": 0, "unique": true, "need": 228,
		"blessing": "Schnelligkeit des Anubis · Laufen & Klettern +12 %", "short": "Füll sie mit Ziegeln: das Team läuft und klettert schneller.",
		"desc": "Der Schakalgott wacht über die Baustelle. Füll ihn mit 228 Ziegeln: das ganze Team läuft und klettert für immer 12 % schneller. Einer pro Team."},
	"hantelbank": {"name": "Hantelbank", "cat": "ausruhen", "cost": 120, "step": 40, "unlock": 0,
		"short": "Trainiert Stärke.", "desc": "E: Kombo-Training. Stärke erhöht, wie viele Ziegel du tragen kannst."},
	"laufband": {"name": "Laufband", "cat": "ausruhen", "cost": 120, "step": 40, "unlock": 0,
		"short": "Trainiert Tempo.", "desc": "E: Kombo-Training. Tempo erhöht deine Laufgeschwindigkeit."},
	"sonnensegel": {"name": "Sonnensegel", "cat": "ausruhen", "cost": 30, "step": 10, "unlock": 0,
		"short": "Spendet Schatten.", "desc": "Darunter kühlst du ab. Arbeiten in der Sonne heizt dich auf."},
	"wasserkrug": {"name": "Wasserkrug", "cat": "ausruhen", "cost": 25, "step": 10, "unlock": 0,
		"short": "E: Ein Schluck kühlt dich ab.", "desc": "Ein kühler Schluck senkt deine Hitze sofort deutlich."},
	"schilfliege": {"name": "Schilfliege", "cat": "ausruhen", "cost": 45, "step": 15, "unlock": 0,
		"short": "E: Nickerchen – ausgeruht.", "desc": "Ein kurzes Nickerchen kühlt dich ganz ab. Danach bist du ausgeruht: Hitzeaufnahme −20 %."},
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
		"text": "Halt RMB, um jeder trocknenden Form vor dir mit %s-fachem Tempo Luft zuzufächeln.", "vals": [0, 2.5, 4]},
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
}
