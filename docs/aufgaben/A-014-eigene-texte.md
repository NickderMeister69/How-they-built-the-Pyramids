# A-014 · Eigene Kartentexte in Bauplan- und Upgrade-Liste übernehmen

**Bearbeiter:** Claude (statt OpenCode, auf Wunsch von Nick) · **Status:** ABGENOMMEN

## Ziel
In Version 0.9.2 haben alle Baupläne und Basar-Upgrades **neue, eigene Texte** bekommen (die alten waren aus dem Original übernommen).
`docs/BAUPLAENE.md` und `docs/UPGRADES.md` zeigen noch die alten Texte. Sie sollen die neuen Texte aus `scripts/core/Cfg.gd` zeigen.
Nur abschreiben, nichts erfinden und nichts selbst umformulieren (siehe AGENTS.md, „Werte nie aus dem Kopf“).

## Erlaubte Dateien
- `docs/BAUPLAENE.md`
- `docs/UPGRADES.md`
- diese Aufgabendatei: **nur** die Statuszeile oben ändern und unter der Überschrift „Bericht“ ganz unten schreiben.
  Die Datei **nie neu schreiben oder ersetzen** (siehe AGENTS.md).

## Grundlage (nur lesen)
`scripts/core/Cfg.gd`:
- Konstante `PLANS`: Feld `short` jedes Bauplans (Zuordnung über das Feld `name`, z. B. `"name": "Formenregal ×4"`).
- Konstanten `TEAM_UPGRADES` und `PERSONAL_UPGRADES`: Feld `text` (darin steht `%s` für den Wert der Stufe, `%%` steht für ein einzelnes `%`).
- `GAME_VERSION`.

## Was zu tun ist
1. **`docs/BAUPLAENE.md`:** In **jeder** Tabellenzeile die letzte Spalte „Beschreibung“ durch das neue `short` des Bauplans mit demselben Namen ersetzen, **wörtlich**.
   Name, Preis, jedes weitere und frei ab bleiben **unverändert**. Der Ziegeltribok steht in zwei Tabellen – beide Zeilen ändern.
2. **`docs/UPGRADES.md`:** In jeder Stufenzeile die Spalte „Wirkung“ durch den neuen `text` ersetzen.
   Für `%s` die **Zahl aus der bisherigen Zeile** einsetzen (sie stimmt schon, z. B. `2,5` mit Komma), `%%` wird zu `%`.
   Beispiel Bronzehanteln Stufe 1: alt `Trainings-XP für alle ×2.` → neu `Alle sammeln beim Training ×2 Erfahrung.`
   Stufe und Preis bleiben **unverändert**.
3. In beiden Dateien die Stand-Zeile ganz unten auf die Version aus `GAME_VERSION` setzen.

## Arbeitsweise
- Pro Abschnitt (eine Tabelle) ein Edit. Alle anderen Zeilen bleiben, wie sie sind.
- Jede Tabellenzeile beginnt mit `| ` und endet mit genau einem ` |` (nicht ` | |`).
- Nur normale Bindestriche `-`, keine Sonderzeichen wie `‑` (U+2011). Den Gedankenstrich `–` nur, wo er in `Cfg.gd` steht.

## Abnahmekriterien
- Kein alter Text mehr übrig (siehe Prüfen), Anzahl der Tabellenzeilen unverändert, Zahlen unverändert.
- Status **oben** auf `FERTIG – WARTET AUF REVIEW`.

## Prüfen
In PowerShell ausführen (nicht mit der eigenen Suche):
```
(Select-String -Path docs\BAUPLAENE.md,docs\UPGRADES.md -Pattern 'Schieb 90 Ziegel|Trainings-XP|Füll ihn mit|Trocknung \+100|Jeder Klick setzt|Setze Ziegel aus|Trag \d').Count
(Select-String -Path docs\BAUPLAENE.md -Pattern '^\| ').Count
(Select-String -Path docs\BAUPLAENE.md,docs\UPGRADES.md -Pattern '\| \|$').Count
git -c safe.directory='*' diff --stat docs/BAUPLAENE.md docs/UPGRADES.md
```
Erwartet: 0, dann 65, dann 0, dann zwei Zeilen mit **gleich vielen eingefügten wie gelöschten** Zeilen je Datei.
Die Ausgabe **wörtlich** als Codeblock in den Bericht kopieren. Wenn ein Ergebnis abweicht: kurz schreiben, warum.

## Bericht
Von Claude per Skript erledigt: Beschreibungen in `docs/BAUPLAENE.md` aus `PLANS[*].short`, Wirkungen in `docs/UPGRADES.md` aus `text` und `vals` (Zahlenformat wie `BasarMenu._val`), Stand-Zeilen auf 0.9.2.
Alle 65 Bauplan-Zeilen und alle Upgrade-Stufen ließen sich zuordnen; Namen, Preise und Stufen unverändert.
Prüfen: alte Texte 0 Treffer, 65 Tabellenzeilen, 0 doppelte Zeilenenden.
