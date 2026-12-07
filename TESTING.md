# Testen

## Testbericht 0.9.122
- Logik 1140/1140 (Opus; Endlauf mit test.ps1 siehe unten in DEVELOPMENT_STATUS). Neu: `_bis10_tests` mit 18 Prüfungen (Münzvarianten, Basispreis, Zwiebelwasser, Klettern +15 %, Rezeptplätze 7, Pharaos Eile ×1,5). Screenshot `build\shots\tretrad3.png` zeigt 3 Läufer. Kein Netzwerktest, kein EXE-Build (gebündelt bei 0.9.125). NET_PROTOCOL 132.

## Testbericht 0.9.121
- Logik 1121/1121 (test.ps1: 0 Fehler, Ladeprüfung 0 Fehler, PASS 1121, FAIL 0, SCRIPT ERROR 0). Neu/angepasst: `_teamfaktor_tests` (T nach Spielerzahl, Klemmung, Schicht 14/15/16/18/21 bei 2 Spielern 1.996/2.252/1.878/1.538/902, Meilensteine 22.000/23.000 mit Toleranz, Abschluss bei 5 Spielern). Tabelle seit der Messung vSE: 3 → 1,1727 [A], 4 → 1,281, 5–8 → 1,369; Nach der Änderung: Logik 1122/1122 (PASS 1122, FAIL 0, SCRIPT ERROR 0; +1 Prüfung für 5 Spieler). Kein Netzwerktest, kein EXE-Build (gebündelt bei 0.9.125).

## Testbericht 0.9.120
- Voll getestet am Laptop: Logik 1109/1109 (test.ps1: 0 Fehler, Ladeprüfung 0 Fehler, 0 SCRIPT ERROR), Netzwerk 229/229 (Prüfsummen Host = Gast 3628591458, `fails=0`, 0 SCRIPT ERROR in beiden Logs), 8 Spieler ok (jeder Gast `roster=8 players=8`). Neu: 19 Prüfungen zum Zeitfaktor der Krönungswertung (Staffel je Spielerzahl, Grenzen, 5+ Spieler wie 4, ×0,9 „Gemächliche Dynastie“, Fall Stream s12 mit 5.127.281).
- Hinweis zum Netzwerktest auf dem Laptop (i5-8265U): Er hat feste Wartezeiten (z. B. `TEST_BELT` 1 s für 1.300 Ziegel-Ereignisse). Bei hoher CPU-Last (ffmpeg, Windows Update) schlugen 5 bis 22 Checks fehl, jedes Mal andere, teils mit SCRIPT ERROR in `crew_bonus`, obwohl am Ende die Prüfsummen gleich waren. Allein und bei ruhigem Rechner läuft er grün. Netzwerktests deshalb nie parallel zu anderer Last laufen lassen.
- Zwischenfund: Der Lauf mit der Polierstein-Anzeige (0.9.116 entfernte das Mannschafts-Upgrade) hatte 59 SCRIPT ERRORs (Index −1 in `WorldObjectView.apply`), obwohl die Tests „bestanden“ meldeten. Behoben; seitdem immer auch die SCRIPT ERROR-Zeilen in `pyr_gast.log` und `pyr_host.log` zählen (UTF-16).

## Testbericht 0.9.119
- Logik 1090/1090 (test.ps1: 0 Fehler, Ladeprüfung 0 Fehler), neu: Tretrad mit 3 Shabti dreht 6 × 1,6 bei 2 Plätzen und 6 × 2,0 nach dem Upgrade. Kein Netzwerktest (kommt bei 0.9.120).

## Testbericht 0.9.118
- Logik 1089/1089 (test.ps1: 0 Fehler, Ladeprüfung 0 Fehler), neu: Meilenstein-Tabelle und einmalige Auszahlung beim 25. Ziegel. Kein Netzwerktest (kommt bei 0.9.120).

## Testbericht 0.9.117
- Logik 1087/1087 (test.ps1: 0 Fehler). Kein Netzwerktest, kein EXE-Build (kommt bei 0.9.120).

## Testbericht 0.9.116
- Logik 1085/1085 (test.ps1: 0 Fehler, Ladeprüfung 0 Fehler). Kein Netzwerktest, kein EXE-Build (kommt bei 0.9.120).

## Testbericht 0.9.115 (voller Test)
- Logik 1085/1085 (0 Fehler, Ladeprüfung 0 Fehler).
- Netzwerk 229/229: HOST_HASH = CLIENT_HASH = 4197988053, fails=0. Erster Lauf hatte 1 Fehler („Binsensohlen: Gast läuft 5 % schneller“), weil der Handel die Sohlen schon vorher gekauft hatte → Handel auf „Gunst des Schreibers“ umgestellt.
- 8 Spieler: alle 7 Gäste roster=8 players=8. Kein EXE-Build.

## Testbericht 0.9.114
- Logik 1085/1085 (0 Fehler; neu `_v09114_tests`: Sonnenkalender-Gesamtwert ≈ 670 ±20 % bei 8.015 Ziegeln; Händlerablauf liefert jetzt Lehmziegel vor dem Abschluss). AutoTest geändert (Binsensohlen statt Sonnenkalender), Netzwerktest bei 0.9.115.

## Testbericht 0.9.113
- Logik 1083/1083 (0 Fehler; neu `_v09113_tests`: Palmwedel Stufe 0/I/II, Reichweite und 8-Formen-Grenze). Kein Netzwerktest, kein EXE-Build (nächster voller Test bei 0.9.115).

## Testbericht 0.9.112
- Logik 1075/1075 (0 Fehler, Ladeprüfung 0 Fehler; Belebungsrolle, Handbinden-Hitzeschutz, Palmwedel II). Kein Netzwerktest, kein EXE-Build (nächster voller Test bei 0.9.115).

## Testbericht 0.9.111
- Logik 1073/1073 (0 Fehler, Ladeprüfung 0 Fehler; Taubenschlag-Flugweite geprüft). Kein Netzwerktest, kein EXE-Build (nächster voller Test bei 0.9.115).

## Testbericht 0.9.110 (voller Test, gilt gebündelt für 0.9.106–0.9.110)
- Logik 1071/1071 (0 Fehler, Ladeprüfung 0 Fehler).
- Netzwerktest (nettest): HOST_HASH = CLIENT_HASH = 813708476, placed=23426, PASS 229/229, fails=0.
- 8 Spieler (nettest8): HOST_MAX_ROSTER 8, jeder Gast C1–C7 roster=8 players=8.
- Kein EXE-Build (Nick: erst später).

## Testbericht 0.9.108
- Logik 1070/1070 (0 Fehler, Ladeprüfung 0 Fehler; Stärke-XP-Kurve geprüft). Kein Netzwerktest, kein EXE-Build (nächster voller Test bei 0.9.110).

## Testbericht 0.9.107
- Logik 1069/1069 (0 Fehler, Ladeprüfung 0 Fehler; Lehm-Fassung × (1 + 0,15·Stärke) geprüft). Kein Netzwerktest, kein EXE-Build (nächster voller Test bei 0.9.110).

## Testbericht 0.9.106
- Logik 1068/1068 (0 Fehler, Ladeprüfung 0 Fehler; Werte vPT und „Am besten in“-Formel geprüft). Kein Netzwerktest, kein EXE-Build (nächster voller Test bei 0.9.110).

## Testbericht 0.9.105 (voller Test, gilt gebündelt für 0.9.101–0.9.105)
- Logik 1064/1064 (0 Fehler, Ladeprüfung 0 Fehler; neue Prüfung „Werte 0.9.105 [V]: Tempo-XP …, Tempo 6,1 + 0,7·√Stufe“). Netzwerk (nettest) erst 5 Fehler (Polierstein/Ritzbank/Karren erwarteten 4 Ziegel, seit 0.9.102 trägt Stärke 0 nur 3) → Testaufbau TEST_POLISH gibt Stärke 1; danach 229/229, HOST_HASH = CLIENT_HASH 4203527135, fails=0. 8 Spieler (nettest8): HOST_MAX_ROSTER 8, alle 7 Gäste roster=8 players=8 (ENet-Meldungen „max channels: 0“ beim Trennen am Ende). Kein EXE-Build.

## Testbericht 0.9.104
- Logik 1063/1063 (0 Fehler, Ladeprüfung 0 Fehler; neue Prüfung „Werte 0.9.104 [V vR2/vJ]: Waschpfanne bis ×1,8 und 6,0 Splitter/kg, Wiege bis ×3, Tiegel bis 160, Shabti Lv 12 = 329 XP“). Spielerdoku neu erzeugt. Kein Netzwerk-/EXE-Lauf (voller Test bei 0.9.105).

## Testbericht 0.9.103
- Logik 1062/1062 (0 Fehler, Ladeprüfung 0 Fehler; neue Prüfung „Werte 0.9.103 [V Wyzcorn]: Teeküche 150, zweite 210“; „Baupläne ohne Beleg behalten den festen Aufschlag“ prüft jetzt die Spiegelecke statt der Teeküche). Spielerdoku neu erzeugt. Kein Netzwerk-/EXE-Lauf (voller Test bei 0.9.105).

## Testbericht 0.9.102
- Logik 1061/1061 (0 Fehler, Ladeprüfung 0 Fehler; neue Prüfung „Werte 0.9.102 [V Wyzcorn]: Stapel 3 + 1 je Stärke, Stärke Lv 0 braucht 60 XP“; „100 XP → Stärke Lv 1, 4 Ziegel pro Stapel“ angepasst). Spielerdoku neu erzeugt. Netzwerktest-Stelle Tribok geprüft: Stapel wird dort direkt gesetzt, nicht betroffen. Kein Netzwerk-/EXE-Lauf (voller Test bei 0.9.105).

## Testbericht 0.9.101
- Logik 1060/1060 (0 Fehler, Ladeprüfung 0 Fehler; neue Prüfung „Werte 0.9.101 [V Wyzcorn]: Ventilator-Reichweite 4,5 → 5 m kostet 50“). Spielerdoku neu erzeugt. Kein Netzwerk-/EXE-Lauf (voller Test bei 0.9.105).

## Testbericht 0.9.100 (voller Test, gilt gebündelt für 0.9.97–0.9.100)
- Logik 1059/1059 (0 Fehler, Ladeprüfung 0 Fehler; neue Prüfung „Werte 0.9.100 [V vB]“). Netzwerk (nettest) 229/229, HOST_HASH = CLIENT_HASH 854372747, fails=0 (Gerüst-Check mit neuer Wartezeit grün). 8 Spieler (nettest8): HOST_MAX_ROSTER 8, alle 7 Gäste roster=8 players=8. Kein EXE-Build (Nick: erst später).

## Testbericht 0.9.99
- Logik 1058/1058 (0 Fehler, Ladeprüfung 0 Fehler; neue Prüfung „Werte 0.9.99: Folgepreise Topfblasebalg +25 %, Musterpresse +35 %, Lehmbagger +50 %; Ziegelkiste fängt höchstens 4 m weit“). Spielerdoku neu erzeugt. Kein Netzwerk-/EXE-Lauf (voller Test bei 0.9.100).

## Testbericht 0.9.98
- Logik 1057/1057 (0 Fehler, Ladeprüfung 0 Fehler; neue Prüfung „Grafik 0.9.98: Streik – rechte Faust über dem Kopf, geschüttelt in Schüben, linker Arm verschränkt“, inkl. keine Hacke beim Streik). Screenshot `streik098` (`--freeshabti 1 --strikeshabti 1`): Faust neben dem Kopf, keine Hacke. Kein Netzwerk-/EXE-Lauf.

## Testbericht 0.9.97
- Logik 1056/1056 (0 Fehler, Ladeprüfung 0 Fehler; neue Prüfung „Grafik 0.9.97: Arme arbeiten mit“ für `ShabtiView.work_arm`: leer ohne Arbeit und beim Schrubben, Verbeugen senkt die Hand, Seiten spiegelgleich, Stemmen abwechselnd, Schulter fest). Screenshot `arme097c`: Shabti am Schleifrad mit den Armen an der Speiche. Netzwerktest-Check „Baugerüst gebaut für 40“ wartet jetzt bis 3 s und schreibt Diagnose; nettest erst bei 0.9.100.

## Testbericht 0.9.96
- Logik 1055/1055 (0 Fehler; 4 neue Prüfungen `_jump0996_tests`: Sprunggrenze `WorldState.pose_jump`). Netzwerk (nettest) 229/229, neuer Check „Sprunggrenze: direkt nach dem Sprung abgewiesen, kurz danach erlaubt“; zweimal hintereinander grün, Prüfsummen gleich, fails=0; im Host-Log nur die eine beabsichtigte Sperre. Ein früherer Lauf hatte einmal „Baugerüst gebaut für 40 (Client)“ als Fehler (ohne Sperr-Protokoll, Ursache unklar, danach zweimal grün). Kein EXE-Build.

## Testbericht 0.9.95 (gilt gebündelt für 0.9.91–0.9.95)
- Logik 1051/1051 (0 Fehler; 4 neue Prüfungen `_gym0995_tests`: Trainingsgewinn Hantelbank/Laufband, Laufband-Bahnen). Netzwerk (nettest) 228/228, HOST_HASH = CLIENT_HASH 1502663380, fails=0. Screenshot `gym_tread`: „Laufband · Stufe 1/5“ mit F-Zeile, ab Stufe 2 „XP ×1,25“. Kein EXE-Build (Nick: erst später).

## Testbericht 0.9.94
- Logik 1047/1047 (0 Fehler; 5 neue Ziegelkisten-Prüfungen `_crate0994_tests`). Screenshot `dry_crate`: „Ziegelkiste · Stufe 1/6 · 0 / 40 Ziegel · fängt bis 2,2 m · F Upgrades“. Kein Netzwerk-/EXE-Lauf (nettest bei 0.9.95).

## Testbericht 0.9.93
- Logik 1042/1042 (0 Fehler, Ladeprüfung 0 Fehler; 5 neue Brennofen-Prüfungen, einzeln im Lauf bestätigt). Screenshot `dry_kiln`: „Brennofen · Stufe 1/7“, F Upgrades. Kein Netzwerk-/EXE-Lauf.

