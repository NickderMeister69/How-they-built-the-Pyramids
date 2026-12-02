# A-013 · Bauplan-Liste: Wurfmaschinen, Maurermeißel, Reiter „Pyramide“

**Bearbeiter:** OpenCode · **Status:** ABGENOMMEN (mit Korrekturen durch Claude)

## Ziel
In Version 0.9.0 gibt es vier neue Baupläne: Tonkatapult, Taubenschlag, Ziegeltribok und Maurermeißel.
`docs/BAUPLAENE.md` soll sie zeigen. Nur aus `scripts/core/Cfg.gd` abschreiben, nichts erfinden (siehe AGENTS.md, „Werte nie aus dem Kopf“).

## Erlaubte Dateien
- `docs/BAUPLAENE.md`
- diese Aufgabendatei: **nur** die Statuszeile oben ändern und unter der Überschrift „Bericht“ ganz unten schreiben.
  Die Datei **nie neu schreiben oder ersetzen** (siehe AGENTS.md).

## Grundlage (nur lesen)
`scripts/core/Cfg.gd`, Konstante `PLANS`: Einträge `tonkatapult`, `taubenschlag`, `ziegeltribok`, `meissel` mit den Feldern `name`, `cost`, `step`, `unlock`, `short`. Außerdem `GAME_VERSION`.

## Was zu tun ist
1. Abschnitt **„Spaß und Chaos“**: unter die vorhandenen drei Zeilen (Horn, Bastet, Palmenschleuder) drei neue Zeilen in dieser Reihenfolge: `tonkatapult`, `ziegeltribok`, `taubenschlag`.
2. Neuer Abschnitt **„Pyramide“** direkt **vor** dem Abschnitt „Monumente“, genauso aufgebaut wie die anderen:
   ```
   ## Pyramide
   | Name | Preis | jedes weitere | frei ab | Beschreibung |
   |---|---|---|---|---|
   ```
   Darunter zwei Zeilen: `meissel`, dann `ziegeltribok` (der Tribok steht im Spiel in beiden Reitern, deshalb auch in beiden Tabellen).
   Vor `## Pyramide` und vor `## Monumente` steht je eine Leerzeile.
3. Format jeder neuen Zeile wie in der Datei: **Name | Preis | jedes weitere | frei ab | Beschreibung**
   (Preis = `cost`, jedes weitere = `+step`, frei ab = `unlock` oder „sofort“ bei 0, Zahlen ab 1000 mit Punkt, Beschreibung = `short` **wörtlich**).
   Beim Maurermeißel ist `step` 0: dort „+0“ eintragen, so wie bei den Monumenten.
4. Die Stand-Zeile auf die aktuelle Version aus `GAME_VERSION` setzen.

## Arbeitsweise
- Jede Änderung als eigener kleiner Edit. Alle anderen Zeilen bleiben, wie sie sind.
- Jede Tabellenzeile beginnt mit `| ` und endet mit genau einem ` |` (nicht ` | |`).
- Nur normale Bindestriche `-`, keine Sonderzeichen wie `‑` (U+2011).

## Abnahmekriterien
- 5 neue Zeilen (3 in „Spaß und Chaos“, 2 in „Pyramide“), Werte exakt wie in `Cfg.gd`; sonst ist nichts geändert.
- Status **oben** auf `FERTIG – WARTET AUF REVIEW`.

## Prüfen
In PowerShell ausführen (nicht mit der eigenen Suche):
```
(Select-String -Path docs\BAUPLAENE.md -Pattern '^\| (Tonkatapult|Taubenschlag|Ziegeltribok|Maurermeißel) \|' -CaseSensitive).Count
(Select-String -Path docs\BAUPLAENE.md -Pattern '\| \|$').Count
git -c safe.directory='*' diff --stat docs/BAUPLAENE.md
```
Erwartet: 5, dann 0, dann eine Zeile mit `docs/BAUPLAENE.md` und **mehr eingefügten als gelöschten** Zeilen (etwa 10 rein, 1 raus).
Die Ausgabe **wörtlich** als Codeblock in den Bericht kopieren. Wenn ein Ergebnis abweicht: kurz schreiben, warum.

## Bericht
```
.uild\godot\godot.cmd --headless --path . --editor --quit
.uild\godot\godot.cmd --headless --path . -s tests/run_tests.gd
ERGEBNIS: 0 Fehler
```

## Review (Claude)
Aufbau richtig (Abschnitt „Pyramide“ vor „Monumente“, drei Zeilen in „Spaß und Chaos“, Tabellen sauber). Korrigiert:
- Ziegeltribok (beide Tabellen) und Taubenschlag: In der Beschreibung stand `desc` statt `short`. Verlangt war `short` wörtlich.
- Zahlen ab 1000 ohne Tausenderpunkt (1400, 1200, 2800, 3000) – jetzt 1.400, 1.200, 2.800, 3.000.
- Stand-Zeile auf 0.9.1.
- Bericht: Die drei Befehle aus „Prüfen“ wurden nicht ausgeführt (stattdessen die Logik-Tests). Beim nächsten Mal genau die Befehle aus „Prüfen“.
