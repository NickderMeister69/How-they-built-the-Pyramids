# Übergabe (Stand 08.12.2026 – 0.9.122; neuester Abschnitt „Stand“ steht oben)

## Stand (08.12.2026 – 0.9.122)
- 0.9.122: Tretrad-Läufer sichtbar (`_build_treadwheel`), Händler-Münzvarianten `segen_ra_m` (Mittagsglut 1.050) und `goldhandschuhe_m` (4.600) mit `"base"`/`Cfg.trader_base`, Zwiebeln und Rettich (Karte 1.200 [A], Rezept Zwiebelwasser, Klettern +15 % [A]), `HERD_RECIPE_SLOTS` 7 statt 6 (bewusste Abweichung vom Video). Ring/Fries und Pharaos Eile waren schon gebaut. NET_PROTOCOL 132. Logik 1140/1140, uncommittet, Netzwerk/EXE bei 0.9.125. BIS_1.0 Punkte 1–5 erledigt.
- **Nächste Schritte:** (1) Ziegenmilch-Preis erledigt (kein Widerspruch: 3.600 bei 22.018 × Skalierung ≈ 2.060 bei 11.600 vs beobachtet 1.850, innerhalb ±20 %, Preis bleibt). (2) Voller Test (test, nettest, nettest8, build, exetest), dann Commit/Push und GitHub-Release v1.6 (Spielstand 0.9.122).

## Stand (07.12.2026 – 0.9.121)
- 0.9.121: Teamfaktor T nach Spielerzahl (`Cfg.TEAM_FACTOR_BY_PLAYERS`, `Cfg.team_factor`; 1 → 0,8, 2 → 1,0644, 3 → 1,1727 [A], 4 → 1,281 [B vSE], 5–8 → 1,369 [V vHK als 5 gewertet, 6–8 [A]]), genutzt in `WorldState.layer_bonus`/`milestone_bonus`; Screenshot-Schalter `--tworker N`. NET_PROTOCOL 131. Logik 1122/1122, uncommittet (letzter Commit 0.9.120 `f43e6f0`), Netzwerk/EXE gebündelt bei 0.9.125.
- **Nächste Schritte:** (1) vSE erledigt: 4 Spieler, T = 1,281 eingearbeitet (`build/video_frames/lang/BERICHT_SPIELERZAHL.md`, nicht im Git); offen nur, ob gleichzeitig Online oder alle je Beigetretenen zählen und ob vHK 4 oder 5 hatte. (2) Ziegenmilch-Preis (vSE/vTI/anderer Stream mit Händler). (3) Tretrad-Läufer im Rad sichtbar machen (Latten verdecken sie im Screenshot). (4) Nächster voller Test + Commit bei 0.9.125.

## Stand (07.12.2026 – 0.9.120)
- 0.9.116–0.9.119 sind committet (`4f43333`), 0.9.120 (Zeitfaktor der Krönungswertung nach Spielerzahl, `Prestige.time_mult`) ist voll getestet (Logik 1109/1109, Netzwerk 229/229, 8 Spieler ok) und wird committet.
- **Nächste Schritte:** (1) Stream s14 (lgNkG_Y2yrs) und s12 Punkte 1–3 auswerten (Teamfaktor T mit Spielerzahl, Meilenstein-Zwischenschritte, Ziegenmilch-Preis) → `build/video_frames/s12|s14/BERICHT.md` (nicht im Git; s12 hat bisher nur die Wertungstafel). (2) Funde einbauen (schwer → Opus). (3) Screenshot Tretrad mit 3 Shabti. (4) Nächster voller Test + Commit bei 0.9.125.
- **Laptop (Nick wechselt zeitweise):** Git-Identität nur repo-lokal (NickderMeister69, GitHub-Noreply), ffmpeg und uv per winget installiert, Agentbus als lokaler MCP-Eintrag mit `E:/`-Pfaden (die eingecheckte `.mcp.json` hat den PC-Pfad und bleibt so). Der Netzwerktest ist zeitempfindlich: nie parallel zu ffmpeg, Windows Update oder anderer Last laufen lassen (sonst wechselnde falsche FAILs und SCRIPT ERRORs in `crew_bonus`).
- Immer auch die SCRIPT-ERROR-Zeilen in `%TEMP%\pyr_gast.log` und `pyr_host.log` zählen (UTF-16), nicht nur `fails=0`.

## Stand (07.12.2026 – 0.9.119, nach /clear)
- Nick wechselt kurz an den Laptop und committet/pusht selbst. Auf diesem PC liefen noch: voller Test (test, nettest, nettest8) für 0.9.119 und Auswertung Streams Nr. 12 (M9KOlY7FN80) / Nr. 14 (lgNkG_Y2yrs) → `build/video_frames/s12|s14/BERICHT.md` (nicht im Git). Ergebnis des vollen Tests war beim Sichern noch offen.
- DEVELOPMENT_STATUS-Kopf auf 0.9.119 korrigiert.
- **Nächste Schritte:** Testergebnis prüfen; Commit 0.9.116–0.9.119 (Nick); Screenshot Tretrad mit 3 Shabti; Funde aus s12/s14 einbauen (Teamfaktor, Meilenstein-Zwischenschritte, Ziegenmilch-Preis, Wertungstafel).

## Stand (07.12.2026 – 0.9.119)
- 0.9.119: Tretrad 2 → 3 Läufer für 1.500 (`MachineSim.UPGRADES.tretrad.crew`, `PowerSim.source_output`, Laufplatz in `ShabtiSim._tick_one`). Bild: `build/video_frames/tretrad/t_3.png`. NET_PROTOCOL 129. Logik 1090/1090, uncommittet.
- **Nächste Schritte:** 0.9.120 = voller Test (test, nettest, nettest8) + Commit/Push 0.9.116–0.9.120; Screenshot Tretrad mit 3 Shabti; Streams Nr. 12–14 aus `build/video_frames/web/BERICHT_0998.md`.

## Stand (07.12.2026 – 0.9.118)
- 0.9.118: Meilenstein-Prämien T × b(N) (damals fester Faktor 0,8, seit 0.9.121 nach Spielerzahl; `Cfg.MILESTONES`, `WorldState.milestone_bonus`, `ms_paid`, Feed-Meldung in `World.gd`). NET_PROTOCOL 128. Logik 1089/1089, uncommittet (letzter Commit 0.9.115 fe20409).
- Achtung: Dateien nie mit `Get-Content -Raw … | Set-Content` ersetzen (PS 5.1 liest UTF-8 ohne BOM als ANSI → Umlaute kaputt); Edit-Werkzeug nehmen.
- **Nächste Schritte:** Tretrad 2–3 Läufer für 1.500 (Opus); Streams Nr. 12–14 aus `build/video_frames/web/BERICHT_0998.md`; voller Test (nettest, nettest8) + Commit bei 0.9.120.

## Stand (07.12.2026 – 0.9.117)
- 0.9.117: Werte aus Streams vHA (LCyq4p38_-w) und vHK (UYNIo11qxqQ): Greifzange IV 20.000, Doppelgriff III 12.000, Händlerkarte Flutsegen (`segen_nil`, Formen trocknen 25 % schneller, 300 + 55 kg Ton). NET_PROTOCOL 127. Logik 1087/1087, uncommittet (letzter Commit 0.9.115 fe20409).
- **Nächste Schritte:** Meilenstein-Prämien mit Faktor 0,8 bauen (Opus; Liste b(N) in DEVELOPMENT_STATUS „Neu in 0.9.117“); Tretrad 2–3 Läufer für 1.500 (Opus); weitere Streams aus `build/video_frames/web/BERICHT_0998.md` Nr. 12–14 (M9KOlY7FN80 Krönung/Wertung, lgNkG_Y2yrs); nächster voller Test + Commit bei 0.9.120.

## Stand (07.12.2026 – 0.9.116)
- 0.9.116: Werte aus Streams vTI/vSE: Kupfergewichte IV 6.000 / ×25, Polierstein Behälter ×4 (400) und Reibzeit 0,2 s (600), kein Mannschafts-Upgrade, Laufband-XP ×1,5. Logik 1085/1085, uncommittet (letzter Commit 0.9.115 fe20409).
- **Nächste Schritte:** Streams Nr. 10 (LCyq4p38_-w) und 11 (UYNIo11qxqQ) auswerten; Meilenstein-Prämien und Schichtbonus klären; nächster voller Test + Commit bei 0.9.120.

## Stand (07.12.2026 – 0.9.115)
- 0.9.115: voller Test (Logik 1085/1085, Netzwerk 229/229, 8 Spieler ok), committet und gepusht (0.9.111–0.9.115). NET_PROTOCOL 125. Kein EXE-Build.
- **Nächste Schritte:** Streams Nr. 7, 9, 10, 11 aus `build/video_frames/web/BERICHT_0998.md` auswerten; Zwiebel-Karte erst mit Rezeptbeleg; Wurfarm-Fangwinkel erst mit Beleg; Sonnenkalender-Preis je Trockenkunde-Stufe klären. Nächster voller Test + Commit bei 0.9.120.

## Stand (07.12.2026 – 0.9.114)
- 0.9.114: Sonnenkalender als Mischkarte 300 + 370 Lehmziegel @8.015 [V vKL]. Zwiebel-Karte bewusst nicht gebaut (kein Rezept). AutoTest nutzt Binsensohlen statt Sonnenkalender. NET_PROTOCOL 124. Logik 1085/1085. Uncommittet (0.9.111–0.9.114).
- **Nächste Schritte:** 0.9.115 = voller Test (test, nettest, nettest8) + Commit + Push. Danach Streams Nr. 7, 9, 10, 11 aus `build/video_frames/web/BERICHT_0998.md`.

## Stand (07.12.2026 – 0.9.113)
- 0.9.113: Palmwedel-Reichweite 3 [A] / 4,5 m [V] und Formengrenze 4 [A] / 8 [V] (`WorldState.fan_hand_targets`), Wurfarm-Text „+1,5 m je Stufe“. NET_PROTOCOL 123. Logik 1083/1083. Uncommittet (0.9.111–0.9.114).
- **Nächste Schritte:** Sonnenkalender-Mischkarte 300 + 370 Lehmziegel @8.015 [V vKL 4:48:39]; Zutat Zwiebel+Rettich 1.600; Streams Nr. 7, 9, 10, 11 aus `build/video_frames/web/BERICHT_0998.md`. Fangwinkel erst mit Beleg. Nächster voller Test + Commit bei 0.9.115.

## Stand (07.12.2026 – 0.9.112)
- 0.9.112: Händlerkarte Belebungsrolle (`belebungsrolle`, Formel +1 Stufe, 400 + 160 polierte bei 9.221 Ziegeln [V vKL]), Handbinden Sonnenhitze −40 %, Palmwedel II 3.000 / ×3,5 [V vPT]. NET_PROTOCOL 122. Logik 1075/1075. Uncommittet (0.9.111–0.9.114), kein Netzwerk-/EXE-Test.
- **Nächste Schritte:** Wurfarm-Fangwinkel (±95°/±120°) und Setzweite +3 m; Streams Nr. 7, 9, 10, 11 aus `build/video_frames/web/BERICHT_0998.md` (Nr. 6, 8, 13 erledigt: BERICHT_KL/RU/PTA); Greifarm-Upgrades erst mit Grundstufe. Download mit `python -m yt_dlp` oder `uvx yt-dlp`. Nächster voller Test + Commit bei 0.9.115.

## Stand (07.12.2026 – 0.9.111)
- 0.9.111: Taubenschlag-Upgrade Flugweite (×1,25 für 2.500 [V vRU], ×1,5 für 7.500 [A], Wurfweite 54 m × Faktor), Stempelpresse-Preise [V]. NET_PROTOCOL 121. Logik 1073/1073. Uncommittet (0.9.111–0.9.114), kein Netzwerk-/EXE-Test.
- **Nächste Schritte:** Greifarm-/Zahnradhand-Upgrades (Reichweite 6 → 7,5 m 5.000, Tablett 24 → 60 Ziegel 800); Sonnenkalender-Preis je Stufe (300 + 370 Lehmziegel bei 8.015 Ziegeln, Abhängigkeit von Trockenkunde-Stufe klären); Auswertung qvPdY7jUZOI läuft (Bericht `build/video_frames/lang/BERICHT_KL.md`), dann Streams Nr. 7, 9, 10, 11 aus `build/video_frames/web/BERICHT_0998.md`. Download mit `python -m yt_dlp` (installiert 07.12.) oder `uvx yt-dlp`. Nächster voller Test + Commit bei 0.9.115.

## Stand (07.12.2026 – 0.9.110)
- 0.9.109: Belebungsformel II 2.500 [V vPT 0:44:09]; Goldwandlung 1.400 mit Streuung ±40 %. 0.9.110: Händlerkarte Gerberhandschuhe (`lederhandschuhe`, `WorldState.leather`, 3 Ziegel/Klick, 1.150 Münzen + 320 polierte Ziegel). NET_PROTOCOL 120. Voll getestet: Logik 1071/1071, Netzwerk 229/229, 8 Spieler ok; committet und gepusht (Hash siehe git log). Kein EXE-Build.
- **Nächste Schritte:** Nil-Kai-Upgrades (Handelskarten 3→4 für 5.000, Wartezeit ×0,8 für 4.000, Liegezeit ×1,25 für 2.000), Papyrus-Schuhe (Sprung +10 %), Kamel-Polsterschuhe (Last bremst 30 % weniger), Bauplan Ziegelpresse, Sänftenlift, Streams aus BERICHT_0998 Nr. 6–11, 13. Nächster voller Test + Commit bei 0.9.115.

## Stand (07.12.2026 – 0.9.108)
- 0.9.108: Stärke-XP ab Lv 1 = round(36 + 86·Lv^0,62) (`Cfg.xp_needed`) nach Videopunkten Lv 1/6/19/51 = 122/295/571/1.022 [V], ±2 XP, Zwischenstufen [A]. NET_PROTOCOL 118. Logik 1070/1070. Uncommittet (0.9.106–0.9.109).
- **Nächste Schritte:** Sänftenlift-Upgrades erst mit mehr Belegen (vR2 weitere Stellen suchen; bisher nur Wegehöhe 10 → 16 für 500, Winde ×3 max); Lehm-Formel mit Lv 51 (19 kg, 39 Ziegel) prüfen; weitere Streams aus BERICHT_0998 (Nr. 6–11, 13); nicht ausgelesene vPT-Fenster (Stempelpresse 0:41:49, Ziegelbazar 0:44:09, Zielkatapult 0:58:09, Nilkai 1:19:09, Händler). Nächster voller Test + Commit bei 0.9.110.

