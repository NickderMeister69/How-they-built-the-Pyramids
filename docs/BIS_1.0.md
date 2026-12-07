# Bis 1.0 – Restliste (Stand 08.12.2026, Version 0.9.122; Punkte 1–5 erledigt)

Festgelegt von Nick am 07.12.2026: Wenn diese Punkte erledigt sind, ist das Spiel fertig (1.0). Alles andere (weitere Videoabgleiche, [A]-Werte schärfen) ist Nachtrag nach 1.0.

## Zu bauen
| Nr. | Was | Beleg / Stand | Aufwand |
|---|---|---|---|
| 1 | ✅ **Tretrad-Läufer sichtbar** | erledigt in 0.9.122 (Speichen nur an den Radkränzen, Screenshot `build\shots\tretrad3.png` mit 3 Läufern) | – |
| 2 | ✅ **Architektentisch-Posten „Goldener Ring“ und „Gravierter Fries“** | schon erledigt seit 0.9.68 (`Prestige.full_ring`, Fries 180/Ziegel [V], Ring 160/Ziegel [A]) | – |
| 3 | ✅ **Händler-Münzvarianten Sun of Ra (1.050) und Vergoldete Handschuhe (4.600)** | erledigt in 0.9.122 (`segen_ra_m`, `goldhandschuhe_m`, danach Preise × `trader_price_scale` [A]) | – |
| 4 | ✅ **Zwiebeln/Rettich** als Teeküchen-Zutat | erledigt in 0.9.122 (Karte 1.200 [A], Rezept Zwiebelwasser, Klettern +15 % [A]) | – |
| 5 | ✅ **Pharaos Eile** ×1,5 | schon erledigt seit 0.9.120 (`Prestige.TIME_MULTS[0]`, Tafelname „Flotte Dynastie“); 0.9.122 nur Prüfung | – |

## Abschluss
| Nr. | Was |
|---|---|
| 6 | ✅ Ziegenmilch-Preis: kein Widerspruch. Cfg 3.600 bei 22.018 Ziegeln × Skalierung (120 + 0,0513·N) ergibt bei 11.600 Ziegeln ≈ 2.060; beobachtet 1.850 [V vHK] liegt 10 % darunter, innerhalb der ±20 % Streuung je Besuch → Preis bleibt (08.12.2026) |
| 7 | Voller Test: `test`, `nettest`, `nettest8`, `build`, `exetest` (alle grün, SCRIPT-ERROR-Zeilen in den Logs gezählt) |
| 8 | Commit/Push (0.9.121 + 0.9.122) und GitHub-Release v1.6 (Spielstand 0.9.122; die GitHub-Releases laufen schon bis v1.5, GAME_VERSION bleibt 0.9.x) |
| 9 | Spielerdoku ist neu (docs.ps1 bei 0.9.122) |

## Bewusst nicht mehr vor 1.0
Sänftenlift-Upgrades, Meilenstein-Rundung ±2, T bei 3 und 6–8 Spielern, ob Online-Spieler oder alle zählen, weitere [A]-Werte, Steam-Beitritt per Code (verworfen).

## Schätzung
Stand 08.12.2026: Punkte 1–6 erledigt, offen nur Volltest, Commit, Release.
