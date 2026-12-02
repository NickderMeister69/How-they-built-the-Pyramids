# Bericht zur Sitzung 02.12.2026 – Version 0.9.2 „Eigene Texte statt Originaltexte“

Verfasst von Claude Code (Sitzung `1cc640f7-db0e-4984-a117-2edbfe8a7988`) zur Kontrolle durch eine zweite Prüfung.
Nichts ist committet; alle Änderungen liegen im Arbeitsverzeichnis. Grundlage: `git diff` gegen `c5ba81f` (v0.9.1).

> **Hinweis:** Einige Dateien hatten schon vor dieser Sitzung offene Änderungen (`README.md`, `TESTING.md`, `docs/BAUPLAENE.md`,
> `docs/aufgaben/A-013-bauplaene-wurf.md`, `docs/aufgaben/README.md`, ungetrackt `CLAUDE.md`, `docs/UEBERGABE.md`, `tests/check_load.gd`, `tools/`).
> Im Diff gegen HEAD sind diese älteren Änderungen mit enthalten – unten steht, was davon aus dieser Sitzung stammt.

## 1. Auftrag (von Nick)

1. `CLAUDE.md` anpassen: Mechaniken und Werte orientieren sich am Original, Texte, Namen und Aussehen formulieren wir selbst.
2. Den Originaltitel auf der Prestige-Karte ersetzen.
3. Die wörtlich übernommenen Kartentexte in `Cfg.gd` in eigenen Worten umformulieren.
4. `tools\test.ps1` laufen lassen.
5. Als v0.9.2 abschließen (Tests, Doku, EXE, Commit-Zeile).
6. OpenCode-Aufgabe reviewen → A-013 war schon abgenommen; daraus entstand A-014, die Claude auf Wunsch selbst erledigt hat.
7. „Weiter“: Texte außerhalb von `Cfg.gd` (offener Punkt 10) bearbeitet.

## 2. Was gemacht wurde

### 2.1 Regel in `CLAUDE.md`
- Kopfzeile: Projekt heißt „Eigenständiges Koop-Aufbauspiel **PyramidCoop**“; Mechaniken/Werte orientieren sich am Original, Texte/Namen/Aussehen sind eigene.
- Harte Regeln: „Original ist die Referenz **für Mechaniken und Werte**“ + neue Regel „Texte, Namen und Aussehen formulieren wir selbst“
  (keine Kartentexte, Tooltips, Titel oder Logos wörtlich, auch nicht übersetzt; Zitate nur in Kommentaren und `docs/REFERENZ_VIDEOS.md`).
- `CLAUDE.md` ist ungetrackt (`??`) – sie war schon vor der Sitzung neu.

### 2.2 Prestige-Karte
- `scripts/ui/EndingView.gd`: „HOW THEY BUILT THE PYRAMIDS · Koop-Nachbau“ → „PYRAMIDCOOP · gemeinsam gebaut“.
- Screenshot geprüft: `docs/screenshots/v092_prestige.png` (Schlusskarte, aufgenommen mit `tools\shot.ps1 … --ending 1 --instant 1`).

### 2.3 Texte in `scripts/core/Cfg.gd` (93 Ersetzungen insgesamt)
Per Python-Skript mit exakter Suche (jede Ersetzung musste genau einmal greifen, sonst Abbruch):
- **Händlerkarten** (`TRADER_CARDS`): 3 Beschreibungen, 2 Kartentypen („AUSRÜSTUNG · FÜRS TEAM“, „WISSEN · FÜR ALLE“).
- **Baupläne** (`PLANS`): alle Kurztexte (`short`), die aus dem Original stammten, und die übernommenen Beschreibungen (`desc`) – Ton/Formen, Veredeln, Gold, Transport, Antrieb, Förderbänder, Monumente, Ausruhen, Spaß und Chaos, Pyramide.
- **Basar** (`TEAM_UPGRADES`, `PERSONAL_UPGRADES`): alle 9 Stufentexte, `%s`/`%%`-Platzhalter erhalten.
- **Namensvorschläge** (`PYRAMID_NAMES`): die drei übersetzten Originalvorschläge („Der Schiefe Turm von Gizeh“, „Die Große Pyramide von %s“, „Schlammberg“) → „Der Krumme Kegel“, „Das Gipfelwerk von %s“, „Lehmgebirge“.
- Kommentare angepasst („Preise [V], Texte eigen“).
- **Keine Zahl und keine Wirkung geändert.** Kontrollvorschlag: `git diff scripts/core/Cfg.gd` – es dürfen sich nur Zeichenketten und Kommentare ändern, keine Konstanten.