## Testbericht 0.9.92
- Logik 1038/1038 (0 Fehler, Ladeprüfung 0 Fehler). Netzwerk 228/228, HOST_HASH = CLIENT_HASH 1779158216, fails=0. Screenshots `rampcart` (Karren y 0,98 auf der Rampe) und `decks_rail` (Geländer endet am Lager) geprüft. Kein EXE-Build.

## Testbericht 0.9.91
- Logik 1038/1038 (0 Fehler, Ladeprüfung 0 Fehler; neuer Test `_placement0991_tests`). Netzwerk (nettest) 228/228, HOST_HASH = CLIENT_HASH 1003060676, fails=0 (erster Lauf mit symmetrischen Vollmaßen scheiterte an 2 Abläufen: Regal vor Schöpfrad/Lehmbagger – deshalb Grundriss am Boden und je Seite). Kein EXE-Build (Nick). Modellmaße per `--footprints 1` gemessen.

## Testbericht 0.9.90 (gilt gebündelt für 0.9.86–0.9.90)
- Logik 1028/1028 (0 Fehler, Ladeprüfung 0 Fehler). Netzwerk (nettest) 228/228, HOST_HASH = CLIENT_HASH 2149073466, fails=0. EXE-Build ohne FEHLER (Version 0.9.90.0). EXE-Netzwerktest 228/228, HOST_HASH = CLIENT_HASH 2163023406, fails=0.
- Screenshots `dry_rack`, `dry_kiln` (`--dryshow 1`): Tooltips korrekt, keine SCRIPT ERROR (vorher Absturz durch fehlendes `notes`).

## Testbericht 0.9.89
- Logik 1028/1028 (0 Fehler, Ladeprüfung 0 Fehler; neue Prüfung Ziegelkiste/Lehmtrichter am Formgestell). Tooltip nicht per Screenshot geprüft. Netzwerk/EXE gebündelt bei 0.9.90.

## Testbericht 0.9.88
- Logik 1027/1027 (0 Fehler, Ladeprüfung 0 Fehler; neue Prüfung Trocknungsquellen Brennofen +300 % / Ventilator +50 %). Tooltip nicht per Screenshot geprüft. Netzwerk/EXE gebündelt bei 0.9.90.

## Testbericht 0.9.87
- Logik 1026/1026 (0 Fehler, Ladeprüfung 0 Fehler; Brennofen-Reichweite 3,3 m innen / 3,5 m außen, Zählung der beheizten Gestelle). Tooltip nicht per Screenshot geprüft. Netzwerk/EXE gebündelt bei 0.9.90.

## Testbericht 0.9.86
- Logik 1024/1024 (0 Fehler, Ladeprüfung 0 Fehler; neuer Test `_holes0986_tests`). Netzwerk/EXE gebündelt bei 0.9.90 (zuletzt 0.9.85: 228/228).

## Testbericht 0.9.85 (gilt gebündelt für 0.9.81–0.9.85)
- Logik 1021/1021 (0 Fehler, Ladeprüfung 0 Fehler). Netzwerk (nettest) 228/228, HOST_HASH = CLIENT_HASH 2470698871, fails=0. EXE-Build ohne FEHLER (Version 0.9.85.0). EXE-Netzwerktest 228/228, HOST_HASH = CLIENT_HASH 1502481835, fails=0.

## Testbericht 0.9.84
- Logik 1021/1021 (0 Fehler, Ladeprüfung 0 Fehler; `_polish_pose_tests` auf SIZE angepasst, Hacken-Test erweitert, Wegsuche-Test mit 5 Tempi). Screenshots Polierstein, Schleifrad, Sänfte geprüft. Netzwerk/EXE gebündelt bei 0.9.85 (zuletzt 0.9.80: 228/228).

## Testbericht 0.9.83
- Logik 1020/1020 (0 Fehler, Ladeprüfung 0 Fehler; neuer Test zu `ShabtiView.show_hoe`). Hacke/Korb und 0.9.82-Nachbesserung (Ego-Hände) per Screenshot geprüft (`--freeshabti`, `--carryshabti`). Netzwerk/EXE gebündelt bei 0.9.85 (zuletzt 0.9.80: 228/228).

## Testbericht 0.9.82
- Logik 1019/1019 (0 Fehler, Ladeprüfung 0 Fehler). Tragen/Funken nur per Screenshot geprüft (ViewModel braucht Autoloads). Netzwerk/EXE gebündelt bei 0.9.85 (zuletzt 0.9.80: 228/228).

## Testbericht 0.9.81
- Logik 1019/1019 (0 Fehler, Ladeprüfung 0 Fehler), Screenshot der Shabti-Figur geprüft. Netzwerk/EXE gebündelt bei 0.9.85 (zuletzt 0.9.80: 228/228).

## Testbericht 0.9.80
- Logik 1017/1017 (`_nav0980_tests`, 4 neue Prüfungen zur Wegsuche). Netzwerk 228/228 (HOST_HASH = CLIENT_HASH 1410939910, fails=0). Build ohne Fehler (EXE 0.9.80.0). EXE-Test 228/228 (HOST_HASH = CLIENT_HASH 2925159290, fails=0). Gilt gebündelt für 0.9.76–0.9.80.

## Testbericht 0.9.79
- Logik 1013/1013 (`_mantle0979_tests`: Hub zuerst, schnelles Hochschnellen, Ende auf der Fläche, Nicken, Dauer). Screenshot-Ablauf zu Fuß `--demo 5100 --climb 8`: „CLIMB_LOG“ je Stufe 0,6 s, Höhen 2,5/5,0/7,5 m; `build/shots/klettern0979mitte.png` angesehen. Netzwerk/EXE bei 0.9.80.

## Testbericht 0.9.78
- Logik 1008/1008 (neue Prüfung: Sänfte klettert die Pyramide hinauf – Träger auf der Stufe unter ihrem Platz; Screenshot-Ablauf `--litter 1 --ride 1 --climb 8 --demo 5100 --tp 1` meldet „LITTER_CLIMB start_y=0.00 end_y=5.00“, Bild build/shots/saenfte0978.png angesehen). Netzwerk/EXE nicht gelaufen (gebündelt bei 0.9.80).
## Testbericht 0.9.77
- Logik 1006/1006 (neue Prüfung: Taste M belegt, ohne Doppelbelegung, umbelegbar; Umschalten, Anzeige und Chat-Sperre nicht von Hand auf echter Tastatur geprüft). Netzwerk/EXE nicht gelaufen (gebündelt bei 0.9.80).
**Unter Windows am einfachsten** (PowerShell im Projektordner, Umgebungsvariable `GODOT` gesetzt – siehe `tools/godot.ps1`):
`tools\test.ps1` (Logik + Ladeprüfung), `tools\nettest.ps1` (zwei Instanzen), `tools\build.ps1` (EXE), `tools\shot.ps1` (Screenshot).
Die Befehle unten sind die zugrundeliegenden Godot-Aufrufe.

## Testbericht 0.9.76
- Logik 1005/1005 (4 neue Prüfungen in `_names0976_tests()`: eindeutige Markt-Namen, Zählung II/III bei Kauf und Umbenennen, Bereinigung alter Spielstände). Netzwerk/EXE nicht gelaufen (gebündelt bei 0.9.80).

## Testbericht 0.9.75
- Logik 1001/1001. Netzwerk 228/228 (HOST_HASH = CLIENT_HASH 167922679, fails=0). EXE 228/228 (HOST_HASH = CLIENT_HASH 390669864, fails=0, Version 0.9.75.0). Gilt gebündelt für 0.9.71–0.9.75. Screenshot `build/shots/arme0975.png` angesehen (Arme unter der Last). Nach den Tests lief kein Godot-/PyramidCoop-Prozess mehr. Hinweis: bei `shot.ps1 --cam` die Werte in Anführungszeichen setzen; nach jedem Spielstart prüfen, dass das Spiel geschlossen ist.

## Testbericht 0.9.74
- Logik 1000/1000. Screenshots angesehen (`build/shots/kopftuch0974.png`, `kopftuch0974b.png`): rundes Kopftuch, Sprechblase über dem Namensschild. Netzwerk/EXE nicht gelaufen (gebündelt bei 0.9.75). Die Warnung „Parse JSON failed“ im Testlauf stammt vom absichtlich kaputten Spielstand im Backup-Test.

## Testbericht 0.9.73
- Logik 998/998 (6 neue Prüfungen in `_anim0973_tests()`: Shabti-Animationen Watschelgang, Blinzeln, Umschauen, Kopfschütteln). Netzwerk/EXE nicht gelaufen (gebündelt bei 0.9.75). Nicht geprüft: Aussehen der Animationen im Fenster (kein Screenshot).

## Testbericht 0.9.72
- Logik 992/992 (6 neue Prüfungen in `_music_tests()`: feste Melodie je Startwert, nur Töne der Tonleiter, Schluss auf dem Grundton, Oktave, Länge und Pegel, nahtloser Loop). Voller Loop headless berechnet: 2.712 ms für 53,3 s, als WAV gespeichert. Netzwerk/EXE nicht neu (gebündelt bei 0.9.75). Nicht geprüft: Abspielen mit Fenster, Klang (nicht angehört).

## Testbericht 0.9.71
- Logik 986/986 (4 neue Prüfungen in `_tribok_upgrade_tests()`: Falkenauge ×1,25 an der Blide und nur dort, Schreckhaft nicht an Wurfmaschinen, schließen sich aus). Netzwerk/EXE nicht neu (gebündelt bei 0.9.75). Nicht von Hand geprüft: Hinweistext beim Einsetzen eines schreckhaften Shabti.

## Testbericht 0.9.70
- Logik 982/982 (5 neue Prüfungen in `_grand_tests()`: Freischaltung). Netzwerk 228/228 (HOST_HASH = CLIENT_HASH 3609337586, fails=0). EXE 228/228 (Hash 2358636475, fails=0). Gilt gebündelt für 0.9.69–0.9.70. Nicht per Bild geprüft: Hauptmenü mit gesperrtem Eintrag.

## Testbericht 0.9.69
- Logik 977/977 (neu `_grand_tests()`, 9 Prüfungen Große Pyramide). Beitritt Große Pyramide (`tools
ettestgross.ps1`): 3/3 Spieler, `layers=43 total=105995 placed=105995`. Screenshot `build/shots/gross0969.png` geprüft. Netzwerk/EXE gebündelt, zuletzt 0.9.68: 228/228.

## 1. Logik-Tests (ohne Grafik)

```
godot --headless --path . --script res://tests/run_tests.gd
```

## 2. Netzwerk-Integrationstest – zwei echte Instanzen

```
godot --headless --path . -- --host autotest_welt --autotest
godot --headless --path . -- --join 127.0.0.1:24680 --autotest --name Gast
```

Der Client spielt über das Netzwerk: Lehm schöpfen → Form füllen → Trocknung abwarten → Ziegel nehmen → setzen, werfen (Physik) → aufheben → setzen, Kiste befüllen/leeren, abgelehnte Aktionen (ungestützt, belegt, zu wenig Münzen), Chat. Danach vergleicht der Host die Zustands-Prüfsumme und testet Speichern/Laden.

## 3. Mehrspieler-Test

```
godot --headless --path . -- --host mp --autotest --joinonly --port 24690
godot --headless --path . -- --join 127.0.0.1:24690 --autotest --joinonly --name C1   (mehrfach, C1..C7)
```

## 4. Screenshots zur Sichtprüfung

```
godot --path . -- --host demo --demo 6200 --cam 8,1,-45,200,8 --shot shot.png
```

## Testbericht – 06.12.2026 (Version 0.9.68)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 968/968, 0 Fehler (neu: Gravierter Fries, Goldener Ring, 11 Prüfungen) |
| Netzwerk (2 Instanzen) | ✅ 228/228, HOST_HASH = CLIENT_HASH 292630443, fails=0 |
| EXE 0.9.68.0 | ✅ 228/228, Hash 3265539925, fails=0 (gilt auch für 0.9.67) |
| Screenshot | ✅ Krönungstafel zeigt Gravierter Fries +36.000 und Goldener Ring +30.720 (`build/shots/prestige0968.png`, Schalter `--prestige 1 --delay 2`); Beschreibungstexte der Posten erscheinen nur im Detailfeld beim Aufdecken, dort nicht gesehen |

## Testbericht – 06.12.2026 (Version 0.9.67)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 957/957, 0 Fehler (neu: Shabti-Tausch, Blattgold, Feilscherglück, Konsole lehnt Tausch ab) |
| Netzwerk (2 Instanzen) | ✅ 228/228, gleicher Hash bei Host und Gast, fails=0 |
| EXE | gebündelt, zuletzt 0.9.66 (226/226) |
| Screenshot | Kartenmenü, Gold-Figur, HUD-Lieferanzeige ✅ (`build/shots/trader0967.png`, `gold0967.png`, `lieferung0967.png`) |

## Testbericht – 06.12.2026 (Version 0.9.66)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 937/937, 0 Fehler (neu: Honig-Karte, Honigwasser/Gerstentrunk/Milchtee, 6 Rezepte = 6 Plätze) |
| Screenshots | ✅ Händlerkarte Honig, Rezeptbuch mit 6 Rezepten (`build/shots/honig.png`, `herdbuch.png`) |
| Netzwerk (2 Instanzen) | ✅ 226/226, HOST_HASH = CLIENT_HASH 3293769878, fails=0 (gilt für 0.9.64–0.9.66; Zierband-Prüfung angepasst) |
| EXE 0.9.66.0 | ✅ 226/226, Hash 1331715658, fails=0 |

## Testbericht – 06.12.2026 (Version 0.9.65)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 930/930, 0 Fehler (Zierband 30 Ziegel = 7.500 unverändert) |
| Netzwerk / EXE | gebündelt, zuletzt 0.9.63 (226/226) |

## Testbericht – 06.12.2026 (Version 0.9.64)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 930/930, 0 Fehler (neu: Prestige-Multiplikatoren 70/25/15 %, Zähler speichern/laden) |
| Netzwerk / EXE | gebündelt, zuletzt 0.9.63 (226/226) |

## Testbericht – 06.12.2026 (Version 0.9.63)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 923/923, 0 Fehler (neu: `_v0963_tests` – belegte Preise, Goldchance 0,5 %, Preise steigen je Stufe) |
| Netzwerk (nettest) | ✅ 226/226, HOST_HASH = CLIENT_HASH 1362580008, fails=0 |
| EXE (exetest, 0.9.63.0) | ✅ 226/226, Hash 2867307567, fails=0 – gilt gebündelt für 0.9.61–0.9.63 |

