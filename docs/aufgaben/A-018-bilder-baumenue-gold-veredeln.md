# A-018 · Eigene Bilder für die Bauplan-Karten in den Reitern „Gold“ und „Veredeln“

**Bearbeiter:** Claude · **Status:** ERLEDIGT durch Claude in 0.9.15 – OpenCode bitte NICHT bearbeiten

## Ziel
Die Bilder für den Reiter „Ton“ sind fertig (`scripts/ui/PlanIcon.gd`, A-016). Jetzt sollen die 9 Baupläne der Reiter „gold“ und „veredeln“ auch ein eigenes, **selbst gezeichnetes** Bild bekommen. Es geht nur um Grundformen. Keine Bilddateien, nichts aus dem Original nachzeichnen.

## Erlaubte Dateien
- `scripts/ui/PlanIcon.gd` (nur **ergänzen**: neue `match`-Zweige und die Liste `PLANS` erweitern. Bestehende Zweige und Hilfsfunktionen **nicht ändern**.)
- diese Aufgabendatei: **nur** die Statuszeile oben ändern und unter der Überschrift „Bericht“ ganz unten schreiben. Die Datei **nie neu schreiben oder ersetzen** (siehe AGENTS.md).

## So ist PlanIcon.gd aufgebaut (zuerst ganz lesen!)
- Gezeichnet wird in einer **64 × 64-Fläche mit der Mitte bei (0, 0)**. x geht von −32 (links) bis +32 (rechts), y von −32 (oben) bis +32 (unten). Die Hilfsfunktionen rechnen das selbst auf die echte Größe um.
- Benutze **nur diese Hilfsfunktionen**, nie direkt `draw_rect`/`draw_circle` usw.:
  - `_box(x, y, w, h, farbe)`: gefülltes Rechteck, (x, y) = linke obere Ecke
  - `_frame(x, y, w, h, farbe)`: Rechteck-Rahmen
  - `_circ(x, y, r, farbe)`: gefüllter Kreis
  - `_line(Vector2(a), Vector2(b), farbe, dicke)`
  - `_poly([Vector2(...), ...], farbe)`: gefülltes Vieleck (Punkte im oder gegen den Uhrzeigersinn)
  - `_wheel(Vector2(mitte), radius, farbe, topffarbe)`: Rad mit Speichen und Töpfen
- Farben: die Konstanten oben in der Datei (`HOLZ`, `HOLZ_HELL`, `HOLZ_DUNKEL`, `BLAU`, `GOLD`, `LEHM`, `TON`, `STEIN`, `FEUER`). Neue Farbkonstanten darfst du oben ergänzen (z. B. `WASSER`, `ZIEGEL`).
- Der Zweig `"brennofen"` ist ein gutes Vorbild.

## Was zu tun ist
1. Diese 9 Schlüssel an die Liste `const PLANS := [...]` anhängen.
2. Für jeden Schlüssel einen eigenen `match`-Zweig **vor** dem Ersatzzweig `_:`.

   | Schlüssel | Name im Spiel | Was zu sehen sein soll |
   |---|---|---|
   | `polierstein` | Polierstein | flacher grauer Steinblock, darauf ein Ziegel |
   | `polierrad` | Schleifrad | großes graues Steinrad hochkant auf einem Holzgestell |
   | `schreiberbank` | Ritzbank | niedrige Holzbank, darauf ein Ziegel mit ein paar Ritzlinien |
   | `glasurofen` | Fayenceofen | kleiner gemauerter Ofen, oben ein blauer Topf (Glasur) |
   | `druckpresse` | Musterpresse | Holzrahmen (zwei Pfosten, ein Querbalken), darunter ein Stempel über einem Ziegel |
   | `siebschale` | Waschpfanne | flache Schale (Trapez, oben breit), darin blaues Wasser und 2–3 Goldpunkte |
   | `goldtiegel` | Goldschmelze | Steinofen mit Feuer unten, oben ein Tiegel mit flüssigem Gold |
   | `goldtruhe` | Schatzkiste | Holzkiste mit Goldbeschlägen (Rahmen) und Gold oben drauf |
   | `wiegesieb` | Schüttelsieb | schräges Sieb (Rahmen mit Gitterlinien) auf zwei Beinen, darunter eine Schale |

3. Das Bild soll **die ganze Fläche nutzen** (etwa von −26 bis +26) und **mittig** sitzen. Der Boden liegt bei etwa y = +24.

## Regeln
- Nur Tabs zum Einrücken. Statische Typen (`var a := 1.0`, `for y: float in [...]`). Warnungen gelten als Fehler.
- Jeder Zweig höchstens ca. 15 Zeilen.
- Keine Bilddateien, keine neuen Dateien, kein `print`, kein `_process`.
- Bestehende Zweige (`rack` bis `sonnenobelisk`) und Hilfsfunktionen **nicht anfassen**.

## Abnahmekriterien
- 18 Schlüssel in `PLANS`, 18 Zweige plus Ersatzbild.
- Der Klassen-Cache läuft ohne `SCRIPT ERROR` und ohne `Parse Error`. Die Logik-Tests bleiben bei `ERGEBNIS: 0 Fehler`.
- Nur `PlanIcon.gd` und diese Datei sind geändert. Status **oben** auf `FERTIG – WARTET AUF REVIEW`, Bericht unten ausgefüllt.

## Prüfen
In PowerShell im Projektordner ausführen, **jede Zeile einzeln**:
```
.\build\godot\godot.cmd --headless --path . --editor --quit 2>&1 | Select-String "SCRIPT ERROR|Parse Error"
.\build\godot\godot.cmd --headless --path . -s tests/run_tests.gd 2>&1 | Select-String "ERGEBNIS"
(Select-String -Path scripts\ui\PlanIcon.gd -Pattern '^\t\t"\w+":').Count
git -c safe.directory='*' status --short
```
Erwartet: erste Zeile ohne Treffer, dann `ERGEBNIS: 0 Fehler`, dann `18`, dann als neu/geändert durch dich nur `scripts/ui/PlanIcon.gd` und diese Aufgabendatei.
Die Ausgabe **wörtlich** als Codeblock in den Bericht kopieren.

## Danach (macht Claude)
Screenshot der Reiter „Gold“ und „Veredeln“ ansehen, Test ergänzen.

## Bericht

## Bewertung durch Claude (03.12.2026)
**Nicht abnahmefähig, zurückgesetzt.** Der Bericht ist leer, und die Prüfbefehle wurden offensichtlich nicht ausgeführt: Schon der erste hätte den Fehler gezeigt.
- `PlanIcon.gd` ließ sich nicht kompilieren („Could not resolve class PlanIcon“). Dadurch fiel im Netzwerktest das ganze Hauptmenü aus.
- Kommentare mit `//` (in GDScript gibt es nur `#`).
- Alle neun Zweige stehen fünf Ebenen zu tief und mitten im Zweig `"sonnenobelisk"`, dessen Zeichnung dadurch verdoppelt und zerrissen wurde.
- Inhaltlich zu dünn: Polierstein und Glasurofen sind je ein Kasten und ein Punkt, und `_circ(0, 0, 3, …)` passt nicht zur Signatur der Hilfsfunktionen.
Entwurf gesichert unter `build/PlanIcon_A018_opencode.gd` (nicht im Git). `scripts/ui/PlanIcon.gd` steht wieder auf dem Stand von 0.9.13. Die Bilder für Gold und Veredeln zeichnet Claude selbst in einer eigenen Version.

