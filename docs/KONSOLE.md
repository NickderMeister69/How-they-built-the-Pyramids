# Konsole

Die Konsole ist für den Notfall gedacht, zum Beispiel wenn etwas verbuggt ist, jemand feststeckt oder ein Fehler den Spielstand kaputt gemacht hat.

## Ein- und ausschalten
- **Der Host** darf die Konsole immer benutzen (seit 0.9.11).
- Für **Gäste** schaltet nur der Host sie frei: Einstellungen → Reiter **Spiel** → „Konsole für Gäste erlauben (nur der Host)“.
- Im Hauptmenü gilt der Schalter für alle Spiele, die du selbst hostest. Im laufenden Spiel wirkt er sofort.
- Gäste sehen den Schalter ausgegraut und darunter, ob die Konsole für Gäste gerade an oder aus ist.
- Standard: für Gäste **aus**.

## Benutzen
- Der Host öffnet sie mit **Strg+K**, Gäste ebenso, wenn der Host sie freigegeben hat. Die Taste lässt sich unter Einstellungen → Steuerung ändern.
- Befehl eintippen und Enter drücken. Mit Pfeil hoch/runter holst du frühere Eingaben zurück. **Strg+K** oder **Esc** schließt die Konsole.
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

Kürzel der Händlerkarten (Stand 0.9.18): `goldhandschuhe`, `ras_almanach`, `sonnenobelisk`, `leinenhandschuhe`, `lederhandschuhe`, `belebungsrolle`, `montu_gewichte`, `schilflaeufer`, `segen_thoth`, `segen_strom`, `segen_ra`, `segen_nil`, `zutat_gerste`, `zutat_ziegenmilch`, `zutat_sirup`, `zutat_honig`, `proviant_brause`, `shabti_tausch`, `segen_haendler`, `zutat_zwiebeln`, `segen_ra_m`, `goldhandschuhe_m` (die beiden letzten sind Münzfassungen von `segen_ra` und `goldhandschuhe` und wirken genauso). Ein Segen hält 10 Minuten; ein zweites Mal gibt weitere 10 Minuten. `proviant_brause` stellt eine Kiste mit 6 Flaschen an den Kai (geht nur, wenn ein Kai steht).

## Gut zu wissen
- Das Spiel speichert **jede Minute** von selbst. `zurueck` geht also höchstens etwa eine Minute zurück, `zurueck sicherung` etwa zwei. Ist ein Fehler früher passiert, hilft `zurueck` nicht mehr. Dann lieber die Welt neu laden oder den Fehler mit den anderen Befehlen ausgleichen.
- Beim Speichern wird der alte Stand zur Sicherungskopie. `zurueck sicherung` holt also den Stand vom vorletzten Speichern zurück.
- Nach `zurueck` bekommen alle Mitspieler den geladenen Stand sofort, niemand muss neu beitreten.

Stand: Version 0.9.9 (Befehle aus `COMMANDS` in `scripts/core/ConsoleCmd.gd`)
