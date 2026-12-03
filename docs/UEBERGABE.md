# Übergabe (Stand 03.12.2026 mittags – 0.9.11 fertig, wartet auf Nicks Commit; siehe „Stand“)

Bis 0.9.1 wurde in einer claude.ai-Sitzung entwickelt, ab 0.9.2 arbeitet Claude Code direkt auf Nicks PC.

## Stand (03.12.2026 mittags – 0.9.11 fertig, nicht committet)
- Letzter Commit: **0.9.10** (`ea83e68`). **0.9.11 ist fertig** (Bericht `docs/BERICHT_0.9.11.md`), Nick muss noch committen.
  - Konsole mit Strg+K, Host darf sie immer, Schalter gilt nur für Gäste.
  - Ziegel am Stufenrand rasten eine Reihe nach innen ein, Tooltips „Stufenrand“ und „Keine Ziegel in der Hand“.
  - EXE zeigt jetzt Version 0.9.11.0 (`application/modify_resources=true`) → **Punkt 5 der Liste erledigt**.
  - Tests: Logik 477/477, Netzwerk 168/168, Prüfsummen gleich. Kein Screenshot, nichts von Hand geprüft.
  - **Nick soll prüfen:** Strg+K im Spiel; Randziegel. Geht es dann immer noch nicht: fragen, wo genau die 5 Blöcke lagen (Rand oder Mitte), und einen Screenshot-Test bauen.
- **Als Nächstes: 0.9.12 = Punkt 1 der Liste (Lehmbagger)**, vorher in den Videos Aussehen/Bedienung/Leistung suchen (Agent `video-auswertung`, Sonnet).
- **Neue Liste von Nick (03.12.), danach der Reihe nach:**
  1. Lehmbagger (Bauplan 3.000), DEVELOPMENT_STATUS Aufgabe 13.
  2. Straßenband und Formen auf Bändern.
  3. Folgepreise der Baupläne prüfen (Gerüste ×1,08 je Stück, gilt das für alle?), Aufgabe 12.
  4. Spielerdoku auffrischen. Wird schon aus den Daten erzeugt (`tools\docs.ps1`), nur noch prüfen, ob alles drinsteht. Kein OpenCode.
  5. ~~EXE-Eigenschaften~~ (erledigt in 0.9.11).
  6. **Eigene passende Bilder im Baumenü** (selbst gezeichnet/prozedural, keine Originalbilder).
  - Danach wie bisher geplant: Händler/Shabti aus der zweiten Videoauswertung, Friesmeister (Aufgabe 5).
- **Nicks Wünsche aus der Sitzung am 03.12. abends (sinngemäß, alle noch zu prüfen bzw. umzusetzen):**
  - „Sounds sind gut.“ (erledigt)
  - „Mit Strg+K die Konsole öffnen und Befehle eintippen können.“ → eingebaut, **im Spiel noch nicht von Nick geprüft**.
  - „Immer noch: auch auf den anderen Ebenen Steine setzen, ohne dass die erste Ebene fertig ist.“ Sein Fall: 5 Blöcke gesetzt, hochgegangen, auf einen Block setzen ging nicht (kein roter Rahmen, gar nichts). → Randziegel rasten jetzt nach innen ein, **im Spiel noch nicht geprüft**. Falls es danach immer noch nicht geht: Nick fragen, wo genau die 5 Blöcke lagen (Rand oder Mitte), und einen Screenshot-Test bauen.
  - Lehmbagger (Bauplan 3.000), Straßenband und Formen auf Bändern, Folgepreise prüfen, Spielerdoku auffrischen, EXE-Eigenschaften mit Spielversion, **eigene passende Bilder im Baumenü** (Liste oben, Punkte 1–6).
- **Globus/Weltrangliste gestrichen**, **Spielcode statt VPN verworfen** (beides geht nicht ohne Dienst).
- **Offen von Nick:** Tragen, Aufzug, Gieß-Minispiel und Sänfte von Hand prüfen, neue Namen im Spiel ansehen.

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
