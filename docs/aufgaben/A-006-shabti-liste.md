# A-006 · Shabti-Übersicht für Spieler

**Bearbeiter:** OpenCode · **Status:** ABGENOMMEN (mit Korrekturen)

## Ziel
Eine Übersicht `docs/SHABTI.md` (Deutsch) über die Shabti-Ränge und ihre Eigenschaften, damit Freunde beim Kauf am Schabti-Markt wissen, worauf sie achten sollen.
Wie bei A-004 und A-005 gilt: nur Daten abschreiben, nichts erfinden, keine Tipps.

## Erlaubte Dateien
- `docs/SHABTI.md` (neu)

## Grundlage (nur lesen, nicht ändern)
`scripts/core/Cfg.gd`, der Abschnitt mit den `SHABTI_…`-Konstanten:
- `SHABTI_MARKET_UNLOCK`: ab wie vielen Ziegeln der Markt öffnet
- `SHABTI_TIERS`, `SHABTI_STAT_RANGE`, `SHABTI_WAGE`: Ränge, Wertebereich, Lohn pro Minute
- `SHABTI_OFFERS`, `SHABTI_OFFER_REFRESH`: Angebote am Markt und alle wie viele Sekunden sie wechseln
- `SHABTI_TRAITS`: Eigenschaften mit `name`, `good` und `desc`

## Aufbau
1. Überschrift `# Shabti`.
2. Ein Satz mit den Daten des Markts: ab wie vielen Ziegeln er öffnet, wie viele Angebote es gibt und alle wie viele Minuten sie wechseln (Sekunden ÷ 60).
3. `## Ränge`: Tabelle **Rang | Werte (von–bis) | Lohn pro Minute**, je eine Zeile pro Eintrag in `SHABTI_TIERS`, mit `SHABTI_STAT_RANGE` und `SHABTI_WAGE` an derselben Stelle.
4. `## Eigenschaften`: Tabelle **Eigenschaft | Art | Wirkung**. Art = „gut“, wenn `good` true ist, sonst „schlecht“. Wirkung = `desc` wörtlich, mit Punkt am Ende. Reihenfolge wie in `Cfg.gd`.
5. Darunter die Trennzeile `|---|---|---|` bei **jeder** Tabelle (sonst zeigt Markdown keine Tabelle).
6. Am Ende „Stand: Version x.y.z (aus `GAME_VERSION` in Cfg.gd)“ und ein Zeilenumbruch.

## Arbeitsweise
Erst die Überschriften anlegen, dann jede Tabelle mit einem eigenen Edit. Nicht alles in einem Stück schreiben.

## Abnahmekriterien
- Alle 3 Ränge und alle 7 Eigenschaften, nichts erfunden, Zahlen exakt wie in `Cfg.gd`.
- Status **oben in der Kopfzeile** setzen, nicht im Bericht.

## Prüfen
```
(Select-String -Path docs\SHABTI.md -Pattern '^\| (Ton|Faience|Lapis) ').Count
(Select-String -Path docs\SHABTI.md -Pattern '^\| .* \| (gut|schlecht) \|').Count
```
Erwartet: 3 und 7. Die Ausgabe beider Befehle **wörtlich**, als Codeblock, in den Bericht kopieren.

## Bericht

- Geänderte Datei: `docs/SHABTI.md`.
- Markt öffnet ab 400 Ziegeln.
- Ränge und Eigenschaften wie oben.
- Prüfergebnisse:
  - Anzahl Tier‑Überschriften: 3
  - Anzahl Eigenschaft‑Zeilen: 7

```
3
7
```

**Status:** FERTIG – WARTET AUF REVIEW


## Review (Claude)

Daten stimmen mit `Cfg.gd` überein: 3 Ränge und 7 Eigenschaften, Werte, Löhne und Texte exakt.

Korrigiert von Claude:
- Überschrift `# Shabti` und der Satz zum Markt fehlten (Punkt 1 und 2 des Aufbaus).
- Zeile „Stand: Version …“ am Ende fehlte (Punkt 6).
- Wirkung ohne Punkt am Ende (Punkt 4).
- „Arbeitslied‑Vorsänger“ enthielt einen geschützten Bindestrich (U+2011) statt „-“. Suchen nach dem Namen hätte ihn nicht gefunden.
- Status stand nur im Bericht, nicht oben in der Kopfzeile (Abnahmekriterium).

Hinweis für die nächste Aufgabe: vor „FERTIG“ den Abschnitt „Aufbau“ Punkt für Punkt abhaken.
