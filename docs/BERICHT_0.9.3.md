# Bericht zur Version 0.9.3 – Steinrampe, neue Sounds, Lautstärke-Regler

Verfasst von Claude Code (Sitzung `1cc640f7-db0e-4984-a117-2edbfe8a7988`, 02.12.2026) zur Kontrolle durch eine zweite Prüfung.
Nichts ist committet; Grundlage ist `git diff` gegen `289a7f9` (v0.9.2).

## 1. Auftrag (von Nick)
1. „Geh die Liste nach und nach durch“ (offene Aufgaben in `DEVELOPMENT_STATUS.md`) → Punkt 7, erste Karte: **Steinrampe**.
2. Mitten in der Arbeit: „Bau andere Sounds ein, das ist ja schrecklich, und mach, dass man die Sounds leiser stellen bzw. ganz ausschalten kann.“
3. „Merk dir bitte alles“ → `docs/UEBERGABE.md` und Claude-Gedächtnis aktualisiert; danach „mach weiter“.

## 2. Was gemacht wurde

### 2.1 Steinrampe (Reiter „Pyramide“)
Belege [V v5 0:25:00, `docs/REFERENZ_VIDEOS.md`]: Preis 25; „eine Stufe hoch, drei Blöcke lang“; Wagen dürfen hinauf; „leg sie im Zickzack, um zu klettern“.
Annahmen [A]: Preisaufschlag +5 je weiterer Rampe; frei ab 0 Ziegeln (im Video steht kein „frei ab“).
- `scripts/core/Cfg.gd`: Plan `steinrampe` (cat `pyramide`, cost 25, step 5, unlock 0, grid; eigene Texte), Konstante `RAMP_LEN := 3`.
- `scripts/core/WorldState.gd`: `ramp_dir(rot)`, `yaw_of_dir(d)` (Umkehrung von `BeltSim.dir_from_yaw`), `ramp_tiles(pos, rot)` (Mittelfeld ± 1 in Blickrichtung, gleiche Stufe), `ramp_ok(pos, rot, ignore)` (alle Felder ohne Band/Welle/Gebäude/Ziegel, gestützt: Stufe 0 oder Ziegel darunter). `object_tiles` liefert für Rampen `ramp_tiles`. `footprint("steinrampe") = 1.25`.
- `scripts/world/World.gd`: `req_build` rastet den Drehwinkel auf eine der vier Richtungen ein; `placement_free(pos, type, on_pyramid_ok, rot)` hat einen eigenen Zweig für Rampen (nutzt `ramp_ok`, Uferkante, Abstand zu Nicht-Rampen-Objekten) und lehnt für alle anderen Gebäude Felder ab, auf denen eine Rampe liegt.
- `scripts/world/WorldObjectView.gd`: `_build_ramp()` – `PrismMesh` als Sandsteinkeil (+ Fugen) und `ConvexPolygonShape3D` als Kollision (derselbe Keil, steigt zur lokalen -Z-Seite = Blickrichtung). Tooltip-Text.
- `scripts/player/PlayerInteraction.gd`: Bau-Vorschau hat Rampengröße (2,5 × 1,25 × 7,5 m) und rastet wie der Server auf Raster und Richtung ein; `placement_free` bekommt den Drehwinkel.
- Warum es funktioniert: `Player.gd` verbietet Klettern beim Karrenschieben (`not pushing`). Eine 18°-Schräge ist für `CharacterBody3D` normaler Boden (Grenze 45°), daher kommt man mit Karren hinauf.

### 2.2 Neue Sounds (`scripts/autoload/Sfx.gd`, komplett neu geschrieben)
- Gleiche Schnittstelle (`play`, `play_at`, `play_voice`) und gleiche Sound-Namen; neu `step` (Schritte, `Player.gd` nutzt ihn statt `thud`).
- Klang: tiefpassgefiltertes Rauschen (`_lpn`) statt rohem Weißrauschen, Glocken (`_bell`, unharmonische Teiltöne) für Münze/Kaufen/Fertig, weiche Töne (`_soft`) für Fehler statt Rechteck-Schnarren, Tonhöhen-Gleiten (`_sweep`) für Aufprall/Setzen/Schöpfen.
- `_make` blendet 4 ms ein und 15 ms aus und **normiert jeden Sound auf einen Zielpegel** (`PEAK`, 0,16 für Schritte bis 0,5 für Peitsche/Trommel/Setzen) – vorher waren die Pegel uneinheitlich, z. B. 0,8 beim Aufprall, der auch bei jedem Schritt kam.
- Busse: Effekte → „SFX“, Brabbel-Stimmen → „Stimmen“.
- `export_wavs(dir)` und `peak_of(name)` für Tests/Probehören.

