class_name Cfg
## Zentrale Spielkonstanten.
## Werte mit "[A]" sind Annahmen (im Original nicht verifiziert) – siehe docs/FEATURE_MATRIX.md.
## Werte mit "[B]" sind aus Quellen zum Original belegt.

const GAME_VERSION := "0.1.0"
const SAVE_VERSION := 1
const NET_PROTOCOL := 1

# --- Pyramide -----------------------------------------------------------
const LAYERS_CLASSIC := 26          # [B] 26 Ebenen, 23.426 Ziegel (51x51 ... 1x1)
const LAYERS_GRAND := 43            # [B] Grand Pyramid: 105.995 Ziegel
const BRICK := 1.25                 # [A] Kantenlänge eines Ziegels in Metern
const PYRAMID_CENTER := Vector3(0, 0, 0)

# --- Materialien --------------------------------------------------------
const MAT_NONE := 0
const MAT_PLAIN := 1                # Lehmziegel
const MAT_POLISHED := 2
const MAT_GLAZED := 3
const MAT_GOLD := 4
const MAT_COIN_MULT := {1: 1, 2: 2, 3: 5, 4: 30}   # [B] Münzen = Ebenenwert x Material
const MAT_COLORS := {
	1: Color(0.80, 0.62, 0.40),
	2: Color(0.88, 0.74, 0.52),
	3: Color(0.35, 0.62, 0.78),
	4: Color(1.0, 0.80, 0.25),
}

# --- Lehm und Formen ----------------------------------------------------
const MOLD_CLAY_G := 600            # [B] Starter-Lehmform braucht 600 g
const BOWL_CAP_G := 600             # [A] Fassungsvermögen der Lehmschale
const SCOOP_G := 200                # [A] Menge pro Schöpfvorgang
const SCOOP_COOLDOWN := 0.35        # [A]
const DRY_TIME := 20.0              # [A] Trocknungszeit in Sekunden (Basis)
const FAN_DRY_BONUS := 0.75         # [A] +75 % Trocknungsgeschwindigkeit je Ventilator
const FAN_RANGE := 4.5              # [A]
const HOPPER_CAP_G := 40000         # [B] Lehmtrichter 40 kg
const HOPPER_RANGE := 3.5           # [B] Reichweite 3,5 m
const HOPPER_FEED_G_PER_S := 300.0  # [A]
const CRATE_CAP := 20               # [A] Ziegel pro Kiste

# --- Spieler ------------------------------------------------------------
const REACH := 4.5
const SERVER_REACH_TOLERANCE := 3.0
const WALK_SPEED := 5.0             # [A]
const SPRINT_MULT := 1.5            # [A]
const JUMP_VELOCITY := 6.8          # reicht, um eine Ziegelstufe zu erklimmen
const GRAVITY := 16.0
const BASE_STACK := 4               # [A] Ziegel pro Stapel (Start)
const STACK_PER_STRENGTH := 2       # [A]
const SPEED_PER_LEVEL := 0.10       # [A]
const MAX_TRAINING_LEVEL := 10      # [A]
const THROW_SPEED := 13.0           # [A]

# --- Shop / Baupläne ------------------------------------------------------
## tab: 0 = Produktion, 1 = Logistik, 2 = Dekoration/Sonstiges
## unlock: platzierte Ziegel, ab denen der Plan verfügbar ist
const PLANS := {
	"mold":   {"name": "Lehmform",         "cost": 25,  "step": 5,  "unlock": 0,   "tab": 0, "desc": "Füll 600 g Lehm ein und lass einen Ziegel trocknen."},
	"fan":    {"name": "Standventilator",  "cost": 150, "step": 50, "unlock": 50,  "tab": 0, "desc": "Beschleunigt das Trocknen von Formen vor ihm."},
	"hopper": {"name": "Lehmtrichter",     "cost": 400, "step": 150, "unlock": 300, "tab": 0, "desc": "Speichert 40 kg Lehm und füllt Formen im Umkreis von 3,5 m."},
	"crate":  {"name": "Kiste",            "cost": 40,  "step": 10, "unlock": 0,   "tab": 1, "desc": "Lagert bis zu 20 Ziegel."},
}
const PLAN_TABS := ["Produktion", "Logistik"]
const SELL_FULL_REFUND_S := 60.0    # [B] Verkauf innerhalb 60 s: 100 %, danach 50 %

static func training_cost(level: int) -> int:
	# [A] Kosten für die nächste Trainingsstufe
	return int(30 * pow(1.8, level))

static func stack_capacity(strength: int) -> int:
	return BASE_STACK + STACK_PER_STRENGTH * strength

static func plan_price(plan_id: String, owned: int) -> int:
	var p: Dictionary = PLANS[plan_id]
	return int(p.cost) + int(p.step) * owned