## Testbericht – 06.12.2026 (Version 0.9.62)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 912/912, 0 Fehler (neu: `_polish_pose_tests` – Neigung 10–20°, Blick ≤ 10° neben Ziegelmitte, Werkzeug an der Ziegelfläche, Sockel nicht im Boden, Hinsetzen ≤ 30 Bilder ohne Sprung) |
| Screenshot | ✅ `polish_side` – zwei arbeitende Shabti neigen sich zum Ziegel, Werkzeug an der Fläche |
| Netzwerk / EXE | noch nicht gelaufen (gebündelt, offen seit 0.9.61) |

## Testbericht – 06.12.2026 (Version 0.9.61)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 907/907, 0 Fehler (neu: Arbeitsposten 3 → 4 für 800, 18 → 24 m für 1.000) |
| Netzwerk / EXE | noch nicht gelaufen (gebündelt mit den nächsten Versionen) |

## Testbericht – 06.12.2026 (Version 0.9.55)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 892/892, 0 Fehler (neu: Arbeitsposten 2/3/4/6 Plätze und 14/18/24 m, Tontrichter-Stufen, Kürzen zu hoher Stufen beim Laden) |
| 2-Instanzen-Netzwerktest | ✅ 225/225, HOST_HASH = CLIENT_HASH 1064789968, fails=0 |
| Build + EXE-Netzwerktest | EXE 225/225, HOST_HASH = CLIENT_HASH 3984418754, fails=0; Gerüstpreis- und Beuge-Prüfpunkt im AutoTest stabiler gemacht (fielen im EXE-Test zufällig aus) |

## Testbericht – 06.12.2026 (Version 0.9.54)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 889/889, 0 Fehler (neu: Arbeitsbereich-Regler, Tragegewicht/Bremse, XP-Kurve für Ausdauer/Fähigkeit) |
| 2-Instanzen-Netzwerktest | ✅ 225/225, HOST_HASH = CLIENT_HASH 2558069283, fails=0 (neu: Gast stellt Arbeitsbereich ein) |
| Build + EXE-Netzwerktest | EXE 225/225, HOST_HASH = CLIENT_HASH 465629602, fails=0 |
| Screenshot | ✅ `build/shots/v0954_bereich.png` geprüft |

## Testbericht – 06.12.2026 (Version 0.9.53)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 880/880, 0 Fehler (neu: Shabti-XP-Kurve, Kräftiger Bau, Greifarm ab 3.200) |
| 2-Instanzen-Netzwerktest | ✅ 224/224 (kein neuer Netzwerk-Ablauf) |
| Build + EXE-Netzwerktest | ✅ 224/224 (EXE 0.9.53.0) |
| Screenshot | – nicht gemacht (keine neue Grafik) |

## Testbericht – 06.12.2026 (Version 0.9.52)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 876/876, 0 Fehler (neu: Arbeitsposten-Upgrades Plätze/Radius, Glasurzeit 7.000, Basar-Preise, Freischaltschwellen) |
| 2-Instanzen-Netzwerktest | ✅ 224/224 (neu: Gast kauft Arbeitsradius) |
| Build + EXE-Netzwerktest | ✅ 224/224 (EXE 0.9.52.0) |
| Screenshot | – nicht gemacht (keine neue Grafik) |

## Testbericht – 06.12.2026 (Version 0.9.51)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 869/869, 0 Fehler (neu: Polierrad-Stufe-1-Preise 600/300, Tribok-Upgrades und Schützen, glasierter Ziegel 5 Münzen) |
| 2-Instanzen-Netzwerktest | ✅ 223/223 (neu: Tribok-Salve-Upgrade beim Gast) |
| Build + EXE-Netzwerktest | ✅ 223/223 (EXE 0.9.51.0) |
| Screenshot | – nicht gemacht (keine neue Grafik) |

## Testbericht – 06.12.2026 (Version 0.9.50)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 862/862, 0 Fehler (neu: Schlammrad-Schöpfleistung 500 → 2.000, Perlbrause 3:15) |
| 2-Instanzen-Netzwerktest | ✅ 222/222, HOST_HASH = CLIENT_HASH = 2659765413, fails=0 (kein neuer Netzwerk-Ablauf) |
| Build + EXE-Netzwerktest | ✅ 222/222, HOST_HASH = CLIENT_HASH = 3496451609, fails=0 (EXE 0.9.50.0) |
| Screenshot | – nicht gemacht (keine neue Grafik) |

## Testbericht – 06.12.2026 (Version 0.9.49)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 861/861, 0 Fehler (neu: Shabti schnitzt in 50 s bzw. 25 s mit Schnitzhand, Schwindelkopf zu hoch ab Schicht 4, Bau-Grenze, Eigenschaft schlecht) |
| 2-Instanzen-Netzwerktest | ✅ 222/222, HOST_HASH = CLIENT_HASH = 3241655921, fails=0 (kein neuer Netzwerk-Ablauf) |
| Build + EXE-Netzwerktest | ✅ 222/222, HOST_HASH = CLIENT_HASH = 2968519136, fails=0 (EXE 0.9.49.0) |
| Screenshot | – nicht gemacht (keine neue Grafik) |

## Testbericht – 06.12.2026 (Version 0.9.48)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 855/855, 0 Fehler (neu: Sackgasse nur am letzten Bandfeld; Kiste davor hebt sie auf) |
| 2-Instanzen-Netzwerktest | ✅ 222/222, HOST_HASH = CLIENT_HASH = 3512567054, fails=0 |
| Build + EXE-Netzwerktest | ✅ 222/222, HOST_HASH = CLIENT_HASH = 3875821476, fails=0 (EXE 0.9.48.0) |
| Screenshot | – nicht gemacht (nur Tooltip-Text) |

## Testbericht – 06.12.2026 (Version 0.9.47)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 853/853, 0 Fehler (neu: Band fährt 7 Splitter einzeln von der Waschpfanne in die Goldtruhe, nicht in Kiste/Tiegel, volle Truhe, keine Ziegel in der Truhe, Tonklumpen in die Waschpfanne bis voll, Name „Goldsplitter“) |
| 2-Instanzen-Netzwerktest | ✅ 222/222, HOST_HASH = CLIENT_HASH = 3990187863, fails=0 (neu: Gast verlegt Band + Truhe, Client sieht Splitter auf dem Band, 6 kommen in der Truhe an, Truhe geleert und abgeräumt) |
| Build + EXE-Netzwerktest | ✅ 222/222, HOST_HASH = CLIENT_HASH = 77968142, fails=0 (EXE 0.9.47.0) |
| Screenshot | ✅ `build/shots/chips0947.png`: kleine goldene Würfel fahren über das Binsenband zur Schatzkiste |

## Testbericht – 05.12.2026 (Version 0.9.46)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 845/845, 0 Fehler (neu: Trippelschritt läuft ×0,75, Räder ×0,85, schließt Leichtfuß aus; Shabti-Schnitzqualität 62 %) |
| 2-Instanzen-Netzwerktest | ✅ 217/217, HOST_HASH = CLIENT_HASH = 2735390277, fails=0 |
| Build + EXE-Netzwerktest | ✅ 217/217, HOST_HASH = CLIENT_HASH = 3592343053, fails=0 (EXE 0.9.46.0) |
| Screenshot | – keine sichtbare Änderung außer der neuen Eigenschaft im Shabti-Profil (Name/Text aus `Cfg.SHABTI_TRAITS`) |

## Testbericht – 05.12.2026 (Version 0.9.45)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 841/841, 0 Fehler (neu: Reihenfolge beim Schnitzen, Eingangsfach fasst 6, sechs nacheinander geschnitzt, volles Ausgangsfach stoppt Hand und Shabti, Band legt mehrere ein, Migration alter Ritzbänke, Speichern/Laden mit gefüllten Fächern) |
| 2-Instanzen-Netzwerktest | ✅ 217/217, HOST_HASH = CLIENT_HASH = 3733059508, fails=0 (neu: 4 Ziegel auf einmal einlegen → 5 / 6, 4 einzeln zurücknehmen, der vorderste bleibt) |
| Build + EXE-Netzwerktest | ✅ 217/217, HOST_HASH = CLIENT_HASH = 2938097800, fails=0 (EXE 0.9.45.0) |
| Screenshot | ✅ `build\shots\ritz0945.png` (`--host shot_ritz --refine 1 --fly 1 --cam "60,2.2,-72.5,0,-45"`): Tooltip „Eingang 3 / 6 · Ausgang 1 / 6 geschnitzt“, zuletzt 90 % ×2,5, E „Lehmziegel schnitzen“, Linksklick „1 Ziegel nehmen“ |

## Testbericht – 05.12.2026 (Version 0.9.44)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 836/836, 0 Fehler (neu `_carve_game_tests`: je Vorlage leer = 0 % mit Hinweis, halb nachgefahren ≈ halbe Qualität, ganz = 100 % ohne Hinweis, Ausrutscher kosten Qualität; Bewertung in Worten; `carve_brick` übernimmt 72 % → Stufe 70 %, nicht doppelt, leere Bank) |
| 2-Instanzen-Netzwerktest | ✅ 215/215, HOST_HASH = CLIENT_HASH = 1501393390, fails=0 (neu: Ergebnis ohne `req_carve_begin` abgelehnt, nach gut 2 s auf 20 % begrenzt) |
| Build + EXE-Netzwerktest | ✅ 215/215, HOST_HASH = CLIENT_HASH = 16416128, fails=0 (EXE 0.9.44.0 vom 05.12.2026 21:17) |
| Screenshot | ✅ `build\shots\schnitzen044.png` (`--host shot_carve --demo 3000 --spawn hantelbank --menu carve`): Lebenszeichen auf goldenem Ziegel, 61 % nachgefahren, Hinweis „Randlinie oben“, ×1,3. Vorlage war auf Gold zu blass → Schatten unter den Linien ergänzt |

## Testbericht – 05.12.2026 (Version 0.9.43)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 820/820, 0 Fehler (neu `_carve_tests`: Schnitz-Kurve an den Stützpunkten, Code geschnitztes Gold < 256 mit Art und Qualität, Gold 100 % = ×90, alter Code 5 = ×3, Ritzbank schnitzt polierte Ziegel und nicht doppelt, Band legt Gold auf die Bank, keine geschnitzten/Ton, Tiegel nimmt kein geschnitztes Gold, Münzsumme mit Bruchteilen) |
| 2-Instanzen-Netzwerktest | ✅ 212/212, HOST_HASH = CLIENT_HASH = 1963912654, fails=0 |
| Build + EXE-Netzwerktest | ✅ 212/212, HOST_HASH = CLIENT_HASH = 2399629975, fails=0 (EXE vom 05.12.2026 21:00) |
| Screenshots | keiner (nur die Farbe geschnitzter Ziegel ändert sich: Grundfarbe etwas dunkler) |

## Testbericht – 05.12.2026 (Version 0.9.42)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 808/808, 0 Fehler (neu: Schleifrad – zwei Shabti an gegenüberliegenden Balkenenden, Blick in Drehrichtung, stehen statt sitzen, alle 4 Plätze getrennt, Stehplätze belegen keine Bandfelder; Waschpfanne – Shabti auf dem Podest, Blick in die Schale, Figur um Podesthöhe angehoben, Podest belegt sein Feld; Polierstein-Shabti hat `sit`) |
| 2-Instanzen-Netzwerktest | ✅ 212/212, HOST_HASH = CLIENT_HASH = 3806513852, fails=0 (neu: Gast sieht `sit` am Polierstein) |
| Build + EXE-Netzwerktest | ✅ 212/212, HOST_HASH = CLIENT_HASH = 2030747892, fails=0 (EXE vom 05.12.2026 18:09) |
| Screenshots | `build/shots/schleifrad4.png`: vier Shabti stehen um das Rad an den Speichenenden; `build/shots/sieb2.png`: zwei Shabti auf Ziegelpodesten an den Schmalseiten der Waschpfanne |

## Testbericht – 05.12.2026 (Version 0.9.41)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 800/800, 0 Fehler (neu: Kai lässt sich tragen, beim Tragen bleibt das Boot und der Zähler steht, nach dem Absetzen bleibt der Händler) |
| 2-Instanzen-Netzwerktest | ✅ 212/212, HOST_HASH = CLIENT_HASH = 1920428173, fails=0 (neu: Kai tragen, Annehmen abgelehnt ohne Münzverlust, Kai absetzen) |
| Build + EXE-Netzwerktest | ✅ 212/212, HOST_HASH = CLIENT_HASH = 23574424, fails=0 (EXE vom 05.12.2026 17:48) |

## Testbericht – 05.12.2026 (Version 0.9.40)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 796/796, 0 Fehler (neu: Bänder liefern in 8 Gebäude und holen fertige Ware ab, Hockerfelder belegt; 1 Platz ohne Upgrade, 2 getrennte Plätze mit Upgrade „Mannschaft“, keine Doppelbelegung, Platz und Blick exakt, Plätze drehen mit dem Tisch, Spielstand ohne `face` lädt, Sitzhöhe) |
| 2-Instanzen-Netzwerktest | ✅ 210/210, HOST_HASH = CLIENT_HASH = 1385732478, fails=0 (neu: Gast sieht festen Platz und Blick zum Stein, Hostbefehl `TEST_PWORKER`) |
| Build + EXE-Netzwerktest | ✅ 210/210, HOST_HASH = CLIENT_HASH = 1873926440, fails=0 (EXE vom 05.12.2026 17:29) |
| Screenshots | `build/shots/platz_echt.png`, `sitzen3.png`, `sitzen_zwei.png` geprüft |

## Testbericht – 05.12.2026 (Version 0.9.39)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 752/752, 0 Fehler (neu: Händlerwaren je Besuch gemischt – Gesamtwert bleibt, Lehm nur bei Karten mit Waren; Luftzug ×1,3 heizt den Tiegel 30 % schneller; Polierstein 20 → 40, 2 Plätze, Upgrades 100/150 und LEVEL x/5, Stufe 2 = 40/80 und 0,28 s, voller Ausgang stoppt, Speichern/Laden, Migration alter Spielstände) |
| 2-Instanzen-Netzwerktest | ✅ 209/209, Hash 2473527579, fails=0 (Polierstein: alle Lehmziegel auflegen, Server begrenzt das Schrubben, 4 polieren, alle nehmen) |
| Build + EXE-Netzwerktest | ✅ Build 0.9.39.0, 209/209, Hash 1098412905, fails=0 |

