# PyramidCoop Verfassung

## Core Principles

### I. Architekturtreue

PyramidCoop ist ein Koop-Aufbauspiel in **Godot 4.7.2** für **Windows**. Die bestehende
Architektur (`ARCHITECTURE.md`) wird erweitert, nicht ersetzt.

- Neue Funktionen MÜSSEN sich in die vorhandenen Schichten einfügen: `scripts/core/` (reine
  Logik ohne Nodes: `WorldState`, `Cfg`, `BeltSim`, `PowerSim`, `MachineSim`, `ShabtiSim`,
  `GoldSim`, `Prestige`, `SaveSystem`, `PyramidLayout`), `scripts/world/` (Netzwerk, Modelle),
  `scripts/player/`, `scripts/ui/`.
- `scripts/core/` DARF keine Autoloads (`Settings`, `Sfx`, `Net`) benutzen, damit die Logik
  unter `-s` testbar bleibt.
- Alle Spielwerte stehen als Konstanten in `scripts/core/Cfg.gd`.
- Das Objektfeld `t` ist der Bauzeitpunkt (Abriss-Erstattung) und wird NICHT für Timer
  zweckentfremdet; dafür gibt es eigene Felder (z. B. `wt`).
- Refactorings nur, wenn eine Funktion sie erfordert; kleine, prüfbare Schritte statt Umbauten.
  Ein Ersatz bestehender Systeme MUSS im Plan unter „Complexity Tracking“ begründet werden.

Begründung: Die Architektur trägt über 900 Logik-Tests und das Netzwerkmodell; Umbauten ohne
Not gefährden beides.

### II. Referenztreue und Eigenständigkeit

Mechaniken und Werte orientieren sich am Referenzspiel; Texte, Namen und Aussehen sind eigene.

- Mechaniken und Werte MÜSSEN anhand der Referenzvideos nachvollziehbar sein. Vor einer neuen
  Funktion wird `docs/REFERENZ_VIDEOS.md` geprüft. Unbelegte Mechaniken werden NICHT erfunden.
- Jeder Wert MUSS markiert sein: `[V]` = im Video belegt, `[A]` = Annahme/Schätzung,
  `[B]` = Beobachtung. Unsicherheiten werden offen dokumentiert (Code-Kommentar, Spec-Abschnitt
  „Assumptions“).
- Kartentexte, Tooltips, Titel, Logos und Namen MÜSSEN selbst formuliert sein – weder wörtlich
  noch übersetzt übernommen. Der Originaltitel erscheint NICHT im Spiel. Zitate aus den Videos
  sind nur in Kommentaren und in `docs/REFERENZ_VIDEOS.md` als Beleg erlaubt.
- Assets MÜSSEN selbst gebaut sein (Grundformen, prozedurale Sounds).
- Sprache für Spieltexte, Doku, Code-Kommentare und Specs: Deutsch.

Begründung: Das Spielgefühl soll dem Vorbild entsprechen; markierte Werte zeigen, was belegt
ist. Eigene Texte und Assets halten das Spiel eigenständig und rechtlich sauber.

### III. Multiplayer-Sicherheit

- Das Spiel MUSS mit 1–8 Online-Spielern über Host-basiertes ENet laufen (0 € Infrastruktur).
- Der Server (Host) ist autoritativ: `req_*` = `any_peer, call_local` (Client fragt, Server
  prüft), `ev_*` = `authority, call_local` (nur der Server verteilt).
- Clients DÜRFEN keine ungeprüften Spielwerte vorgeben; der Server prüft jede Anfrage
  (z. B. Position über `_near()`, Preise und Bestände aus dem eigenen Zustand).
- Host- und Client-Zustand MÜSSEN übereinstimmen (gleicher Hash im Netzwerktest).
- Jede Änderung an Netzwerknachrichten oder an Werten, die Gäste selbst rechnen, erhöht
  `NET_PROTOCOL`.

Begründung: Koop mit bis zu 8 Spielern ohne eigene Server bleibt nur so konsistent und schwer
manipulierbar.

### IV. Testpflicht (NICHT VERHANDELBAR)

- Nichts wird als fertig gemeldet, was nicht erfolgreich getestet ist.
- Jede Funktion MUSS Logik-Tests in `tests/run_tests.gd` erhalten (eigene `_xyz_tests()`) und,
  wo Netzwerk betroffen ist, einen Ablauf in `tests/AutoTest.gd`. Jede Spec MUSS deshalb unter
  „User Scenarios & Testing“ die nötigen Tests ausdrücklich nennen, damit `/speckit-tasks`
  Testaufgaben erzeugt.
