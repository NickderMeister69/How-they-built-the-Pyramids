# Übergabe (Stand 03.12.2026 – 0.9.9 fertig, wartet auf Nicks Commit; als Nächstes 0.9.10 Namensliste)

Bis 0.9.1 wurde in einer claude.ai-Sitzung entwickelt, ab 0.9.2 arbeitet Claude Code direkt auf Nicks PC.

## Stand
- Letzter Commit: **0.9.8** (`ce433ef`), danach Doku-Nachträge (`5c69781`) und die Kontrolle aller Commits (`ebbcbeb`).
- **0.9.9 ist fertig, aber noch nicht committet** (Wunsch von Nick vom 03.12.): Baumenü bleibt beim Suchen gleich groß, weichere Sounds (vor allem Schritte), Konsole für den Notfall (nur der Host schaltet sie an; Befehle in `docs/KONSOLE.md`). Logik 444/444, Netzwerk 165/165. Bericht `docs/BERICHT_0.9.9.md`.
- **Offen von Nick zu 0.9.9:** Sounds anhören (neu `build/sounds/`, alt `build/sounds_alt_098/`), Konsole mit ^ ausprobieren, sagen, ob nur der Host Befehle geben soll (jetzt: alle, wenn an).
- **0.9.8 ist committet** (Upgrade-Menüs für Glasurofen, Druckerpresse, Siebschale, Wiegesieb; Prägequalität; goldener Ziegel in der Form). Logik 420/420, Netzwerk 152/152 (Hash 713021226), Screenshots `docs/screenshots/v098_*.png`, Bericht `docs/BERICHT_0.9.8.md`, EXE 00:41.
- **Namensliste** `docs/NAMENSLISTE.md`: Nick hat am 03.12. mit „passt“ geantwortet. Gelesen als „alle Vorschläge übernehmen“, Nick hat nicht widersprochen. Das kommt in **0.9.10** (verschoben wegen Nicks Wünschen für 0.9.9): nur die Anzeigenamen ändern, IDs bleiben. Dabei die englische Unterzeile im Baumenü ersetzen. Hilfe-Text, Tooltips, Tests und Spielerdoku mitziehen. Wörtliche Texte aus dem Original dabei neu formulieren. Bekannte Kandidaten sind „bezahlt aus der Teamkasse“ in BasarMenu/PlansMenu und die Tiegel-Upgrade-Texte.
- **Zweite Videoauswertung** (Händler, Herd-Rezepte, Shabti-Eigenschaften) ist doch fertig geworden und steht in `docs/REFERENZ_VIDEOS.md`, letzter Abschnitt, mit Abgleich gegen den Nachbau. Daraus wird 0.9.11: Eigenschaften an das Original angleichen, fehlende Händlerkarten (Segen, Proviant, Leinenhandschuhe, Schuhwerk, Trainingsgerät, Herd-Zutaten 1.450/3.600/2.700). Sirup wird dann Händlerware. Zwiebeln/Rettich und Honig sind weiter nicht belegt.
- OpenCode-Aufgabe **A-015** ist OFFEN (wartet auf Nicks Start).
- **Offen von Nick:** Rückmeldung zu den Sounds. Tragen, Aufzug, Gieß-Minispiel und Sänfte von Hand prüfen.
- Die Dateien `074.png` und `074.png.import` hat Nick mit Commit `47adb3e` („files deleted“) selbst entfernt. Erledigt.
- **Kontrolle am 03.12.2026** (alle 34 Commits und Berichte 0.9.2–0.9.8 durchgesehen): Versionen, Testzahlen und Migration passen. Nachgetragen wurden die Statuszeile von A-011, die offenen Aufgaben 13 (Lehmbagger) und 14 (Spielerdoku veraltet, erst nach 0.9.9) sowie fünf bekannte Probleme aus den Berichten, die in `DEVELOPMENT_STATUS.md` fehlten.
- Neu in CLAUDE.md ist der Abschnitt **„Modellwahl“**: Für Hilfsagenten immer das günstigste passende Modell nehmen.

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
3. ~~0.9.8~~ und ~~0.9.9~~ (Baumenü, Sounds, Konsole) fertig. Als Nächstes 0.9.10 Namensliste, dann 0.9.11 Händler/Shabti aus der zweiten Videoauswertung, dann die Spielerdoku (offene Aufgabe 14, A-015 erweitern). Früher geplant: Punkte 2, 3, 4 aus DEVELOPMENT_STATUS (Shabti-Feinheiten, Druckerpresse-Upgrades, Gold-Feinheiten): fehlende Werte in den Videos suchen, nichts erfinden. Für die Teeküche fehlen Händlerware und drei Rezepte (Punkt 9) – ebenfalls erst in den Videos suchen.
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