## Testbericht – 05.12.2026 (Version 0.9.38)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 744/744, 0 Fehler (neu: Blasebalg heizt Tiegel im Kegel auf 100 %, Tiegel dahinter kühlt ab, Weißglut; Händlerpreis 250 → 500 → 1.250 mit den Ziegeln) |
| 2-Instanzen-Netzwerktest | ✅ 209/209, Hash 3695027192, fails=0 |
| Build + EXE-Netzwerktest | ✅ Build 0.9.38.0, 209/209, Hash 997286778, fails=0 |

## Testbericht – 05.12.2026 (Version 0.9.37)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 740/740, 0 Fehler |
| 2-Instanzen-Netzwerktest | ✅ 209/209, HOST_HASH = CLIENT_HASH 2469479671, fails=0 |
| Screenshot | ✅ `v0937_geliefert.png` (HUD-Lieferkarte „GELIEFERT!“, Hook `--delivered`) |
| Build + EXE-Netzwerktest | ✅ Build 0.9.37.0, 209/209, Hash 502781995, fails=0 (ein früherer Lauf parallel zu einem zweiten Test war gestört; allein wiederholt grün) |

## Testbericht – 05.12.2026 (Version 0.9.36)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 740/740 (neu `_kai0936_tests`: Kai-Bauplan, Freischaltung 2.000, nur einer, Uferregel, alte Spielstände, Abfahrt nach Annehmen, Kegelwinkel) |
| 2-Instanzen-Netzwerktest | ✅ 209/209, HOST_HASH = CLIENT_HASH 2683830470, fails=0 (neu: Kai bauen, Ufer-Regel, Abfahrt nach Annehmen) |
| Screenshot | ✅ `v0936_vorhang.png` (Markt-Vorhang; daraufhin Podeste vor der Öffnung geleert), `v0936_lieferung.png` (HUD-Lieferkarte), `v0936_kegel.png` (Ventilator-Kegel) |
| Build + EXE-Netzwerktest | ✅ PyramidCoop.exe 0.9.36.0; 209/209, HOST_HASH = CLIENT_HASH 3376895883, fails=0 |

## Testbericht – 05.12.2026 (Version 0.9.35)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 733/733 (Materialien, Preis × 1,18, Neubepreisung, verkaufter Platz, Gong-Kosten, Namen säubern, alte Spielstände) |
| 2-Instanzen-Netzwerktest | ✅ 205/205, HOST_HASH = CLIENT_HASH 3628569426, fails=0 (neu: Kauf in die Arme, verkaufter Platz, +18 %, Umbenennen, Gong) |
| Build / EXE-Test | ✅ EXE 0.9.35.0; EXE-Netzwerktest HOST_HASH = CLIENT_HASH 3025876958, fails=0 |
| Screenshot | ✅ `v0935_markt.png` (Stand mit Gold- und Ton-Shabti, Schilder lesbar, „verkauft · an Nick“, Gong, „Neue Gesichter in 2:43“) |

## Testbericht – 05.12.2026 (Version 0.9.34)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 719/719 (Gebetsmatten: Preise, Plätze, Beten erst nach dem Füllen, Segen-Faktor, alte Spielstände; Basar-Freischaltungen und erste Preise) |
| 2-Instanzen-Netzwerktest | ✅ 200/200, HOST_HASH = CLIENT_HASH 667467421, fails=0 (neu: Gebetsmatte kaufen). Zwei Vorläufe hatten je einen zeitabhängigen Ausreißer („Shabti beugt sich“, „Konsole aus“). Der Konsolen-Test prüft jetzt nur noch, dass die 500 nicht gutgeschrieben werden. |
| Build / EXE-Test | ✅ EXE 0.9.34.0; EXE-Netzwerktest 200/200, Hash 748064979, fails=0 |
| Screenshot | ✅ `v0934_bauen.png` (grüne Vorschau, „Wedelständer bauen · 40“ mit Wirkung), `v0934_matten.png` (Monument-Fenster Gebetsmatten 2 → 3 für 1.500) |

## Testbericht – 05.12.2026 (Version 0.9.33)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 708/708 (Preise nach vT, Peitsche kaufen/speichern/migrieren, Ziegelwagen-Preis und Upgrades, Bild der Peitsche) |
| 2-Instanzen-Netzwerktest | ✅ 199/199, HOST_HASH = CLIENT_HASH 2950707602, fails=0 (neu: ohne Peitsche kein Knall, Peitsche kaufen) |
| Build / EXE-Test | ✅ EXE 0.9.33.0; EXE-Netzwerktest 199/199, Hash 1358031459, fails=0 |
| Screenshot | ✅ `v0933_spass.png` (Peitsche als erste Karte in Spaß), `v0933_wagen.png` (Wagen-Fenster Ladefläche/Räder, Stufe 1/8) |

## Testbericht – 05.12.2026 (Version 0.9.32)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 697/697 (Baumenü-Reihenfolge, Upgrade-Fenster, Blasebalg-Upgrades, Goldschmelze-Preise) |
| 2-Instanzen-Netzwerktest | ✅ 197/197, HOST_HASH = CLIENT_HASH 3686322315, fails=0 |
| Build / EXE-Test | ✅ EXE 0.9.32.0; EXE-Netzwerktest 197/197, Hash 1467221218, fails=0 |
| Screenshot | ✅ `plans_transport.png` (Reihenfolge Transportieren), `info_kurbel.png` (Fenster ohne Upgrades), `up_rad.png` (Upgrade-Karten mit Stufenbalken, grüner Zielwert, Mannschaftsleiste) |

## Testbericht – 05.12.2026 (Version 0.9.31)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 688/688, Ladeprüfung 0 Fehler. Neu: `_storage0931_tests` (16 Prüfungen: Upgrade-Reihen für Tontrichter, Lehmhaufen und Ziegelspeicher) |
| 2-Instanzen-Netzwerktest | ✅ 197/197 Client, Prüfsummen identisch (935868066), `fails=0` |
| Build | ✅ EXE 0.9.31.0 |
| Netzwerktest mit der EXE | ✅ 197/197, Prüfsummen identisch (1808364067), `fails=0` (zwei saubere Läufe; ein früherer Lauf war durch eine parallel laufende Instanz gestört) |
| Screenshot | – keine neuen Modelle |

## Testbericht – 04.12.2026 (Version 0.9.30)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 672/672, Ladeprüfung 0 Fehler. Neu: `_kiln0930_tests` (13 Prüfungen: Videowerte 6/7/17/52 U/min, Kurbel → Ofen 8 U/min, 2,4 s je Ziegel, 32 Belastung, Tooltip, in 12,5 s fünf statt vier Ziegel) |
| 2-Instanzen-Netzwerktest | ✅ 196/196 Client, Prüfsummen identisch (3892909148), `fails=0` |
| Build | ✅ EXE 0.9.30.0 |
| Netzwerktest mit der EXE | ✅ 196/196, Prüfsummen identisch (3313552516), `fails=0` |
| Screenshot | – nur Tooltip-Text geändert, kein neues Modell |

## Testbericht – 04.12.2026 (Version 0.9.29)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 659/659, Ladeprüfung 0 Fehler. Neu: `_video0929_tests` (19 Prüfungen: Preise mit Faktor, Freischaltwerte, Perlbrause 3 Min., Wasserscheu an vier Plätzen, beim Lehm und am Strömungsrad) |
| 2-Instanzen-Netzwerktest | ✅ 196/196 Client, Prüfsummen identisch (1200911119), `fails=0` |
| Build | ✅ EXE 0.9.29.0 |
| Netzwerktest mit der EXE (`tools\exetest.ps1`) | ✅ 196/196, Prüfsummen identisch (3998147967), `fails=0` |
| Screenshot | – keine sichtbare Änderung (nur Werte und eine Eigenschaft) |

## Testbericht – 04.12.2026 (Version 0.9.28)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 640/640, Ladeprüfung 0 Fehler. Neu: `_act0928_tests` (9 Prüfungen zur Arbeitsbewegung) |
| 2-Instanzen-Netzwerktest | ✅ 196/196 Client, Prüfsummen identisch (3485104727), `fails=0`. Neu: Der Gast sieht `bow` beim Ziegelsetzen, beim Nickerchen ist `act` leer |
| Netzwerktest mit der EXE (`tools\exetest.ps1`) | ✅ 196/196, Prüfsummen identisch (2804296058), `fails=0`, EXE 0.9.28.0 |
| Screenshot | ✅ `build\shots\arbeit028.png` (`--coins 5000 --shabti 3 --work 1`): vorbeugen, schaukeln und stemmen nebeneinander |

## Testbericht – 04.12.2026 (Version 0.9.27)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 631/631, Ladeprüfung 0 Fehler |
| Build (`tools\build.ps1`, jetzt mit Abbruch bei Fehlern) | ✅ EXE 0.9.27.0 neu geschrieben, Version passt zu `Cfg.GAME_VERSION` |
| Netzwerktest mit der EXE (neu: `tools\exetest.ps1`) | ✅ 194/194 Client, Prüfsummen identisch (1600874269), `fails=0`. Host und Gast sind beide `PyramidCoop.exe --headless`. Erster Lauf 193/194: Das neue Skript übergab eine falsche Test-Kennung (`--pid`), das ist korrigiert. Es war kein Spielfehler |
| Nicht geprüft | EXE mit Fenster, Beitritt über zwei echte Netzwerke |

## Testbericht – 04.12.2026 (Version 0.9.26)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 631/631, Ladeprüfung 0 Fehler. Neu `_litter0926_tests`: Figur sitzt auf dem Kissen, Kopf unter dem Baldachin, Ego-Augenhöhe passt |
| 2-Instanzen-Netzwerktest | ✅ 194/194 Client, Prüfsummen identisch (72965797), `fails=0` (vor der Änderung ebenfalls 194/194, 3599204388) |
| 8-Spieler-Test (neu: `tools\nettest8.ps1`) | ✅ Host + 7 headless Gäste unter Windows: `HOST_MAX_ROSTER 8`, jeder Gast `roster=8 players=8`, keine Fehlermeldungen |
| Screenshot | ✅ `build\shots\saenfte026a.png` (vorher: Schurz hängt unter dem Sitz), `saenfte026b.png` (von hinten) und `saenfte026c.png` (von vorne): Figur sitzt auf dem Kissen, Kopf unter dem Baldachin (`--litter 1 --ride 1 --tp 1/2`) |
| Nicht geprüft | Beitritt über das Internet von einem zweiten PC (Router, UPnP, Firewall). Alle Tests laufen auf einem PC über 127.0.0.1 |

## Testbericht – 04.12.2026 (Version 0.9.25)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 627/627, Ladeprüfung 0 Fehler. `_ghost0924_tests` erweitert: `WorldState.new_object_data` liefert für 7 Typen dasselbe wie `add_object`; Hammer-Bauen nutzt das Modell und setzt nur bei sichtbarer Vorschau |
| 2-Instanzen-Netzwerktest | ✅ 194/194 Client, Prüfsummen identisch (2446115830), `fails=0`. Keine neue Prüfung, nur Anzeige |
| Screenshot | ✅ `build\shots\hammer025.png` (`--tool 3 --plan polierrad`, 2 Münzen): Schleifrad rot (zu teuer). `build\shots\hammer025b.png` (`--coins 5000`, freier Platz): blau durchscheinend |

## Testbericht – 04.12.2026 (Version 0.9.24)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 625/625, Ladeprüfung 0 Fehler. Neu `_ghost0924_tests` (4 Prüfungen): Glas-Material auf allen, auch verschachtelten Teilen, keine Kollision, keine Schrift und kein Schatten, Modell beim Tragen und Kasten bei Gerüstdecks |
| 2-Instanzen-Netzwerktest | ✅ 194/194 Client, Prüfsummen identisch (1243375376), `fails=0`. Keine neue Prüfung, weil sich nur die Anzeige geändert hat |
| Screenshot | ✅ `build\shots\tragen024.png` (`--carry polierrad`): Das Schleifrad steht grün und durchscheinend in Originalgröße am Zielort, Tooltip „Trägt · Schleifrad“ |
| EXE | ✅ 0.9.24.0 gebaut |
| Nicht automatisch getestet | Von Hand tragen und drehen, rote Vorschau an einem blockierten Platz |

## Testbericht – 04.12.2026 (Version 0.9.23)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 621/621, Ladeprüfung 0 Fehler. Neu `_poses0923_tests` (6 Prüfungen): Haltung beim Nickerchen, danach wieder aufrecht, eine neue Haltung löst den Abgleich aus, Haltung beim Innehalten (Schusselig), Stolperfuß stolpert und liegt, Neigung der Figur je Haltung |
| 2-Instanzen-Netzwerktest | ✅ 194/194 Client, Prüfsummen identisch (1217949600), `fails=0`. Neu: `TEST_TRIP`, gestolperter Shabti liegt auch beim Gast (Haltung „trip“, Figur geneigt) |
| Screenshot | ✅ `build\shots\haltungen023.png` (`--shabti 3 --poses 1`): eingenickt mit „z z z“, schief beim Grübeln, flach liegend mit Lehmfleck. Im ersten Bild überdeckte das „z z z“ den Namen. Es sitzt jetzt seitlich, danach liefen die Logiktests erneut mit 621/621. |
| EXE | ✅ 0.9.23.0 gebaut |

