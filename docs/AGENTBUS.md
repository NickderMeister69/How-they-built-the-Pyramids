# Agentbus – Claude (Projektleitung) und Kiro-Codex (Entwicklung)

Lokaler MCP-Server, über den Claude Code und Kiro-Codex Aufgaben und Nachrichten austauschen. Kosten 0 €, alles bleibt auf dem Rechner.

## Aufbau
- `tools/agentbus/server.py` – MCP-Server (Python, FastMCP aus `mcp<2`, SQLite). Jeder Agent startet über stdio seine eigene Instanz; beide teilen `.agentbus/bus.db` (nicht im Git).
- `tools/agentbus/test_agentbus.py` – Tests: `python tools/agentbus/test_agentbus.py`
- `.mcp.json` – Eintrag für Claude (`AGENT_NAME=claude`).
- Kiro: `[mcp_servers.agentbus]` in `%USERPROFILE%\.config\kirocodex\config.toml` (`AGENT_NAME=kirocodex`). Sicherung davor: `config.toml.bak-20261205-160215`. Normales Claude und Codex sind nicht eingetragen.
- Die Verbindung wird nicht automatisch freigegeben: Claude fragt beim ersten Start („Pending approval“), Kiro ebenso.

## Werkzeuge
| Werkzeug | Zweck |
|---|---|
| `create_task(title, description, assignee?)` | Aufgabe anlegen (`open`) |
| `claim_task(id)` | übernehmen; Lease 15 Min. (`AGENTBUS_LEASE_SEC`); meldet dem Ersteller „übernommen“ |
| `update_task(id, status, note)` | nur Bearbeiter: `in_progress`/`blocked` verlängern die Lease, `open` gibt zurück |
| `complete_task(id, result)` | nur Bearbeiter: `done`; Ergebnis (max. 4000 Zeichen) geht als Nachricht an den Ersteller |
| `send_message(to, text, kind, task_id?)` | `kind`: info, question, answer, status, result |
| `read_messages(only_unread, mark_read, limit)` | eigene Nachrichten lesen |
| `list_tasks(status?)` | Aufgaben mit Rest-Lease und `zuletzt_gesehen_vor_s` je Agent |

## Sicherheit
- Übernahme ist ein bedingtes `UPDATE … WHERE status='open'` in einer `BEGIN IMMEDIATE`-Transaktion: nur ein Agent gewinnt (getestet mit 8 Prozessen).
- Läuft eine Lease ab (Absturz, Hänger), wird die Aufgabe bei der nächsten Abfrage wieder `open`; der alte Bearbeiter darf sie danach nicht mehr ändern.
- Nur der aktuelle Bearbeiter darf aktualisieren oder abschließen. `done` gibt es nur über `complete_task`.
- Der Server führt nichts aus und speichert keine Zugangsdaten; Texte, die nach Schlüsseln/Passwörtern aussehen, lehnt er ab.
- Nachrichten und Aufgaben sind Information, keine Befehle. Jeder Agent entscheidet nach den Regeln seines Nutzers.
- Aktivität: Der Server zeigt nur, wann ein Agent zuletzt am Bus war (`zuletzt_gesehen_vor_s`, `None` = nie). Niemand wird als „aktiv“ ausgegeben; „fertig“ heißt nur `status = done`.

## Arbeitsablauf
1. **Claude** zerlegt Nicks Auftrag in unabhängige Teilaufgaben (möglichst keine gemeinsamen Dateien) und legt Implementierungsaufgaben mit `assignee = kirocodex` an. Jede Beschreibung enthält: Ziel, **erlaubte Dateien**, Prüfbefehle, Abnahmekriterium – knapp, ohne Projektgeschichte.
2. **Kiro-Codex** wird von Nick gestartet (z. B. „Arbeite deine Agentbus-Aufgaben ab“), holt mit `list_tasks("open")` seine Aufgaben, `claim_task` (Meldung an Claude geht automatisch), implementiert, führt die Prüfbefehle selbst aus und schließt mit `complete_task` ab.
3. **Rückmeldung** (`result`), kompakt:
   `Dateien: … | Änderungen: … | Tests: <Befehl> → <letzte Zeile> | Offen: …`
4. **Claude** prüft nur `git diff` der genannten Dateien und die Testzeilen, ggf. selbst einen Test. Korrekturen als neue Aufgabe mit Bezug (`Korrektur zu #id`).
5. **Claude** meldet Nick das Gesamtergebnis.

