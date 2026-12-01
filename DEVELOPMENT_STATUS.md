# Entwicklungsstand

**Version 0.1.0 · 01.12.2026 · Phasen 1–4 abgeschlossen, Phase 5 begonnen**

## Abgeschlossen (getestet)

- Referenzanalyse und Feature-Matrix (`docs/FEATURE_MATRIX.md`)
- Godot-4.7.2-Projekt, Architektur, Windows-Export (`build/windows/PyramidCoop.exe`, 109 MB, eine Datei)
- Ego-Steuerung: Laufen, Rennen, Springen/Stufen erklimmen, Werkzeugwechsel 1/2/3
- Welt: Wüste, Nil mit Lehmufer, Palmen, Felsen, Licht/Schatten, Nebel
- Produktionskette: Lehm schöpfen (200 g/Klick, Schale 600 g) → Lehmform (600 g) → Trocknung → Ziegel
- Inventar: Lehmschale, Ziegelstapel (Kapazität durch Stärke)
- Pyramide: 23.426 einzelne Ziegel mit Zustand, Stützregel, Ebenenfortschritt, GPU-Instancing
- Transport: Tragen, Werfen und Fallenlassen (Jolt-Physik), Aufheben
- Lager: Kiste (20 Ziegel)
- Bauen mit Hammer: Bauplan-Menü (Tabs Q/E, Suche F), Vorschau, Drehen, Verkaufen (100 %/50 %)
- Automatisierung (erste Stufe): Standventilator beschleunigt Trocknung, Lehmtrichter füllt Formen
- Upgrades: Körpertraining Stärke/Tempo (Teamkasse)
- Münzökonomie: Ebenenwert × Materialfaktor
- Multiplayer: Host/Join per Code oder IP, UPnP, Server-Autorität, Snapshot + Deltas, Pose-Interpolation, Chat, Spielerliste, Konfliktbehandlung, Reconnect über Spielernamen
- Speichern: Autosave 60 s, beim Verlassen/Beenden, atomisch mit Backup, versioniert
- Menüs: Haupt-, Weltauswahl, Beitreten, Einstellungen (Spiel/Grafik/Audio), Pause, Einladen, Baupläne, Training
- Prozedurale Soundeffekte (Schöpfen, Gießen, Setzen, Aufprall, Kauf, Fehler, Schritte)

## Offene Aufgaben (Reihenfolge)

1. **Erster Test auf Windows durch dich** (siehe TESTING.md Checkliste)
2. Phase 5: Förderbänder (Splitter/Merger/Sorter), Wasserrad + Wellen + Getriebe (Energie/Last), Lehm-&-Form-Ofen, Polierstein/Polierrad, Glasurofen, Trolley, Trebuchet/Katapult (Ziegel und Spieler)
3. Phase 6: Shabti-Markt, Werte/Merkmale, Lohn aus Teamkasse, Streik, Arbeitsposten (Sammeln/Bauen/Bedienen)
4. Phase 8: Monumente + Segnungen, Goldziegel-Ereignis, Gold-Kette, Wertung
5. Phase 9: Charakteranimationen, Partikel (Staub), Umgebungsgeräusche, Musik, Menü-Feinschliff nach Original-Screenshots

## Bekannte Probleme / Einschränkungen

- Die Windows-EXE wurde noch nicht auf Windows gestartet (nur ihr Spielpaket unter Linux getestet).
- Online über das Internet noch nicht zwischen zwei realen Netzwerken getestet.
- Zahlreiche Zahlenwerte sind Annahmen (`[A]` in `scripts/core/Cfg.gd`).
- Menülayouts orientieren sich an den dokumentierten Funktionen; exaktes Original-Layout fehlt (nur 116×65-Vorschaubilder vorhanden).
- Spielerbewegung ist client-autoritativ (Cheats unter Freunden möglich, bewusst akzeptiert).
- Große Pyramide: Geometrie vorhanden, aber Spielerlimit 8 statt 16.

## Multiplayer-Status

Funktioniert mit echten, getrennten Prozessen über ENet (localhost getestet, bis 6 Instanzen). Internet-Zugang via UPnP/Portweiterleitung/VPN implementiert, aber noch nicht real erprobt.

## Performance

Komplette Pyramide setzen (Logik): 18 ms. Spielstand einer fertigen Pyramide < 1 KB. Rendering: 26 Draw-Calls für alle Ziegel. Messung auf RTX 4060 steht aus.

## Letzte Tests

Siehe Testbericht in [TESTING.md](TESTING.md) – alle automatisierten Tests bestanden.