- Prüfstufen (alle `--headless`, nie parallel):
  - Logik + Ladeprüfung: `.\tools\test.ps1` → `ERGEBNIS: 0 Fehler` – bei jeder Aufgabe.
  - Netzwerk/Integration: `.\tools\nettest.ps1` → `HOST_HASH = CLIENT_HASH`, `fails=0`.
  - Build + EXE: `.\tools\build.ps1`, danach `.\tools\exetest.ps1` (wie nettest).
  - 8 Spieler: `.\tools\nettest8.ps1` → jeder Gast `roster=8 players=8`.
  Netzwerk-, Build- und EXE-Tests laufen gebündelt alle paar Aufgaben und vor jedem Release;
  der 8-Spieler-Test bei Änderungen an Beitritt, Spielerliste oder Lobby und vor jedem Release.
- Das Spiel startet nur mit Fenster, wenn Nick darum bittet oder für einen Screenshot
  (`.\tools\shot.ps1`).

Begründung: Fehler im Koop-Zustand sind teuer zu finden; nur belegte Testergebnisse schaffen
Vertrauen in eine Version.

### V. Dokumentation

- Je Version MÜSSEN aktualisiert werden: `DEVELOPMENT_STATUS.md` (Abschnitt „Neu in X.Y.Z“,
  offene Aufgaben, Testzahlen), `TESTING.md` (Testbericht), `docs/FEATURE_MATRIX.md` und bei
  neuen Bedienelementen der Hilfe-Text in `scripts/ui/SettingsMenu.gd` (`help_text()`).
- Die Spielerdoku (`docs/BAUPLAENE.md`, `docs/SHABTI.md`, `docs/MONUMENTE.md`,
  `docs/STEUERUNG.md`, `docs/MASCHINEN.md`, `docs/UPGRADES.md`) wird mit `.\tools\docs.ps1` aus
  den Spieldaten erzeugt und NIE von Hand geändert.
- `GAME_VERSION`/`NET_PROTOCOL` in `Cfg.gd` und `export_presets.cfg` werden je Version
  hochgezählt. `SAVE_VERSION` plus Migration in `SaveSystem.migrate` NUR bei
  Spielstand-Änderungen.
- Neue Videobelege kommen mit Zeitstempel nach `docs/REFERENZ_VIDEOS.md`.

Begründung: Nick prüft jede Version nach; nachvollziehbare Doku und erzeugte Spielerdoku
verhindern, dass Daten und Beschreibung auseinanderlaufen.

### VI. Agentenkoordination

- Claude Code ist die zentrale Steuerung: zerlegt Aufträge, vergibt Teilaufgaben, prüft
  Ergebnisse und meldet Nick das Gesamtergebnis.
- Kiro-Codex arbeitet über den Agentbus nach `docs/AGENTBUS.md` (dessen Regeln haben Vorrang).
  OpenCode übernimmt klar abgegrenzte Aufgaben als `docs/aufgaben/A-xxx.md`.
- Jede delegierte Aufgabe MUSS enthalten: Ziel, erlaubte Dateien, Prüfbefehle,
  Abnahmekriterium. Zwei Agenten ändern NIE gleichzeitig dieselben Dateien.
