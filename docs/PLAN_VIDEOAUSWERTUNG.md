# Plan: restliche Videoauswertung (vorgesehen für die Woche ab 07.12.2026)

Festgehalten am 03.12.2026 nach Version 0.9.21. Ziel: Die noch nicht genau angesehenen Abschnitte der 6 Referenzvideos einmal vollständig durchsehen. Dabei wird nach **allen** offenen Punkten zugleich gesucht. Danach ist klar, welche offenen Aufgaben überhaupt belegbar sind und welche dauerhaft [A] bleiben.

## Ausgangslage (laut `docs/REFERENZ_VIDEOS.md`)
- Alle 6 Videos sind grob überflogen (ein Standbild alle 18 s). Zusammen sind sie etwa 11–12 Stunden lang.
- Genau durchgesehen sind etwa 6–7 Stunden. Offen sind etwa **5 Stunden**:

| Video | Offener Abschnitt | Länge |
|---|---|---|
| vG (`GVfMKFmRMow`) | 0:00–1:53 | 1:53 |
| v5 | 0:30–1:21 | 0:51 |
| vI (`_IeH21HMqcY`) | 0:11–0:35 und 0:47–1:10 | 0:47 |
| vS | 0:00–0:41 | 0:41 |
| v3 | 0:00–0:44 | 0:44 |

Hinweis: Einige dieser Abschnitte wurden schon für einzelne Fragen gezielt angesehen (Schlittenaufzug, Sänfte). Für die anderen Fragen sind sie trotzdem noch offen.

## Vorgehen
- Agent `video-auswertung` mit **`model: sonnet`** (günstig, reicht für Standbilder und UI-Texte).
- Stücke von **etwa 30 Minuten** je Lauf, das ergibt rund **10 Läufe**. Höchstens 2–3 gleichzeitig starten, damit der Rechner nicht überlastet wird.
- Jeder Lauf bekommt dieselbe **Suchliste** (unten) und meldet nur Funde mit Zeitstempel und Markierung [V]/[B]/[A]. Leere Abschnitte meldet er nur mit „nichts gefunden“.
- Der Agent ändert nur Dateien unter `build/video_frames/`. Ergebnisse trägt die Hauptsitzung in `docs/REFERENZ_VIDEOS.md` ein. Zitate stehen nur dort, nicht im Spiel.
- Abgearbeitete Abschnitte in `docs/REFERENZ_VIDEOS.md` bei „Durchgesehen“ nachtragen.

### Stückliste (Vorschlag)
1. vG 0:00–0:30
2. vG 0:30–1:00
3. vG 1:00–1:30
4. vG 1:30–1:53
5. v5 0:30–1:00
6. v5 1:00–1:21
7. vI 0:11–0:35
8. vI 0:47–1:10
9. vS 0:00–0:41
10. v3 0:00–0:44

## Suchliste (offene Punkte aus `DEVELOPMENT_STATUS.md`)
| Thema | Aufgabe | Wonach suchen |
|---|---|---|
| Formen auf Bändern | 1 | Werden Formen aufs Schilfband gelegt, was passiert unterwegs? |
| Händlerpreise | 1 | Steigen die Preise mit dem Fortschritt? Preise mit Zeitstempel notieren. Wirkdauer der Brause. |
| Shabti | 2 | Short Legs, Afraid of Heights, Hates Getting Wet (Wirkung), Gewicht in den Armen, Wurfmaschinen-Tempo, wie oft Nickerchen und Stolpern vorkommen, trinken Shabti vom Tablett? |
| Veredeln | 3 | Höhere Upgrade-Stufen von Druckerpresse und Glasurofen, Wirkung der Ofen-Mannschaft |
| Gold | 4 | Goldsplitter auf Bändern (Aussehen), wie oft goldene Ziegel kommen |
| Spielende | 5 | Goldene Ziegel an der Schreiberbank schnitzen, Schnitzfaktor, Zierband (Mindestlänge, nur Schicht 6?, um Ecken?) |
| Schrägaufzug | 7 | Bau, Aussehen, Tempo |
| Sänfte | 8 | Bau, Bedienung, Tempo |
| Teeküche | 9 | Welche Zutaten ergeben welches Getränk (Gerste, Ziegenmilch, Sirup), Wirkung der Rätselbrühe je Glas |
| Folgepreise | 12 | Lehmtrichter-Grundpreis, Karren/Wagen, Ziegelspeicher, weitere Baupläne mit zweitem Preis |
| Lehmbagger | 13 | Ton pro Wurf, Wurftakt, höhere Stufen, zweiter Shabti |
| Schlammschöpfrad | 16 | Nur falls noch nicht umgesetzt: Bedienung, Upgrade-Werte |

## Danach
- Je Thema entscheiden: umsetzen (neue Version), angleichen oder als dauerhaft [A] in `DEVELOPMENT_STATUS.md` vermerken.
- Bericht `docs/BERICHT_VIDEOAUSWERTUNG.md` mit den Funden je Thema und den Abschnitten, die durchgesehen wurden.