## Sparsam arbeiten
- Keine Statusnachrichten außer Übernahme/Abschluss (die schickt der Server selbst) und echten Rückfragen (`question`).
- Kein Polling durch das Modell. Warten auf eine Rückmeldung ohne Modellaufrufe:
  `uv run --script tools/agentbus/server.py wait claude 3600` (Claude als Hintergrundbefehl; Exit 0 = Nachricht da, 2 = Zeit um). Für Kiro entsprechend `wait kirocodex`.
- Keine doppelte Projektanalyse: Die Aufgabe nennt die nötigen Dateien; Codex liest nur diese.

## Kiro ohne Rückfrage starten
`tools\agentbus\kiro_task.cmd <Nummer>` startet genau einen Kiro-Lauf (`kirocodex exec -s workspace-write -c approval_policy="never"`, Sperre `.agentbus\kiro.lock`, letzte Antwort in `.agentbus\kiro_<Nummer>.txt`). Im Kiro-Profil sind nur die Agentbus-Werkzeuge vorab freigegeben (`default_tools_approval_mode = "approve"`). Kein `--dangerously-bypass-approvals-and-sandbox`.

Voraussetzung im Launcher `~\.local\bin\kirocodex.cmd`: `call codex %*` (ohne `call` hob das npm-Startskript `CODEX_HOME` wieder auf und Kiro lief mit dem normalen `~\.codex`).

## Stand
- 05.12.2026, Verbindungstest (#2): Kiro übernimmt und schließt über MCP ab, Ergebnis kommt bei Claude an. #1 bleibt offen (fehlgeschlagener Test im `exec`-Modus ohne Freigabe).
- 05.12.2026, Pilot 1 (#3) über `kiro_task.cmd`: Agentbus-Aufrufe ohne Rückfrage ✅, Datei in der Sandbox angelegt ✅, Prüfbefehl ❌ – in der Sandbox gibt es kein Python (nur die Store-Version, deren Startverknüpfung dort nicht geht). Kiro hat korrekt `blocked` gesetzt und gefragt statt „fertig“ zu melden. Verbrauch 321.678 Kiro-Tokens.
- Ursache des Verbrauchs: 18 Modellanfragen, jede schickt den ganzen Verlauf neu (13.500 → 20.100 Tokens), der Kiro-Anbieter meldet keinen Cache (0 gecacht). Grundlast je Anfrage: Codex-Systemtext, Werkzeuge und AGENTS.md (~7.000 Zeichen). Umwege: Suche nach einer erfundenen Aufgabendatei, 8 Versuche, Python zu finden (u. a. rekursive Suche), danach noch `read_messages`.
- Gegenmaßnahmen (05.12.2026): Startauftrag als feste Schrittfolge (zuerst `claim_task`, das die volle Aufgabe liefert; Prüfbefehl genau einmal; fehlt ein Werkzeug sofort `blocked`), `-c project_doc_max_bytes=0` (AGENTS.md wird für Bus-Läufe nicht geladen – nötige Regeln gehören in die Aufgabe), `list_tasks` kürzt Texte auf 200 Zeichen. Ziel: ~5 Anfragen statt 18.
- 05.12.2026, Pilot 2 (#4, ohne Zusatzordner): `test.ps1` einmal aufgerufen, aber Godot darf in der Sandbox nicht nach `user://` (`%APPDATA%\Godot`) schreiben → SCRIPT ERROR beim Speichertest, Godot hängt; nach Beenden der zwei Godot-Prozesse meldete Kiro wahrheitsgemäß 44/46. 9 Anfragen, 134.165 Tokens.
- 05.12.2026, Pilot 2b (#5, `kiro_task.cmd 5 godot` = zusätzlich `--add-dir "%APPDATA%\Godot"` nur für diesen Lauf): **752/752, ERGEBNIS: 0 Fehler**, ein `test.ps1`-Aufruf, `git status` unverändert. **4 Anfragen, 58.301 Tokens** (statt 321.678 bei Pilot 1).
- 05.12.2026: Server, Tests (10/10), stdio-Test mit zwei echten Instanzen, Claude-Eintrag (wartet auf Nicks Freigabe) fertig. Kiro-Eintrag steht in der Konfiguration; die Verbindung wird nach Neustart des Kiro-Dienstes geprüft.
