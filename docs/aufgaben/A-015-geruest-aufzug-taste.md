# A-015 · Bauplan-Liste: Gerüste und Schrägaufzug; Steuerung: Taste T

**Bearbeiter:** OpenCode · **Status:** ERLEDIGT DURCH CLAUDE (0.9.10) – Nick am 03.12.2026: „mach du die aufgabe, nutze opencode nicht mehr“. Die Spielerdoku wird seit 0.9.10 aus den Spieldaten erzeugt (`tools\docs.ps1`).

## Ziel
Seit 0.9.4/0.9.5 gibt es drei neue Baupläne im Reiter „Pyramide“ (Baugerüst, Breites Baugerüst, Schrägaufzug) und eine neue Taste T („Gebäude aufheben (halten)“).
`docs/BAUPLAENE.md` und `docs/STEUERUNG.md` sollen das zeigen. Nur aus `scripts/core/Cfg.gd` und `scripts/autoload/Settings.gd` abschreiben, nichts erfinden (siehe AGENTS.md, „Werte nie aus dem Kopf“).

## Erlaubte Dateien
- `docs/BAUPLAENE.md`
- `docs/STEUERUNG.md`
- diese Aufgabendatei: **nur** die Statuszeile oben ändern und unter der Überschrift „Bericht“ ganz unten schreiben.
  Die Datei **nie neu schreiben oder ersetzen** (siehe AGENTS.md).

## Grundlage (nur lesen)
- `scripts/core/Cfg.gd`, Konstante `PLANS`: Einträge `geruest`, `geruest_breit`, `schlittenaufzug` mit den Feldern `name`, `cost`, `mult`, `unlock`, `short`. Außerdem `GAME_VERSION`.
- `scripts/autoload/Settings.gd`: Konstanten `DEFAULT_KEYS` und `BINDABLE` (Eintrag `carry`).

## Was zu tun ist
1. `docs/BAUPLAENE.md`, Abschnitt **„Pyramide“**: drei neue Zeilen **direkt unter** der Zeile „Maurermeißel“, in dieser Reihenfolge: `geruest`, `geruest_breit`, `schlittenaufzug`.
   Format wie die anderen Zeilen: **Name | Preis | jedes weitere | frei ab | Beschreibung**
   - Preis = `cost`; frei ab = `unlock` oder „sofort“ bei 0; Zahlen ab 1000 mit Punkt; Beschreibung = `short` **wörtlich**.
   - **jedes weitere:** Diese drei Pläne haben statt `step` das Feld `mult` (= 1.08). Dort **„+8 %“** eintragen, nicht „+0“.
2. Die Stand-Zeile in `docs/BAUPLAENE.md` (falls vorhanden) auf `GAME_VERSION` setzen.
3. `docs/STEUERUNG.md`, Tabelle **„Tasten“**: eine neue Zeile **direkt unter** „Abreißen / Shabti absetzen (halten) | Q“:
   `| Gebäude aufheben (halten) | T |` (Text aus `BINDABLE`, Taste aus `DEFAULT_KEYS`, `KEY_T` = T).
4. `docs/STEUERUNG.md`, Abschnitt **„Gut zu wissen“**: einen Punkt am Ende anfügen:
   `- Mit T gedrückt halten trägst du ein Gebäude samt Inhalt. Linksklick setzt es ab, R dreht, Q gedrückt halten packt es ein.`
5. Die Stand-Zeile in `docs/STEUERUNG.md` auf `GAME_VERSION` setzen.

## Arbeitsweise
- Jede Änderung als eigener kleiner Edit. Alle anderen Zeilen bleiben, wie sie sind.
- Jede Tabellenzeile beginnt mit `| ` und endet mit genau einem ` |` (nicht ` | |`).
- Nur normale Bindestriche `-`, keine Sonderzeichen wie `‑` (U+2011).

## Abnahmekriterien
- `docs/BAUPLAENE.md`: 3 neue Zeilen im Abschnitt „Pyramide“, Werte exakt wie in `Cfg.gd`, „+8 %“ in der Spalte „jedes weitere“.
- `docs/STEUERUNG.md`: 1 neue Tabellenzeile, 1 neuer Punkt, Stand-Zeile aktuell.
- Sonst ist nichts geändert. Status **oben** auf `FERTIG – WARTET AUF REVIEW`.

## Prüfen
In PowerShell ausführen (nicht mit der eigenen Suche):
```
(Select-String -Path docs\BAUPLAENE.md -Pattern '^\| (Baugerüst|Breites Baugerüst|Schrägaufzug) \|' -CaseSensitive).Count
(Select-String -Path docs\STEUERUNG.md -Pattern '^\| Gebäude aufheben \(halten\) \| T \|$').Count
(Select-String -Path docs\BAUPLAENE.md,docs\STEUERUNG.md -Pattern '\| \|$').Count
git -c safe.directory='*' diff --stat docs/BAUPLAENE.md docs/STEUERUNG.md
```
Erwartet: 3, dann 1, dann 0, dann zwei Dateizeilen mit **mehr eingefügten als gelöschten** Zeilen.
Die Ausgabe **wörtlich** als Codeblock in den Bericht kopieren. Wenn ein Ergebnis abweicht: kurz schreiben, warum.

## Bericht
