# A-017 · Spielerdoku prüfen: Steht alles drin, was im Spiel ist?

**Bearbeiter:** OpenCode · **Status:** FERTIG – WARTET AUF REVIEW

## Ziel
Die Spielerdoku (`docs/BAUPLAENE.md`, `docs/MASCHINEN.md`, `docs/MONUMENTE.md`, `docs/SHABTI.md`, `docs/STEUERUNG.md`, `docs/UPGRADES.md`) wird aus den Spieldaten erzeugt (`scripts/core/DocsGen.gd`). Prüfe, ob **alles, was es im Spiel gibt, darin vorkommt**, und schreib eine Liste der Lücken.
**Diese Aufgabe ändert keine Datei außer dem Bericht.** Die Doku selbst nicht von Hand ändern, sie wird überschrieben. Lücken behebt Claude in `DocsGen.gd`.

## Erlaubte Dateien
- nur diese Aufgabendatei: die Statuszeile oben ändern und unter der Überschrift „Bericht“ ganz unten schreiben. Die Datei **nie neu schreiben oder ersetzen** (siehe AGENTS.md).

## Grundlage (nur lesen)
- `scripts/core/Cfg.gd`: `PLANS` (alle Baupläne; Einträge mit `"hidden": true` gehören nicht in die Doku), `TEAM_UPGRADES` und `PERSONAL_UPGRADES`, `SHABTI_TRAITS` (Shabti-Eigenschaften), Monumente (`PLANS` mit `cat: "monumente"`).
- `scripts/core/MachineSim.gd`: Konstante `UPGRADES` (Maschinen-Upgrades je Maschine).
- `scripts/autoload/Settings.gd`: `BINDABLE` (alle Tasten).
- die sechs Doku-Dateien oben.

## Was zu tun ist
Für jede Liste prüfen und das Ergebnis in den Bericht schreiben:
1. **Baupläne:** Steht jeder Eintrag aus `Cfg.PLANS` (ohne `hidden`) mit seinem `name` in `docs/BAUPLAENE.md`? Stimmen Preis (`cost`) und „frei ab“ (`unlock`)?
2. **Maschinen-Upgrades:** Steht jede Maschine aus `MachineSim.UPGRADES` (z. B. `polierrad`, `tonschoepfer`) mit jedem ihrer Werte (`name`) in `docs/MASCHINEN.md`?
3. **Team- und eigene Upgrades:** Steht jedes Upgrade aus `TEAM_UPGRADES` und `PERSONAL_UPGRADES` mit seinem `name` in `docs/UPGRADES.md`?
4. **Monumente:** jedes Monument aus `PLANS` mit `cat: "monumente"` in `docs/MONUMENTE.md`?
5. **Shabti:** jede Eigenschaft aus `SHABTI_TRAITS` (Name) in `docs/SHABTI.md`?
6. **Tasten:** jeder Eintrag aus `Settings.BINDABLE` (der Text) in `docs/STEUERUNG.md`?
7. **Steht in der Doku etwas, das es im Spiel nicht (mehr) gibt?**

## Regeln
- Namen **wörtlich** vergleichen (Groß/Klein, Umlaute, „×“). Nichts schätzen: Jede gemeldete Lücke mit Datei und Schlüssel belegen, z. B. „`PLANS.fan` (Wedelständer) fehlt in BAUPLAENE.md“.
- Findest du nichts, schreib ausdrücklich „keine Lücke“ für die Liste.

## Abnahmekriterien
- Bericht mit den Punkten 1–7, je „keine Lücke“ oder eine Liste der Lücken mit Beleg.
- Keine andere Datei geändert. Status **oben** auf `FERTIG – WARTET AUF REVIEW`.

## Prüfen
In PowerShell im Projektordner ausführen:
```
git -c safe.directory='*' status --short
```
Erwartet: nur diese Aufgabendatei ist durch dich geändert. Die Ausgabe **wörtlich** in den Bericht kopieren.

## Bericht
