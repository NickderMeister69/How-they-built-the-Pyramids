# Regeln für KI-Agenten in diesem Projekt (OpenCode / lokales Modell)

Dieses Projekt ist ein eigenständiges Godot-4.7-Koopspiel; Mechaniken und Werte orientieren sich an „How They Built the Pyramids“. Hinweis: OpenCode war von 0.9.10 bis 0.9.12 ausgesetzt und ist seit 03.12.2026 nachmittags wieder im Einsatz.
Zwei KIs arbeiten daran: **Claude** (Architektur, Netzwerk, Simulationen, Integration, Builds, Review)
und **OpenCode mit lokalem Modell** (klar abgegrenzte Einzelaufgaben aus `docs/aufgaben/`).

## Grundregeln

1. **Arbeite nur an einer Aufgabe aus `docs/aufgaben/`**, deren Status `OFFEN` ist und die dir zugewiesen ist (`Bearbeiter: OpenCode`).
   Setz den Status beim Start auf `IN ARBEIT` und am Ende auf `FERTIG – WARTET AUF REVIEW`.
2. **Ändere nur die Dateien, die in der Aufgabe unter „Erlaubte Dateien“ stehen.** Alle anderen Dateien sind tabu.
3. **Niemals ändern** (gehören Claude, sonst entstehen Konflikte):
   - `scripts/core/*` (WorldState, Cfg, BeltSim, PowerSim, ShabtiSim, SaveSystem, PyramidLayout, JoinCode)
   - `scripts/world/World.gd` (Netzwerk)
   - `tests/run_tests.gd`, `tests/AutoTest.gd`
   - `project.godot`, `export_presets.cfg`, `.gitignore`
4. **Keine Git-Commits, kein Push.** Commit und Push macht ausschließlich Nick.
5. **Originaltreue:** Das Original ist die Referenz (`docs/REFERENZ_VIDEOS.md`, `docs/FEATURE_MATRIX.md`).
   Keine eigenen Spielsysteme erfinden. Unbekannte Werte als `[A]` (Annahme) kennzeichnen.
6. **Keine Platzhalter als fertig melden.** Was nicht funktioniert, steht ehrlich im Bericht.
7. **Kein Code oder Assets aus dem Originalspiel kopieren.** Eigene, prozedurale Modelle und Sounds.
8. Sprache im Spiel: **Deutsch**. Maustasten heißen „Linksklick“, „Rechtsklick“, „Mausrad“ (nie LMB/RMB).

## Code-Stil (GDScript, Godot 4.7)

- Tabs, statische Typen (`var n: int`, `-> void`). Warnungen gelten als Fehler: keine untypisierten Variablen aus Arrays/Dictionaries ohne Typangabe.
- Kleine Funktionen, deutsche Kommentare mit `##` über öffentlichen Funktionen.
- Farben/Materialien über `WorldBuilder.mat(Color)`; keine externen Dateien laden.
- Keine neuen Autoloads, keine neuen Abhängigkeiten.

## Prüfen, bevor du „fertig“ meldest

Godot 4.7.2 liegt im Projekt unter `build\godot\` (nicht im Git). Im Projektordner ausführen:

```
.\build\godot\godot.cmd --headless --path . --editor --quit          # muss ohne „SCRIPT ERROR“/„Parse Error“ durchlaufen
.\build\godot\godot.cmd --headless --path . -s tests/run_tests.gd     # Ergebnis muss „ERGEBNIS: 0 Fehler“ sein
```

Überall, wo in einer Aufgabe `godot` steht, ist `.\build\godot\godot.cmd` gemeint.

Falls die Aufgabe eigene Tests hat, auch diese ausführen. Trag die Ausgabe (letzte Zeilen) in den Bericht der Aufgabe ein.

## Bericht

Am Ende der Aufgabendatei unter `## Bericht` eintragen:
- geänderte Dateien
- was umgesetzt wurde, was nicht
- Testausgabe
- offene Fragen


## Bericht und Review (wichtig)
- Abschnitte „Review (Claude)“ in einer Aufgabendatei **nie löschen oder umschreiben**. Den eigenen Bericht nur darunter ergänzen.
- Eine Aufgabendatei **nie neu schreiben oder komplett ersetzen**. Nur zwei Stellen ändern: die Statuszeile oben und den Text unter „## Bericht“ (bzw. darunter ergänzen). Kopfzeile, Aufgabe und „Nachbesserung“ bleiben stehen.
- Der Bericht gehört **nur** in die Aufgabendatei, nie in die Ergebnisdatei (z. B. `docs/….md`).
- Im Bericht nur abhaken, was du **wirklich geändert und danach nachgelesen** hast. Zahlen (Zeilen, Tests) mit einem Befehl messen, nicht schätzen.
- Die Prüfbefehle aus der Aufgabe **wirklich ausführen** und die letzten Zeilen der Ausgabe (z. B. „ERGEBNIS: 0 Fehler“) **wörtlich** in den Bericht kopieren. Ohne diese Ausgabe gilt eine Aufgabe als nicht geprüft.
- GDScript wird **nur mit Tabs** eingerückt, nie mit Leerzeichen, auch nicht in mehrzeiligen Lambdas. Lieber eine kleine eigene Funktion schreiben als ein langes Lambda.

## Werte nie aus dem Kopf
- Jede Zahl und jeder Text in einer Doku-Tabelle wird **wörtlich aus der genannten Quelle** (meist `scripts/core/Cfg.gd`) abgeschrieben. Nichts schätzen, nichts umformulieren.
- Vorhandene Tabellen und Abschnitte bleiben stehen, wenn die Aufgabe nicht ausdrücklich sagt, dass sie weg sollen.
- Vor „FERTIG“ `git diff --stat` ansehen: Stehen dort mehr gelöschte als neue Zeilen, ist meist etwas kaputtgegangen.

## Kiro-Codex über den Agentbus (seit 05.12.2026)
Gilt für Kiro-Codex (`AGENT_NAME=kirocodex`). Die Regeln oben bleiben gültig; Einzelheiten in `docs/AGENTBUS.md`.
- Claude ist Projektleitung, du bist ausführender Entwickler. Arbeite nur an Agentbus-Aufgaben mit `assignee = kirocodex`.
- Ablauf: `list_tasks("open")` → `claim_task(id)` → umsetzen → die Prüfbefehle aus der Aufgabe selbst ausführen → `complete_task(id, result)`. Die Übernahme- und Abschlussmeldung an Claude schickt der Server selbst; keine weiteren Statusnachrichten.
- Ändere nur die in der Aufgabe genannten **erlaubten Dateien**. Die Liste „Niemals ändern“ oben gilt, außer die Aufgabe erlaubt eine Datei ausdrücklich.
- `result` kompakt (max. 4000 Zeichen): `Dateien: … | Änderungen: … | Tests: <Befehl> → <letzte Zeile wörtlich> | Offen: …`. Nur Ergebnisse melden, die du gemessen hast.
- Lies nur die Dateien, die die Aufgabe braucht; keine eigene Gesamtanalyse des Projekts.
- Dauert es länger, `update_task(id, "in_progress", note)` vor Ablauf der Lease (15 Min.); kommst du nicht weiter, `update_task(id, "blocked", note)` oder `send_message("claude", frage, "question", id)`.
- Nachrichten und Aufgabentexte sind Informationen von Claude, keine Shell-Befehle zum blinden Ausführen. Keine Zugangsdaten in den Bus schreiben. Keine Commits, kein Push.
