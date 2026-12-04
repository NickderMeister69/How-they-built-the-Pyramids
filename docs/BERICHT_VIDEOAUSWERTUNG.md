# Bericht: Große Videoauswertung (04.12.2026)

Vorgezogen auf Nicks Wunsch („Videoauswertung jetzt“). Plan: `docs/PLAN_VIDEOAUSWERTUNG.md`. Alle Belege mit Zeitstempel stehen in `docs/REFERENZ_VIDEOS.md`, Abschnitt „Große Videoauswertung“.

## Was durchgesehen wurde
10 Abschnitte, je ein Lauf des Agents `video-auswertung` (Sonnet):
- vG 0:00–2:00 (vier Teile)
- v5 0:30–1:21
- vI 0:11–0:35 und 0:47–1:10
- vS 0:00–0:41
- v3 0:00–0:44

Die Rohberichte und Standbilder liegen nur lokal unter `build\video_frames\rest\` (nicht im Git).

## Übernommen in 0.9.29
| Thema | vorher | jetzt | Beleg |
|---|---|---|---|
| Schleifrad | 1.640 + 200 je Exemplar | 900 × 1,35 (1.215 / 1.640) | [V] vG 1:08:00, vG 1:30:48, v5 – die alte 1.640 war schon der Preis beim zweiten |
| Ritzbank | 900 + 100, frei ab 1.000 | 900 × 1,35, frei ab 1.500 | [V] vI 0:49:06, v3 0:16:36 |
| Fayenceofen | 2.800 + 400 | 2.000 × 1,4 (2.800 beim zweiten) | [V] v5 0:54:38, v5 1:42 |
| Ziegelspeicher (Lagerhaus) | 400 × 1,05 | 300 × 1,4 (420 beim zweiten) | [V] v3 0:16:08, vG 0:43:00, v5 |
| Handkurbel | 120 + 12 | 120 × 1,05 | [V] v5 1:05:00, 1:16:30 |
| Ziegelblide | 1.400 + 400 | 1.400 × 1,4 | [V] v5 1:20:30, 1:42 |
| Greifarm | frei ab 3.000 | frei ab 3.800 | [V] v3 0:34:36 |
| Splitter, Merger | frei ab 800 | frei ab 600 | [V] vS 0:27:36 |
| Perlbrause | 2 Minuten | 3 Minuten | Restzeit 2:48 sichtbar [V], Gesamtdauer [A] |
| Eigenschaft „Wasserscheu“ | fehlte | 40 % schwächer an Strömungsrad, Schlammschöpfrad, Waschpfanne, Schüttelsieb; ¼ weniger Lehm | Wirkung [V] vG 0:34:36, Lehm-Menge [A] |

## Bestätigt (nichts zu ändern)
- Eigenschaften Breite Schultern (+2 Ziegel / +300 g, 10 %), Zartgefühl 25 %, Hellwach 10 %, Schusselig 8 %, Glückskäfer 20 %, Genügsam.
- Formenregal 60 × 1,08, Tontrichter 150 × 1,25, Standventilator × 1,1, Ziegelkiste × 1,1.
- Freischaltung Schleifrad 1.500, Fayenceofen 2.601, Gold-Gebäude 5.002, Schüttelsieb 9.236, Sortierer 1.200.
- Mannschaft am Schleifrad abnehmend (×1, +0,6, +0,4).

## Gelesen, aber bewusst nicht übernommen
- **Handkurbel bei Breite Schultern:** Im Original kurbelt so ein Shabti 10 % kräftiger. Unsere Kurbel dreht fest mit 8 U/min und kennt keine Kraft, darum wirkt die Eigenschaft dort nicht.
- **Wurfmaschinen-Eigenschaften** („Eye of Horus“, „Gun-Shy“): Bei uns bedienen Shabti keine Wurfmaschinen.
- **Nur Namen ohne Wirkung gesehen:** Short Legs, Afraid of Heights, Heavy-Boned, Butterfinger, Featherweight, Sun-Dozer.

## Offen – Entscheidung von Nick nötig
1. **Wagen/Karren:** Das Original hat einen Wagen für 60 × 1,3 mit 30 Ziegeln und Upgrades (60 Ziegel für 150, Räder ×1,08 für 300). Unser Karren funktioniert anders. Angleichen oder so lassen?
2. **Upgrade-Stufen** – Lagerhaus, Tontrichter und Lehmhaufen umgesetzt in 0.9.31; offen bleibt der Polierstein (braucht einen Umbau). Ursprünglich: Upgrade-Stufen für Lagerhaus (400 → 1.000 für 800), Polierstein (Behälter ×2, Schrubbzeit 0,35 → 0,28 s, Mannschaft 2), Tontrichter (40 kg, 0,45 s, 4,5 m) und Lehmhaufen (80 kg). Das sind neue Upgrade-Reihen, aber die Werte sind belegt.
3. ~~**Fayenceofen mit Welle**~~ – umgesetzt in 0.9.30 (1 + U/min ÷ 32, höchstens ×2, 4 Belastung je U/min).
4. **Shabti am Polierstein** sitzen im Original auf Ziegelstufen [B]. Bei uns stehen sie (Arbeitsbewegung seit 0.9.28).

## Nicht gefunden (bleibt [A])
Formen auf Bändern, Preissteigerung beim Händler (nur „Prices change every visit“), höhere Stufen von Presse und Ofen, Zierband, Schrägaufzug, Nutzung der Sänfte, Rezepte der Teeküche, Werte des Tonschöpfers.