### 2.3 Lautstärke
- `scripts/autoload/Settings.gd`: neue Felder `sfx_volume` (0,7), `voice_volume` (0,6), `sound_on` (true), gespeichert unter `[audio]` (`sfx`, `voice`, `on`). Neue Funktion `apply_audio()` legt die Busse an (falls nötig), setzt Lautstärken und **schaltet Busse stumm**, wenn der Wert 0 ist oder „Ton an“ aus ist (Master). Wird von `apply()` aufgerufen (auch headless). Die alte Zeile `set_bus_volume_db(0, …)` am Ende von `apply()` ist entfernt.
- `scripts/ui/SettingsMenu.gd`, Reiter Audio: Schalter „Ton an“, Regler Gesamtlautstärke, Effekte (spielt beim Ziehen einen Klick zur Kontrolle), Stimmen (Zurufe), Hinweiszeile. Hilfe: zwei neue Zeilen (Steinrampe, Ton).

### 2.4 Tests, Version, Doku
- `tests/run_tests.gd`: `_sound_tests()` (6 Prüfungen) und `_ramp_tests()` (10 Prüfungen).
- `tests/AutoTest.gd`: `_ramp_run()` (5 Prüfungen) zwischen `_fun_run` und `_crown_run`.
- `tests/Screenshot.gd`: Hook `--ramps` (drei Rampen im Zickzack an der Südkante + Karren).
- `Cfg.gd`: `GAME_VERSION` 0.9.3, `NET_PROTOCOL` 19; `export_presets.cfg` 0.9.3.0. `SAVE_VERSION` unverändert (Rampen sind normale Objekte mit `pos`/`rot`).
- Doku: `DEVELOPMENT_STATUS.md` (Neu in 0.9.3, Punkt 7, zwei bekannte Einschränkungen), `TESTING.md`, `docs/FEATURE_MATRIX.md`, `docs/BAUPLAENE.md` (Zeile Steinrampe, Stand 0.9.3), `docs/UEBERGABE.md`.

## 3. Testergebnisse

| Test | Ergebnis |
|---|---|
| Ladeprüfung | 0 Fehler |
| Logik-Tests | 291/291 PASS (vorher 275) |
| Netzwerktest | 114/114 Client (vorher 109), HOST_HASH = CLIENT_HASH = 1878542746, `fails=0`. Figur auf Rampenmitte 1,27 m (Soll 1,25), oben 2,32 m (Soll 2,30) |
| Screenshot | `docs/screenshots/v093_rampe.png` – Zickzack schließt sichtbar bündig an die Stufen an |
| EXE | gebaut 02.12.2026 14:14 (112.377.864 Byte), startet headless mit Exitcode 0 |

## 4. Probleme unterwegs
1. Ein eigener Logik-Test war falsch: Eine Rampe auf der äußersten Kante der ersten Schicht blockiert keine Zellen, weil die nächste Schicht dort keine Zellen hat (Schichten sind nach innen versetzt). Test korrigiert (prüft jetzt eine Rampe auf unbebauter Fläche).
2. Python-Ersetzungsskript per stdin passte bei der langen Hilfezeile nicht (Escape-Problem) – nichts wurde geändert; per Edit-Werkzeug nachgeholt.
3. Datum: zuerst „03.12.2026“ eingetragen, korrigiert auf 02.12.2026.
4. Zwei alte Formatfehler-Meldungen in `_gold_tests` (bekannt aus 0.9.2) bestehen weiter.

## 5. Nicht gemacht / offen
- **Sounds nicht angehört** (kein Lautsprecher-Zugriff) – nur Pegel und Länge geprüft. Nicks Rückmeldung steht aus. WAVs: `build/sounds/`.
- Keine Taste zum Stummschalten (nur Menü).
- Karren auf der Rampe: folgt dem Schieber auf dessen Höhe, sinkt optisch etwas in die Schräge. Hinaufschieben per Tastatur nicht von Hand getestet (headless keine Eingabe); belegt ist nur, dass die Figur auf der Schräge steht.
- Shabti nutzen Rampen nicht (laufen ohnehin geradlinig, ohne Wegfindung).
- Rest von Punkt 7: Gerüstplattform, Breite Gerüstplattform, Schlittenaufzug.
- Der Name „Steinrampe“ ist eine direkte Übersetzung des Kartennamens; Namen sind Punkt 10 (Nick entscheidet).

## 6. Vorschläge für die Kontrolle
1. `WorldState.yaw_of_dir` gegen `BeltSim.dir_from_yaw` prüfen (Test „Drehwinkel und Rampenrichtung passen zusammen“ deckt alle vier ab).
2. `World.placement_free`: Der Rampenzweig überspringt den Abstandstest zu anderen Rampen (Überlappung fängt `ramp_ok` über `obj_tiles` ab) – ist das für schräg benachbarte Rampen ausreichend?
3. `WorldObjectView._build_ramp`: Ausrichtung von `PrismMesh` (`left_to_right = 1`, `rotation.y = PI/2`) gegen die Kollisionspunkte – Screenshot zeigt Übereinstimmung, Kollision ist durch den Netzwerktest belegt.
4. `Settings.apply_audio`: Busnamen „SFX“/„Stimmen“ sind doppelt definiert (Sfx-Konstanten und Settings-Literal) – absichtlich, um keine Ladereihenfolge-Abhängigkeit zwischen Autoloads zu haben.
5. `Sfx.PEAK`: Sind die Zielpegel sinnvoll (Schritte 0,16, Klick 0,22)? Am besten mit den WAVs anhören.
