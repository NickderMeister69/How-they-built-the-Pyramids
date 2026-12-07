class_name Cfg
## Zentrale Spielkonstanten.
## [V] = aus den Gameplay-Videos abgelesen (docs/REFERENZ_VIDEOS.md)
## [B] = aus Text-Quellen belegt · [A] = Annahme (im Original nicht ablesbar)

const GAME_VERSION := "0.9.122"
const SAVE_VERSION := 12   # 0.9.86: holes, layers_paid
const NET_PROTOCOL := 132   # 0.9.122: Händlerkarten Münzvarianten (segen_ra_m, goldhandschuhe_m) und Zwiebeln, Rezept Zwiebelwasser (Gäste kennen die neuen Karten-IDs); 0.9.121: Teamfaktor nach Spielerzahl (Gäste rechnen mit Cfg); 0.9.120: Zeitbonus der Krönungswertung nach Spielerzahl (Gäste rechnen mit Cfg); 0.9.119: Tretrad 2–3 Läufer (Gäste rechnen mit Cfg); 0.9.118: Meilenstein-Prämien;0.9.112: Händlerkarte Belebungsrolle, Handbinden Hitzeschutz, Palmwedel II; 0.9.111: Taubenschlag-Upgrade Flugweite; 0.9.110: Händlerkarte Gerberhandschuhe (leather); 0.9.109: Belebungsformel II 2.500, Goldwandlung 1.400 mit Preisstreuung; 0.9.108: Stärke-XP-Kurve nach Videos; 0.9.107: Lehm-Fassung wächst mit der Stärke; 0.9.105: Tempo-Stufen √-Kurve, eigene Tempo-XP; 0.9.104: Waschpfanne/Wiege/Tiegel-Upgrades nach vR2; 0.9.103: Teeküche-Folgepreis ×1,4; 0.9.102: Stapel 3 + 1 je Stärke, Stärke Lv 0 = 60 XP; 0.9.101: Ventilator-Reichweite I kostet 50; 0.9.96: Sprunggrenze für Gast-Positionen; 0.9.95: Hantelbank-/Laufband-Upgrades; 0.9.94: Ziegelkiste-Upgrades, Preise Taubenturm/Goldschmelze; 0.9.93: Brennofen-Upgrades; 0.9.92: Karren auf Rampe, Geländer spart Gebäude aus; 0.9.91: Platzierung nach Modellmaß; 0.9.90: Sammelversion; 0.9.89: Gestell nennt Kiste/Zulieferer; 0.9.88: Trocknungsquellen im Tooltip; 0.9.87: Brennofen-Reichweite 3,4 m; 0.9.86: gestopftes Loch zahlt nichts, Schicht-Bonus einmal (holes, layers_paid); 0.9.85: Sammelversion (Shabti-Grafik nach Original, nur Darstellung); 0.9.84: Shabti halb so groß wie der Spieler, Polierstein-Hocker näher, Wegsuche-Fix (Gäste rechnen mit Cfg); 0.9.83: Shabti tragen Hacke und Korb (nur Darstellung); 0.9.82: Shabti liegt beim Tragen in den Händen, Goldfunken beim Absetzen (nur Darstellung); 0.9.81: Shabti-Figur näher am Original (nur Darstellung); 0.9.80: Shabti gehen um Gebäude herum (Wegsuche); 0.9.79: Aufschwingen auf Stufen wie im Original; 0.9.78: Sänfte klettert die Pyramide hinauf; 0.9.77: Taste M Ton aus/an; 0.9.76: Shabti-Namen eindeutig; 0.9.75: Shabti tragen mit Armen; 0.9.74: rundes Shabti-Kopftuch, Sprechblase über Namensschild; 0.9.73: Shabti-Animationen (nur Darstellung); 0.9.70: Große Pyramide erst nach gekrönter normaler; 0.9.69: Host-Schalter --layers, Felsen-Sperrzone Große Pyramide; 0.9.68: Prestige-Posten Gravierter Fries und Goldener Ring (Krönungstafel); 0.9.67: Händlerkarten Shabti-Tausch (neue Eigenschaft Blattgold, Gold-Shabti) und Feilscherglück (Gong gratis); 0.9.66: Händlerkarte Honig, Rezepte Honigwasser/Gerstentrunk/Milchtee; 0.9.65: Zierband 250 je Ziegel; 0.9.64: Prestige-Multiplikatoren Gesindewerk/Schleuderkunst/Federpost; 0.9.63: Preise Polierrad/Wiegesieb/Tribok/Schlammrad/Tonschöpfer, Goldchance 0,5 %; 0.9.62: Shabti-Haltung am Polierstein (nur Ansicht); 0.9.61: Arbeitsposten-Preise 800/1.000; 0.9.60: Basarpreis Doppelgriff II; 0.9.59: Tribok-Grundwerte, Brieftaubenturm-Upgrades; 0.9.53: neue Eigenschaft schwerer_bau (alte Gäste kennen sie nicht), Shabti-XP-Kurve; 0.9.52: Arbeitsposten-Upgrades, Basar-/Freischalt-/Glasurofen-Werte; 0.9.51: Tribok-Upgrades und Schützen, Polierrad-Preise; 0.9.50: Schlammrad-Upgradepreis und Brause-Dauer geändert (Gäste rechnen mit Cfg); 0.9.47: Goldsplitter als Bandgut (Material 10); 0.9.46: neue Eigenschaft kurze_beine (alte Gäste kennen sie nicht); 0.9.45: Ritzbank mit Ein-/Ausgangsfach (inp/out); 0.9.44: req_carve_begin/req_carve (Schnitz-Minispiel); 0.9.42: Schleifrad-Plätze, Shabti-Feld sit; 0.9.41: Nil-Kai versetzbar; 0.9.40: Polierstein-Mannschaft (crew), Feld face, Sitzen am Arbeitsplatz; 0.9.39: Polierstein mit Ein- und Ausgang; 0.9.38: Blasebalg heizt Goldtiegel, Händlerpreise wachsen mit den Ziegeln; 0.9.36: Nil-Kai als Bauplan, Abfahrt beim Annehmen verlängert; 0.9.35: Shabti-Markt mit Gong, Umbenennen, ev_offers mit Timer; 0.9.34: Gebetsmatten (Monument-Upgrades), Basar-Freischaltungen; 0.9.33: Peitsche kaufen (req_buy_plan, ev_whip_bought), Wagen-Upgrades; 0.9.32: Upgrade-Reihen für den Topfblasebalg, Lehmhaufen im Reiter Transportieren; 0.9.31: Upgrade-Reihen für Tontrichter, Lehmhaufen und Ziegelspeicher; 0.9.30: Fayenceofen an der Welle; 0.9.29: neue Eigenschaft wasserscheu (alte Gäste kennen sie nicht); 0.9.28: Feld act

# --- Pyramide -----------------------------------------------------------
const LAYERS_CLASSIC := 26          # [V] 26 Schichten, 23.426 Ziegel
const LAYERS_GRAND := 43            # [B] Große Pyramide 105.995 Ziegel
const BRICK := 2.5                  # [V] Schichthöhe 2,5 m ("2.5 m up")
## Loser Ziegel (geworfen, fallen gelassen) – Kantenlänge in m [B]: passt genau in eine Ziegelform (v3 11:44)
## und ist etwa halb so breit wie ein Pyramidenfeld (v3 6:14). Vor 0.9.5: fast ein ganzes Feld (2,45 m).
const LOOSE_BRICK := 1.15
## Ziegel in der Hand (Ego-Sicht) [B v3 3:40/6:14]: ein Ziegel rechts unter der Bildmitte (ca. 54–73 % der
## Bildbreite), also knapp 1/5 der Bildbreite. Vor 0.9.5 war er ein Viertel breit und saß weiter rechts.
const HAND_BRICK := 0.26
const HAND_STACK_SHOW := 10           # [B v3 6:50–11:00: 6/6 und 7/7 stehen als Säule bis zum oberen Bildrand]
const PYRAMID_CENTER := Vector3(0, 0, 0)
const CAPSTONE_VALUE := 100         # [V] Schicht 26: "Ziegel im Wert von 100"
const LAYER_BONUS_SHARE := 0.8       # Teamfaktor bei 1 Spieler (= TEAM_FACTOR_BY_PLAYERS[0]) [V v2 72:30–73:20: 121×7×0,8 = 678, 49×8 → 314, 9×10 → 72; B s14]
## Teamfaktor T je Spielerzahl (Index 0 = 1 Spieler … 7 = 8 Spieler) seit 0.9.121.
## Schichtbonus = T × Ziegel der Schicht × Ziegelwert, Meilenstein-Prämie = T × b(N).
## 1 Spieler 0,80 [V v2, B s14: 3 Schichten]; 2 Spieler 1,0644 [B s12: konstant Schicht 14–24; 1,0644 trifft alle 5 Schichtwerte
## aus s12 exakt (1.996/2.252/1.878/1.538/902); Meilensteine 22.000/23.000 → 3.193/4.790 statt [V] 3.192/4.788, Rundungsabweichung ±2, ungeklärt];
## 3 Spieler 1,1727 [A] Mittelwert aus 2 und 4; 4 Spieler 1,281 [B vSE: 4 gleichzeitig online, T = 1,281 [V]];
## 5 Spieler 1,369 [V vHK, Spielerzahl dort 4–5 offen, als 5 gewertet [A]: nur so passt die abflachende Kurve];
## 6–8 Spieler 1,369 [A] (nicht hochgerechnet). Kurve: +0,264, +0,108, +0,108, +0,088.
## Es zählt die Spielerzahl der Welt (WorldState.players, wie beim Zeitfaktor der Krönung) im Moment des Abschlusses [A].
const TEAM_FACTOR_BY_PLAYERS := [0.8, 1.0644, 1.1727, 1.281, 1.369, 1.369, 1.369, 1.369]

## Teamfaktor T für Schichtbonus und Meilenstein-Prämien; Spielerzahl auf 1..8 geklemmt (0 → 1).
static func team_factor(players: int) -> float:
	return float(TEAM_FACTOR_BY_PLAYERS[clampi(players, 1, TEAM_FACTOR_BY_PLAYERS.size()) - 1])

## Meilenstein-Prämie bei N gesetzten Ziegeln = team_factor(Spieler) × b(N) [V vHK, vSE, s12, s14].
## [N, b] belegt [V]: 25, 50, 100, 250, 350, 500, 800, 1.000, 1.250–2.000, 2.300, 3.000, 3.500/4.000–6.500/10.000; keine Prämie bei 2.500 [V].
const MILESTONES := [[25, 50], [50, 50], [100, 100], [250, 150], [350, 200], [500, 300], [800, 300], [1000, 400],
	[1250, 500], [1500, 500], [1750, 500], [2000, 500], [2300, 600], [3000, 525]]
