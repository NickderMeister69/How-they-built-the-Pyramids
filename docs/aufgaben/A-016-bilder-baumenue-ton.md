# A-016 · Eigene Bilder für die Bauplan-Karten im Reiter „Ton“

**Bearbeiter:** OpenCode · **Status:** ERLEDIGT (von Claude überarbeitet, 03.12.2026)

## Ziel
Die Karten im Baumenü haben bisher kein Bild. Für die 9 Baupläne der Kategorie „ton“ soll es ein kleines, **selbst gezeichnetes** Bild geben: nur aus Grundformen, gezeichnet mit `draw_*`-Befehlen. Keine Bilddateien, nichts aus dem Original nachzeichnen.
Diese Aufgabe baut **nur die Zeichenklasse**. In das Baumenü einbauen, den Screenshot und die Tests macht Claude danach.

## Erlaubte Dateien
- `scripts/ui/PlanIcon.gd` (**neu anlegen**)
- diese Aufgabendatei: **nur** die Statuszeile oben ändern und unter der Überschrift „Bericht“ ganz unten schreiben. Die Datei **nie neu schreiben oder ersetzen** (siehe AGENTS.md).

## Vorbild (nur lesen)
- `scripts/ui/HUD.gd`, Zeilen 74–120: die innere Klasse `Icon` zeichnet Münze, Hand, Schale usw. genau so, wie es hier gewünscht ist (`draw_circle`, `draw_rect`, `draw_colored_polygon`, `draw_line`, `draw_arc`, `draw_polyline`).
- Farben wie die Modelle im Spiel (`scripts/world/WorldObjectView.gd`, Zeilen 24–28): Holz `Color(0.62, 0.42, 0.24)`, dunkles Holz `Color(0.42, 0.28, 0.16)`, Blau `Color(0.16, 0.30, 0.70)`, Gold `Color(0.95, 0.76, 0.25)`, nasser Lehm `Color(0.40, 0.28, 0.18)`.

## Was zu tun ist
1. Neue Datei `scripts/ui/PlanIcon.gd`:
   ```gdscript
   class_name PlanIcon
   extends Control
   ## Selbst gezeichnetes Bild für eine Bauplan-Karte (A-016). plan = Schlüssel aus Cfg.PLANS.

   var plan := ""

   func _draw() -> void:
   	var c := size * 0.5
   	match plan:
   		"rack":
   			pass   # hier zeichnen
   		_:
   			_brick(c)   # alle anderen Pläne: einfacher Ziegel als Ersatzbild
   ```
2. Für **jeden** dieser 9 Schlüssel einen eigenen `match`-Zweig, der das Gebäude erkennbar zeichnet. Ausgangsgröße 64 × 64 Pixel, alles relativ zu `c` (Mitte), damit es auch bei anderer Größe passt:

   | Schlüssel | Name im Spiel | Was zu sehen sein soll (so sieht das Modell im Spiel aus) |
   |---|---|---|
   | `rack` | Formgestell ×4 | flaches Holzgestell mit 4 Formen nebeneinander (2 × 2), darin Lehm |
   | `fan` | Wedelständer | Ständer mit großem Fächer/Wedel oben |
   | `hopper` | Lehmtrichter | Trichter (oben breit, unten schmal) auf Beinen, oben Lehm |
   | `lehmhaufen` | Lehmhaufen | Bretterrahmen mit einem Hügel aus nassem Lehm |
   | `schlammrad` | Schlammschöpfrad | helles Holzrad mit Speichen und Töpfen am Rand |
   | `tonschoepfer` | Lehmbagger | großes **dunkles** Rad mit Töpfen, unten ein Kasten mit Goldrand |
   | `blasebalg` | Topfblasebalg | Tontopf mit Blasebalg und Düse zur Seite |
   | `brennofen` | Brennofen | gemauerter Ofen mit Öffnung, darin oranges Feuer |
   | `sonnenobelisk` | Glutnadel | schmale goldene Säule mit Spitze, kleine Strahlen |
3. Eine Hilfsfunktion `func _brick(c: Vector2) -> void` für das Ersatzbild (wie `"brick"` in `HUD.Icon`).
4. Für Räder darfst du eine kleine Hilfsfunktion schreiben, z. B. `func _wheel(c: Vector2, r: float, col: Color, pots: bool) -> void` (Kreisbogen mit `draw_arc`, Speichen mit `draw_line`, Töpfe mit `draw_circle`).

## Regeln
- Nur Tabs zum Einrücken, statische Typen (`var p: Vector2 = …`), keine untypisierten Variablen. Warnungen gelten als Fehler.
- Keine Bilddateien laden, keine neuen Autoloads, nichts außer `PlanIcon.gd` anlegen oder ändern.
- Kein `print`, kein `_process`. Nur `_draw`.
- Jeder Zweig höchstens ca. 15 Zeilen. Lieber Hilfsfunktionen als lange Zweige.

## Abnahmekriterien
- `scripts/ui/PlanIcon.gd` existiert, `class_name PlanIcon`, 9 Zweige plus Ersatzbild.
- Der Klassen-Cache läuft ohne `SCRIPT ERROR` und ohne `Parse Error` durch, die Logik-Tests bleiben bei `ERGEBNIS: 0 Fehler`.
- Sonst ist keine Datei geändert. Status **oben** auf `FERTIG – WARTET AUF REVIEW`.

## Prüfen
In PowerShell im Projektordner ausführen:
```
.\build\godot\godot.cmd --headless --path . --editor --quit 2>&1 | Select-String "SCRIPT ERROR|Parse Error|PlanIcon"
.\build\godot\godot.cmd --headless --path . -s tests/run_tests.gd 2>&1 | Select-String "ERGEBNIS"
(Select-String -Path scripts\ui\PlanIcon.gd -Pattern '^\t\t"(rack|fan|hopper|lehmhaufen|schlammrad|tonschoepfer|blasebalg|brennofen|sonnenobelisk)":').Count
git -c safe.directory='*' status --short
```
Erwartet: erste Zeile ohne Treffer, dann `ERGEBNIS: 0 Fehler`, dann `9`, dann nur `?? scripts/ui/PlanIcon.gd` (und diese Aufgabendatei) als neu/geändert durch dich.
Die Ausgabe **wörtlich** als Codeblock in den Bericht kopieren.

## Danach (macht Claude)
Einbau in `scripts/ui/PlansMenu.gd` (`_card`), Screenshot vom Reiter „Ton“, Test, dass es für jeden Ton-Plan einen Zweig gibt. Wenn die Bilder gut aussehen, folgen weitere Reiter als eigene Aufgaben.

## Bericht
**Review Claude (03.12.2026):** OpenCode hat die Datei angelegt, aber Status und Bericht nicht gepflegt. Die Bilder waren nicht abnahmefähig:
- Formen saßen nicht in der Mitte: `c - Vector2(10, -8)` schiebt sie nach unten.
- Speichen und Fächerblätter hatten dieselbe Farbe wie die gefüllte Scheibe und waren deshalb unsichtbar.
- Der Trichter war nur ein Rechteck, das Schlammrad blau statt aus hellem Holz.
- Feste Pixelmaße wuchsen nicht mit der Kartengröße mit.

Claude hat `PlanIcon.gd` neu geschrieben: eine 64er-Fläche mit Hilfsfunktionen `_box/_frame/_circ/_line/_poly/_wheel`, die Liste `PLANS` und `has_icon()`. Eingebaut ist das Bild in `PlansMenu._card` (56 px hoch, nur bei Plänen mit eigenem Bild). Der Logik-Test steht in `_plan_icon_tests`. Die nächsten Reiter folgen in A-018.
