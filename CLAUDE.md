# CLAUDE.md – Anweisungen für Claude Code

Eigenständiges Koop-Aufbauspiel **PyramidCoop** in **Godot 4.7.2** für Windows, 1–8 Spieler online. Mechaniken und Werte orientieren sich an „How They Built the Pyramids“ (Pattez Games); Texte, Namen und Aussehen sind eigene.
Besitzer: Nick. Sprache für Antworten, Doku, Code-Kommentare und Spieltexte: **Deutsch**.

## Harte Regeln
- **Keine Git-Commits, kein Push.** Commit und Push macht ausschließlich Nick. Dateien nur bearbeiten und Änderungen vorbereiten.
- Am Ende jeder Version **eine einzige Commit-Zeile** liefern, die Nick in cmd einfügen kann (er führt vorher `git add .` aus):
  `git commit -m "vX.Y.Z: Kurzbeschreibung; NNN/NNN Logik, NN/NN Netzwerk" -m "Co-Authored-By: …" -m "Claude-Session: …"`
  Keine mehrzeiligen Commit-Texte mit Stichpunkten.
- **`.gitignore` nie überschreiben** (Nick pflegt sie selbst; höchstens eine Zeile anhängen und das sagen).
- **Original ist die Referenz für Mechaniken und Werte.** Keine eigenen Systeme erfinden. Werte aus Videos markieren: `[V]` = belegt, `[A]` = Annahme/geschätzt, `[B]` = Beobachtung. Unsicherheiten offen dokumentieren.
- **Texte, Namen und Aussehen formulieren wir selbst.** Keine Kartentexte, Tooltips, Titel oder Logos wörtlich (auch nicht übersetzt) aus dem Original übernehmen; den Originaltitel nicht im Spiel zeigen. Zitate aus den Videos dürfen nur in Kommentaren und in `docs/REFERENZ_VIDEOS.md` als Beleg für Werte stehen.
- Assets nur selbst gebaut (Grundformen, prozedurale Sounds) – keine Originaldateien.
- Infrastruktur-Budget 0 € (Host-basiertes ENet, keine Server-Kosten). Keine dauerhaft kostenlose Infrastruktur versprechen.
- Nichts als fertig melden, was nicht getestet ist.
- **Spiel nicht mit Fenster starten**, außer Nick bittet darum oder für einen Screenshot (`tools\shot.ps1`). Tests laufen immer `--headless` (`tools\test.ps1`, `tools\nettest.ps1`).

