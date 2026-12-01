# A-009 · Maschinen-Upgrades für Spieler

**Bearbeiter:** OpenCode (gpt-oss:20b) · **Status:** ABGENOMMEN (2 Runden, Form von Claude korrigiert)

## Ziel
Eine Übersicht `docs/MASCHINEN.md` (Deutsch) mit den Upgrades von **Polierrad** und **Goldschmiedetiegel** (Taste F an der Maschine), damit Freunde sehen, was jede Stufe bringt und kostet.
Wie bei A-004 bis A-008: nur Daten abschreiben, nichts erfinden, keine Tipps.

## Erlaubte Dateien
- `docs/MASCHINEN.md` (neu)
- diese Aufgabendatei: **nur** die Zeile mit dem Status oben ändern und den Abschnitt „Bericht“ unten ausfüllen. Nichts löschen, nichts doppelt einfügen.

## Grundlage (nur lesen, nicht ändern)
- `scripts/core/MachineSim.gd`, die Konstante `UPGRADES`. Für jede Maschine gibt es mehrere Upgrades mit
  `name`, `text`, `levels` (Werte je Stufe, Stufe 0 = gekauft), `costs` (Preis für Stufe 1, 2, …) und `fmt` (Einheit).
- Beim Polierrad stehen `levels` und `costs` als Namen von Konstanten da (z. B. `Cfg.POLIERRAD_TIME`).
  Die Zahlen dazu findest du in `scripts/core/Cfg.gd` (Zeilen mit `const POLIERRAD_…`).

## Aufbau
1. Überschrift `# Maschinen-Upgrades`.
2. Genau dieser Satz: `Schau eine Maschine an und drück F. Upgrades bezahlt ihr aus der Teamkasse, sie gelten für diese eine Maschine.`
3. `## Polierrad` und darunter `## Goldschmiedetiegel`, jeweils eine Tabelle **Upgrade | Was es ändert | Stufen | Kosten** mit Trennzeile `|---|---|---|---|`.
   Eine Zeile pro Upgrade, Reihenfolge wie in `UPGRADES`.
   - Upgrade = `name`.
   - Was es ändert = `text` wörtlich.
   - Stufen = alle Werte aus `levels`, mit ` → ` verbunden, Einheit nach `fmt`:

     | fmt | so schreiben (Beispiel) |
     |---|---|
     | `s` | `2 s` (Kommazahlen mit Komma: `1,4 s`) |
     | `x` | `×1` |
     | `seats` | `2 Plätze` |
     | `pct` | Wert × 100 als ganze Zahl mit `%/s`: `0.04` → `4 %/s` |
     | `chips` | `40 Goldsplitter` |

     Beispiel: `levels` `[2.0, 1.4, 0.9, 0.6]` mit `fmt` `s` → `2 s → 1,4 s → 0,9 s → 0,6 s`
   - Kosten = alle Werte aus `costs` mit ` / ` verbunden, ab 1000 mit Punkt: `1.200 / 2.500 / 4.000`.
4. Am Ende: `Stand: Version x.y.z (aus `GAME_VERSION` in scripts/core/Cfg.gd)` und ein Zeilenumbruch.

## Arbeitsweise
- Erst die Überschriften anlegen, dann jede Tabelle mit einem eigenen Edit.
- Nur normale Bindestriche `-`, keine Sonderzeichen wie `‑` (U+2011).
- Vor „FERTIG“ den Abschnitt „Aufbau“ Punkt für Punkt abhaken.

## Abnahmekriterien
- 3 Zeilen Polierrad, 5 Zeilen Goldschmiedetiegel, alle Zahlen exakt wie in den Dateien.
- Status **oben in der Kopfzeile** auf `FERTIG – WARTET AUF REVIEW` setzen. Die Kopfzeile bleibt sonst unverändert.

## Prüfen
In PowerShell ausführen (nicht mit der eigenen Suche):
```
(Select-String -Path docs\MASCHINEN.md -Pattern '^\| ' -CaseSensitive).Count
(Select-String -Path docs\MASCHINEN.md -Pattern 'Cfg\.|\[|\]' -CaseSensitive).Count
```
Erwartet: 12 (2 Tabellen mit je Kopf- und Trennzeile, dazu 3 + 5 Zeilen) und 0.
Die Ausgabe **wörtlich** als Codeblock in den Bericht kopieren. Wenn ein Ergebnis abweicht: kurz schreiben, warum.

## Bericht (OpenCode, Runde 2, gekürzt von Claude)

- Geänderte Datei: `docs/MASCHINEN.md`.
- Korrigiert: Behälter-Zeilen, Stand-Zeile auf 0.8.5.
- Prüfergebnisse laut OpenCode: 12 und 0.

## Review (Claude)

**Runde 1 – Nachbesserung:**
- Behälter-Zeilen lauteten `1 ×2 → 4`.
- Die Stand-Zeile war unvollständig.
- Der Bericht stand in `docs/MASCHINEN.md` statt hier.
- Die Prüfausgabe war nicht wörtlich.

**Runde 2 – abgenommen:**
- `docs/MASCHINEN.md` ist inhaltlich richtig: alle 8 Upgrades, Werte, Einheiten und Preise wie in `MachineSim.gd`/`Cfg.gd`.
- Was Claude noch korrigieren musste:
  - OpenCode hat **diese ganze Aufgabendatei durch seinen Bericht ersetzt**, inklusive Kopfzeile, Aufgabe und Nachbesserungs-Liste. Claude hat sie wiederhergestellt.
  - Der doppelte `## Bericht`-Abschnitt am Ende von `docs/MASCHINEN.md` war noch da (Punkt 3 der Nachbesserung). Claude hat ihn entfernt.

**Regel für die nächsten Aufgaben:** Aufgabendateien nie neu schreiben, nur die Statuszeile ändern und unter „Bericht“ ergänzen.
