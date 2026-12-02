# Übergabe: claude.ai → Claude Code (02.12.2026)

Bis Version **0.9.1** wurde das Projekt in einer claude.ai-Sitzung entwickelt: Code in einer Cloud-Umgebung (Linux, Godot 4.7.2 headless, Software-Rendering), danach per Sync in diesen Ordner kopiert. Ab jetzt arbeitet Claude Code direkt hier auf Nicks PC.

## Stand
- **Version 0.9.1**, Netzwerkprotokoll 17, Spielstand-Version 7. EXE: `PyramidCoop.exe` im Hauptordner.
- Tests: 271/271 Logik-Tests, 109/109 Netzwerk-Checks (Host- und Gast-Prüfsumme identisch).
- Letzte Versionen: Nil-Kai und Händler (0.8.6), Spielende mit Krönung und Prestige (0.8.7), Mutterschiff/Lagerabbau (0.8.8), Spaß und Chaos (0.8.9), Wurfmaschinen und Maurermeißel (0.9.0), Conga-Trommel und Garderobe (0.9.1). Details in `DEVELOPMENT_STATUS.md`.

## OpenCode
- A-001 bis A-013 sind abgenommen (A-013 mit Korrekturen: `desc` statt `short`, Tausenderpunkte). Keine offene Aufgabe.
- Nächste sinnvolle Doku-Aufgabe: Conga-Trommel (Spaß und Chaos) und Garderobe (Ausruhen & Trainieren) in `docs/BAUPLAENE.md` (A-014), Vorlage: `docs/aufgaben/A-013-bauplaene-wurf.md`.
- OpenCode benutzt `build\godot\godot.cmd`. Häufige Fehler: Werte nicht wörtlich aus `Cfg.gd`, falsches Feld, Tausenderpunkte, Prüfbefehle nicht ausgeführt – immer gegen `Cfg.gd` reviewen.

## Nächste Schritte (Vorschlag, nach Wert)
1. **Bauen auf Pyramidenstufen** als Grundlage für den Reiter „Pyramide“: Steinrampe (25), Gerüstplattform (40), Breite Gerüstplattform (70), Schlittenaufzug (frei ab 800). Kartentexte in `docs/REFERENZ_VIDEOS.md` (Abschnitt „Bauplan-Seiten“). Bisher lässt sich nur das Lagerhaus auf die Pyramide stellen.
2. **Sänfte des Pharaos** (250): „Vier Shabti tragen dich; lass die Geißel knallen, um sie anzutreiben.“
3. **Mittagsherd** (150): „Getränke brauen, Crew bedienen. Jedes Glas ist ein Segen (mit Nebenwirkung).“ – Zutaten und Segen sind im Video nicht zu sehen; vor dem Bauen in den Videos suchen (`Videos/`, v5 = g4vUBZ2sdNc, deutsch).
4. Restliche Punkte aus „Offene Aufgaben“ in `DEVELOPMENT_STATUS.md`.

## Erstmals auf Windows prüfen
Bisher lief alles nur unter Linux (headless, Software-Renderer). Auf Nicks PC (RTX 4060) einmal ansehen:
- `tools\test.ps1` und `tools\nettest.ps1` laufen unter Windows (Pfade, Godot-Aufruf).
- Grafik: Kamerafahrten (Prestige-Tafel, Mutterschiff-Abflug), Flugbahnen von Tribok/Tauben, Palmenschleuder-Landung, Handschuh-/Schuhfarben in Third-Person.
- Online mit einem Freund über zwei echte Netzwerke (bisher nur lokal getestet).

## Hilfsmittel aus der Cloud-Sitzung
- Videos auswerten: Einzelbilder mit `ffmpeg -ss <sekunden> -i <video> -frames:v 1 bild.jpg`, Menüs zuschneiden und lesen.
- Godot-Benutzerordner unter Windows: `%APPDATA%\Godot\app_userdata\PyramidCoop\` (Spielstände in `saves\`, Einstellungen `settings.cfg`).