## Stand (07.12.2026 – 0.9.107)
- 0.9.107: Lehm-Fassung des Spielers × (1 + 0,15·Stärke) (`Cfg.CLAY_PER_STR`, `WorldState.bowl_level`) [A]; passt auf Lv 0 1,0 kg, Lv 1 1,2 kg, Lv 6 mit Amphore I 5,7 kg. NET_PROTOCOL 117. Logik 1069/1069. Uncommittet (0.9.106–0.9.109).
- **Nächste Schritte:** Stärke-XP ab Lv 2 und Sänftenlift-Upgrades (Video-Suche läuft, Bericht `build/video_frames/BERICHT_STAERKE_LIFT.md`), weitere Streams aus BERICHT_0998 (Nr. 6–11, 13), nicht ausgelesene vPT-Fenster (Stempelpresse 0:41:49, Ziegelbazar 0:44:09, Zielkatapult 0:58:09, Nilkai 1:19:09, Händler). Nächster voller Test + Commit bei 0.9.110.

## Stand (07.12.2026 – 0.9.106)
- 0.9.106: Upgrade-Werte aus Stream vPT (Tonschöpfer Stufe 4 ×3/24.000, Tonkasten 160 kg/5.000, Wiege 4. Platz 9.000, alle [V]); „Am besten in“ als Formel 100·√(m/8) ohne Deckel, Eigenschaften als Faktor [B]. NET_PROTOCOL 116. Logik 1068/1068. Uncommittet (0.9.106–0.9.109).
- **Nächste Schritte:** Lehm je Stärke, Stärke-XP ab Lv 2, Sänftenlift-Upgrades, weitere Streams aus BERICHT_0998 (Nr. 6–11, 13), nicht ausgelesene Fenster aus vPT (Stempelpresse 0:41:49, Ziegelbazar 0:44:09, Zielkatapult 0:58:09, Nilkai 1:19:09, Händler). Offen: Gewichtung je Tätigkeit im Profil, fehlende Tätigkeiten (Brennen, Pusten, Schleifen, Kurbeln, Ziehen, Auflegen). Nächster voller Test + Commit bei 0.9.110.

## Stand (07.12.2026 – 0.9.105)
- 0.9.105: Tempo-Stufen √-Kurve, eigene Tempo-XP [V]. Voll getestet (1064, Netz 229/229, 8 Spieler). Committet und gepusht (0.9.101–0.9.105).
- **Nächste Schritte:** offen „Am besten in“ (Formel), Lehm je Stärke, Stärke-XP ab Lv 2, Sänftenlift-Upgrades (Original hat welche). Weitere Streams aus BERICHT_0998 (Nr. 6–11, 13) gezielt. Nächster voller Test + Commit bei 0.9.110.

## Stand (07.12.2026 – 0.9.104)
- 0.9.104: Waschpfanne/Wiege/Tiegel-Upgrades und Shabti Lv 12 aus vR2/vJ (`build/video_frames/lang/BERICHT.md`). NET_PROTOCOL 114. Logik 1063/1063. Uncommittet (0.9.101–0.9.104).
- **0.9.105 (geplant, mit Advisor abgestimmt):** Tempo-Stufen nach Video: Faktor 1 + 0,115·√Stufe (aus 6,1 + 0,7·√Stufe m/s: Lv 1/2/3/28 = 6,8/7,1/7,3/9,8 [V]), WALK_SPEED/SPRINT_MULT bleiben [A]. `xp_needed(level, stat)`: Tempo eigene Kurve a + b·√Stufe (73, 95, ~314 bei Lv 27; Lv 0 48 [B]), Stärke bleibt 60 / 100·1,22^Stufe [A offen]. Aufrufer: WorldState.add_xp, TrainingGame, WorldObjectView:1718. Danach voller Test (nettest, nettest8 – auch wegen Stapel 3) + Commit 0.9.101–0.9.105.

## Stand (07.12.2026 – 0.9.103)
- 0.9.103: Teeküche-Folgepreis ×1,4 [V 210]. Alle 17 Wyzcorn-Spielvideos bis auf 8pJNcvSdPJw (nur geladen) ausgewertet (`build/video_frames/wyz/BERICHT*.md`). NET_PROTOCOL 113. Logik 1062/1062. Uncommittet (0.9.101–0.9.103).
- **Nächste Schritte:** offen „Am besten in“-Prozentskala (Original 80–83 % bei Werten ~5), Lehm je Stärke, Tempo m/s. Weitere Quellen: BERICHT_0998 Nr. 6–14 (lange Streams, gezielt). Bei 0.9.105 voller Test + Commit.

## Stand (07.12.2026 – 0.9.102)
- 0.9.102: Stapel 3 + 1 je Stärke, Stärke Lv 0 = 60 XP [V Wyzcorn, `build/video_frames/wyz/BERICHT2.md`]. NET_PROTOCOL 112. Logik 1061/1061. Uncommittet (0.9.101–0.9.102).
- Wyzcorn-Spielvideos (Kanalsuche): noch nicht geladen Shabti iGDwI-kL6FU, A8k0R3s2hg0, AzTQ_Kj9mD0, 8pJNcvSdPJw; Koop 8arlR9YguB4, Q_-gyloeQU8; Sonne T3XqYdXG8RQ.
- **Nächste Schritte:** diese Shorts auswerten (Shabti-Werte), offen: Lehm je Stärke, Tempo m/s/XP. Bei 0.9.105 voller Test (nettest achtet auf kleineren Stapel) + Commit.

## Stand (07.12.2026 – 0.9.101)
- 0.9.101: Wyzcorn-Shorts ausgewertet (`build/video_frames/wyz/BERICHT.md`); Ventilator-Windreichweite I kostet 50 [V]. NET_PROTOCOL 111. Logik 1060/1060. Uncommittet.
- **Nächste Schritte:** Offene Punkte aus den Shorts (Kraft Lv 6 = 9 Ziegel, Tempo m/s, Tempo-XP) mit weiteren Videos absichern. Weitere Kandidaten aus `build/video_frames/web/BERICHT_0998.md` (Nr. 6–14, lange Videos: nur gezielte Abschnitte) einzeln laden. Bei 0.9.105 voller Test + Commit.

## Stand (07.12.2026 – 0.9.100)
- 0.9.100: Werte aus Video vB (Spaß-Freischaltungen, Kiste 150, Wagen 140). Voll getestet (1059, Netz 229/229, 8 Spieler). Committet und gepusht (0.9.82–0.9.100).
- **Nächste Schritte:** dauerhafte Videoauswertung weiter: nächste Kandidaten aus `build/video_frames/web/BERICHT_0998.md` einzeln laden (yt-dlp, nicht parallel, sonst 429) und auswerten; vB-Lücken (Wagen-Upgrade-Fenster, Blide-Upgrades) ggf. nachsehen. Nächster voller Test + Commit bei 0.9.105.

## Stand (07.12.2026 – 0.9.99)
- 0.9.99: Ziegelkiste Fangweite max. 4 m [V]; Folgepreise Topfblasebalg/Musterpresse/Lehmbagger als Prozent [A Webquelle]. NET_PROTOCOL 109. Logik 1058/1058. Lokale Videoauswertung fertig (`build/video_frames/auswertung0998/BERICHT.md`), fast alles deckte sich mit unseren Werten. vB-Auswertung (`Videos/web_LTA38z3gAL8_*`) noch offen (529-Abbruch).
- **Nächste Schritte:** 0.9.100 voller Test (Logik, nettest, nettest8; EXE nur wenn Nick will) + Commit/Push 0.9.82–0.9.100; danach vB-Auswertung fortsetzen, weitere Kandidaten aus BERICHT_0998 einzeln laden.

## Stand (07.12.2026 – 0.9.98)
- 0.9.98: Streik-Faust (`ShabtiView.strike_arm`, Hacke beim Streik aus), Shot-Schalter `--strikeshabti 1`. NET_PROTOCOL 108. Logik 1057/1057. Uncommittet (0.9.82–0.9.98).
- Dauerhafte Videoauswertung (Nick): Web-Bericht `build/video_frames/web/BERICHT_0998.md` (Steam-Leitfaden 0.44: Erstpreise/bekannte Aufschläge stimmen; abweichende Folgepreise Topfblasebalg +25 %, Druckerpresse +35 %, Lehmbagger +50 % statt fester Schritte; Taubenschlag 42 statt 54 m?). Lokale Auswertung `build/video_frames/auswertung0998/` und vB-Auswertung (`Videos/web_LTA38z3gAL8_*`, `build/video_frames/vB/`) wegen Serverüberlastung (529) mehrfach abgebrochen – fortsetzen. yt-dlp installiert (Pfad im Gedächtnis).
- **Nächste Schritte:** 0.9.99 belegte Funde einbauen (Folgepreise nach Prüfung); 0.9.100 voller Test + Commit/Push 0.9.82–0.9.100.

## Stand (07.12.2026 – 0.9.97)
- 0.9.97: Shabti-Arme arbeiten mit (`ShabtiView.work_arm`, Nick wählte „Mehr Shabti-Animationen“ – die übrige Liste ist abgearbeitet). Gerüst-Check im nettest wartet bis 3 s + Diagnosezeile. NET_PROTOCOL 107. Logik 1056/1056. Uncommittet (0.9.82–0.9.97).
- **Nächste Schritte:** 0.9.98–0.9.99 weitere Shabti-Animationen (Ideen: Jubeln bei fertiger Schicht, Strecken/Gähnen im langen Leerlauf, Stampfen beim Streik); 0.9.100 voller Test + Commit/Push 0.9.82–0.9.100.

## Stand (07.12.2026 – 0.9.96)
- 0.9.96: Sprunggrenze für Gast-Positionen (`World._check_jump`, `WorldState.pose_jump`, Ausnahmen `World._pose_grace`; `Cfg.POSE_MAX_SPEED/_MAX_DT/_SLACK/_BLOCK` [A]). NET_PROTOCOL 106, Spielstand unverändert. Logik 1055/1055, Netzwerk 229/229 (zweimal grün, Prüfsummen gleich). Einmaliger Fehler „Baugerüst gebaut für 40 (Client)“ in einem früheren Lauf, Ursache unklar (unter Bekannte Probleme). Kein EXE-Build. Uncommittet (0.9.82–0.9.96).
- **Nächste Schritte:** 0.9.97–0.9.99 weitere Aufgaben; 0.9.100 voller Test (Logik, Netz, 8 Spieler; EXE nur wenn Nick will) und Commit/Push von 0.9.82–0.9.100.

## Stand (07.12.2026 – 0.9.95)
- 0.9.95: Hantelbank/Laufband-Upgrades „Trainingsgewinn“ ×1 → ×1,25 für 100 [V vG 1:03:30/1:03:38] (weiter ×1,5/×2 [A]), Laufband „Bahnen“ 1 → 2 Shabti für 600 [V] (`ShabtiSim.train_spot`, `Cfg.TREAD_LANE_GAP` 0,55 m [A]). NET_PROTOCOL 105, Spielstand unverändert. Logik 1051/1051, Netzwerk 228/228 (HOST_HASH = CLIENT_HASH 1502663380), gebündelt für 0.9.91–0.9.95. Kein EXE-Build. Uncommittet (0.9.82–0.9.95).
- **Nächste Schritte:** 0.9.96 nächste Aufgabe (Fenstersuche Handkurbel/Getriebe erledigt: beide ohne Upgrades wie bei uns, Nachtrag 3 in build/video_frames/upgrades0994/BERICHT.md); Commit/Push von 0.9.82–0.9.100 bei 0.9.100.

## Stand (07.12.2026 – 0.9.94)
- 0.9.94: Ziegelkiste-Upgrades Fassung (40 → 80 für 80 [V]) und Fangweite (2,2 → 3 m für 100 [V]), LEVEL 1/6 [V vG 0:54:49]; Fangweite bis Gestellrand [A] (`WorldState.crate_reaches`); Taubenschlag-/Goldschmelze-Preise belegt [V v5]. NET_PROTOCOL 104. Logik 1047/1047. Uncommittet (0.9.82–0.9.94).
- **Nächste Schritte:** 0.9.95 Hantelbank/Laufband-Upgrades (Trainings-XP ×1 → ×1,25 für 100, Laufband Bahnen 1 → 2 für 600 [V vG 1:03:30/1:03:38]) + nettest (ohne EXE); Commit bei 0.9.100.

## Stand (07.12.2026 – 0.9.93)
- 0.9.93: Brennofen-Upgrades Glut (+300 → +400 % für 1.000 [V]) und Wärmekreis (×1 → ×1,2 für 800 [V]), LEVEL 1/7 [V vG 2:02:52]; höhere Stufen [A]. NET_PROTOCOL 103. Logik 1042/1042. Uncommittet (0.9.82–0.9.93).
- **Nächste Schritte:** 0.9.94 nächste Aufgabe; 0.9.95 nettest (ohne EXE); Commit bei 0.9.100.

## Stand (07.12.2026 – 0.9.92)
- 0.9.92: Karren steht auf der Steinrampe (`World._trolley_ground`), Gerüstgeländer spart Gebäude aus (`WorldObjectView.deck_rail`). NET_PROTOCOL 102. Logik 1038/1038, Netzwerk 228/228. Uncommittet (0.9.82–0.9.92).
- **Nächste Schritte:** 0.9.93 nächste Aufgabe; 0.9.95 nettest (ohne EXE); Commit bei 0.9.100.

