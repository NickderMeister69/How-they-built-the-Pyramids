# Bericht zur Version 0.9.4 – Baugerüste, „Shabti“ statt „Schabti“

Verfasst von Claude Code (Sitzung in VS Code, 02.12.2026) zur Kontrolle durch eine zweite Prüfung.
Nichts ist committet; Grundlage ist `git diff` gegen `652f188` (v0.9.3).

## 1. Auftrag (von Nick)
1. „Lies docs/UEBERGABE.md und mach weiter“ → nächster Schritt laut Übergabe: Gerüstplattform (40), Breite Gerüstplattform (70), Schlittenaufzug, Werte aus den Videos.
2. Mitten in der Arbeit: „Stell den Namen um von Schabti auf Shabti“ und „Änder den Marktnamen bitte auch“.

## 2. Videoauswertung
- Ein Hilfsagent hat Kontaktbögen mit eingebrannter Zeit erzeugt (`build/video_frames/<kürzel>_ts/`, alle 18 s) und Treffer als Einzelbilder gespeichert (`build/video_frames/treffer/`). Die wichtigsten Bilder habe ich selbst angesehen: vS 1:04:49 (Bauplan-Seite mit allen Preisen), vS 1:04:14 (Bau, danach 43), vS 1:20:34 (Seitenansicht), vS 1:16:05 (Band auf dem Deck), v5 3:03:11 und 3:06:00 (Abriss-Hinweise).
- Ergebnis und Fundstellen stehen neu in `docs/REFERENZ_VIDEOS.md` (Abschnitt „Gerüstplattformen und Schlittenaufzug“), auch die nicht durchgesehenen Abschnitte.
- **Preisformel belegt:** 40 → 43 und 70·1,08⁹ = 140 → 151; alle 14 abgelesenen Erstattungen (+38 … +1.117) passen genau zu round(70·1,08ⁿ) ÷ 2 (ganzzahlig). Probe per Skript; die Rechnung steht als Logik-Test in `_deck_tests`.
- **Schlittenaufzug:** nur die Karte (200 Münzen) gefunden, keine Benutzung. Deshalb nicht gebaut (siehe 5.).

## 3. Was gemacht wurde

### 3.1 Baugerüste
- `scripts/core/Cfg.gd`: `DECK_SIZE` (2×2 / 4×2 [B]), `DECK_PRICE_MULT := 1.08` [V], Pläne `geruest` („Baugerüst“, 40) und `geruest_breit` („Breites Baugerüst“, 70) mit Feld `mult`, eigene Namen und Texte. `plan_price` rechnet bei `mult` round(cost·multⁿ), sonst wie bisher cost + step·n.
- `scripts/core/WorldState.gd`:
  - `decks` (Deckfeld → Objekt) und `deck_anchors` (tragende Pyramidenzelle → Objekt) als abgeleitete Caches in `rebuild_caches`. Deckfelder kommen **nicht** in `obj_tiles`, damit Bänder und Gebäude darauf dürfen.
  - `deck_tiles` (Reihen nach außen = Blickrichtung, Spalten nach `left_of`), `deck_check` (Stufe ≥ 1; jedes Feld außerhalb der Schicht darunter; innere Reihe auf ganzer Länge an gesetzten Ziegeln; nichts auf/unter dem Deck), `deck_place` (Zielpunkt → Lage; probiert Versätze entlang der Kante, mittig zuerst), `deck_aim` (Treffer auf Oberseite → leicht darüber, auf Wand → Oberkante der Stufe dahinter), `deck_outward`, `deck_center_local`, `deck_busy` (Band/Welle, Gebäude, lose Ziegel).
  - `ramp_ok` nutzt `BeltSim.has_floor`; `can_chisel` lehnt tragende Kantenziegel ab.
- `scripts/core/BeltSim.gd`: neue `has_floor(ws, i, j, lvl)` (Erdboden, Ziegel darunter oder Deck). Bänder (`check_tile`) und Wellen (`PowerSim.check_tile`) nutzen sie.
- `scripts/world/World.gd`: `req_build` bestimmt die Lage serverseitig mit `deck_place` aus dem Zielpunkt (Client-Werte nur als Zielpunkt). `placement_free`: Stützprüfung über `has_floor`; Gebäude, die (teils) auf einem Deck stehen, dürfen auf die Pyramide; Gerüste zählen nicht beim Abstandstest. `req_sell`: Gerüst nur leer (`deck_busy`) und ohne Spieler darauf (`_deck_has_player`, Positionen der Spielerknoten auf dem Server).
- `scripts/world/WorldObjectView.gd`: `_build_deck` (Deck + Kollision, Balken, Pfosten bis zur nächsten Fläche via `_deck_drop`, X-Streben, Geländer ohne Kollision), Tooltip zeigt, was noch auf dem Deck steht.
- `scripts/player/PlayerInteraction.gd`: Vorschau in Deckgröße über `_update_deck_ghost`; sie rechnet mit derselben `deck_place` wie der Server und zeigt den Ablehnungsgrund im Tooltip.

