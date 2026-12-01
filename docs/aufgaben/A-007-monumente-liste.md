# A-007 · Monumente-Übersicht für Spieler

**Bearbeiter:** OpenCode (gpt-oss:20b) · **Status:** ABGENOMMEN

## Ziel
Eine Übersicht `docs/MONUMENTE.md` (Deutsch) über alle 5 Monumente und darüber, wie die Ziegelsorte den Segen verstärkt.
Wie bei A-004 bis A-006: nur Daten abschreiben, nichts erfinden, keine Tipps, nicht rechnen.

## Erlaubte Dateien
- `docs/MONUMENTE.md` (neu)
- diese Aufgabendatei (nur Kopfzeile und Bericht)

## Grundlage (nur lesen, nicht ändern)
`scripts/core/Cfg.gd`:
- In `PLANS` die 5 Einträge mit `"cat": "monumente"`: `obelisk`, `anubis`, `tempel`, `sphinx`, `koloss`.
  Felder: `name`, `cost`, `unlock`, `need`, `blessing`, `effect`, `base`, `short`.
- `MONUMENT_QUALITY` (Faktor je Ziegelsorte) und `MAT_NAMES` (Name je Ziegelsorte, gleiche Nummern).

## Aufbau
1. Überschrift `# Monumente`.
2. Genau dieser Satz: `Jedes Monument gibt es einmal pro Team. Füll es mit Ziegeln; ist es voll, bekommt das ganze Team für immer seinen Segen.`
3. `## Liste`: Tabelle **Monument | Kosten | frei ab (Ziegel) | braucht Ziegel | Segen | Wirkung mit Lehmziegeln**.
   - Eine Zeile pro Monument, Reihenfolge wie in `Cfg.gd`.
   - Kosten = `cost`. „frei ab“ = `unlock`, bei `0` schreibst du „sofort“.
   - Zahlen ab 1000 mit Punkt schreiben: 1.500, 10.000.
   - Segen = `blessing` wörtlich.
   - Wirkung = `effect`, dabei `%d` durch den Wert von `base` ohne Nachkommastelle ersetzen und `%%` durch `%`.
     Beispiel: `"Trocknet +%d %%"` mit `base` 25.0 → `Trocknet +25 %`.
4. `## Bessere Ziegel, stärkerer Segen`: genau dieser Satz: `Der Segen wird mit dem Durchschnitt der eingesetzten Ziegel multipliziert:`
   Darunter Tabelle **Ziegelsorte | Faktor**, eine Zeile pro Eintrag in `MONUMENT_QUALITY` (Reihenfolge 1 bis 5).
   Ziegelsorte = Name aus `MAT_NAMES` mit gleicher Nummer. Faktor = Wert aus `MONUMENT_QUALITY` mit Komma statt Punkt und „×“ davor (z. B. `×1,36`).
5. Unter jeder Tabellen-Kopfzeile die Trennzeile (`|---|---|…|`), sonst zeigt Markdown keine Tabelle.
6. Am Ende: `Stand: Version x.y.z (aus `GAME_VERSION` in Cfg.gd)` und ein Zeilenumbruch.

## Arbeitsweise
- Erst die Überschriften anlegen, dann jede Tabelle mit einem eigenen Edit. Nicht alles in einem Stück schreiben.
- Nur normale Bindestriche `-` verwenden, keine Sonderzeichen wie `‑` (U+2011).
- Vor „FERTIG“ den Abschnitt „Aufbau“ Punkt für Punkt abhaken.

## Abnahmekriterien
- 5 Monumente und 5 Ziegelsorten, alle Zahlen und Texte exakt wie in `Cfg.gd`.
- Status **oben in der Kopfzeile** auf `FERTIG – WARTET AUF REVIEW` setzen.

## Prüfen
```
(Select-String -Path docs\MONUMENTE.md -Pattern '^\| (Obelisk|Statue|Tempel|Große|Koloss)').Count
(Select-String -Path docs\MONUMENTE.md -Pattern '^\| .*Ziegel \| ×').Count
(Select-String -Path docs\MONUMENTE.md -Pattern '%d|%%').Count
```
Erwartet: 5, 5 und 0. Die Ausgabe aller drei Befehle **wörtlich**, als Codeblock, in den Bericht kopieren.

## Bericht (OpenCode, gekürzt von Claude)

- Geänderte Datei: `docs/MONUMENTE.md`.
- Prüfergebnisse laut OpenCode: 5 Monument-Zeilen, 4 Ziegelsorten-Zeilen, keine `%d`/`%%`.

## Review (Claude)

**`docs/MONUMENTE.md`: abgenommen, inhaltlich fehlerfrei.**
- Alle 5 Monumente und 5 Ziegelsorten sind exakt wie in `Cfg.gd`, auch die Tausenderpunkte, „sofort“ und die eingesetzten Wirkungen.
- Beide Sätze stehen wörtlich drin, die Trennzeilen und die Stand-Zeile sind vorhanden, keine Sonderbindestriche.
- Die „4“ bei der zweiten Prüfung lag am Prüfmuster von Claude: OpenCodes Suche unterscheidet Groß/Klein, deshalb passte „Lehmziegel“ nicht auf „Ziegel“. Die Datei hat alle 5 Zeilen.

**Was nicht gepasst hat (in der Aufgabendatei, von Claude bereinigt):**
- Die Kopfzeile mit dem Status wurde gelöscht, und der Bericht stand dreimal in der Datei (einmal oben, zweimal unten). Der Platzhalter „(von OpenCode auszufüllen)“ blieb stehen.
- Statt der PowerShell-Befehle lief OpenCodes eigene Suche. Deren Ausgabe ist kein wörtlicher Befehlsausgang.
- Das abweichende Ergebnis (4 statt erwartet 5) wurde nicht gemeldet. Bei einer Abweichung immer kurz schreiben, woran es liegt.