## Testbericht – 04.12.2026 (Version 0.9.22)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 615/615, Ladeprüfung 0 Fehler. Neu `_mudwheel0922_tests` (13 Prüfungen): Stufe bis 11 und 2 Läufer, Startwerte, 250 g/s ohne Welle, 5 kg in 20 s, Welle 12 U/min ×2,12, langsame Welle bremst nicht, ein/zwei/drei Läufer, E zählt als Läufer, Schöpfleistung ×2,6, nur Formen statt Lehmtrichter, im Landesinneren nichts, alter Spielstand auf Stufe 1 |
| 2-Instanzen-Netzwerktest | ✅ 193/193 Client, Prüfsummen identisch (2206224993), `fails=0`. Neu: Gast läuft im Schlammrad (Läufer-Faktor ×2,5 kommt an), Upgrades und Läufer-Zeile beim Gast. Der erste Lauf scheiterte, weil das Regal außerhalb der Wurfweite stand. Behoben, indem die Wurfweite wieder ab dem Radrand zählt (+1,5 m wie vor 0.9.22). |
| Screenshot | ✅ `build\shots\schlammrad022.png` (`--mudwheel 1`): Tooltip „Stufe 1/11“, Trog, „Schöpft 15 kg Lehm pro Minute“, Läufer 0/2, E selbst laufen, F Upgrades. Die falsche rote Zeile „Noch kein Antrieb“ war zu sehen und ist entfernt. Danach liefen die Logiktests erneut mit 615/615. |
| EXE | ✅ 0.9.22.0 gebaut |
| Nicht automatisch getestet | Upgrade-Menü (F) des Schlammrads von Hand, Shabti als Läufer im echten Spiel |

## Testbericht – 03.12.2026 (Version 0.9.21)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 602/602, Ladeprüfung 0 Fehler. Neu `_serve0921_tests` (11 Prüfungen): Kiste tragen, Freund bedienen (Wirkung beim Freund, nicht beim Reichenden), selbst trinken aus der Hand, satter Freund (Meldung mit Namen, keine Flasche weg), „eine Flasche“/„ein Glas“, Reichweite/Kegel, Tasten und Hinweis im Quelltext, Flaschenzahl in der Hand |
| 2-Instanzen-Netzwerktest | ✅ 191/191 Client, Prüfsummen identisch (3580383784, zweiter Lauf nach den Leisten-Änderungen), `fails=0`. Neu: Gast hebt die Kiste auf, trinkt mit R selbst, reicht dem Host zwei Flaschen (Host hat die Wirkung), dritte abgelehnt (satt), `TEST_CRATE1` (1 Flasche) kommt an, letzte Flasche → Kiste aus der Hand verschwunden |
| Screenshot | ✅ `build\shots\bedienen021.png` (`--serve 2`, Freund-Attrappe) und `bedienen021b.png` (`--serve 1`): Tooltip mit Restflaschen, „Bodo eine Flasche Perlbrause reichen“, R selbst trinken, T absetzen; Leiste „Trägt · Proviant-Kiste“ |
| EXE | ✅ 0.9.21.0 gebaut |
| Nicht automatisch getestet | Zielen auf einen echten Mitspieler von Hand (Kegel ±20° [A]) |

## Testbericht – 03.12.2026 (Version 0.9.20)

| Test | Ergebnis |
|---|---|
| Logik-Tests + Ladeprüfung | ✅ 591/591, Ladeprüfung 0 Fehler. Neu `_frieze_tests` (11 Prüfungen): Ring von Schicht 6 = 160 Ziegel, 30 um die Ecke ergeben +7.500, Lücke trennt die Reihe, 19 sind zu wenig, Reihe über den Ringanfang, ganzer Ring, tiefere Schicht bei Gleichstand, Inneres zählt nicht |
| 2-Instanzen-Netzwerktest | ✅ 185/185 Client, Prüfsummen identisch (1059423233), `fails=0`. Neu: Nach `TEST_FINISH` (mit 30 geschnitzten Ziegeln auf Schicht 6) zeigt die Tafel des Gasts das Zierband |
| Screenshot | ✅ `build\shots\zierband020.png` (`--host shot_fries --ending 1 --fries 1`): Posten „Zierband +7.500“ groß auf der Tafel, die Reihe leuchtet auf der sechsten Stufe |
| EXE | ✅ 0.9.20.0 gebaut |
| Nicht automatisch getestet | Leuchten während der laufenden Tafel von Hand angesehen (nur der Screenshot mit übersprungener Tafel) |

## Testbericht – 03.12.2026 (Version 0.9.19)

| Test | Ergebnis |
|---|---|
| Logik-Tests | ✅ 580/580, Ladeprüfung 0 Fehler. Neu `_traits0919_tests` (26 Prüfungen): Gegensätze nie zusammen im Markt, neue Eigenschaften kommen vor, Zartgefühl +25 % an Schleifrad/Ofen/Schmelze/Polierstein, Schnitzhand ×2 an der Ritzbank, Breite Schultern +2 Ziegel/+300 g/+10 %, Leichtfuß +30 % Laufen und +15 % Tretrad/Strömungsrad, Standfest auf der Pyramide, Hellwach/Schlafmütze ±10 % und Nickerchen-Abstand, Lernen ×1,5/×0,5, Lohn ×0,5/×2, Taktgeber/Miesepeter auch in Mannschaften, Glückskäfer, Schusselig, Stolpern 3/9/0 von 120 Gängen, Nickerchen in der Simulation (zählt nicht zur Mannschaft). Angepasst: Vielfraß ×2, Erfahrung in halben Punkten |
| 2-Instanzen-Netzwerktest | ✅ 184/184 Client, Prüfsummen identisch (3901857906), `fails=0`. Neu: `TEST_NAP` – Gast sieht den Shabti einnicken und danach weiterarbeiten |
| Screenshot | ✅ `build\shots\eigenschaften019.png` (`--demo 1200 --shabti 2 --traits skarabaeus+gelehrig+noergler+vergesslich --menu shabti_profile`): Profil mit zwei grünen und zwei roten Eigenschaften |
| EXE | ✅ 0.9.19.0 gebaut |
| Nicht automatisch getestet | Nickerchen und Stolpern von Hand im Spiel angesehen (nur Status-Text, keine eigene Haltung der Figur) |

## Testbericht – 03.12.2026 (Version 0.9.18)

| Test | Ergebnis |
|---|---|
| Logik-Tests | ✅ 554/554, Ladeprüfung 0 Fehler. Neu `_provision0918_tests` (20 Prüfungen): ohne Kai kein Angebot, Kauf stellt die Kiste neben den Kai (dreht mit dem Kai), 6 Flaschen, mit Ziegeln +25 % Tempo (ohne Ziegel nicht), Schöpfen ×1,25, Segensleiste, keine Wackelbeine, Bauch nach zwei Flaschen voll, Freunde trinken aus derselben Kiste, Ablauf, leere Kiste, Einzahl im Tooltip, Speichern, eigener Name. `_trader0917_tests` stellt jetzt einen Kai auf, damit alle 13 Karten vorkommen |
| 2-Instanzen-Netzwerktest | ✅ 182/182 Client, Prüfsummen identisch (1775936614), `fails=0`. Neu: `karte proviant_brause` → die Kiste steht beim Gast am Kai, der Gast trinkt (noch 5 Flaschen, Schöpfen +25 %). Test-Befehle `TEST_BELLY` (Bauch leeren) und `TEST_PACK` hält den Selbst-Beam des Mutterschiffs 30 s an (vorher Zeitrennen: „Nur noch ein Ding übrig (0)“, durch Gegentest ohne Kiste bestätigt) |
| Screenshot | ✅ `build\shots\brause018.png` (`--host shot_b --brause 1 --fly 1 --cam "-2.3,0.4,-88.3,0,-30"`): volle Kiste mit 6 Flaschen, angebrochene mit 2, Tooltip „Proviant-Kiste · noch 2 Flaschen“, Perlbrause mit Restzeit in der Segensleiste |
| EXE | ✅ 0.9.18.0 gebaut |
| Nicht automatisch getestet | Rülpser angehört (kein Lautsprecher-Zugriff), Kiste tragen von Hand, Händlerkarte im Menü (Kartenbild „crate“ nur im Code) |

## Testbericht – 03.12.2026 (Version 0.9.17)

| Test | Ergebnis |
|---|---|
| Logik-Tests | ✅ 534/534, Ladeprüfung 0 Fehler. Neu `_trader0917_tests`: drei verschiedene Karten je Besuch, alle 12 Karten kommen vor, Handbinden 2 / Goldfäustlinge 4 je Klick, Binsensohlen +5 %, Gewichte +1 (auf höchster Stufe nicht mehr angeboten), Gerste erst nach dem Kauf, Rückenwind +25 % und Verlängerung, Ablauf nach 10 Min., Gunst des Schreibers ×2 Erfahrung, Mittagsglut (Fayenceofen, Goldschmelze), Speichern, Übergabe an Gäste. `_folgepreis_tests` prüft die neuen Folgepreise. Sirup braucht jetzt den Kauf |
| 2-Instanzen-Netzwerktest | ✅ 180/180 Client, Prüfsummen identisch (3385877564), `fails=0`. Neu: Binsensohlen, Rückenwind und Ziegenmilch über die Konsole – der Gast läuft schneller, sieht den Segen und hat die Zutat. Der alte Händlerablauf erzwingt seine drei Karten über `forced_offers` |
| Screenshot | ✅ `build\shots\haendler017.png` (`--demo 3000 --trader 1 --offers segen_ra+leinenhandschuhe+zutat_sirup --menu trader`): drei neue Karten mit Bild, Art, Text und Preis lesbar |
| EXE | ✅ 0.9.17.0 gebaut |
| Nicht automatisch getestet | Segensleiste mit Restzeit im HUD (nur im Code, kein Screenshot), Teeküche mit gekaufter Gerste von Hand |

## Testbericht – 03.12.2026 (Version 0.9.16)

| Test | Ergebnis |
|---|---|
| Logik-Tests | ✅ 507/507, Ladeprüfung 0 Fehler. `_plan_icon_tests` prüft jetzt: jeder sichtbare Bauplan hat ein Bild (genau 62), versteckte Pläne haben keins, ein langer Kartentitel bekommt eine kleinere Schrift und passt in eine Zeile, ein kurzer behält 17 pt |
| 2-Instanzen-Netzwerktest | ✅ 178/178 Client, Prüfsummen identisch (4266267364), `fails=0`. Kein neuer Ablauf, die Bilder sind reine Anzeige |
| Screenshot | ✅ `build\shots\bilder_transport.png`, `bilder_foerder.png`, `bilder_antrieb.png`, `bilder_pyramide.png`, `bilder_monumente.png`, `bilder_ausruhen.png`, `bilder_spass.png` (`--demo 12000 --menu plans --tab <reiter>`). Alle 44 neuen Bilder sind zu erkennen. Der Schakal war im ersten Bild auf der dunklen Karte unsichtbar, das ist behoben. „Ziegelschubkarre“ bricht nicht mehr im Wort um. In „Spaß“ ist die zweite Kartenreihe unten angeschnitten, dort muss man scrollen |
| EXE | ✅ 0.9.16.0 gebaut |
| Nicht automatisch getestet | Andere Fenstergrößen |

## Testbericht – 03.12.2026 (Version 0.9.15)

| Test | Ergebnis |
|---|---|
| Logik-Tests | ✅ 504/504, Ladeprüfung 0 Fehler (nach der letzten Änderung noch einmal gelaufen). `_plan_icon_tests` prüft jetzt alle Baupläne in Ton, Gold und Veredeln, genau 18 Bilder und ein Symbol für jeden der 11 Reiter |
| 2-Instanzen-Netzwerktest | ✅ 178/178 Client, Prüfsummen identisch (3618986522), `fails=0`. Kein neuer Ablauf: Bilder, Symbole und Menü-Layout sind reine Anzeige |
| Screenshot | ✅ `build\shots\bilder_gold.png`, `bilder_veredeln.png`, `bilder_ton.png`: Alle 9 neuen Bilder sind zu erkennen und sitzen mittig. Linie unter der Überschrift auf Höhe der Suchfeld-Unterkante, die Karten beginnen etwa auf der Höhe des ersten Reiters (±2 px durch den Knopfrand), die fünfte Karte schließt rechts ab. Das Fenster ist in „Ton“ und „Gold“ gleich groß (ein erster Versuch machte das Fenster in „Ton“ breiter, behoben). `bilder_suche.png` (`--search e`, mehr als 10 Treffer): Scrollleiste erscheint, die Karten rücken zusammen, nichts wird abgeschnitten, das Fenster bleibt gleich groß. `reiter_symbole.png` (`--tab antrieb`): alle 11 Symbole links im Knopf erkennbar, Zahnrad vor der Überschrift, Text nicht überdeckt |
| EXE | ✅ 0.9.15.0 gebaut |
| Nicht automatisch getestet | Andere Fenstergrößen |

## Testbericht – 03.12.2026 (Version 0.9.14)

| Test | Ergebnis |
|---|---|
| Logik-Tests | ✅ 501/501, Ladeprüfung 0 Fehler. Neu: `_folgepreis_tests` (Formgestell 70/82/111, Wedelständer 48/78, Polierstein 115, Kiste 44, Speicher 420, Rampe 27 bei 4, Rundung halber Werte auf gerade Zahl). Doku-Test prüft jetzt auch `docs/UPGRADES.md` |
| 2-Instanzen-Netzwerktest | ✅ 178/178 Client, Prüfsummen identisch (792583248), `fails=0`. Ein erster Lauf mit dem kaputten A-018-Entwurf in `PlanIcon.gd` zeigte Parser-Fehler im Hauptmenü (177/178), nach dem Zurücksetzen sauber |
| Screenshot | – keine neue Anzeige, nur andere Preise |
| Nicht automatisch getestet | Preise im Baumenü von Hand |

## Testbericht – 03.12.2026 (Version 0.9.13)

| Test | Ergebnis |
|---|---|
| Logik-Tests | ✅ 495/495, Ladeprüfung 0 Fehler. Neu: `_plan_icon_tests`. Jeder Ton-Bauplan hat ein eigenes Bild, jeder Eintrag in `PlanIcon.PLANS` ist ein Bauplan mit Zeichenzweig, und ein Plan ohne Bild (Baugerüst) zeigt keins |
| 2-Instanzen-Netzwerktest | ✅ 178/178 Client, Prüfsummen identisch (3544427191), `fails=0`. Kein neuer Ablauf: Die Bilder sind reine Anzeige |
| Screenshot | ✅ `build\shots\bilder_ton.png` (`--menu plans --tab ton`): Alle 8 Karten des Reiters zeigen ihr Bild mittig, die Karten bleiben gleich groß, nichts wird abgeschnitten. Die Bilder sind eher klein (56 px hoch) |
| Nicht automatisch getestet | Bilder bei anderen Fenstergrößen. Die Glutnadel-Zeichnung ist im Baumenü nicht zu sehen (gibt es nur beim Händler) |

## Testbericht – 03.12.2026 (Version 0.9.12)

