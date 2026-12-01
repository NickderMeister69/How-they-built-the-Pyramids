# A-012 · Bauplan-Liste: Reiter „Spaß und Chaos“ und Sonnensegel

**Bearbeiter:** OpenCode · **Status:** ABGENOMMEN (eine Kleinigkeit von Claude korrigiert)

## Ziel
In Version 0.8.9 gibt es drei neue Baupläne im Reiter „Spaß und Chaos“, und der Text des Sonnensegels hat sich geändert.
`docs/BAUPLAENE.md` soll das zeigen. Nur aus `scripts/core/Cfg.gd` abschreiben, nichts erfinden (siehe AGENTS.md, „Werte nie aus dem Kopf“).

## Erlaubte Dateien
- `docs/BAUPLAENE.md`
- diese Aufgabendatei: **nur** die Statuszeile oben ändern und unter der Überschrift „Bericht“ ganz unten schreiben.
  Die Datei **nie neu schreiben oder ersetzen** (siehe AGENTS.md).

## Grundlage (nur lesen)
`scripts/core/Cfg.gd`, Konstante `PLANS`: Einträge `horn`, `bastet`, `palmenschleuder`, `sonnensegel` mit den Feldern `name`, `cost`, `step`, `unlock`, `short`. Außerdem `GAME_VERSION`.

## Was zu tun ist
1. **Sonnensegel** (Abschnitt „Ausruhen & Trainieren“): nur die Beschreibung durch das neue `short` von `sonnensegel` ersetzen.
2. Neuer Abschnitt **ganz unten vor der Stand-Zeile**, genau so aufgebaut wie die anderen:
   ```
   ## Spaß und Chaos
   | Name | Preis | jedes weitere | frei ab | Beschreibung |
   |---|---|---|---|---|
   ```
   Darunter drei Zeilen in dieser Reihenfolge: `horn`, `bastet`, `palmenschleuder`.
   Format wie in der Datei: **Name | Preis | jedes weitere | frei ab | Beschreibung**
   (Preis = `cost`, jedes weitere = `+step`, frei ab = `unlock` oder „sofort“ bei 0, Zahlen ab 1000 mit Punkt, Beschreibung = `short` **wörtlich**).
   Vor `## Spaß und Chaos` steht eine Leerzeile, innerhalb der Tabelle keine.
3. Die Stand-Zeile auf die aktuelle Version aus `GAME_VERSION` setzen. Das Format der Zeile bleibt gleich.

## Arbeitsweise
- Jede Änderung als eigener kleiner Edit. Alle anderen Zeilen bleiben, wie sie sind.
- Jede Tabellenzeile beginnt mit `| ` und endet mit ` |`.
- Nur normale Bindestriche `-`, keine Sonderzeichen wie `‑` (U+2011).

## Abnahmekriterien
- 3 neue Zeilen und der neue Sonnensegel-Text stehen exakt wie in `Cfg.gd` drin; sonst ist nichts geändert.
- Status **oben** auf `FERTIG – WARTET AUF REVIEW`.

## Prüfen
In PowerShell ausführen (nicht mit der eigenen Suche):
```
(Select-String -Path docs\BAUPLAENE.md -Pattern '^\| (Horn des Pharaos|Bastet, die Tempelkatze|Palmenschleuder) \|' -CaseSensitive).Count
(Select-String -Path docs\BAUPLAENE.md -Pattern 'Spendet Schatten' -CaseSensitive).Count
git -c safe.directory='*' diff --stat docs/BAUPLAENE.md
```
Erwartet: 3, dann 0, dann eine Zeile mit `docs/BAUPLAENE.md` und **mehr eingefügten als gelöschten** Zeilen (etwa 8 rein, 2 raus).
Die Ausgabe **wörtlich** als Codeblock in den Bericht kopieren. Wenn ein Ergebnis abweicht: kurz schreiben, warum.

## Bericht
```
3
0
warning: in the working copy of 'docs/BAUPLAENE.md', LF will be replaced by CRLF the next time Git touches it
 docs/BAUPLAENE.md | 11 +++++++++--
 1 file changed, 9 insertions(+), 2 deletions(-)
```

## Review (Claude)
Abgenommen. Alle drei neuen Zeilen und der Sonnensegel-Text stimmen wörtlich mit `Cfg.gd`, die Tabelle ist sauber, der Prüf-Output ist drin.
Einzige Korrektur: Am Ende der Sonnensegel-Zeile stand ein überzähliges ` |`.
