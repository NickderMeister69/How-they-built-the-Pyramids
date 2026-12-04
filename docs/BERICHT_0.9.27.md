# Bericht 0.9.27 – Netzwerktest mit der fertigen EXE, strengerer Build

## Was geändert wurde
- **Neu: `tools\exetest.ps1`.** Das Skript führt denselben Netzwerktest aus wie `nettest.ps1`, aber Host und Gast sind beide die gebaute `PyramidCoop.exe` (headless). Bisher lief der Test nur mit dem Godot-Editor. Jetzt ist auch das ausgelieferte Spiel geprüft. `tests/AutoTest.gd` liegt ohnehin in der EXE, weil nur `tests/run_tests.gd` vom Export ausgenommen ist.
- **`tools\build.ps1`** bricht jetzt mit „FEHLER“ und Code 1 ab, wenn
  - der Export einen Fehlercode liefert,
  - die EXE nicht neu geschrieben wurde,
  - oder ihre Dateiversion nicht zu `Cfg.GAME_VERSION` passt.
- Die Zeichenketten in den beiden Skripten sind ASCII. PowerShell 5.1 liest Dateien ohne BOM als ANSI, und ein Gedankenstrich hatte die Zeichenkette zerbrochen.

## Geprüft
- Logik 631/631.
- Build mit 0.9.27.0 läuft durch.
- EXE-Netzwerktest 194/194, Prüfsummen von Host und Gast gleich, `fails=0`.
- Der erste EXE-Lauf ergab 193/194. Ursache war eine falsche Test-Kennung im neuen Skript, kein Spielfehler.

## Offen
- Die EXE wurde nicht mit Fenster gespielt.
- Ein Beitritt über zwei echte Netzwerke ist weiterhin nicht geprüft.
