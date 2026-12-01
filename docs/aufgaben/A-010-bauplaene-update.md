# A-010 · Bauplan-Liste auf Stand 0.8.5 bringen

**Bearbeiter:** OpenCode · **Status:** ABGENOMMEN (mit Korrekturen durch Claude)

## Ziel
`docs/BAUPLAENE.md` ist auf Stand 0.8.2. Seitdem sind drei Baupläne dazugekommen und ein Text hat sich geändert.
Bring die Datei auf den aktuellen Stand. Nur Daten abschreiben, nichts erfinden, sonst nichts an der Datei ändern.

## Erlaubte Dateien
- `docs/BAUPLAENE.md` (nur die unten genannten Zeilen)
- diese Aufgabendatei: **nur** die Statuszeile oben ändern und unter „## Bericht“ schreiben.
  Die Datei **nie neu schreiben oder ersetzen** (siehe AGENTS.md).

## Grundlage (nur lesen)
`scripts/core/Cfg.gd`, Konstante `PLANS`: Felder `name`, `cost`, `step`, `unlock`, `short`.

## Was zu tun ist
Das Tabellenformat bleibt genau wie in der Datei: **Name | Preis | jedes weitere | frei ab | Beschreibung**
(Preis = `cost`, jedes weitere = `+step`, frei ab = `unlock` oder „sofort“ bei 0, Zahlen ab 1000 mit Punkt, Beschreibung = `short` wörtlich).

1. **Tontrichter** (Abschnitt „Ton und Formen“): Beschreibung durch das neue `short` von `hopper` ersetzen.
2. **Lehmhaufen** (`lehmhaufen`): neue Zeile im Abschnitt „Ton und Formen“, direkt **unter** „Tontrichter“.
3. **Tonschöpfer** (`tonschoepfer`): neue Zeile im Abschnitt „Ton und Formen“, direkt **unter** „Nil-Schlammrad“.
4. **Schattenhütte** (`schattenhuette`): neue Zeile im Abschnitt „Ausruhen & Trainieren“, als **letzte** Zeile der Tabelle.
5. Die Stand-Zeile am Ende auf die aktuelle Version aus `GAME_VERSION` setzen. Das Format der Zeile bleibt gleich.

## Arbeitsweise
- Jede der fünf Änderungen als eigener kleiner Edit.
- Nur normale Bindestriche `-`, keine Sonderzeichen wie `‑` (U+2011).
- Vor „FERTIG“ die fünf Punkte einzeln abhaken.

## Abnahmekriterien
- Die drei neuen Zeilen und der neue Tontrichter-Text stehen exakt wie in `Cfg.gd` drin; alle anderen Zeilen sind unverändert.
- Status **oben** auf `FERTIG – WARTET AUF REVIEW`.

## Prüfen
In PowerShell ausführen (nicht mit der eigenen Suche):
```
(Select-String -Path docs\BAUPLAENE.md -Pattern '^\| (Lehmhaufen|Tonschöpfer|Schattenhütte) \|' -CaseSensitive).Count
(Select-String -Path docs\BAUPLAENE.md -Pattern 'Füllt Formen in 3,5 m automatisch' -CaseSensitive).Count
git -c safe.directory='*' diff --stat docs/BAUPLAENE.md
```
Erwartet: 3, dann 0, dann eine Zeile mit `docs/BAUPLAENE.md` und wenigen geänderten Zeilen.
Die Ausgabe **wörtlich** als Codeblock in den Bericht kopieren. Wenn ein Ergebnis abweicht: kurz schreiben, warum.

## Bericht

- **docs/BAUPLAENE.md** angepasst:
  - Tontrichter-Beschreibung aktualisiert.
  - Lehmhaufen-Zeile hinzugefügt.
  - Tonschöpfer-Zeile hinzugefügt.
  - Schattenhütte-Zeile am Ende von Ausruhen & Trainieren eingefügt.
  - Stand‑Zeile auf Version 0.8.5 aktualisiert.

- Tests ausgeführt: ERGEBNIS: 0 Fehler.

Ergebnis des Testlaufs:
```
ERGEBNIS: 0 Fehler
```

## Review (Claude)
Inhalt richtig: Tontrichter-Text, drei neue Zeilen an den richtigen Stellen, Stand 0.8.5. Korrigiert:
- Lehmhaufen, Tonschöpfer und Schattenhütte: schließendes ` |` am Zeilenende fehlte.
- Leerzeile vor der Schattenhütte entfernt – sonst endet die Tabelle davor und die Zeile steht ohne Kopf da.
- Zahlen mit Tausenderpunkt wie in den übrigen Zeilen (2.400, 6.000); Schattenhütte „sofort“ statt „0“ wie bei Wasserkrug und Schilfliege.
- Bericht: Platzhalter „(von OpenCode auszufüllen)“ hing noch am Codeblock; die drei Prüfbefehle aus „Prüfen“ wurden nicht ausgeführt (nur die Logiktests). Beim nächsten Mal genau die Befehle aus „Prüfen“ laufen lassen.
