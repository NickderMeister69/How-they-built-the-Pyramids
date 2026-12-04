# Bericht 0.9.31 – Upgrade-Reihen für Lehmtrichter, Lehmhaufen und Ziegelspeicher

(Lehmtrichter heißt im Original Tontrichter / Clay Hopper.)

## Was ist neu
Diese drei Gebäude lassen sich jetzt aufrüsten. Taste F öffnet dasselbe Upgrade-Menü wie bei den Maschinen, bezahlt wird aus der Teamkasse.

| Gebäude | Wert | Stufe 1 → 2 (Preis) [V] | weitere Stufen [A] |
|---|---|---|---|
| Lehmtrichter | Fassung | 20 → 40 kg (200) | 60 kg (600) |
| Lehmtrichter | Wurftakt | 0,6 → 0,45 s (250) | 0,35 s (700), 0,25 s (1.500) |
| Lehmtrichter | Wurfweite | 3,5 → 4,5 m (300) | 5,5 m (800), 6,5 m (1.600) |
| Lehmhaufen | Fassung | 40 → 80 kg (300) | 120 kg (900) |
| Ziegelspeicher | Fassung | 400 → 1.000 Ziegel (800) | 2.000 (2.500) |

- Der Lehmtrichter kommt zusammen auf Stufe x/9, wie im Video.
- Unser Trichter füllt die Formen gleichmäßig statt in einzelnen Würfen. Ein kürzerer Wurftakt macht ihn deshalb im gleichen Verhältnis schneller: 300 → 400 g/s [A].
- Die Tooltips zeigen die aktuelle Fassung und Reichweite sowie „F Upgrades“.
- Alte Spielstände starten auf Stufe 1.
- Protokoll 43.

## Nicht gemacht
Der Polierstein hat im Original Ein- und Ausgangsbehälter und eine Mannschaft. Unserer fasst nur einen Ziegel. Seine Upgrades kommen erst mit einem Umbau.

## Zum Prüfen
Einen Ziegelspeicher bauen und F drücken: Fassung 400 → 1.000 für 800. Danach zeigt der Tooltip „0 / 1000 Ziegel“.

## Tests
Logik 688/688 (16 neu), Netzwerk 197/197: Der Gast rüstet den Ziegelspeicher auf und sieht danach 1.000 Plätze. Den Stand des Netzwerktests mit der EXE nennt die Antwort an Nick.