## Stand (07.12.2026 – 0.9.91)
- 0.9.91: Platzierung nach Modell-Grundriss am Boden (`Cfg.BUILD_RECT`, 0,3 m Lücke, Formgestelle/Kisten bündig erlaubt), `WorldState.build_blocker`. NET_PROTOCOL 101. Logik 1038/1038, Netzwerk 228/228. Uncommittet (0.9.82–0.9.91).
- Nick 07.12.2026: **keine EXE bauen, erst später** (auch nicht bei 0.9.95). Commit erst bei 0.9.100.
- **Nächste Schritte:** von Hand prüfen lassen, ob die Abstände sich gut anfühlen (0,3 m Lücke [A]); weitere Aufgaben bis 0.9.95 (dort nettest ohne EXE).

## Stand (07.12.2026 – 0.9.90)
- 0.9.90: Sammelversion, voll getestet (Logik 1028/1028, Netzwerk 228/228, EXE 228/228). Tooltip-Absturz aus 0.9.87/88 behoben (`notes` fehlte). Screenshot-Schalter `--dryshow 1`. NET_PROTOCOL 100. Nicht committet (0.9.82–0.9.90 uncommittet, letzter Commit fe3fee4 = 0.9.81).
- **Nächste Schritte:** Aufgaben 0.9.91–0.9.95, bei 0.9.95 voller Test ohne Commit; Commit/Push von 0.9.82–0.9.100 erst bei 0.9.100. Lehre: neue Tooltip-Zeilen immer per Screenshot prüfen (Logik-Tests führen WorldObjectView nicht aus).

## Stand (07.12.2026 – 0.9.89)
- 0.9.89: Formgestell-Tooltip nennt Ziegelkiste und Lehm-Zulieferer (`WorldState.rack_links`, `PowerSim.dredger_reach`). NET_PROTOCOL 99. Logik 1028/1028. Uncommittet (0.9.82–0.9.89).
- **Nächste Schritte:** 0.9.90 mit vollem Test (nettest, Build, exetest), dabei einen Screenshot der neuen Tooltips (Brennofen, Formgestell) ansehen – kein Commit. Commit/Push erst bei 0.9.100.

## Stand (07.12.2026 – 0.9.88)
- 0.9.88: Formgestell-Tooltip listet Trocknungsquellen (`WorldState.dry_sources`) [V vG 2:04:01]. NET_PROTOCOL 98. Logik 1027/1027. Uncommittet wie 0.9.82–0.9.87.
- **Nächste Schritte:** 0.9.89, dann 0.9.90 voller Test (nettest, Build, exetest) ohne Commit; ebenso 0.9.95. Commit/Push von 0.9.82–0.9.100 erst bei 0.9.100 (Nick, 07.12.2026: „Committe erst bei .100“).

## Stand (07.12.2026 – 0.9.87)
- 0.9.87: Brennofen-Reichweite 3,4 m [V vG 2:01:43] statt 2,4 + 1,2 m, Tooltip zählt beheizte Formgestelle (`WorldState.kiln_racks`). NET_PROTOCOL 97. Logik 1026/1026. Uncommittet wie 0.9.82–0.9.86.
- **Nächste Schritte:** weitere Aufgaben bis 0.9.90 (Ideen: Brennofen-Upgrades erst, wenn ein Fenster im Video gefunden ist; offene [A]-Punkte). Bei 0.9.90 voller Test und Commit/Push von 0.9.82–0.9.90.

## Stand (07.12.2026 – 0.9.86)
- Uncommittet im Arbeitsbaum seit 0.9.81 (letzter Commit fe3fee4): 0.9.82 Shabti-Tragen/Goldfunken, 0.9.83 Hacke und Korb, 0.9.84 Shabti halb so groß (Polierstein-Hocker, Schleifrad, Sänfte angepasst), 0.9.85 Sammelversion, 0.9.86 gestopftes Loch zahlt nichts (`WorldState.holes`) und Schicht-Bonus nur einmal (`layers_paid`), Spielstand 12, NET_PROTOCOL 96.
- Tests: 0.9.85 voll getestet (Logik 1021/1021, Netzwerk 228/228, EXE 228/228). 0.9.86: Logik 1024/1024, kein Netzwerk-/EXE-Lauf.
- **Nächste Schritte:** weitere Aufgaben bis 0.9.90 (Nick: „Erstmal Aufgaben weiter“; Ideen: offene [A]-Punkte, Bekannte Probleme). Bei 0.9.90 voller Test (nettest, Build, exetest) und Commit/Push von 0.9.82–0.9.90; danach Nick fragen, ob künftig alle 5 oder alle 10 Versionen committet wird.

## Stand (07.12.2026 – 0.9.85)
- 0.9.85: Sammelversion ohne neuen Code (NET_PROTOCOL 95). Voller Test grün: Logik 1021/1021, Netzwerk 228/228, EXE-Build OK, EXE-Netzwerktest 228/228. Noch NICHT committet und NICHT gepusht (Änderung von Nick).
- **Nächster Schritt:** Nick fragen, welche große Aufgabe als Nächstes. Commit und Push von 0.9.82–0.9.90 erst bei 0.9.90 (Nick); nächster voller Test (nettest, Build, exetest) ebenfalls bei 0.9.90.

## Stand (07.12.2026 – 0.9.84)
- 0.9.84: Shabti halb so hoch wie der Spieler (`ShabtiView.SIZE` 0,65, Namensschild `LABEL_Y` 1,4), Polierstein-Hocker x 1,1, Schleifrad-Balken ≈ 0,65 m, Sänfte `LITTER_POLE_Y` 0,62, Hacke nur ohne Job, Wegsuche-Fix (`ShabtiSim.nav_aim`). NET_PROTOCOL 94, Spielstand unverändert.
- Tests: Logik 1021/1021. Netzwerk/EXE gebündelt bei 0.9.85. Offen (Grafik): Gehzyklus/Ziegeltragen [A]. Schleifrad auf Hüfthöhe nur per Screenshot geprüft.
- **Nächster Schritt:** 0.9.85: voller Test (nettest, build, exetest), dann Commit/Push von 0.9.82–0.9.85.

## Stand (07.12.2026 – 0.9.83)
- 0.9.83: Shabti tragen Hacke (rechte Schulter) und Korb (links) [B v3 0:14:00], Hacke nur beim freien Laufen/Stehen (`ShabtiView.show_hoe`). Nachbesserung 0.9.82: Ego-Hände unter Fuß-/Kopfende beim Tragen (`ViewModel.gd`, `HAND_SHABTI`/`HAND_REST`). Screenshot-Schalter `--freeshabti T`. Nur Darstellung, NET_PROTOCOL 93.
- Tests: Logik 1020/1020. Netzwerk/EXE gebündelt bei 0.9.85. Commit/Push nur alle 5 Versionen: erst bei 0.9.85 (0.9.82–0.9.85 zusammen).
- **Nächster Schritt:** Nick wegen Shabti-Größe fragen (Original 1/3–1/2 der Spielerhöhe, ändert Arbeitsplätze/Sitzhöhen); 0.9.85: voller Test (nettest, Build, exetest) und Commit/Push von 0.9.82–0.9.85.

## Stand (07.12.2026 – 0.9.82)
- 0.9.82: Getragener Shabti liegt waagerecht zwischen den Händen (Ich-Ansicht, `ViewModel.set_shabti`, `CARRY_SHABTI_SCALE` 0,22 [A]; Mausrad wechselt die Figur), Goldfunken beim Absetzen (`ShabtiView.apply`, lokal). Nur Darstellung, NET_PROTOCOL 92. Screenshot-Schalter `--carryshabti T`.
- Tests: Logik 1019/1019 (kein Logik-Test möglich, per Screenshot geprüft). Netzwerk/EXE gebündelt bei 0.9.85. Commit/Push erst bei 0.9.85 (Nick).
- **Nächster Schritt:** Werkzeug in der Hand beim Gehen [B v3 0:14:00]; danach Nick wegen Shabti-Größe fragen; voller Test bei 0.9.85.

## Stand (07.12.2026 – 0.9.81)
- 0.9.81: Shabti-Figur näher am Original (Gesicht in Materialfarbe, große Augen, Brauen, Bauchstreifen, runde Hände, Kopfbedeckung je Material; auch Markt-Figuren). Nur Darstellung, NET_PROTOCOL 91. Quelle: `build/video_frames/shabti_aussehen/BERICHT.md`.
- Tests: Logik 1019/1019. Netzwerk/EXE gebündelt bei 0.9.85.
- **Nächster Schritt:** offene Grafikpunkte: Werkzeug in der Hand beim Gehen, waagerechtes Tragen in beiden Händen, goldene Funken beim Absetzen. Größe der Shabti (Original 1/3–1/2 der Spielerhöhe) nur nach Rückfrage bei Nick.


## Stand (07.12.2026 – 0.9.80)
- 0.9.80: Shabti gehen um Gebäude herum (A*-Wegsuche auf dem 2,5-m-Raster in `ShabtiSim`, Zwischenspeicher in `WorldState`, nicht gespeichert). NET_PROTOCOL 90.
- Tests: Logik 1017/1017, Netzwerk 228/228 (fails=0), Build ok, EXE-Test 228/228 (fails=0). Nächster voller Test bei 0.9.85.
- **Nächster Schritt:** Nick fragen, welche große Aufgabe als Nächstes (offen: Grafik Shabti/Animationen).