- Ergebnisse werden anhand der tatsächlichen Änderungen (`git diff` der genannten Dateien) und
  der Testzeilen geprüft, bei Zweifel mit eigenem Testlauf. Korrekturen gehen als neue Aufgabe
  („Korrektur zu #id“). Fertig ist eine Agentbus-Aufgabe nur bei `status = done`.
- Hilfsagenten bekommen das günstigste Modell, das die Aufgabe sicher schafft (`CLAUDE.md`,
  Abschnitt „Modellwahl“).

Begründung: Eine zentrale Prüfung verhindert widersprüchliche Änderungen und ungeprüfte
Ergebnisse; klare Aufgabengrenzen sparen Tokens.

### VII. Kontrollierte Automatisierung

- Normale Entwicklungsarbeit läuft autonom: lesen, ändern, implementieren, testen, bauen,
  Fehler beheben, Doku pflegen, Agenten einsetzen – ohne Routinefragen an Nick.
- Nach erfolgreichen Tests committet und pusht Claude selbst, einzeilig im Format
  `vX.Y.Z: Kurzbeschreibung; NNN/NNN Logik, NN/NN Netzwerk` (ohne Co-Authored-By).
- Releases (GitHub) werden nur auf Auftrag von Nick veröffentlicht. Stehender Auftrag
  (Nick, 06.12.2026, bestätigt): „ab und zu“ ein Release `v1.N` – nach einem gebündelten
  Testlauf mit bestandenem EXE-Test und spürbaren Neuerungen (grob alle 5–10 Versionen), mit
  kurzen deutschen Release-Notizen. Eine EXE ohne bestandenen EXE-Test wird NIE veröffentlicht.
  Nick kann den Auftrag jederzeit widerrufen.
- `CLAUDE.md`, `.gitignore`, `.mcp.json` und die Agentbus-Konfiguration werden nicht
  überschrieben (`.gitignore`: höchstens eine Zeile anhängen und das melden). Bestehende
  Änderungen von Nick werden nie verworfen oder zurückgesetzt.
- Rückfragen nur bei Entscheidungen, die wirklich Nicks sind (Spielrichtung ohne Beleg,
  Installationen, endgültiges Löschen, Veröffentlichungen).

Begründung: Nick will zügigen Fortschritt ohne Unterbrechungen, behält aber die Kontrolle über
alles, was nach außen geht oder nicht rückgängig zu machen ist.

## Technische Rahmenbedingungen

- Engine **Godot 4.7.2** unter `build\godot\` (Skripte finden es über `tools/godot.ps1`);
  Sprache GDScript; Zielplattform Windows; Auslieferung als `PyramidCoop.exe` über
  `.\tools\build.ps1` (Exportvorlagen 4.7.2 nötig).
- Für `/speckit-plan` gilt als „Technical Context“: Language = GDScript (Godot 4.7.2),
  Testing = `tests/run_tests.gd` + `tests/AutoTest.gd` über `tools\*.ps1`, Storage =
  `SaveSystem` (JSON-Spielstand mit `SAVE_VERSION`), Target = Windows-Desktop,
  Project Type = Mehrspieler-Spiel (1–8 Spieler), Projektstruktur = bestehende Ordner
  (`scripts/`, `tests/`, `tools/`, `docs/`) statt `src/`.
- Skripte werden direkt aufgerufen (`.\tools\test.ps1`), nie über
  `powershell -ExecutionPolicy Bypass -File …` und ohne `$Variablen`, `;` oder `2>&1 |`.
- Nach einer neuen `class_name` zuerst den Klassen-Cache erneuern
  (`godot --headless --path . --editor --quit`).

## Spec-Driven Development

**Wann Spec Kit:** Neue Mechaniken, Gebäude, Bedienabläufe, Netzwerknachrichten und
Spielstand-Änderungen laufen über Spec Kit. **Direkt ohne Spec** (Ablauf aus `CLAUDE.md`,
„Arbeitsablauf je Version“): Wertkorrekturen aus Videobelegen, kleine Fehlerbehebungen,
reine Doku- oder Testanpassungen – überall dort, wo eine Spec mehr kostet als sie klärt.

**Ablauf je Feature** (Ordner `specs/NNN-name/`, kein eigener Git-Branch, Arbeit auf `main`):

1. Anforderung verstehen; `docs/REFERENZ_VIDEOS.md` prüfen.
2. `/speckit-specify` – Spec mit Referenzbelegen (`[V]/[A]/[B]`) und Testanforderungen.
3. `/speckit-clarify` nur bei echten Unklarheiten. Routinefragen werden mit begründeten
   Annahmen im Abschnitt „Assumptions“ beantwortet statt Nick zu fragen.
4. `/speckit-plan` – „Constitution Check“ gegen die Prinzipien I–VII.
5. `/speckit-tasks` – inklusive Testaufgaben, Versions- und Doku-Schritten.
6. `/speckit-analyze` – CRITICAL-Funde vor der Umsetzung beheben.
7. `/speckit-checklist` bei Bedarf (z. B. Netzwerk- oder Spielstand-Änderungen).
8. `/speckit-implement` – unabhängige Aufgaben ohne gemeinsame Dateien dürfen an Kiro-Codex
   (Prinzip VI).
9. Tests nach Prinzip IV; Fehler selbst beheben und erneut testen.
10. Änderungen prüfen (`git diff`), Doku nach Prinzip V aktualisieren.
11. Commit und Push nach Prinzip VII; der Spec-Ordner wird mit eingecheckt.

## Governance

- Diese Verfassung bündelt die verbindlichen Grundsätze für Spezifikation, Planung und
  Umsetzung. Laufende Arbeitsanweisungen und Befehle stehen in `CLAUDE.md`; beide MÜSSEN
  widerspruchsfrei bleiben. Bei einem Widerspruch entscheidet Nick, danach werden beide
  angeglichen.
- Änderungen an der Verfassung nur auf Wunsch oder mit Zustimmung von Nick, über
  `/speckit-constitution`, mit Sync Impact Report.
- Versionierung nach SemVer: MAJOR = Prinzip entfernt, neu definiert oder neu nummeriert;
  MINOR = Prinzip oder Abschnitt ergänzt bzw. wesentlich erweitert; PATCH = Klarstellungen.
- Jeder Plan (`/speckit-plan`), jede Analyse (`/speckit-analyze`) und jede Abnahme prüft die
  Prinzipien I–VII; Abweichungen MÜSSEN unter „Complexity Tracking“ begründet werden.

**Version**: 2.1.0 | **Ratified**: 2026-12-06 | **Last Amended**: 2026-12-06
