# Data Model: Shabti-Arbeitshaltung am Polierstein

Keine neuen Daten im Spielstand oder im Netzwerk. Die Darstellung liest nur vorhandene Felder.

## Shabti (vom Host verteilt, unverändert)

| Feld | Bedeutung für die Darstellung |
|---|---|
| `sit` | sitzt am festen Platz → Podesthöhe, Schrubber sichtbar, Kopf-Ausrichtung aktiv |
| `face` | Blickrichtung zur Maschine (Gierwinkel) |
| `act` | `"scrub"` nur solange er wirklich poliert (`ShabtiSim`, Zeile mit `sh.act = "scrub"`) |
| `pose` | `nap`/`think`/`trip` – im Sitzen gilt der Bodenausgleich auch hier |
| `pos`, `carried_by`, `strike` | wie bisher |

## Abgeleitete Darstellungswerte (nur in `ShabtiView`, nicht gespeichert)

| Wert | Regel |
|---|---|
| Körperneigung | `work_motion("scrub", t).x` ∈ [0,19; 0,33] rad |
| Sitzhub | weich zu `Cfg.WORK_SEAT_H` (sitzt) bzw. 0, 0,86 m je 0,4 s |
| Bodenausgleich | `0,22 · sqrt(sin²(rx) + sin²(rz))`, nur im Sitzen |
| Kopfneigung | `atan2(Kopfhöhe − Ziegelmitte, Abstand) − Körperneigung`, nur im Sitzen |
| Klotzlage | Vorderkante 0,895 m vor dem Sitz, seitlich ± 0,08 m |

## Holzpodest (Modell in `WorldObjectView`)

Je Platz aus `Cfg.WORK_SPOTS.polierstein`; Sitzfläche `Cfg.WORK_SEAT_H`; zweiter Platz sichtbar erst ab
Mannschaft 2 (wie bisher über `_mats`); Bodenfelder unverändert (`WorldState`, `WORK_SEATED`).