### 2.4 Texte außerhalb von `Cfg.gd` (Punkt 10, teilweise)
Methode: Skript sammelt alle Zitate (≥ 14 Zeichen) aus `docs/REFERENZ_VIDEOS.md` und sucht in allen Zeichenketten unter `scripts/` (ohne Kommentare) nach 5 gleichen Wörtern am Stück. Vorher 24 Treffer, nachher 6.
- `scripts/world/WorldObjectView.gd`: Tooltips von Horn, Bastet, Conga, Garderobe, Palmenschleuder hatten den Originalsatz als eigene Kopie → lesen jetzt `Cfg.PLANS.<id>.short`. Blasebalg-Tooltip neu formuliert.
- `scripts/ui/WardrobeMenu.gd`: Untertitel liest `Cfg.PLANS.garderobe.short`.
- Shabti-Status „Noch kein Job – bau einen Arbeitsposten …“ → „Ohne Aufgabe – stell einen Arbeitsposten oder ein Gebäude mit Mannschaft auf“ (`ShabtiSim.gd` 2×, `World.gd` 1×); Test in `tests/run_tests.gd` (`begins_with("Ohne Aufgabe")`) angepasst.
- Tastenhinweise umformuliert: `HUD.gd` (3), `PlansMenu.gd`, `ShabtiMenu.gd`, `TrainingGame.gd`; Goldfieber-Untertitel in `SieveGame.gd`; Meißel-Hinweis in `PlayerInteraction.gd`.
- In `Cfg.gd` zusätzlich: Tontrichter-, Schilfband-, Sonnensegel- und Conga-Beschreibung.
- **Bewusst stehen gelassen (6 Rest-Treffer):** nur kurze, allgemeine Wortfolgen, z. B. „ein Gebäude mit Mannschaft“ (Spielbegriff), „aus den Formen vor“, „Formen in der Nähe schneller“ (eigener Hilfetext in `SettingsMenu.gd:255`).

### 2.5 A-014 (Spielerdoku, statt OpenCode von Claude erledigt)
- `docs/BAUPLAENE.md`: 53 Beschreibungen aus `PLANS[*].short` übernommen (alle 65 Zeilen zugeordnet), Stand 0.9.2.
- `docs/UPGRADES.md`: 45 Wirkungen aus `text` + `vals` (Zahlenformat wie `BasarMenu._val`, z. B. „2,5“), Stand 0.9.2 (vorher 0.8.0).
- Prüfbefehle aus der Aufgabe: 0 alte Texte, 65 Tabellenzeilen, 0 doppelte Zeilenenden.
- `docs/aufgaben/A-014-eigene-texte.md` angelegt, Status ABGENOMMEN, Bericht unten in der Datei; Zeile in `docs/aufgaben/README.md`.
- **Achtung beim Prüfen:** `git diff --stat docs/BAUPLAENE.md` zeigt mehr Einfügungen als Löschungen – das kommt vom noch nicht committeten Abschnitt „Pyramide“ aus A-013 (6 Zeilen), nicht von A-014.

### 2.6 A-013 (OpenCode)
- War bei Sitzungsbeginn schon ABGENOMMEN (Review aus der vorherigen Sitzung). Erneut gegen `Cfg.gd` geprüft: Tonkatapult 700/+200/sofort, Ziegeltribok 1.400/+400/1.200, Taubenschlag 2.800/+800/3.000, Maurermeißel 150/+0/sofort – stimmt.

