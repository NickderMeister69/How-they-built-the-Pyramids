# Bericht 0.9.22 – Schlammschöpfrad nach Video

Auftrag: „mach weiter mit den aufgaben“. Umgesetzt ist offene Aufgabe 16 aus `DEVELOPMENT_STATUS.md`.

## Beleg (aus `docs/REFERENZ_VIDEOS.md`, keine neue Videoauswertung)
- Karte [V vG 1:47:22]: Das Rad steht in der Tongrube, schöpft 15 kg Lehm pro Minute und wirft ihn in Formen im Umkreis von 3,5 m. Man läuft selbst darin oder setzt zwei Shabti ein, dann schöpft es viermal so viel.
- Upgrades [V v5 2:38:11, LEVEL 2/11]:
  - Lehmleistung 2/5, ×1,6 → ×2,6 für 2.000
  - Trog 12 → 24 kg für 400
  - Gussweite 3,5 → 4,5 m für 300
  - Wurfintervall 0,6 → 0,4 s für 600
  - Grundleistung „250 g/s wie gekauft“
- Tooltip [V v5 2:52:35]: „Braucht 72 Belastung“ und „12 U/min ×2.12“. Im Original kann man es also auch über eine Welle antreiben. Der Eintrag in Aufgabe 16 („läuft ohne Welle“) stimmt deshalb nur halb: Es läuft ohne Welle, mit Welle läuft es schneller.

## Umsetzung
- **Cfg:** neue Werte `SCHLAMMRAD_*`:
  - 250 g/s
  - Bezugsdrehzahl 5,66 (= 12 / 2,12)
  - Läuferbonus 1,5
  - 2 Läufer
  - Wurf 500 g [A]
  - Randzuschlag 1,5 m [A]
  - die vier Upgrade-Reihen
  
  Der alte Wert von 600 g je Umdrehung ist entfernt.
- **MachineSim.UPGRADES.schlammrad:** Schöpfleistung, Trog, Wurfweite, Wurftakt. Die Höchststufe ergibt sich aus den Reihen zu 11 und passt damit zu „LEVEL 2/11“ [V]. Das Menü F ist das vorhandene `PolierradMenu`, ergänzt um die Zeile „Läufer n/2“.
- **PowerSim:** Das Schlammrad läuft jetzt über denselben Ablauf wie der Lehmbagger (`DIGGERS`, `_dredge`):
  - Leistung = 250 g/s × Welle × Schöpfleistung × Läufer.
  - Welle: `max(1, U/min / 5,66)`. Eine langsame Welle bremst also nicht [A].
  - Läufer: 1 + 1,5 je Läufer, höchstens 2. Gewöhnliche Shabti ergeben ×2,5 bzw. ×4 [V für ×4]. Eigenschaften wirken über `shabti_factor`.
  - Es wirft nur in Formen, nicht in Lehmtrichter.
  - Der Tooltip zeigt Trog, kg pro Minute, Welle, Läufer und Ziele. Die rote Zeile „Noch kein Antrieb“ entfällt beim Schlammrad.
- **World.req_crank / PlayerInteraction:** Mit E läuft man 20 s selbst im Rad und zählt wie ein Läufer [A, wie beim Lehmbagger]. Dazu kommt ein eigener Hinweis.
- **ShabtiSim.job_slots:** Das Schlammrad hat 2 Plätze. Shabti lassen sich wie beim Lehmbagger hineintragen.
- **Alte Spielstände:** Fehlende Upgrade-Stufen starten auf 1 (die vorhandene Migration in `WorldState`). Die Wurfweite zählt wie vor 0.9.22 ab dem Radrand (+1,5 m), deshalb laufen bestehende Anlagen weiter. Die Spielstand-Version bleibt 8.
- Version 0.9.22, Protokoll 38. Die Spielerdoku ist neu erzeugt.

## Tests
- Logik 615/615 (neu `_mudwheel0922_tests`, 13 Prüfungen). Ladeprüfung 0 Fehler.
- Netzwerk 193/193, Prüfsummen gleich (2206224993), fails=0.
  - Neu: Der Gast läuft im Rad (×2,5 kommt an), Upgrades und Läuferzeile sind beim Gast sichtbar.
  - Der erste Lauf scheiterte am vorhandenen Test „Lehm in die Formen“, weil das Regal 3,5 bis 5 m entfernt stand. Behoben durch den Randzuschlag (siehe oben).
- Screenshot `build\shots\schlammrad022.png` angesehen. Dabei fiel die falsche rote Zeile „Noch kein Antrieb“ auf. Sie ist entfernt, danach liefen die Logiktests erneut mit 615/615.
- EXE 0.9.22.0 gebaut.
- Nicht geprüft: Upgrade-Menü von Hand, Shabti als Läufer im echten Spiel.

## Für die Zweitprüfung
- Das Schlammrad ist jetzt deutlich stärker als vorher. Bei 8 U/min waren es 80 g/s, jetzt sind es ohne alles 250 g/s und mit zwei Läufern 1 kg/s. Das entspricht dem Video.
- Offen [A]: ob ein einzelner Läufer ×2,5 gibt, Stufen 4–5 und die übrigen Stufen 3, ob eine langsame Welle bremst, wie viel Lehm ein Wurf hat.
- Der Randzuschlag von 1,5 m ist eine Annahme, die alte Anlagen schützt. Der Lehmbagger hat keinen.
