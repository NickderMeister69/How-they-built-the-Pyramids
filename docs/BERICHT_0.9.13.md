# Bericht zur Version 0.9.13 – Eigene Bilder im Baumenü (Ton und Formen), Straßenband geprüft

Datum: 03.12.2026 · Bearbeiter: Claude Code (Opus 5.5) · Vorher: 0.9.12 (`8df3d89`)

## 1. Auftrag (von Nick, 03.12.2026)
- Liste vom 03.12., Punkt 2: Straßenband und Formen auf Bändern.
- Punkt 6: eigene, passende Bilder im Baumenü (selbst gezeichnet, keine Originalbilder).
- Nach /clear: „opencode ist fertig, lies die Übergabe“. A-016 prüfen und einbauen, OpenCode eine neue Aufgabe geben. Der Abschluss als Version war Claudes Entscheidung („ja wie du meinst“).

## 2. Was gemacht wurde

### 2.1 Straßenband und Formen auf Bändern (nur Doku, schon vor /clear)
- Ein Straßenband gibt es im Original nicht. Der Bänder-Reiter hat nur 5 Karten [V vI 1:00:11].
- Formen auf Bändern sind nur durch einen Kartentext belegt und in keiner Szene zu sehen. Deshalb zurückgestellt.
- Eingetragen in `DEVELOPMENT_STATUS.md` (offene Aufgabe 1, Bekannte Probleme) und `docs/REFERENZ_VIDEOS.md` (Abschnitt „Formen und Bänder“).

### 2.2 Bilder auf den Bauplan-Karten (A-016)
- **Prüfung des OpenCode-Ergebnisses:** Die Datei ließ sich laden, und die Tests liefen durch. Abnahmefähig war sie trotzdem nicht:
  - Status und Bericht in der Aufgabendatei fehlten.
  - Rechtecke wie `Rect2(c - Vector2(10, -8), …)` lagen unter der Mitte.
  - Speichen und Fächerblätter hatten dieselbe Farbe wie die gefüllte Scheibe darunter und waren deshalb unsichtbar.
  - Der Trichter war ein Rechteck, das Schlammrad blau statt aus hellem Holz.
  - Feste Pixelmaße wuchsen nicht mit der Kartengröße.
- **Neu geschrieben** (`scripts/ui/PlanIcon.gd`):
  - Gezeichnet wird in einer 64er-Fläche mit der Mitte bei (0, 0). Die Hilfsfunktionen `_box`, `_frame`, `_circ`, `_line`, `_poly` und `_wheel` rechnen auf die echte Größe um.
  - `PLANS` listet die Pläne mit eigenem Bild, `has_icon(id)` fragt sie ab.
  - Die 9 Zeichnungen: Formgestell, Wedelständer, Lehmtrichter, Lehmhaufen, Schlammschöpfrad (helles Holz), Lehmbagger (dunkles Rad, Kasten mit Goldrand), Topfblasebalg, Brennofen (Stein, Feuer) und Glutnadel.
  - Farben wie bei den Modellen im Spiel. Alles aus Grundformen, nichts nachgezeichnet.
- **Einbau** in `PlansMenu._card`: Das Bild sitzt zwischen Name und Kurztext, ist 56 px hoch und erscheint nur bei `has_icon`. Es fängt keine Maus ab, der Text unten bleibt erhalten. Die Kartenhöhe 220 reicht, im Screenshot wird nichts abgeschnitten.
- **Test** `_plan_icon_tests` in `tests/run_tests.gd` (3 Prüfungen).

### 2.3 Werkzeuge und Abläufe
- `tools\frames.ps1` (vor /clear) erzeugt Standbilder und Kontaktbögen. Der Agent `video-auswertung` benutzt es.
- `tools\test.ps1` gibt jetzt `ZAEHLUNG: PASS=… FAIL=… SCRIPT_ERROR=…` aus. Damit fällt ein Kompilierfehler auf, und die Zahl für die Commit-Zeile steht gleich da.
- **Rückfragen bei Befehlen:** `powershell -ExecutionPolicy Bypass -File …` wird trotz der Freigabe `PowerShell(powershell *)` jedes Mal abgefragt. `.\tools\test.ps1` direkt lief ohne Rückfrage. Claude ruft die Skripte deshalb jetzt direkt auf. Die Freigaben selbst zu ändern, hat das System Claude verboten; Nick hat die Zeilen selbst eingetragen.
- **OpenCode:** A-018 ist neu (Bilder für die Reiter „Gold“ und „Veredeln“). Sie ist genauer gefasst als A-016: vorhandene Hilfsfunktionen benutzen, feste Koordinaten, Prüfbefehle einzeln. A-017 ist weiter offen.

## 3. Versionsnummern
- `GAME_VERSION` 0.9.13, `NET_PROTOCOL` 29, `export_presets.cfg` 0.9.13.0. `SAVE_VERSION` bleibt 8.
- Spielerdoku mit `tools\docs.ps1` neu erzeugt.

## 4. Tests
| Test | Ergebnis |
|---|---|
| Logik | 495/495, Ladeprüfung 0 Fehler, kein `SCRIPT ERROR` |
| Netzwerk | 178/178, Prüfsummen identisch (3544427191), `fails=0` |
| Screenshot | `build\shots\bilder_ton.png` angesehen: 8 Karten mit Bild, mittig, gleich groß |

## 5. Offen und unsicher
- Die Bilder sind eher klein. Ob Nick sie größer will, ist offen.
- Die Glutnadel-Zeichnung ist im Baumenü nicht zu sehen (gibt es nur beim Händler). Sie lässt sich nur über den Code prüfen.
- Die übrigen Reiter haben noch keine Bilder (offene Aufgabe 17).
- Folgepreise (Aufgabe 12) sind weiter offen, die nächste Videoauswertung steht aus.
- Die EXE ist neu gebaut (`PyramidCoop.exe`, Dateiversion 0.9.13.0). Unter Windows gestartet hat sie niemand.
