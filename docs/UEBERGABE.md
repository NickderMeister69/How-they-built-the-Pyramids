# Übergabe (Stand 02.12.2026 – Claude Code in VS Code, 0.9.6 fertig, nicht committet)

Bis 0.9.1 wurde in einer claude.ai-Sitzung entwickelt, ab 0.9.2 arbeitet Claude Code direkt auf Nicks PC.

## Stand
- Letzter Commit: **v0.9.5** (`9a7d1cd`, Nick über VS Code): Gebäude versetzen (Taste T halten), Schrägaufzug, Ziegel in Originalgröße, neue Shabti-Figuren.
- **0.9.6 ist fertig und getestet, aber noch nicht committet:** roter Blockade-Hinweis (Gebäude rot, rote Säulen, Warnzeile mit Blocker, Anzahl und Tipp). 351/351 Logik. Bericht: `docs/BERICHT_0.9.6.md`.
- OpenCode-Aufgabe **A-015** ist OFFEN (wartet auf Nicks Start).
- **Offen von Nick:** Rückmeldung zu den Sounds (`build\sounds\*.wav`); Tragen (T halten) und Aufzugfahrt von Hand prüfen.
- Nick committet über VS Code: die Commit-Nachricht als mehrzeiligen Text für das Nachrichtenfeld liefern.
- Nicks Spielername in `settings.cfg` steht durch frühere Netzwerktests auf „Gast“ (seit 0.9.4 passiert das nicht mehr). Nick kann ihn im Menü ändern.

## Nicks Auftrag (02.12.2026)
- „Mach alles der Reihe nach, was noch fehlt.“ – offene Aufgaben in `DEVELOPMENT_STATUS.md` selbstständig abarbeiten.
- „Ich gebe dir die volle Kontrolle über meinen PC, es ist dein Projekt.“ → Werkzeuge installieren ist erlaubt. **Commit und Push bleiben trotzdem bei Nick** (CLAUDE.md).
- „Im Ordner Videos sind Referenzen – bau alles genauso nach.“ → Mechaniken und Werte wie im Original. **Texte, Namen und Aussehen bleiben eigene**, wie es die Regel in CLAUDE.md seit 0.9.2 verlangt.

## Werkzeuge für die Videos (neu)
- **ffmpeg 9.1** ist per `winget install Gyan.FFmpeg` installiert. In einer neuen Shell heißt der Aufruf `ffmpeg`/`ffprobe`, sonst so:
  `C:\Users\nickg\AppData\Local\Microsoft\WinGet\Packages\Gyan.FFmpeg_Microsoft.Winget.Source_8wekyb3d8bbwe\ffmpeg-9.1-full_build\bin\ffmpeg.exe`
- Welche Datei welches Video ist:

  | Kürzel | Dateiname enthält | Länge |
  |---|---|---|
  | v5 | `g4vUBZ2sdNc` (Deutsche Ingenieurskunst) | 3:21:56 |
  | v2 | `HMlOe4Uk3bA` (I played 100 %) | 1:15:55 |
  | v3 | `VYJcqSnMb9o` (Stein für Stein bauen) | 0:56:06 |

  Die Kürzel v1, v4 und v6 (`GVfMKFmRMow`, `s9tnORyvLQc`, `_IeH21HMqcY`) sind in `docs/REFERENZ_VIDEOS.md` nicht eindeutig zugeordnet. Vor der Nutzung prüfen.
- **Kontaktbögen v5** liegen in `build\video_frames\v5\sheet_01.jpg` bis `sheet_21.jpg`. Das Verzeichnis ist durch `.gitignore` (`build/`) ausgeschlossen. Ein Bogen zeigt 5×4 Bilder im Abstand von 30 s, also 10 Minuten. Bogen N deckt (N−1)·10 bis N·10 Minuten ab, d. h. Bogen 03 = 0:20–0:30 mit der Pyramiden-Bauplanseite bei 0:25:00.
  Erzeugt mit: `ffmpeg -i <video> -vf "fps=1/30,scale=384:-1,tile=5x4" -q:v 4 sheet_%02d.jpg`
  Einzelbild in voller Größe: `ffmpeg -ss 0:25:00 -i <video> -frames:v 1 bild.png`

## Nächste Schritte (in dieser Reihenfolge)
1. ~~Gerüstplattformen~~ (0.9.4), ~~Gebäude versetzen und Schrägaufzug~~ (0.9.5), ~~Blockade-Hinweis~~ (0.9.6).
2. **Sänfte des Pharaos (250, frei ab 400)** und Korrektur **Horn frei ab 500**: Videos sind ausgewertet (REFERENZ_VIDEOS, Abschnitt „Sänfte des Pharaos und Mittagsherd“). Die Sänfte wird nie gebaut, also Bedienung und Werte [A]. Vorschlag für 0.9.7.
3. **Mittagsherd** (Punkt 9): jetzt größtenteils belegt (v2 0:55:46–0:56:50), eigene Getränkenamen nötig. Danach Punkte 2, 3, 4 (Druckerpresse-Upgrades, Gold-Feinheiten): fehlende Werte in den Videos suchen, nichts erfinden.
4. OpenCode-Aufgabe **A-015** ist geschrieben (Gerüste, Schrägaufzug, Taste T). Nick startet OpenCode, Claude reviewt.
5. **Punkt 10 (eigene Namen)**: Nick eine Vorschlagsliste vorlegen, Nick entscheidet.
6. Pro Version den vollen Ablauf aus CLAUDE.md durchziehen und den Bericht `docs/BERICHT_X.Y.Z.md` schreiben (wird von einer zweiten Claude-Sitzung geprüft). Am Ende die Commit-Zeile an Nick geben.

## Hinweise
- **Kontaktbögen mit Zeitstempel** für alle 6 Videos: `build\video_frames\<kürzel>_ts\` (alle 18 s), Treffer in `build\video_frames\treffer\`. Kürzel: v5, v2, v3, vG = `GVfMKFmRMow`, vS = `s9tnORyvLQc`, vI = `_IeH21HMqcY`.
- `tools\test.ps1` meldet „0 Fehler“ auch bei Kompilierfehlern → immer auf `SCRIPT ERROR` achten und PASS/FAIL zählen.
- Screenshot nie parallel zum Netzwerktest starten (gleicher Port, hängt).
- `tools\test.ps1` filtert ERROR-Zeilen. Zwei alte Formatfehler in `_gold_tests` (einzelnes `%` in Meldungen) sind bekannt und harmlos.
- Netzwerktest: Das Gast-Log `%TEMP%\pyr_gast.log` ist UTF-16. PASS/FAIL deshalb mit PowerShell `Get-Content` zählen.
- Python über stdin-Heredoc mit Umlauten: `python -X utf8` verwenden. Längere Ersetzungen besser als Skriptdatei oder mit dem Edit-Werkzeug.
- Exportvorlagen 4.7.2 sind installiert. `tools\build.ps1` bricht bei Exportfehlern nicht ab, deshalb den Zeitstempel der EXE prüfen.
- Godot-Benutzerordner: `%APPDATA%\Godot\app_userdata\PyramidCoop\` (Spielstände in `saves\`, Einstellungen in `settings.cfg`).
