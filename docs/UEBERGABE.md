# Übergabe (Stand 03.12.2026 – 0.9.10 fertig, wartet auf Nicks Commit; als Nächstes 0.9.11 Händler/Shabti)

Bis 0.9.1 wurde in einer claude.ai-Sitzung entwickelt, ab 0.9.2 arbeitet Claude Code direkt auf Nicks PC.

## Stand
- Letzter Commit: **0.9.9** (`518c05d`).
- **0.9.10 ist fertig, aber noch nicht committet:** eigene Namen für alles (`docs/NAMENSLISTE.md`, Händlerin heißt Nebet), Spielerdoku wird aus den Spieldaten erzeugt (`tools\docs.ps1`, `scripts/core/DocsGen.gd`), A-015 erledigt, schwankender Sound-Test behoben, neue Spielerhilfe `HILFE.md` (Verbinden und Problemlösungen), eigener Fortschritt hängt an einer Spieler-Kennung statt am Namen (`WorldState.claim_player`, Spielstand-Version 8). Logik 465/465, Netzwerk 166/166. Bericht `docs/BERICHT_0.9.10.md`.
- **OpenCode wird nicht mehr genutzt** (Nick, 03.12.): Doku macht Claude selbst. Die Spielerdoku nach jeder Daten- oder Versionsänderung mit `tools\docs.ps1` neu erzeugen, sonst wird ein Test rot.
- **Globus/Weltrangliste gestrichen** (Nick: geht ohne Server nicht). **Friesmeister** ist offen, Plan in DEVELOPMENT_STATUS Aufgabe 5.
- **Spielcode statt VPN verworfen** (Nick: nur, wenn kostenlos; geht nicht ohne Dienst). Es bleibt bei IP, UPnP und VPN, Details in Aufgabe 15.
- **Nick will:** „mach alles nach der reihe“, also die offenen Aufgaben selbstständig der Reihe nach abarbeiten.
- **Offen von Nick:** Sounds anhören (`build/sounds/`), Konsole mit ^ ausprobieren, Tragen, Aufzug, Gieß-Minispiel und Sänfte von Hand prüfen, neue Namen im Spiel ansehen.
- **Zweite Videoauswertung** (Händler, Herd-Rezepte, Shabti-Eigenschaften) steht in `docs/REFERENZ_VIDEOS.md` (letzter Abschnitt) mit Abgleich gegen den Nachbau. Daraus wird **0.9.11**: Eigenschaften an das Original angleichen, fehlende Händlerkarten (Segen, Proviant, Leinenhandschuhe, Schuhwerk, Trainingsgerät, Herd-Zutaten 1.450/3.600/2.700). Sirup wird dann Händlerware. Zwiebeln/Rettich und Honig sind weiter nicht belegt. Neue Namen gleich selbst formulieren (keine Originaltexte).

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
2. ~~Sänfte, Horn ab 500, Mittagsherd~~ (0.9.7, Herd heißt vorläufig „Teeküche“).
   Videoauswertungen über den Agenten `video-auswertung` (Sonnet) starten, nicht über `general-purpose`.
3. ~~0.9.8~~, ~~0.9.9~~ und ~~0.9.10~~ (Namen, Spielerdoku) fertig. Als Nächstes 0.9.11 Händler/Shabti aus der zweiten Videoauswertung, dann Friesmeister (Aufgabe 5), Lehmbagger (13), Folgepreise (12). Früher geplant: Punkte 2, 3, 4 aus DEVELOPMENT_STATUS (Shabti-Feinheiten, Druckerpresse-Upgrades, Gold-Feinheiten): fehlende Werte in den Videos suchen, nichts erfinden. Für die Teeküche fehlen Händlerware und drei Rezepte (Punkt 9) – ebenfalls erst in den Videos suchen.
4. ~~A-015~~ und ~~Punkt 10 (eigene Namen)~~ erledigt in 0.9.10.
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