### 3.2 Shabti statt Schabti
- Alle Spieltexte und Kommentare in `scripts/` und `tests/`: „Schabti“ → „Shabti“, „SCHABTI“ → „SHABTI“ (Schild am Stand, Menü-Überschriften SHABTI-MARKT/SHABTI-PROFIL, Meldungen, Hilfe, Übersicht). Ebenso in `README.md`, `docs/SHABTI.md`, `DEVELOPMENT_STATUS.md`, `TESTING.md`.
- Bewusst **nicht** geändert: die interne Kennung `schabti_markt` (steht in Spielständen) und `docs/REFERENZ_VIDEOS.md` (beschreibt das Original) sowie abgeschlossene OpenCode-Aufgaben in `docs/aufgaben/`.

### 3.3 Tests, Version, Doku
- `tests/run_tests.gd`: `_deck_tests()` (25 Prüfungen).
- `tests/AutoTest.gd`: `_deck_run()` nach `_crown_run` (alle Schichten fertig): bauen, Lage, draufstehen, Ventilator aufs Deck, Abriss abgelehnt mit Gebäude und mit Spieler darauf, zweites Gerüst 43, breites Gerüst, Aufräumen.
- `tests/Screenshot.gd`: Hook `--decks` (mit `--demo 7300`).
- `GAME_VERSION` 0.9.4, `NET_PROTOCOL` 20, `export_presets.cfg` 0.9.4.0; `SAVE_VERSION` unverändert.
- **Testumgebung:** `Settings.persist` (neu); `Main.gd` setzt es bei `--name`, `--autotest` oder `--shot` auf false, `save_settings()` tut dann nichts. Grund: Der Testgast hat `name="Gast"` in Nicks echte `settings.cfg` geschrieben (über den Abgleich des Tutorial-Fortschritts). Danach hieß der Host „Gast“ und der Gast „Gast2“, und drei alte Prüfungen in `_fun_run`, die fest nach „Gast“ fragten, schlugen fehl (Trommel, Polonaise, Garderobe). Die drei Prüfungen nutzen jetzt `world.my_name()`.
- Doku: `DEVELOPMENT_STATUS.md`, `TESTING.md`, `docs/FEATURE_MATRIX.md`, `docs/REFERENZ_VIDEOS.md`, Hilfe in `SettingsMenu.gd`, `docs/UEBERGABE.md`.

## 4. Testergebnisse
| Test | Ergebnis |
|---|---|
| Ladeprüfung | 0 Fehler (die Meldung „Parse JSON failed“ kam schon vor 0.9.4) |
| Logik-Tests | 316/316 PASS (vorher 291) |
| Netzwerktest | 124/124 Client (vorher 114), HOST_HASH = CLIENT_HASH = 3220905018, `fails=0`. Figur steht auf dem Deck (Abweichung < 0,4 m) |
| Screenshot | `docs/screenshots/v094_geruest.png` |
| EXE | gebaut 02.12.2026 15:34 (112.390.536 Byte), startet headless mit Exitcode 0 |

Verlauf der Netzwerktests: 1. Lauf 122/123 (eigener Testfehler: Abriss aus 25 m, Server erlaubt 10 m → Test geht jetzt jeweils daneben). 2. und 3. Lauf 121/124: die drei „Gast“-Prüfungen (siehe 3.3). 4. Lauf nach der Korrektur 124/124.

## 4a. Probleme unterwegs
1. `tools\test.ps1` meldet „ERGEBNIS: 0 Fehler“ auch dann, wenn ein Skript nicht kompiliert (ein Typfehler in `WorldObjectView.gd` fiel nur über die SCRIPT-ERROR-Zeilen auf). Ich habe deshalb zusätzlich PASS/FAIL gezählt.
2. Ein Screenshot-Lauf parallel zum Netzwerktest hängt (gleicher Port 24680). Ich habe ihn beendet und allein wiederholt.
3. Zielen auf eine Stufenwand traf zuerst die tiefere Stufe (das Feld vor der Wand ist selbst eine Stufenoberseite) → `deck_aim` setzt bei Wandtreffern auf die Oberkante der Stufe dahinter.

## 5. Nicht gemacht / offen
- **Schlittenaufzug** nicht gebaut: Ohne Videoszene wären Aussehen, Bedienung und Tempo erfunden, und er setzt laut Karte das Verschieben von Gebäuden voraus („dich und ein Gebäude“), das uns noch fehlt. Vorschlag für 0.9.5: Verschieben (E halten, [V] im Tooltip) und danach der Aufzug mit [A]-Werten. Nick entscheidet.
- `docs/BAUPLAENE.md` (OpenCode) kennt die Gerüste noch nicht → als nächste OpenCode-Aufgabe vormerken.
- Gerüstgröße nur [B] grob; Geländer ohne Kollision; von Hand (Tastatur/Maus) nicht gespielt – headless geprüft sind Lage, Kollision (Figur steht auf dem Deck), Bauen/Abreißen übers Netz.
- Offene Frage aus der Preisformel: Gilt ×1,08 auch für andere Baupläne? (neue offene Aufgabe 12)