| Test | Ergebnis |
|---|---|
| Logik-Tests | ✅ 492/492. Neu: `_dredger_tests` (Preis 3.000, frei ab 6.000, Stufe bis 10, 2 Plätze; frisch 3,5 m / 40 kg / ×1; ohne Fahrer kein Graben; mit Fahrer 1,2 kg/s bei 16 U/min, doppelt bei 32; in 10 s rund 12 kg; Kasten voll bei 40 kg; Tooltip ohne Ziel; wirft in Formen in 3 m, nicht in 5 m; füllt Lehmtrichter; mit 6 m erreicht er die 5-m-Formen; Grabkraft ×1,5 → 1,8 kg/s; keine Klumpen auf Bändern; fern vom Ufer kein Graben; alte Spielstände bekommen Upgrades). Alter Band-Test des Tonschöpfers entfernt. Namensprüfung um „Tonschöpfer“ und die Original-Upgradenamen erweitert |
| 2-Instanzen-Netzwerktest | ✅ 178/178 Client, Prüfsummen identisch (2357122903), `fails=0`. Neu `_dredge_run` (Host-Hilfe `TEST_DREDGE`): 6.000 Ziegel, Lehmbagger + Kurbel + Übersetzung ÷2 + Regal bauen, kostet 3.000, ohne Fahrer Faktor 0, E → Gast sieht Faktor ×1, Regal in 3,7 m außer Reichweite, Upgrade Wurfweite für 600, 4 U/min ohne Überlast, Ton im Regal, Tooltip mit 4,5 m |
| Screenshot | ✅ `build\shots\lehmbagger.png` (Hook `--clay`): Schöpfrad mit Töpfen, Gestell und Antriebskasten am Ufer, ragt nirgends hindurch. Der Kasten ist vom Regal davor verdeckt |
| Nicht automatisch getestet | E am Bagger und Shabti in der Mannschaft von Hand, Upgrade-Menü (F) im Bild, Hilfe-Text im Spiel im Bild |

## Testbericht – 03.12.2026 (Version 0.9.11)

| Test | Ergebnis |
|---|---|
| Logik-Tests | ✅ 477/477. Neu: `_v0911_tests` (über der äußersten Reihe keine Zelle; am Stufenrand rastet der Ziegel eine Reihe nach innen ein, auch an der hinteren Ecke; innen ändert sich nichts; neben der Grundfläche und zwei Ziegel daneben rastet nichts ein; eingerasteter Ziegel lässt sich setzen; Konsole auf Strg+K; Tastenname „Strg+K“; Tasten ohne Umschalter unverändert; Strg+K passt, K allein nicht). Steuerungs-Test auf Strg+K umgestellt |
| 2-Instanzen-Netzwerktest | ✅ 168/168 Client, Prüfsummen identisch (3921656156), `fails=0`. Neu: Host benutzt die Konsole, obwohl sie für Gäste aus ist; Gast bleibt dabei gesperrt |
| EXE | ✅ gebaut 03.12.2026 11:54 (112.371.376 Byte), startet headless mit Exitcode 0. Dateieigenschaften: Datei- und Produktversion 0.9.11.0 |
| Nicht automatisch getestet | Strg+K auf echter Tastatur, Randziegel im Spiel von Hand, neue Tooltips im Bild (kein Screenshot für diese Version) |

## Testbericht – 03.12.2026 (Version 0.9.10)

| Test | Ergebnis |
|---|---|
| Logik-Tests | ✅ 465/465. Neu: `_namen0910_tests` (keine alten Namen aus dem Original in Spieltexten aller Skripte, Kommentare ausgenommen; eindeutige Bauplannamen; Händlernamen ≠ Shabti-Namen; Stichproben; Spielerdoku passt zu den Spieldaten; keine alten Namen in der Doku; T und ^ in der Steuerung; Schrägaufzug +8 % und Weckhorn ab 500), `_player_id_tests` (Fortschritt an Kennung statt Name: Umbenennen mit Upgrades, fremder Name, alter Eintrag, kein Überschreiben, zweites Fenster, ohne Kennung, Speichern/Laden, nicht an Gäste, Migration v7 → v8). Sound-Test „kein harter Einsatz“ jetzt reproduzierbar |
| 2-Instanzen-Netzwerktest | ✅ 166/166 Client, Prüfsummen identisch (1470609680), `fails=0`. Neu: Gast mit eigener Kennung (`--pid gast_autotest`) heißt „Gast“ und bekommt keine Kennungen im Snapshot |
| Screenshot | ✅ `docs/screenshots/v0910_baumenue.png` (Reiter „Spaß und Chaos“ mit neuen Namen, deutsche Unterzeile), `docs/screenshots/v0910_upgrade_goldschmelze.png` („Stufe 3/11“, Schmelztopf, Vergoldedauer, Ziegelablage) |
| EXE | ✅ gebaut 03.12.2026 02:06 (112.490.592 Byte), startet headless mit Exitcode 0 |
| Nicht automatisch getestet | Grammatik der neuen Namen in allen Menüs (nur Diff gelesen); `HILFE.md` nicht mit einem echten zweiten Netz durchgespielt; Umbenennen mit echtem Wiederbeitritt über das Netz (nur Logik-Test) |

## Testbericht – 03.12.2026 (Version 0.9.9)

| Test | Ergebnis |
|---|---|
| Logik-Tests | ✅ 444/444. Neu: `_console_tests` (Eingabe mit „/“, Großbuchstaben und Umlauten; geld +/−, nie unter 0, höchstens 1.000.000; Händlerkarten gratis, doppelt abgelehnt; Almanach +1 Stufe; Obelisk-Bauplan frei; Aktionen befreien/speichern/händler/zurück/zurück sicherung; unbekannter Befehl; Hilfe und `docs/KONSOLE.md` enthalten alle Befehle und Kartenkürzel; Handel vergibt Karten wie bisher; Konsole von Haus aus aus, Taste ^ frei belegbar), `_soft_sound_tests` (kein Sound setzt in den ersten 5 ms mit mehr als halbem Pegel ein; Schritt besonders weich, leiser, dunkel) |
| 2-Instanzen-Netzwerktest | ✅ 165/165 Client, Prüfsummen identisch, `fails=0`. Neu: `_plans_menu_run` (Baumenü bei 8 Suchen immer 1180 × 776), `_console_run` (Konsole aus: Befehl abgelehnt; Gast kann sie nicht einschalten; Host schaltet ein, Gast sieht es; geld 1234 kommt an; Händlerkarte gratis; befreien setzt ins Lager; speichern; nach geld 777 lädt „zurück“ den gespeicherten Stand bei Host und Gast; unbekannter Befehl; Host schaltet aus). Behoben: zufälliger Fehler im Basar-Test durch goldene Ziegel (siehe DEVELOPMENT_STATUS) |
| Screenshot | ✅ `docs/screenshots/v099_baumenue_suche.png` (Suche „st“, Scrollleiste, gleiche Größe wie ohne Treffer), `docs/screenshots/v099_konsole.png` (Konsole mit geld, karte, befreien; links das Ereignisfeld mit den Einträgen), `docs/screenshots/v099_einstellungen.png` (Reiter Spiel mit Schalter und Befehlsliste) |
| EXE | ✅ gebaut 03.12.2026 01:36 (112.481.224 Byte), startet headless mit Exitcode 0 |
| Nicht automatisch getestet | Sounds angehört (nur Messwerte), Taste ^ auf echter Tastatur, Konsole mit echter Maus/Tastatur |

## Testbericht – 03.12.2026 (Version 0.9.8)

| Test | Ergebnis |
|---|---|
| Logik-Tests | ✅ 420/420. Neu: `_upgrade098_tests` (Glasurofen 8 Stufen, 20 rein/60 raus, 3 s → 2 s, Ladung 30, Shabti beschleunigt; Druckerpresse 5 Stufen, 12 Fächer, Takt ×1,5, Prägung 85–100 % bzw. ab 90 %; Siebschale 4,0 → 4,6 Splitter/kg, 6 → 12 kg, 60 → 120, Waschtempo ×1,25; Wiegesieb Preise, 3,4 Splitter/kg, Shabti schaukelt ohne Welle; „n bezahlbar“; Laden alter Maschinen auf LEVEL 1; goldener Ziegel trocknet, kommt golden heraus, Form danach normal, selten) |
| 2-Instanzen-Netzwerktest | ✅ 152/152 Client, Prüfsummen identisch (713021226), `fails=0`. Neu: `_upgrade098_run` (Schalen-Upgrade an der Siebschale über das Netz, −150 aus der Teamkasse; `TEST_GOLDEN`: Client sieht den goldenen Ziegel in der Form und nimmt ihn als goldenen Ziegel heraus) |
| Screenshot | ✅ `docs/screenshots/v098_upgrade_sieb.png` (Upgrade-Menü der Siebschale mit 5 Spalten), `docs/screenshots/v098_goldform.png` (Formenregal: links goldener, leuchtender Ziegel, rechts normaler) |
| EXE | ✅ gebaut 03.12.2026 00:41 (112.464.448 Byte), startet headless mit Exitcode 0 |
| Nicht automatisch getestet | Upgrade-Menü mit echter Maus, Shabti-Arbeit am Glasurofen und Wiegesieb im laufenden Spiel |

## Testbericht – 03.12.2026 (Version 0.9.7)

| Test | Ergebnis |
|---|---|
| Logik-Tests | ✅ 397/397. Neu: `_herd_tests` (Horn ab 500, Teeküche 150/Reiter, Rezept unabhängig von der Reihenfolge, Farbe 0 %/Füllung 96 % → 39 %, Händlerware abgelehnt, Rezept entdeckt, Hitze 18 %, ohne Pusten kaum Fortschritt, mit Pusten 8,2 s, erst Tablett nehmen, 4 Gläser, Bauch voll nach 2, alle Wirkungen und Nebenwirkung, Rezeptbuch gespeichert), `_litter_tests` (Preis/Freischaltung/eigener Name, ohne Träger gesperrt, Träger laufen hin, langsamster bestimmt Tempo, Träger gehen mit, Peitsche ×1,5, Protest stoppt, drei Träger reichen nicht) |
| 2-Instanzen-Netzwerktest | ✅ 149/149 Client, Prüfsummen identisch (447064621), `fails=0`. Neu: `_herd_run` (bauen, brauen, pusten, Tablett nehmen/abstellen, trinken bis Bauch voll, Wirkung beim Gast), `_litter_run` (ohne Träger abgelehnt, `TEST_LITTER`, einsteigen, Sänfte folgt, Peitsche 2,91 → 4,37 m/s, aussteigen) |
| Screenshot | ✅ `docs/screenshots/v097_teekueche.png`, `docs/screenshots/v097_saenfte.png` |
| EXE | ✅ gebaut 03.12.2026 00:03 (112.507.280 Byte), startet headless mit Exitcode 0 |
| Nicht automatisch getestet | Gieß-Minispiel mit echter Maus, Fahren in der Sänfte mit Tastatur, Sitzpose in Third-Person |

## Testbericht – 02.12.2026 (Version 0.9.6)

| Test | Ergebnis |
|---|---|
| Logik-Tests | ✅ 351/351. Neu: `_blocker_tests` (ohne Blocker keine Warnung, Lagerhaus auf Schicht 1 mit richtiger Platzzahl genannt, Text mit Gebäude/Anzahl/Schicht/Taste, zweiter Blocker → Gesamtzahl in Klammern, nur noch blockierte Plätze → „steht auf den letzten …“, aufgehoben → Warnung weg) |
| 2-Instanzen-Netzwerktest | ✅ 135/135 Client, Prüfsummen identisch (1843737818), `fails=0`. Keine neuen Prüfungen: Der Blockade-Hinweis ist reine Anzeige und geht nicht übers Netz |
| Screenshot | ✅ `docs/screenshots/v096_blockade.png` (Lagerhaus rot, rote Säulen, Warnzeile) |

## Testbericht – 02.12.2026 (Version 0.9.5)

| Test | Ergebnis |
|---|---|
| Logik-Tests | ✅ 345/345. Neu: Tastenbelegung (Aufheben auf T, E bleibt Benutzen, keine Standardtaste doppelt), `_brick_size_tests` (loser Ziegel ≈ halbes Feld, Handziegel kleiner, Stapel bis 7+), `_lift_tests` (Preis 200/frei ab 800, eigener Name, Lage vor Schicht 0 und Richtung, Ablehnungen, Zielstufe 3 bei drei Schichten, Fahrzeit, zweiter Aufzug abgelehnt, Lücke → nur Stufe 1), `_move_tests` (tragbare/nicht tragbare Typen, Aufheben/Absetzen, Felder frei/belegt, Inhalt bleibt, Speichern/Laden beim Tragen, Shabti wartet am getragenen Posten) |
| 2-Instanzen-Netzwerktest | ✅ 135/135 Client, Prüfsummen identisch (2146733237), `fails=0`. Neu (`_carry_lift_run`, nach `_deck_run`): Ventilator aufheben, Basar abgelehnt, gedreht absetzen; Schrägaufzug für 200 mit Richtung zur Pyramide, Zielstufe 6 am Rand; Fahrt mit getragenem Ventilator, oben angekommen (0,0 m Abweichung); auf der Pyramide absetzen abgelehnt; einpacken mit Erstattung; Aufzug abreißen |
| Rendering | ✅ `docs/screenshots/v095_ziegel.png` (Handziegel und lose Ziegel neben der Form), `docs/screenshots/v095_aufzug.png` (Schrägaufzug, Schienen auf den Stufenkanten, getragener Ventilator klein in der Hand), `docs/screenshots/v095_markt.png` (neue Shabti-Figuren, Tooltip „E – Shabti anwerben“) |
| EXE | ✅ gebaut 02.12.2026 16:25 (112.417.848 Byte), startet headless mit Exitcode 0 |
| Nicht automatisch getestet | E halten, Vorschau, Drehen und Aufzugfahrt von Hand mit Maus/Tastatur; Klettern beim Tragen; Miniatur auf der Figur anderer Spieler (nur im Code, kein Screenshot) |

## Testbericht – 02.12.2026 (Version 0.9.4)

