# Bericht 0.9.23 – Shabti-Haltungen bei Nickerchen, Innehalten und Stolpern

Auftrag: weiter mit den offenen Aufgaben (Nick ist 2 h weg, alles automatisch). Nächster Punkt aus `docs/UEBERGABE.md`: Haltung der Shabti-Figur beim Schlafen und Stolpern.

## Grundlage
- Nickerchen, Innehalten und Stolpern gibt es seit 0.9.19 (Eigenschaften [V], Zeiten [A]). Bisher war das nur im Status-Text zu sehen, die Figur blieb aufrecht stehen.
- Wie die Figuren im Original dabei aussehen, ist nicht ausgewertet. Die Haltungen sind deshalb **eigenes Aussehen**, es wurden keine Werte erfunden.

## Umsetzung
- `ShabtiSim`: Das neue Feld `pose` wird beim Nickerchen auf `nap`, beim Innehalten auf `think` und beim Stolpern auf `trip` gesetzt. Ist die Pause vorbei, wird es wieder leer.
  - `_sync_key` fasst zusammen, was Gäste sehen müssen (Status, Ladung, Lehm, Haltung). Ändert sich davon etwas, geht der Shabti wie bisher mit `ev_shabti` an alle.
- `ShabtiView`: `pose_tilt` gibt die Neigung um die Füße vor, die Figur gleitet hinein. Beim Stolpern geht das schnell.
  - Nickerchen: leicht nach vorn, ruhiges Atmen, „z z z“ seitlich neben dem Kopf.
  - Innehalten: zur Seite geneigt.
  - Stolpern: flach nach vorn, davor ein Lehmfleck, keine Ladung.
- Version 0.9.23, Protokoll 39 (neues Feld im Shabti). Die Spielstand-Version bleibt 8. Alte Shabti haben kein `pose` und stehen damit aufrecht.

## Tests
- Logik 621/621 (neu `_poses0923_tests`, 6 Prüfungen).
- Netzwerk 194/194, Prüfsummen gleich (1217949600), fails=0. Neu: `TEST_TRIP`, gestolperter Shabti liegt beim Gast.
- Screenshot `build\shots\haltungen023.png` angesehen. Im ersten Bild überdeckte das „z z z“ den Namen. Es sitzt jetzt seitlich, danach liefen die Logiktests erneut.
- EXE 0.9.23.0 gebaut.

## Für die Zweitprüfung
- Ein Shabti mit Arbeitsposten im Landesinneren nickt auch ein. Die Figur zeigt das jetzt sichtbar. Ob das Original eine Schlafanzeige hat, ist nicht belegt.
- Wird ein schlafender Shabti aufgehoben und wieder abgesetzt, bleibt die Haltung bis zum Ende der Pause erhalten.