### 2.7 Version und Tests
- `Cfg.gd`: `GAME_VERSION` 0.9.1 → 0.9.2, `NET_PROTOCOL` 17 → 18. `SAVE_VERSION` unverändert (kein Spielstand-Format geändert).
- `export_presets.cfg`: `file_version`/`product_version` 0.9.2.0.
- `tests/run_tests.gd`: neue Funktion `_text_tests()` (4 Prüfungen): genau ein `%s` je Basar-Text; jeder Bauplan hat `short` und `desc`; Namensvorschläge vollständig; „how they built“ kommt in `EndingView.gd`/`Cfg.gd` nicht vor.
- `tests/Screenshot.gd`: Standard-Pyramidenname im Ending-Hook „Schlammberg“ → „Lehmgebirge“.

### 2.8 Doku
- `DEVELOPMENT_STATUS.md`: Abschnitt „Neu in 0.9.2“, offene Punkte 10 (eigene Namen) und 11 (EXE-Dateieigenschaften).
- `TESTING.md`: Testbericht 0.9.2.
- `docs/FEATURE_MATRIX.md`: „Update 0.9.2“-Hinweis oben.
- Hilfetext (`SettingsMenu.gd` `help_text()`) **nicht** geändert – keine Mechanik hat sich geändert.

## 3. Testergebnisse

| Test | Ergebnis |
|---|---|
| Ladeprüfung (`check_load.gd`) | 0 Fehler |
| Logik-Tests | 275/275 PASS, 0 FAIL (nach allen Änderungen erneut gelaufen) |
| Netzwerktest (`tools\nettest.ps1`) | 1. Lauf (nach Cfg-Texten): 109/109, HOST_HASH = CLIENT_HASH = 3610851875, `fails=0`. 2. Lauf (nach allen Änderungen): 109/109, HOST_HASH = CLIENT_HASH = 1981657318, `fails=0` |
| Screenshot | Schlusskarte geprüft, `docs/screenshots/v092_prestige.png` |
| EXE | `tools\build.ps1` ohne Fehler; nach allen Änderungen neu gebaut (`PyramidCoop.exe` 01:06, 112.369.480 Byte), startet headless (Exitcode 0). Nicht mit Fenster/im Spiel getestet |

## 4. Probleme unterwegs