| Test | Ergebnis |
|---|---|
| Logik-Tests | ✅ 316/316. Neu (`_deck_tests`): Preise 40/43 und 70/140/151, halbe Erstattung = Video-Werte +1.034/+1.117/+38; andere Pläne behalten den festen Aufschlag; Gerüst hängt außen an der Stufenkante und zeigt nach außen; 2×2 Felder über der Kante; Deckfelder sind Boden, nicht belegt; Band und Welle darauf erlaubt; kein zweites Gerüst am selben Ort; Zielen auf die Stufenwand; breites Gerüst 4×2 mittig; nicht auf dem Erdboden, nicht ohne Überhang, nicht über die Ecke, nicht auf freiem Sand; tragende Kantenziegel nicht meißelbar; Abriss gesperrt mit Band, Kiste, losen Ziegeln; nach dem Laden wieder Boden; nach dem Abriss alles frei |
| 2-Instanzen-Netzwerktest | ✅ 124/124 Client, Prüfsummen identisch, `fails=0`. Neu (`_deck_run`, nach der Krönung): Baugerüst für 40, Lage an der Kante, 4 Deckfelder; Figur steht auf dem Deck; Standventilator auf dem Deck; Abriss abgelehnt mit Gebäude und mit Spieler darauf; zweites Gerüst 43; breites Gerüst (8 Felder); Aufräumen |
| Rendering | ✅ `docs/screenshots/v094_geruest.png` (breites Gerüst mit Lager auf Stufe 3, kleines mit Schilfband auf Stufe 2, Pfosten bis zur nächsten Fläche) |
| EXE | ✅ gebaut 02.12.2026 15:34 (112.390.536 Byte), startet headless mit Exitcode 0 |
| Testumgebung | Behoben: Der Testgast (`--name Gast`) schrieb seinen Namen in die echte `settings.cfg`; beim nächsten Lauf hieß der Host „Gast“ und drei Prüfungen schlugen fehl. Jetzt speichern Läufe mit `--name`, `--autotest` oder `--shot` keine Einstellungen mehr, und die Prüfungen nutzen `world.my_name()` |
| Nicht automatisch getestet | Gerüst von Hand mit Maus und Tastatur setzen (Vorschau, R an der Ecke); vom Deck fallen; Shabti auf dem Deck |

## Testbericht – 02.12.2026 (Version 0.9.3)

| Test | Ergebnis |
|---|---|
| Logik-Tests | ✅ 291/291. Neu: alle Sounds auf Zielpegel, nichts übersteuert; Schritte leiser als Aufprall; WAVs in `build/sounds`; Effekte auf 0 / Ton aus schalten wirklich stumm; Rampe: Richtung ↔ Drehwinkel, 3 Felder in einer Reihe, nur frei und gestützt, Zickzack auf der ersten Schicht, blockiert 3 Pyramidenzellen, keine zweite Rampe am selben Ort, Bauplan 25 im Reiter „Pyramide“ |
| 2-Instanzen-Netzwerktest | ✅ 114/114 Client, Prüfsummen identisch. Neu: Gast baut Rampe (rastet auf Raster und Richtung ein, 3 Felder), Figur steht auf der Mitte (1,27 m) und oben (2,32 m), Kiste auf der Rampe abgelehnt |
| Rendering | ✅ `docs/screenshots/v093_rampe.png` (drei Rampen im Zickzack an der Südkante, Karren daneben) |
| Nicht automatisch getestet | Sounds anhören; mit Karren per Tastatur die Rampe hinaufschieben; Audio-Regler im Menü von Hand |

## Testbericht – 02.12.2026 (Version 0.9.2)

| Test | Ergebnis |
|---|---|
| Logik-Tests | ✅ 275/275 (nach den Textänderungen außerhalb von `Cfg.gd` erneut gelaufen). Shabti-Status-Test prüft jetzt „Ohne Aufgabe“. Neu: Basar-Texte haben genau einen Platzhalter; jeder Bauplan hat Kurztext und Beschreibung; Namensvorschläge vollständig; Originaltitel kommt in `EndingView.gd`/`Cfg.gd` nicht vor |
| 2-Instanzen-Netzwerktest | ✅ 109/109 Client, Prüfsummen identisch (keine neuen Netzwerkabläufe, nur Texte) |
| Rendering | ✅ `docs/screenshots/v092_prestige.png` (Schlusskarte mit „PYRAMIDCOOP · gemeinsam gebaut“, Name „Lehmgebirge“) |
| EXE | ✅ `tools\build.ps1` ohne Fehler (Exportvorlagen 4.7.2 nachinstalliert), `PyramidCoop.exe` nach allen Textänderungen neu gebaut (01:06), startet headless mit Exitcode 0. 2. Netzwerktest danach: 109/109, Prüfsummen identisch |
| Nicht automatisch getestet | Neue Texte im Bauplan-Menü, beim Händler und im Basar von Hand durchlesen (Länge/Umbruch) |

## Testbericht – 02.12.2026 (Version 0.9.1)

| Test | Ergebnis |
|---|---|
| Logik-Tests | ✅ 271/271. Neu: Aussehen wird gespeichert (neue Spieler: Lehm-Handschuhe, barfuß); Polonaise-Tänzer arbeiten nicht; Garderobe im richtigen Reiter |
| 2-Instanzen-Netzwerktest | ✅ 109/109 Client, Prüfsummen identisch. Neu: Trommel aufheben, trommeln → Shabti lässt alles fallen und tanzt, folgt dem Trommler, nochmal → bleibt stehen, Trommel abstellen; Garderobe-Farben beim Gast |
| Rendering | ✅ `docs/screenshots/v091_garderobe.png` (Garderoben-Menü, Trommel, Schrank mit Bronzespiegel) |
| Nicht automatisch getestet | Polonaise mit vielen Shabti anschauen; Handschuh- und Schuhfarben an der Figur in Third-Person |

## Testbericht – 02.12.2026 (Version 0.9.0)

| Test | Ergebnis |
|---|---|
| Logik-Tests | ✅ 267/267. Neu: Tonkatapult wartet bis zum Wurf und füllt dann alle leeren Formen in 10 m auf einmal, Band liefert Ton (keine Ziegel); Tribok-Salve aus 5 Ziegeln mit Münzen, nur in 30 m; Taubenschlag: ein Ziegel pro Taube; Meißel nur bei freien Ziegeln, Ziegel weg; Tribok in zwei Reitern |
| 2-Instanzen-Netzwerktest | ✅ 102/102 Client, Prüfsummen identisch. Neu: Tribok gebaut und von Hand befüllt, Salve kommt beim Gast an; Meißel gekauft und Ziegel herausgeschlagen. Dabei gefunden und behoben: Der Wurftakt nutzte das Bauzeit-Feld `t` (Tribok warf sofort, Abriss-Erstattung wäre falsch gewesen) |
| Rendering | ✅ `docs/screenshots/v090_wurf.png` (Tribok, Tonkatapult, Taubenschlag) |
| Nicht automatisch getestet | Flugbahn der Ziegel und Tauben anschauen; Meißel-Ziel von Hand treffen |

## Testbericht – 02.12.2026 (Version 0.8.9)

| Test | Ergebnis |
|---|---|
| Logik-Tests | ✅ 259/259. Neu: 3 Hiebe treiben an, der 4. löst Protest aus, Protestierende arbeiten nicht, Protest endet nach 20 s, alte Hiebe verjähren; Horn: Formen +25 %, Laufen +15 %; Bastet nur schnurrend und nur in 6 m; drei Baupläne im Reiter „Spaß und Chaos“ |
| 2-Instanzen-Netzwerktest | ✅ 97/97 Client, Prüfsummen identisch. Neu: Horn und Bastet gebaut, Horn geblasen (Wirkung beim Gast), zweiter Stoß in der Pause abgelehnt, Bastet gestreichelt (Schnurren beim Gast) |
| Rendering | ✅ `docs/screenshots/v089_spass.png` (Horn, Bastet, Palmenschleuder im Lager) |
| Nicht automatisch getestet | Flug mit der Palmenschleuder von Hand (Landepunkt je Seite), Hornklang und Schnurren anhören |

## Testbericht – 01.12.2026 (Version 0.8.8)

| Test | Ergebnis |
|---|---|
| Logik-Tests | ✅ 246/246. Neu: Lagerabbau zählt Gebäude, Bänder, Wellen, lose Ziegel und Shabti, Monumente bleiben; erst nach der Krönung aktiv; Stand wird gespeichert |
| 2-Instanzen-Netzwerktest | ✅ 93/93 Client, Prüfsummen identisch. Neu: Mutterschiff beim Gast, Basar per Strahl hochgebeamt, letztes Ding vom Gast gebeamt → „Lager abgebaut“ beim Gast |
| Rendering | ✅ `docs/screenshots/v088_packup.png` (Mutterschiff über dem Lager, Kasten „LAGER ABBAUEN“) |
| Nicht automatisch getestet | Abflug-Kamerafahrt auf echter Grafikkarte; Strahl von Hand übers Lager ziehen |

## Testbericht – 01.12.2026 (Version 0.8.7)

| Test | Ergebnis |
|---|---|
| Logik-Tests | ✅ 242/242. Neu:<br>• Schicht-Bonus 678 · 314 · 72 wie im Video, Banner-Meldung, fleißigster Bauer<br>• Spitze nie normal setzbar, „wartet aufs Krönen“ erst, wenn alles andere steht<br>• Goldene Spitze, Gold in den Mauern, alle Außenringe verkleidet<br>• Auszeichnungen an die Besten<br>• Handarbeit und Flotte Dynastie nur unter den Bedingungen<br>• Rechenweg 2.386.956 × 1,15 × 1,25 = 3.431.249<br>• Krönung, Prestige und Spielerstatistik gespeichert<br>• alter Spielstand mit frei gesetzter Spitze wird repariert |
| 2-Instanzen-Netzwerktest | ✅ 89/89 Client, Prüfsummen identisch. Neu: 24 Schicht-Banner beim Gast, Linksklick auf die Spitze abgelehnt, „ZUM GIPFEL 2 / 2“, Krönung „Testberg“ mit goldener Spitze und Prestige beim Gast |
| Rendering | ✅ `docs/screenshots/v087_banner.png`, `v087_crown.png` (Dialog und Gipfel-Anzeige), `v087_tally.png` (Tafel beim Hochzählen), `v087_final.png` (Rang-Karte) |
| Nicht automatisch getestet | Kamerafahrt flüssig auf echter Grafikkarte; F10 „Karte speichern“; Krönen von Hand mit zwei Spielern |

## Testbericht – 01.12.2026 (Version 0.8.6)

| Test | Ergebnis |
|---|---|
| Logik-Tests | ✅ 225/225. Neu:<br>• Nil-Kai in neuen Welten, Händler erst ab 2.000 Ziegeln, Ankunft mit 3 Karten, Preis ±20 %<br>• Kai nimmt nur passende Waren, Karte erst komplett erfüllt<br>• Sonnenobelisk +60 % Trocknung, Ras Almanach +1, Handschuhe 4 Ziegel pro Klick<br>• Abfahrt nach 4 Minuten, Speichern von Händler, Handschuhen und Bauplänen<br>• jedes Marktangebot genau ein Spezialgebiet, alle 8 kommen vor<br>• Wirkung jedes Spezialgebiets (Meistermaurer: 42 statt 27 Ziegel in 60 s)<br>• alte Angebote werden beim Laden neu gewürfelt<br>• Wasserkrug −20 %, alle 2 Minuten<br>• „Erste Schritte“: lokale Sicherung wird mit dem Spielstand zusammengeführt |
| Speichern & Laden | ✅ Welt mit 3/6 „Erste Schritte“ gespeichert, neu geladen: Panel zeigt 3/6 |
| 2-Instanzen-Netzwerktest | ✅ 84/84 Client, Prüfsummen identisch. Neu: Händler auf dem Client, Ras Almanach angenommen, Sonnenobelisk-Karte mit 2 goldenen Ziegeln von Hand beliefert, Shabti-Markt neu gewürfelt (−100 Münzen, neue Angebote mit Spezialgebiet) |
| Rendering | ✅ `docs/screenshots/v086_kai.png` (Kai mit angelegtem Boot), `v086_haendler.png` (Händlermenü), `v086_markt.png` (Spezialgebiete und Neu würfeln) |
| Nicht automatisch getestet | Waren per Förderband zum Kai im echten Spiel; Trink-Pause von Hand |

## Testbericht – 01.12.2026 (Version 0.8.5)

| Test | Ergebnis |
|---|---|
| Logik-Tests | ✅ 197/197. Neu:<br>• Spieler setzen ohne Stütze, Shabti nur mit Stütze<br>• Shabti-Markt-Platz<br>• Lehmhaufen → Band → Tontrichter (5 Klumpen = 5 kg)<br>• Ziegel nicht in den Haufen, Ton nicht in den Tiegel<br>• voller Trichter nimmt nichts<br>• Klumpen auf dem Band erkennbar<br>• Tonschöpfer legt Klumpen aufs Band |
| 2-Instanzen-Netzwerktest | ✅ 80/80 Client + 3/3 Host, Prüfsummen identisch. Neu: Ziegel auf Schicht 2 ohne fertige Schicht darunter |
| Rendering | ✅ `docs/screenshots/v085_ton_band.png` (Lehmhaufen, Tonklumpen auf dem Band, Tontrichter, Tonschöpfer am Ufer), `v084_lager.png` (Shabti-Markt – Basar – Hütte) |
| Nicht automatisch getestet | Tonschöpfer mit echter Welle im Spiel; Lehmschale am Lehmhaufen von Hand |

## Testbericht – 01.12.2026 (Version 0.8.4)

| Test | Ergebnis |
|---|---|
| Logik-Tests | ✅ 188/188. Neu: Neue Welt hat die Hütte; alter Spielstand bekommt sie; wer schon eine hat, bekommt keine zweite; Hütte vom alten Platz rückt neben den Basar |
| 2-Instanzen-Netzwerktest | ✅ 80/80 Client + 3/3 Host, Prüfsummen identisch. Die Hütte steht so, dass sie die Testbauten (Obelisk) nicht blockiert |
| Rendering | ✅ `docs/screenshots/v084_huette_lager.png` (Hütte rechts neben dem Ziegelbasar), `v084_schilder.png` (Wegweiser am Fitnessstudio) |

## Testbericht – 01.12.2026 (Version 0.8.3)