const MILESTONE_MID_FROM := 3500     # [V] 3.500 … 10.000 alle 500 Ziegel b = 375 (Zwischenschritte 7.000–9.500 [A])
const MILESTONE_MID_TO := 10000
const MILESTONE_MID_B := 375
const MILESTONE_HI_FROM := 11000     # [V] ab 11.000 alle 1.000 (11.500 ohne Prämie [V]; 17.000/18.000 [V s14: b 1.500/2.250], 22.000/23.000 [V s12: b 3.000/4.500 = 750 × Wert 4/6]; 19.000, 22.500+ [A])
const MILESTONE_HI_B := 750          # [V] b = 750 × Ziegelwert der Schicht des N-ten Ziegels (11.000 → 750, 12.000–16.000 → 1.500, 20.000/21.000 → 2.250)
const SHIP_BEAM_INTERVAL := 2.0     # [A] so oft beamt das Mutterschiff von selbst etwas hoch
const BEAM_REACH := 40.0             # [A] so weit reicht der Strahl, den ein Spieler lenkt
const SUMMIT_RADIUS := 7.0           # [A] so nah müssen alle an der Spitze stehen, um zu krönen
## Namensvorschläge für die Pyramide [eigene Texte; dass Vorschläge den Spielernamen enthalten können, ist V]
const PYRAMID_NAMES := ["Der Krumme Kegel", "Das Gipfelwerk von %s", "Lehmgebirge", "Ziegelgipfel", "Das Achte Weltwunder",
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
const MAT_COIN_MULT := {1: 1, 2: 2, 3: 5, 4: 30, 5: 3}   # [B]; glasiert 5 [V vS 0:47:58]; geschnitzt ×3 [V Schreiberbank]
const MAT_NAMES := {1: "Lehmziegel", 2: "polierter Ziegel", 3: "glasierter Ziegel", 4: "goldener Ziegel", 5: "geschnitzter Ziegel", 9: "Tonklumpen", 10: "Goldsplitter"}
## Ton auf Bändern [V Lehmhaufen „Bänder füllen es und tragen ihn ab“]: ein Klumpen = CLAY_LUMP_G Gramm [A]. Kein Ziegel – nie in Stapel oder Pyramide.
const MAT_CLAY := 9
const CLAY_LUMP_G := 1000
## Goldsplitter auf Bändern (0.9.47) [V v5 1:47:41 „fahren auf Bändern, füllen eine Goldtruhe“]: ein Bandstück = 1 Splitter [A],
## Aussehen (kleines goldenes Stück) [A]. Nur die Goldtruhe nimmt sie an; zum Tiegel trägt man sie von Hand [V].
const MAT_GOLDCHIP := 10
const MAT_COLORS := {
	1: Color(0.86, 0.70, 0.45),
	2: Color(0.93, 0.82, 0.60),
	3: Color(0.30, 0.66, 0.66),
	4: Color(1.0, 0.80, 0.25),
	5: Color(0.78, 0.58, 0.36),
	9: Color(0.42, 0.28, 0.18),
	10: Color(1.0, 0.76, 0.12),
}

# --- Geschnitzte Ziegel (0.9.43) -----------------------------------------
# Code = Basisart + 16 × Qualitätsstufe (1..10 = 10..100 %), passt in ein Byte. Alter Code 5 = Lehm, 100 % (alte Spielstände).
# Schnitzen ist ein Wert-Faktor auf jede Ziegelart [V v3/vI Münzprobe]; Stützpunkte Qualität → Faktor [V], dazwischen linear [A].
const CARVE_CURVE := [[0.0, 0.5], [0.24, 0.7], [0.47, 0.9], [0.72, 1.6], [0.99, 2.9], [1.0, 3.0]]

static func is_carved(m: int) -> bool:
	return m == MAT_CARVED or m >= 16

## Kategorie für Namen, Farben, Prestige und Sortierer: alle geschnitzten zählen als MAT_CARVED.
static func kind(m: int) -> int:
	return MAT_CARVED if is_carved(m) else m

static func base_of(m: int) -> int:
	if m == MAT_CARVED:
		return MAT_PLAIN
	return m & 15 if m >= 16 else m

static func carve_quality(m: int) -> float:
	if m == MAT_CARVED:
		return 1.0
	return (m >> 4) / 10.0 if m >= 16 else 0.0

static func carved_mat(base: int, q: float) -> int:
	return base_of(base) + 16 * clampi(roundi(q * 10.0), 1, 10)

static func carve_factor(q: float) -> float:
	for i in range(1, CARVE_CURVE.size()):
		var a: Array = CARVE_CURVE[i - 1]
		var b: Array = CARVE_CURVE[i]
		if q <= float(b[0]):
			return lerpf(float(a[1]), float(b[1]), clampf((q - float(a[0])) / (float(b[0]) - float(a[0])), 0.0, 1.0))
	return 3.0

## Münz-Faktor eines Ziegels (bei geschnitzten mit Bruchteil).
static func coin_mult(m: int) -> float:
	var f := float(MAT_COIN_MULT.get(base_of(m), 1))
	return f * carve_factor(carve_quality(m)) if is_carved(m) else f

static func mat_name(m: int) -> String:
	if not is_carved(m):
		return MAT_NAMES.get(m, "Ziegel")
	var b := base_of(m)
	var n: String = "geschnitzter Ziegel" if b == MAT_PLAIN else "geschnitzter " + str(MAT_NAMES[b])
	return "%s (%d %%)" % [n, int(round(carve_quality(m) * 100.0))]

static func mat_color(m: int) -> Color:
	if is_carved(m):
		return MAT_COLORS[base_of(m)].darkened(0.12)
	return MAT_COLORS.get(m, Color.WHITE)

# --- Lehm und Formen ----------------------------------------------------
const MOLD_CLAY_G := 600            # [B] Form braucht 600 g
const MOLDS_PER_RACK := 4           # [V] "Formenregal ×4"
const DRY_TIME := 20.0              # [A]
const BLOW_MULT := 3.0              # [A] Pusten (RMB) – "damit es schneller trocknet" [V]
const FAN_DRY_BONUS := 1.0          # [V] "Standventilator +100 %"
const FAN_RANGE := 4.5              # [V v5 0:16:04 „4.5 m“] Grundreichweite (Stufe 1)
## Upgrades (0.9.57) [V v5 2:47:25–32, „LEVEL 3/7“, je Wert LEVEL x/4]
const FAN_POWER := [1.0, 1.5, 2.0, 2.5]           # [V +100 → +150 % für 60, +150 → +200 % für 250; A Stufe 4]
const FAN_POWER_COST := [60, 250, 800]            # [V 60, 250; A 800]
const FAN_RANGES := [4.5, 5.0, 5.5, 6.5]          # [V 4,5 (v5 0:16:04), 5 m (Tooltip 2:47:25), 5,5 → 6,5 für 800]
const FAN_RANGE_COST := [50, 200, 800]            # [V 50 (Wyzcorn Bq3jRw1-aTk 0:18, 4,5 → 5 m, Gold 119 → 69), 200, 800]
const FAN_HAND_RANGE := [0.0, 3.0, 4.5]   # Palmwedel-Reichweite je Stufe [A I; V II „4,5 m“ vPT 0:42:09]
const FAN_HAND_MOLDS := [0, 4, 8]         # Palmwedel: so viele trocknende Formen gleichzeitig [A I; V II „8 Formen“ vPT 0:42:09]
const FAN_CONE_DOT := 0.5          # [A] Kegel ±60° (Bild v5 0:16:04 wirkt eher wie ±45°, nicht messbar)
const HOPPER_CAP_G := 20000         # [V] „Schluckt 20 kg Ton“, Tooltip „Ton 5.8 / 20 kg“
const LEHMHAUFEN_CAP_G := 40000     # [V] „Lagert 40 kg Ton“
## Tonschöpfer („Bagger“) [V v5 2:45–2:56, Upgrade-Menü 2:54:50]: gräbt Ton in seinen Trog und wirft ihn in nahe Formen und Tontrichter.
const TONSCHOEPFER_G_PER_S := 1200.0  # [V „1.200 g/s bei Antrieb ×1 wie gekauft“]
const TONSCHOEPFER_RPM_X1 := 16.0     # [V „16 U/min = ×1 Tempo · doppelte Drehzahl, doppeltes Tempo“]
const TONSCHOEPFER_BANK := 9.0       # [A] wie das Schlammrad (im Video am Ufer neben einem Lehmvorkommen gebaut)
const TONSCHOEPFER_THROW_G := 1000    # [A] Ton je Wurf (Menge pro Wurf im Video nicht ablesbar)
const TONSCHOEPFER_DRIVE_S := 20.0    # [A] so lange treibt ein Spieler nach E an („Bagger anwerfen, treibt es an wie ein Shabti“ [V])
const TONSCHOEPFER_DIG := [1.0, 1.5, 2.0, 3.0]        # [V ×1 → ×1,5 → ×2 (v5 2:56:43); V ×2 → ×3 (vPT 0:12:09)]
const TONSCHOEPFER_DIG_COST := [3000, 9000, 24000]   # [V 3.000 v5 2:54:47, V 9.000 v5 2:56:43, V 24.000 vPT 0:12:09]
const TONSCHOEPFER_TROG_KG := [40, 80, 160]          # [V 40 → 80 kg; V 80 → 160 kg vPT 0:12:09]
const TONSCHOEPFER_TROG_COST := [1500, 5000]         # [V 1.500; V 5.000 vPT 0:12:09]
const TONSCHOEPFER_RANGE := [3.5, 4.5, 6.0]          # [V 3,5 m frisch gebaut (v5 2:52:52), 4,5 → 6 m]
const TONSCHOEPFER_RANGE_COST := [300, 1200]         # [V vI 1:42:06 300; V 1.200]
const TONSCHOEPFER_INTERVAL := [0.4, 0.25, 0.15]     # [V vI 1:42:06 0,4 → 0,25; V 0,25 → 0,15 s]
const TONSCHOEPFER_INTERVAL_COST := [800, 3000]      # [V vI 1:42:06 800; V 3.000]
const HOPPER_RANGE := 3.5           # [B]
const HOPPER_FEED_G_PER_S := 300.0  # [A]
## Upgrade-Reihen (0.9.31) [V vG 1:51:12, v5 0:59:02 Tontrichter „LEVEL 1/9“; v5 1:18:00 Lagerhaus; vI 0:15:36 / vG 1:30:24 Lehmhaufen].
## Nur der erste Schritt je Wert ist belegt, die weiteren Stufen sind [A].
## 0.9.55 [V vG 2:07:13–19]: Kapazität 4 Stufen, Wurfweite 3 Stufen (zusammen weiter LEVEL x/9).
const HOPPER_CAP_KG := [20, 40, 80, 120]           # [V 4 Stufen, 20 → 40 für 200 (vG), 40 → 80 für 900 (v5 1:43:29); A 120]
const HOPPER_CAP_COST := [200, 900, 2500]          # [V 200, 900; A 2.500]
const HOPPER_INTERVAL := [0.6, 0.45, 0.3, 0.2]     # Wurfintervall s [V alle Stufen]; bei uns: Füllrate × 0,6 / Intervall
const HOPPER_INTERVAL_COST := [250, 1000, 3500]    # [V]
const HOPPER_REACH := [3.5, 4.5, 6.0]              # Wurfweite m [V]
const HOPPER_REACH_COST := [300, 1200]             # [V]
const LEHMHAUFEN_CAP_KG := [40, 80, 120]           # [V „Ton 36 / 80 kg“ vG 1:30:24, B 40 → 80 für 300; A 120]
const LEHMHAUFEN_CAP_COST := [300, 900]            # [B 300; A]
const LAGER_CAP_LV := [400, 1000, 2000]            # [V 400 → 1.000 für 800; A 2.000]
const LAGER_CAP_COST := [800, 2500]                # [V 800; A]
const CRATE_CAP := 40               # [V] „Lagert 40 Ziegel“
const LAGER_CAP := 400              # [V] „Ein Speicher für 400 Ziegel“
# Hantelbank [V vG 1:03:30 „LEVEL 1/4“] und Laufband [V vG 1:03:38 „LEVEL 1/5“]
const GYM_XP := [1.0, 1.25, 1.5, 2.0]              # Trainings-XP [V ×1 → ×1,25 für 100; A Rest]
const GYM_XP_COST := [100, 400, 1200]              # [V 100; V 400 vSE 1:32:32 (Laufband ×1,25 → ×1,5); A 1.200]
const TREAD_LANES := [1, 2]                        # Shabti hintereinander auf dem Laufband [V 1 → 2 für 600, „up to 2“]
const TREAD_LANES_COST := [600]                    # [V]
const TRETRAD_RUNNERS := [2, 3]                    # [V vHA 0:34:17 „LEVEL 1/2“, 2 → 3 Läufer nebeneinander; jeder weitere bringt weniger = POLIERRAD_SEAT_WEIGHT [A]]
const TRETRAD_RUNNERS_COST := [1500]               # [V vHA 0:34:17]
const TREAD_LANE_GAP := 0.55                       # [A] Abstand der beiden Läufer zur Mitte (Band 2,6 m lang)
# Ziegelkiste [V vG 0:54:49 „LEVEL 1/6“]: Fassung 1/4, Sammelradius 1/3
const CRATE_CAP_LV := [40, 80, 150, 250]           # [V 40 → 80 für 80; V 80 → 150 für 400 vB 28:18; A 250]
const CRATE_CAP_COST := [80, 400, 1200]            # [V 80, 400; A 1.200]
const CRATE_RADIUS := [2.2, 3.0, 4.0]              # [V 2,2 → 3 m für 100; V Höchststufe 4 m v5 2:45:00 (0.9.99)] – gemessen von der Kistenmitte bis zum Gestellrand [A]
const CRATE_RADIUS_COST := [100, 400]              # [V 100; A]
# Wagen [V v5 1:00:54 Lv 1/8: Kapazität 30 → 60 für 150, Räder ×1 → ×1,08 für 300; „42/90“ vI → 90 ist eine Ausbaustufe]; weitere Stufen [A]
const TROLLEY_CAP := [30, 60, 90, 120, 140]       # [V 30, 60, 90; V 140 „63 / 140“ vB 21:02 – als Höchststufe A; A 120]
const TROLLEY_CAP_COST := [150, 450, 1200, 3000]
const TROLLEY_WHEELS := [1.0, 1.08, 1.16, 1.24]
const TROLLEY_WHEELS_COST := [300, 900, 2400]
const TROLLEY_SPEED_MULT := 0.85    # [A]
const POLISH_MAX_RATE := 0.4        # [A] Fortschritt pro Sekunde: Schreiberbank von Hand und Shabti am Polierstein („langsam von allein“ V v5 0:23:56)

## Lehmschale/Amphore je Stufe: Kapazität g, Schöpfmenge g, Intervall s. [V] Stufe 2: 8 kg, 600 g / 0,14 s
const BOWL_LEVELS := [
	[1000, 150, 0.25], [3000, 375, 0.15], [8000, 600, 0.14], [16000, 900, 0.13],   # Stufe 1: 3 kg, 375 g / 0,15 s [V vG 0:07:12]; Stufe 3: 16 kg, 900 g / 0,13 s [V v5 1:13:43]
	[24000, 1100, 0.12], [32000, 1300, 0.11], [40000, 1600, 0.1]]   # [A]
## Lehm-Fassung × (1 + 0,15 · Stärke) [A, passt auf V: Lv 0 1,0 kg, Lv 1 „1.2 kg“ (H7jvIwo_1Kw 0:16), Lv 6 5,7 kg mit Amphore I = 3 kg (FpJR4V3I4h8 0:42)]
const CLAY_PER_STR := 0.15

# --- Spieler ------------------------------------------------------------
const INTERACT_REACH := 4.0
const SERVER_REACH_TOLERANCE := 4.0
# Sprunggrenze (0.9.96, eigene Absicherung, kein Original-Wert): springt die gemeldete Gast-Position schneller als
# POSE_MAX_SPEED (Sprint mit hohem Tempo-Level, Rollsteig, Fallen ist frei), sperrt der Server kurz seine Aktionen [A]
const POSE_MAX_SPEED := 30.0         # [A] m/s waagerecht + aufwärts
const POSE_MAX_DT := 1.0             # [A] s, längere Meldelücken zählen nur so viel
const POSE_SLACK := 4.0              # [A] m Spiel für gebündelte Pakete und Aufschwingen
const POSE_BLOCK := 0.3              # [A] s Aktionssperre nach einem Sprung
const WALK_SPEED := 5.5             # [A]
const SPRINT_MULT := 1.5            # [A]
const CLIMB_SPEED := 2.6            # [A] Klettern an Wänden ohne erreichbare Kante (Rückfall)
## Aufschwingen auf eine Stufe (0.9.79) [B v2 1:03:09, ein Fall]: Kamera schnellt hoch über die Kante, nickt dabei
## nach unten und setzt dann nach vorn auf; gesamt ≈ 0,6 s, Höhengewinn in ≈ 0,15–0,2 s; Hände bleiben in Ruhe.
const MANTLE_TIME := 0.6            # [B] Gesamtdauer
const MANTLE_RISE := 0.2            # [B] davon das Hochschnellen
const MANTLE_DIP := 0.35            # [A] stärkstes Nicken der Kamera nach unten (rad), Wert nicht messbar
const MANTLE_FWD := 0.8             # [A] so weit (m) setzt die Figur hinter der Kante auf (Kapselradius 0,35)
const MANTLE_MAX := 2.8             # [A] höchste Kante, die man so erreicht (Stufe 2,5 m + Luft)

## Aufschwingen bei Anteil u (0–1) einer Kante h Meter über dem Startpunkt [B v2 1:03:09]:
## x = Nicken der Kamera nach unten (rad), y = Hub (m), z = Weg nach vorn (m).
## Erst schnell hoch (MANTLE_RISE, abbremsend) und knapp über die Kante, dann nach vorn aufsetzen; das Nicken steigt
## mit dem Hub an und klingt beim Aufsetzen ab.
static func mantle_offset(u: float, h: float) -> Vector3:
	u = clampf(u, 0.0, 1.0)
	var rise := MANTLE_RISE / MANTLE_TIME
	var r := clampf(u / rise, 0.0, 1.0)
	var y := (h + 0.05) * (1.0 - (1.0 - r) * (1.0 - r))
	var f := clampf((u - rise) / (1.0 - rise), 0.0, 1.0)
	if f >= 1.0:
		y = h   # zum Schluss genau auf der Fläche
	var dip := MANTLE_DIP * (r if f <= 0.0 else 1.0 - f)
	return Vector3(dip, y, MANTLE_FWD * f * (2.0 - f))
const JUMP_VELOCITY := 5.0
const GRAVITY := 16.0
const BASE_STACK := 3               # [V Wyzcorn WXyRdc0To78 0:43 „1/3“ bei Stärke 0]
const STACK_PER_STRENGTH := 1       # [V H7jvIwo_1Kw 0:38 Lv 1 „carry 4 bricks“; FpJR4V3I4h8 0:42 Lv 6 = 9]
## Tempo-Stufe: Höchsttempo im Original 6,1 + 0,7·√Stufe m/s [V Lv 1/2/3 = 6,8/7,1/7,3 Wyzcorn lli9-Mmzta8; Lv 28 = 9,8 vR2 1:07:07]
## → Faktor 1 + 0,115·√Stufe; Grundtempo WALK_SPEED/SPRINT_MULT bleibt [A] (ob „top speed“ Gehen oder Rennen ist, ist offen).
const SPEED_PER_SQRT_LEVEL := 0.115
const THROW_SPEED := 11.0           # [A] reicht für ~9 m [V]
const THROW_PER_REACH_LVL := 1.6    # [A] "Weite Reichweite": 9 → 12 m

static func stack_capacity(strength: int) -> int:
	return BASE_STACK + STACK_PER_STRENGTH * strength

static func speed_mult(level: int) -> float:
	return 1.0 + SPEED_PER_SQRT_LEVEL * sqrt(float(maxi(level, 0)))

## XP bis zur nächsten Stufe; Stärke und Tempo haben eigene Kurven.
static func xp_needed(level: int, stat: String = "strength") -> int:
	if stat == "speed":
		if level <= 0:
			return 48   # [B Wyzcorn lli9-Mmzta8, klein lesbar]
		return int(round(15.57 + 57.43 * sqrt(float(level))))   # [V Lv 1 = 73, Lv 27 = 314 (vR2 1:07:00); Lv 2 = 97, Video 95]
	if level <= 0:
		return 60   # [V Wyzcorn H7jvIwo_1Kw 0:16 „Lv 0 · 0/60 XP“]
	# [V Lv 1 = 122 (H7jvIwo_1Kw), Lv 6 = 295 (vG 1:03:32), Lv 19 = 571 (vT 0:09:42), Lv 51 = 1.022 (vT 0:42:45)];
	# Kurve angepasst (±2 XP), Zwischenstufen [A] (0.9.108)
	return int(round(36.0 + 86.0 * pow(float(level), 0.62)))

## Shabti haben eine eigene, flachere Kurve [V vG 1:10–1:15 Profile: Wert 2 → 147 XP … 10 → 301 XP];
## außerhalb 2–10 dieselbe Form fortgesetzt (≈ 16 + 90·√Wert) [A].
const SHABTI_XP_NEED := {2: 147, 3: 174, 4: 197, 5: 218, 6: 237, 7: 255, 8: 271, 9: 287, 10: 301, 12: 329}   # 12 [V vJ M9KOlY7FN80]
static func shabti_xp_need(value: int) -> int:
	return int(SHABTI_XP_NEED.get(value, int(round(16.0 + 90.0 * sqrt(float(maxi(value, 1)))))))

# --- Hitze --------------------------------------------------------------
const HEAT_SUN_IDLE := 0.06          # [A] pro Sekunde (0.8.3: noch langsamer, Spielerwunsch)
const HEAT_SUN_WORK := 0.2           # [A] ≈ 8 min Arbeit in der Sonne bis zum Umkippen
const HEAT_SHADE := -5.0             # [A]
const HEAT_HUT_SIT := -10.0          # [A] sitzen in der Schattenhütte (Ventilator)
const HUT_SEATS := 3
# --- Nil-Kai und Nilhändler [V v5 2:26–2:28] ------------------------------------------
const TRADER_AWAY := 120.0           # [V] „Nächster Händler in ca. 2 Minuten“
const TRADER_STAY := 240.0           # [V] „Ein Händler legt am Nil-Kai an – 4 Min. zum Handeln!“
const TRADER_UNLOCK := 2000          # [V vI 0:44:10] Kai-Bauplan frei bei 2.000; Händler kommen erst, wenn ein Kai steht
const TRADER_ORDER_STAY := 360.0     # [V/B vT 0:39:12–16] Annehmen: Abfahrt von 3:29 auf etwa 6:00 verlängert
const TRADER_NAMES := ["Händlerin Nebet", "Kapitän Huni"]   # [V]
const TRADER_PRICE_VAR := 0.2        # [A] „Die Preise ändern sich bei jedem Besuch“ (±20 %)
## 0.9.38: Münzpreis wächst mit den gesetzten Ziegeln [A aus 3 Punkten derselben Karte: 250/500/1.250 bei
## 2.528/7.323/22.018 Ziegeln, build/video_frames/0938b/BERICHT_0938b.md]: Preis = coins × M(jetzt) / M(z), M(Z) = 120 + 0,0513·Z
const TRADER_M0 := 120.0
const TRADER_M_PER_BRICK := 0.0513
## 0.9.39: Warenmischung je Besuch [V vT 0:39:12 / 0:43:10 dieselbe Karte als „400 + 420 Lehmziegel“ und „350 + 45 kg Ton + 140 Lehmziegel“,
## beide ≈ 820 Gesamtwert; BERICHT_0938b A2.4/A2.5]. Karten mit Lehmziegeln (m1) teilen ihren Gesamtwert je Besuch neu auf.
const TRADER_CLAY_KG_VALUE := 7.3     # [A aus 2 Gleichungen] 1 kg Ton zählt wie 7,3 Münzen / Lehmziegel
const TRADER_SHARE_VAR := 0.06        # [A] Münzanteil schwankt ±6 Punkte um den der Karte (0,49 → 0,43 gesehen)
const TRADER_CLAY_CHANCE := 0.5       # [A] je Besuch: Warenteil mit Ton oder nur Lehmziegel
const TRADER_CLAY_SHARE := 0.7        # [B] mit Ton ≈ 70 % des Warenteils als Ton (vT 0:43:10 und v2 0:55:24 je 0,7)
## Karten: coins = Münzen beim Annehmen (gesehen bei z gesetzten Ziegeln); need = Waren, die zum Kai gebracht werden müssen
## (m<Sorte> = Ziegel dieser Sorte, gold = Goldplättchen, clay = Gramm Ton). Gold, glasierte/goldene Ziegel bleiben fest [B];
## Lehmziegel und Ton werden je Besuch gemischt und wachsen mit dem Preis (siehe oben). Grundpreise [V], Texte eigen.
const TRADER_CARDS := {
	"goldhandschuhe": {"name": "Goldfäustlinge", "kind": "AUSRÜSTUNG · FÜRS TEAM", "icon": "gloves",
		"desc": "Selten! Prunkhandschuhe aus Pharaos eigener Schatzkammer, besetzt mit einem blauen Skarabäus. Mit ihnen setzt du 4 Ziegel pro Klick – glitzernd.",
		"coins": 2400, "z": 15043, "need": {"gold": 50, "m3": 75}},
	"ras_almanach": {"name": "Sonnenkalender", "kind": "WISSEN · FÜR ALLE", "icon": "book",
		"desc": "Für alle: Trockenkunde steigt um eine Stufe. Ein Bündel Schriftrollen voller Kniffe, wie Ziegel in der Sonne schneller trocken werden.",
		# 0.9.114: Mischkarte [V vKL 4:48:39: 300 + 370 Lehmziegel bei 8.015, Stufe 1 → 2]. Früher 3.200 nur Münzen bei 15.043 [V],
		# Stufe dort nicht abgelesen – vermutlich eine höhere Trockenkunde-Stufe; Preis je Stufe offen [A].
		"coins": 300, "z": 8015, "need": {"m1": 370}},
	"sonnenobelisk": {"name": "Glutnadel", "kind": "BAUPLAN · FÜRS TEAM", "icon": "obelisk",
		"desc": "Eine schlanke, vergoldete Steinnadel, die Sonnenglut sammelt: Formen bis 7 m entfernt trocknen 60 % schneller. Sobald ihr den Bauplan habt, baut ihr sie mit dem Hammer.",
		"coins": 1850, "z": 15043, "need": {"m4": 15, "clay": 75000}},
	# 0.9.17: weitere Karten aus der zweiten Videoauswertung (docs/REFERENZ_VIDEOS.md, „Händler am Nil-Kai“) [V Preise/Wirkung]
	"leinenhandschuhe": {"name": "Handbinden", "kind": "AUSRÜSTUNG · FÜRS TEAM", "icon": "linen",   # [V v2 0:55:24]
		"desc": "Fest gewickelte Leinenbinden für die Hände. Jeder Klick setzt 2 Ziegel: den angezielten und den nächsten freien Platz. Die Sonne heizt dir 40 % weniger ein.",
		"coins": 400, "z": 9737, "need": {"clay": 40000, "m1": 125}},
	"belebungsrolle": {"name": "Belebungsrolle", "kind": "WISSEN · FÜR ALLE", "icon": "book",   # [V vKL 5:05:29: 400 + 160 polierte bei 9.221 Ziegeln; vPT 1:43:09: 250 polierte]
		"desc": "Für alle: Die Belebungsformel steigt um eine Stufe. Eine versiegelte Rolle mit Zeichen, die Shabti flinker und kräftiger machen.",
		"coins": 400, "z": 9221, "need": {"m2": 160}},
	"lederhandschuhe": {"name": "Gerberhandschuhe", "kind": "AUSRÜSTUNG · FÜRS TEAM", "icon": "linen",   # [V vPT 2:27:29: 3 Ziegel/Klick, 1.150 + 320 polierte bei 18.732 Ziegeln]
		"desc": "Weich gegerbtes Ziegenleder mit festen Nähten. Jeder Klick setzt 3 Ziegel: den angezielten und die nächsten freien Plätze.",
		"coins": 1150, "z": 18732, "need": {"m2": 320}},
	"montu_gewichte": {"name": "Gewichte des Kriegers", "kind": "TRAINING · FÜR ALLE", "icon": "weights",   # [V v2 0:55:24]
		"desc": "Für alle: Die Kupfergewichte steigen um eine Stufe. Schwere Bronzescheiben aus einer Kaserne am Oberlauf.",
		"coins": 700, "z": 9737, "need": {"m1": 600}},
	"schilflaeufer": {"name": "Binsensohlen", "kind": "SCHUHWERK · FÜRS TEAM", "icon": "shoes",   # [V vS 0:58:47]
		"desc": "Leichte geflochtene Sohlen für die ganze Mannschaft: Alle laufen 5 % schneller.",
		"coins": 1500, "z": 6455, "need": {}},
	"segen_thoth": {"name": "Gunst des Schreibers", "kind": "SEGEN · 10 MIN.", "icon": "ibis",   # [V vI 0:47:24]
		"desc": "Zehn Minuten lang lernen alle Shabti doppelt so schnell – bei der Arbeit und beim Training.", "fx": "Shabti lernen ×2",
		"coins": 450, "z": 2528, "need": {}},
	"segen_strom": {"name": "Rückenwind", "kind": "SEGEN · 10 MIN.", "icon": "wave",   # [V vI 0:47:24]
		"desc": "Zehn Minuten lang laufen alle Förderbänder 25 % schneller.", "fx": "Förderbänder +25 %",
		"coins": 150, "z": 2528, "need": {"m1": 115}},
	"segen_ra": {"name": "Mittagsglut", "kind": "SEGEN · 10 MIN.", "icon": "sun",   # [V vS 0:58:47]
		"desc": "Zehn Minuten lang brennen die Fayenceöfen 25 % schneller, und die Goldschmelzen sind 30 % heißer.", "fx": "Fayenceofen +25 % · Goldschmelze +30 % Hitze",
		"coins": 180, "z": 6455, "need": {"m1": 20, "gold": 25}},
	"segen_nil": {"name": "Flutsegen", "kind": "SEGEN · 10 MIN.", "icon": "wave",   # [V vHK 3:23:42 300 + 55 kg Ton bei ca. 11.600 Ziegeln, Name eigen]
		"desc": "Zehn Minuten lang trocknen alle Formen 25 % schneller.", "fx": "Formen trocknen +25 %",
		"coins": 300, "z": 11600, "need": {"clay": 55000}},
	"zutat_gerste": {"name": "Gerste", "kind": "ZUTAT · TEEKÜCHE", "icon": "grain", "herd": "gerste",   # [V vS 0:58:47]
		"desc": "Ein Sack Gerste für die Teeküche. Bleibt für immer im Vorrat und geht nie aus. Mit Nilwasser: Gerstentrunk (Schöpfen +20 %).",
		"coins": 1450, "z": 6455, "need": {}},
	"zutat_ziegenmilch": {"name": "Ziegenmilch", "kind": "ZUTAT · TEEKÜCHE", "icon": "milk", "herd": "ziegenmilch",   # [V v5 2:58:12]
		"desc": "Ein Krug Ziegenmilch für die Teeküche. Bleibt für immer im Vorrat und wird nie sauer. Mit Tee: Milchtee (Hitze steigt 30 % langsamer).",
		"coins": 3600, "z": 22018, "need": {}},
	"zutat_sirup": {"name": "Sirup", "kind": "ZUTAT · TEEKÜCHE", "icon": "syrup", "herd": "sirup",   # [V v2 0:55:24]
		"desc": "Ein Topf goldener Sirup für die Teeküche. Bleibt für immer im Vorrat und geht nie aus.",
		"coins": 2700, "z": 9737, "need": {}},
	"zutat_honig": {"name": "Honig", "kind": "ZUTAT · TEEKÜCHE", "icon": "honey", "herd": "honig",   # [V vR 0:40:36] 1.550 bei 4.467 Ziegeln
		"desc": "Ein Tontopf dunkler Wabenhonig für die Teeküche. Bleibt für immer im Vorrat und geht nie aus. Mit Nilwasser: Honigwasser (Laufen +15 %).",
		"coins": 1550, "z": 4467, "need": {}},
	# 0.9.122: Zwiebeln und Rettich – Zutat im Teamvorrat [V v2 0:55:56, „nur beim Händler“], Karte nie gesehen:
	# Preis [A] 1.200 bei 4.467 Ziegeln (Größenordnung wie Honig), Wirkung des Rezepts [A] (DRINK_ONION_CLIMB).
	"zutat_zwiebeln": {"name": "Zwiebeln und Rettich", "kind": "ZUTAT · TEEKÜCHE", "icon": "onion", "herd": "zwiebeln",
		"desc": "Ein Korb scharfe Zwiebeln und Rettich für die Teeküche. Bleibt für immer im Vorrat und wird nie welk. Mit Nilwasser: Zwiebelwasser (Klettern +15 %).",
		"coins": 1200, "z": 4467, "need": {}},
	# 0.9.122: Münzvarianten [V vR 0:40:36, ein Besuch bei 4.467 Ziegeln]: dieselbe Karte nur gegen Münzen.
	# Mittagsglut 1.050 [V] (sonst 180 + Waren), Goldfäustlinge 4.600 [V] (sonst 2.400 + Waren). Ein Preis je Karte →
	# feste Werte bei z, danach wie alle Karten mit trader_price_scale [A]. "base" = Karte, deren Wirkung sie gibt;
	# je Besuch höchstens eine Fassung derselben Karte.
	"segen_ra_m": {"name": "Mittagsglut", "kind": "SEGEN · 10 MIN.", "icon": "sun", "base": "segen_ra",
		"desc": "Zehn Minuten lang brennen die Fayenceöfen 25 % schneller, und die Goldschmelzen sind 30 % heißer. Diesmal nur gegen Münzen.", "fx": "Fayenceofen +25 % · Goldschmelze +30 % Hitze",
		"coins": 1050, "z": 4467, "need": {}},
	"goldhandschuhe_m": {"name": "Goldfäustlinge", "kind": "AUSRÜSTUNG · FÜRS TEAM", "icon": "gloves", "base": "goldhandschuhe",
		"desc": "Selten! Prunkhandschuhe aus Pharaos eigener Schatzkammer, besetzt mit einem blauen Skarabäus. Mit ihnen setzt du 4 Ziegel pro Klick. Diesmal nur gegen Münzen.",
		"coins": 4600, "z": 4467, "need": {}},
	# 0.9.67: Shabti-Tausch [V vR 0:40:36 Preis 1.300 + 1 Shabti, „selten“; B vR 0:40:36–41:07 Wirkung] – Name und Text eigen.
	# Der Shabti wird von Hand zum Kai gebracht (LMB): der nächste in den Armen wird dort zum Gold-Shabti (WorldState.trader_swap_shabti).
	"shabti_tausch": {"name": "Goldwandlung", "kind": "SHABTI · TAUSCH", "icon": "shabti_gold",
		"desc": "Selten! Bring einen deiner Shabti in den Armen zum Kai: Der Händler hüllt ihn in Blattgold – danach arbeitet er überall 20 % besser.",
		"coins": 1400, "z": 4467, "var": 0.4, "need": {"shabti": 1}},   # [V vPT 4.100/4.600/3.100/2.200 bei 12–19k Ziegeln: streut stark → ±40 %, Mittel 1.400 A]
	# 0.9.67: Gunst des Händlers [V vR 0:42:28 / 0:45:20 „kostenlose Markt-Neuwürfe“ mit Restzeit, Gong „frei“]; Karte selbst nie gesehen →
	# Preis [A]: wie die Mittagsglut im selben Besuch (1.050 bei 4.467 Ziegeln) rund 1.000.
	"segen_haendler": {"name": "Feilscherglück", "kind": "SEGEN · 10 MIN.", "icon": "gong",
		"desc": "Zehn Minuten lang kostet der Gong am Shabti-Markt nichts – neue Gesichter, so oft ihr wollt.", "fx": "Gong am Shabti-Markt gratis",
		"coins": 1000, "z": 4467, "need": {}},
	# 0.9.18: Proviant [V vI 0:47:31–0:48:09 Tooltip, Preis 250; v5 2:58:12 1.250] – Name und Text eigen
	"proviant_brause": {"name": "Kiste Perlbrause", "kind": "PROVIANT · AM KAI", "icon": "crate", "provision": true,
		"desc": "Sechs Flaschen prickelnde Dattelbrause, abgestellt am Kai. Wer eine trinkt, läuft mit Ziegeln 25 % schneller und schöpft 25 % mehr Lehm – und muss danach kräftig rülpsen.",
		"coins": 250, "z": 2528, "need": {}},
}
## Karte, deren Wirkung eine Händlerkarte gibt (Münzvariante → Grundkarte, sonst die Karte selbst) – 0.9.122
static func trader_base(id: String) -> String:
	return str(TRADER_CARDS[id].get("base", id)) if TRADER_CARDS.has(id) else id

## Perlbrause aus der Proviant-Kiste (liegt als Objekt "tablett" mit drink = "brause" am Kai)
const PROVISION_BOTTLES := 6          # [V] „6 Flaschen“
const BRAUSE := {"name": "Perlbrause", "time": 195.0, "fx": "Mit Ziegeln laufen +25 % · Schöpfen +25 %"}   # Dauer [B vI 0:47:57: erste Anzeige 3:14 direkt nach dem Trinken → 3:15], Wirkung [V]
const BRAUSE_CARRY_WALK := 1.25       # [V] „+25 % Tempo mit Ziegeln“
const BRAUSE_SCOOP := 1.25            # [V] „Schöpfen +25 %“ – bei uns 25 % mehr Lehm je Schöpfer [A]
## 0.9.21: Kiste oder Tablett in den Händen – Freund anschauen und bedienen, R selbst trinken [V vI 0:47:40]
const SERVE_REACH := 3.0              # [A] so nah muss der Freund stehen (Abstand der Füße, m)
const SERVE_CONE := 0.94              # [A] Blickkegel: cos ≈ 20° zwischen Blick und Brust des Freundes
const PROVISION_OFFSET := Vector3(-1.5, 0.0, 3.2)   # Kiste steht an Land neben dem Kai-Deck (Kai-Ortsraum, Steg zeigt nach −z)
const TRADER_OFFERS := 3              # [V] drei Karten je Besuch
const BOON_TIME := 600.0              # [V] Segen wirken 10 Minuten
const BOON_THOTH_XP := 2              # [V] „Shabti lernen doppelt so schnell“
const BOON_BELT_MULT := 1.25          # [V] Bänder +25 %
const BOON_KILN_MULT := 1.25          # [V] Glasuröfen +25 %
const BOON_TIEGEL_HEAT := 1.3         # [V] „30 % heißer“ – bei uns wirkt die Hitze der Goldschmelze ×1,3 beim Schmelzen [A]
const SWAP_TRAIT := "goldglanz"      # Eigenschaft des getauschten Gold-Shabti (Cfg.SHABTI_TRAITS)
const SWAP_GOLD_WORK := 1.2          # [B vR 0:40:36–41:07] „arbeitet überall 20 % besser“ – bei uns an jedem Arbeitsplatz, beim Bauen und Schöpfen [A]
const SHOES_WALK_MULT := 1.05        # [V] Schuhwerk „5 % schneller laufen“
const LINEN_PER_CLICK := 2            # [V] Leinenhandschuhe
const LINEN_HEAT_MULT := 0.6          # [V vKL 5:06:29] Handbinden: Sonnenhitze −40 %
const LEATHER_PER_CLICK := 3         # [V vPT 2:27:29] Lederhandschuhe (0.9.110)
const GLOVES_PER_CLICK := 4          # [V] Vergoldete Handschuhe
## Konsole (0.9.9, Wunsch von Nick – im Original nicht vorhanden, eigene Hilfe gegen Fehler): Grenzen der Befehle
const CONSOLE_MAX_COINS := 1000000    # höchstens so viele Münzen auf einmal (eigener Wert)
const CONSOLE_FREE_POS := Vector3(0, 1.0, -78.0)   # „befreien“: im Lager, wo neue Spieler starten (WorldState.CAMP_Z + 6)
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
const TRIBOK_CAP := 60                # [V v5 0:51:27 „60 / 60 Ziegel“ auf Stufe 1]
const TRIBOK_INTERVAL := 5.0          # [A] s zwischen zwei Salven
const TRIBOK_SALVO := 12              # [V v5 0:51:27 „Salve abfeuern (bis zu 12)“]
const TRIBOK_RANGE := 63.0            # [V v5 0:51:27 „Salvenreichweite 63 m“]
## Tribok-Upgrades [V vS 0:48:04 „LEVEL 1/9“: je Wert 3 Stufen; Stufe 1→2 belegt, 2→3 A]
const TRIBOK_CAP_MULT := [1.0, 1.5, 2.5]          # [V ×1 → ×1,5; vI 1:32:21 ×1,5 → ×2,5]
const TRIBOK_CAP_COST := [1000, 3500]             # [V 1.000; vI 1:32:21 3.500]
const TRIBOK_SALVO_MULT := [1.0, 1.5, 2.0]        # [V ×1 → ×1,5; vI 1:32:21 Spitze ×2]
const TRIBOK_SALVO_COST := [600, 2000]            # [V 600 v5 1:45:40, V 2.000 vT 0:58:22]
const TRIBOK_SEATS := [2, 3, 4]                   # [V „2 Schützen → 3“, „bis 4 mit Verbesserung“]
const TRIBOK_SEAT_COST := [2000, 5000]            # [V 2.000, A]
const TRIBOK_RANGE_MULT := [1.0, 1.3, 1.65]       # [V ×1 → ×1,3; vI 1:32:21 Spitze ×1,65]
const TRIBOK_RANGE_COST := [3000, 9000]           # [V 3.000, V 9.000 vT 0:58:22 / vI 1:19:31]
const TAUBEN_CAP := 24                # [B vI 1:45:13 „72 / 72“ bei Fassung ×3]
const TAUBEN_INTERVAL := 2.0          # [A] s pro Taube
const TAUBEN_RANGE := 54.0            # [B vI 1:45:13 „54 m“, Ziffern halb verdeckt]
## Brieftaubenturm-Upgrades [V vI 1:44:03 „LEVEL 3/5“: Schwarm ×1,5 → ×2,2 für 6.000, Fassung ×2 → ×3 für 5.000; erste Stufe A]
const TAUBEN_FLOCK := [1.0, 1.5, 2.2]
const TAUBEN_FLOCK_COST := [2000, 6000]       # [V 2.000 v5 2:25:09; V 6.000]
const TAUBEN_CAP_MULT := [1.0, 2.0, 3.0]
const TAUBEN_CAP_COST := [1500, 5000]         # [V 1.500 v5 2:25:09; V 5.000, auch vRU 4:07:40]
const TAUBEN_RANGE_MULT := [1.0, 1.25, 1.5]   # [V ×1 → ×1,25 vRU 4:07:40 „Stufe 4/7“; A ×1,5]
const TAUBEN_RANGE_COST := [2500, 7500]       # [V 2.500 vRU 4:07:40; A 7.500]
const RAMP_LEN := 3                   # [V] Steinrampe: „drei Blöcke lang“ (Felder à 2,5 m), steigt eine Stufe
## Baugerüste [V vS 1:04, 1:16–1:23; v5 3:02–3:07]: Holzdeck auf Höhe einer Stufenoberkante, ragt über die Kante
## hinaus, Pfosten bis auf die tieferen Stufen. Größe in Feldern [B] grob aus den Bildern: x = entlang der Kante,
## y = nach außen. Das breite Gerüst ist „doppelt breit“ [V Kartentext].
const DECK_SIZE := {"geruest": Vector2i(2, 2), "geruest_breit": Vector2i(4, 2)}
## Schrägaufzug [V Karte vS 1:04:49 / v5 0:25:00: 200 Münzen, frei ab 800, „Käfig, der dich und ein Gebäude eine
## Pyramidenseite hinaufzieht“]. Bau und Fahrt sind in keinem Video zu sehen → Ablauf und Werte [A].
const LIFT_SPEED := 5.0               # [A] m/s entlang der Stufenschräge (ganze Pyramide ≈ 18 s)
const LIFT_MIN_TIME := 2.0            # [A] s kürzeste Fahrt
## Gebäude tragen [V Tooltip „E GEDRÜCKT HALTEN Aufheben/Verschieben“]: Haltezeit und Tragen [A]
const MOVE_HOLD := 0.5                # [B] s E halten (Ring v5 0:21:29,7 → getragen 0:21:29,95: unter 1 s)
const MOVE_REACH := 8.0               # [A] m Abstand zum Aufheben
const CARRY_MODEL := 0.3              # [A] m größte Kante des verkleinerten Modells in den Händen [V: Modell klein in der Hand]
const DECK_PRICE_MULT := 1.08         # [V] Folgepreis ×1,08: 40→43; 14 Erstattungen in v5/vS passen genau zu round(70·1,08ⁿ)/2
const THROW_FLIGHT := 0.8             # s Flugzeit (nur Anzeige)
const PALM_FLIGHT := 2.4
## Sänfte [V Karte vI 0:12:29: „Vier Shabti tragen dich; ein Peitschenknall treibt sie an“, 250, frei ab 400].
## Bau und Benutzung zeigt kein Video → Ablauf, Tempo und Aussehen [A]. Name eigen.
const LITTER_BEARERS := 4             # [V] vier Träger
## Plätze der Träger an den Tragstangen (lokal, vorn ist −z) [A]
const LITTER_POLE_Y := 0.62   # Höhe der Tragstangen: Schulter der Shabti (0.9.84, vorher 0,85 für größere Figuren) [A]
const LITTER_POLES := [Vector3(-0.55, 0, -1.6), Vector3(0.55, 0, -1.6), Vector3(-0.55, 0, 1.6), Vector3(0.55, 0, 1.6)]
const LITTER_READY_DIST := 1.5        # [A] so nah müssen die Träger an ihren Plätzen stehen, bevor es losgeht
## Sitzhaltung (nur Anzeige, eigenes Modell): Kissen-Oberkante 1,02, Baldachin-Unterkante 3,17;
## die Figur (Unterseite 0,035, Kopfmitte 1,5, Kopftuch bis +0,37) wird so weit angehoben.
const LITTER_CUSHION_TOP := 1.02
const LITTER_CANOPY_Y := 3.2          # Mitte der Baldachinplatte (0,06 dick)
const LITTER_SEAT_LIFT := 0.98
const LITTER_EYE := 2.5               # Augenhöhe in der Sänfte (Ego-Kamera und Zielen)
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
## Teeküche [V v2 0:55:46–0:56:50]: Zutaten wählen, gießen, brauen, Tablett mit Gläsern. Namen eigen.
const HERD_POUR_RATE := 0.4           # [A] Füllung je Sekunde, solange eine Maustaste gießt (Strich = 1,0)
const HERD_FILL_MAX := 1.3            # [A] mehr passt nicht ins Glas
## Anteil der Füllung an der Güte, der Rest ist die Farbe [A]. So ergibt „Farbe 0 % · Füllung 96 %“ wie im Video 39 % [V v2 0:56:11].
const HERD_W_FILL := 0.41
const HERD_COLOUR_TOL := 0.25         # [A] Mischverhältnis so weit daneben → Farbe 0 %
const HERD_BREW_TIME := 6.0           # [A] s bei voller Glut; mit Pusten 8–10 s wie im Video [B v2 0:56:13–0:56:22]
const HERD_HEAT_START := 0.18         # [V] „Hitze 18 %“ direkt nach dem Gießen
const HERD_HEAT_LOSS := 0.05          # [A] je Sekunde
const HERD_BLOW_HEAT := 0.12          # [A] je Pusten (Rechtsklick)
const HERD_HEAT_LOW := 0.3            # [A] darunter steht „braucht Hitze“ im Tooltip
const HERD_GLASSES := 4               # [V] Tablett mit 4 Gläsern
const BELLY_MAX := 2                  # [V] nach zwei Gläsern ist der Bauch voll
const HERD_SIDE_BELOW := 0.45         # [A] unter dieser Güte gibt es die Nebenwirkung (im Video bei 39 %)
## Gütestufen [V: Güte mit Prozentwert und Namen; Namen eigen, Grenzen A]
const HERD_GRADES := [[0.45, "Dünn"], [0.7, "Trinkbar"], [0.9, "Lecker"], [9.0, "Köstlich"]]
## Teamvorrat [V v2 0:55:56]: Wasser frei, drei Zutaten vorrätig, vier nur beim Händler (dort noch nicht im Angebot)
const HERD_INGREDIENTS := {
	"wasser": {"name": "Nilwasser", "col": Color(0.62, 0.80, 0.92)},
	"datteln": {"name": "Datteln", "col": Color(0.50, 0.28, 0.12)},
	"tee": {"name": "Teeblätter", "col": Color(0.55, 0.22, 0.08)},
	"sirup": {"name": "Sirup", "col": Color(0.96, 0.80, 0.18), "trader": true},   # [V] Händlerware (v2 0:55:24), seit 0.9.17
	"gerste": {"name": "Gerste", "col": Color(0.85, 0.74, 0.48), "trader": true},
	"ziegenmilch": {"name": "Ziegenmilch", "col": Color(0.96, 0.95, 0.90), "trader": true},
	"zwiebeln": {"name": "Zwiebeln und Rettich", "col": Color(0.80, 0.70, 0.85), "trader": true},
	"honig": {"name": "Honig", "col": Color(0.88, 0.58, 0.12), "trader": true},
}
## Rezepte: a + b im Verhältnis mix (Anteil von a) [A]. Wirkungen [V], Namen eigen, Zuordnung zu den Zutaten [A].
## Das Teerezept kennt man von Anfang an [V „ein bekanntes Rezept“].
const HERD_RECIPES := {
	"schattentee": {"name": "Schattentee", "a": "wasser", "b": "tee", "mix": 0.7, "time": 180.0, "known": true,
		"fx": "Kein Umkippen in der Hitze · Setzweite +15 %"},
	"dattelkuehle": {"name": "Dattelkühle", "a": "wasser", "b": "datteln", "mix": 0.6, "time": 180.0,
		"fx": "Sofort 30 % kühler · Hitze steigt nur halb so schnell"},
	"sirupsprung": {"name": "Sirupsprung", "a": "tee", "b": "sirup", "mix": 0.5, "time": 120.0,
		"fx": "Springen +35 % · Laufen +10 %"},
	# 0.9.66: Wirkung von Honig steht in keinem Video [A] – Rezept und Wert eigene Annahme
	"honigwasser": {"name": "Honigwasser", "a": "wasser", "b": "honig", "mix": 0.7, "time": 180.0,
		"fx": "Laufen +15 %"},
	# Gerste und Ziegenmilch: Wirkung ebenfalls in keinem Video [A]; mit Honig genau die 6 Rezeptplätze [V]
	"gerstentrunk": {"name": "Gerstentrunk", "a": "wasser", "b": "gerste", "mix": 0.6, "time": 180.0,
		"fx": "Schöpfen +20 %"},
	"milchtee": {"name": "Milchtee", "a": "tee", "b": "ziegenmilch", "mix": 0.5, "time": 180.0,
		"fx": "Hitze steigt 30 % langsamer"},
	# 0.9.122: Zwiebeln/Rettich – Wirkung in keinem Video [A]; Mischung und Dauer wie Honigwasser [A]
	"zwiebelwasser": {"name": "Zwiebelwasser", "a": "wasser", "b": "zwiebeln", "mix": 0.7, "time": 180.0,
		"fx": "Klettern +15 %"},
}
const DRINK_HONEY_WALK := 1.15        # [A] Honigwasser: Laufen +15 %
const DRINK_BARLEY_SCOOP := 1.2       # [A] Gerstentrunk: Lehm je Schöpfer +20 %
const DRINK_MILK_HEAT := 0.7          # [A] Milchtee: Hitze ×0,7
const DRINK_ONION_CLIMB := 1.15       # [A] Zwiebelwasser: Klettern (Hochziehen an Stufen) +15 %
## [V] Im Video sechs Einträge im Rezeptbuch; seit 0.9.122 sieben, weil Zwiebeln/Rettich ein eigenes Rezept bekommen [A]
const HERD_RECIPE_SLOTS := 7
## Alles andere ergibt eine Brühe mit unklarer Wirkung [V]: eine der drei Wirkungen oder keine, kürzer [A]
const HERD_MYSTERY := {"name": "Rätselbrühe", "time": 60.0, "fx": "Wirkt … vielleicht"}
const DRINK_SIDE := {"name": "Wackelbeine", "time": 45.0, "fx": "Laufen −20 %"}   # [V rot, 0:37 Rest; Name eigen, Wirkung A]
const DRINK_COOL_NOW := -30.0         # [A] „kühlt sofort“ [V]
const DRINK_HEAT_MULT := 0.5          # [V] Hitze ×0,5
const DRINK_JUMP_MULT := 1.35         # [V] Sprung +35 %
const DRINK_WALK_MULT := 1.10         # [V] Laufen +10 %
const DRINK_REACH_MULT := 1.15        # [V „Setzen +15 %“ – was genau gemeint ist, zeigt das Video nicht; bei uns die Setzweite A]
const DRINK_SIDE_WALK := 0.8          # [A]
const HEAT_RESTED_MULT := 0.8        # [V] "Ausgeruht · Hitzeaufnahme -20 %"
const RESTED_TIME := 120.0           # [A]

# --- Baupläne (Hammer) ------------------------------------------------------
## [V] Kategorien in Original-Reihenfolge
const CATEGORIES := [
	["recent", "Kürzlich"], ["ton", "Ton und Formen"], ["transport", "Transportieren"],
	["foerder", "Förderbänder"], ["antrieb", "Antrieb"], ["veredeln", "Veredeln"], ["gold", "Gold"],
	["pyramide", "Pyramide"], ["monumente", "Monumente"], ["ausruhen", "Ausruhen & Trainieren"], ["spass", "Spaß und Chaos"]]

const PLANS := {
	"rack":   {"name": "Formgestell ×4", "cat": "ton", "cost": 60, "step": 0, "mult": 1.08, "unlock": 0,   # [V v3 0:05:52 60 bei 0, 95 bei 6]
		"short": "Ein Gestell mit vier Ziegelformen.", "desc": "Jede Form fasst 600 g Lehm. Mit Rechtsklick pustest du drauf und beschleunigst das Trocknen."},
	"fan":    {"name": "Wedelständer", "cat": "ton", "cost": 40, "step": 0, "mult": 1.1, "unlock": 50,
		"short": "Verdoppelt das Trocknungstempo der Formen davor.", "desc": "Papyrusflügel auf einem Ständer wedeln Luft nach vorn: Formen davor trocknen doppelt so schnell."},
	"hopper": {"name": "Lehmtrichter", "cat": "ton", "cost": 150, "step": 0, "mult": 1.25, "unlock": 400,   # [V 188 bei 1, frei ab 400 (v3 0:05:52/0:17:14)]; Grundpreis 150 [A] aus ×1,25
		"short": "Fasst 20 kg Ton und füllt damit leere Formen in der Nähe.", "desc": "Nimmt bis zu 20 kg Ton auf und verteilt ihn von selbst auf leere Formen im Umkreis von 3,5 m. Befüllen mit der Lehmschale oder über ein Band mit Tonklumpen."},
	"lehmhaufen": {"name": "Lehmhaufen", "cat": "transport","cost": 100, "step": 0, "mult": 1.2, "unlock": 400,   # [V v3 0:17:14 / 0:38:08: 100 → 120]
		"short": "Ein Tonvorrat für 40 kg; Bänder bringen Ton hin und weg.",
		"desc": "Ein Tonlager [V]. Mit der Lehmschale Ton hineinkippen oder herausnehmen. Bänder, die hineinführen, liefern Tonklumpen (je 1 kg); Bänder, die von ihm wegführen, tragen ihn als Klumpen ab – zum Beispiel zu einem Lehmtrichter."},
	"polierstein": {"name": "Polierstein", "cat": "veredeln", "cost": 80, "step": 0, "mult": 1.2, "unlock": 300,
		"short": "Reib Lehmziegel von Hand blank: doppelter Wert.", "desc": "Leg Lehmziegel auf den Stein (bis zu 20) und reib sie blank: E halten und die Maus hin und her bewegen. Mit leeren Händen nimmst du die polierten Ziegel. Ein Shabti poliert langsam von allein. Polierte Ziegel zahlen auf der Pyramide doppelt."},
	"polierrad": {"name": "Schleifrad", "cat": "veredeln", "cost": 900, "step": 0, "mult": 1.35, "unlock": 1500, "grid": true, "power": true,   # [V vG 1:08:00 900 bei 0, vG 1:30:48 1.215 bei 1, v5 1:42 1.640 (bei 2)] → ×1,35 [B]
		"short": "Poliert automatisch, solange Shabti die Speichen drehen.",
		"desc": "Setz Shabti an die Speichen: Je mehr Mannschaft, desto schneller (jeder weitere bringt etwas weniger). Eine Welle am Eingangskasten treibt es zusätzlich an. Bänder füllen den Eingang mit Lehmziegeln und leeren den Ausgang. F öffnet die Upgrades."},
	"schreiberbank": {"name": "Ritzbank", "cat": "veredeln", "cost": 900, "step": 0, "mult": 1.35, "unlock": 1500,   # [V vI 0:49:06 1.215 bei 1] → ×1,35 [B]; frei ab 1.500 [V v3 0:16:36]
		"short": "Verzier Ziegel von Hand (oder lass einen Shabti ran): bis zu dreifacher Wert.",
		"desc": "Leg einen beliebigen Ziegel auf (Linksklick) und drück E: Fahr die blasse Vorlage mit gedrückter Maustaste nach. Je sauberer, desto mehr zahlt der Ziegel auf der Pyramide – von halbem bis dreifachem Wert. Ein Shabti an der Bank schnitzt von selbst."},
	"glasurofen": {"name": "Fayenceofen", "cat": "veredeln", "cost": 2000, "step": 0, "mult": 1.4, "unlock": 2601, "grid": true, "power": true,   # [V v5 0:54:38 2.000 bei 0, v5 1:42 2.800 (bei 1)] → ×1,4 [B]; Welle optional seit 0.9.30
		"short": "Macht aus polierten Ziegeln türkis glasierte: fünffacher Wert.",
		"desc": "Leg polierte Ziegel hinein (Linksklick) oder lass sie per Band einfahren. Der Ofen brennt sie nacheinander zu glasierten Ziegeln, die fünffach zahlen. Er brennt auch ohne Antrieb; eine Welle macht ihn schneller, bei 32 U/min doppelt so schnell (4 Belastung je U/min)."},
	"druckpresse": {"name": "Musterpresse", "cat": "veredeln", "cost": 4000, "step": 0, "mult": 1.35, "unlock": 6000, "grid": true, "power": true,   # Folgepreis +35 % [A Webquelle: Steam-Leitfaden 0.44, 0.9.99; vorher +500 A]
		"short": "Prägt Ziegeln per Wellenkraft im Takt ein Muster ein.",
		"desc": "Drückt jedem Lehmziegel eine Hieroglyphenreihe ein – bei 16 U/min einen alle 10 s. Läuft nur mit Welle und gibt geschnitzte Ziegel (×3) aus."},
	# --- Gold [V v5 1:47:20 / 1:52:50]: Preise [V], Texte eigen; 2. Exemplar 312 / 2.100 / 180 [V] ---
	"siebschale": {"name": "Waschpfanne", "cat": "gold", "cost": 250, "step": 0, "mult": 1.25, "unlock": 5002, "grid": true,
		"short": "Schwenk Ton im Wasser, bis Gold aufblitzt.",
		"desc": "Ton hineinkippen und die Schale mit A / D passend zur Strömung hin- und herschwenken – dabei kommen Goldsplitter zum Vorschein. Bänder können Ton bringen und Splitter abholen; ein Shabti kann das auch, nur gemächlicher."},
	"goldtiegel": {"name": "Goldschmelze", "cat": "gold", "cost": 1500, "step": 0, "mult": 1.4, "unlock": 5002, "grid": true,
		"short": "Überzieht Ziegel mit geschmolzenem Gold: ×30 auf der Pyramide.",
		"desc": "Goldsplitter in die Schale, Ziegel in den Korb. Ist die Glut heiß genug (Rechtsklick facht an, Shabti schaffen bis 75 %), schmilzt das Gold und überzieht die Ziegel einen nach dem anderen. Ab 85 % Weißglut brauchst du 25 % weniger Gold. F öffnet die Upgrades."},
	"goldtruhe": {"name": "Schatzkiste", "cat": "gold", "cost": 150, "step": 0, "mult": 1.2, "unlock": 5002, "grid": true,
		"short": "Ein sicherer Aufbewahrungsort für Goldplättchen.",
		"desc": "Linksklick mit Gold in den Händen legt alles hinein, mit leeren Händen nimmst du dir bis zu 100 Goldplättchen heraus. Bänder von einer Waschpfanne füllen sie mit Splittern."},
	"wiegesieb": {"name": "Schüttelsieb", "cat": "gold", "cost": 2500, "step": 0, "mult": 1.4, "unlock": 9236,   # [V v5 1:55:53 / 2:22:58: 2.500 → 3.500]
		"grid": true, "power": true,
		"short": "Wäscht Gold aus dem Ton, angetrieben über eine Welle.",
		"desc": "Hängt an einer Welle und schwenkt den Ton selbst: 100 g/s bei 16 U/min, Höchsttempo bei 32 U/min. Ton oben hinein, Goldplättchen aus der Schale holen."},
	"karren": {"name": "Ziegelwagen", "cat": "transport", "cost": 60, "step": 0, "mult": 1.3, "unlock": 0,   # [V vT 0:27:46 60 „schiebt 30 Ziegel“, v5 101 bei Besitz 2 → x1,3]
		"short": "Ein Schiebewagen für 30 Ziegel – mit F mehr.", "desc": "E schiebt den Wagen. Lade Ziegel hinein (Linksklick) und setz sie direkt aus dem Wagen auf die Pyramide. Eingesammelte Ziegel landen beim Schieben im Wagen."},
	"arbeitsposten": {"name": "Arbeitsposten", "cat": "transport", "cost": 250, "step": 0, "mult": 1.2, "unlock": 400,   # [V v5 0:23:36 250, v3 0:16:08 300 bei 1]
		"short": "Ein Einsatzort für Shabti: schleppen, Lehm füllen oder bauen – auch auf der Pyramide.",
		"desc": "Setz Shabti an den Posten (2 Plätze, mit Upgrades bis zu 6). E wechselt die Aufgabe: Schleppen (fertige Ziegel aus Formen in Kisten und Lager), Schlammen (Lehm in leere Formen) oder Bauen (Ziegel aus Kisten und Lagern auf die Pyramide). Lässt sich auch auf die Pyramide stellen."},
	"crate":  {"name": "Ziegelkiste", "cat": "transport", "cost": 40, "step": 0, "mult": 1.1, "unlock": 0, "grid": true,
		"short": "Platz für 40 Ziegel; Formen direkt daneben leeren sich hinein.", "desc": "Linksklick legt Ziegel ab, E nimmt sie wieder. Fertige Formen direkt daneben werfen ihre Ziegel selbst hinein. Förderbänder füllen und leeren sie."},
	"lager": {"name": "Ziegelspeicher", "cat": "transport", "cost": 300, "step": 0, "mult": 1.4, "unlock": 1000, "grid": true,   # [V v3 0:16:08 und vG 0:43:00 300 bei 0, v5 420 bei 1] → ×1,4 [B]
		"short": "Großlager für 400 Ziegel, an Förderbänder anschließbar.",
		"desc": "Bänder, die hineinzeigen, füllen es; Bänder, die von ihm wegführen, leeren es. Linksklick legt Ziegel ab, E nimmt sie. Darf auf der Pyramide stehen – blockiert dort aber die Ziegel darunter."},
	"rollsteig": {"name": "Schiebeweg", "cat": "transport", "cost": 20, "step": 0, "unlock": 200, "line": true,
		"short": "Ein rollender Weg, der dich in Pfeilrichtung trägt.", "desc": "Zieh eine Linie (linke Maustaste gedrückt halten und ziehen). Wer draufsteht, gleitet in Pfeilrichtung. R dreht den Pfeil, Strg kehrt ihn um."},
	# --- Antrieb [V v5 1:06:20 / 1:31:50]; Freischaltungen [V vS 0:31:45] -------
	"welle": {"name": "Welle", "cat": "antrieb", "cost": 4, "step": 0, "unlock": 2500, "line": true, "shaft": true,
		"short": "Verbindet Kurbel oder Rad mit dem Antriebskasten einer Maschine.",
		"desc": "Linke Maustaste halten und ziehen zum Verlegen · R dreht · Q gedrückt halten entfernt. Über Wellen gelangt die Drehkraft zu den Maschinen."},
	"getriebe": {"name": "Getriebe", "cat": "antrieb", "cost": 30, "step": 0, "unlock": 2500, "shaft": true,
		"short": "Knick oder Abzweig für Wellenleitungen.",
		"desc": "Führt eine Wellenleitung um die Ecke oder teilt sie auf (alle vier Seiten). Über Wellen gelangt die Drehkraft zu den Maschinen."},
	"handkurbel": {"name": "Handkurbel", "cat": "antrieb", "cost": 120, "step": 0, "mult": 1.05, "unlock": 2500, "grid": true, "power": true,   # [V v5 1:05:00 120 bei 0, 1:16:30 126 bei 1] → ×1,05 [B]
		"short": "Muskelkraft für die Welle: 8 U/min, 64 Belastung.",
		"desc": "Linke Maustaste gedrückt halten zum Kurbeln (oder ein Shabti kurbelt). Erzeugt 8 U/min und 64 Belastung, solange jemand kurbelt."},
	"tretrad": {"name": "Tretrad", "cat": "antrieb", "cost": 700, "step": 0, "mult": 1.1, "unlock": 2800, "grid": true, "power": true,   # [V 770 bei 1, v5 2:26:06] → ×1,1 [B]
		"short": "Ein Laufrad für Spieler oder Shabti: 6–28 U/min, bis 560 Belastung.",
		"desc": "Linke Maustaste gedrückt halten zum Laufen – oder setz einen Shabti hinein. Je mehr Tempo der Läufer hat, desto schneller dreht es (6–28 U/min, 20 Belastung je U/min)."},
	"wellenaufsatz": {"name": "Wellenaufsatz", "cat": "antrieb", "cost": 40, "step": 0, "unlock": 3000, "shaft": true,
		"short": "Führt eine Welle eine Pyramidenstufe hinauf.",
		"desc": "Vor eine Pyramidenstufe setzen, mit R zur Stufe drehen: Die Welle läuft eine Stufe hinauf."},
	"tempo": {"name": "Übersetzungsrad", "cat": "antrieb", "cost": 80, "step": 0, "unlock": 3200, "shaft": true,
		"short": "Tauscht Kraft gegen Drehzahl; [F] stellt die Übersetzung ein (bis ×8 mit Upgrades).",
		"desc": "Die Kraft kommt von der Seite, an der die Welle ankommt. F öffnet die Einstellung: Übersetzung von ÷2 bis ×3, mit Upgrades bis ×8."},
	"wasserrad": {"name": "Strömungsrad", "cat": "antrieb", "cost": 1600, "step": 0, "mult": 1.1, "unlock": 3500, "grid": true, "power": true,   # [V 2.130 bei 3, v5 2:26:06] = 1.600 · 1,1³ [B]
		"short": "Nutzt die Strömung am Ufer: 8 U/min, 256 Belastung.",
		"desc": "Läuft ohne Pause, solange der Nil fließt: Am Ufer gebaut liefert es 8 U/min und 256 Belastung. Mit zwei Shabti als Pfleger bis zu 40 % mehr."},
	# Maschinen, die Antrieb brauchen
	"schlammrad": {"name": "Schlammschöpfrad", "cat": "ton", "cost": 500, "step": 0, "mult": 1.25, "unlock": 1500, "grid": true, "power": true,   # [V v3 0:38:08 500, v5 2:45:58 977 bei 3; frei ab 1.500 vG 0:46:20]
		"short": "Holt Lehm aus dem Fluss und verteilt ihn in nahe Formen.",
		"desc": "Am Flussufer bauen: schöpft von selbst 15 kg Lehm pro Minute und schleudert ihn in Formen im Umkreis von 3,5 m. Zwei Shabti als Läufer (oder du selbst mit E) holen bis zu viermal so viel, eine Welle macht es zusätzlich schneller (6 Belastung je U/min). F: Schöpfleistung, Trog, Wurfweite und Wurftakt verbessern."},
	"tonschoepfer": {"name": "Lehmbagger", "cat": "ton", "cost": 3000, "step": 0, "mult": 1.5, "unlock": 6000, "grid": true, "power": true,   # Folgepreis +50 % [A Webquelle: Steam-Leitfaden 0.44, 0.9.99; vorher +400 A]
		"short": "Großes Schöpfrad am Ufer: gräbt viel Ton und versorgt eine ganze Formenstraße.",
		"desc": "Am Flussufer bauen, per Welle antreiben und einen Shabti hineinsetzen (oder selbst mit E antreiben). Gräbt bei 16 U/min 1,2 kg Ton pro Sekunde in seinen Kasten (40 kg) und wirft ihn in Formen und Lehmtrichter im Umkreis von 3,5 m. F: Grabkraft, Kasten, Wurfweite und Wurftakt verbessern. Braucht 10 Belastung je U/min."},
	"blasebalg": {"name": "Topfblasebalg", "cat": "ton", "cost": 900, "step": 0, "mult": 1.25, "unlock": 3600, "grid": true, "power": true,   # frei ab 3.600 [V vG 0:46:20]; Folgepreis +25 % [A Webquelle: Steam-Leitfaden 0.44, 0.9.99; vorher +150 A]
		"short": "Bläst per Wellenkraft Luft auf die Formen davor.",
		"desc": "Per Welle antreiben. Formen in seinem Kegel (5 m) trocknen schneller – bei 8 U/min doppelt so schnell. 4 Belastung je U/min."},
	"brennofen": {"name": "Brennofen", "cat": "ton", "cost": 1200, "step": 200, "unlock": 800, "grid": true,   # frei ab 800 [V vG 0:46:20]
		"short": "Strahlt Hitze ab: Formen bis 3,4 m trocknen viermal so schnell.",
		"desc": "Ein kleiner Lehmofen voller Glut. Formen in 3,4 m trocknen viermal so schnell; mit Ventilatoren zusammen etwas weniger als die Summe."},
	"zahnradhand": {"name": "Greifarm", "cat": "transport", "cost": 1800, "step": 200, "unlock": 3200, "grid": true, "power": true,   # frei ab 3.200 [V vG 0:57:00]; die alte Angabe 3.800 „v3 0:34:36“ hat kein Bild (dort ist die Ton-Seite)
		"short": "Greift per Wellenkraft fertige Ziegel aus den Formen vor sich.",
		"desc": "Per Welle antreiben. Pflückt fertige Ziegel aus dem Formgestell vor ihm und legt sie hinter sich ab: auf ein Band, in eine Kiste oder ein Lager. 8 Belastung je U/min."},
	"schilfband": {"name": "Binsenband", "cat": "foerder", "cost": 3, "step": 0, "unlock": 400, "line": true,
		"short": "Ein geflochtenes Band aus Binsen, das Ziegel und Ton weiterträgt.", "desc": "Linke Maustaste gedrückt ziehen: verlegen · R: Richtung · Strg: umkehren. Ein Band nimmt nur von hinten auf; zum Zusammenführen gibt es den Merger. Ziegel am Bandende warten, bis vorne Platz ist (Kiste, Lager oder nächstes Band)."},
	"rampe": {"name": "Bandrampe", "cat": "foerder", "cost": 15, "step": 0, "unlock": 600,
		"short": "Führt ein Band eine Stufe hinauf oder hinab.", "desc": "Vor eine Stufe setzen und mit R in Fahrtrichtung drehen: zeigt sie auf die Stufe, geht es hinauf; zeigt sie von der Stufe weg, geht es hinunter."},
	"splitter": {"name": "Splitter", "cat": "foerder", "cost": 40, "step": 0, "unlock": 600,   # frei ab 600 [V vS 0:27:36]
		"short": "Teilt einen Bandstrom auf drei Ausgänge auf.", "desc": "Nimmt von hinten auf und gibt reihum nach vorne, links und rechts ab – wo gerade Platz ist."},
	"merger": {"name": "Merger", "cat": "foerder", "cost": 40, "step": 0, "unlock": 600,   # frei ab 600 [V vS 0:27:36]
		"short": "Fasst bis zu drei Bänder zu einem zusammen.", "desc": "Nimmt von hinten, links und rechts auf – immer abwechselnd – und gibt nach vorne ab."},
	"sortierer": {"name": "Sortierer", "cat": "foerder", "cost": 90, "step": 0, "unlock": 1200,
		"short": "Leitet jede Ziegelsorte an den gewünschten Ausgang.", "desc": "E stellt für die Ziegelsorte in deiner Hand (sonst polierte Ziegel) den Ausgang um: vorne, links oder rechts."},
	# Monumente [V v2 28:50, v5 2:27:20]: mit Ziegeln füllen; der Segen hängt von der Qualität der Ziegel ab
	"obelisk": {"name": "Sonnensäule", "cat": "monumente", "cost": 300, "step": 0, "unlock": 0, "unique": true, "need": 151,
		"blessing": "Sonnengunst", "effect": "Trocknet +%d %%", "base": 25.0,
		"short": "Mit Ziegeln gefüllt beschleunigt sie dauerhaft das Trocknen.",
		"desc": "Eine 23 m hohe Steinsäule zu Ehren des Sonnengotts. Sind alle 151 Ziegel drin, trocknet beim ganzen Team alles dauerhaft 25 % schneller. Edlere Ziegel verstärken den Segen – nur polierte +34 %, nur glasierte +60 %, nur goldene +279 %. Nur eine pro Team."},
	"anubis": {"name": "Schakalwächter", "cat": "monumente", "cost": 800, "step": 0, "unlock": 0, "unique": true, "need": 228,
		"blessing": "Schakalschritt", "effect": "Gehen & Klettern +%d %%", "base": 12.0,
		"short": "Mit Ziegeln gefüllt macht er das Team dauerhaft flinker.",
		"desc": "Der schakalköpfige Gott behält die Baustelle im Blick. Sind alle 228 Ziegel drin, gehen und klettern alle dauerhaft 12 % schneller. Edlere Ziegel verstärken den Segen. Nur einer pro Team."},
	"tempel": {"name": "Handwerkertor", "cat": "monumente", "cost": 1500, "step": 0, "unlock": 3000, "unique": true, "need": 407,
		"blessing": "Meisterhand", "effect": "Veredeln +%d %%", "base": 25.0,
		"short": "Mit Ziegeln gefüllt beschleunigt es dauerhaft das Veredeln.",
		"desc": "Ein Tempeltor für den Schutzgott der Handwerker. Sind alle 407 Ziegel drin, gehen Polieren, Schnitzen, Glasieren und Prägen dauerhaft 25 % schneller. Edlere Ziegel verstärken den Segen. Nur eins pro Team."},
	"sphinx": {"name": "Löwenwächter", "cat": "monumente", "cost": 3000, "step": 0, "unlock": 6000, "unique": true, "need": 460,   # [V vT 0:07:38 3.000]
		"blessing": "Löwengunst", "effect": "Münzen pro Pyramidenziegel +%d %%", "base": 15.0,
		"short": "Mit Ziegeln gefüllt bringt jeder Pyramidenziegel mehr Münzen.",
		"desc": "Ein ruhender Löwenkörper mit Königskopf. Sind alle 460 Ziegel drin, bringt jeder Ziegel auf der Pyramide dauerhaft 15 % mehr Münzen. Edlere Ziegel verstärken den Segen. Nur einer pro Team."},
	"koloss": {"name": "Steinkönig", "cat": "monumente", "cost": 6000, "step": 0, "unlock": 10000, "unique": true, "need": 755,   # [V vR 0:31:14 6.000, frei ab 10.000 V]
		"blessing": "Königskraft", "effect": "+%d Ziegel pro Stapel", "base": 3.0,
		"short": "Mit Ziegeln gefüllt kann jeder mehr Ziegel tragen.",
		"desc": "Ein thronender Steinkönig. Sind alle 755 Ziegel drin, trägt jeder dauerhaft 3 Ziegel mehr – mit lauter goldenen sogar 33. Nur einer pro Team."},
	"hantelbank": {"name": "Hantelbank", "cat": "ausruhen", "cost": 50, "step": 0, "mult": 1.3, "unlock": 0,   # [V vT 0:03:48 50; x1,3 A wie Sonnensegel]
		"short": "Hier trainierst du Stärke.", "desc": "E: Kombo-Training. Stärke erhöht, wie viele Ziegel du tragen kannst."},
	"laufband": {"name": "Laufband", "cat": "ausruhen", "cost": 60, "step": 0, "mult": 1.3, "unlock": 0,   # [V vT 0:03:48 60; x1,3 A]
		"short": "Hier trainierst du Tempo.", "desc": "E: Kombo-Training. Tempo erhöht deine Laufgeschwindigkeit."},
	"sonnensegel": {"name": "Schattentuch", "cat": "ausruhen", "cost": 60, "step": 0, "mult": 1.3, "unlock": 0,   # [V vT 0:03:48 60, 0:29:13 78 bei Besitz 1 → x1,3]
		"short": "Ein Tuch auf vier Pfosten spendet Schatten zum Abkühlen.", "desc": "Im Schatten darunter sinkt deine Hitze. In der Sonne zu arbeiten treibt sie nach oben."},
	"wasserkrug": {"name": "Wasserkrug", "cat": "ausruhen", "cost": 90, "step": 0, "mult": 1.3, "unlock": 0,   # [V vT 0:03:48 90; x1,3 A]
		"short": "E: Ein Schluck senkt die Hitze um 20 %.", "desc": "Ein kühler Schluck senkt deine Hitze sofort um 20 % – trinken kannst du alle 2 Minuten."},
	"schilfliege": {"name": "Ruhematte", "cat": "ausruhen", "cost": 140, "step": 0, "mult": 1.3, "unlock": 0,   # [V vT 0:03:48 140; x1,3 A]
		"short": "E: kurz hinlegen und ausgeruht aufstehen.", "desc": "Ein kurzes Nickerchen kühlt dich ganz ab. Danach bist du ausgeruht: Hitzeaufnahme −20 %."},
	# Teeküche [V Preis 150 (v5 2:25:54), Ablauf v2 0:55:46–0:56:50]; Name und Texte eigen; Folgepreis ×1,4 [V Wyzcorn T3XqYdXG8RQ 0:13,5 „210“ bei Besitz 1; Faktor A]
	"herd": {"name": "Teeküche", "cat": "ausruhen", "cost": 150, "mult": 1.4, "unlock": 0,
		"short": "Brau aus zwei Zutaten ein Getränk – jedes Glas gibt dem, der es trinkt, einen Segen.",
		"desc": "E: Zutaten aus dem Teamvorrat wählen und ins Glas gießen (Wasser kostet nichts). Rechtsklick facht das Feuer an, dann braut es schneller. Fertig gibt es ein Tablett mit vier Gläsern: nimm es mit E, stell es ab, wo die anderen sind, und jeder trinkt per Linksklick. Jedes Getränk wirkt eine Weile – ein schlecht gemischtes hat eine Nebenwirkung."},
	"tablett": {"name": "Tablett", "cat": "ausruhen", "cost": 0, "step": 0, "unlock": 0, "hidden": true,
		"short": "Gläser zum Verteilen.", "desc": "Kommt aus der Teeküche."},
	"garderobe": {"name": "Spiegelecke", "cat": "ausruhen", "cost": 150, "step": 50, "unlock": 0,
		"short": "Wähl vor dem Bronzespiegel deine Schuh- und Handschuhfarbe.",
		"desc": "E: Vor den Bronzespiegel treten und Handschuh- und Schuhfarbe wählen. Alle sehen, was du trägst."},
	# --- Spaß und Chaos [V v5 0:54: Name, Preis; Texte eigen] -----------------------------------
	# Horn: frei ab 500 Ziegeln [V vI 0:12:29] (bis 0.9.6 fälschlich ab 0)
	"horn": {"name": "Weckhorn", "cat": "spass", "cost": 350, "step": 100, "unlock": 500,
		"short": "Ein kräftiger Ton spornt das ganze Team an.",
		"desc": "E: hineinblasen. Eine Minute lang trocknen alle Formen 25 % schneller und alle laufen 15 % schneller; danach braucht das Horn 3 Minuten Pause (Werte geschätzt)."},
	# Sänfte [V Preis 250, frei ab 400 (vI 0:12:29, 0:19:07)]; Name eigen, Folgepreis und Bedienung [A]
	"saenfte": {"name": "Prunksänfte", "cat": "spass", "cost": 250, "step": 80, "unlock": 400,
		"short": "Vier Shabti tragen dich – ein Peitschenknall macht ihnen Beine.",
		"desc": "Setz vier Shabti als Träger an die Sänfte (Linksklick mit einem Shabti in der Hand). E: einsteigen. Du lenkst, die Träger laufen in ihrem eigenen Tempo – der langsamste gibt es vor. Knall mit der Peitsche, dann laufen alle vier eine Weile schneller; übertreib es, und sie setzen dich ab. Unter dem Baldachin ist Schatten. E oder Leertaste: aussteigen (Werte geschätzt)."},
	"bastet": {"name": "Miu, die Tempelkatze", "cat": "spass", "cost": 150, "step": 50, "unlock": 250,   # Freischaltung [V vB 4:48, 0.9.100]
		"short": "Eine Tempelkatze: Gestreichelt lässt ihr Schnurren nahe Formen schneller trocknen.",
		"desc": "E: streicheln. 30 Sekunden lang schnurrt sie, und Formen in 6 m trocknen 50 % schneller (Werte geschätzt)."},
	"palmenschleuder": {"name": "Palmenwippe", "cat": "spass", "cost": 120, "step": 0, "mult": 1.2, "unlock": 800,   # [V vT 1:05:14 144 bei Besitz 1 → x1,2]; Freischaltung [V vB 4:48]
		"short": "Eine gespannte Palme, die dich mitsamt Ladung auf die Pyramide katapultiert.",
		"desc": "E: einsteigen. Die gebogene Palme schleudert dich mit allem, was du trägst, hoch auf die Pyramide."},
	# Peitsche [V vT 1:05:14 erste Karte im Reiter Spaß; vI 40, vT 50, v5 98 bei 4 → x1,25 B]; jeder kauft seine eigene, nichts wird aufgestellt (Taste 4)
	"peitsche": {"name": "Antreiberpeitsche", "cat": "spass", "cost": 40, "step": 0, "mult": 1.25, "unlock": 100, "buy": true,   # Freischaltung [V vB 4:48]   # [V vT 1:05:14 40; ältere Fassung vG 1:41:06 / v5 0:54:08: 50, 98 bei Besitz 3]
		"short": "Ein Knall, und die Shabti vor dir legen sich ins Zeug.",
		"desc": "Jeder kauft seine eigene, danach liegt sie auf Taste 4. Linksklick knallt: Shabti vor dir arbeiten eine Weile schneller – zu oft, und sie protestieren. Rechtsklick ruft dem Team etwas zu."},
	"conga": {"name": "Tanztrommel", "cat": "spass", "cost": 60, "step": 20, "unlock": 200,   # Freischaltung [V vB 4:48]
		"short": "Trommelst du, reihen sich die Shabti tanzend hinter dir ein.",
		"desc": "Eine Bechertrommel. Mit [E] aufheben, mit [LMB] spielen: Shabti in der Nähe lassen fallen, was sie tragen, und tanzen dir in einer Reihe hinterher. Noch einmal [LMB], und sie halten an."},
	"tonkatapult": {"name": "Lehmschleuder", "cat": "spass", "cost": 700, "step": 200, "unlock": 1000,   # Freischaltung [V vB 4:48]
		"short": "Füllt viele leere Formen mit einem Wurf Ton – oder beliefert ein Sieb.",
		"desc": "Fasst 40 kg Ton (Lehmschale oder Band mit Tonklumpen). Alle 6 s füllt sie auf einen Schlag alle leeren Formen in 10 m – findet sie keine, wirft sie den Ton in eine Waschpfanne oder ein Schüttelsieb (Werte geschätzt)."},
	"taubenschlag": {"name": "Brieftaubenturm", "cat": "spass", "cost": 2000, "step": 0, "mult": 1.4, "unlock": 3000,   # [V v5 2:24:46 / 2:26:06: 2.000 → 2.800]
		"short": "Brieftauben bringen Ziegel Stück für Stück nach oben.",
		"desc": "Fasst 24 Ziegel (von Hand, Band oder Greifarm). Alle 2 s trägt eine Taube einen Ziegel auf die nächste freie Stelle der Pyramide in 54 m. Upgrades: Schwarm und Fassung."},
	# --- Pyramide [V v5 0:25:00] --------------------------------------------------------------
	"ziegeltribok": {"name": "Ziegelblide", "cat": "pyramide", "also": "spass", "cost": 1000, "step": 0, "mult": 1.4, "unlock": 1200,   # [V vT 0:29:10 1.000 bei 0, 1:05:06 1.400 bei 1 → x1,4; vT (04.12.2026) neuer als v5 (28.11.2026, 1.400/1.960); vI ebenfalls 1.000]
		"short": "Wirft ganze Ziegelladungen auf die Pyramide.",
		"desc": "Fasst 60 Ziegel (von Hand, Band oder Greifarm). Schleudert Salven aus bis zu 12 Ziegeln auf freie Stellen der Pyramide in 63 m; Schützen laden schneller nach."},
	# Steinrampe [V v5 0:25:00: Preis 25, „eine Stufe hoch, drei Blöcke lang“, Karren fahren hinauf, Zickzack]; Preisaufschlag [A]
	"steinrampe": {"name": "Stufenrampe", "cat": "pyramide", "cost": 25, "step": 0, "mult": 1.02, "unlock": 0, "grid": true,
		"short": "Ein schräger Steinweg eine Stufe hinauf – auch mit Karren.",
		"desc": "Drei Felder lang, steigt um eine Pyramidenstufe. R dreht sie in die Richtung, in die es hinaufgeht. Oben rollst du seitlich auf die nächste Stufe; mehrere Rampen im Zickzack bringen dich samt Karren nach oben."},
	# Baugerüste [V Preise 40/70, Folgepreis ×1,08, beide ohne Freischaltgrenze (vS 1:04:49)]; Namen eigen
	"geruest": {"name": "Baugerüst", "cat": "pyramide", "cost": 40, "step": 0, "mult": DECK_PRICE_MULT, "unlock": 0, "grid": true,
		"short": "Ein Holzdeck an der Stufenkante – Platz zum Bauen auf der Pyramide.",
		"desc": "Zwei mal zwei Felder, auf Höhe der Stufe, auf die du zeigst, und nach außen über die Kante gebaut. Auf das Deck passen Bänder, Lager, Maschinen und Wurfgeräte. Abreißen geht erst, wenn nichts mehr darauf steht und niemand darauf ist. Jedes weitere Gerüst kostet 8 % mehr."},
	"geruest_breit": {"name": "Breites Baugerüst", "cat": "pyramide", "cost": 70, "step": 0, "mult": DECK_PRICE_MULT, "unlock": 0, "grid": true,
		"short": "Doppelt so lang wie das Baugerüst – genug Platz für große Gebäude.",
		"desc": "Vier Felder entlang der Stufenkante und zwei nach außen. Zusammen mit der Stufe dahinter trägt es auch ein Lager oder eine Ziegelblide. Abreißen erst, wenn es leer ist. Jedes weitere breite Gerüst kostet 8 % mehr."},
	# Schrägaufzug [V Preis 200, frei ab 800]; Name eigen, Folgepreis ×1,08 wie bei den Gerüsten [A]
	"schlittenaufzug": {"name": "Schrägaufzug", "cat": "pyramide", "cost": 200, "step": 0, "mult": DECK_PRICE_MULT, "unlock": 800, "grid": true,
		"short": "Ein Käfig auf Kufen zieht dich samt getragenem Gebäude die Pyramide hinauf.",
		"desc": "Gehört an den Fuß einer Pyramidenseite und zeigt von selbst zur Pyramide. E: einsteigen – der Käfig fährt die Stufen hinauf bis zur obersten fertigen Stufe darüber und kommt leer zurück. Was du trägst, fährt mit: Ziegel oder ein aufgehobenes Gebäude (Tempo geschätzt)."},
	"meissel": {"name": "Ziegelbrecher", "cat": "pyramide", "cost": 150, "step": 0, "unlock": 0, "unique": true, "tool": true,
		"short": "Entfernt gesetzte Ziegel ohne Kosten – der Ziegel geht dabei verloren.",
		"desc": "Einmal kaufen, dann mit dem Hammer auswählen: Linksklick auf einen Pyramidenziegel schlägt ihn heraus. Nur Ziegel, auf denen nichts liegt."},
	# 0.9.36: Bauplan 1.500, frei bei 2.000 Ziegeln [V vI 0:46:42, Toast vI 0:44:10]; nur einer [A, mehrere nicht belegt]
	"nilkai": {"name": "Nil-Kai", "cat": "transport", "cost": 1500, "step": 0, "unlock": 2000, "unique": true,
		"short": "Anlegestelle am Ufer für das Händlerboot.", "desc": "Ein Holzsteg direkt am Flussufer. Ab und zu legt ein Händler an und bringt seltene Waren fürs ganze Team: Baupläne, Segen, Zutaten, Schuhe und Handschuhe. E am Kai öffnet den Handel; manche Karten wollen Waren – bring sie per Förderband oder von Hand zum Kai. Das Boot wartet nicht! Nur einer pro Team."},
	"sonnenobelisk": {"name": "Glutnadel", "cat": "ton", "cost": 600, "step": 200, "unlock": 0, "trader": true,
		"short": "Formen bis 7 m entfernt trocknen 60 % schneller.",
		"desc": "Eine schlanke, vergoldete Steinnadel, die Sonnenglut sammelt. Nur baubar, wenn ihr den Bauplan beim Nilhändler gekauft habt. Baupreis [A]."},
	"schattenhuette": {"name": "Schattenhütte", "cat": "ausruhen", "cost": 90, "step": 30, "unlock": 0,
		"short": "E: Hinsetzen – Schatten und Ventilator.", "desc": "Ein kleiner Lehmraum mit Dach, Sitzbank und Fächer. Drinnen bist du im Schatten; wer sich setzt, kühlt doppelt so schnell ab. Platz für 3."},
}
const SELL_FULL_REFUND_S := 60.0    # [B]

## Folgepreise [V, 0.9.14]: Im Original steigt der Preis je Exemplar um einen eigenen Faktor pro Bauplan
## ("mult"), belegt aus der „Im Besitz“-Zahl auf den Karten (docs/REFERENZ_VIDEOS.md, „Folgepreise“):
## Formgestell 60 (0) / 82 (4) / 95 (6) / 111 (8) ×1,08 · Wedelständer 40/44/48 ×1,1 · Polierstein 115 (2) ×1,2 ·
## Waschpfanne 250→312 ×1,25 · Goldschmelze 1.500→2.100 ×1,4 · Schatzkiste 150→180 ×1,2 ·
## Ziegelkiste 40→44/48 ×1,1 · Ziegelspeicher 400→420 ×1,05 · Stufenrampe 27 (4) ×1,02 · Gerüste ×1,08.
## 0.9.17 (v3, v5 1:55–2:27): Lehmhaufen 100→120 ×1,2 · Arbeitsposten 250→300 ×1,2 · Schlammschöpfrad 500 / 977 (3) ×1,25 ·
## Schüttelsieb 2.500→3.500 ×1,4 · Brieftaubenturm 2.000→2.800 ×1,4 · Tretrad 770 (1) und Strömungsrad 2.130 (3) passen zu ×1,1 [B] ·
## Lehmtrichter 188 (1) → ×1,25 ab 150 [A].
## [V vT 0:27:46, 1:05:06, 1:05:14, 0:03:48] Kartenreihenfolge im Baumenü. Nur Reiter, deren Reihenfolge
## von PLANS abweicht; Ziegeltribok steht hier einmal und passt so für „Pyramide“ (zuletzt) und „Spaß“ (vorletzt).
const PLAN_ORDER := [
	"rollsteig", "crate", "karren", "arbeitsposten", "lehmhaufen", "lager", "nilkai", "zahnradhand",
	"steinrampe", "meissel", "geruest", "geruest_breit", "schlittenaufzug",
	"peitsche", "conga", "bastet", "saenfte", "horn", "palmenschleuder", "tonkatapult", "ziegeltribok", "taubenschlag",
	"laufband", "hantelbank", "sonnensegel", "wasserkrug", "herd", "garderobe", "schilfliege"]

## Baupläne eines Reiters in Kartenreihenfolge: erst nach PLAN_ORDER, dann der Rest wie in PLANS.
static func plans_in(cat: String) -> Array[String]:
	var out: Array[String] = []
	for id in PLAN_ORDER + PLANS.keys():
		if not out.has(id) and PLANS.has(id) and (PLANS[id].cat == cat or PLANS[id].get("also", "") == cat):
			out.append(id)
	return out

## Baupläne ohne Beleg behalten den festen Aufschlag "step" [A].
static func plan_price(plan_id: String, owned: int) -> int:
	var p: Dictionary = PLANS[plan_id]
	if p.has("mult"):
		return round_half_even(float(p.cost) * pow(float(p.mult), owned))
	return int(p.cost) + int(p.step) * owned

## Rundet halbe Werte auf die gerade Zahl wie das Original (250·1,25 = 312,5 → 312 [V]).
static func round_half_even(x: float) -> int:
	var f := floorf(x)
	var d := x - f
	if absf(d - 0.5) < 0.000001:
		return int(f) if int(f) % 2 == 0 else int(f) + 1
	return int(round(x))

# --- Ziegelbasar ------------------------------------------------------------
## [V] Namen und erste Preise aus dem Original, Texte eigen; spätere Stufenpreise [A].
const TEAM_UPGRADES := {
	"bronzehanteln": {"name": "Kupfergewichte", "max": 5, "costs": [60, 500, 1500, 6000, 10000],   # [V vG 0:07:12 Stufe I 60 für ×2; V vG 1:40:20 Stufe III 1.500 für ×10; V vSE 2:15:06 Stufe IV 6.000 für ×25; Rest A]
		"text": "Alle sammeln beim Training ×%s Erfahrung.", "vals": [1, 2, 5, 10, 25, 50]},   # [V vT 1:00:38 Maximum x50]
	"sonnentrocknung": {"name": "Trockenkunde", "max": 5, "costs": [200, 800, 3000, 9000, 22500],   # [V vG 1:40:20 Stufe II 800 für 40 %; V vT 1:00:38 Stufe IV 9.000 für 80 %; III und V A]
		"text": "Formen trocknen um %s %% schneller.", "vals": [0, 20, 40, 60, 80, 100]},
	"shabti_zauber": {"name": "Belebungsformel", "max": 3, "costs": [600, 2500, 5000],   # [V 600; V 2.500 vPT 0:44:09; A 5.000]
		"text": "Shabti: +%s %% Tempo und Traglast.", "vals": [0, 25, 50, 75]},
	"geschmierte_rollen": {"name": "Talgachsen", "max": 3, "costs": [400, 1500, 3600],   # [V I 400, II 1.500 für 50 % (v5 1:13:43), III 75 % MAXIMUM (v5 2:36:12); Preis III A]
		"text": "Förderbänder: +%s %% Tempo.", "vals": [0, 25, 50, 75]},
	"weite_reichweite": {"name": "Wurfarm", "max": 4, "costs": [300, 1200, 2000, 5000],   # [V vT 1:00:38 Stufe II 1.200 für 15 m]
		"text": "Wurfweite für Ziegel: %s m · Setzweite +1,5 m je Stufe.", "vals": [9, 12, 15, 18, 21]},   # [V vKL 5:56:09 Stufe II „3 m weiter“]
}
const PERSONAL_UPGRADES := {
	"handfaecher": {"name": "Palmwedel", "max": 2, "costs": [15, 3000],   # [V 15 vKL; V Stufe II 3.000, ×3,5 vPT 0:44:09]
		"text": "Rechte Maustaste: Formen vor dir trocknen beim Fächeln %s-mal so schnell (Stufe I: 3 m, 4 Formen · Stufe II: 4,5 m, 8 Formen).", "vals": [0, 2.5, 3.5]},
	"amphore": {"name": "Amphore", "max": 6, "costs": [35, 250, 900, 2500, 6000, 15000], "unlocks": [0, 0, 5002],   # [V vG 0:07:12 Stufe I 35 (3 kg), vT 250; v5 1:13:43 Stufe III 16 kg, frei ab 5.002; Preis III und Rest A]
		"text": "Fasst %s kg Ton.", "vals": [1, 3, 8, 16, 24, 32, 40]},
	"lange_arme": {"name": "Greifzange", "max": 4, "costs": [25, 100, 450, 20000], "unlocks": [0, 0, 0, 7211],   # [V v5 2:36:12 Stufe II 100 für 15 m; V vHA 0:43:19 Stufe IV 20.000]   # [V vS 0:35:24 Stufe IV gesperrt bis 7.211; V vS 0:35:15 Stufe III 450]
		"text": "Setzweite für Ziegel: %s m.", "vals": [6, 10, 15, 22, 30]},   # [V Stufe I 10 m, vS 0:35:15 Stufe III 22 m, vT 1:00:38 Stufe IV 30 m; II A]
	"zus_haende": {"name": "Doppelgriff", "max": 4, "costs": [300, 2500, 12000, 45000], "unlocks": [120, 0, 0, 0],   # [V v3 0:49:30 Stufe II 2.500 für 3 Ziegel; V vHA 0:43:19 Stufe III 12.000 für 4; V vT 1:00:38 Stufe IV 45.000; vG 0:07:12 frei ab 120 Ziegeln]
		"text": "%s Ziegel pro Klick (nur aus deinem eigenen Stapel).", "vals": [1, 2, 3, 4, 5]},
}
const ROMAN := ["", "I", "II", "III", "IV", "V", "VI"]

## Ziegelzahl, ab der die nächste Basar-Stufe (Index lvl) gekauft werden darf; 0 = sofort.
static func upgrade_unlock(u: Dictionary, lvl: int) -> int:
	var ul: Array = u.get("unlocks", [])
	return int(ul[lvl]) if lvl < ul.size() else 0

# --- Shabti --------------------------------------------------------------------
# Gebetsmatten an Monumenten [V vT 0:43:21/0:43:26: Ptah Stufe 1/3 2 → 3 Matten für 1.500, Sphinx Stufe 2/3 3 → 4 für 9.000]
# Preise: 1. Stufe = Bauplanpreis, 2. = dreifach [B aus Ptah 1.500 und Sphinx 9.000 = 3 × 3.000]
const MONUMENT_MATS := [2, 3, 4]
# Segen × (1 + Gebetsbonus / 10) [V „3 beten +189 % · Segen +19 %“, Sphinx 167 % × 1,19 = 199 %, × 1,40 = 234 %]
const PRAYER_DIV := 10.0
const SHABTI_MARKET_UNLOCK := 400       # [V] "OPENS AT 400 BRICKS"
const SHABTI_TIERS := ["Ton", "Fayence", "Lapis", "Gold"]   # [V v2 0:09:41] vier Materialien, frei gemischt; deutsche Schreibweise
const SHABTI_TIER_COLORS := [Color(0.72, 0.42, 0.25), Color(0.25, 0.72, 0.66), Color(0.18, 0.28, 0.75), Color(0.93, 0.74, 0.22)]
const SHABTI_STAT_RANGE := [[2, 6], [4, 8], [6, 10], [8, 12]]   # [V Profile] Startwerte je Material
const SHABTI_TIER_WEIGHTS := [0.4, 0.3, 0.2, 0.1]   # [A] Häufigkeit der Materialien (frei gemischt, keine Freischaltung [V])
const SHABTI_BASE_PRICE := [350, 525, 875, 1400]    # [B aus 8 Preisen] Grundpreis je Material
const SHABTI_PRICE_GROWTH := 1.18                   # [B] Preis × 1,18 je bereits gekauftem Shabti
const SHABTI_WAGE := [1, 3, 6, 10]                  # [A] Münzen pro Minute je Shabti, bewusst niedrig (Wunsch Nick) [B: Lohn je Minute]
const SHABTI_GONG_COST := 40                        # [V vT 0:17:49] erstes Läuten des Gongs
const SHABTI_GONG_GROWTH := 1.5                     # [B 40 → 60] je Läuten teurer, setzt sich nicht zurück [A]
const SHABTI_NAME_MAX := 16                         # [A] Umbenennen: höchstens so viele Zeichen
const SHABTI_OFFERS := 3
const SHABTI_OFFER_REFRESH := 300.0                 # [A] Sekunden
const SHABTI_SPEED := 2.6                           # [A] m/s
const SHABTI_POST_RANGE := 14.0                     # [V vG 0:41:01 Arbeitsradius 14 m auf Stufe 1]
const SHABTI_POST_SLOTS := 6                        # Höchstzahl: Plätze-Upgrade hat 4 Stufen, zuletzt 4 → 6 [V v2 1:06:56]
## Arbeitsposten-Upgrades [V vG 0:41:01 „LEVEL 1/6“, v2 1:06:56 „LEVEL 5/6“]
const POST_SEATS := [2, 3, 4, 6]                    # [V 2 → 3 (vG 0:41:01), 4 → 6 (v2 1:06:56)]
const POST_SEAT_COST := [250, 800, 2500]            # [V 250, V 800 v2 1:06:37, V 2.500]
const POST_RADIUS := [14.0, 18.0, 24.0]             # [V 14 → 18 m, „MAXED 24 m“ v2 1:06:56]
const POST_RADIUS_COST := [300, 1000]               # [V 300, V 1.000 für 18 → 24 m v2 1:06:55 und 0:43:08]
const POST_AREA_MIN := 4.0                          # [V] Regler „Arbeitsbereich“ ab 4 m bis zum gekauften Radius
const POST_AREA_START := 6.0                        # [V v2 1:06:53 neuer Posten „Arbeitsbereich 6 m“, 1:06:56 „within 6 m“]
const SHABTI_PLACE_INTERVAL := 0.8                  # [A] Sekunden pro Ziegel
const SHABTI_SCOOP_TIME := 1.2                      # [A]
# Shabti-Eigenschaften [V Wirkung laut Profiltext, REFERENZ_VIDEOS „Shabti-Eigenschaften“]
const TRAIT_FINE := 1.25            # [V] Zartgefühl: polieren, mahlen, schüren, pusten +25 %
const TRAIT_CARVE := 2.0            # [V] Schnitzhand: Schreiberbank ×2
const TRAIT_MOOD := 0.10            # [V] Taktgeber +10 % / Miesepeter −10 % für jeden anderen am Platz
const TRAIT_SCARAB := 1.2           # [V] Glückskäfer +20 % Goldsplitter
const TRAIT_SWIFT_RUN := 1.3        # [V] Leichtfuß: Laufen +30 %
const TRAIT_SWIFT_WHEEL := 1.15     # [V] Leichtfuß: Räder und Strömungsrad +15 %
const TRAIT_SHORT_RUN := 0.75       # [V vG 1:32:03 „25 % langsamer“] Trippelschritt: Laufen
const TRAIT_SHORT_WHEEL := 0.85     # [V vG 1:32:03 „15 % langsamer“] Trippelschritt: Treträder und Strömungsrad
const TRAIT_STEPS := 1.3           # [V „Rampen +30 %“, A: bei uns die Pyramidenstufen]
const TRAIT_OX_BRICKS := 2          # [V] Breite Schultern: +2 Ziegel
const TRAIT_OX_CLAY_G := 300        # [V] … oder +300 g Lehm
const TRAIT_OX_WORK := 1.10         # [V] mahlt, schaukelt, siebt +10 %
const TRAIT_HEAVY := 1.10           # [V vG 1:14:55] kurbelt und mahlt +10 %
const TRAIT_STOKE := 0.10           # [V] Hellwach +10 % / Schlafmütze −10 % beim Schüren und Pusten
const TRAIT_FORGET_WORK := 0.92     # [V] Schusselig: an Maschinen −8 %
const TRAIT_SIEGE := 1.25            # [V vI 0:27:06 „Fires siege engines 25 % faster“] Falkenauge an der Ziegelblide (0.9.71)
const SIEGE_TYPES := ["ziegeltribok", "tonkatapult"]   # Wurfmaschinen [V v3 0:30:06 „Tribok oder Katapult“]
const TRAIT_WET_WORK := 0.6        # [V vG 0:34:36 „40 % schlechter“] Wasserscheu an Strömungsrad, Schlammschöpfrad, Waschpfanne, Schüttelsieb
const TRAIT_WET_CLAY := 0.75        # [A] Wasserscheu trägt weniger Lehm (Menge im Video nicht genannt)
const TRAIT_LEARN := [0.5, 1.0, 1.5]   # [V] Begriffsstutzig / normal / Wissbegierig
const TRAIT_WAGE := [0.5, 1.0, 2.0]    # [V „halbe / doppelte Ration“, A: Ration = Lohn]
const SHABTI_NAP_EVERY := 300.0     # [A] Sekunden zwischen zwei Nickerchen (±20 % je Shabti)
const SHABTI_NAP_MULT := {"unermuedlich": 4.0, "traege": 1.0 / 3.0}   # [A „viel seltener“ / „oft“]
const SHABTI_NAP_TIME := 6.0        # [A] Sekunden
const SHABTI_FORGET_EVERY := 150.0  # [V „alle paar Minuten“, A: 2,5 Min.]
const SHABTI_FORGET_TIME := 4.0     # [A]
const SHABTI_STUMBLE_TRIPS := 40    # [A] jeder 40. Gang mit Korb endet im Stolpern
const SHABTI_STUMBLE_CLUMSY := 3    # [V] Tollpatsch stolpert dreimal so oft
const SHABTI_STUMBLE_TIME := 2.0    # [A] Sekunden am Boden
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
const POWER_USE := {"tonschoepfer": 10.0, "schlammrad": 6.0, "blasebalg": 4.0, "zahnradhand": 8.0, "polierrad": 4.0, "druckpresse": 6.0, "wiegesieb": 6.0, "glasurofen": 4.0}  # Fayenceofen [V „Takes 24 stress“ bei 6 U/min, 28 bei 7]; Wiegesieb [V 48 bei 8 U/min]; Schlammrad [V „Braucht 72 Belastung“ bei 12 U/min]; Tonschöpfer [A aus V „braucht 210 Belastung“ bei 21 U/min]
const GEAR_RATIOS := [[0.5, 1.0, 2.0, 3.0], [0.25, 1.0 / 3.0, 0.5, 1.0, 2.0, 3.0, 4.0, 5.0],
	[0.125, 0.25, 1.0 / 3.0, 0.5, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 8.0]]   # Stufe 1/2/3 [V ÷2…×3, ×5, ×8]
const GEAR_UPGRADE_COST := [250, 750]      # [V 250, A]
# Schlammschöpfrad (0.9.22 nach Video, Original „Nil-Schlammrad“): schöpft von selbst, Läufer und Welle beschleunigen
const SCHLAMMRAD_G_PER_S := 250.0           # [V „250 g/s wie gekauft“, Karte „15 kg Lehm pro Minute“]
const SCHLAMMRAD_RPM_X1 := 5.66             # [V-abgeleitet: Tooltip „12 U/min ×2.12“ → 12 / 2,12]; langsamere Welle bremst nicht [A]
const SCHLAMMRAD_RUNNER := 1.5              # [V „zwei Shabti … für 4x so viel“ → 1 + 1,5 je Läufer; einer = ×2,5 A]
const SCHLAMMRAD_RUNNERS := 2               # [V „zwei Shabti“]
const SCHLAMMRAD_THROW_G := 500             # [A] Lehm je Wurf
const SCHLAMMRAD_RANGE := 3.5               # [V] (Gussweite Stufe 1)
const SCHLAMMRAD_EDGE := 1.5                # [A] Wurfweite zählt ab dem Radrand (Mitte + 1,5 m), wie schon vor 0.9.22
const SCHLAMMRAD_BANK := 9.0               # [A] max. Abstand zum Flussufer (Original: „in die Tongrube“)
const SCHLAMMRAD_DIG := [1.0, 1.6, 2.6, 3.6, 4.6]        # [V 2/5 ×1,6 → ×2,6; ×1 „wie gekauft“; A Stufen 4–5]
const SCHLAMMRAD_DIG_COST := [500, 2000, 3500, 5500]     # [V 500 (v5 1:02:17, ×1 → ×1,6), 2.000; A Rest]
const SCHLAMMRAD_TROG_KG := [12, 24, 36]                 # [V 12 → 24 kg; A 36]
const SCHLAMMRAD_TROG_COST := [400, 900]                 # [V 400; A]
const SCHLAMMRAD_REACH := [3.5, 4.5, 5.5]                # [V 3,5 → 4,5 m; A 5,5]
const SCHLAMMRAD_REACH_COST := [300, 700]                # [V 300; A]
const SCHLAMMRAD_INTERVAL := [0.6, 0.4, 0.25]            # [V 0,6 → 0,4 → 0,25 s v5 2:38:25]
const SCHLAMMRAD_INTERVAL_COST := [600, 2500]            # [V 600 vG 1:50:49, V 2.500 v5 2:38:25]
const BLASEBALG_BONUS_PER_RPM := 0.125      # [A] +100 % bei 8 U/min
## 0.9.32 [V vT 0:28:05–0:29:01 „LEVEL 1/5“]: zwei Reihen mit je drei Stufen
const BLASEBALG_DRAFT := [1.0, 1.3, 1.6]             # Luftzug [V ×1 → ×1,3; A ×1,6]
const BLASEBALG_DRAFT_COST := [1200, 3000]           # [V 1.200; A]
const BLASEBALG_CONE := [4.0, 5.5, 7.0]              # Reichweite in m [V 4 → 5,5; A 7]
const BLASEBALG_CONE_COST := [900, 2400]             # [V 900; A]
## 0.9.91 Platzierung: Grundriss der Modelle am Boden bei Drehung 0 als [x_min, x_max, z_min, z_max] relativ zur Mitte,
## gemessen mit Screenshot `--footprints 1` (nur Teile, die bis 0,8 m herabreichen – Trichterköpfe und Arme dürfen überragen) [B Modellmaß].
## Fehlt ein Typ (Monumente), gilt footprint − 0,5 rundum (alte Kreisregel).
const BUILD_RECT := {
	"rack": [-1.55, 1.55, -1.5, 1.5], "fan": [-0.35, 0.35, -0.35, 0.35], "hopper": [-0.9, 0.9, -0.9, 0.9],
	"lehmhaufen": [-1.35, 1.35, -1.35, 1.35], "polierstein": [-0.8, 1.9, -0.8, 0.8],
	"polierrad": [-1.3, 1.3, -2.05, 1.95], "schreiberbank": [-1, 1, -0.5, 0.5],
	"glasurofen": [-1.1, 1.1, -1.6, 1.7], "druckpresse": [-1, 1, -1.4, 0.8],
	"siebschale": [-1.85, 0.9, -0.7, 0.9], "goldtiegel": [-1.75, 0.95, -0.8, 1.4],
	"goldtruhe": [-0.7, 0.7, -0.5, 0.5], "wiegesieb": [-1.3, 1.3, -1.7, 1], "karren": [-1.15, 1.15, -1.35, 1.35],
	"arbeitsposten": [-0.8, 0.8, -0.8, 0.8], "crate": [-1.15, 1.15, -0.8, 0.8], "lager": [-3.6, 3.6, -3.6, 3.6],
	"handkurbel": [-0.8, 0.8, -0.75, 0.75], "tretrad": [-1.4, 1.4, -2.1, 2.1],
	"wasserrad": [-1.75, 1.75, -5.75, 3.35], "schlammrad": [-1.2, 1.2, -1.7, 1.35],
	"tonschoepfer": [-1.2, 1.2, -2.2, 1.6], "blasebalg": [-0.55, 0.55, -1.2, 1.15],
	"brennofen": [-1.2, 1.2, -1.2, 1.2], "zahnradhand": [-0.7, 0.7, -0.85, 1.75],
	"hantelbank": [-0.65, 0.65, -1, 1], "laufband": [-0.55, 0.55, -1.3, 1.3],
	"sonnensegel": [-1.9, 1.9, -1.9, 1.9], "wasserkrug": [-0.5, 0.5, -0.5, 0.5],
	"schilfliege": [-0.5, 0.5, -1.1, 1.1], "herd": [-1.1, 1.15, -0.5, 0.55],
	"tablett": [-0.35, 0.35, -0.25, 0.25], "garderobe": [-0.7, 1, -0.3, 0.35], "horn": [-0.4, 0.4, -0.05, 0.05],
	"saenfte": [-0.6, 0.6, -1.8, 1.8], "bastet": [-0.45, 0.45, -0.6, 0.45],
	"palmenschleuder": [-0.7, 0.7, -0.8, 1.7], "conga": [-0.3, 0.3, -0.3, 0.3],
	"tonkatapult": [-1.3, 1.3, -0.85, 0.85], "taubenschlag": [-1.3, 1.3, -1.3, 1.3],
	"ziegeltribok": [-1.6, 1.6, -1.1, 1.1], "schlittenaufzug": [-1.1, 1.1, -1.2, 1.1],
	"nilkai": [-3, 3, -9.2, 2.25], "sonnenobelisk": [-0.7, 0.7, -0.7, 0.7],
	"schattenhuette": [-2.05, 2.05, -1.9, 1.85],
}
const BUILD_GAP := 0.3                       # [A] Mindestlücke zwischen zwei Modellen
const BUILD_FLUSH := ["rack", "crate"]       # dürfen bündig aneinander stehen [B v5 0:11:20 Formreihen bündig]
const BRENNOFEN_RANGE := 3.4               # [V vG 2:01:43 Tooltip „3.4 m“]; gemessen bis zur Regalmitte [A]
const BRENNOFEN_BONUS := 3.0                # [V] ×4 (Stufe 1 von BRENNOFEN_HEAT)
## 0.9.93 Brennofen-Upgrades [V vG 2:02:52 „LEVEL 1/7“, je Reihe LEVEL 1/4; Bild build/video_frames/brennofen/vG_2_02_52.png]
const BRENNOFEN_HEAT := [3.0, 4.0, 5.0, 6.0]          # Trockenbonus [V +300 → +400 %; A +500, +600 %]
const BRENNOFEN_HEAT_COST := [1000, 2500, 6000]       # [V 1.000; A]
const BRENNOFEN_RADIUS := [1.0, 1.2, 1.4, 1.6]        # Faktor auf BRENNOFEN_RANGE [V ×1 → ×1,2; A ×1,4, ×1,6]
const BRENNOFEN_RADIUS_COST := [800, 2000, 5000]      # [V 800; A]
const ZAHNRADHAND_REVS_PER_BRICK := 1.0     # [A]
const WASSERRAD_PFLEGER_BONUS := 0.2        # [V] zwei Pfleger bis +40 %
const CRANK_HOLD := 0.6
# --- Polierstein 0.9.39 [V vI 0:14:48 „Lehm 9 / 20 → poliert 0 / 40“, v5 1:18:12 Menü LEVEL 1/5, vI 0:27:36 „2 Plätze“] ---
const POLIERSTEIN_IN := 20                            # Lehmziegel im Eingang [V]
const POLIERSTEIN_OUT := 40                           # polierte Ziegel im Ausgang [V]
const POLIERSTEIN_BIN := [1, 2, 4]                    # Behälter [V ×1 → ×2 → ×4, vSE 1:26:35]
const POLIERSTEIN_BIN_COST := [100, 400]              # [V 100; V 400 vSE 1:26:35]
const POLIERSTEIN_SCRUB := [0.35, 0.28, 0.2]          # s pro Schrubben = pro Ziegel von Hand [V 0,35 → 0,28 → 0,2 vSE 1:26:35; je Ziegel A, B vI 0:14:52 9 Ziegel in 2–4 s]
const POLIERSTEIN_SCRUB_COST := [150, 600]            # [V 150; V 600 vSE 1:26:35]
# 0.9.116: Polierstein hat KEIN Mannschafts-Upgrade, fest 2 Plätze [V vSE 1:26:35: nur 2 Karten, „Crew 1/2“, LEVEL 3/5 = 1 + 2 + 2]
## Mannschaft 1 → 2 [V v5 „Mannschaft 1 → 2“, Liste „0 / 2“]; Preis [A]. Damit LEVEL x/5 [V] bleibt, entfällt die
## frühere geschätzte dritte Schrubbzeit-Stufe 0,22 s [A].
## Feste Arbeitsplätze an Maschinen (Versatz zur Mitte, dreht mit der Maschine). Polierstein: Sitz auf einem
## Ziegelstufen-Hocker am Tischende, eine Armlänge vom Stein, Blick zum Stein [V vI 0:28:24]; zweiter Platz
## gegenüber [A, im Video nur einer zu sehen]. Maschinen ohne Eintrag: wie bisher irgendwo in der Nähe.
## Schleifrad (0.9.42): stehend am Balkenende, schiebt mit beiden Armen [V v5 1:09:48]; zwei Plätze gegenüber
## [V „Mannschaft 2/2“, Lage B vG 1:44:48]; Abstand knapp außerhalb der Speichenenden [A]. Ein- und Ausgabe liegen auf ±Z,
## deshalb stehen Platz 3 und 4 (bis 4 Plätze [V]) schräg daneben [A].
# 0.9.84: Polierstein-Hocker 1,35 → 1,1 m (direkt am Steinsockel), damit der kleinere Shabti (ShabtiView.SIZE) den Ziegel erreicht
const WORK_SPOTS := {"polierstein": [Vector3(1.1, 0, 0), Vector3(-1.1, 0, 0)],
	"polierrad": [Vector3(1.55, 0, 0), Vector3(-1.55, 0, 0), Vector3(0.8, 0, 1.35), Vector3(-0.8, 0, -1.35)],
	# Waschpfanne (0.9.42): steht auf einem gemauerten Ziegelpodest an der Schmalseite neben dem Pendel/Trichter,
	# über die Schale gebeugt [V vT 0:19:48]; zweiter Platz am anderen Ende [A, im Video eine Figur je Schale]
	"siebschale": [Vector3(-1.3, 0, 0.6), Vector3(1.3, 0, -0.6)]}
## An diesen Maschinen sitzt der Shabti auf einem Hocker (der Hocker belegt sein Feld); sonst steht er.
const WORK_SEATED := ["polierstein"]
## Hier steht der Shabti auf einem Ziegelpodest dieser Höhe (das Podest belegt sein Feld) [Höhe A].
const WORK_STEP := {"siebschale": 0.45}
## Sitzhöhe auf dem Hocker am Arbeitsplatz: Brett auf einem Ziegelstapel etwa in Tischhöhe [B vI 0:28:24; Maß A].
const WORK_SEAT_H := 0.86
# --- Veredeln [V v5 1:37:50 Polierrad-Upgrades] -------------------------------------
const POLIERRAD_TIME := [2.0, 1.4, 0.9, 0.6]          # s pro Ziegel je Stufe [V alle, v5 1:13:08–2:43:30]
const POLIERRAD_TIME_COST := [600, 2500, 8000]        # [V 600 vG 1:44:50, V 2.500, V 8.000 v5 2:43:30]
const POLIERRAD_BIN := [1, 2, 4]                      # Behälter-Faktor [V ×2→×4]
const POLIERRAD_BIN_BASE := 40                        # [V 160 bei ×4]
const POLIERRAD_BIN_COST := [300, 1200]               # [V 300 vG 1:44:50, V 1.200]
const POLIERRAD_SEATS := [2, 3, 4]                    # [V „2 seats → 3 Plätze“, „up to 4“]
const POLIERRAD_SEAT_COST := [2500, 5000]             # [V 2.500, A]
const POLIERRAD_SEAT_WEIGHT := [1.0, 0.6, 0.4, 0.3]   # [V „×1, +0,6, +0,4, …“; +0,3 belegt am Glasurofen vI 1:25:20]
const POLIERRAD_POWER_USE := 4.0                      # [A] Belastung je U/min
const POLIERRAD_RPM_TEMPO := 0.06                     # [A] +6 % Tempo je U/min
const SCHREIBER_RATE := 0.5                           # [A] Schnitzen halb so schnell wie Polieren
const SHABTI_CARVE_TIME := 50.0                       # [A Webquelle „50 s“, in keinem Video messbar] Shabti: Sekunden je Ziegel ohne Können/Eigenschaften (Schnitzhand ×2 [V] → 25 s)
const TRAIT_HEIGHT_LAYERS := 3                        # [A Webquelle „oberhalb der 3. Rampe“] Schwindelkopf: höchstens bis Schicht 3
# Glasurofen [V v5 1:55:30 „Poliert 20 / 20 → glasiert 0 / 60 · Alle 3.0 s“, Menü LEVEL 1/8]
const GLASUROFEN_TIME := [3.0, 2.0, 1.4, 1.0]         # s pro Ziegel [V 3 → 2 für 2.000; V vS 1:00:45 2 → 1,4; A Rest]
const GLASUROFEN_TIME_COST := [2000, 7000, 15000]     # [V 2.000, V 7.000 vS 1:00:45, A]
const GLASUROFEN_CHARGE := [20, 30, 45, 60]           # Eingang [V 20 → 30 für 1.500; A Rest]
const GLASUROFEN_CHARGE_COST := [1500, 3500, 7000]    # [V 1.500, A]
const GLASUROFEN_RPM_FULL := 32.0                     # [V vI 0:51:36–0:53:54: 6 U/min ×1,19, 7 ×1,22, 17 ×1,53, „max at 32 rpm“ ×2] → Tempo 1 + U/min / 32
const GLASUROFEN_OUT_MULT := 3                       # [V 20 → 60 auf Stufe 1, A gleiches Verhältnis]
const GLASUROFEN_SEATS := [2, 3]                      # [V „2 seats → 3 Plätze“]
const GLASUROFEN_SEAT_COST := [4000]                  # [V]
# Druckerpresse [V v2 0:58:22–0:58:30: Fächer 12/12, Menü LEVEL 1/5]
const PRESSE_CAP := 12                                # [V „In-tray 12 / 12“]
const PRESSE_TIME_16 := 10.0                          # [V] alle 10 s einen bei 16 rpm
const PRESSE_POWER_USE := 6.0                         # [A]
const PRESSE_SPEED := [1.0, 1.5, 2.2]                 # [V ×1 → ×1,5 → ×2,2]
const PRESSE_SPEED_COST := [2500, 8000]               # [V; 8.000 auch vRU 3:27:52]
const PRESSE_PLATE := [0.85, 0.90, 0.95]              # schlechteste Qualität der Prägeplatte [V 85 → 90 → 95 vRU 3:27:52]
const PRESSE_PLATE_COST := [2000, 6000]               # [V 2.000; V 6.000 vRU 3:27:52]
const CARVE_HAND_QUALITY := 0.9                       # [A] Ersatzwert für den Schnitt, solange nichts geschnitzt ist (Durchschnitt im Video 93)
const CARVE_SHABTI_QUALITY := 0.62                    # [V vG 1:23:40 „Gezeichnet von Hesy (Shabti) · Qualität 62 %“, ein Messpunkt]
const CARVE_IN := 6                                   # [V v2 0:57:10 „in-tray 4/6“] Eingangsfach der Ritzbank
const CARVE_OUT := 6                                  # [V v2 0:57:58 „Out-tray 1 / 6 carved“] Ausgangsfach
const CARVE_MIN_TIME := 8.0                          # [A] Server: 100 % Schnitzqualität frühestens nach so vielen Sekunden (im Video ca. 28 s [B])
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
const SIEB_FLAKES_PER_KG := 4.0                # [V „4.0 chips/kg“ vI 1:13:13] (Grundwert, Upgrades in SIEB_GOLD)
# Siebschale-Upgrades [V vI 1:13:13, LEVEL 1/12: erster Schritt je Wert belegt, Rest A]
const SIEB_WASH := [1.0, 1.25, 1.5, 1.8]               # Waschtempo [V ×1 → ×1,25 → ×1,5 → max ×1,8 (vR2 lgNkG_Y2yrs)]
const SIEB_WASH_COST := [400, 1500, 3000]              # [V 400, V 1.500 vR2; A 3.000]
const SIEB_GOLD := [4.0, 4.6, 5.3, 6.0]                # Splitter je kg [V 4,0 → 4,6 → 5,3 → 6,0 vR2]
const SIEB_GOLD_COST := [600, 2500, 8000]              # [V 600, 2.500, 8.000 vR2]
const SIEB_BIN_KG := [6, 12, 24]                       # Tonbehälter [V 6 → 12]
const SIEB_BIN_COST := [200, 800]                      # [V 200; V 800 für 12 → 24 vR2]
const SIEB_BOWL := [60, 120, 250]                      # Schale [V 60 → 120]
const SIEB_BOWL_COST := [150, 600]                     # [V 150; V 600 für 120 → 250 vR2]
const SIEB_SEATS := [1, 2]                             # [V „1 seats → 2 seats“]
const SIEB_SEAT_COST := [1500]                         # [V]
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
const WIEGE_FLAKES_PER_KG := 3.0               # [A] Stufe 1 (Stufe 2 = 3,4 [V])
# Wiegesieb-Upgrades [V v5 2:17:14–2:17:21, LEVEL 2/12 → 4/12]
const WIEGE_ROCK := [1.0, 1.5, 2.0, 3.0]               # Schaukeltempo [V ×1 → ×1,5 → ×2; V max ×3 vR2]
const WIEGE_ROCK_COST := [2000, 6000, 12000]           # [V 2.000, 6.000; A]
const WIEGE_GOLD := [3.0, 3.4, 3.8]                    # Splitter je kg [V 3,4 → 3,8 (MAXIMUM); A 3,0]
const WIEGE_GOLD_COST := [1500, 6000]                  # [V 1.500 v5 2:10:40, V 6.000]
const WIEGE_BIN_KG := [12, 24, 48]                     # Tonbehälter [V 12 → 24 → 48 v5 2:17:26]
const WIEGE_BIN_COST := [500, 2000]                    # [V 500, V 2.000 v5 2:17:26]
const WIEGE_BOWL := [120, 250, 500]                    # Schale [V 120 → 250 → 500 v5 2:17:26]
const WIEGE_BOWL_COST := [400, 1500]                   # [V 400, V 1.500 v5 2:17:26]
const WIEGE_SEATS := [2, 3, 4]                         # [V „2 seats → 3 Plätze“, „up to 4“]
const APT_BASE_LEVEL := 8.0     # „Am besten in“: Schnitt 8 = 100 % [B vPT, 4 Profile ±3 %]
const APT_MEAN_SHARE := 0.75    # Anteil des Gesamtschnitts, Rest Gewichtung je Tätigkeit [A]
const WIEGE_SEAT_COST := [3000, 9000]                  # [V 3.000, V 9.000 vPT 1:04:09]
# Goldener Ziegel in der Form [V v5 2:01:35 Meldung „×30 beim Setzen“; Häufigkeit A]
const GOLDEN_MOLD_CHANCE := 0.005              # [B vR 0:02:27 Aussage im Video „Goldblock hat eine Chance von 0,5 %“, im Bild nicht zu sehen] 1 von 200 getrockneten Ziegeln
const TIEGEL_MELT := 3.0                       # [V „Schmilzt bis zu 3.0 Goldplättchen pro Sekunde“]
const TIEGEL_MELT_FROM := 0.4                  # [A] darunter „zu kalt zum Schmelzen“
const TIEGEL_CREW_HEAT := 0.75                 # [V „Mannschaft … up to 75 %“]
const TIEGEL_CREW_HEAT_RATE := 0.10            # [A] je Sekunde
const TIEGEL_BLOW_HEAT := 0.06                 # [A] je Pusten
const TIEGEL_BELLOWS_HEAT_RATE := 0.10         # [A] je Sekunde × Luftzug (0.9.39), Topfblasebalg heizt bis 100 % [V vT 0:28:33]
const TIEGEL_BIN_BASE := 10                    # [V „40 to gild“ bei ×4]
const TIEGEL_CREW_TEMPO := 0.6                 # [V +127 % Mannschaft → ×1,76 Tempo]                     # s, solange gilt ein Kurbel-Impuls
const BELT_KINDS := ["schilfband", "rampe", "splitter", "merger", "sortierer", "rollsteig"]
const SHABTI_WORK_XP := 4                           # [A] XP je Arbeitsschritt für Ausdauer/Fähigkeit; Schwelle = shabti_xp_need (0.9.54, vorher 12 Schritte × Wert)
## Shabti in den Armen [V REFERENZ „Heavy-Boned zählt in den Armen als zwei (bremst wie zwei)“ v2 0:10:30]; Bremse je Shabti [A]
const CARRY_SHABTI_SLOW := 0.05                     # [A] je getragenem Shabti 5 % langsamer
const CARRY_SHABTI_MIN := 0.5                       # [A] nie langsamer als halbes Tempo
const TRAIT_HEAVY_ARMS := 2.0                       # [V] Kräftiger Bau zählt wie zwei
const SHABTI_NAMES := ["Kha", "Iti", "Tamit", "Webkhet", "Ahmose", "Nefer", "Meritaten", "Sennefer", "Hapu", "Ipi",
	"Bener", "Djehuti", "Khui", "Nakht", "Merit", "Paser", "Teti", "Sitre", "Henut", "Rumathra", "Kawab", "Hesy", "Neferu", "Satamun"]
## Eigenschaften nach Video [V REFERENZ_VIDEOS „Shabti-Eigenschaften“], eigene Namen und Texte (NAMENSLISTE).
## "opp": schließt sich mit dieser Eigenschaft aus. Nicht übernommen, weil das Spiel die Mechanik nicht hat:
## Federgewicht (halb so schwer in den Armen) (siehe DEVELOPMENT_STATUS). Wurfmaschinen-Eigenschaften seit 0.9.71.
const SHABTI_TRAITS := {
	"feine_haende": {"name": "Zartgefühl", "good": true, "desc": "Poliert, mahlt, schürt und pustet 25 % besser"},
	"vorsaenger": {"name": "Taktgeber", "good": true, "opp": "noergler", "desc": "Jeder andere Shabti am selben Arbeitsplatz arbeitet 10 % besser"},
	"thoths_hand": {"name": "Schnitzhand", "good": true, "desc": "Ritzt an der Ritzbank doppelt so schnell"},
	"lastentraeger": {"name": "Breite Schultern", "good": true, "desc": "Trägt 2 Ziegel oder 300 g Lehm mehr; mahlt, schaukelt und siebt 10 % besser"},
	"flinke_fuesse": {"name": "Leichtfuß", "good": true, "opp": "kurze_beine", "desc": "Läuft 30 % schneller, treibt Treträder und Strömungsrad 15 % stärker an"},
	"skarabaeus": {"name": "Glückskäfer", "good": true, "desc": "Bringt an Waschpfanne und Schüttelsieb 20 % mehr Goldsplitter"},
	"trittsicher": {"name": "Standfest", "good": true, "opp": "tollpatsch", "desc": "Stolpert nie und steigt 30 % schneller über die Pyramidenstufen"},
	"unermuedlich": {"name": "Hellwach", "good": true, "opp": "traege", "desc": "Nickt viel seltener ein, schürt und pustet 10 % besser"},
	"gelehrig": {"name": "Wissbegierig", "good": true, "opp": "dickkopf", "desc": "Lernt bei jeder Arbeit und im Training 50 % schneller"},
	"spatz": {"name": "Genügsam", "good": true, "opp": "brotbauch", "desc": "Kommt mit halbem Lohn aus"},
	"brotbauch": {"name": "Vielfraß", "good": false, "opp": "spatz", "desc": "Will doppelten Lohn"},
	"traege": {"name": "Schlafmütze", "good": false, "opp": "unermuedlich", "desc": "Nickt oft ein, schürt und pustet 10 % schwächer"},
	"tollpatsch": {"name": "Stolperfuß", "good": false, "opp": "trittsicher", "desc": "Stolpert dreimal so oft und verschüttet dabei seine Ladung"},
	"dickkopf": {"name": "Begriffsstutzig", "good": false, "opp": "gelehrig", "desc": "Lernt nur halb so schnell"},
	"noergler": {"name": "Miesepeter", "good": false, "opp": "vorsaenger", "desc": "Jeder andere Shabti am selben Arbeitsplatz arbeitet 10 % schlechter"},
	"vergesslich": {"name": "Schusselig", "good": false, "desc": "Hält alle paar Minuten inne und arbeitet an Maschinen 8 % schlechter"},
	"wasserscheu": {"name": "Wasserscheu", "good": false, "desc": "Arbeitet an Strömungsrad, Schlammschöpfrad, Waschpfanne und Schüttelsieb 40 % schlechter und trägt ein Viertel weniger Lehm"},   # [V vG 0:34:36, Lehm-Menge A] (0.9.29)
	"kurze_beine": {"name": "Trippelschritt", "good": false, "opp": "flinke_fuesse", "desc": "Läuft 25 % langsamer, treibt Treträder und Strömungsrad 15 % schwächer an"},   # [V vG 1:32:03] (0.9.46)
	"schwindelkopf": {"name": "Schwindelkopf", "good": false, "desc": "Arbeitet nicht oberhalb der 3. Pyramidenschicht"},
	# 0.9.71: Wurfmaschinen [V vI 0:27:06 „Eye of Horus“, v3 0:30:06 „Gun-Shy“], Namen und Texte eigen
	"falkenauge": {"name": "Falkenauge", "good": true, "opp": "schreckhaft", "desc": "Lädt die Ziegelblide 25 % schneller nach"},
	"schreckhaft": {"name": "Schreckhaft", "good": false, "opp": "falkenauge", "desc": "Geht nicht an Wurfmaschinen – das Krachen ist ihm zu laut"},
	"goldglanz": {"name": "Blattgold", "good": true, "swap": true, "desc": "Nur durch einen Tausch beim Händler: arbeitet überall 20 % besser"},   # [B vR 0:40:36] (0.9.67), nie auf dem Markt
	"schwerer_bau": {"name": "Kräftiger Bau", "good": true, "desc": "Treibt Handkurbeln an und schleift am Schleifrad 10 % kräftiger; wiegt in den Armen wie zwei"},   # [V vG 1:14:55, Name und Text eigen] (0.9.53)   # Name [V v3 0:30:08, v5 0:30:42], Wirkung [A Webquelle] (0.9.49)
	# Spezialgebiete [A, Spielerwunsch 0.8.6]: jedes Marktangebot kann eine Sache besonders gut
	"lehmgraeber": {"name": "Lehmgräber", "good": true, "spec": true, "desc": "Schöpft Lehm und Ton 100 % schneller und läuft dabei 30 % flinker"},
	"krugtraeger": {"name": "Krugträger", "good": true, "spec": true, "desc": "Trägt 50 % mehr Lehm pro Gang"},
	"meistermaurer": {"name": "Meistermaurer", "good": true, "spec": true, "desc": "Trägt beim Bauen doppelt so viele Ziegel und setzt sie 50 % schneller"},
	"laufbursche": {"name": "Laufbursche", "good": true, "spec": true, "desc": "Läuft beim Schleppen und Bauen 40 % schneller"},
	"goldwaescher": {"name": "Goldwäscher", "good": true, "spec": true, "desc": "Siebt Gold 100 % schneller"},
	"meisterpolierer": {"name": "Meisterpolierer", "good": true, "spec": true, "desc": "Poliert 100 % schneller (Polierstein und Schleifrad)"},
	"kraftsportler": {"name": "Kraftsportler", "good": true, "spec": true, "desc": "Trainiert an Hantelbank und Laufband 100 % schneller"},
	"tretradlaeufer": {"name": "Tretradläufer", "good": true, "spec": true, "desc": "Dreht das Tretrad 50 % schneller"},
}
