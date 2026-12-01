# A-004 · Bauplan-Liste für Spieler

**Bearbeiter:** OpenCode · **Status:** FERTIG – WARTET AUF REVIEW

## Ziel
Eine Übersicht `docs/BAUPLAENE.md` (Deutsch) mit **allen Bauplänen**, die im Spiel gebaut werden können.
Freunde sollen nachschlagen können, was es gibt, was es kostet und ab wann es freigeschaltet wird.

## Erlaubte Dateien
- `docs/BAUPLAENE.md` (neu)

## Grundlage (nur lesen, nicht ändern)
- `scripts/core/Cfg.gd`:
  - `PLAN_CATS`: Reiter und ihre Reihenfolge
  - `PLANS`: alle Baupläne mit `name`, `cat`, `cost`, `step`, `unlock` und `short`

## Aufbau
- Eine Überschrift pro Reiter, in der Reihenfolge von `PLAN_CATS`. Den Anzeigenamen nimmst du aus `PLAN_CATS`, z. B. „Förderbänder“.
- Darunter eine Tabelle mit den Spalten: **Name | Preis | jedes weitere | frei ab | Beschreibung**
  - Preis = `cost`, jedes weitere = `+step`, frei ab = `unlock` Ziegel (bei 0: „sofort“), Beschreibung = `short` **wörtlich**.
  - Zahlen mit Tausenderpunkt schreiben: 1.640, nicht 1640.
- Reiter ohne Baupläne weglassen.
- Am Ende ein Satz: „Stand: Version x.y.z (aus `GAME_VERSION` in Cfg.gd)“.

## Abnahmekriterien
- **Jeder** Eintrag aus `PLANS` steht genau einmal in der Liste, keiner fehlt und keiner ist erfunden.
- Alle Zahlen und Texte stimmen exakt mit `Cfg.gd` überein.
- Keine eigenen Erklärungen oder Tipps dazuschreiben, nur die Daten.

## Prüfen
Zähl die Einträge in `PLANS` mit einem Befehl und vergleich das mit der Zahl der Tabellenzeilen. Beide Zahlen gehören in den Bericht.
Zum Beispiel in PowerShell:
```
(Select-String -Path scripts\core\Cfg.gd -Pattern '^\s+"[a-z_]+": \{"name":').Count
(Select-String -Path docs\BAUPLAENE.md -Pattern '^\| (?!Name \|)').Count
```
Die Ausgabe beider Befehle wörtlich in den Bericht kopieren.

## Bericht

(Select-String -Path scripts\core\Cfg.gd -Pattern '^\s+"[a-z_]+": \{"name":').Count
36
(Select-String -Path docs\BAUPLAENE.md -Pattern '^\| (?!Name \|)').Count
36