## Befehle (PowerShell im Projektordner)
Skripte **direkt** aufrufen (`.\tools\test.ps1`), nie über `powershell -ExecutionPolicy Bypass -File …` und ohne `$Variablen`, `;`, Skriptblöcke oder `2>&1 |` – sonst fragt Claude Code trotz Freigabe jedes Mal nach (Nick will keine Rückfragen). Das gilt auch für Aufträge an Hilfsagenten.
Godot 4.7.2 liegt schon unter `build\godot\` (`Godot_v4.7.2-stable_win64_console.exe`, Kurzform `build\godot\godot.cmd`); die Skripte finden es automatisch (`tools/godot.ps1`). Für Builds müssen die Exportvorlagen 4.7.2 installiert sein (Godot-Editor → Editor → Exportvorlagen verwalten).

| Zweck | Befehl |
|---|---|
| Logik-Tests + Ladeprüfung | `.\tools\test.ps1` (Ziel: `ERGEBNIS: 0 Fehler`) |
| Netzwerktest (2 Instanzen, ~4 Min.) | `.\tools\nettest.ps1` (HOST_HASH = CLIENT_HASH, `fails=0`) |
| Windows-EXE bauen | `.\tools\build.ps1` → `PyramidCoop.exe` im Hauptordner |
| Screenshot | `.\tools\shot.ps1 name --host shot_x --fly 1 --cam x,y,z,yaw,pitch` |

Nach einer **neuen `class_name`** immer zuerst `godot --headless --path . --editor --quit` (Klassen-Cache), sonst „Identifier not found“.
Unter `-s` (Logik-Tests) gibt es **keine Autoloads** (`Settings`, `Sfx`, `Net`): Kernlogik in `scripts/core/` darf sie nicht benutzen; Tests greifen über `root.get_node("Settings")` zu.

## Arbeitsablauf je Version
1. Neue Funktion bauen (klein, prüfbar). Werte als Konstanten in `scripts/core/Cfg.gd` mit `[V]/[A]`.
2. Logik-Tests in `tests/run_tests.gd` ergänzen (eigene `_xyz_tests()`-Funktion, `check(bedingung, "Text")`).
3. Netzwerk-Ablauf in `tests/AutoTest.gd` ergänzen (läuft als Gast gegen einen Host; Test-Hilfen per Chat-Befehl `TEST_…` im Host-Teil).
4. Screenshot ansehen (Hook in `tests/Screenshot.gd`).
5. `GAME_VERSION`/`NET_PROTOCOL` in `Cfg.gd` und `export_presets.cfg` hochzählen; `SAVE_VERSION` + Migration in `SaveSystem.migrate` nur bei Spielstand-Änderungen. Danach `tools\docs.ps1` (Spielerdoku neu erzeugen).
6. Doku: `DEVELOPMENT_STATUS.md` (Abschnitt „Neu in X.Y.Z“, offene Aufgaben, Testzahlen), `TESTING.md` (Testbericht), `docs/FEATURE_MATRIX.md`, Hilfe-Text in `scripts/ui/SettingsMenu.gd` (`help_text()`).
7. EXE bauen, Commit-Zeile an Nick.

## Architektur in Kürze (Details: `ARCHITECTURE.md`)
- `scripts/core/` reine Logik ohne Nodes: `WorldState` (ganzer Spielzustand, Speichern/Laden), `Cfg` (alle Werte), `BeltSim`, `PowerSim`, `MachineSim`, `ShabtiSim`, `GoldSim`, `Prestige`, `SaveSystem`, `PyramidLayout`.
- `scripts/world/World.gd`: Netzwerk. **Server-autoritativ**: `req_*` = `any_peer, call_local` (Client fragt, Server prüft), `ev_*` = `authority, call_local` (Server verteilt). Nie Client-Werten trauen (Position über `_near()` prüfen).
- `scripts/world/WorldObjectView.gd`: Modelle (aus Grundformen) und Tooltips aller Gebäude. `scripts/player/`: Spieler, Interaktion, Avatar, Ego-Hände. `scripts/ui/`: Menüs.
- Objekt-Feld `t` = **Bauzeitpunkt** (für Abriss-Erstattung) – nicht für Timer zweckentfremden (eigene Felder wie `wt`).
- Pyramide: 26 Schichten, 23.426 Einzelziegel, MultiMesh je Schicht. Spieler setzen frei, Shabti/Maschinen nur gestützt; der Schlussstein nur per Krönung.

## Modellwahl (Tokens sparen, Wunsch von Nick)
Für Teilaufgaben, die ein Hilfsagent übernimmt, immer selbst das günstigste Modell wählen, das die Aufgabe sicher schafft (`model` beim Agent-Aufruf):
- **haiku:** Suchen und Auflisten (Dateien, Stellen im Code, Texte finden), einfache Zusammenfassungen.
- **sonnet:** Videoauswertung (Agent `video-auswertung`), Doku-Entwürfe, Prüfen gegen Listen, mittlere Recherchen.
- **Hauptmodell (ohne `model`):** nur für schwierige Fehlersuche, Architektur oder Reviews, bei denen ein Fehler teuer wäre.
Kleine Aufgaben mit wenigen Werkzeugaufrufen erledigt die Hauptsitzung selbst, ohne Hilfsagent. Ohne `model` laufen Hilfsagenten auf Sonnet (`CLAUDE_CODE_SUBAGENT_MODEL` in `.claude/settings.json`); für Explore und Plan und für Haiku-Aufgaben `model` trotzdem immer ausdrücklich setzen. Antworten knapp halten, nur relevante Dateien lesen, nichts doppelt einlesen – Tests aber immer vollständig. Das Modell der Hauptsitzung stellt Nick selbst ein (`/model`), Claude kann es nicht umschalten.

**Lange Chats (Wunsch von Nick):** Wird der Chat lang, an der nächsten ruhigen Stelle (Version fertig oder Zwischenstand getestet) von selbst alles sichern: `docs/UEBERGABE.md` (Abschnitt „Stand“ mit den nächsten Schritten) und das Gedächtnis aktualisieren. Dann Nick in einer Zeile sagen: „Gesichert – du kannst jetzt /clear eingeben.“ `/clear` kann nur Nick eintippen, Claude kann es nicht selbst auslösen. Nach einem /clear zuerst `docs/UEBERGABE.md` lesen und dort weitermachen.

## Dateien lesen
- Dateien mit den eigenen Werkzeugen **Read** und **Grep** (bzw. Glob) lesen und durchsuchen, **nicht** mit `sed`, `head`, `tail`, `cat` oder `grep` in der Shell (Wunsch von Nick, 03.12.2026). Die Shell nur für Befehle, die etwas ausführen (Tests, Builds, git, Skripte).

## OpenCode – wieder aktiv seit 03.12.2026 nachmittags
- Von 0.9.10 bis 0.9.12 ausgesetzt („nutze opencode nicht mehr“), seit 03.12.2026 nachmittags wieder: „gib opencode aufgaben“. Claude schreibt klar abgegrenzte Aufgaben als `docs/aufgaben/A-xxx.md` (Ablauf in `docs/aufgaben/README.md`, Regeln in `AGENTS.md`) und prüft das Ergebnis.
- Die Spielerdoku wird aus den Spieldaten erzeugt: `.\tools\docs.ps1` (Code in `scripts/core/DocsGen.gd`). Ein Logik-Test schlägt fehl, wenn sie nicht zu den Daten passt – nach Änderungen an Bauplänen, Upgrades, Monumenten, Shabti oder Tasten und nach jedem Versionswechsel neu erzeugen.

## Wo steht was
- `DEVELOPMENT_STATUS.md` – Stand, Versionsgeschichte, **offene Aufgaben**, bekannte Probleme.
- `docs/REFERENZ_VIDEOS.md` – alles, was aus den 6 Videos (Ordner `Videos/`, nicht im Git) abgelesen wurde, mit Zeitstempeln. Vor neuen Funktionen hier nachsehen.
- `docs/FEATURE_MATRIX.md` – Original vs. Nachbau.
- `docs/BAUPLAENE.md`, `docs/SHABTI.md`, `docs/MONUMENTE.md`, `docs/STEUERUNG.md`, `docs/MASCHINEN.md` – Spielerdoku (erzeugt mit `tools\docs.ps1`, nicht von Hand ändern).
- `docs/UEBERGABE.md` – Übergabe aus der claude.ai-Sitzung (aktueller Stand, nächste Schritte).