1. **EXE-Build zuerst fehlgeschlagen:** Exportvorlagen 4.7.2 fehlten (`%APPDATA%\Godot\export_templates\4.7.2.stable\`). Nick hat sie installiert, danach lief der Build. Vorher hatte `build.ps1` trotz Fehler die alte EXE kopiert und einen MD5 ausgegeben – das Skript bricht bei Exportfehlern **nicht** ab (nicht geändert, siehe Abschnitt 5).
2. **EXE-Dateieigenschaften:** Dateiversion zeigt „4.7.2“ (Godot), Produktversion leer – die Werte aus `export_presets.cfg` landen nicht in der EXE (vermutlich fehlt `rcedit`). Als offener Punkt 11 eingetragen. Ob 0.9.1 genauso war: nicht geprüft.
3. **`project.godot` wurde vom Godot-Editor umgeschrieben** (beim Installieren der Vorlagen): Kopfkommentar ersetzt, fünf Zeilen entfernt (`vsync_mode=1`, `physics_ticks_per_second=60`, `directional_shadow/size=4096`, `soft_shadow_filter_quality=2`, `default_texture_filter=1`). Alle fünf sind nach meinem Kenntnisstand Godot-Standardwerte, also ohne Wirkung – **bitte prüfen**. Nicht zurückgesetzt; Nick entscheidet (behalten oder `git checkout project.godot`).
4. **Zwei Formatfehler in den Tests (alt, nicht aus dieser Sitzung):** `tests/run_tests.gd` Zeile ~572 (`„% washed“`) und ~669 (`75 % [V]`) enthalten ein einzelnes `%` in Meldungstexten mit `%`-Formatierung → Godot meldet „String formatting error: unsupported format character“. Nur die Ausgabe der Meldung ist betroffen, nicht das Prüfergebnis; `test.ps1` filtert diese Zeilen weg. Nicht behoben.
5. **Bash-Heredoc** mit vielen Anführungszeichen scheiterte; Ersetzungsskripte liefen deshalb als Dateien im Scratchpad (nur Werkzeugproblem, kein Projektproblem).
6. Erwartete Meldung „Parse JSON failed“ in den Logik-Tests: absichtlich (Test schreibt einen defekten Spielstand, `run_tests.gd:124`).

## 5. Nicht gemacht / offen

- **Namen** von Bauplänen, Upgrades, Segen, Shabti-Eigenschaften, Kartentypen nicht geändert (z. B. „Königlicher Karren“ = „Royal Trolley“, „Ras Almanach“, „Thoths Hand“). Braucht Nicks Entscheidung (Geschmack). Offener Punkt 10.
- **Grenze des Abgleichs:** Er findet nur Texte, die in `docs/REFERENZ_VIDEOS.md` zitiert sind. Übernommene Texte ohne Zitat dort werden nicht erkannt. Englische Originalzitate werden gegen deutsche Spieltexte nicht erkannt.
- **Aussehen** (Modelle, Farben, Kartenlayout) nicht auf Nähe zum Original geprüft – die Regel in `CLAUDE.md` gilt auch dafür.
- `README.md`, `AGENTS.md`, `docs/ANLEITUNG_MULTIPLAYER.md` beschreiben das Projekt noch als „Nachbau“ von „How They Built the Pyramids“; nicht geändert.
- `DEVELOPMENT_STATUS.md`-Historie (ältere Versionen) zitiert weiter Originaltexte – absichtlich als Verlauf belassen.
- Netzwerktest-Ablauf (`tests/AutoTest.gd`) nicht ergänzt – keine neuen Netzwerkabläufe.
- Neue Texte im laufenden Spiel nicht von Hand angesehen (Länge/Zeilenumbruch in Bauplan-Menü, Händler, Basar, Tooltips). Nur die Schlusskarte per Screenshot.
- `tools\build.ps1` bricht bei Exportfehler nicht ab (siehe Problem 1) – nicht geändert.
- Die Rechtslage (Urheber-/Markenrecht) ist nicht geprüft. Die Regel verringert die Nähe zum Original, ersetzt aber keine rechtliche Bewertung.

## 6. Vorschläge für die Kontrolle

1. `git diff scripts/core/Cfg.gd` – nur Zeichenketten/Kommentare geändert? Zahlen in neuen Texten = Werte der Konstanten (z. B. 7 m, 60 %, 151/228/407/460/755 Ziegel, 25/12/15 %, 3/33 Ziegel)?
2. `git diff scripts/world/WorldObjectView.gd scripts/ui/WardrobeMenu.gd` – `Cfg.PLANS.<id>.short`: existieren die IDs `horn`, `bastet`, `conga`, `garderobe`, `palmenschleuder`? (Ladeprüfung und Tests laufen, die Tooltips selbst sind aber nicht automatisch getestet.)
3. Shabti-Status: gibt es weitere Stellen, die auf „Noch kein Job“ prüfen? (`grep` fand nur den angepassten Test.)
4. `docs/UPGRADES.md`: Stufe 0 des Handfächers lautet jetzt „… 0-mal so schnell.“ – wörtlich aus `text`/`vals` erzeugt, liest sich aber seltsam (vorher „0-fachem Tempo“, ebenso seltsam).
5. Grammatik auf der Prestige-Karte: „DIE PYRAMIDE VON / Lehmgebirge“ – Kopfzeile „DIE PYRAMIDE VON“ passt zu Namen wie „Gizeh“, weniger zu „Lehmgebirge“ (schon vorher so).
6. `project.godot` (Problem 3).

## Nachtrag: 2. Netzwerktest und Neubau
- 2. Netzwerktest bestanden (siehe Tabelle). Die Prüfsumme unterscheidet sich vom 1. Lauf, weil der Testablauf nicht deterministisch ist (auch die Münzen weichen ab: 277.849 statt 279.249); entscheidend ist Host = Gast.
- Die erste EXE (00:58) war vor den Änderungen aus 2.4 gebaut und damit veraltet; sie wurde um 01:06 neu gebaut.
