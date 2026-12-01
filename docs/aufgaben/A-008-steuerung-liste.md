# A-008 · Tastenliste für Spieler

**Bearbeiter:** OpenCode (gpt-oss:20b) · **Status:** ABGENOMMEN

## Ziel
Eine Übersicht `docs/STEUERUNG.md` (Deutsch) mit allen Tasten in der Standardbelegung, damit Freunde sie vor dem ersten Spiel nachlesen können.
Wie bei A-004 bis A-007: nur Daten abschreiben, nichts erfinden, keine Tipps.

## Erlaubte Dateien
- `docs/STEUERUNG.md` (neu)
- diese Aufgabendatei: **nur** die Zeile mit dem Status oben ändern und den Abschnitt „Bericht“ unten ausfüllen. Nichts löschen, nichts doppelt einfügen.

## Grundlage (nur lesen, nicht ändern)
`scripts/autoload/Settings.gd`:
- `BINDABLE`: Liste von Paaren `["aktion", "Bezeichnung"]`. Reihenfolge = Reihenfolge in deiner Tabelle.
- `DEFAULT_KEYS`: welche Taste jede Aktion im Standard hat.

## Aufbau
1. Überschrift `# Steuerung`.
2. Genau dieser Satz: `Das ist die Standardbelegung. Im Spiel kannst du jede Taste unter Einstellungen → Steuerung ändern; unter Einstellungen → Hilfe steht alles zum Nachlesen.`
3. `## Tasten`: Tabelle **Aktion | Taste** mit Trennzeile `|---|---|`, eine Zeile pro Eintrag in `BINDABLE` (22 Zeilen).
   - Aktion = die Bezeichnung (zweiter Wert im Paar), wörtlich.
   - Taste = Wert aus `DEFAULT_KEYS` für diese Aktion, übersetzt nach dieser Liste:

     | in Settings.gd | in die Tabelle schreiben |
     |---|---|
     | `KEY_W`, `KEY_E`, … (ein Buchstabe) | nur der Buchstabe: `W`, `E`, … |
     | `KEY_1` … `KEY_4` | `1` … `4` |
     | `KEY_SPACE` | `Leertaste` |
     | `KEY_SHIFT` | `Shift` |
     | `KEY_TAB` | `Tab` |
     | `KEY_ENTER` | `Enter` |
     | `KEY_ESCAPE` | `Esc` |
     | `-MOUSE_BUTTON_LEFT` | `Linksklick` |
     | `-MOUSE_BUTTON_RIGHT` | `Rechtsklick` |

4. `## Gut zu wissen`: genau diese zwei Zeilen als Liste:
   - `- Mit Ziegeln in der Hand zeigt eine Vorschau, wo der Ziegel auf der Pyramide landet.`
   - `- Die Taste für „Ansicht wechseln“ schaltet durch: Ego, Third-Person von hinten, Third-Person von vorne.`
5. Am Ende: `Stand: Version x.y.z (aus `GAME_VERSION` in scripts/core/Cfg.gd)` und ein Zeilenumbruch.

## Arbeitsweise
- Erst die Überschriften anlegen, dann die Tabelle mit einem eigenen Edit.
- Nur normale Bindestriche `-`, keine Sonderzeichen wie `‑` (U+2011).
- Vor „FERTIG“ den Abschnitt „Aufbau“ Punkt für Punkt abhaken.

## Abnahmekriterien
- 22 Tabellenzeilen, Bezeichnungen wörtlich, Tasten nach der Übersetzungsliste.
- Status **oben in der Kopfzeile** auf `FERTIG – WARTET AUF REVIEW` setzen. Die Kopfzeile bleibt sonst unverändert.

## Prüfen
In PowerShell ausführen (nicht mit der eigenen Suche):
```
(Select-String -Path docs\STEUERUNG.md -Pattern '^\| ' -CaseSensitive).Count
(Select-String -Path docs\STEUERUNG.md -Pattern 'KEY_|MOUSE_' -CaseSensitive).Count
```
Erwartet: 24 (Kopfzeile + Trennzeile + 22 Zeilen) und 0.
Die Ausgabe **wörtlich** als Codeblock in den Bericht kopieren. Wenn ein Ergebnis abweicht: kurz schreiben, warum.

## Bericht
- geänderte Dateien:
  - docs/STEUERUNG.md
- umgesetzt:
  - erstellt Steuerung-Dokument mit 22 Tabellenzeilen, korrekte Tastennamen, Gut zu wissen Abschnitt und Standzeile.
- Testausgabe:
  ```
  (Select-String -Path docs\STEUERUNG.md -Pattern '^\| ' -CaseSensitive).Count
  24
  (Select-String -Path docs\STEUERUNG.md -Pattern 'KEY_|MOUSE_' -CaseSensitive).Count
  0
  ```
- offene Fragen: keine.

## Review (Claude)

**Abgenommen ohne Korrekturen.** Alles geprüft:
- 22 Zeilen in der Reihenfolge von `BINDABLE`, Bezeichnungen wörtlich.
- Alle Tasten richtig übersetzt (W/S/A/D, Leertaste, Shift, Linksklick, Rechtsklick, E, F, G, R, Q, 1–4, B, V, Tab, Enter, Esc).
- Beide Sätze wörtlich, Trennzeile vorhanden, Stand-Zeile mit 0.8.4, keine Sonderbindestriche.
- Kopfzeile nur beim Status geändert, Bericht genau einmal, Prüfbefehle in PowerShell mit erwartetem Ergebnis (24 und 0).

Die erste Aufgabe, die OpenCode komplett nach Vorgabe erledigt hat.
