# Bericht 0.9.25 – Modellvorschau beim Bauen mit dem Hammer

Auftrag: weiter mit den offenen Aufgaben, alles automatisch. Erledigt ist der offene Punkt aus Bericht 0.9.24: Beim Bauen mit dem Hammer war die Vorschau noch ein Kasten.

## Umsetzung
- `WorldState.new_object_data(type, pos, rot, t, starter)` (statisch) erzeugt die Startwerte eines Gebäudes ohne Spielzustand. `add_object` benutzt sie jetzt selbst, damit Vorschau und echtes Gebäude nicht auseinanderlaufen.
- `PlayerInteraction._update_build_ghost`: Statt des Kastens zeigt die Vorschau das echte Modell (`_show_model_ghost` aus 0.9.24).
  - Blau heißt „hier baubar“ (Farbe wie bisher beim Bauen, grün bleibt fürs Tragen).
  - Rot heißt blockiert oder zu wenig Münzen.
  - Gerüstdecks behalten den flachen Kasten.
- `PlayerInteraction.ghost_shown()`: Der Linksklick baut nur, wenn eine Vorschau sichtbar ist (vorher wurde nur der Kasten abgefragt).
- Screenshot-Optionen `--plan <id>` (mit `--tool 3`) und `--coins N`.
- Version 0.9.25. Protokoll 39 und Spielstand-Version 8 bleiben, weil sich nur die Anzeige geändert hat.

## Tests
- Logik 627/627. `_ghost0924_tests` prüft jetzt auch, dass `new_object_data` für 7 Typen genau das liefert, was `add_object` speichert.
- Netzwerk 194/194, Prüfsummen gleich (2446115830), fails=0.
- Screenshots angesehen: `build\shots\hammer025.png` zeigt das Schleifrad rot (2 Münzen, zu teuer). `build\shots\hammer025b.png` zeigt es mit 5.000 Münzen auf freiem Sand blau.
  - Beim ersten Versuch fehlte die Vorschau ganz: Das Bild wurde aufgenommen, bevor der Zielstrahl lief. Der Hook wartet jetzt 0,5 s; im Spiel selbst gab es kein Problem.
- EXE 0.9.25.0 gebaut.

## Offen
- Beine der Figur in der Prunksänfte (Third Person) ragen durch das Modell.
- Die übrigen Punkte warten auf die Videoauswertung (`docs/PLAN_VIDEOAUSWERTUNG.md`, nächste Woche).