| Test | Ergebnis |
|---|---|
| Logik-Tests | ✅ 184/184. Neu sind 6 Tasten-Tests: Standard wie bisher, Umlegen sofort aktiv, Hinweistexte mit eigener Taste, verknüpfte Tasten, Standard wird nicht extra gespeichert, alles zurücksetzen |
| 2-Instanzen-Netzwerktest | ✅ 80/80 Client + 3/3 Host, Prüfsummen identisch |
| Rendering | ✅ Sichtgeprüft (`docs/screenshots/v083_*.png`): Erste Schritte, Steuerung, Hilfe, Third-Person von hinten und von vorne |
| A-007 (OpenCode) | ✅ `docs/MONUMENTE.md` mit allen Zahlen gegen `Cfg.gd` verglichen |

## Testbericht – 01.12.2026 (Version 0.8.2)

| Test | Ergebnis |
|---|---|
| Logik-Tests | ✅ 178/178. Neu sind 15 Monument-Tests und 5 Peitschen-Tests (trifft nur vor dir, 1,5× Arbeitszeit, Streik schützt, Zurufe vorhanden). Monument-Tests:<br>• Preise und Freischaltung<br>• Qualität ×1,0 / poliert +34 % / glasiert +60 % / golden +279 %<br>• Koloss golden +33<br>• Koloss +3 Stapel<br>• Sphinx +15 % (20 goldene Ziegel: 690 statt 600 Münzen)<br>• Tempel ×1,25 für Tiegel und Glasurofen<br>• Segen-Text wie im Original<br>• Speichern/Laden und Migration alter Saves |
| 2-Instanzen-Netzwerktest | ✅ 80/80 Client + 3/3 Host, Prüfsummen identisch. Neu:<br>• Segensstärke auf dem Client<br>• Peitsche treibt Shabti an (auf dem Client sichtbar)<br>• Shabti antwortet mit Sprechblase<br>• Zuruf als Sprechblase |
| Rendering | ✅ Sichtgeprüft (`docs/screenshots/v082_*.png`):<br>• alle fünf Monumente fertig und halb gefüllt, SEGEN-Liste<br>• Schattenhütte mit zwei sitzenden Figuren<br>• Third-Person-Ansicht<br>• Peitsche in der Hand<br>• neue Übersicht |
| Nicht automatisch getestet | Sitzen in der Hütte und Third-Person-Kamera im echten Spiel (Maus/Tastatur). Bitte kurz selbst ausprobieren. |

## Testbericht – 01.12.2026 (Version 0.8.1)

| Test | Ergebnis |
|---|---|
| Logik-Tests | ✅ 158/158 |
| 2-Instanzen-Netzwerktest | ✅ 76/76 Client + 3/3 Host, Prüfsummen identisch. Neu: auf die Hantelbank legen (Station auf dem Client gesetzt) und wieder aufstehen |
| Rendering | ✅ Spielerfiguren, Hantelbank-Ansicht von unten, Formenregal/Kiste/Schilder, Rauch und Glitzern sichtgeprüft (`docs/screenshots/v081_*.png`) |

## Testbericht – 01.12.2026 (Version 0.8.0)

| Test | Ergebnis |
|---|---|
| Logik-Tests | ✅ 158/158. Neu sind 29 Gold-Tests:<br>• Preise wie im Video<br>• Siebschale 6 kg<br>• Verfehlen kostet Ton<br>• GOOD bringt Gold, „% washed“<br>• Stärke wäscht mehr<br>• volle Schale<br>• Nugget und Goldfieber<br>• Goldfieber ×2<br>• Shabti siebt allein<br>• Wiegesieb ×0,5/×2 und 48 Belastung<br>• 50 g/s<br>• Tiegel-Preise<br>• Schale 60/Topf 40<br>• keine Goldziegel im Tiegel<br>• kalt = kein Schmelzen<br>• Pusten heizt<br>• 4 %/s Verlust<br>• Schmelzen<br>• Weißglut spart 25 %<br>• Vergolden für 20 Gold<br>• ×30<br>• Shabti halten 75 %<br>• Tempo ×1,6<br>• Speichern/Laden<br>• LEVEL x/8 und x/11 |
| 2-Instanzen-Netzwerktest | ✅ 74/74 Client + 3/3 Host, Prüfsummen identisch. Neu: Siebschale und Tiegel bauen, Ton eingießen, 14 Schwenks, Schale nehmen, Gold in den Tiegel, Ziegel einlegen, Feuer heizen.<br>Nach dem massenhaften Setzen von Ziegeln wartet der Test jetzt 1,5 s. Vorher kam der Positions-Sync manchmal zu spät, und der Bau einer Handkurbel scheiterte zufällig. |
| Sounds (A-002) | ✅ Spitzen gemessen: crank 0,40 · gear 0,40 · belt 0,28 · water 0,49 · kiln 0,49; letzter Abtastwert 0 (kein Knacken) |
| Rendering | ✅ Gold-Anlage, Tiegel-Tooltip, Minispiel „WIRBEL“, Tiegel-Upgrade-Menü sichtgeprüft (`docs/screenshots/v08_*.png`) |

## Testbericht – 01.12.2026 (Version 0.7.0)

| Test | Ergebnis |
|---|---|
| Logik-Tests | ✅ 129/129. Neu sind 22 Veredeln-Tests:<br>• Polierrad ohne Mannschaft steht still.<br>• Mannschaft ×1 + 0,6.<br>• Dritter Shabti ohne Platz.<br>• Mannschaft-Upgrade +0,4.<br>• Video-Preise.<br>• Ein- und Ausgangsband ohne Ziegelverlust.<br>• Glasurofen poliert → glasiert.<br>• Druckerpresse 20 s bei 8 U/min.<br>• Schreiberbank halb so schnell.<br>• Speichern/Laden. |
| 2-Instanzen-Netzwerktest | ✅ 66/66 Client + 3/3 Host, Prüfsummen identisch, zweimal hintereinander.<br>Neu:<br>• Polierrad bauen.<br>• 4 Ziegel mit Linksklick einlegen.<br>• Mannschaft-Upgrade aus der Teamkasse.<br>• Shabti an die Speichen setzen.<br>• Polierte Ziegel entnehmen.<br>Testhelfer `goto` wartet jetzt 0,5 s auf den Positions-Sync. Unter Last war ein Lauf vorher einmal mit „zu weit weg“ gescheitert. |
| Rendering | ✅ Polierrad mit Shabti, Glasurofen, Druckerpresse, Schreiberbank, Tooltip und Upgrade-Menü sichtgeprüft (`docs/screenshots/v07_*.png`) |

## Testbericht – 01.12.2026 (Version 0.6.0)

| Test | Ergebnis |
|---|---|
| Logik-Tests | ✅ 107/107. Neu sind 22 Antriebstests: Stillstand, 8 U/min mit 48/64 Belastung, Schlammrad füllt Formen, ×2-Überlastung, ÷2, Kurbel loslassen, Shabti kurbelt, Wasserrad 256 und Getriebe-Ecke, Pfleger +40 %, Blasebalg, Brennofen ×4, „je weniger“, Wellenaufsatz, Zahnradhand, Tretrad-Spanne, Speichern/Laden |
| 2-Instanzen-Netzwerktest | ✅ 61/61 Client + 3/3 Host, Prüfsummen identisch. Neu: Kurbel, Wellen, Schlammrad bauen; Client sieht Drehzahl und Belastung; Überlastung durch Zahnräder; Übersetzung ändern |
| Rendering | ✅ neues Gelände, Nil, Palmen, Ziegelfugen, Hände sichtgeprüft (`docs/screenshots/v06_*.png`) |
| Windows-EXE starten | ⬜ offen (EXE gebaut, Start auf dem PC durch Nick) |

## Testbericht – 01.12.2026 (Version 0.5.0)

| Test | Umgebung | Ergebnis |
|---|---|---|
| Logik-Tests | Linux headless, Godot 4.7.2 | ✅ 85/85. Neu sind 23 Band-/Lager-Tests: Linie ziehen, Stau am Bandende, Band → Kiste, Kiste → Band, Splitter, Sortierer, Merger, nur Einspeisung von hinten, Rampe hinauf, kein Band in der Luft, Lager auf der Pyramide blockiert Zellen, Warnzeile, Geschmierte Rollen, Band → Lager, Speichern/Laden, Netzwerkpaket, Formen werfen in Kiste daneben, Shabti baut aus dem Lager, Schlammen + Schleppen |
| 2-Instanzen-Netzwerktest | Linux headless | ✅ 54/54 Client + 3/3 Host, Prüfsummen identisch. Neu: Band verlegen, Kiste am Bandende einrasten, Ziegel auflegen, Ziegel fahren auf dem Client sichtbar in die Kiste, Sortierer einstellen, Band entfernen mit Erstattung, Lagerhaus bauen, Arbeitsposten-Jobs schalten |
| Derselbe Test mit exportiertem Spielpaket | Linux headless | ✅ 54/54 + Prüfsummen identisch |
| 8 gleichzeitige Spieler | Linux headless | ✅ |
| Rendering | Software-Vulkan | ✅ Bandanlage (Kiste → Splitter → Lager / Sortierer / Rampe auf die Stufe, Rollsteig), Bauplan-Reiter Förderbänder und Transportieren, Ziegelbasar mit 5 Team-Verbesserungen (`docs/screenshots/v05_*.png`) |
| Windows-EXE starten | kein Windows | ⬜ offen |

## Testbericht – 01.12.2026 (Version 0.4.0)

| Test | Umgebung | Ergebnis |
|---|---|---|
| Logik-Tests | Linux headless, Godot 4.7.2 | ✅ 62/62 (neu, 18 Shabti-Tests: Markt/Preise, Kauf, „Noch kein Job“, Sammeln-Kreislauf, Bauen aus Kiste, Lohn & Streik, Brotbauch, Shabti-Zauber, Vorsänger, Profil, Polieren mit Nachschub, Training, Speichern/Laden, Migration v2→v3) |
| 2-Instanzen-Netzwerktest | Linux headless, localhost | ✅ 45/45 Client + 3/3 Host, Prüfsummen identisch (neu: Markt geschlossen <400, Kauf, Arbeitsposten bauen/umschalten, Shabti aufheben/zuweisen, Shabti baut selbstständig, Position/Status synchron, absetzen) |
| Derselbe Test mit exportiertem Spielpaket (`--main-pack`) | Linux headless | ✅ 45/45 + Prüfsummen identisch |
| 8 gleichzeitige Spieler | Linux headless | ✅ alle sehen 8 Spieler |
| Rendering | Software-Vulkan | ✅ Shabti-Markt, Shabti-Profil, Shabti-Figuren mit Namen/„?“, Arbeitsposten, Übersicht sichtgeprüft (`docs/screenshots/v04_*.png`) |
| Windows-EXE starten | kein Windows | ⬜ offen |
| Online über zwei reale Netzwerke | – | ⬜ offen |

Behobener Fehler aus dem Test: Die Lohnuhr lief auch ohne Shabti weiter, dadurch wurde direkt nach dem ersten Kauf Lohn abgezogen. Jetzt fällt der erste Lohn eine Minute nach dem Kauf an.

## Testbericht – 01.12.2026 (Version 0.3.0)

| Test | Umgebung | Ergebnis |
|---|---|---|
| Logik-Tests (u. a. Ziegelwerte wie Original, Formenregal, Pusten, Ventilator, Sonnentrocknung, Segen, Tontrichter, Upgrades, XP, Migration v0.1) | Linux headless, Godot 4.7.2 | ✅ 44/44 (neu: Polierstein, polierter Ziegel ×2, Karren-Schieber, Laden ohne Schieber) |
| 2-Instanzen-Netzwerktest (Schöpfen, Gießen, Pusten, Einsammeln, Setzen, Stützregel, Werfen/Aufheben, Konflikt, Kiste, Kombo-Training, Basar mit/ohne Geld, Bauen, Einzigartigkeit Obelisk, Monument-Segen auf dem Client) | Linux headless, localhost | ✅ 35/35 Client + 3/3 Host, Prüfsummen identisch (neu: Polieren inkl. Tempo-Begrenzung, Karren laden/schieben/aus dem Karren setzen/loslassen) |
| 8 gleichzeitige Spieler (Host + 7) | Linux headless | ✅ alle sehen 8 Spieler, keine Fehlermeldungen |
| Rendering Forward+ (Vulkan) | Software-GPU | ✅ HUD, Tutorial, Bauplan-Menü, Ziegelbasar, Kombo-Training, Lager, Fitnessstudio sichtgeprüft |
| Windows-EXE starten | nicht möglich (kein Windows) | ⬜ offen |
| Online über zwei reale Netzwerke | nicht möglich | ⬜ offen |

### Manuelle Checkliste für Windows

1. EXE startet, Hauptmenü erscheint → Neue Welt.
2. Tutorial unten links abarbeiten: 2 → LMB am Lehmhaufen halten → LMB auf das Formenregal → 1 → RMB auf die Form halten (pusten) → LMB Ziegel nehmen → an der Pyramide setzen → E an Hantelbank/Laufband, LMB im Gold.
3. Gegen eine Ziegelstufe laufen: Figur klettert hoch.
4. In der Sonne steigt die Hitze; unter dem Sonnensegel sinkt sie („IM SCHATTEN“).
5. E am Ziegelbasar → Papyrus-Handfächer kaufen (15) → RMB fächelt.
6. B → RMB → Formenregal ×4 bauen (65) → Q halten zum Abreißen.
7. Esc → Speichern → Hauptmenü → Welt laden → Zustand identisch.
8. Zweite Instanz: Spiel beitreten → `127.0.0.1`.
9. Ab 300 Ziegeln: Polierstein bauen, Ziegel auflegen, E halten und Maus bewegen.
10. Königlicher Karren: E schieben, LMB einladen, an der Pyramide LMB setzt aus dem Karren.
11. Tab halten: Übersicht.
12. Ab 400 Ziegeln: E am Shabti-Markt → Ton-Shabti kaufen → LMB aufheben → Arbeitsposten bauen (B) → LMB auf den Posten → E schaltet Schleppen/Schlammen/Bauen → Shabti arbeitet; F zeigt das Profil.
13. Bänder: B → RMB → Förderbänder → Schilfband → LMB gedrückt eine Linie ziehen, am Ende eine Ziegelkiste bauen, Ziegel mit LMB auflegen und zusehen, wie sie in die Kiste fahren. R dreht, Strg kehrt um, Q (Hammer) entfernt.