## Stand (07.12.2026 – 0.9.79)
- 0.9.79: Klettern wie im Original – Aufschwingen in 0,6 s über die Kante (Kamera nickt), Werte `Cfg.MANTLE_*`. Logik 1013/1013, Physik per Screenshot-Ablauf `--climb` geprüft.
- Kiro-Codex nicht mehr einsetzen (Nick 07.12.2026: „Wenn Kiro nix bringt lass ihn weg“ – #9 hat Doku-Dateien zerstört).
- **Nächster Schritt:** 0.9.80 voller Testlauf (nettest, build, exetest), danach Nick fragen.

## Stand (07.12.2026 – 0.9.78)
- 0.9.78: Die Prunksänfte klettert die Pyramide hinauf (Player.gd: Klettersperre in der Sänfte entfernt; vier Träger auf der Stufe unter ihrem Platz). Logik 1008/1008 (_litter0978_tests, 2 Prüfungen), Screenshot-Ablauf geprüft. Klettern der Sänfte im Original nicht belegt [A].
- **Nächster Schritt:** Klettern wie im Original (Videoauswertung läuft, Wunsch Nick); nächster voller Test bei 0.9.80.

## Stand (07.12.2026 – 0.9.77)
- 0.9.77: Taste M schaltet den Ton aus und an (`Settings.toggle_sound()`, HUD-Nachricht „Ton aus“/„Ton an“, Hilfe-Abschnitt „Ton“ in SettingsMenu). Löst bekanntes Problem „keine Taste zum Stummschalten“. Logik 1006/1006, kein Netzwerk/EXE-Lauf. NET_PROTOCOL 87.
- **Nächster Schritt:** Prunksänfte fährt die Pyramide hinauf (große Aufgabe, Claude). Nächster voller Test (nettest, build, exetest) bei 0.9.80.
Bis 0.9.1 wurde in einer claude.ai-Sitzung entwickelt, ab 0.9.2 arbeitet Claude Code direkt auf Nicks PC.

## Spec Kit (06.12.2026, committet mit 0.9.62)
- Spec Kit 1.4.8 (Claude-Skills `speckit-*`, PowerShell) eingerichtet; Verfassung 2.0.0 in `.specify/memory/constitution.md` mit Prinzipien I–VII und Abschnitt „Spec-Driven Development“ (wann Spec, wann direkt).
- Vorlagen unverändert (Verfassung legt Technik und Testpflicht fest). Erste Spec: `specs/001-shabti-polierstein-haltung/` (Entwurf, noch ohne Plan).
- Verfassung 2.1.0: „ab und zu ein Release“ gilt weiter (Nick bestätigt), nur mit bestandenem EXE-Test. Ins Git aufnehmen mit dem nächsten Versions-Commit.

## Stand (06.12.2026 – 0.9.76)
- 0.9.76: Shabti-Namen eindeutig (`ShabtiSim.unique_name`/`dedupe`/`dedupe_all`; Zählung II, III … bei Doppelten, alte Spielstände beim Laden bereinigt). Logik 1005/1005, kein Netzwerk/EXE-Lauf. NET_PROTOCOL 86.
- **Nächster Schritt:** Nick fragen, was als Nächstes (Grafik weiter). Nächster voller Test (nettest, build, exetest) bei 0.9.80.

## Stand (06.12.2026 – 0.9.75)
- 0.9.75: Shabti tragen Ziegel/Lehm mit nach vorn gestreckten Armen (`ShabtiView.arm_pose`, Arme `ArmL`/`ArmR`); Screenshot-Schalter `--sload 1`. Logik 1001/1001, Netzwerk 228/228, EXE 228/228 (voller Test gelaufen). NET_PROTOCOL 85.
- Hinweise: Bei `shot.ps1 --cam` in Anführungszeichen; nach jedem Spielstart prüfen, dass das Spiel geschlossen ist.
- **Nächster Schritt:** Grafik weiter (Nick fragen, was als Nächstes: z. B. Avatar-Leerlauf, Shabti-Arbeitsbewegungen an weiteren Maschinen). Nächster voller Test (nettest, build, exetest) bei 0.9.80.

## Stand (06.12.2026 – 0.9.74)
- 0.9.74: rundes Shabti-Kopftuch (Halbkugel-Haube, Goldband, gestreifte Laschen; Streifen-Textur jetzt `WorldBuilder.stripes`, auch vom Avatar genutzt); Sprechblasen über dem Namensschild (`ShabtiView.bubble_height()`); defekter Spielstand meldet klare Warnung. Logik 1000/1000, Screenshots geprüft, Netzwerk/EXE nicht gelaufen. NET_PROTOCOL 84.
- **Nächster Schritt:** 0.9.75: nächste Grafik-Verbesserung, dann voller Testlauf (nettest, build, exetest).

## Stand (06.12.2026 – 0.9.73)
- 0.9.73: Shabti-Animationen in `ShabtiView.gd` (Watschelgang, Blinzeln, Umschauen, Kopfschütteln beim Streik; eigenes Aussehen, nur Darstellung). Logik 998/998 (`_anim0973_tests`). Netzwerk/EXE nicht gelaufen.
- **Nächster Schritt:** Grafik weiter (z. B. Shabti-Arme beim Tragen, Laufanimation der Spieler-Avatare), nächster voller Test bei 0.9.75; Nicks Rückmeldung zur Musik abwarten.

## Stand (06.12.2026 – 0.9.72)
- 0.9.71: Shabti-Eigenschaften Falkenauge (Blide +25 % [V]) und Schreckhaft (nicht an Wurfmaschinen [V]). 0.9.72: eigene berechnete Hintergrundmusik (`MusicGen.gd`, Bus/Regler „Musik“). Logik 992/992. Offene Aufgaben in DEVELOPMENT_STATUS abgehakt (Nick), nur Nr. 6 Grafik offen.
- **Tests:** Netzwerk/Build/EXE nur alle 5 Versionen (Nick) – nächster voller Lauf bei 0.9.75.
- **Nächster Schritt:** Grafik (Punkt 6): Shabti-Figuren und mehr Animationen – eigenes Aussehen, nicht vom Original kopieren. Nick will „die großen Aufgaben“. Nicks Rückmeldung zur Musik (`build/musik_0972.wav`) abwarten. Optional: Federgewicht-Eigenschaft (zählt in den Armen halb [V]).

## Stand (06.12.2026 – 0.9.70)
- 0.9.70: Große Pyramide erst nach gekrönter normaler Pyramide (Merker + alte Spielstände), 8 Spieler bleiben. Logik 982/982, Netzwerk 228/228, EXE 228/228.
- **Nächster Schritt:** Nick fragen, was als Nächstes kommt – aus den Videos ist nichts Kleines mehr offen; große Themen: Abbau-Werkzeug, Grafik/Musik.

## Stand (06.12.2026 – 0.9.69)
- 0.9.69: Große Pyramide geprüft (Logik-Test, Beitritt 3 Spieler, Bild), Felsen-Sperrzone, Host-Schalter `--layers`. Logik 977/977.
- **Nächster Schritt:** Nicks Entscheidung zur Freischaltung nach fertiger Pyramide [B], dann gebündelt nettest/exetest.

## Stand (06.12.2026 – 0.9.68)
- 0.9.68: Prestige-Posten Gravierter Fries (180 je Ziegel) und Goldener Ring (160 [A]). Logik 968/968, Netzwerk 228/228.
- **Nächster Schritt:** Krönungstafel mit den neuen Posten per Screenshot prüfen; Preisformel Münzvarianten (Sun of Ra 1.050, Handschuhe 4.600); weitere Bildstellen aus vR (DEVELOPMENT_STATUS „Offene Aufgaben“ Nr. 5); Riesenpyramide-Modus nur mit eigener Spec (Opus, evtl. /model Opus).

## Stand (06.12.2026 – 0.9.67)
- 0.9.67: Händlerkarten Shabti-Tausch (Blattgold) und Feilscherglück. Logik 957/957, Netzwerk 228/228, EXE gebündelt (zuletzt 0.9.66). Arbeitsteilung: Agenten `opus-entwickler` (schwer) und `sonnet-routine` (einfach), siehe CLAUDE.md.
- **Nächster Schritt:** Gold-Figur und HUD-Lieferanzeige per Screenshot prüfen; „Goldener Ring“/„Gravierter Fries“ (Architektentisch); Preisformel Münzvarianten; danach gebündelt exetest.

## Stand (06.12.2026 – 0.9.66)
- 0.9.66: Händlerkarte Honig [V vR], Rezepte Honigwasser/Gerstentrunk/Milchtee als [A] (6 Rezeptplätze voll). Logik 937/937, Netzwerk 226/226, EXE 226/226 (gebündelt 0.9.64–0.9.66).
- **Nächster Schritt:** Karten „Shabti-Tausch“ und „Gunst des Händlers“ (neue Mechanik → eigene Spec); „Goldener Ring“/„Gravierter Fries“ als Architektentisch-Posten; Preis-Formel für Münzvarianten (Sun of Ra 1.050, Handschuhe 4.600) offen.

## Stand (06.12.2026 – 0.9.65)
- 0.9.65: Zierband 250 je Ziegel [V vR]; Agentenbericht vR eingearbeitet. Logik 930/930; Netzwerk/EXE offen (gebündelt seit 0.9.63).
- **Nächster Schritt:** Händlerkarten (Honig/Sirup als Freischaltung, Shabti-Tausch, Sun of Ra, Vergoldete Handschuhe) gegen `Cfg.TRADER_CARDS` prüfen; Posten „Goldener Ring“/„Gravierter Fries“; danach gebündelt nettest, build, exetest.

## Stand (06.12.2026 – 0.9.64)
- 0.9.64: Prestige-Multiplikatoren Gesindewerk/Schleuderkunst/Federpost aus Video vR (Bildprüfung gemacht). Logik 930/930; Netzwerk/EXE offen (gebündelt).
- **Nächster Schritt:** Händlerkarten aus vR (Shabti-Tausch, Honig, Gelber Sirup, Sun of Ra, Vergoldete Handschuhe) mit `Cfg.TRADER_CARDS` abgleichen; Preisformel prüfen. Weitere Bildstellen aus vR: siehe DEVELOPMENT_STATUS „Offene Aufgaben“ Nr. 5.

## Stand (06.12.2026 – 0.9.63)
- 0.9.63: Upgrade-Preise aus der Bildauswertung eingetragen, Goldchance 0,5 % [V vR]. Logik 923/923, Netzwerk 226/226, EXE 226/226 (gebündelt 0.9.61–0.9.63). Release v1.5.
- Neues Referenzvideo vR (Trymacs, YouTube omEkdug88l0): nur Transkript ausgewertet, Funde in `docs/REFERENZ_VIDEOS.md` (Abschnitt „Video vR“). Nick lädt das Video in `Videos/`; dann Bildprüfung der dort genannten Zeitpunkte mit dem Agenten `video-auswertung`.
- **Nächster Schritt:** Bildprüfung vR; danach entscheiden, ob Prestige-Boni Taubenpost (+5 %, 15 % der Pyramide) / Belagerungstechnik (+10 %, 25 %) und die Händlerkarten „Shabti-Tausch“ / „Gunst des Händlers“ gebaut werden. Riesenpyramide (43 Ebenen, ~106.000 Ziegel) wäre ein großer eigener Modus → eigene Spec.

- 0.9.62: Spec 001 umgesetzt (Shabti-Haltung am Polierstein, nur Ansicht). Logik 912/912; Netzwerk/EXE offen seit 0.9.61 (gebündelt).
- Videoauswertung (Agent, 06.12.) fertig: Preise für Polierrad, Goldtiegel, Wiegesieb, Tonschöpfer, Tontrichter, Schlammrad, Tribok, Ventilator, Siebschale Stufe 1 mit Zeitstempeln – Bilder in `build/video_frames/ups2/`.
- **Nächster Schritt:** diese Werte mit `Cfg.gd` vergleichen und abweichende [A]-Werte ersetzen (0.9.63), dann gebündelt nettest, build, exetest und Release v1.5.

## Stand (06.12.2026 – 0.9.61)
- 0.9.61: Arbeitsposten 3 → 4 Plätze 800, 18 → 24 m 1.000 [V v2]. Logik 907/907; Netzwerk/EXE noch offen (gebündelt).
- GitHub-Release v1.4 = 0.9.60 (Nick will ab und zu ein neues Release v1.x mit getesteter EXE).
- **Nächster Schritt:** In v2, vS, v3 0:00–0:33, vI 0:00–1:21 waren die übrigen offenen Fenster nicht zu sehen. Noch nicht durchsucht: v5 nach 1:12, vG nach 2:07, v3 nach 0:33, vI nach 1:21, vT – dort nach Stufe-2+-Fenstern (Druckerpresse, Polierrad, Goldtiegel, Siebschale, Wiegesieb), Ventilator 4, Schlammrad 3–5, Tribok, Tontrichter/Lehmbagger suchen. Fenstersucher-Skript: `build/video_frames/_skripte/scanmenu.py`.

## Stand (06.12.2026 – 0.9.60)
- 0.9.60: Doppelgriff II 2.500 [V v3]; Peitsche bleibt 40 (vT neuer als vG/v5 mit 50). Logik 906/906, Netzwerk 226/226, EXE 226/226 (gebündelt 0.9.59–0.9.60).
- **Nächster Schritt:** noch offen (in keinem geprüften Bild): Stufe-2+-Fenster von Druckerpresse, Polierrad, Goldtiegel, Siebschale, Wiegesieb; Ventilator Stufe 4; Arbeitsposten 3 → 4 Plätze / 18 → 24 m; Schlammrad Stufe 3–5; Tribok-Spitzenpreise; Folgepreise Tontrichter/Lehmbagger. Dafür v3 vor 0:33, v2, vS und vI vor 1:21 durchsehen.

## Stand (06.12.2026 – 0.9.59)
- 0.9.59: Ziegelblide 60 Ziegel / Salve 12 / 63 m, Korb-Spitze ×2,5 (3.500), Reichweite ×1,65 [V]; Brieftaubenturm-Upgrades Schwarm/Fassung [V vI 1:44]; Lehmbagger-Preise 300/800 [V]. Logik 905/905; Netzwerk/EXE zuletzt 0.9.58.
- **Nächster Schritt:** gebündelter Testlauf (nettest, build, exetest) nach 1–2 weiteren Aufgaben. Noch nicht als Einzelbild geprüft (Liste in BERICHT_0959.md): Baupläne/Basar in v5 0:06–1:08, vG 1:40–1:58, v3 komplett, vI vor 1:21.

## Stand (06.12.2026 – 0.9.58)
- 0.9.58: Drehzahlräder stufenlos (Raster 0,25), Basar: Talgachsen II 1.500, Greifzange II 100, Amphore III 16 kg ab 5.002 [V v5]. Logik 901/901, Netzwerk 226/226, EXE 226/226 (gebündelt 0.9.56–0.9.58).
- **Nächster Schritt:** nicht durchgesehen: v5 0:00–1:12 (Bögen 1–7), vG ab 1:11, v2/v3/vI für restliche Upgrade-Stufen; Preise der Drehzahlräder-Stufen 2/3 offen. Nächster gebündelter Testlauf nach 3–4 Aufgaben.

## Stand (06.12.2026 – 0.9.57)
- 0.9.57: Standventilator-Upgrades (Fächerkraft, Windreichweite) [V v5 2:47], Tontrichter 40 → 80 kg für 900 [V]. Logik 897/897. Netzwerk/EXE seit 0.9.56 nicht gelaufen (0.9.56 Netzwerk 226/226) – beim nächsten gebündelten Lauf: nettest, build, exetest.
- **Nächster Schritt:** noch nicht ausgelesen: v5 Drehzahlräder 1:30–1:33, Ziegelbasar 1:13:50 und 2:36:23, Nilhändler 2:28:34; nicht durchgesehen: v5 0:00–1:12 (Bögen 1–7), vG ab 1:11, v2/v3/vI. Hinweis des Agenten: Bogen-Zeitstempel weichen 1–6 s ab, Fenster mit Mini-Bogen (Step 1) suchen.

## Stand (06.12.2026 – 0.9.56)
- 0.9.56: neuer Arbeitsposten startet mit Arbeitsbereich 6 m [V]. Logik 893/893, Netzwerk 226/226 (Hash 3267648923).
- **Nick (06.12.2026):** Netzwerktest, EXE-Build und EXE-Test nur noch alle paar Aufgaben gebündelt, pro Aufgabe nur Logik-Tests.
- **Nächster Schritt:** noch nicht durchgesehene Bögen auswerten (siehe 0.9.55 unten).

## Stand (06.12.2026 – 0.9.55)
- 0.9.55: Videoauswertung 0955 (`build/video_frames/0955/BERICHT_0955.md`). Arbeitsposten Plätze 2/3/4/6 (4 → 6 für 2.500 [V]) und Radius 14/18/24 m [V v2 1:06:56]; Tontrichter Wurfintervall 0,6/0,45/0,3/0,2 s, Wurfweite 3,5/4,5/6 m, Kapazität 4 Stufen [V vG 2:07:13–19] (alte Spielstände: zu hohe Stufen werden gekürzt). Bestätigt: Ziegelspeicher 420 bei Besitz 1, Kiste ×1,1, Greifarm 1.800, Polierrad 1.215. Nicht gefunden: Formen auf Bändern, Stufe 2+ anderer Maschinen, Tonschöpfer-Werte. Protokoll 66, SAVE_VERSION 11. Logik 892/892, Netzwerk 225/225 (Hash 1064789968), EXE 225/225, HOST_HASH = CLIENT_HASH 3984418754, fails=0; Gerüstpreis- und Beuge-Prüfpunkt im AutoTest stabiler gemacht (fielen im EXE-Test zufällig aus).
- **Nächster Schritt:** Ein neuer Arbeitsposten startet im Original mit Arbeitsbereich 6 m [V v2 1:06:53 „Arbeitsbereich 6 m“, auch v2 1:06:56 „within 6 m“], bei uns mit vollem Radius – Vorgabe `area = 6` beim Bau übernehmen (Tests `_video_0952_tests`/`_v0954_tests` und AutoTest-Radius anpassen). Danach noch nicht durchgesehene Bögen auswerten (vS 0:31–0:51, vG-Bögen 1–8 = 0:00–1:22, v5-Bögen 1–17 = 0:00–2:56, v3, vI) für die restlichen offenen Werte (Stufe 2+ der Upgrades, Preis 3 → 4 Plätze und 18 → 24 m am Arbeitsposten, Tonschöpfer, Formen auf Bändern).

## Stand (06.12.2026 – 0.9.54)
- 0.9.54 (Nick: alle drei offenen Fragen mit Ja): Regler „Arbeitsbereich“ am Arbeitsposten (F-Fenster, 4 m bis gekaufter Radius [V], ohne Regler voller Radius, Server begrenzt per `req_post_area`, Feld `area`, SAVE_VERSION bleibt 11); „Kräftiger Bau“ zählt in den Armen wie zwei Shabti [V v2 0:10:30], getragene Shabti bremsen 5 % je Shabti, nie unter halbes Tempo [A] (`Cfg.CARRY_SHABTI_SLOW/MIN`, `TRAIT_HEAVY_ARMS`, `WorldState.arms_weight`); Ausdauer/Fähigkeit wachsen nach der Shabti-XP-Kurve, 4 XP je Arbeitsschritt [A], Profil zeigt „(x / y XP)“. Protokoll 65. Logik 889/889, Netzwerk 225/225 (Hash 2558069283), Screenshot `build/shots/v0954_bereich.png`. EXE 225/225, HOST_HASH = CLIENT_HASH 465629602, fails=0.
- **Nächster Schritt:** Videoauswertung ist durch; offene Aufgaben in `DEVELOPMENT_STATUS.md` abarbeiten.
- Bauplantext Arbeitsposten angeglichen: 2 Plätze, mit Upgrades bis 5.

## Stand (06.12.2026 – 0.9.53)
- 0.9.53: nachgeholte Fenster (`build/video_frames/0953/BERICHT_0953.md`). Shabti-XP-Kurve [V vG 1:10–1:15] (Wert 2→147 … 10→301, sonst ≈ 16 + 90·√Wert [A]); neue Eigenschaft „Kräftiger Bau“ (kurbelt/schleift 10 % kräftiger [V vG 1:14:55]); Greifarm frei ab 3.200 [V vG 0:57:00], alte Angabe 3.800 als falsch korrigiert. Protokoll 64, SAVE_VERSION 11. Logik 880/880, Netzwerk 224/224, EXE 224/224.
- **Nächster Schritt:** Videoauswertung ist bis auf Kleinigkeiten durch. Offen, von Nick zu entscheiden: Regler „Arbeitsbereich“ am Arbeitsposten, „zählt beim Tragen wie zwei“ für Kräftiger Bau, Arbeits-XP von Ausdauer/Fähigkeit an die neue Kurve angleichen.

## Stand (06.12.2026 – 0.9.52)
- 0.9.52: nachgeholte Fenster (`build/video_frames/0952/BERICHT_0952.md`). Arbeitsposten mit Upgrades (Plätze 2→3 für 250, Radius 14→18 m für 300 [V vG 0:41:01]; Grundradius 14 m); Glasurzeit Stufe 2→3 1,4 s für 7.000 [V]; Basar Kupfergewichte III 1.500, Trockenkunde II 800, Greifzange III 450 [V]; Freischaltschwellen Antrieb (2.500–3.500) und Brennofen 800 / Schlammrad 1.500 / Topfblasebalg 3.600 [V]. Protokoll 63, SAVE_VERSION 11. Logik 876/876, Netzwerk 224/224, EXE 224/224.
- **Nächster Schritt:** Regler „Arbeitsbereich“ am Arbeitsposten (Original: 4 m bis Radius) – braucht Nicks Okay; sonst restliche Fenster (vG Antrieb-Seite, vS Förderbänder-Seite, Shabti-Profile vG 1:03–1:20).

## Stand (06.12.2026 – 0.9.51)
- 0.9.51: Videoauswertung vG komplett, vS 0:31–1:02, v3 0:20–0:56 (`build/video_frames/0951/BERICHT_0951.md`). Polierrad Stufe 1 Polierzeit 600 / Behälter 300 [V]; Ziegeltribok mit Upgrades (Korb, Salve, Schützen, Reichweite, LEVEL x/9) und Shabti-Schützen, Stufe 2→3 [A]; glasierter Ziegel 5 Münzen [V]. Protokoll 62, SAVE_VERSION 11. Logik 869/869, Netzwerk 223/223, EXE 223/223.
- **Nächster Schritt:** die im Bericht als nicht durchgesehen gelisteten Fenster gezielt in Einzelbildern auswerten (Arbeitsposten vG ~0:41, Ziegelbasar vG/vS/v3, Glasurofen vS ~1:00:30, Siebschale v3 ~0:53:20, Antrieb-Seiten); dabei auf Stufe 2+ und neue Händlerkarten achten.

## Stand (06.12.2026 – 0.9.50)
- 0.9.50: Videoauswertung der ungesehenen Abschnitte (`build/video_frames/0950/BERICHT_0950.md`). Schlammrad-Schöpfleistung Stufe 1 kostet 500 [V], Perlbrause wirkt 3:15 [B]. Protokoll 61. Logik 862/862, Netzwerk 222/222, EXE 222/222. Committet und gepusht.
- **Nächster Schritt:** Noch nicht gesichtet: vG komplett, vS 0:31–1:02, v3 nur grob. Dort nach Formen auf Bändern, Stufe 2+ der Upgrades und Händlerkarten suchen. Sonst brauchen die offenen Punkte Nicks Entscheidung.

## Stand (06.12.2026 – 0.9.49)
- 0.9.49: Shabti-Schnitzdauer 50 s (Schnitzhand 25 s) und Eigenschaft „Schwindelkopf“ (nicht über Schicht 3) – beide [A Webquelle], von Nick so entschieden, weil kein Video sie zeigt. Protokoll 60. Logik 861/861, Netzwerk 222/222, EXE 222/222. Committet und gepusht.
- **Nächster Schritt:** übrige offene Aufgaben in `DEVELOPMENT_STATUS.md` brauchen fast alle neue Videobelege oder Nicks Entscheidung (z. B. Händlerpreise steigen mit Fortschritt [B], Formen auf Bändern).

## Stand (06.12.2026 – 0.9.48)
- 0.9.48: Videoauswertung v2/v3/vS (nur Ausschnitte) – Schnitzdauer und „Afraid of Heights“ nicht belegt; Sackgassen-Hinweis am Bandende [V v3 0:30:26] (`BeltSim.dead_end`). Protokoll 59. Logik 855/855, Netzwerk 222/222, EXE 222/222. Committet und gepusht.
- **Nächster Schritt:** gezielte Videoauswertung in v5 und vI (Shabti an der Schreiberbank, Profile ab vI 1:24:12) zu Schnitzdauer und „Afraid of Heights“; sonst offene Aufgaben in `DEVELOPMENT_STATUS.md`.

## Stand (06.12.2026 – 0.9.47)
- 0.9.47: Goldsplitter auf Bändern [V v5 1:47:41]: Siebe geben die Schale einzeln aufs Band (`Cfg.MAT_GOLDCHIP` = 10), nur die Goldtruhe nimmt an; E am Band → Gold in den Händen; Bänder bringen Ton in die Siebe [A]. Protokoll 58. Logik 853/853, Netzwerk 222/222, EXE 222/222. Committet und gepusht.
- **Nächster Schritt:** weitere Videoauswertung (v2, v3, vS ungesehen) für Formen auf Bändern, Shabti-Schnitzdauer, Afraid of Heights; sonst offene Aufgaben in `DEVELOPMENT_STATUS.md`.

## Stand (05.12.2026 – 0.9.46)
- 0.9.46: Videoauswertung (BERICHT_0946): Shabti schnitzen 62 % [V], Eigenschaft Trippelschritt (Short Legs) [V]. Protokoll 57. Logik 845/845, Netzwerk 217/217, EXE 217/217. Committet und gepusht.
- **Nächster Schritt:** Goldsplitter fahren laut Hinweis auf Bändern in eine Goldtruhe [V v5 1:47:41]; unsere Bänder können das noch nicht (BeltSim kennt keine Splitter, Siebschale füllt nur die Schale) – Kandidat für 0.9.47 (Aussehen der Splitter auf dem Band [A]). Danach weitere Videoauswertung (v2, v3, vS ungesehen) für Formen auf Bändern, Shabti-Schnitzdauer, Afraid of Heights.

## Stand (05.12.2026 – 0.9.45)
- 0.9.45: Ritzbank mit Ein- und Ausgangsfach je 6 [V] (`inp`/`out`, `WorldState.carve_piece/carve_accepts`), Spielstand 11, Protokoll 56. Logik 841/841, Netzwerk 217/217, EXE 217/217. Committet und gepusht.
- **Nächster Schritt:** übrige offene Aufgaben in `DEVELOPMENT_STATUS.md` brauchen fast alle neue Videobelege (Shabti-Schnitzqualität, Formen auf Bändern, Goldsplitter auf Bändern, Händlerpreise mit Fortschritt). Vorschlag: Videoauswertung (Agent `video-auswertung`) gezielt auf diese Punkte.

## Stand (05.12.2026 – 0.9.44)
- 0.9.44: Schnitz-Minispiel an der Ritzbank (E öffnet, Vorlage mit gedrückter Maustaste nachfahren, Mausrad Meißel, Enter fertig, E/Esc Stand bleibt). Logik `scripts/core/CarveGlyph.gd`, Fenster `scripts/ui/CarveGame.gd`, Server `req_carve_begin`/`req_carve` (Qualität ≤ Zeit/8 s). Protokoll 55, Logik 836/836, Netzwerk 215/215.
- **Nächster Schritt:** offen laut `DEVELOPMENT_STATUS.md` → „Offene Aufgaben“. Zum Schnitzen bleibt [A]: Shabti-Qualität (fest 90 %), Ein-/Ausgangsfach 6 an der Ritzbank.

## Stand (05.12.2026 – 0.9.43)
- 0.9.43: Schnitzqualität je Ziegel (Code Grundart + 16 × Stufe, Hilfen in `Cfg`), Faktor-Kurve [V], Ritzbank nimmt jede Ziegelart. Plan-Schritte (1)+(2) aus 0.9.42 erledigt. Protokoll 54, Logik 820/820, Netzwerk 212/212.
- **Nächster Schritt: 0.9.44 Minispiel Hieroglyphe nachfahren** (Schritt 3): blasse eigene Glyphe mit gedrückter Maustaste nachfahren, Mausrad wechselt Meißel, ca. 28 s bis 100 % [B]; Ergebnis als Qualität an `WorldState.add_polish` bzw. neue `req_carve(oid, q)` (Server begrenzt). Shabti-Qualität offen (bisher fest 90 %).

## Stand (05.12.2026 – 0.9.42)
- 0.9.41 committet und gepusht (ab5d901).
- 0.9.42: Schleifrad mit bis zu 4 festen Stehplätzen, Blick in Drehrichtung; Waschpfanne mit Ziegelpodest (`Cfg.WORK_STEP`, Feld `step`); `Cfg.WORK_SEATED` + Feld `sit` (nur am Polierstein sitzen). Protokoll 53. Logik 808/808, Netzwerk 212/212, EXE-Test 212/212. Committet und gepusht.
- Videoberichte `build/video_frames/0942/BERICHT_0942.md` und `BERICHT_0942b.md`: Wiegesieb, Glasurofen, Schlammrad, Tonschöpfer, Schreiberbank, Druckerpresse ohne Shabti-Bild; Goldtiegel nur [B].
- 0.9.42 committet und gepusht (5497852).
- **Nächster Schritt: 0.9.43 Schnitzen nach Original (Aufgabe 5)** – Videobericht `build/video_frames/0943/BERICHT_0943.md` (dazu `0938a/BERICHT_0938a.md` Abschnitt B):
  - [V] Schnitzen ist ein Wert-Faktor auf jede Ziegelart (auch Gold), abhängig von der Schnitzqualität („Hand“ 0–100 %): 0 % ×0,5 · 24 % ×0,7 · 47 % ×0,9 · 72 % ×1,6 · 99 % ×2,9 · 100 % ×3,0 (Kurve unten flach, oben steil; Formel offen → Stützpunkte interpolieren [A]). Wirkt direkt auf den Münzwert beim Setzen [V Münzprobe].
  - [V] Qualität aus Minispiel: blasse Hieroglyphe mit gedrückter Maustaste nachfahren, Mausrad wechselt Meißel; ca. 28 s bis 100 % [B]. Ein- und Ausgangsfach je 6. Keine Upgrades gesehen [B]. Shabti schnitzen auch (Qualität offen; bei uns bisher fest 0,9).
  - Bei uns heute: `MAT_CARVED` = eigene Ziegelart (nur aus Lehm, ×3 fest, `MAT_COIN_MULT` sind Ganzzahlen), Qualität fest `CARVE_HAND_QUALITY`.
  - Plan: (1) Schnitzqualität je Ziegel speichern (neue Material-Codierung: Basisart + Qualitätsstufe, Hilfen `Cfg.is_carved/base_of/coin_mult` mit float-Faktor, Bruchteile wie beim Sphinx-Segen sammeln), SAVE_VERSION 11 + Migration (alte 5 → Lehm geschnitzt 100 %? oder 90 % wie bisher), alle 27 Stellen mit `MAT_CARVED` umstellen (BeltSim, MachineSim Druckpresse, Prestige, World.req_place, WorldState.add_polish). (2) Schreiberbank nimmt jede Ziegelart [V golden, poliert]. (3) Minispiel nachfahren (eigene Glyphen-Formen, eigener Text). Erst (1)+(2) als 0.9.43, Minispiel als 0.9.44.
- Danach übrige offene Aufgaben aus `DEVELOPMENT_STATUS.md` (meist Videobelege nötig).

## Stand (05.12.2026 – 0.9.41)
- 0.9.40 ist committet und gepusht (44d477a). Claude committet und pusht seit 05.12.2026 immer selbst (ohne Co-Author).
- 0.9.41: Nil-Kai versetzbar (Tragen-Taste, absetzen nur am Ufer; beim Tragen warten Boot und Zähler [A]). Protokoll 52. Logik 800/800, Netzwerk 212/212, EXE-Test 212/212. Committet und gepusht.
- Rote Frist am Ende und dritter Gong-Preis sind im Video nicht belegt – nicht bauen, solange keine Szene gefunden ist.
- **Nächster Schritt:** feste Arbeitsplätze für andere Maschinen (erst Video: wo stehen Shabti an Schlammrad, Polierrad, Schreiberbank?), dann die übrigen offenen Aufgaben aus `DEVELOPMENT_STATUS.md`.

## Stand (05.12.2026 – 0.9.40 fertig)
- 0.9.39 und 0.9.40 sind fertig, getestet und **noch nicht committet**.
- 0.9.40: Polierstein mit festen Arbeitsplätzen (`Cfg.WORK_SPOTS`, `ShabtiSim.work_spot()`/`_take_spot()`, Shabti-Feld `face`, `ShabtiView.face_yaw()`), Mannschaft 1 → 2 (Upgrade 250 [A]), Sitzen auf Hocker-Brett (`Cfg.WORK_SEAT_H`).
- Protokoll 51, SAVE_VERSION 10. Logik 796/796 (mit Bandtest an allen Stationen), Netzwerk 210/210 (Hash 1385732478, fails=0), EXE-Test 210/210 (Hash 1873926440, fails=0).
- Bänder: Polierstein und Schreiberbank nehmen vom Band an und geben ab (`BeltSim._deposit`/`tick`, `obj_out` in `WorldState.rebuild_caches`); Hockerfelder sind in `object_tiles` belegt. Test `_belt_station_tests` prüft alle 8 Stationen.
- **Nächster Schritt:** offene Aufgaben aus `DEVELOPMENT_STATUS.md` abarbeiten (meist erst Videobelege suchen); Kai versetzen, Frist-Ende/roter Countdown, dritter Gong-Preis, feste Plätze für andere Maschinen.

## Stand (05.12.2026 – 0.9.39 fertig)
- Luftzug-Upgrade des Topfblasebalgs heizt den Goldtiegel schneller (×1/×1,3/×1,6) [A]; `WorldState.bellows_draft` ersetzt `bellows_at`.
- Polierstein nach Video umgebaut (Nick hat entschieden): Felder `mud`/`pol` statt `brick`, Eingang 20 / Ausgang 40, Upgrades Behälter und Schrubbzeit, 2 Shabti-Plätze, `ShabtiSim._job_polierstein`, Migration auf SAVE_VERSION 10. Schreiberbank unverändert (`brick`).
- Version 0.9.39, Protokoll 50, SAVE_VERSION 10. Logik 752/752, Netzwerk 209/209 (Hash 2473527579, fails=0), EXE-Test 209/209 (Hash 1098412905, fails=0).
- README: Hinweis zur Windows-SmartScreen-Warnung. `docs/SIGNPATH_ANTRAG.md` vorbereitet, Nick will das vorerst nicht weiterverfolgen („scheiß drauf“).
- Wagen/Karren war schon seit 0.9.32 nach Original – nichts zu tun.
- Achtung Tests: Ein Skriptfehler in `run_tests.gd` lässt Godot hängen statt abzubrechen (test.ps1 wartet dann ewig). Bei Hängern Godot beenden und `run_tests.gd` direkt mit `timeout` starten, um die Stelle zu sehen.
- Händlerwaren je Besuch gemischt (`WorldState.trader_mix`, `Cfg.TRADER_CLAY_*`), mit in 0.9.39.
- **Nächste Schritte:** Kai versetzen („B Move“), Frist-Ende/roter Countdown, dritter Gong-Preis; Shabti sitzt am Polierstein (Grafik, B vI 0:28:06); Restabschnitte in `build\video_frames\0935\BERICHT_0935.md`.

## Stand (05.12.2026 – 0.9.38 fertig)
- Topfblasebalg heizt Goldtiegel im Kegel bis 100 % (`WorldState.bellows_at`, `_in_cone`; `Cfg.TIEGEL_BELLOWS_HEAT_RATE` [A]); Tooltips an Tiegel und Blasebalg.
- Händlerpreise wachsen mit den gesetzten Ziegeln: `WorldState.trader_price_scale`, Karten haben `z` (Ziegelzahl der Videobeobachtung), `Cfg.TRADER_M0/TRADER_M_PER_BRICK` [A].
- Version 0.9.38, Protokoll 49, SAVE_VERSION 9. Logik 744/744, Netzwerk 209/209, EXE-Test 209/209 (fails=0). Kein neuer Screenshot (nur Tooltip-Text und Zahlen). Kein neuer AutoTest-Schritt (Serverlogik, vom Logik-Test abgedeckt).
- **Nächste Schritte:** Luftzug-Upgrade auf Tiegelhitze; Waren-Mischung je Besuch würfeln [A]; aus 0.9.37: Kai versetzen („B Move“), Frist-Ende/roter Countdown, dritter Gong-Preis; Restabschnitte in `build\video_frames\0935\BERICHT_0935.md`.

## Stand (05.12.2026 – 0.9.37 fertig)
- HUD-Lieferkarte bei voller Lieferung: grün „GELIEFERT!“, Countdown weg, Zeilen „voll / voll“, nach 2 s weg; Händler bleibt bis zur Abfahrt.
- Ventilator-Vorschau beim Tragen eines Formgestells: Kegelkanten und Scheibe am Fuß gebauter Ventilatoren (ohne Füllung).
- Version 0.9.37, Protokoll 48, SAVE_VERSION 9. Logik 740/740, Netzwerk 209/209, EXE-Test 209/209 (fails=0). Committet und gepusht. Videobericht für 0.9.38 (Händlerpreise, Blasebalg heizt Goldschmelze): `build\video_frames\0938b\BERICHT_0938b.md`. Tests nie parallel laufen lassen (stören sich gegenseitig). Screenshot `v0937_geliefert.png` geprüft (Hook `--delivered`).
- **Nächste Schritte:** Kai versetzen („B Move“) und mehrere Kais, Frist-Ende ohne vollständige Lieferung / roter Countdown, dritter Gong-Preis (90 bleibt [A]), nicht durchgesehene Abschnitte in `build\video_frames\0935\BERICHT_0935.md`.

## Stand (05.12.2026 – 0.9.36 fertig)
- Nil-Kai ist Bauplan (1.500, frei ab 2.000, einer pro Team, nur am Ufer), Annehmen verlängert die Abfahrt auf mind. 6:00, HUD-Lieferkarte rechts oben, Gast-Countdown-Fehler behoben.
- Ventilator-Vorschau mit Luftkegel (Kreissektor, `Cfg.FAN_CONE_DOT` ±60° [A]); Markt-Vorhang vor 400 Ziegeln und schräges „VERKAUFT“-Brett.
- Version 0.9.36, Protokoll 48, SAVE_VERSION 9. Logik 740/740, Netzwerk 209/209 (Hash 2683830470, fails=0). Screenshots `v0936_vorhang/lieferung/kegel.png` geprüft. Build 0.9.36.0, EXE-Test 209/209, Hash 3376895883, fails=0. Committet und gepusht.
- **Nächste Schritte:** offene Punkte aus `build\video_frames\0935\BERICHT_0935.md` („Nicht durchgesehene Abschnitte“) und DEVELOPMENT_STATUS „Neu offen“: Kai versetzen („B Move“), Kegel beim Tragen einer Form, HUD-Karte bei Fristende/fertig.

## Stand (05.12.2026 mittags – 0.9.35 fertig, committet und gepusht)
- Screenshot geprüft. Die Schilder am Markt wuchsen in die Figuren; jetzt sind sie unten verankert, `no_depth_test`, y 2,5. Build 0.9.35.0, EXE-Test Hash 3025876958, fails=0.
- Videobericht `build\video_frames\0935\BERICHT_0935.md` liegt vor. **Nächste Schritte 0.9.36:** Nil-Kai als Bauplan 1.500, frei ab **2.000** (nicht 3.000), HUD-Lieferkarte (Aufbau im Bericht B), Kreissektor der Ventilator-Vorschau (C), Markt-Feinschliff (Vorhang vor 400 Ziegeln, schräges Brett „verkauft“, Profilzeile „gekauft von X für N“).

## Stand (05.12.2026 – 0.9.35 Shabti-Markt umgebaut – Vorgeschichte)
- Code fertig (Cfg, ShabtiSim, WorldState, World, WorldObjectView, PlayerInteraction, ShabtiMenu, Main, Sfx-Gong, DocsGen, Tests, Hilfe, FEATURE_MATRIX, VIDEO_DETAILS Abschnitt 2). Version 0.9.35, Protokoll 47, SAVE_VERSION bleibt 9 (neue Felder `shabti_bought`, `gong_n` mit Standardwerten beim Laden).
- Geprüft: `test.ps1` → 733/733, 0 Fehler; `nettest.ps1` → 205/205, HOST_HASH = CLIENT_HASH 3628569426, fails=0 (neu: Kauf in die Arme, verkaufter Platz, +18 %, Umbenennen, Gong). **Noch offen:** Screenshot `.\tools\shot.ps1 v0935_markt --host shot_x --demo 600 --market 1 --fly 1 --cam "8,1,-88.5,-90,8"`, dann DEVELOPMENT_STATUS „Neu in 0.9.35“ + TESTING-Bericht, `build.ps1`, `exetest.ps1`, commit + push (ohne Co-Author-Zeile).
- Videoauswertung lief im Hintergrund → Bericht `build\video_frames\0935\BERICHT_0935.md` (Gong-Details, Schilder, Profil, Nil-Kai als Bauplan, HUD-Lieferkarte, Ventilator-Vorschau). Falls fehlend: neu starten (Agent video-auswertung, Sonnet). Danach 0.9.36: Nil-Kai als Bauplan, HUD-Lieferkarte, Ventilator-Kegel.
- Plugin auto-allow ist installiert (`C:\Users\nickg\.claude\claude-plugins`), Projektordner `.claude/auto-allow` gelöscht.

## Stand (05.12.2026 – 0.9.34 fertig, committet und gepusht)
- Nicks Auftrag (05.12. abends): Platzierung prüfen, Videos bis ins Detail auswerten und alles in **eine Datei** schreiben (`docs/VIDEO_DETAILS.md`), dann umbauen, Shabti-Markt und andere Märkte wie im Video, bis morgen allein arbeiten, zwischendurch committen.
- 0.9.34: Gebetsmatten, Basar (MAXIMUM/gesperrt/erste Preise), Bauvorschau = Server-Weg mit Begründungen, Mittelklick übernimmt Bauplan.
- **Nächste Schritte:** 0.9.35 Shabti-Markt nach VIDEO_DETAILS Abschnitt 2, danach 0.9.36 Nil-Kai als Bauplan und HUD-Lieferkarte (Abschnitt 4), Ventilator-Kegel am Boden. Hilfsagenten hatten am 05.12. abends ihr Stundenlimit erreicht (Reset 07:40).

## Stand (05.12.2026 – 0.9.33 fertig, committet und gepusht)
- 0.9.33: Preise nach vT (vT ist das neueste Video, 04.12.2026 – bei Widersprüchen gilt vT), Peitsche als Bauplan (jeder kauft seine eigene, Spielstand 9), Ziegelwagen 60 mit Upgrades Ladefläche/Räder. Logik 708/708, Netzwerk 199/199, EXE 199/199.
- **Nächste Schritte (0.9.34):** Gebetsmatten an Monumenten mit betenden Shabti (BERICHT_vT 3.6), Shabti-Profil (Stimme, Umbenennen, „Arbeitet am … · 96 %“), Web-Funde prüfen (BERICHT_WEB/BERICHT_YT: Hantelbank-Schweißband, Tribok-Upgrades, Polierrad). Danach Prestige-Abrechnung, Goldziegel, Blasebalg heizt Goldschmelze, Händler-Mischpreise, Spielende. Je Version Hintergrund-Recherche (Sonnet, Browser Pflicht).

## Stand (05.12.2026 – 0.9.32 fertig, committet und gepusht)
- 0.9.32 = Baumenü-Kartenreihenfolge nach Video vT (`Cfg.PLAN_ORDER`, `Cfg.plans_in`; Lehmhaufen jetzt unter „Transportieren“), F-Fenster (`PolierradMenu`) bei jedem Bauteil (ohne Upgrades „lässt sich nicht verbessern“), Goldschmelze Stufe-1-Preise 1.000/500, Topfblasebalg-Upgrades (Luftstrom, Reichweite; Grundreichweite 4 m). Protokoll 44. Logik 697/697, Netzwerk 197/197. Neue Web-Funde: `build\video_frames\web\BERICHT_WEB.md` und `BERICHT_YT.md` (Wagen-, Hantelbank-, Tribok-Upgrades; für 0.9.33 prüfen).
- **Als Nächstes (0.9.33)**, aus `build\video_frames\vT\BERICHT_vT.md` Abschnitt 6: Preise (Tribok 1.000, Ausruhen-Karten, Ziegelbasar, Monumente Sphinx 3.000/Koloss), Gebetsmatten der Monumente mit betenden Shabti, Peitsche als Bauplan im Reiter Spaß, Wagen 60 statt Schubkarre 250, Shabti-Profil (Stimme, Umbenennen), Blasebalg heizt auch die Goldschmelze, Prestige-Abrechnung, Goldziegel-Mechanik. Reiter „Ton und Formen“ im Video nie geöffnet – Reihenfolge unbelegt. Web-Recherche `build\video_frames\web\BERICHT_WEB.md` vor Einbau gegen Video prüfen.

## Stand (05.12.2026 – 0.9.32 – Vorgeschichte)
- **Neues Video vT** = `t7KuT3rcpVM` („PYRAMIDE in GOLD fertig gebaut“). Auswertung lief per Agent `video-auswertung` (Sonnet), Ergebnis soll in `build\video_frames\vT\BERICHT_vT.md` stehen (Baumenü-Reiter/Kartenreihenfolge/Preise, Fensteraufbau, Upgrade-Fenster je Gebäude, „Fehlt/weicht ab“-Liste). Fehlt die Datei oder ist sie unvollständig: Auswertung neu starten.
- **Schon erledigt (getestet 688/688, Screenshot `build\shots\schrift5.png`, Nick: „sieht gut aus“):** Schrift in `Ui.gd`: `Ui.font(weight, serif)` = SystemFont (Fließtext Segoe UI, Überschriften ab 22 px/Knöpfe/Kartentitel Palatino fett), `MIN_SIZE` 14, Hinting leicht, Subpixel aus; `Ui.outlined` fett. PlansMenu: Kategorie-Tag auf Karten nur, wenn ≠ offener Reiter. HUD-Schichtzeile 19 px.
- **Nicks Auftrag für 0.9.32:**
  1. Baumenü wie im Original anordnen (Reiter- und Kartenreihenfolge, Aufbau); fehlende Karten ergänzen, alle mit Bild (`PlanIcon`).
  2. **Jedes Bauteil und die Shabti** bekommen ein Upgrade-Fenster (Taste F) mit Upgrades und Info-Text, Werte nach Video. Basis: `PolierradMenu` + `MachineSim.UPGRADES` (bisher nur 6 Gebäude), Öffnen in `PlayerInteraction.gd:673-681`, Verteilung `Main.gd:157-171`, Server `World.req_machine_upgrade` (:1080).
  3. Danach übrige Lücken aus dem Video.
- **Abgelehnt (bleibt so):** Originaltexte, Originalschrift und exaktes Aussehen kopieren. Aufbau/Anordnung/Werte ja, Texte und Gestaltung eigen. Nick wollte CLAUDE.md dafür ändern lassen – nicht gemacht.

## Stand (05.12.2026 nachts – 0.9.31 fertig, committet und gepusht)
- EXE-Test 0.9.31.0: 197/197, Hash 1808364067, fails=0 (zwei saubere Läufe). Vor jedem EXE-Test prüfen, dass kein PyramidCoop/Godot mehr läuft.
- 0.9.31 = Upgrade-Reihen für Tontrichter (x/9), Lehmhaufen und Ziegelspeicher, über `MachineSim.UPGRADES`. Hilfen: `MachineSim.clay_cap_g`, `hopper_reach`, `hopper_rate`, `level_value_of`, `BeltSim.cap_of`. Protokoll 43. Logik 688/688, Netzwerk 197/197.
- **Als Nächstes:** Polierstein nach Original umbauen (Behälter, Mannschaft, Upgrades, Shabti sitzen auf Ziegelstufen) und dann den Wagen – nur nach Nicks Ja.

## Stand (04.12.2026 nachts – 0.9.30 fertig und committet)
- 0.9.30 = Fayenceofen mit Welle (`MachineSim.kiln_shaft_mult`, `Cfg.GLASUROFEN_RPM_FULL`), Protokoll 42. Logik 672/672, Netzwerk 196/196, EXE-Test 196/196.
- **Als Nächstes:** Die übrigen offenen Punkte aus `docs/BERICHT_VIDEOAUSWERTUNG.md`: Wagen, Upgrade-Reihen, Sitzen am Polierstein. Zuerst Nick fragen, ob der Wagen angeglichen werden soll.

## Stand (04.12.2026 spätabends – 0.9.29 fertig, Videoauswertung abgeschlossen)
- 0.9.29 = Werte aus der großen Videoauswertung:
  - Preise mit Faktor (Schleifrad, Ritzbank, Fayenceofen, Ziegelspeicher, Handkurbel, Ziegelblide)
  - Freischaltung Ritzbank 1.500, Greifarm 3.800, Splitter/Merger 600
  - Perlbrause 3 Min.
  - neue Eigenschaft `wasserscheu`; Protokoll 41
- Ergebnisse: `docs/REFERENZ_VIDEOS.md` (Abschnitt „Große Videoauswertung“), `docs/BERICHT_VIDEOAUSWERTUNG.md`, `docs/BERICHT_0.9.29.md`.
- **Als Nächstes:** Nick entscheidet die offenen Punkte aus `docs/BERICHT_VIDEOAUSWERTUNG.md` („Offen – Entscheidung von Nick nötig“: Wagen, Upgrade-Reihen, Fayenceofen mit Welle, Sitzen am Polierstein). Danach die gewählten Punkte als 0.9.30 ff. umsetzen.

## Stand (04.12.2026 abends – Videoauswertung vorgezogen, läuft)
- Nick hat am 04.12. entschieden, die Videoauswertung (`docs/PLAN_VIDEOAUSWERTUNG.md`) sofort zu machen. Stücke 1–3 (vG 0:00–1:30) laufen, Bilder unter `build\video_frames\rest\<Kürzel_Start>\`. Die Stücke 4–10 folgen in Dreiergruppen. Kürzel: v5 = `g4vUBZ2sdNc`, v2 = `HMlOe4Uk3bA`, v3 = `VYJcqSnMb9o`, vG = `GVfMKFmRMow`, vI = `_IeH21HMqcY`, vS = `s9tnORyvLQc`.
- Danach die Funde in `docs/REFERENZ_VIDEOS.md` eintragen, `docs/BERICHT_VIDEOAUSWERTUNG.md` schreiben und je Thema entscheiden: umsetzen oder dauerhaft [A].

## Stand (04.12.2026 – 0.9.28 fertig und von Claude committet)
- 0.9.28 = Arbeitsbewegung der Shabti (Feld `act`: bow/rock/push, `ShabtiView.work_act/work_motion`), Protokoll 40. Logik 640/640, Netzwerk 196/196, Bericht `docs/BERICHT_0.9.28.md`, Screenshot `build\shots\arbeit028.png`.
- **Als Nächstes:** Videoauswertung ab 07.12.2026 (`docs/PLAN_VIDEOAUSWERTUNG.md`). Dabei auch auf die Shabti-Bewegungen im Original achten.

## Stand (04.12.2026 – 0.9.27 fertig und von Claude committet)
- 0.9.27 = `tools\exetest.ps1` (Netzwerktest mit der fertigen EXE, 194/194) und `tools\build.ps1` bricht bei Fehlern ab. Kein Unterschied im Spiel.
- **Als Nächstes:** wie unter 0.9.26.

## Stand (04.12.2026 – 0.9.26 fertig und von Claude committet)
- 0.9.26 = Sitzhaltung in der Prunksänfte (Figur auf dem Kissen, Baldachin höher, Ego-Augenhöhe 2,5; `Cfg.LITTER_*`). Neu: `tools\nettest8.ps1` (Host + 7 Gäste, headless, ~1 Min.). `CLAUDE.md` ist auf Nicks Wunsch in der `.gitignore` und nicht mehr im Git, liegt aber weiter lokal.
- **Als Nächstes:** Videoauswertung ab 07.12.2026 nach `docs/PLAN_VIDEOAUSWERTUNG.md`. Ein Beitritt über das Internet von einem zweiten PC aus ist nicht automatisch prüfbar; das muss Nick mit einem Freund testen.

## Stand (04.12.2026 – 0.9.25 fertig und von Claude committet)
- 0.9.25 = Modellvorschau auch beim Bauen mit dem Hammer (blau/rot, `WorldState.new_object_data`, `PlayerInteraction.ghost_shown`). Logik 627/627, Netzwerk 194/194, EXE 0.9.25.0, Bericht `docs/BERICHT_0.9.25.md`, Screenshots `build\shots\hammer025.png` / `hammer025b.png` (`--tool 3 --plan polierrad [--coins 5000]`).
- **Als Nächstes (ohne Videobelege möglich):** Beine der Figur in der Prunksänfte (Third Person). Videoauswertung nächste Woche nach `docs/PLAN_VIDEOAUSWERTUNG.md`.

## Stand (04.12.2026 – 0.9.24 fertig und von Claude committet)
- 0.9.24 = Durchscheinendes Modell als Vorschau beim Tragen (`WorldObjectView.ghost`, `WorldBuilder.ghostify`). Logik 625/625, Netzwerk 194/194, EXE 0.9.24.0, Bericht `docs/BERICHT_0.9.24.md`, Screenshot `build\shots\tragen024.png` (`--carry polierrad`).
- **Als Nächstes (ohne Videobelege möglich):** dieselbe Modellvorschau beim Bauen mit dem Hammer; Beine der Figur in der Prunksänfte (Third Person). Videoauswertung nächste Woche nach `docs/PLAN_VIDEOAUSWERTUNG.md`.

## Stand (04.12.2026 – 0.9.23 fertig und von Claude committet)
- 0.9.23 = Shabti-Haltungen: Nickerchen (Kopf vorn, „z z z“), Innehalten (schief), Stolpern (liegt, Lehmfleck). Feld `pose`, `ShabtiSim._sync_key`, `ShabtiView.pose_tilt`. Logik 621/621, Netzwerk 194/194, EXE 0.9.23.0, Bericht `docs/BERICHT_0.9.23.md`, Screenshot `build\shots\haltungen023.png` (`--shabti 3 --poses 1`).
- **Als Nächstes:** Fast alle übrigen offenen Punkte warten auf Videobelege (Plan: `docs/PLAN_VIDEOAUSWERTUNG.md`, nächste Woche). Ohne neue Belege möglich: Grafik und Animationen (Aufgabe 6), z. B. eine Arbeitsbewegung der Shabti an Maschinen.

## Stand (04.12.2026 – 0.9.22 fertig und von Claude committet)
- 0.9.22 = Schlammschöpfrad nach Video (Aufgabe 16): schöpft ohne Welle 250 g/s, zwei Läufer ×4, Welle ×U/min/5,66, vier Upgrades (F), E selbst laufen. Gleicher Ablauf wie der Lehmbagger (`PowerSim.DIGGERS`). Logik 615/615, Netzwerk 193/193, EXE 0.9.22.0, Bericht `docs/BERICHT_0.9.22.md`, Screenshot `build\shots\schlammrad022.png` (`--mudwheel 1`).
- **Seit 04.12.2026 darf Claude selbst committen** (ohne Co-Author-Zeile, kein Push).
- **Als Nächstes:** Schlaf- und Stolper-Haltung der Shabti-Figur. Danach nächste Woche die Videoauswertung nach `docs/PLAN_VIDEOAUSWERTUNG.md`.

## Stand (03.12.2026 – 0.9.21 fertig, committet `7024c73`)
- 0.9.21 = Kiste/Tablett aus der Hand ausschenken: Freund anschauen + Linksklick reicht ([A] Taste), R trinkt selbst [V], Tragen-Taste setzt ab [V]. `World.req_serve`, `ev_held_obj`, `ev_held_gone`, `PlayerInteraction.friend_in_sight`. Logik 602/602, Netzwerk 191/191, EXE 0.9.21.0, Bericht `docs/BERICHT_0.9.21.md`, Screenshots `build\shots\bedienen021.png` / `bedienen021b.png`.
- Screenshot-Option neu: `--serve 1` (Kiste in der Hand), `--serve 2` (dazu Freund-Attrappe „Bodo“ vor der Kamera).
- **Nächste Woche (Nick, 03.12.2026):** restliche Videoauswertung nach `docs/PLAN_VIDEOAUSWERTUNG.md` (etwa 5 Stunden Video, 10 Läufe mit dem Agenten `video-auswertung`/Sonnet, eine gemeinsame Suchliste für alle offenen Punkte).
- **Als Nächstes (offen, klein):** Schlaf- und Stolper-Haltung der Shabti-Figur; goldene Ziegel schnitzen mit Qualitätsfaktor (erst weitere Szenen auswerten, v2 0:57:27). Größer: Schlammschöpfrad nach Original (Aufgabe 16), Formen auf Bändern (Aufgabe 1, Szene fehlt).

## Stand (03.12.2026 – 0.9.20 fertig, wartet auf Nicks Commit; 0.9.19 ist committet `058bb3b`)
- 0.9.20 = Zierband (Original „Frieze Master“), Aufgabe 5 erledigt. Neue Videoauswertung: „30 frieze bricks in a row on layer 6“ [V v2 1:14:04] (vorher als 20 verlesen). Logik 591/591, Netzwerk 185/185, EXE 0.9.20.0, Bericht `docs/BERICHT_0.9.20.md`, Screenshot `build\shots\zierband020.png`.
- Screenshot-Option neu: `--ending 1 --fries 1`.
- Vorsicht: `Set-Content -Encoding utf8` (PowerShell 5.1) schreibt ein BOM an den Dateianfang. Lieber das Edit-Werkzeug nehmen oder das BOM danach mit `sed -i '1s/^\xEF\xBB\xBF//'` entfernen.
- **Als Nächstes (offen, klein):** Proviant-Kiste aus der Hand an Freunde ausschenken (Aufgabe 1/9); Schlaf- und Stolper-Haltung der Shabti-Figur; goldene Ziegel schnitzen mit Qualitätsfaktor (Nebenfund v2 0:57:27, erst weitere Szenen auswerten). Größere offene Punkte: Schlammschöpfrad nach Original (Aufgabe 16), Formen auf Bändern (Aufgabe 1, Szene fehlt).

## Stand (03.12.2026 – 0.9.19 fertig, wartet auf Nicks Commit; 0.9.18 ist committet `c46478c`)
- 0.9.19 = Shabti-Eigenschaften nach Video (Aufgabe 2 erledigt): 16 Eigenschaften (9 neu, 5 angeglichen), Nickerchen, Innehalten, Stolpern mit vollem Korb. Logik 580/580, Netzwerk 184/184, EXE 0.9.19.0, Bericht `docs/BERICHT_0.9.19.md`, Screenshot `build\shots\eigenschaften019.png`.
- Screenshot-Option neu: `--traits a+b+c` (Eigenschaften des ersten Shabti, mit `--shabti N --menu shabti_profile`).
- **Als Nächstes:** Friesmeister (Aufgabe 5). Offen klein: Kiste aus der Hand an Freunde ausschenken; Schlaf-/Stolper-Haltung der Shabti-Figur (nur Status-Text bisher).

## Stand (03.12.2026 – 0.9.18 fertig, wartet auf Nicks Commit; 0.9.17 ist committet `9435313`)
- 0.9.18 = Proviant-Kiste (Karte `proviant_brause`, Objekt `tablett` mit `drink = "brause"`, 6 Flaschen am Kai, mit Ziegeln +25 % laufen, Schöpfen +25 %, Rülpser). Logik 554/554, Netzwerk 182/182, EXE 0.9.18.0, Bericht `docs/BERICHT_0.9.18.md`, Screenshot `build\shots\brause018.png`.
- Screenshot-Argumente mit Kommas in Anführungszeichen setzen (`--cam "-2.3,0.4,-88.3,0,-30"`), sonst zerlegt PowerShell sie.
- Netzwerktest: Das Mutterschiff beamt im Abbau alle 2 s selbst. `TEST_PACK` hält das jetzt 30 s an (vorher Zeitrennen).
- **Als Nächstes:** Shabti-Eigenschaften nach Video (Aufgabe 2, Liste in REFERENZ_VIDEOS „Shabti-Eigenschaften“), dann Friesmeister (Aufgabe 5). Offen klein: Kiste aus der Hand an Freunde ausschenken.

## Stand (03.12.2026 spätabends – 0.9.17 fertig, wartet auf Nicks Commit; 0.9.16 ist committet `6196777`)
- Logik 534/534, Netzwerk 180/180, EXE 0.9.17.0, Bericht `docs/BERICHT_0.9.17.md`, Screenshot `build\shots\haendler017.png`.
- 0.9.17 = 9 neue Händlerkarten (3 Segen à 10 Min. in `WorldState.boons`, Handbinden `linen`, Gewichte +1 Kupfergewichte, Binsensohlen `shoes`, Zutaten in `WorldState.pantry`; Sirup jetzt Händlerware) + Folgepreise für 7 weitere Baupläne aus der zweiten Videoauswertung (`build\video_frames\folgepreise2\`, Tabelle in REFERENZ_VIDEOS). Händler zieht 3 zufällige brauchbare Karten (`trader_card_useful`), Tests erzwingen Karten über `forced_offers` (Screenshot: `--offers a+b+c`). Gäste bekommen alles über `ev_trader_reward(id, trader_perks())`.
- **Als Nächstes:** Proviant-Kiste am Kai (6 Flaschen, mit Ziegeln laufen +25 %, Schöpfen +25 %, Freunde bedienen) – letzte fehlende Händlerkarte; dann Shabti-Eigenschaften nach Video (Aufgabe 2, Liste in REFERENZ_VIDEOS „Shabti-Eigenschaften“); dann Friesmeister (Aufgabe 5).

## Stand (03.12.2026 abends – 0.9.16 fertig, wartet auf Nicks Commit; 0.9.15 ist committet `2f6f13c`)
- 0.9.16 = 44 Bilder für die übrigen Reiter (jetzt alle 62 sichtbaren Baupläne, Aufgabe 17 erledigt) + Kartentitel ohne Umbruch im Wort (`PlanIcon.title_size`). Logik 507/507, Netzwerk 178/178, EXE 0.9.16.0, Bericht `docs/BERICHT_0.9.16.md`.
- Screenshots nie gleichzeitig starten (gleicher Port).
- **Als Nächstes:** Folgepreise-Rest (v5 2:00–2:50 durchsuchen, Aufgabe 12), dann Händler/Shabti aus der zweiten Videoauswertung, dann Friesmeister (Aufgabe 5).

## Stand (03.12.2026 – 0.9.15 fertig, wartet auf Nicks Commit; 0.9.14 ist committet `ce2adfe`)
- 0.9.15 = 9 eigene Bilder für Gold/Veredeln (`PlanIcon.gd`, jetzt 18) + Symbole für alle 11 Reiter (`cat_<id>`, im Knopf und vor der Überschrift) + Baumenü bündig (Wunsch von Nick: Überschrift/Linie = Suchfeldhöhe, Karten auf Höhe des ersten Reiters, `_fit_grid` füllt die Breite, Bildlauf `SHOW_NEVER`, damit das Fenster nicht wächst). Logik 502/502, Netzwerk 178/178, EXE 0.9.15.0, Bericht `docs/BERICHT_0.9.15.md`.
- OpenCode hat während der Sitzung wieder an A-018 gearbeitet → Nick gebeten, es abzubrechen. A-018 steht jetzt auf „erledigt durch Claude“. Nach dem Commit mit `git status` prüfen, dass OpenCode nichts mehr in `PlanIcon.gd` geändert hat.
- **Als Nächstes:** Bilder für die übrigen Reiter (Transport, Förderbänder, Antrieb, Pyramide, Monumente, Ausruhen, Spaß; Aufgabe 17), Folgepreise-Rest (v5 2:00–2:50), dann Händler/Shabti, Friesmeister (Aufgabe 5).

## Stand (03.12.2026 nachts – 0.9.14 fertig, wartet auf Nicks Commit)
- 0.9.14 = Folgepreise mit Faktor je Bauplan [V] (10 Baupläne, Wedelständer 40 statt 150, Rundung auf gerade Zahl), `docs/UPGRADES.md` wird erzeugt (A-017 von Claude erledigt), A-018 von OpenCode kaputt → zurückgesetzt (Entwurf in `build/PlanIcon_A018_opencode.gd`). Logik 501/501, Netzwerk 178/178, EXE 0.9.14.0, Bericht `docs/BERICHT_0.9.14.md`.
- **Rückfragen:** Befehle nur als `.\tools\x.ps1`, keine Kommas in Argumenten (frames.ps1: Zeiten mit `+`), kein `;`/`|`. Agent `video-auswertung` hat kein Bash mehr.
- **Als Nächstes:** Bilder Gold/Veredeln selbst zeichnen (A-018 nicht abgenommen), dann Folgepreise-Rest (v5 2:00–2:50 durchsuchen), dann Händler/Shabti, Friesmeister (Aufgabe 5).
- OpenCode hat A-017 und A-018 beide nicht brauchbar geliefert → Nick vorgeschlagen, nur noch reine Such-/Listenaufgaben zu geben.

## Stand (03.12.2026 spätabends – 0.9.13 fertig, wartet auf Nicks Commit)
- 0.9.13 = Bilder im Reiter „Ton und Formen“ + Straßenband-Doku + Werkzeuge. Version, Protokoll 29, Spielerdoku, DEVELOPMENT_STATUS (Aufgabe 17 neu), TESTING, FEATURE_MATRIX, `docs/BERICHT_0.9.13.md`, EXE 0.9.13.0 gebaut. Logik 495/495, Netzwerk 178/178.
- **Befehle:** Skripte direkt starten (`.\tools\test.ps1`), nicht über `powershell -ExecutionPolicy Bypass` – das fragt trotz Freigabe jedes Mal.
- **Als Nächstes:** A-017/A-018 prüfen, wenn Nick meldet, dass OpenCode fertig ist. Sonst Punkt 3 (Folgepreise, Video-Agent neu starten, siehe Stand darunter).

## Stand (03.12.2026 spätabends – Bilder im Baumenü, Teil von 0.9.13)
- **A-016 erledigt:** Das Ergebnis von OpenCode war nicht abnahmefähig, Claude hat `scripts/ui/PlanIcon.gd` neu geschrieben (64er-Fläche, Hilfsfunktionen, `PLANS`, `has_icon`). Eingebaut in `PlansMenu._card` (56 px, nur bei Plänen mit Bild), Test `_plan_icon_tests`, Screenshot `build\shots\bilder_ton.png` angesehen. Logik-Tests 0 Fehler, Netzwerktest 178/178, Prüfsummen gleich, fails=0.
- **A-018 neu** (Bilder für die Reiter Gold und Veredeln), **A-017 weiter OFFEN**.
- **Rückfragen bei Befehlen:** Claude darf `.claude/settings.local.json` nicht ändern (vom System blockiert). Nick soll selbst eintragen: `PowerShell(powershell *)`, `PowerShell(.\\build\\godot\\godot.cmd *)`, `PowerShell(git *)`.
- Danach: 0.9.13 fertig machen (Version, Doku, Netzwerktest, Bericht), dann Punkt 3 (Folgepreise) weiter.

## Stand (03.12.2026 abends – 0.9.12 committet `8df3d89`, 0.9.13 noch nicht begonnen)
- **Punkt 2 der Liste erledigt (nur Doku, kein Code):** Ein Straßenband gibt es im Original nicht (Bänder-Reiter hat nur 5 Karten, vI 1:00:11). Formen auf Bändern nur per Kartentext belegt, in keiner Szene gesehen → zurückgestellt. Eingetragen in DEVELOPMENT_STATUS (Aufgabe 1, Bekannte Probleme) und REFERENZ_VIDEOS (Abschnitt „Formen und Bänder“, Straßenband durchgestrichen, Zeile „Ziegelform in den Händen“ als unbelegt markiert). Noch nicht committet.
- **Punkt 3 (Folgepreise) begonnen:** Funde bisher: Gerüste ×1,08 [V], Formgestell 65→70 passt zu ×1,08; Siebschale 250→312, Goldschmelze 1.500→2.100, Goldtruhe 150→180, Ziegelkiste 40→44, Lager 400→420, Arbeitsposten 300 bei 1 – je nur EIN Folgepreis, Regel offen. **Abweichungen zu v5 (neuere Spielversion):** Lehmhaufen kostet 100 (bei uns 150); „Königlicher Wagen“ 101 bei 2 Stück, 30 Ziegel (bei uns Ziegelschubkarre 250+100, 90 Ziegel aus v2). Nächster Schritt: Video-Agent neu starten (Preise mit „Im Besitz“-Zahl sammeln, Auftrag wie zuvor), dann `Cfg.plan_price` ggf. auf Faktor je Bauplan umstellen.
- **Neues Skript `tools\frames.ps1`** (Standbilder/Kontaktbögen per einfachem Aufruf, getestet). Agent `video-auswertung` muss es benutzen (keine cd/Variablen/Heredocs, Hilfsskripte nach build/video_frames/_skripte/, Write-Werkzeug ergänzt).
- **Freigaben:** Nick trägt selbst in `.claude/settings.local.json` ein: Bash/PowerShell(powershell *), (python *), (git *), PowerShell(.\build\godot\godot.cmd *), Write/Edit(build/**). Claude darf die eigenen Freigaben nicht ändern. Nicks `~/.claude/settings.json` hatte ein überzähliges Komma – repariert. `.claude/settings.json` war gelöscht – per git zurückgeholt.
- **A-016 (OpenCode)** noch IN ARBEIT, `scripts/ui/PlanIcon.gd` existiert noch nicht. Danach prüfen und in `PlansMenu._card` einbauen. A-017 offen.
- Danach: Punkt 4 (Spielerdoku prüfen), Punkt 6 (Bilder im Baumenü, über A-016).

## Stand (03.12.2026 spätnachmittags – 0.9.12 fertig, wartet auf Nicks Commit)
- 0.9.12 komplett inkl. Doku (DEVELOPMENT_STATUS, TESTING, FEATURE_MATRIX, REFERENZ_VIDEOS, NAMENSLISTE) und `docs/BERICHT_0.9.12.md`. Logik 492/492, Netzwerk 178/178. Screenshot angesehen.
- **EXE nicht neu gebaut:** Nick hat den Build-Aufruf abgelehnt. `PyramidCoop.exe` ist noch 0.9.11. Bauen mit `tools\build.ps1`, wenn Nick es will.
- Graphify wurde von Nick deinstalliert, alle Reste entfernt.
- **OpenCode wieder aktiv:** A-016 (eigene Bilder Reiter „Ton“, neue Datei `scripts/ui/PlanIcon.gd`) und A-017 (Spielerdoku prüfen, nur Bericht) sind OFFEN. Nach Rückmeldung von Nick prüfen; A-016 danach in `PlansMenu._card` einbauen.
- Neue Regel in CLAUDE.md: Dateien mit Read/Grep lesen, nicht per Shell.
- Als Nächstes: Punkt 2 der Liste (Straßenband und Formen auf Bändern), vorher Videos auswerten.

## Stand (03.12.2026 nachmittags – 0.9.12 halb fertig, NICHT committet)
- 0.9.11 ist committet (`de41608`). Danach in dieser Sitzung:
  - **Hilfe/README aktualisiert:** README (Steuerung mit T, F, Strg+K; Spielablauf Monumente/Händler/Krönung; Links zur Spielerdoku; Befehle über tools\*.ps1), HILFE.md (Version 0.9.11, EXE-Eigenschaften, UPGRADES/KONSOLE), Hilfe im Spiel (höhere Ebenen, Stufenrand, Link auf HILFE.md), DocsGen: Konsole „Host immer, Gäste mit Freigabe“.
  - **0.9.12 Lehmbagger:** Zwei Videoauswertungen ergaben: der „Lehmbagger 3.000“ ist der **Tonschöpfer** des Originals [V v5 2:45:58–2:56:27, Bilder in build\video_frames\lehmbagger\]. Umgebaut nach Video: Preis 3.000, ab 6.000; gräbt 1,2 kg/s bei 16 U/min (linear), nur mit Fahrer (Shabti, 2 Plätze, oder Spieler per E für 20 s [A]); Kasten 40 kg; wirft alle 0,4 s [A] bis 1 kg [A] in Formen/Lehmtrichter im Umkreis 3,5 m; **keine Bänder mehr**; 4 Upgrades (Grabkraft, Tonkasten, Wurfweite, Wurftakt; Werte in Cfg mit [V]/[A]); 10 Belastung/U/min [A]. Im Spiel heißt er jetzt **„Lehmbagger“** (Tonschöpfer = Originalname, steht jetzt in OLD_NAMES-Test). Eigenes Modell (`_build_dredger`), Fahrer-Faktor `dv` im Objekt (Gäste zählen play_time nicht). Keine SAVE_VERSION-Änderung (Upgrades kommen beim Laden automatisch).
  - Version 0.9.12, NET_PROTOCOL 28, export_presets hochgezählt, Spielerdoku neu erzeugt.
  - **Tests:** Logik 492/492, Netzwerk 178/178, Prüfsummen gleich, fails=0.
  - `.claude/settings.json` repariert (permissions lag in hooks), `.claude/settings.local.json` bereinigt (Bash/PowerShell/Edit/Write/Read/Glob/Grep, acceptEdits) – Nick will keine Rückfragen.
  - **Graphify geprüft:** 0.9.125 installiert (neueste), Hooks aktiv, aber **kein GDScript-Extraktor** (.gd fehlt in CODE_EXTENSIONS) → nur 6 .ps1 erkennbar. Graph absichtlich NICHT gebaut (wäre irreführend). Nick muss entscheiden.
- **Noch offen für 0.9.12:** Screenshot `build\shots\lehmbagger.png` ansehen (erster Versuch zeigte Pausemenü), Doku: DEVELOPMENT_STATUS („Neu in 0.9.12“, Aufgabe 13 erledigt, Testzahlen, neue offene Aufgabe: Schlammrad weicht vom Original ab – Original 250 g/s ohne Welle, „in die Tongrube stellen, selbst drin laufen oder 2 Shabti, 4x“ [V vG 1:47:22]), TESTING.md, FEATURE_MATRIX (Zeile Bauplan-Preise, Lehmbagger), REFERENZ_VIDEOS (Tonschöpfer-Werte), NAMENSLISTE (Tonschöpfer → Lehmbagger), BERICHT_0.9.12.md, EXE bauen, Commit-Zeile.
- Danach weiter mit Punkt 2 der Liste (Straßenband und Formen auf Bändern).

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
