# Konsole

Die Konsole ist für den Notfall gedacht, zum Beispiel wenn etwas verbuggt ist, jemand feststeckt oder ein Fehler den Spielstand kaputt gemacht hat.

## Ein- und ausschalten
- **Nur der Host** schaltet die Konsole an oder aus: Einstellungen → Reiter **Spiel** → „Konsole erlauben (nur der Host)“.
- Im Hauptmenü gilt der Schalter für alle Spiele, die du selbst hostest. Im laufenden Spiel wirkt er sofort.
- Gäste sehen den Schalter ausgegraut und darunter, ob die Konsole gerade an oder aus ist.
- Standard: **aus**.

## Benutzen
- Ist die Konsole an, öffnet **jeder** Spieler sie mit **^** (die Taste links neben der 1). Die Taste lässt sich unter Einstellungen → Steuerung ändern.
- Befehl eintippen und Enter drücken. Mit Pfeil hoch/runter holst du frühere Eingaben zurück. **^** oder **Esc** schließt die Konsole.
- Groß- und Kleinschreibung ist egal. Umlaute gehen auch („zurück“ = „zurueck“).
- Der Host prüft und führt jeden Befehl aus. Jeder Befehl, der etwas ändert, erscheint für **alle** im Ereignisfeld, zum Beispiel „Konsole (Nick): geld 5000“.

## Befehle

| Befehl | Was er tut |
|---|---|
| `hilfe` | Zeigt alle Befehle. |
| `geld <Zahl>` | Legt Münzen in die Teamkasse, negativ nimmt welche heraus (höchstens 1.000.000 auf einmal). |
| `karten` | Listet die Händlerkarten mit ihrem Kürzel. |
| `karte <Kürzel>` | Gibt dem Team eine Händlerkarte gratis, z. B. „karte goldhandschuhe“. |
| `haendler` | Holt den Händler sofort an den Nil-Kai. |
| `befreien` | Setzt dich zurück ins Lager, wenn du irgendwo feststeckst. |
| `speichern` | Speichert das Spiel sofort. |
| `zurueck` | Lädt den zuletzt gespeicherten Stand. Alles seit dem letzten Speichern geht verloren. |
| `zurueck sicherung` | Lädt den Stand davor (die Sicherungskopie vom vorletzten Speichern). |

Kürzel der Händlerkarten (Stand 0.9.9): `goldhandschuhe`, `ras_almanach`, `sonnenobelisk`.

## Gut zu wissen
- Das Spiel speichert **jede Minute** von selbst. `zurueck` geht also höchstens etwa eine Minute zurück, `zurueck sicherung` etwa zwei. Ist ein Fehler früher passiert, hilft `zurueck` nicht mehr. Dann lieber die Welt neu laden oder den Fehler mit den anderen Befehlen ausgleichen.
- Beim Speichern wird der alte Stand zur Sicherungskopie. `zurueck sicherung` holt also den Stand vom vorletzten Speichern zurück.
- Nach `zurueck` bekommen alle Mitspieler den geladenen Stand sofort, niemand muss neu beitreten.

Stand: Version 0.9.9 (Befehle aus `COMMANDS` in `scripts/core/ConsoleCmd.gd`)
