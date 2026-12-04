# Bericht 0.9.24 – Durchscheinendes Modell beim Tragen

Auftrag: weiter mit den offenen Aufgaben, alles automatisch. Erledigt ist ein Punkt aus „Bekannte Probleme“ in `DEVELOPMENT_STATUS.md` (Bericht 0.9.5): Beim Tragen eines Gebäudes war die Vorschau ein Kasten, im Original ist sie das durchscheinende Modell [V v5 0:21:29, „Vorschau grün/rot“ in FEATURE_MATRIX].

## Umsetzung
- `WorldObjectView.ghost(parent, d, world, mat)`: baut das echte Modell des getragenen Objekts in Originalgröße.
- `WorldBuilder.ghostify` gibt allen Teilen ein gemeinsames Glas-Material und schaltet Kollision (sonst träfe der Zielstrahl die Vorschau), Schatten und Schrift ab.
- `PlayerInteraction._update_carry_ghost`: Gezeigt wird das Modell, grün an freien und rot an blockierten Plätzen, mit der eingestellten Drehung. Es wird nur neu gebaut, wenn sich Typ oder Flaschenzahl ändern.
  - Gerüstdecks behalten den flachen Kasten, weil ihre Lage über der Stufe anders berechnet wird.
  - Schaut man beim Tragen einer Kiste einen Freund an, verschwindet die Vorschau wie bisher.
- Screenshot-Option `--carry <typ>`.
- Version 0.9.24. Protokoll 39 und Spielstand-Version 8 bleiben, weil sich nur die Anzeige geändert hat.

## Tests
- Logik 625/625 (neu `_ghost0924_tests`, 4 Prüfungen). Der erste Versuch scheiterte am Laden der Tests, weil unter `-s` die Autoloads fehlen und `WorldObjectView` sie braucht. Die Hilfsfunktion liegt deshalb in `WorldBuilder`.
- Netzwerk 194/194, Prüfsummen gleich (1243375376), fails=0.
- Screenshot `build\shots\tragen024.png` angesehen: Das Schleifrad steht grün durchscheinend am Zielort.
- EXE 0.9.24.0 gebaut.

## Offen
- Beim Bauen mit dem Hammer ist die Vorschau weiter ein Kasten. Dafür müsste ein Objekt-Datensatz ohne Spielzustand entstehen; das ist für später notiert.
