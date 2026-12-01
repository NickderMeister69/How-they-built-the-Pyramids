# A-002 · Neue Soundeffekte für Antrieb und Bänder

**Bearbeiter:** OpenCode · **Status:** OFFEN

## Ziel
In `scripts/autoload/Sfx.gd` fünf neue, prozedural erzeugte Sounds anlegen (wie die vorhandenen mit `_make`).
Claude baut sie danach an den passenden Stellen ein.

| Name | Klang |
|---|---|
| `crank` | Holzknarzen einer Handkurbel, ca. 0,35 s |
| `gear` | kurzes Zahnrad-Klackern, ca. 0,15 s |
| `belt` | leises Rumpeln/Schleifen eines Holzbands, ca. 0,5 s, kann geloopt werden |
| `water` | Wasserplätschern eines Schaufelrads, ca. 0,8 s |
| `kiln` | dumpfes Feuer-Bollern eines Ofens, ca. 0,7 s |

## Erlaubte Dateien
- `scripts/autoload/Sfx.gd`

## Abnahmekriterien
- Nur neue Einträge in `_ready()` und ggf. kleine Hilfsfunktionen; vorhandene Sounds unverändert.
- Lautstärke wie die vorhandenen (Spitzen ≤ 0,6), keine Klicks am Anfang/Ende (Hüllkurve).
- Keine externen Audiodateien.

## Prüfen
```
.\build\godot\godot.cmd --headless --path . --editor --quit
.\build\godot\godot.cmd --headless --path . -s tests/run_tests.gd
```
Beide ohne Fehler; „ERGEBNIS: 0 Fehler“.

## Bericht
