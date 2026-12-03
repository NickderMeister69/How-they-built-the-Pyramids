# Bericht 0.9.20 – Zierband auf der Prestige-Tafel

Auftrag: „mach weiter“. Nächster Schritt laut `docs/UEBERGABE.md` war der Friesmeister (offene Aufgabe 5).

## Videoauswertung (Agent `video-auswertung`, Sonnet; Bilder in `build\video_frames\fries\`)
- Kasten auf der Tafel: „Frieze Master · +7,500 · 30 frieze bricks in a row on layer 6“ [V v2 1:14:03–1:14:04]. **Bisher stand in REFERENZ_VIDEOS „20“, das war verlesen.** Die Zahl 30 habe ich selbst am Bild `v2_1_14_04.png` geprüft. Die Zeitangabe war vorher ungenau (~72:30), richtig ist 1:14:04.
- Auf der Pyramide leuchtet dabei ein weißes Band: ein kurzes Stück und ein langes, das um die Ecke biegt. Zwischen den Stücken hängt das Seil des Aufzugs davor [B]. Daraus habe ich geschlossen, dass die Reihe am Außenring läuft und um Ecken biegen darf [A].
- Geschnitzte Ziegel sind orange mit Glyphen und bilden auf der Pyramide lange Bänder [B v2 1:03:59, 1:14:10–1:14:20]. Schicht 6 hat 41×41 = 1.681 Ziegel [V v2 1:01:20], das passt zu unserer Geometrie.
- Kein Feed-Text, Tooltip, Erfolg oder Symbol zum Fries gefunden. Nicht durchgesehen: v2 1:00:30–1:01:20 Bild für Bild, vG, vS, vI.
- Nebenfund: Im Original lassen sich an der Schreiberbank auch goldene Ziegel schnitzen, die Schnitzqualität wirkt als Faktor auf den Wert („GOLDEN BRICK · worth x30 — carved x0.7 = x22“, „Scribe's hand 24 %“) [V v2 0:57:27]. Das habe ich nicht umgesetzt, sondern als offen in Aufgabe 5 eingetragen.

## Umsetzung
- `Prestige.ring_ids(layout, l)`: Außenring einer Schicht der Reihe nach, jede Ecke einmal.
- `Prestige.frieze(ws)` → `{len, layer, ids}`: längste lückenlose Reihe `MAT_CARVED` am Ring. Die Suche läuft zweimal um den Ring herum, damit auch eine Reihe über den Ringanfang hinweg zählt. Bei einem ganz geschnitzten Ring ist die Länge auf die Ringgröße begrenzt. Die Spitze wird ausgelassen. Bei gleich langen Reihen gilt die tiefere Schicht.
- `Prestige.compute`: Posten `zierband` (Name eigen: „Zierband“) nach der Hieroglyphen-Galerie, +7.500 [V], ab `FRIEZE_MIN` = 20 [A], ohne Spielernamen (Teamposten wie im Video). Text: „N geschnitzte Ziegel am Stück rund um Schicht L“.
- `EndingView._set_glow`: Solange der Posten groß zu sehen ist, liegen weiße, halb durchsichtige Kästen (MultiMesh) über der gezählten Reihe. Sie verschwinden beim nächsten Posten, bei der Rang-Karte und beim Schließen.
- Hilfe im Spiel (Absatz Krönung), NAMENSLISTE (neuer Abschnitt Prestige-Tafel), REFERENZ_VIDEOS (Korrektur und neuer Absatz), DEVELOPMENT_STATUS (Aufgabe 5 erledigt), FEATURE_MATRIX, TESTING.
- Version 0.9.20, Protokoll 36, Spielstand-Version bleibt 8, Spielerdoku neu erzeugt.
- Screenshot-Option `--fries 1` (mit `--ending 1`): setzt 30 geschnitzte Ziegel auf Schicht 6 und springt auf der Tafel zum Zierband.

## Annahmen [A]
- Friesziegel = geschnitzter Ziegel.
- Jede Schicht zählt, nicht nur Schicht 6. Im Video ist Schicht 6 der Fundort, nicht erkennbar eine Bedingung.
- Mindestlänge 20 (im Video nur ein Fall mit 30). Fester Wert, unabhängig von der Länge.
- Die Reihe darf um Ecken laufen.

## Tests
- Logik 591/591 (neu `_frieze_tests`, 11 Prüfungen). Ladeprüfung 0 Fehler. Die bekannte Meldung „Parse JSON failed“ kommt vom absichtlich kaputten Spielstand im alten Test.
- Netzwerk 185/185, Prüfsummen gleich (1059423233), fails=0. `TEST_FINISH` setzt jetzt vorher 30 geschnitzte Ziegel um die Ecke auf Schicht 6, der Gast prüft das Zierband auf seiner Tafel.
- Screenshot `build\shots\zierband020.png` angesehen. Posten „Zierband +7.500 · 31 geschnitzte Ziegel am Stück rund um Schicht 6“ (31, weil das Füllmuster des Screenshots daneben zufällig einen weiteren geschnitzten Ziegel setzt). Das helle Band liegt auf der sechsten Stufe. Der erste Versuch lag auf der Rückseite der Pyramide, deshalb nimmt der Screenshot jetzt Ringplatz 98–127.
- EXE 0.9.20.0 gebaut.
- Nicht geprüft: das Leuchten während der normal ablaufenden Tafel (nur übersprungen im Screenshot). Das Band ist eher hellgrau als strahlend weiß.

## Für die Zweitprüfung
- `frieze` baut die ID-Liste bei jeder Verbesserung neu. Das kostet höchstens etwa 200² Schritte je Ring und läuft nur beim Krönen bzw. einmal in der Endtafel.
- `EndingView` berechnet die Reihe aus dem aktuellen `world.state` neu, nicht aus der gespeicherten Tafel. Nach dem Krönen ändert sich die Pyramide nicht mehr, daher gleich.
- Ältere gekrönte Spielstände zeigen das Zierband nicht, weil ihre Tafel schon gespeichert ist.
