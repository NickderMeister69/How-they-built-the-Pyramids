# A-003 · Schöneres Modell: Ziegelkiste und Formenregal

**Bearbeiter:** Claude (übernommen) · **Status:** ABGENOMMEN

## Ziel
Die Modelle der Ziegelkiste (`_build_crate`) und des Formenregals ×4 (`_build_rack`) in
`scripts/world/WorldObjectView.gd` detaillierter machen – näher am Original (Holzlatten, sichtbare Bretter,
Metall-/Seilbeschläge, Formen als Holzrahmen mit Lehmfüllung). Nur Optik, keine Logik.

## Erlaubte Dateien
- `scripts/world/WorldObjectView.gd` – **nur** die Funktionen `_build_crate()` und `_build_rack()`

## Wichtig (sonst geht das Spiel kaputt)
- Die Namen/Variablen, die `apply()` und `_process()` benutzen, müssen erhalten bleiben
  (z. B. `_fills`, `_stack_root`, die Anzahl und Reihenfolge der Formen-Füllungen).
- Die Kollision (`_collider(...)`) in Größe und Lage nicht verändern.
- Materialien nur über `_part(...)`, `_cyl(...)` bzw. `WorldBuilder.mat(...)`.
- Gesamt höchstens ~40 Einzelteile pro Modell (Leistung).

## Prüfen
```
.\build\godot\godot.cmd --headless --path . --editor --quit
.\build\godot\godot.cmd --headless --path . -s tests/run_tests.gd
```
Dann im Spiel ansehen (Lager am Start). Claude macht zur Abnahme Screenshots.

## Bericht

## Bericht (Claude)
- Formenregal ×4 wie im Original [V v3 10:50]:
  - Vier hohe, oben offene Holzformen mit Eckpfosten.
  - Je Form ein helles Band außen und ein Seilgriff.
  - Das Ganze steht auf drei dunklen Kufen.
  - Die Lehmfüllung wächst von unten nach oben.
- Ziegelkiste:
  - Offene Bretterkiste auf Kufen mit Querlatten und Seilgriffen an den Stirnseiten.
  - Bis zu 9 Ziegel sind sichtbar, im richtigen Material.
- Kollision unverändert. Logiktests 158/158 bestanden, Screenshot geprüft.

