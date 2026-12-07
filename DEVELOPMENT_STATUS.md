# Entwicklungsstand

**Version 0.9.122 · 08.12.2026 · Logik 1140/1140 (Netzwerk gebündelt bei 0.9.125); 0.9.120 voll getestet: Logik 1109/1109, Netzwerk 229/229, 8 Spieler ok (Laptop)**

## Neu in 0.9.122 (Logik getestet 1140/1140; Netzwerk bei 0.9.125; uncommittet, Commit bei 0.9.125)
- Tretrad: Läufer sichtbar (`_build_treadwheel`: Speichen nur an den Radkränzen, 16 schmale Sprossen 0,18 m mit Lücken; Aussehen eigener Entwurf [A]; Screenshot `build\shots\tretrad3.png` mit 3 Läufern).
- Händler-Münzvarianten `segen_ra_m` (Mittagsglut = Segen „Sun of Ra“, 1.050 Münzen [V vR 0:40:36]) und `goldhandschuhe_m` (Goldfäustlinge, 4.600 Münzen [V]) bei z = 4.467, ohne Waren; danach wachsen die Preise mit `trader_price_scale` [A]. Neues Feld `"base"` und `Cfg.trader_base(id)`. Varianten werden nicht angeboten, wenn das Team die Sache schon hat; höchstens eine Fassung derselben Karte je Besuch.
- Zwiebeln und Rettich: Händlerkarte `zutat_zwiebeln` 1.200 [A], Zutat bleibt für immer im Vorrat; neues Rezept `zwiebelwasser` (Nilwasser + Zwiebeln, Mischung 0,7, 180 s [A], Klettern +15 % [A], `Cfg.DRINK_ONION_CLIMB`, `HerdSim.climb_mult` in Player.gd); neues Icon „onion“ im TraderMenu. **Bekannte Abweichung:** `HERD_RECIPE_SLOTS` 6 → 7 (Video zeigt 6 Plätze [V]; bewusst, damit das [A]-Rezept Platz hat).
- Goldener Ring/Gravierter Fries (seit 0.9.68, `Prestige.full_ring`) und Pharaos Eile ×1,5 (seit 0.9.120, `Prestige.TIME_MULTS[0]`, Tafelname „Flotte Dynastie“) waren schon gebaut; neu nur eine Prüfung für ×1,5.
- NET_PROTOCOL 132 (Gäste kennen die neuen Karten-IDs nicht). SAVE_VERSION unverändert. Tests: neue `_bis10_tests()` mit 18 Prüfungen.
- Offene Aufgaben: Ziegenmilch-Preis klären (Doku 1.850, Cfg 3.600, sonst [A] lassen); Rezeptplätze 7 statt 6; keine Bilder von Teeküchen-Menü mit 7 Zeilen und Händlermenü mit Zwiebel-Icon.

## Neu in 0.9.121 (Logik getestet 1122/1122; Netzwerk bei 0.9.125; uncommittet, Commit bei 0.9.125)
- Teamfaktor T nach Spielerzahl statt fest 0,8 (`Cfg.TEAM_FACTOR_BY_PLAYERS`, `Cfg.team_factor(players)`, genutzt in `WorldState.layer_bonus` und `milestone_bonus`). Schichtbonus = T × Ziegel der Schicht × Ziegelwert, Meilenstein-Prämie = T × b(N):

| Spieler | T | Beleg |
|---|---|---|
| 1 | 0,8 | [B s14] (auch [V v2]) |
| 2 | 1,0644 | [B s12], trifft alle 5 Schichtwerte exakt |
| 3 | 1,1727 | [A] Mittelwert aus 2 und 4 |
| 4 | 1,281 | [B vSE] 4 gleichzeitig online, T [V] |
| 5 | 1,369 | [V vHK], Spielerzahl dort 4–5 offen, als 5 gewertet [A] (nur so passt die Kurve) |
| 6–8 | 1,369 | [A] nicht hochgerechnet |

- Kurve steigt mit der Spielerzahl abflachend (+0,264, +0,108, +0,108, +0,088). Beleg: `build/video_frames/lang/BERICHT_SPIELERZAHL.md` (nicht im Git).
- Gezählt wird `players.size()` = alle, die je in der Welt waren, auch Offline [A]. Offen: ob gleichzeitig Online oder alle je Beigetretenen zählen.
- Rundung der Meilensteine offen: 22.000/23.000 ergeben 3.193/4.790 statt [V s12] 3.192/4.788 (Abweichung ±2, ungeklärt); Test-Toleranz bleibt. Kommentar bei `MILESTONE_HI_FROM`: 17.000/18.000 [V s14 b 1.500/2.250], 22.000/23.000 [V s12 b 3.000/4.500].
- Hilfetext in `SettingsMenu.help_text()` nennt die Spielerzahl-Abhängigkeit. NET_PROTOCOL 131 (Gäste rechnen mit Cfg), SAVE_VERSION unverändert.
- Neuer Screenshot-Schalter `--tworker N` (Tretrad mit 1–3 Shabti, `tests/Screenshot.gd`). Die Läufer sind im Bild wegen der Latten des Rads nicht sichtbar, belegt ist nur der Tooltip.
- **Offen:** Ziegenmilch-Preis in s14 nicht gefunden; Läufer im Tretrad sichtbar machen; Teamfaktor: ob gleichzeitig online oder alle je Beigetretenen zählen und ob vHK 4 oder 5 Spieler hatte; Meilenstein-Rundung.
- Tests: Logik 1122/1122 (PASS 1122, FAIL 0, SCRIPT_ERROR 0; neu `_teamfaktor_tests`). Kein Netzwerk-/EXE-Lauf.

## Neu in 0.9.120 (voll getestet: Logik 1109/1109, Netzwerk 229/229, 8 Spieler ok)
- **Annahmen zuerst [A]:** Die Zeitstaffel ist als feste Stufen gelesen (kein Übergang dazwischen); genau auf einer Grenze zählt die bessere Stufe. Gezählt wird `ws.players.size()` (alle, die im Spielstand mitgespielt haben), der Leitfaden meint die Spielerzahl bei der Krönung. 5 bis 8 Spieler nutzen die 4-Spieler-Zeile (keine Werte dafür). Gemessen wird die Weltzeit `play_time`, der Leitfaden spricht von der längsten Spielzeit. Der Leitfaden ist eine Drittquelle (Spielerangaben).
- Zeitfaktor der Krönungswertung nach Bauzeit und Spielerzahl statt fest 12 h (`Prestige.TIME_TIERS`, `TIME_MULTS`, `SLOW_MULT`, `time_mult()`): ×1,5 / ×1,25 / ×1,0 bis 8:00 / 16:00 / 30:00 (1 Spieler), 5:39 / 11:19 / 21:13 (2), 4:37 / 9:14 / 17:19 (3), 4:00 / 8:00 / 15:00 (4), langsamer ×0,9 [V Leitfaden F4llen 0.44.0]. Belegt am Stream s12 (2 Spieler, 10 h 28 min → ×1,25, Endwert 3.242.549 × 1,15 × 1,1 × 1,25 = 5.127.281) und an einem älteren Video (9 h 11 min → ×1,25). Neuer Posten „Gemächliche Dynastie“ (×0,9, eigener Name) bei langsamem Bau; bei ×1,0 kein Posten. Keine SAVE_VERSION-Änderung, alte gespeicherte Krönungen behalten ihre Posten. NET_PROTOCOL 130.
- Wertungstafel der Krönung aus Stream s12 (2 Spieler, Rang S, 5.127.281 Punkte) steht in `docs/REFERENZ_VIDEOS.md` („Nachtrag 0.9.120“).
- Fehlerbehebung (in 0.9.119 committet): Anzeige der Polierstein-Sitze, siehe dort.
- **Offen:** (1) Teamfaktor T (0,80 / 1,281 / 1,369): seit 0.9.121 steigt die Kurve mit der Spielerzahl abflachend; offen nur, ob gleichzeitig Online oder alle je Beigetretenen zählen und ob vHK 4 oder 5 hatte. (2) Meilenstein-Zwischenschritte 7.000–9.500, 17.000–19.000, ab 22.000. (3) Ziegenmilch 1.850 bei ca. 11.600 gegen Cfg 3.600 bei 22.018. (4) Stream s14 (lgNkG_Y2yrs) und die Punkte 1–3 aus s12 sind noch nicht ausgewertet (`build/video_frames/s12/BERICHT.md` hat nur die Wertungstafel). (5) Screenshot Tretrad mit 3 Shabti.

## Neu in 0.9.119 (voll getestet: Logik 1090/1090, Netzwerk 229/229, 8 Spieler ok)
- Fehlerbehebung: `WorldObjectView.apply` las das in 0.9.116 entfernte Mannschafts-Upgrade des Polierstein weiter und warf 59 SCRIPT ERRORs (Index −1) im Netzwerktest; jetzt feste Plätze aus `ShabtiSim.job_slots`, wenn das Upgrade fehlt. Danach 0 SCRIPT ERRORs.
- Hinweis: Der Netzwerktest ist zeitempfindlich (`TEST_BELT` wartet 1 s auf 1.300 Ziegel-Ereignisse): bei hoher CPU-Last (z. B. ffmpeg parallel) schlugen 5 Band-Checks fehl, allein läuft er grün.
- Tretrad-Upgrade „Läufer“: 2 → 3 Shabti nebeneinander für 1.500 [V vHA 0:34:17, „LEVEL 1/2“, Text: jeder weitere Läufer bringt etwas weniger]. Drehzahl = schnellster Läufer voll + 0,6 + 0,4 der nächsten (Gewichte wie Polierrad [A]); ein laufender Spieler zählt wie bisher, der höhere Wert gilt. Shabti stehen nebeneinander auf der Achse (−0,7 / 0 / +0,7 m). NET_PROTOCOL 129.
- Kein Screenshot der drei Läufer gemacht (nur Positionsänderung in der Logik).

## Neu in 0.9.118 (Logik getestet 1089/1089; Netzwerk bei 0.9.120)
- Meilenstein-Prämien: beim N-ten gesetzten Ziegel zahlt das Team 0,8 × b(N) Münzen (Teamfaktor fest 0,8 wie beim Schichtbonus) [V vHK, vSE]. b: 25/50 → 50, 100 → 100, 250 → 150, 350 → 200, 500/800 → 300, 1.000 → 400, 1.250–2.000 → 500, 2.300 → 600, 3.000 → 525, 3.500–10.000 alle 500 → 375, ab 11.000 alle 1.000 → 750 × Ziegelwert der Schicht des N-ten Ziegels (passt auf 11.000 → 750, 12.000–16.000 → 1.500, 20.000/21.000 → 2.250); 2.500 und 11.500 ohne Prämie [V]. Zwischenschritte 7.000–9.500, 17.000–19.000, ab 22.000 [A]. Meldung im Ereignis-Feed.
- Nur einmal je Meilenstein (`ms_paid`, gespeichert; Meißeln + Nachfüllen zahlt nicht erneut). Alte Spielstände bekommen keine Prämien rückwirkend. NET_PROTOCOL 128.
- Offen: Teamfaktor (0,8 / 1,281 / 1,369) damals unklar, seit 0.9.121 nach Spielerzahl geklärt; Tretrad 2–3 Läufer.

## Neu in 0.9.117 (Logik getestet 1087/1087; Netzwerk bei 0.9.120)
- Greifzange (`lange_arme`) Stufe IV: 20.000 statt 3.000 [V vHA 0:43:19]; Doppelgriff (`zus_haende`) Stufe III: 12.000 statt 4.000 [V vHA 0:43:19].
- Neue Händlerkarte „Flutsegen“ (`segen_nil`): Segen 10 Min., alle Formen trocknen 25 % schneller, 300 Münzen + 55 kg Ton bei ca. 11.600 Ziegeln [V vHK 3:23:42; Name eigen]; `docs/KONSOLE.md` ergänzt. NET_PROTOCOL 127.
- Bestätigt ohne Änderung: Wurfarm II Fangwinkel ±120° [V vHA 0:43:19]; Schnitzkurve `CARVE_CURVE` [V vHA 0:19:26–0:19:54]; Spieler-Lehm 3 × (1 + 0,15·Stärke) [V vHA 0:42:56]; Shabti-Preise Grundpreis × 1,18^n [V vHA 0:09:00]; Sonnenkalender 300 + 370, Zwiebel 1.600, Belebungsrolle 400 + 160 [V vHK].
- Offen, nicht eingebaut: (1) Teamfaktor T für Schichtbonus und Meilensteine: 0,80 (vHA), 1,281 (vSE), 1,369 (vHK), Ursache unklar (Spielerzahl? [A]); wir nutzen fest 0,8. (2) Meilenstein-Prämien = T × b(N): b 50→50, 100→100, 250→150, 350→200, 500–800→300, 1.000→400, 1.250–2.000→500, 2.300→600, 3.000→525, 3.500–10.000→375, 11.000→750, 12.000–16.000→1.500, 20.000/21.000→2.250 (ab 11.000 × Ziegelwert der Schicht); keine Prämie bei 2.500 und 11.500 [V vHK, vSE]; Stufenliste unvollständig. (3) Tretrad-Mannschaft 2 → 3 Läufer für 1.500 [V vHA 0:34:17]: bei uns 1 Läufer, braucht Umbau. (4) Ziegenmilch 1.850 bei ca. 11.600 [V vHK] gegen Cfg 3.600 bei 22.018: Preisformel unklar.

## Neu in 0.9.116 (Logik getestet 1085/1085; Netzwerk bei 0.9.120)
- Kupfergewichte Stufe IV: 6.000 Münzen für ×25 [V vSE 2:15:06] (vorher [A] 4.000 / ×20).
- Polierstein: Behälter ×2 → ×4 für 400, Reibzeit 0,28 → 0,2 s für 600 [V vSE 1:26:35]; Mannschafts-Upgrade entfällt (Fenster zeigt nur 2 Karten, fest 2 Plätze).
- Laufband Trainings-XP ×1,25 → ×1,5 für 400 [V vSE 1:32:32].
- Offen: Meilenstein-Prämien (Regel klären), Schichtbonus-Widerspruch prüfen (vSE 1,281 × Ziegel gegen LAYER_BONUS_SHARE 0,8), Streams Nr. 10 (LCyq4p38_-w) und 11 (UYNIo11qxqQ) aus `build/video_frames/web/BERICHT_0998.md`.

## Neu in 0.9.115 (voll getestet: Logik 1085/1085, Netzwerk 229/229, 8 Spieler ok)
- Testversion: Netzwerktest handelt jetzt die „Gunst des Schreibers“ (Segen ohne Waren) statt des Sonnenkalenders; die Binsensohlen bleiben für die spätere Konsolen-Prüfung frei. NET_PROTOCOL 125. Kein EXE-Build (Nick: „erst später“).

## Neu in 0.9.114 (Logik getestet 1085/1085; Netzwerk bei 0.9.115)
- Händlerkarte Sonnenkalender (`ras_almanach`): jetzt 300 Münzen + 370 Lehmziegel bei 8.015 Ziegeln [V vKL 4:48:39, Trockenkunde 1 → 2], Waren werden je Besuch gemischt wie bei anderen Lehmziegel-Karten. Vorher 3.200 nur Münzen bei 15.043 [V] – dort war die Trockenkunde-Stufe nicht abgelesen; ob der Preis mit der Stufe steigt, ist offen. NET_PROTOCOL 124.
- Netzwerktest: nimmt statt des Sonnenkalenders die Binsensohlen (Karte ohne Waren).
- Nicht gebaut: Händlerkarte Zwiebeln und Rettich (1.600 @8.015 [V vKL]) – keines der 6 Teeküchen-Rezepte [V 6 Plätze] nutzt die Zutat; die Karte wäre ein Kauf ohne Wirkung. Erst mit Beleg für ein Rezept.

## Neu in 0.9.113 (Logik getestet 1083/1083; Netzwerk bei 0.9.115)
- Palmwedel (`handfaecher`): Reichweite `Cfg.FAN_HAND_RANGE` 3 m [A] / 4,5 m [V vPT 0:42:09] und höchstens `Cfg.FAN_HAND_MOLDS` 4 [A] / 8 [V vPT] trocknende Formen gleichzeitig, nächste Gestelle zuerst (`WorldState.fan_hand_targets`). Vorher fest 5 m ohne Grenze. Server prüft weiter die Spielerposition (`_near`). NET_PROTOCOL 123.
- Wurfarm-Text: „Setzweite +1,5 m je Stufe“ (Stufe II = +3 m [V vKL 5:56:09], Rechnung war schon so).
- Offen: Wurfarm-Fangwinkel ±95°/±120° – im Spiel gibt es kein Fangen geworfener Ziegel; erst mit Beleg, wie Fangen im Original funktioniert.

## Neu in 0.9.112 (Logik getestet 1075/1075; Netzwerk bei 0.9.115)
- Neue Händlerkarte „Belebungsrolle“ (`belebungsrolle`): Belebungsformel (`shabti_zauber`) +1 Stufe für alle, 400 Münzen + 160 polierte Ziegel bei 9.221 Ziegeln [V vKL 5:05:29; vPT 1:43:09 250 polierte]; nur solange die Formel nicht voll ist.
- Handbinden (`leinenhandschuhe`): zusätzlich Sonnenhitze −40 % (`Cfg.LINEN_HEAT_MULT` 0,6, in Player.gd) [V vKL 5:06:29].
- Palmwedel (`handfaecher`) Stufe II: 3.000 statt 150 [A], Faktor ×3,5 statt ×4 [A] [V vPT 0:44:09]; Stufe I 15/×2,5 bestätigt [V vKL]. NET_PROTOCOL 122.
- Bestätigt ohne Änderung [V vKL]: Bazarpreise (Amphore, Kupfergewichte, Trockenkunde II, Belebungsformel I, Talgachsen, Wurfarm I/II, Lange Arme II, Zusatzhände I/II), Händlerpreise Gerste/Thoth/Goldwandlung, Schlammrad-Fenster Level 1/11.
- Offen: Wurfarm-Fangwinkel (±95° Stufe I, ±120° Stufe II) und Setzweite +3 m bei Stufe II; Palmwedel II „4,5 m, 8 Formen“; Sonnenkalender als Mischkarte 300 + 370 Lehmziegel bei 8.015; Zutat Zwiebel+Rettich 1.600; „Schaft-Lifter“ auf der Antrieb-Bauplanseite (5:02:48); Nil-Kai-Folgestufen, Ziegelpresse, Papyrus-/Kamelschuhe in vKL nicht gezeigt.

## Neu in 0.9.111 (Logik getestet 1073/1073; Netzwerk bei 0.9.115)
- Taubenschlag: dritte Upgrade-Karte „Flugweite“ (`taubenschlag.weite`, `Cfg.TAUBEN_RANGE_MULT` [1; 1,25; 1,5], `TAUBEN_RANGE_COST` [2.500; 7.500]); ×1,25 für 2.500 [V vRU 4:07:40, Fenster „Stufe 4/7“], ×1,5 und 7.500 [A]. Wurfweite = 54 m × Faktor (`MachineSim.tauben_range`), Tooltip zeigt sie; Max-Stufe 7. NET_PROTOCOL 121.
- Stempelpresse: Preise 8.000 (Tempo ×2,2) und 6.000 (Prägeplatte 95 %) jetzt [V vRU 3:27:52].
- Bestätigt ohne Änderung [V vRU]: Stärke-XP Lv 5/6/15/19/22 = 267/295/497/571/622, Tempo-XP Lv 20–28, Lehm-Formel (Lv 22: 25 Ziegel, 13 kg mit Amphore I), Bazar-/Händlerpreise.
- Offen: Greifarm/Zahnradhand-Upgrades (Reichweite 6 → 7,5 m für 5.000, Tablett 24 → 60 Ziegel für 800 [V vRU 4:05:25], Stufe 2/5); Sonnenkalender (`ras_almanach`) Stufe 1→2 kostet 300 + 370 Lehmziegel bei 8.015 Ziegeln (Preis hängt wohl von der Trockenkunde-Stufe ab, unser 3.200@15.043 vermutlich höhere Stufe); Teeküchen-Zutat „Zwiebel und Radieschen“ 1.600 (Wirkung unbekannt); Tempo Lv 38 = 10,1 m/s (unsere Kurve 10,4).

## Neu in 0.9.110 (voll getestet: Logik 1071/1071, Netzwerk 229/229, 8 Spieler)
- Neue Händlerkarte „Gerberhandschuhe“ (`lederhandschuhe`): 3 Ziegel pro Klick fürs Team, 1.150 Münzen + 320 polierte Ziegel bei 18.732 Ziegeln [V vPT 2:27:29]; Rangfolge Handbinden 2 < Gerber 3 < Goldfäustlinge 4. Neues Feld `WorldState.leather` (gespeichert, an Gäste über `trader_perks`); SAVE_VERSION unverändert (Standard false). NET_PROTOCOL 120. Kürzel in docs/KONSOLE.md.
- Stempelpresse, Ziegelbasar und übrige Bazar-Werte aus vPT bestätigt (ok).
- Offen (nicht gebaut): Nil-Kai-Upgrades (Handelskarten 3→4 für 5.000, Wartezeit ×0,8 für 4.000, Liegezeit ×1,25 für 2.000 [V], Folgestufen unbekannt), Papyrus-Schuhe (Sprung +10 %), Kamel-Polsterschuhe (Last bremst 30 % weniger), Karte Shabti-Belebung +1, Bauplan Ziegelpresse; Straußenfeder-Fächer/Lehmfass im Bazar unklar; Sänftenlift-Upgrades; Streams aus BERICHT_0998 Nr. 6–11, 13.

## Neu in 0.9.109 (Logik getestet; Netzwerk bei 0.9.110)
- Team-Upgrade Belebungsformel (`shabti_zauber`) Stufe II kostet 2.500 [V vPT 0:44:09] statt 1.800 [A]. Händlerkarte Goldwandlung (`shabti_tausch`): Grundpreis 1.400, eigene Preisstreuung ±40 % (Kartenfeld `var`, `WorldState.trader_offers`) [V Preise 4.100/4.600/3.100/2.200 bei 12–19k Ziegeln]. NET_PROTOCOL 119.

## Version 0.9.108 (Stärke-XP-Kurve nach Videos)

## Neu in 0.9.108 (Logik getestet: 1070/1070)
- Stärke-XP ab Lv 1 = round(36 + 86·Lv^0,62) (`Cfg.xp_needed`), vorher [A] 100·1,22^Lv. Belege [V]: Lv 1 = 122 (H7jvIwo_1Kw), Lv 6 = 295 (vG 1:03:32), Lv 19 = 571 (vT 0:09:42), Lv 51 = 1.022 (vT 0:42:45); Kurve trifft ±2 XP, Zwischenstufen [A]. Lv 0 = 60 unverändert. NET_PROTOCOL 118, kein Netzwerk-/EXE-Test (nächster bei 0.9.110).
- Erledigt: „Stärke-XP ab Lv 2“. Neu offen: Lehm bei Lv 51 prüfen (19 kg, 39 Ziegel [V vT 0:42:45], passt nicht sicher zur Formel × (1 + 0,15·Stärke), Amphorenstufe unbekannt); Sänftenlift-Upgrades („Schlittenlift“, nur 1 Preis belegt: Wegehöhe 10 → 16 Stufen für 500, Winde ×3 max [V vR2 0:58:52]) noch nicht gebaut.

## Neu in 0.9.107 (Logik getestet: 1069/1069)
- Lehm-Fassung des Spielers = Amphoren-Kapazität × (1 + 0,15 · Stärke) [A] (`Cfg.CLAY_PER_STR`, angewendet in `WorldState.bowl_level`). Passt auf Videowerte Lv 0 1,0 kg, Lv 1 „1.2 kg“ (1,15 gerundet) [V H7jvIwo_1Kw 0:16], Lv 6 mit Amphore I 5,7 kg [V FpJR4V3I4h8 0:42]. Schöpfmenge und Takt unverändert. NET_PROTOCOL 117, kein Netzwerk-/EXE-Test (nächster bei 0.9.110).

## Neu in 0.9.106 (Logik getestet: 1068/1068)
- Upgrade-Werte [V vPT, YouTube PTAFovzbW8Q]: Tonschöpfer Grabkraft Stufe 4 ×3 für 24.000 (vorher [A] ×2,6/20.000), Tonkasten 160 kg für 5.000 (vorher [A] 120/3.500), Wiege 4. Platz 9.000 (vorher [A] 6.000).
- „Am besten in“ im Shabti-Profil (`ShabtiSim.aptitudes`): kein Deckel bei 100 mehr; Prozent = 100·√(m/8), m = 0,75·Schnitt(S,T,A,G) + 0,25·Gewichtung je Tätigkeit [A]; Eigenschaften als Faktor (Blattgold ×1,2 auf alles, Meisterpolierer ×2, Lehmgräber ×2, Krugträger ×1,5, Meistermaurer ×1,5, Laufbursche ×1,4). Formel [B] aus 4 Video-Profilen (vPT 0:26:49, 1:26:30, 1:28:30, 2:23:30), Mittel trifft ±3 %. Neue Konstanten `APT_BASE_LEVEL`, `APT_MEAN_SHARE`.
- Offen: genaue Gewichtung je Tätigkeit (zu wenige Profile); Original hat mehr Tätigkeiten (Brennen, Pusten, Schleifen, Kurbeln, Ziehen, Auflegen). NET_PROTOCOL 116, kein Netzwerk-/EXE-Test (nächster bei 0.9.110).

## Neu in 0.9.105 (voll getestet: Logik, Netzwerk, 8 Spieler)
- Tempo je Stufe nach Video: Faktor 1 + 0,115·√Stufe (Original 6,1 + 0,7·√Stufe m/s, passt auf Lv 1/2/3/28 = 6,8/7,1/7,3/9,8 [V]). Vorher +8 % je Stufe [A] (Lv 28 wäre ×3,2 gewesen, jetzt ×1,6). Grundtempo und Rennen bleiben [A].
- Stärke und Tempo haben eigene XP-Kurven (`Cfg.xp_needed(level, stat)`): Tempo 48 / 73 / 97 / … / 314 bei Lv 27 [V/B]; Stärke 60 / 122 [V], danach ×1,22 je Stufe [A offen].
- Netzwerktest: Testspieler bekommt bei TEST_POLISH Stärke 1 (4 Ziegel, wegen Stapel 3 + Stärke seit 0.9.102).
- NET_PROTOCOL 115. Tests: Logik 1064/1064 (neue Prüfung „Werte 0.9.105“), Netzwerk 229/229 (HOST_HASH = CLIENT_HASH 4203527135, fails=0), 8 Spieler (jeder Gast roster=8 players=8). Kein EXE-Build (Nick: erst später). Commit/Push 0.9.101–0.9.105.

## Neu in 0.9.104
- Lange Streams ausgewertet (vJ = M9KOlY7FN80, vR2 = lgNkG_Y2yrs; `build/video_frames/lang/BERICHT.md`). Waschpfanne: Tempo bis ×1,8 (Stufe 2 für 1.500), Splitter je kg 4,0/4,6/5,3/6,0 für 600/2.500/8.000, Tonbehälter 12 → 24 für 800, Schale 120 → 250 für 600 [V]. Schaukelwiege bis ×3 [V]. Schmelztopf bis 160 Splitter [V max; Zwischenstufe A]. Shabti Lv 12 = 329 XP [V].
- Offen: „Am besten in“ (8 neue Profile, keine Formel ableitbar; Mannschaftsanzeige = Summe der Einzelwerte [B vR2 49:07: +181 % = 66 + 115]). Sänftenlift im Original mit Upgrades (Höhe 10 → 16 Stufen für 500, Winde bis ×3) – bei uns kein Gegenstück.
- NET_PROTOCOL 114. Tests: Logik 1063/1063 (neue Prüfung „Werte 0.9.104“). Committet mit 0.9.105.

## Neu in 0.9.103
- Wyzcorn-Shorts zu Shabti, Koop und Sonne ausgewertet (`build/video_frames/wyz/BERICHT3.md`). Teeküche kostet als zweites Stück 210 [V] → Folgepreis ×1,4 statt +50.
- Bestätigt: Shabti-Marktpreise (Fayence 620/Lapis 1.035 bei 1, 3.240/5.405 bei 11), Gong 40, Markt ab 400 Ziegeln, Shabti-XP je Stufe, Tollpatsch, Polierstein-Upgrades, Preise Laufband/Hantelbank/Krug/Spiegelecke/Liege/Schattendach, Liege −20 % Hitze, Koop-Fenster (2–8 Spieler).
- Offen: „Am besten in“ zeigt im Original 80–83 % bei Werten um 5, bei uns 47–54 %. Die Arbeitsgeschwindigkeit am Polierstein passt ungefähr (Original ×0,8, bei uns 0,6 × 1,25 = 0,75); die Prozentskala ist aus einem Profil nicht ableitbar. Große Pyramide hat im Original 16 Plätze (bei uns bewusst 8, Nick).
- NET_PROTOCOL 113. Tests: Logik 1062/1062 (neue Prüfung „Werte 0.9.103“; „feste Aufschläge“ prüft jetzt die Spiegelecke). Uncommittet.

## Neu in 0.9.102
- Weitere Wyzcorn-Shorts ausgewertet (`build/video_frames/wyz/BERICHT2.md`). Stapel = 3 Ziegel + 1 je Stärke-Stufe [V: Lv 0 „1/3“, Lv 1 „carry 4 bricks“, Lv 6 = 9] statt 4 + 2 [A]. Stärke Lv 0 → 1 braucht 60 XP [V] (ab Lv 1 Formel wie bisher, 122). Bestätigt: Wagen 60/30 Ziegel, Rollsteig 20, Kiste 40, Steinrampe 25, Lange Arme I 25, Amphore 8 kg.
- Erledigt in 0.9.107 [A]: Lehm je Stärke (Lv 0 1,0 kg, Lv 1 1,2 kg, Lv 6 5,7 kg mit Amphore I → × (1 + 0,15·Stärke)). Tempo m/s und Tempo-XP: seit 0.9.105 eingebaut.
- NET_PROTOCOL 112. Tests: Logik 1061/1061 (neue Prüfung „Werte 0.9.102“, Prüfung „100 XP → Stärke Lv 1“ auf 4 Ziegel angepasst). Kein Netzwerk-/EXE-Lauf (voller Test bei 0.9.105). Uncommittet.

## Neu in 0.9.101
- Wyzcorn-Shorts ausgewertet (`build/video_frames/wyz/BERICHT.md`, Zusammenfassung in `docs/REFERENZ_VIDEOS.md`). Windreichweite I des Ventilators kostet 50 statt 100 [V]; viele weitere Werte bestätigt. Offen (nicht eingebaut): Kraft Lv 6 = 9 Ziegel (seit 0.9.102 drin), Tempo 6,8/7,1/7,3 m/s, Tempo-XP 73/95 (Tempo hat eine eigene Kurve, 122 gilt für Stärke – kein Versionsunterschied), „Lifting Belt“ ×4 für 300.
- NET_PROTOCOL 111.
- Tests: Logik 1060/1060 (neue Prüfung „Werte 0.9.101“). Kein Netzwerk-/EXE-Lauf (voller Test bei 0.9.105). Uncommittet.

## Neu in 0.9.100 (voll getestet: Logik, Netzwerk, 8 Spieler)
- Neues Video „vB“ (YouTube LTA38z3gAL8, 14.11.2026, mit yt-dlp geladen; Bericht `build/video_frames/vB/BERICHT.md`):
  - **Freischaltungen „Spaß und Chaos“** [V vB 4:48]: Peitsche 100, Tanztrommel 200, Tempelkatze 250, Palmenwippe 800, Lehmschleuder 1.000 Ziegel (vorher alle sofort); Sänfte 400, Horn 500, Blide 1.200, Taubenschlag 3.000 waren schon so.
  - **Ziegelkiste Fassung** Stufe 3: 80 → 150 für 400 [V vB 28:18] (vorher 120 für 250 [A]); Stufe 4 250 für 1.200 [A].
  - **Wagen** Ladefläche bis 140 [V vB 21:02 „63 / 140“] statt 150 [A]; als Höchststufe [A].
  - Bestätigt: alle Spaß-Preise, Bänder-Preise, Blide 1.000 → 1.400, Wagen-Folgepreis 60 × 1,3, Lager 300 × 1,4ⁿ, Tontrichter-Upgrades Stufe 1.
- NET_PROTOCOL 110, Spielstand unverändert.
- Tests: Logik 1059/1059 (neue Prüfung „Werte 0.9.100 [V vB]“), Netzwerk 229/229 (HOST_HASH = CLIENT_HASH 854372747, fails=0), 8 Spieler (jeder Gast roster=8 players=8). Kein EXE-Build (Nick: erst später). Commit/Push von 0.9.82–0.9.100.


## Neu in 0.9.99 (Logik getestet)
- **Ziegelkiste:** höchste Fangweite 4 m statt 3,8 m [V v5 2:45:00 „Sammelradius Maximum 4 m“, Level 3/6].
- **Folgepreise** Topfblasebalg +25 %, Musterpresse +35 %, Lehmbagger +50 % je gebautem Stück statt fester Aufschläge (+150/+500/+400) – [A Webquelle: Steam-Leitfaden zu 0.44, `build/video_frames/web/BERICHT_0998.md`]. In keinem Video belegt; der Leitfaden stimmt aber bei allen schon belegten Erstpreisen und Aufschlägen (Strömungsrad +10 %, Fayenceofen +40 %, Waschpfanne +25 %, Goldschmelze/Schüttelsieb +40 %) genau.
- Gegengeprüft, unverändert (Video bestätigt unsere Werte): Taubenschlag 54 m [V vI 1:45:13, Webquelle 42 m verworfen], Polierrad-Stufen und -Preise, Goldschmelze-Upgrades, Tontrichter-Upgrades, Ziegelkiste-Fassung, Hantelbank/Laufband, Ventilator-Stapelung (+150/+75/+25/+12 % = Halbierung je weiterer Quelle, ×3,63 [V v5 2:44:52]), Ziegelkiste-Folgepreis 40 × 1,1ⁿ. Bericht: `build/video_frames/auswertung0998/BERICHT.md`.
- NET_PROTOCOL 109, Spielstand unverändert.
- Tests: Logik 1058/1058 (neue Prüfung „Werte 0.9.99“). Uncommittet (0.9.82–0.9.99).


## Neu in 0.9.98 (Logik getestet, Screenshot)
- **Streik-Faust** (Shabti-Animationen, eigenes Aussehen): Ein streikender Shabti reckt die rechte Faust seitlich über den Kopf und schüttelt sie in Schüben, im Takt des Kopfschüttelns (`ShabtiView.strike_arm`); der linke Arm bleibt verschränkt, die Hacke ist beim Streik weg (`show_hoe`).
- Screenshot-Schalter `--strikeshabti 1` (mit `--freeshabti T`).
- Nebenbei laufen die Videoauswertung (lokale Videos) und die Internetsuche (Bericht `build/video_frames/web/BERICHT_0998.md`); neues Video LTA38z3gAL8 („vB“) liegt unter `Videos/`. yt-dlp installiert (Nick 07.12.2026). Funde werden erst nach Prüfung eingebaut.
- NET_PROTOCOL 108, Spielstand unverändert.
- Tests: Logik 1057/1057 (neue Prüfung „Grafik 0.9.98: Streik – rechte Faust …“). Screenshot `streik098`. Kein Netzwerk-/EXE-Lauf (bei 0.9.100). Uncommittet (0.9.82–0.9.98).


## Neu in 0.9.97 (Logik getestet, Screenshot)
- **Arme bei der Arbeit** (Nick 07.12.2026: „Mehr Shabti-Animationen“, Liste Nr. 6; eigenes Aussehen, ohne Videovorlage): Bei der Arbeit sind die Arme nicht mehr verschränkt, sondern nach vorn gestreckt (`ShabtiView.work_arm`). „bow“ (schöpfen, schüren, setzen, kurbeln …) greift im Takt des Vorbeugens nach unten, „push“ (Schleifrad, Tretrad, Laufband) pumpt links/rechts abwechselnd, „rock“ (Sieb, Wiege) hält still. Die Schulter bleibt fest; beim Schrubben am Polierstein bleibt alles wie bisher. Armhaltung wird jetzt je Bild in `_process` gesetzt statt nur bei `apply`.
- Netzwerktest robuster: „Baugerüst gebaut für 40 (Client)“ wartet bis 3 s statt fest 0,6 s auf die Antwort und schreibt bei einem Fehler eine Diagnosezeile (Gerüst-Nr., Münzen vorher/nachher, Figur- und Zielposition). Ursache des einmaligen Fehlers in 0.9.96 bleibt offen (Log nicht mehr vorhanden).
- NET_PROTOCOL 107, Spielstand unverändert.
- Tests: Logik 1056/1056 (neue Prüfung „Grafik 0.9.97: Arme arbeiten mit“). Screenshot `arme097c` (Schleifrad: Arme an der Speiche). Kein Netzwerk-/EXE-Lauf (voller Test bei 0.9.100). Uncommittet (0.9.82–0.9.97).

## Neu in 0.9.96 (Logik und Netzwerk getestet)
- **Sprunggrenze für Gast-Positionen** (bekanntes Problem aus dem Code-Audit 05.12.2026: `World._near` vertraute der selbst gemeldeten Gast-Position). Der Server merkt sich je Gast die letzte Positionsmeldung (`World._check_jump`, Prüfung `WorldState.pose_jump`). Springt sie weiter als 30 m/s × Zeit seit der letzten Meldung (höchstens 1 s) + 4 m Spiel (waagerecht plus aufwärts, Fallen ist frei), sperrt der Server 0,3 s lang alle Aktionen dieses Gasts, die `_near` prüfen. Werte `Cfg.POSE_MAX_SPEED/_MAX_DT/_SLACK/_BLOCK`, alle [A] (eigene Absicherung, kein Originalwert). Die Position wird trotzdem übernommen (kein Ruckeln). Host-Log: „SPRUNG: …“ und „SPERRE: …“.
- Ausnahmen (`World._pose_grace`): Palmenwippe (Flugzeit + 1,5 s; hebt auch eine schon gesetzte Sperre auf, weil der Gast vor der Zusage losfliegt), Schrägaufzug (Fahrtdauer + 1 s), Konsole „befreien“ (1,5 s), Station betreten/verlassen und Sänfte ein-/aussteigen (1 s). Hochbeamen bewegt keine Spieler. Zurücksetzen nach Sturz unter die Welt: kurze Sperre, harmlos.
- Grenze: Gegen einen gezielt umgebauten Gast, der sich in kleinen Schritten bewegt oder nach dem Sprung 0,3 s wartet, hilft das nicht; es verhindert nur „von überall aus handeln“ in einem Schritt. Unter Freunden ausreichend.
- NET_PROTOCOL 106, Spielstand unverändert.
- Tests: Logik 1055/1055 (neuer Test `_jump0996_tests`, 4 Prüfungen), Netzwerk 229/229 (neuer Check „Sprunggrenze: direkt nach dem Sprung abgewiesen, kurz danach erlaubt“), zweimal hintereinander grün; Prüfsummen gleich, fails=0; im Host-Log nur die eine beabsichtigte Sperre. Kein EXE-Build. Uncommittet (0.9.82–0.9.96, Commit bei 0.9.100).

## Neu in 0.9.95 (Logik und Netzwerk getestet, gebündelt für 0.9.91–0.9.95)
- **Hantelbank und Laufband haben Upgrades wie im Original** [V vG 1:03:30 „Hantelbank · LEVEL 1/4“, vG 1:03:38 „Laufband · LEVEL 1/5“, Bilder `build/video_frames/upgrades0994/`]: „Trainingsgewinn“ ×1 → ×1,25 für 100 [V], weiter ×1,5/×2 für 400/1.200 [A]; gilt für Spieler (Minispiel-XP, `MachineSim.train_xp`) und Shabti. Namen und Texte eigen.
- Laufband zusätzlich „Bahnen“ 1 → 2 Shabti für 600 [V „einer hinter dem anderen“, „up to 2“]; die beiden Shabti laufen 0,55 m vor/hinter der Mitte [A] (`ShabtiSim.train_spot`, `Cfg.TREAD_LANE_GAP`). Spieler trainieren weiter einzeln je Gerät (im Original Bahnen nur für Shabti belegt). Neue Werte `Cfg.GYM_XP/_COST`, `TREAD_LANES/_COST`.
- Tooltip „Laufband · Stufe 1/5“ mit F-Zeile, ab Stufe 2 „XP ×1,25“ (Screenshot `build/shots/gym_tread.png` geprüft).
- Alte Spielstände: Geräte starten auf Stufe 1. NET_PROTOCOL 105, Spielstand unverändert.
- Tests: Logik 1051/1051 (neuer Test `_gym0995_tests`, 4 Prüfungen), Netzwerk 228/228 (HOST_HASH = CLIENT_HASH 1502663380, fails=0) – gilt gebündelt für 0.9.91–0.9.95. Kein EXE-Build (Nick: erst später). Uncommittet (0.9.82–0.9.95, Commit bei 0.9.100).

## Neu in 0.9.94 (Logik getestet, Tooltip per Screenshot; Netzwerk bei 0.9.95)
- **Ziegelkiste hat Upgrades wie im Original** [V vG 0:54:49, Fenster „LEVEL 1/6“, Bilder `build/video_frames/upgrades0994/`]: „Fassung“ 40 → 80 Ziegel für 80 [V], weiter 120/160 für 250/600 [A]; „Fangweite“ 2,2 → 3 m für 100 [V], weiter 3,8 m für 400 [A]. Namen und Texte eigen.
- Fangweite jetzt von der Kistenmitte bis zum Rand des Formgestells [A] (vorher 3,8 m Mitte–Mitte [A]); bündig angestellte Kisten fangen weiter. Neu `WorldState.crate_reaches`; `BeltSim.cap_of` liest die Fassung aus der Stufe; `Cfg.CRATE_RACK_RANGE` entfällt (neu `Cfg.CRATE_CAP_LV/_COST`, `CRATE_RADIUS/_COST`). Alte Spielstände: Kisten starten auf Stufe 1; Kisten mehr als 2,2 m vom Gestellrand fangen erst nach dem Upgrade.
- Preise jetzt belegt: Brieftaubenturm Schwarm 2.000 (vorher 2.500 [A]) und Fassung 1.500 (vorher 2.000 [A]) [V v5 2:25:09]; Goldschmelze Hitzeverlust 3 → 2 %/s für 2.500 (vorher 1.800 [A]) [V v5 2:19:24].
- Abgeglichen, unverändert: Lehmtrichter, Ziegelblide, Schlammschöpfrad, Lehmbagger, Schleifrad, Fayenceofen, Brennofen. Formgestell hat im Original keine Upgrades [V vG 2:05:15].
- Hantelbank/Laufband seit 0.9.95 umgesetzt: Hantelbank und Laufband haben Upgrades [V vG 1:03:30/1:03:38]: Trainings-XP ×1 → ×1,25 für 100 (je 4 Stufen), Laufband zusätzlich Bahnen 1 → 2 Trainierende für 600. Kein Fenster gefunden: Greifarm, Bänder, Palmenwippe, Ziegelspeicher-Rest, Teeküche, Wasserrad (nur Tooltip), Handkurbel hat keine Upgrades (Tooltip ohne F-Zeile [V v5 1:27:00]); F am Getriebe öffnet nur den Übersetzungsregler [V v5 1:28:33] – beides wie bei uns.
- NET_PROTOCOL 104, Spielstand unverändert. Tests: Logik 1047/1047 (neuer Test `_crate0994_tests`, 5 Prüfungen). Tooltip per Screenshot `build/shots/dry_crate.png` geprüft („Ziegelkiste · Stufe 1/6 · 0 / 40 Ziegel · fängt bis 2,2 m · F Upgrades“). Kein Netzwerk-/EXE-Lauf. Uncommittet (0.9.82–0.9.94, Commit bei 0.9.100).


## Neu in 0.9.93 (Logik getestet, Tooltip per Screenshot; Netzwerk bei 0.9.95)
- **Brennofen hat Upgrades wie im Original** [V vG 2:02:52, Fenster „LEVEL 1/7 · bezahlt aus der Teamkasse“, Bild `build/video_frames/brennofen/vG_2_02_52.png`, Bericht `build/video_frames/brennofen/BERICHT.md`]: „Glut“ +300 → +400 % für 1.000 [V], weiter +500/+600 % [A]; „Wärmekreis“ ×1 → ×1,2 für 800 [V] (3,4 → 4,1 m), weiter ×1,4/×1,6 [A]. Preise ab Stufe 2 [A] (2.500/6.000 bzw. 2.000/5.000). Namen und Texte eigen.
- `Cfg.BRENNOFEN_HEAT/_RADIUS` (+ Kosten), `MachineSim.UPGRADES.brennofen`, `WorldState.kiln_range`; Tooltip „Brennofen · Stufe 1/7“ mit F-Zeile, Reichweite und Faktor aus der Stufe. Alte Spielstände: Brennöfen starten auf Stufe 1.
- NET_PROTOCOL 103, Spielstand unverändert. Tests: Logik 1042/1042 (5 neue Prüfungen). Kein Netzwerk-/EXE-Lauf.


## Neu in 0.9.92 (Logik und Netzwerk getestet; EXE erst später)
- **Karren sinkt nicht mehr in die Steinrampe** (Bekanntes Problem): Der Server tastet mit einem Strahl den Boden unter dem geschobenen Karren ab (`World._trolley_ground`), nur ±1 m um die Höhe des Schiebers – so steigt er nicht auf Kisten oder die nächste Stufe. Screenshot `--ramps 1 --rampcart 1`: Karren auf 0,98 m statt 0,2 m.
- **Gerüstgeländer läuft nicht mehr durch Gebäude** (Bekanntes Problem): Geländer wird in Abschnitten zwischen den Pfosten gebaut; Abschnitte und Pfosten im Grundriss eines Gebäudes (`WorldState.build_rect`) entfallen. Neu aufgebaut bei jedem neuen/abgerissenen Gebäude (`World._refresh_deck_rails`, `WorldObjectView.deck_rail`). Screenshot `--demo 9000 --decks 1`: Geländer endet am Lager.
- NET_PROTOCOL 102, Spielstand unverändert. Tests: Logik 1038/1038, Netzwerk 228/228. Kein EXE-Build (Nick).


## Neu in 0.9.91 (Logik und Netzwerk getestet; EXE erst später, Nick)
- **Platzierung nach echtem Grundriss** (Nick: Bauelemente sollen nicht direkt aneinander oder ineinander stehen, wo es nicht nötig ist): Statt Kreisen um die Mitte (Abstand footprint + footprint − 1 m, ließ z. B. Polierrad, Wiegesieb, Palmenschleuder oder Schöpfrad ineinander ragen) prüft der Bau jetzt Rechtecke aus dem gemessenen Grundriss jedes Modells am Boden (`Cfg.BUILD_RECT`, je Seite einzeln, mit Drehung) und verlangt **0,3 m Lücke** [A] (`Cfg.BUILD_GAP`).
- **Ausnahme:** Formgestelle und Ziegelkisten dürfen bündig aneinander stehen (`Cfg.BUILD_FLUSH`), wie die Formreihen im Original [B v5 0:11:20]. Gestelle stehen jetzt dichter als vorher (3,1 statt 3,4 m).
- Teile in der Höhe (Trichterkopf, Schöpfarme) zählen nicht, sie dürfen über niedrige Gebäude ragen – sonst könnte ein Lehmtrichter mit 3,5 m Wurfweite kein Gestell mehr erreichen. Monumente: weiter alte Kreisregel (gemessen wurde nur ihr Bauzustand).
- Neu: `WorldState.build_rect`, `build_overlap`, `build_blocker` (in `World.placement_why`); Messwerkzeug Screenshot `--footprints 1`.
- Alte Spielstände: schon gebaute Gebäude bleiben stehen, auch wenn sie nach der neuen Regel zu dicht wären.
- NET_PROTOCOL 101, Spielstand unverändert. Tests: Logik 1038/1038 (neuer Test `_placement0991_tests`, 10 Prüfungen), Netzwerk 228/228. Kein EXE-Build (Nick: „erst später“).

## Neu in 0.9.90 (Logik, Netzwerk und EXE getestet; gilt gebündelt für 0.9.86–0.9.90)
- **Fehler behoben (aus 0.9.87/0.9.88):** Tooltips von Brennofen und Formgestell stürzten beim Hinsehen ab (`notes` fehlte im Tooltip, nur im Screenshot sichtbar, nicht in Logik-Tests). Jetzt wird `notes` in beiden Zweigen gesetzt; damit läuft auch der alte Hinweis „goldener Ziegel“ sicher.
- Screenshot-Schalter `--dryshow 1` (Formgestell mit Lehm, Brennofen, Ziegelkiste, Lehmtrichter, Ventilator): Bilder `build/shots/dry_rack.png`, `dry_kiln.png` geprüft – „Trocknung ×4,5 · Brennofen +300 %, Wedelständer +50 % (halb, weil zusätzlich) · Ziegel gehen in: Ziegelkiste · Lehm kommt von: Lehmtrichter“, Brennofen „Wärmt 1 Formgestell“.
- NET_PROTOCOL 100. Nicht committet (Nick: erst bei 0.9.100).
- Tests: Logik 1028/1028, Netzwerk 228/228, EXE 0.9.90.0 gebaut, EXE-Netzwerktest 228/228.

## Neu in 0.9.89 (Logik getestet; Netzwerk/EXE gebündelt bei 0.9.90)
- **Formgestell-Tooltip nennt, wohin die Ziegel gehen und woher der Lehm kommt** [V vG 2:04:01, vI 1:29:37]: „Ziegel gehen in: Ziegelkiste · Lehm kommt von: Lehmtrichter“ (auch Lehmschleuder, Schlammschöpfrad, Lehmbagger). Neue Funktion `WorldState.rack_links` mit denselben Reichweiten wie die Simulation; `PowerSim.dredger_reach` aus `dredger_targets` herausgezogen (Verhalten gleich).
- NET_PROTOCOL 99, Spielstand unverändert. Tests: Logik 1028/1028 (1 neue Prüfung). Tooltips aus 0.9.87–0.9.89 nicht per Screenshot geprüft. Kein Netzwerk-/EXE-Lauf.

## Neu in 0.9.88 (Logik getestet; Netzwerk/EXE gebündelt bei 0.9.90)
- **Formgestell-Tooltip listet die Trocknungsquellen** wie im Original [V vG 2:04:01, vI 1:29:37]: z. B. „Brennofen +300 %, Standventilator +50 % (halb, weil zusätzlich)“ – stärkste Quelle zuerst, jede weitere mit ihrer halbierten Wirkung. Neue Funktion `WorldState.dry_sources`, `fan_rate_at` rechnet daraus (Rechnung unverändert).
- NET_PROTOCOL 98, Spielstand unverändert. Tests: Logik 1027/1027 (1 neue Prüfung). Tooltip nicht per Screenshot geprüft. Kein Netzwerk-/EXE-Lauf.

## Neu in 0.9.87 (Logik getestet; Netzwerk/EXE gebündelt bei 0.9.90)
- **Brennofen wärmt bis 3,4 m** [V vG 2:01:43, Tooltip „3.4 m“; Bild `build/video_frames/0955/vG_2_01_43.png`]: vorher 2,4 m plus 1,2 m Zuschlag (Wert aus 0.6.0 ohne Videobeleg). Gemessen bis zur Gestellmitte [A]. Texte in Bauplan und Spielerdoku angepasst.
- Tooltip des Brennofens zählt die beheizten Formgestelle (`WorldState.kiln_racks`); das Original zählt dort „Formen“ – ob einzelne Formen oder Gestelle, ist nicht klar [A].
- Offen: Der Brennofen hat im Original ein Upgrade-Fenster (Taste F im Tooltip [V]), Inhalt nicht gesehen – bei uns keine Upgrades.
- NET_PROTOCOL 97, Spielstand unverändert. Tests: Logik 1026/1026 (2 neue Prüfungen). Kein Netzwerk-/EXE-Lauf.

## Neu in 0.9.86 (Logik getestet; Netzwerk/EXE gebündelt bei 0.9.90)
- **Gestopftes Loch zahlt nichts** [V vR 0:43:32]: Der Maurermeißel merkt sich die Zelle (`WorldState.holes`); Nachfüllen zahlt 0 Münzen und löscht die Marke. Der Hinweis beim Zielen zeigt 0 Münzen und erklärt es (`PlayerInteraction.gd`).
- **Schicht-Fertigbonus nur einmal** (`WorldState.layers_paid`) [A, eigene Regel]: vorher ließ er sich durch Meißeln und Nachfüllen wiederholen.
- Spielstand 12 (`Cfg.SAVE_VERSION`, `SaveSystem.migrate`): speichert holes und layers_paid; alte Stände: fertige Schichten gelten als bezahlt, keine Löcher. NET_PROTOCOL 96.
- Tests: Logik 1024/1024 (neuer Test `_holes0986_tests`, 3 Prüfungen). Kein Netzwerk-/EXE-Lauf.

## Neu in 0.9.85 (Logik, Netzwerk und EXE getestet; gilt gebündelt für 0.9.81–0.9.85)
- Kein neuer Code, nur Versionsnummer (GAME_VERSION 0.9.85, NET_PROTOCOL 95) und voller Testlauf. Tests: Logik 1021/1021, Netzwerk 228/228 (HOST_HASH = CLIENT_HASH 2470698871, fails=0), EXE-Build OK, EXE-Netzwerktest 228/228 (Hash gleich, fails=0).
- Commit und Push von 0.9.82–0.9.90 erst bei 0.9.90 (Nick, 07.12.2026).

## Neu in 0.9.84 (Logik getestet, Screenshots geprüft; Netzwerk/EXE gebündelt bei 0.9.85)
- **Shabti-Größe:** etwa halb so hoch wie die Spielerfigur [B v3 0:13:50, v5 3:03:11] (Nick: „So wie Orginal“): `ShabtiView.SIZE` 0,65 (≈ 1,0 m statt 1,55 m), Namensschild `LABEL_Y` 1,4, kleinere Kollision, Ladung hängt an der Figur. Sitz-/Schrubbrechnung am Polierstein auf SIZE umgestellt (`head_pitch`, `scrub_tool_z`, `ground_lift`; Test `_polish_pose_tests` angepasst).
- **Polierstein-Hocker** näher am Stein: `Cfg.WORK_SPOTS.polierstein` x 1,35 → 1,1 [A], damit der kleine Shabti den Ziegel erreicht.
- **Schleifrad** niedriger (`MachineModels._polierrad`): Balken ≈ 0,65 m statt 1,5 m (Schulterhöhe der Shabti) [A]. **Sänfte:** Tragstangen `Cfg.LITTER_POLE_Y` 0,62 statt 0,85 [A].
- **Hacke** nur noch bei Shabti ohne Job (wie im Video, „?“ über dem Kopf); Logik-Test erweitert.
- **Fehler behoben (aus 0.9.80):** Die Wegsuche schnitt bei manchen Lauftempi eine Gebäudeecke; jetzt erst zur eigenen Feldmitte, wenn der Schrägschritt nicht frei ist (`ShabtiSim.nav_aim`). Test läuft mit 5 Tempi.
- **Grafik:** Aufgaben aus der Shabti-Auswertung erledigt; offen nur Gehzyklus/Ziegeltragen (im Video nicht geklärt) [A]. NET_PROTOCOL 94, Spielstand unverändert.
- Logik 1021/1021. Nächster voller Test bei 0.9.85; Commit/Push von 0.9.82–0.9.85 dann.

## Vorher: 0.9.83 · Shabti tragen Hacke und Korb

## Neu in 0.9.83 (Logik getestet, Screenshots geprüft; Netzwerk/EXE gebündelt bei 0.9.85)
- **Hacke und Korb:** Shabti tragen eine Hacke über der rechten Schulter und einen kleinen Korb an der linken Seite [B v3 0:14:00], eigenes Aussehen (`ShabtiView.figure`, Knoten „Hacke“/„Korb“). Die Hacke zeigt sich nur beim freien Laufen/Stehen, nicht mit Last, bei Arbeitsbewegung oder im Sitzen (`ShabtiView.show_hoe`, neuer Logik-Test). In den Händen des Spielers ohne Hacke.
- **Nachbesserung 0.9.82:** Beim Tragen rücken die Ego-Hände unter Fuß- und Kopfende, der Shabti liegt quer auf beiden Händen, kein Schatten auf die Hände; bei anderem Werkzeug ausgeblendet (`ViewModel.gd`, `HAND_SHABTI`/`HAND_REST`).
- Neuer Screenshot-Schalter `--freeshabti T`. NET_PROTOCOL 93, Spielstand unverändert.
- **Offen (Grafik):** nur Größe der Shabti (Original 1/3–1/2 der Spielerhöhe [B]; ändert Arbeitsplätze/Sitzhöhen), wartet auf Nicks Entscheidung.
- Commit-Regel (Nick 07.12.2026): nur alle 5 Versionen committen/pushen; nächster Commit bei 0.9.85 (gilt für 0.9.82–0.9.85).
- Logik 1020/1020. Nächster voller Test bei 0.9.85.

## Neu in 0.9.82 (Logik getestet, Screenshots geprüft; Netzwerk/EXE gebündelt bei 0.9.85)
- **Shabti tragen:** Der getragene Shabti liegt waagerecht zwischen den Händen in der Ich-Ansicht, Kopf nach rechts, Gesicht zum Spieler [B v2 0:11:07] (`ViewModel.set_shabti`, `CARRY_SHABTI_SCALE` 0,22 [A]; Aufruf in `PlayerInteraction.gd`, zeigt den „next“-Shabti, Mausrad wechselt die Figur; Ziegelstapel in der Hand wird ausgeblendet).
- **Absetzen:** kurzer Goldfunkenstoß über dem Kopf [B v2 0:11:09] (`ShabtiView.apply`, `Fx.sparkle`, rein lokal). Das Original-Zeichen bewusst nicht übernommen (eigenes Aussehen).
- Neuer Screenshot-Schalter `--carryshabti T` (Material 0–3). Kein Logik-Test möglich (Autoloads fehlen unter -s). NET_PROTOCOL 92, Spielstand unverändert.
- **Offen (Grafik):** Werkzeug in der Hand beim Gehen [B v3 0:14:00]; Größe der Shabti (nur nach Rückfrage bei Nick).
- Logik 1019/1019. Nächster voller Test bei 0.9.85.

## Neu in 0.9.81 (Logik getestet, Screenshot geprüft; Netzwerk/EXE gebündelt bei 0.9.85)
- **Shabti-Figur näher am Original** (`ShabtiView.gd`, `figure(color, scale, tier)`; auch die Figuren am Shabti-Markt in `WorldObjectView.gd`): Gesicht in Materialfarbe statt Hautfarbe, große runde Augen, dicke Brauen, dunkler Mittelstreifen mit Goldkante am Bauch, runde Hände an den gekreuzten Armen (beim Tragen zeigen beide Hände nach vorn). Kopfbedeckung je Material: Ton/Gold gestreiftes Tuch, Fayence glatte dunkelblaue Haube mit schwarzen Locken (ohne Goldband/Zopf), Lapis Haube im Körperton mit Goldband. Aufbau nach [B v3 0:28:50, v3 0:13:50, v2 0:11:07], Farben und Formen eigen. Nur Darstellung, Spielstand unverändert. NET_PROTOCOL 91.
- **Offen (Grafik):** Größe der Shabti (im Original nur 1/3–1/2 der Spielerhöhe [B], bei uns größer; ändert Arbeitsplätze/Sitzhöhen, nur nach Rückfrage bei Nick), Werkzeug in der Hand beim Gehen [B v3 0:14:00] (waagerechtes Tragen und Absetzfunken seit 0.9.82 erledigt). Gehzyklus und Ziegeltragen im Video nicht geklärt.
- Logik 1019/1019. Nächster voller Test bei 0.9.85.

## Vorher: 0.9.80 · Shabti gehen um Gebäude herum

## Neu in 0.9.80 (Logik, Netzwerk und EXE getestet; gilt gebündelt für 0.9.76–0.9.80)
- **Wegsuche für Shabti**: Sie gehen um Gebäude herum statt hindurch. A*-Wegsuche (`AStarGrid2D`) auf dem Pyramidenraster (2,5 m) in `ShabtiSim` (`nav_aim`, `_nav_sync`, `_nav_line`, `nav_tile`, `NAV_PAD` = 8), aufgerufen in `_move`. Gebäudefelder aus `ws.obj_tiles` ohne Ebene; Start- und Zielgebäude sind begehbar; ohne Weg geradeaus wie früher. Wege je Ziel zwischengespeichert (`WorldState.nav`, `nav_block`, `nav_ver`, `obj_ver`, nicht gespeichert, kein SAVE_VERSION-Wechsel). Im Original laufen Shabti um Gebäude herum; genaue Wegwahl [A]. NET_PROTOCOL 90.
- Logik 1017/1017 (4 neue Prüfungen in `_nav0980_tests`), Netzwerk 228/228 (HOST_HASH = CLIENT_HASH 1410939910, fails=0), Build ohne Fehler (EXE 0.9.80.0), EXE-Test 228/228 (Hash 2925159290, fails=0). Nächster voller Test bei 0.9.85.

## Neu in 0.9.76 (Logik getestet; Netzwerk/EXE gebündelt bei 0.9.80)
- Kein Shabti-Name kommt doppelt vor (Wunsch Nick): `ShabtiSim.unique_name` (Markt-Angebote nehmen nur freie Namen), `dedupe` (bei Kauf und Umbenennen bekommt ein vergebener Name „II“, „III“ … bis „X“, danach Zahlen), `dedupe_all` (beim Laden alter Spielstände werden Doppelte durchnummeriert, der erste behält den Namen; kein SAVE_VERSION-Wechsel). Namen bleiben ägyptisch in lateinischer Schrift. NET_PROTOCOL 86.
- Logik 1005/1005 (4 neue Prüfungen in `_names0976_tests()`). Netzwerk/EXE nicht gelaufen (gebündelt bei 0.9.80).

## Neu in 0.9.79 (Logik getestet; Netzwerk/EXE gebündelt bei 0.9.80)
- **Klettern wie im Original** (Wunsch Nick): Läuft man gegen eine Stufe und liegt oben eine Kante in Reichweite (bis 2,8 m), schwingt sich die Figur in 0,6 s hinauf – erst schnell über die Kante (0,2 s), die Kamera nickt dabei nach unten, dann 0,8 m nach vorn aufsetzen; Hände bleiben in Ruhe, Eingaben solange aus [B v2 1:03:08–1:03:10, ein Fall]. Vorher schob es einen gleichmäßig mit 2,6 m/s hoch; das bleibt als Rückfall für Wände ohne erreichbare Kante. Werte `Cfg.MANTLE_*` (Dauer/Hub [B], Nicken 0,35 rad, Aufsetzen 0,8 m, Höchstkante 2,8 m [A]), `Cfg.mantle_offset`, `Player._ledge_top`. Gilt auch in der Sänfte.
- Logik 1013/1013 (5 neue Prüfungen in `_mantle0979_tests()`). Screenshot-Ablauf `--demo 5100 --climb 8` zu Fuß: je Stufe 0,6 s, 2,5 / 5,0 / 7,5 m erreicht; Bild mitten im Aufschwingen angesehen. Nicht von Hand gespielt. NET_PROTOCOL 89.

## Neu in 0.9.78 (Logik getestet; Netzwerk/EXE gebündelt bei 0.9.80)
- Die Prunksänfte klettert jetzt die Pyramidenstufen hinauf (Player.gd: Klettersperre in der Sänfte entfernt). Die vier Träger stehen auf der Pyramide jeweils auf der Stufe unter ihrem Platz (ShabtiSim.litter_bearer_pos, Anzeige in WorldObjectView._follow_rider). Klettern der Sänfte im Original nicht belegt [A]. Prüfung: Logik 1008/1008 (_litter0978_tests, 2 Prüfungen); Screenshot-Ablauf `--litter 1 --ride 1 --climb 8 --demo 5100 --tp 1` meldet „LITTER_CLIMB start_y=0.00 end_y=5.00“ (zwei Stufen hoch), Bild build/shots/saenfte0978.png angesehen. Nicht von Hand mit Tastatur gefahren.
## Neu in 0.9.77 (Logik getestet; Netzwerk/EXE gebündelt bei 0.9.80)
- Neue Taste **M** schaltet den Ton aus und an (Aktion „mute“ in `Settings.DEFAULT_KEYS`/`BINDABLE`, umbelegbar; `Settings.toggle_sound()` schaltet den vorhandenen Schalter „Ton an“ um und speichert; HUD zeigt kurz „Ton aus“/„Ton an“; im Chat wirkt M nicht). Hilfe-Abschnitt „Ton“ in `SettingsMenu.help_text()`. Löst bekanntes Problem „keine Taste zum Stummschalten“.
- Logik 1006/1006. Netzwerk/EXE nicht gelaufen (gebündelt bei 0.9.80). NET_PROTOCOL 87.

## Neu in 0.9.75 (Logik, Netzwerk und EXE getestet; gilt gebündelt für 0.9.71–0.9.75)
- Shabti tragen Ziegel und Lehm jetzt mit nach vorn gestreckten Armen unter der Ladung statt verschränkt (`ShabtiView.arm_pose`, Arme heißen `ArmL`/`ArmR`). Eigenes Aussehen, nur Darstellung. Screenshot-Schalter `--sload 1` in `tests/Screenshot.gd`; Bild `build/shots/arme0975.png` angesehen. NET_PROTOCOL 85.
- Logik 1001/1001, Netzwerk 228/228 (Hash 167922679, fails=0), EXE 228/228 (Hash 390669864, fails=0). Nächster voller Test bei 0.9.80.

## Neu in 0.9.74 (Logik getestet, Screenshots geprüft; Netzwerk/EXE gebündelt bei 0.9.75)
- Shabti-Kopftuch aus runden Formen (Halbkugel-Haube, Goldband, gestreifte Kapsel-Laschen, Behang mit Goldzopf) statt Klötzen; gleiche Streifen-Textur wie das Kopftuch des Spieler-Avatars (Textur nach `WorldBuilder.stripes` verschoben, Avatar nutzt sie mit). Eigenes Aussehen, nur Darstellung, kein Spielstandwechsel.
- Fehler behoben: Sprechblasen der Shabti (z. B. Streik-Rufe) lagen auf fester Höhe 2,2 m und überdeckten das zweizeilige Namensschild „Name / STREIK“; jetzt `ShabtiView.bubble_height()` = Schildhöhe + 0,55 m, wandert im Sitzen mit.
- Außerdem (Commit 6dfb22e): `SaveSystem` meldet defekten Spielstand als klare Warnung mit Dateiname statt Engine-Fehler „Parse JSON failed“.
- Logik 1000/1000. Screenshots `build/shots/kopftuch0974.png`, `kopftuch0974b.png`. Kein Netzwerktest/EXE (gebündelt bei 0.9.75). NET_PROTOCOL 84.

## Neu in 0.9.73 (Logik getestet; Netzwerk/EXE gebündelt bei 0.9.75)
- Shabti-Animationen in `scripts/world/ShabtiView.gd` (eigenes Aussehen, ohne Videovorlage, nur Darstellung, Spielstand und Protokoll-Logik unverändert): **Watschelgang** beim Laufen (Hüpfer je Schritt, Seitenschwanken, leichte Vorlage; mit Last/Lehm zurückgelehnt), **Blinzeln** (alle 3,5 s für 0,15 s, je Figur versetzt; beim Dösen/Stolpern Augen zu), **Umschauen** im Leerlauf (Kopf dreht sich langsam), **Kopfschütteln** beim Streik in Schüben. Augen sind jetzt ein eigener Knoten „Kopf/Augen“.
- Logik 998/998 (6 neue Prüfungen in `_anim0973_tests()`). Nicht mit Fenster angesehen, kein Netzwerktest/EXE (nur alle 5 Versionen, Nick). NET_PROTOCOL 83.

## Neu in 0.9.72 (Logik getestet; Netzwerk/EXE gebündelt bei 0.9.75)
- Eigene **Hintergrundmusik**, komplett berechnet (`scripts/core/MusicGen.gd`): tiefer Bordun (D/A), gezupfte Melodie in Hijaz-Tonleiter auf D (Aufbau A B A' B', Schluss auf dem Grundton), leise Rahmentrommel; Loop ≈ 53 s ohne Knacken an der Naht. Wird beim Start im Hintergrund berechnet (≈ 2,7 s), läuft über den neuen Bus „Musik“; Regler „Musik“ unter Einstellungen → Audio, Standard 0,3 (leise). Stil eigene Wahl [A].
- Logik 992/992 (6 neue Prüfungen in `_music_tests()`). Nicht angehört (kein Lautsprecher-Zugriff), nicht mit Fenster gestartet; Hörprobe: `build/musik_0972.wav`.

## Neu in 0.9.71 (Logik getestet; Netzwerk/EXE gebündelt bei 0.9.75)
- Shabti bedienen die Ziegelblide schon seit 0.9.51 (Schützenplätze). Neu sind die zwei Original-Eigenschaften dazu, mit eigenen Namen: **Falkenauge** (Eye of Horus, lädt 25 % schneller nach [V vI 0:27:06]) und **Schreckhaft** (Gun-Shy, lässt sich nicht an Ziegelblide oder Lehmschleuder einsetzen [V v3 0:30:06]; ob er auch Abstand hält, ist nicht belegt [A]). Die beiden schließen sich aus.
- Logik 986/986 (4 neue Prüfungen in `_tribok_upgrade_tests()`). Netzwerk und EXE nicht neu getestet (nur alle 5 Versionen, Nick).

## Neu in 0.9.70 (Logik, Netzwerk und EXE getestet)
- Große Pyramide erst nach einer gekrönten normalen Pyramide wählbar [B vR 1:02/8:03/51:52], Entscheidung von Nick 06.12.2026. Merker `Settings.grand_unlocked` (settings.cfg, Abschnitt game) wird in `World.ev_crowned` gesetzt (Host und Gäste, Meldung „Große Pyramide freigeschaltet“). Ältere Spielstände zählen mit: Hauptmenü prüft beim Öffnen von „Neue Welt“ `SaveSystem.classic_crowned(SaveSystem.list_worlds())` (neu `SaveSystem.is_crowned`, Feld „crowned“). Gesperrt: Eintrag ausgegraut. Beitreten in eine große Welt bleibt immer möglich; Testläufe (--autotest) schreiben die Einstellungen nicht.
- Spielerzahl bleibt 8 (Nick bestätigt). 5 neue Prüfungen in `_grand_tests()`. Hilfe-Text ergänzt. Protokoll 81.
- Nicht per Bild geprüft: Hauptmenü mit gesperrtem Eintrag (Screenshot-Werkzeug startet immer als Host).
- Logik 982/982, Netzwerk 228/228 (Hash 3609337586, fails=0), EXE 228/228 (Hash 2358636475, fails=0) – gilt gebündelt für 0.9.69–0.9.70.

## Neu in 0.9.69 (Logik und Beitritt getestet)
- Große Pyramide (43 Schichten, 105.995 Ziegel) war im Hauptmenü schon wählbar, bisher nur Geometrie getestet. Neu `_grand_tests()` (9 Prüfungen): Plätze, Schicht 1 = 7.225 / Schicht 3 = 6.561 [V vR 0:30:03], Ziegelwert Spitze 100, kein Startgebäude auf der Grundfläche, Setzen/Speichern/Laden/Gast-Snapshot, Außenring Schicht 1 = 336 Ziegel und Gravierter Fries 60.480 [V vR 0:48:14] (bestätigt die 0.9.68-Posten).
- Fehler behoben: Felsen konnten auf der Grundfläche der Großen Pyramide liegen; neu `WorldBuilder.in_pyramid_area()` (klassische Szenerie unverändert).
- Neu: Host-Schalter `--layers 43` (Main.gd) und Beitrittstest `tools
ettestgross.ps1` (Host + 2 Gäste): jeder Gast `roster=3 players=3 layers=43 total=105995 placed=105995`. Screenshot `build/shots/gross0969.png` (`--layers 43 --finish 1`) sauber.
- Offen (Nick entscheidet): Original schaltet die Große Pyramide erst nach einer fertigen normalen Pyramide frei [B vR 1:02/8:03/51:52], bei uns frei wählbar; Original-Patch 0.42 erlaubt 16 Spieler, wir bleiben bei 8.

## Neu in 0.9.68 (Logik, Netzwerk und EXE getestet; gebaut vom Opus-Agenten, geprüft von Claude)
- Zwei neue Posten auf der Krönungstafel (Architektentisch-Beleg [V vR 0:48:14/0:48:54]): **Gravierter Fries** (alle Randziegel einer Schicht geschnitzt) 180 je Ziegel [V], **Goldener Ring** (alle Randziegel einer Schicht golden) 160 je Ziegel [A] (Video: 54.260 bei 336 Ziegeln ≈ 161,5, nicht ganzzahlig). Es zählt je Posten die tiefste volle Schicht (ohne Spitze); zusätzlich zu Zierband und Gold in den Mauern. Code: `Prestige.full_ring`, Tests `_full_ring_tests()` (11 Prüfungen).
- Die 336 Ziegel „Lage 1“ im Video gehören zur **Riesenpyramide** (Video vR, 43 Ebenen); unsere unterste Schicht hat 200 Randziegel (Fries dort 36.000 statt 60.480). Kein Fehler, nur anderes Pyramidenmaß.
- Per Bild geprüft: Krönungstafel zeigt beide Posten (Fries +36.000, Ring +30.720), Namen lesbar; neuer Screenshot-Schalter `--prestige 1`. Protokoll 79.
- Logik 968/968, Netzwerk 228/228 (Hash 292630443, fails=0), EXE 228/228 (Hash 3265539925, fails=0) – gilt gebündelt für 0.9.67–0.9.68.

## Neu in 0.9.67 (Händlerkarten Shabti-Tausch und Gunst des Händlers)

## Neu in 0.9.67 (Logik und Netzwerk getestet; gebaut vom Opus-Agenten, geprüft von Claude)
- **Shabti-Tausch** („Goldwandlung“, 1.300 Münzen + 1 Shabti [V vR 0:40:36]): Der Shabti wird als Ware am Kai abgeliefert (aus den Armen); der nächste Shabti in den Armen ohne Blattgold wird zum Gold-Shabti und bleibt in den Armen. Neue Eigenschaft „Blattgold“: „überall 20 % besser“ [B vR 40:36–41:07, Beispielwert], wirkt bei allen Arbeitsplätzen mit Eigenschaften, beim Bauen und Schöpfen, nicht beim Training. Werte werden auf Gold-Mindestniveau angehoben, schlechte Eigenschaften fallen weg [A] (Lohn steigt auf Gold-Stufe). Karte wird angeboten, wenn das Team einen Shabti ohne Blattgold hat [A]. Blattgold gibt es nie auf dem Markt. Per Konsole (`karte`) abgelehnt, da sie erst beim Abliefern wirkt.
- **Gunst des Händlers** („Feilscherglück“, Preis 1.000 bei 4.467 Ziegeln [A], Wirkung [V vR 42:28]): 10 Min. lang kostet der Gong am Shabti-Markt 0 Münzen (Knopf „GONG · gratis“); ein freier Schlag macht den nächsten bezahlten nicht teurer [A].
- Tests: neue `_trader0967_tests()` (22 Prüfungen), Netzwerk `TEST_SWAP`/`TEST_FAVOR`. Protokoll 78, keine Spielstand-Migration.
- Logik 957/957, Netzwerk 228/228 (Hash gleich, fails=0); EXE-Test beim nächsten gebündelten Lauf. Per Bild geprüft: Kartenmenü, Gold-Figur (golden statt türkis), Lieferanzeige im HUD (`build/shots/`); Kartenname auf „Goldwandlung“ gekürzt, weil er im HUD abgeschnitten war; neuer Screenshot-Schalter `--armgold`.
- Offen: Ob die Gold-Anhebung den Lohn erhöhen soll, ist Annahme [A] – Nick prüfen lassen. Hilfe-Text in `SettingsMenu.gd` nicht erweitert.


## Neu in 0.9.66 (Logik getestet, Screenshots geprüft)
- Händlerkarte „Honig“ (1.550 bei 4.467 Ziegeln [V vR 0:40:36]) schaltet die Zutat im Teeküchen-Vorrat frei; eigenes Honigtopf-Icon.
- Wirkung von Honig, Gerste, Ziegenmilch steht in keinem Video: drei eigene Rezepte als [A], damit das Rezeptbuch die 6 Plätze [V] füllt: Honigwasser (Wasser + Honig, Laufen +15 %), Gerstentrunk (Wasser + Gerste, Schöpfen +20 %), Milchtee (Tee + Ziegenmilch, Hitze ×0,7). Zwiebeln/Rettich bleiben ohne Karte und Rezept (nirgends gesehen).
- Preis-Test: Toleranz berücksichtigt jetzt den schwankenden Münzanteil. Screenshot-Hilfe: `--menu herd` öffnet das Teeküchen-Menü (`--cam` in Anführungszeichen, nicht mit Minus beginnen).
- Netzwerk-Test: Zierband-Prüfung an 0.9.65 angepasst (Wert = Länge × 250, vorher fester Betrag).
- Protokoll 77. Logik 937/937, Netzwerk 226/226 (Hash 3293769878, fails=0), EXE 226/226 (Hash 1331715658, fails=0) – gilt gebündelt für 0.9.64–0.9.66.
- Noch offen: Karten „Shabti-Tausch“, „Gunst des Händlers“; Sun-of-Ra- und Handschuh-Preise im Video (1.050 / 4.600) sind reine Münzvarianten, Formel unklar.


## Neu in 0.9.65 (Logik getestet)
- Bildauswertung vR durch den Agenten (`docs/REFERENZ_VIDEOS.md`, „vR – Bildauswertung durch den Agenten“): Zierband zählt jetzt 250 je Ziegel der Reihe [V vR 0:48:14: 336 Ziegel → +84.000] statt festen 7.500 (bei 30 Ziegeln unverändert). Koloss 6.000 jetzt [V]. Protokoll 76. Logik 930/930.
- (Überholt: Ring/Fries seit 0.9.68, Eile seit 0.9.120, Sun of Ra/Handschuhe-Münzvarianten seit 0.9.122 gebaut.) Neu gesehen, damals noch nicht gebaut: „Goldener Ring“ und „Gravierter Fries“ als eigene Posten im Architektentisch; Händlerkarten Honig 1.550 / Sirup 1.650 (Mittagsherd-Freischaltung), Shabti-Tausch 1.300 + 1 Shabti, Sun of Ra 1.050, Vergoldete Handschuhe 4.600; Pharaos Eile ×1,5 (Rechnung unklar); Gunst des Händlers.

## Neu in 0.9.64 (Logik getestet)
## Neu in 0.9.64 (Logik getestet)
- Bekanntes Problem: Spielstände aus 0.9.63 und älter laden `tribok_placed`/`tauben_placed` mit 0; schon geworfene Ziegel zählen für Schleuderkunst/Federpost nicht mit.
- Goldchance 0,5 % von [V] auf [B] herabgestuft (nur Aussage im Video).
- Prestige-Tafel [V vR 0:49:00]: drei neue Multiplikatoren, die mit Handarbeit/Flotter Dynastie multipliziert werden – „Gesindewerk“ ×1,05 (70 % von Shabti gesetzt), „Schleuderkunst“ ×1,1 (25 % von Ziegelbliden), „Federpost“ ×1,05 (15 % von Brieftauben). Dafür zwei neue Zähler im Spielstand (`tribok_placed`, `tauben_placed`, ältere Stände laden mit 0, kein Migrationsschritt).
- Video vR liegt jetzt in `Videos/` (Kürzel `vR`, `vT` in `tools/frames.ps1` ergänzt); Bildwerte in `docs/REFERENZ_VIDEOS.md` „vR – Bildprüfung“.
- Protokoll 75. Logik 930/930; Netzwerk/EXE beim nächsten gebündelten Lauf.

## Neu in 0.9.63 (getestet)
- Bildauswertung v5/vG/vT/vI (`build/video_frames/ups2/`, Abschnitt „Videoauswertung 0.9.63“ in `docs/REFERENZ_VIDEOS.md`): Polierrad 0,9 → 0,6 s 8.000 (vorher 4.000 [A]); Wiegesieb Gold 3,0 → 3,4 1.500, Tonbehälter 24 → 48 kg 2.000, Schale 250 → 500 1.500; Tribok Salve ×2 2.000, Reichweite ×1,65 9.000; Schlammrad-Takt 0,4 → 0,25 s 2.500; Tonschöpfer ×1,5 → ×2 9.000 (letzte Stufe jetzt 20.000 [A]).
- Neues Video vR (Trymacs, Riesenpyramide, nur Transkript): goldener Ziegel aus der Form 1 von 200 („0,5 %“, [B] – im Video nur gesagt) statt 1 von 400 [A]. Weitere Funde (Riesenpyramide mit 43 Ebenen, Prestige-Boni für Tauben/Katapulte, Händlerkarten Shabti-Tausch und Gunst des Händlers) nur dokumentiert – offene Aufgaben unten.
- Export: `auto-allow/`, `.mcp.json`, `specs/`, `.specify/` und `Claude outputs/` kommen nicht mehr in die EXE.
- Protokoll 74. Logik 923/923, Netzwerk 226/226 (Hash 1362580008, fails=0), EXE 226/226 (Hash 2867307567, fails=0) – gilt gebündelt für 0.9.61–0.9.63. GitHub-Release v1.5.

## Neu in 0.9.62 (Logik getestet, Screenshot geprüft)
- Erste Spec nach Spec Kit: `specs/001-shabti-polierstein-haltung/` (Spec, Plan, Tasks). Nur Ansicht, keine Spiellogik.
- Shabti am Polierstein: Vorneigung 11–19° zum Ziegel, Schrubber liegt an der Ziegelfläche an (statt hineinzuragen), Kopf blickt auf die Ziegelmitte, Sockel sinkt beim Neigen nicht ein, Hinsetzen/Aufstehen weich in 0,4 s statt Sprung.
- Podest als Holzpodest mit Stufen und Leisten (eigenes Aussehen).
- Screenshot-Schalter `--pworker` setzt Geld, damit die Shabti nicht streiken.
- Spec Kit 1.4.8 und Verfassung 2.1.0 (`.specify/`) ins Git aufgenommen.
- Protokoll 73. Logik 912/912; Netzwerk/EXE beim nächsten gebündelten Lauf.

## Neu in 0.9.61 (Logik getestet)
- Arbeitsposten [V v2 1:06:37, 1:06:55, 0:43:08]: Plätze 3 → 4 kostet 800 (vorher 600 [A]), Radius 18 → 24 m kostet 1.000 (vorher 900 [A]). Damit sind alle Arbeitsposten-Preise belegt.
- Videoauswertung v2/vS komplett, v3 bis 0:33, vI bis 1:21: Druckerpresse Stufe 1 bestätigt. Nicht zu sehen: Stufe 2+ von Druckerpresse, Polierrad, Goldtiegel, Siebschale, Wiegesieb; Ventilator Stufe 4; Schlammrad 3–5; Tribok-Spitzenpreise; Folgepreise Tontrichter/Lehmbagger – bleiben [A].
- GitHub-Release v1.4 (Stand 0.9.60) veröffentlicht.
- Protokoll 72. Logik 907/907; Netzwerk/EXE beim nächsten gebündelten Lauf.

## Neu in 0.9.60 (getestet)
- Videoauswertung `build/video_frames/0960/BERICHT_0960.md` (27 Einzelbilder v5/vG/v3): Doppelgriff II kostet 2.500 [V v3 0:49:30] (vorher 1.200 [A]). Bestätigt: Folgepreise Ventilator, Formenregal, Lehmhaufen, Schlammrad, Handkurbel; Polierrad 2,0 s; Drehzahlräder.
- Peitsche: vG 1:41:06 und v5 0:54:08 zeigen 50 bzw. 98 bei Besitz 3 (Grundpreis 50); das neueste Video vT 1:05:14 zeigt 40 – bleibt 40, ältere Fassung vermerkt.
- AutoTest: Lehmbagger-Gussweite kostet jetzt 300.
- Protokoll 71. Logik 906/906, Netzwerk 226/226 (Hash 4060045102, fails=0), EXE 226/226 (Hash 1117706150, fails=0) – gilt gebündelt für 0.9.59–0.9.60.

## Neu in 0.9.59 (getestet mit 0.9.60)
- Videoauswertung `build/video_frames/0959/BERICHT_0959.md` (v5 0:00–1:12, vG ab 1:11, vI ab 1:21).
- Ziegelblide: 60 Ziegel, Salve bis 12, 63 m [V v5 0:51:27] (vorher 20/5/30 m [A]); Korb ×1,5 → ×2,5 für 3.500, Reichweite Spitze ×1,65 [V vI 1:32:21].
- Brieftaubenturm: Upgrades Schwarm ×1/1,5/2,2 und Fassung ×1/2/3 (LEVEL 1/5), letzte Stufen 6.000 / 5.000 [V vI 1:44:03], erste Stufen 2.500 / 2.000 [A]; Grundwerte 24 Ziegel und 54 m [B vI 1:45:13].
- Lehmbagger: Gussweite 3,5 → 4,5 m kostet 300, Wurftakt 0,4 → 0,25 s kostet 800 [V vI 1:42:06].
- Offen: Basarkarte „Hebegurt“ (Trainings-XP ×4 für 300, v5 0:36:16) ist vermutlich eine ältere Fassung der Kupfergewichte – nicht übernommen. Tribok-Takt 4,3 s bei 2 Schützen [V] noch nicht nachgerechnet.
- Protokoll 70. Logik 905/905. Netzwerk/EXE: beim nächsten gebündelten Lauf.

## Neu in 0.9.58 (getestet)
- Videoauswertung `build/video_frames/0958/BERICHT_0958.md` (v5 Drehzahlräder, Basar, Nilhändler).
- **Drehzahlräder stufenlos** [V v5 1:30:10 „Auf ×1.75 gesetzt“, „8 → 14 U/min · 128 → 73 Belastung“]: Regler im Raster 0,25 [A] innerhalb der Grenzen der Stufe (÷2…×3, ÷4…×5, ÷8…×8). Server rundet und begrenzt (`PowerSim.gear_clamp`).
- **Basar** [V v5 1:13:43, 2:36:12]: Talgachsen II 1.500 (vorher 1.200 A); Greifzange II 100 für 15 m (vorher 200 A); Amphore Stufe III 16 kg, 900 g alle 0,13 s, frei ab 5.002 Ziegeln (vorher 12 kg A), höhere Stufen 24/32/40 kg [A].
- Nilhändler-Karten bei v5 2:28:34 stimmen mit der Referenz.
- Protokoll 69, SAVE_VERSION 11. Logik 901/901, Netzwerk 226/226 (Hash 49379676, fails=0), EXE 226/226 (Hash 1865633318, fails=0) – gilt gebündelt für 0.9.56–0.9.58.

## Neu in 0.9.57 (getestet mit 0.9.58)
- Videoauswertung `build/video_frames/0957/BERICHT_0957.md` (vS 0:31–0:51, vG 0:10–1:11, v5 1:12–3:06 grob).
- **Standventilator-Upgrades** [V v5 2:47:25–32 „LEVEL 3/7“]: Fächerkraft +100/+150/+200 % für 60/250 [V], Stufe 4 +250 % für 800 [A]; Windreichweite 4,5/5/5,5/6,5 m für 100 [A]/200/800 [V]. Trockenbonus, Kegel, Kegelanzeige und Tooltip nutzen die Stufe; F öffnet das Upgrade-Fenster.
- **Tontrichter-Kapazität** 40 → 80 kg für 900 [V v5 1:43:29]; Stufe 4 120 kg für 2.500 [A].
- Nicht gefunden: Druckerpresse/Siebschale/Lehmbagger ab Stufe 2, Arbeitsposten-Preise 3 → 4 und 18 → 24 m, Lehmtrichter-Grundpreis, Formen auf Bändern, Tonschöpfer-Werte.
- Protokoll 68, SAVE_VERSION 11. Logik 897/897. Netzwerk/EXE folgen gebündelt.

## Neu in 0.9.56 (Logik getestet, Netzwerk 226/226)
- **Arbeitsbereich ab Bau 6 m** [V v2 1:06:53 „Arbeitsbereich 6 m“, 1:06:56 „within 6 m“]: Ein neuer Arbeitsposten bekommt `area = 6` (`Cfg.POST_AREA_START`); mit dem Regler bis zum gekauften Radius erweiterbar. Alte Spielstände ohne Feld behalten den vollen Radius.
- Protokoll 67, SAVE_VERSION 11. Logik 893/893. Netzwerk- und EXE-Test laufen ab jetzt gebündelt alle paar Versionen (Nick, 06.12.2026).

## Neu in 0.9.55 (getestet)
- Videoauswertung 0955, Bericht `build/video_frames/0955/BERICHT_0955.md`, Funde in `docs/REFERENZ_VIDEOS.md`.
- Arbeitsposten [V v2 1:06:56 „LEVEL 5/6“]: Plätze 2/3/4/6 (vorher 2/3/4/5 [A]), 4 → 6 Plätze kostet 2.500 [V], 3 → 4 bleibt 600 [A]; Radius 14/18/24 m (vorher 22 [A]), 18 → 24 m nicht lesbar, bleibt 900 [A]. Bauplantext „bis zu 6“.
- Tontrichter [V vG 2:07:13–19]: Wurfintervall 0,6/0,45/0,3/0,2 s für 250/1.000/3.500; Wurfweite nur 3 Stufen 3,5/4,5/6 m für 300/1.200; Kapazität 4 Stufen (20 → 40 kg für 200 [V], 60/80 kg und 600/1.500 [A]). Zusammen weiter LEVEL x/9. Alte Spielstände: zu hohe Stufen werden beim Laden gekürzt.
- Bestätigt ohne Codeänderung: Kiste ×1,1, Ziegelspeicher 300 × 1,4 (420 bei Besitz 1; Widerspruch aus offener Aufgabe 12 aufgelöst), Greifarm 1.800, Polierrad 1.215 bei Besitz 1, Arbeitsposten 3. Stück 360.
- Nicht gefunden: Formen auf Bändern, Stufe 2+ anderer Maschinen, Tonschöpfer (Ton pro Wurf, Takt, zweiter Shabti), Zierband-Details (Markierung läuft in v2 1:14:02 um eine Ecke [B]).
- Protokoll 66, SAVE_VERSION bleibt 11.
- Logik 892/892, Netzwerk 225/225 (HOST_HASH = CLIENT_HASH 1064789968, fails=0), EXE 225/225, HOST_HASH = CLIENT_HASH 3984418754, fails=0; Gerüstpreis- und Beuge-Prüfpunkt im AutoTest stabiler gemacht (fielen im EXE-Test zufällig aus).


## Neu in 0.9.54 (getestet)
- Regler „Arbeitsbereich“ am Arbeitsposten (Fenster mit F): 4 m bis zum gekauften Radius [V]; ohne Regler gilt der volle Radius. Der Server prüft und begrenzt (`req_post_area`). Feld `area` am Objekt, wird mitgespeichert (SAVE_VERSION bleibt 11).
- „Kräftiger Bau“ zählt in den Armen wie zwei Shabti [V v2 0:10:30]. Neu: getragene Shabti bremsen den Spieler, 5 % je Shabti [A], nie unter halbes Tempo [A] (`Cfg.CARRY_SHABTI_SLOW`, `CARRY_SHABTI_MIN`, `TRAIT_HEAVY_ARMS`, `WorldState.arms_weight`). „Federgewicht“ (zählt halb) gibt es im Spiel weiter nicht.
- Ausdauer/Fähigkeit wachsen nach derselben XP-Kurve wie das Training (`Cfg.shabti_xp_need`, z. B. Wert 5 → 218 XP); jeder Arbeitsschritt bringt 4 XP [A] (vorher 12 Schritte × Wert). Das Profil zeigt beim nächsten wachsenden Wert „(x / y XP)“.
- Protokoll 65, SAVE_VERSION 11. Screenshot `build/shots/v0954_bereich.png` geprüft.
- Logik 889/889, Netzwerk 225/225 (HOST_HASH = CLIENT_HASH 2558069283, fails=0), EXE 225/225 (Hash 465629602, fails=0).
- Bauplantext Arbeitsposten an die Upgrades angeglichen: 2 Plätze, mit Upgrades bis 5 [V „LEVEL 1/4“].

## Neu in 0.9.53 (getestet)
- Nachgeholte Fenster (vG Antrieb, vS Förderbänder, vG Shabti-Profile 1:03–1:20, Transport-Schwellen), Bericht `build/video_frames/0953/BERICHT_0953.md`, Funde in `docs/REFERENZ_VIDEOS.md`.
- Shabti haben eine eigene XP-Kurve [V vG 1:10–1:15]: Wert 2→147, 3→174, 4→197, 5→218, 6→237, 7→255, 8→271, 9→287, 10→301 XP; außerhalb ≈ 16 + 90·√Wert [A]. Vorher galt die Spielerkurve (100·1,22^Wert); Training dauert bei hohen Werten deutlich kürzer (Wert 7: 255 s statt 402 s bei ×1). Das Shabti-Profil zeigt „x / y XP“. Wachstum von Ausdauer/Fähigkeit durch Arbeit unverändert (eigene Zählung).
- Neue gute Eigenschaft „Kräftiger Bau“ (eigener Name) [V vG 1:14:55]: kurbelt (Handkurbel 8 → 8,8 U/min, Belastung 64 → 70,4) und schleift am Schleifrad 10 % kräftiger. „Zählt beim Tragen wie zwei Shabti“ [V v2 0:10:30] ist nicht gebaut.
- Greifarm (Zahnradhand) frei ab 3.200 statt 3.800 [V vG 0:57:00]; Nil-Kai 2.000 stand schon so. Die alte Angabe „3.800 [V v3 0:34:36]“ war falsch (Bild zeigt die Ton-Seite) und ist in der Referenz korrigiert.
- Bestätigt ohne Änderung: Antrieb-Preise vG 1:40:48 (Welle 4, Getriebe 30, Handkurbel 120, Tretrad 700) und Schwellen, Förderbänder-Seite vS 0:40:12.
- Nicht übernommen (zu wenige Proben): Wertespannen Fayence 4–7 (bei uns 4–8), Marktpreise einzelner Profile.
- Protokoll 64, SAVE_VERSION 11. Kein Screenshot.
- Logik 880/880, Netzwerk 224/224, EXE-Test 224/224.
- Die drei offenen Fragen (Arbeitsbereich-Regler, zählt wie zwei, Arbeits-XP angleichen) hat Nick am 06.12.2026 mit Ja beantwortet, umgesetzt in 0.9.54.

## Neu in 0.9.52 (getestet)
- Nachgeholte Fenster aus 0.9.51 (vG, vS, v3), Bericht `build/video_frames/0952/BERICHT_0952.md`, Funde in `docs/REFERENZ_VIDEOS.md`. Korrektur zur Zeitlesung: Ein Bogenfeld mit Start S und Schritt T zeigt das Bild bei S + k·T + T/2.
- Arbeitsposten hat Upgrades [V vG 0:41:01, LEVEL 1/6]: Plätze 2 → 3 für 250 (Stufen 2/3/4/5; weitere Preise 600/1.500 [A]), Arbeitsradius 14 → 18 m für 300 (Stufen 14/18/22 m, 22 m für 900 [A]). Grundradius 12 → 14 m [V].
- Glasurofen: Glasurzeit Stufe 2 → 3 = 2 → 1,4 s für 7.000 [V vS 1:00:45] (vorher 1,5 s für 5.000 [A]); Stufe 3 → 4 jetzt 1,0 s für 15.000 [A].
- Basar: Kupfergewichte Stufe III ×10 kostet 1.500 [V vG 1:40:20] (II jetzt 500, IV/V 4.000/10.000 [A]); Trockenkunde II 40 % für 800 [V] (III 3.000 [A]); Greifzange III 22 m für 450 [V vS 0:35:15]. „Schweißband“ im Basar = unsere Kupfergewichte Stufe I (60, ×2), nichts Neues.
- Freischaltschwellen (Ziegel): Antrieb [V vS 0:31:45] Welle, Getriebe, Handkurbel 2.500; Tretrad 2.800; Wellenaufsatz 3.000; Tempo-Zahnräder 3.200; Nil-Wasserrad 3.500 (vorher 1.500/2.500/2.000 ohne Beleg). Brennofen 800, Schlammrad 1.500, Topfblasebalg 3.600 [V vG 0:46:20] (vorher 2.000/2.000/2.500).
- Bestätigt ohne Änderung: Ausruhen-Seite, Transport-Seite (Wagen 60, Lagerhaus 300, Arbeitsposten 300 bei Besitz 1), Siebschale v3 0:53:40, Standventilator 44 bei Besitz 1. Nil-Kai-/Zahnradhand-Schwelle unleserlich, nicht geändert.
- Protokoll 63, SAVE_VERSION unverändert 11. Kein Screenshot.
- Logik 876/876, Netzwerk 224/224 (neu: Gast kauft Arbeitsradius), EXE-Test 224/224.
- Offen: Regler „Arbeitsbereich“ am Arbeitsposten (Original „Work Range“ 4 m bis Radius, Standard ganzer Radius) nicht gebaut; Antrieb-Seite vG, Förderbänder-Seite vS und Shabti-Profile vG 1:03–1:20 nicht gelesen.

## Neu in 0.9.51 (getestet)
- Videoauswertung vG komplett, vS 0:31–1:02, v3 0:20–0:56, Bericht `build/video_frames/0951/BERICHT_0951.md`, Funde in `docs/REFERENZ_VIDEOS.md`.
- Polierrad-Preise Stufe 1 korrigiert: Polierzeit 1.200 → 600 [V vG 1:44:50], Behälter 600 → 300 [V]; Mannschaft 2.500 stimmte.
- Ziegeltribok hat jetzt Upgrades (LEVEL x/9): Korb, Salve, Schützen, Reichweite, je 3 Stufen. Stufe 1 [V vS 0:48:04]: Korb ×1 → ×1,5 für 1.000, Salve ×1 → ×1,5 für 600, Schützen 2 → 3 für 2.000, Reichweite ×1 → ×1,3 für 3.000. Stufe 2 → 3 [A]: Korb/Salve ×2 für 3.000/1.800, Schützen 4 für 5.000, Reichweite ×1,6 für 6.000.
- Shabti-Schützen am Tribok (2 Plätze, mit Upgrade 3/4): verkürzen die Salvenpause wie beim Glasurofen (5 s ÷ (1 + Mannschaftsbonus)) [A]; er wirft auch ohne Schützen. Tooltip zeigt Korb/Salve/Pause/Reichweite und „F Upgrades“.
- Glasierter Ziegel = 5 Münzen jetzt [V vS 0:47:58].
- Nebenbei: Bau-Vorschau des Taubenschlags zeigte die Tribok-Reichweite, korrigiert.
- Protokoll 62, SAVE_VERSION unverändert 11 (alte Spielstände bekommen die Tribok-Stufen beim Laden). Kein Screenshot.
- Logik 869/869, Netzwerk 223/223 (neu: Tribok-Salve-Upgrade beim Gast), EXE-Test 223/223.
- Offen: Tribok Stufe 2 → 3 und Polierzeit Stufe 3/4 nur [A]; Formen bzw. Tonklumpen auf Bändern laut Kartentext belegt, nie im Bild gesehen; nicht durchgesehene Fenster (Arbeitsposten vG ~0:41, Ziegelbasar vG/vS/v3, Glasurofen vS, Siebschale v3, Antrieb-Seiten) wären der nächste Auswerteschritt.

## Neu in 0.9.50 (getestet)
- Videoauswertung der bisher ungesehenen Abschnitte (v5 0:00–1:33, v2 0:00–0:50, vI 0:47–1:03 und 1:16–1:24, Teile von v3/vS), Bericht `build/video_frames/0950/BERICHT_0950.md`, Funde in `docs/REFERENZ_VIDEOS.md`.
- Schlammschöpfrad: erste Stufe der Schöpfleistung (×1 → ×1,6) kostet 500 statt 800 [V v5 1:02:17]; die übrigen Stufe-1-Werte (Trog 400, Gussweite 300, Wurfintervall 600) bestätigt.
- Perlbrause wirkt 3:15 statt 3:00 [B vI 0:47:57, erste Restzeit 3:14].
- Mannschaftsgewicht +0,3 für den vierten Platz jetzt belegt [V vI 1:25:20]; Glasurofen Stufe 1 bestätigt.
- Ohne Ergebnis: Formen auf Bändern (nur Kartentexte, kein Bild), dritter Kauf von Tontrichter/Ziegelspeicher, Stufe 2+ von Druckerpresse/Glasurofen/Tonschöpfer, Händlerkarten Zwiebeln/Honig, Shabti trinken.
- Protokoll 61, Spielstand unverändert (11). Kein Screenshot (keine neue Grafik).
- Logik 862/862, Netzwerk 222/222 (Hash 2659765413, fails=0), EXE-Test 222/222 (Hash 3496451609, fails=0).

## Neu in 0.9.49 (getestet)
- Videos zeigen beides nicht (gesucht in v2, v3, v5, vG, vI); auf Nicks Entscheidung Werte aus einer Webquelle als [A]:
- Shabti schnitzen an der Ritzbank einen Ziegel in 50 s (`Cfg.SHABTI_CARVE_TIME`), Schnitzhand ×2 [V „doppelt so schnell“] → 25 s (Webquelle nennt 20 s, widerspricht dem Video-Text). Vorher ≈ 8 s. Können, Taktgeber und Tempel wirken wie bisher.
- Neue schlechte Eigenschaft „Schwindelkopf“ (Original „Afraid of Heights“, Name [V v3 0:30:08, v5 0:30:42]): arbeitet nicht oberhalb der 3. Pyramidenschicht (`Cfg.TRAIT_HEIGHT_LAYERS`) – Zuweisung an höhere Arbeitsplätze wird mit Hinweis abgelehnt, am Bauposten setzt er nur Ziegel bis Schicht 3.
- Protokoll 60, Spielstand unverändert (11). Kein Screenshot (keine neue Grafik).
- Logik 861/861, Netzwerk 222/222 (Hash 3241655921, fails=0), EXE-Test 222/222 (Hash 2968519136, fails=0).

## Neu in 0.9.48 (getestet)
- Videoauswertung v2/v3/vS (Ausschnitte, siehe `docs/REFERENZ_VIDEOS.md`): Shabti-Schnitzdauer und Wirkung von „Afraid of Heights“ dort nicht belegt – bleiben offen (nächste Fundorte v5, vI).
- Bandende ohne Abnehmer zeigt im Tooltip „Sackgasse: hier holt niemand etwas ab“ [V v3 0:30:26] (`BeltSim.dead_end`: kein annehmendes Band und kein Gebäude davor; Splitter/Sortierer prüfen alle drei Ausgänge). Ziegel dort mit E aufheben gab es schon.
- Protokoll 59, Spielstand unverändert (11). Kein Screenshot (nur Text in der vorhandenen Tooltip-Zeile).
- Logik 855/855, Netzwerk 222/222 (Hash 3512567054, fails=0), EXE-Test 222/222 (Hash 3875821476, fails=0).

## Neu in 0.9.47 (getestet)
- Goldsplitter fahren auf Bändern [V v5 1:47:41 Hilfetext „fahren auf Bändern und füllen eine Goldtruhe“]: Waschpfanne und Schüttelsieb geben ihre Schale Splitter für Splitter auf wegführende Bänder, nur die Schatzkiste (Goldtruhe) nimmt sie an (bis 500). Zur Goldschmelze trägt man sie weiter von Hand [V].
- Neues Bandgut `Cfg.MAT_GOLDCHIP` (10): ein Stück = 1 Splitter, kleiner goldener Würfel [A Aussehen]. Kein Ziegel – nicht in Kisten, Lager, Maschinen oder den Tiegel. E am Band nimmt einen Splitter zum Gold in den Händen (max. 100).
- Bänder bringen Tonklumpen (1 kg) in Waschpfanne und Schüttelsieb, bis der Tonbehälter voll ist (Kartentext „Bänder können Ton bringen“, [A]).
- Protokoll 58, Spielstand unverändert (11). Screenshot `build/shots/chips0947.png`.
- Logik 853/853, Netzwerk 222/222 (Hash 3990187863, fails=0), EXE-Test 222/222 (Hash 77968142, fails=0).

## Neu in 0.9.46 (getestet)
- Videoauswertung `build/video_frames/0946/BERICHT_0946.md` (Zusammenfassung in `docs/REFERENZ_VIDEOS.md`).
- Shabti an der Ritzbank schnitzen mit 62 % statt 90 % [V vG 1:23:40, ein Messpunkt] (`Cfg.CARVE_SHABTI_QUALITY`). Ihre Schnitzdauer bleibt [A].
- Neue schlechte Shabti-Eigenschaft „Trippelschritt“ (Original „Short Legs“): läuft 25 % langsamer, treibt Treträder und Strömungsrad 15 % schwächer an [V vG 1:32:03]; schließt Leichtfuß aus. Protokoll 57.
- Nicht gebaut, weil kein Bild gefunden: Formen auf Bändern, Aussehen von Goldsplittern auf Bändern, „Afraid of Heights“.
- Logik 845/845, Netzwerk 217/217 (Hash 2735390277, fails=0), EXE-Test 217/217 (Hash 3592343053, fails=0).

## Neu in 0.9.45 (getestet)
- Ritzbank hat jetzt ein Eingangsfach und ein Ausgangsfach mit je 6 Plätzen [V v2 0:57:10 „in-tray 4/6“, 0:57:58 „Out-tray 1 / 6 carved“] statt eines einzelnen Ziegels (`Cfg.CARVE_IN`/`CARVE_OUT`, Felder `inp`/`out`).
- Linksklick legt alle passenden Ziegel aus der Hand auf einmal ins Eingangsfach [V „Put 4 bricks in“], sonst nimmt er einen Ziegel [V „Take 1 brick“] – geschnitzte zuerst, sonst den zuletzt eingelegten. Geschnitzt wird der zuerst eingelegte (`WorldState.carve_piece`); E nennt die Ziegelart [V „Carve the GOLDEN brick“].
- Ausgangsfach voll: kein Schnitzen mehr, Hinweis „Die Ritzbank ist voll“ [V vG 1:23:03 „Schreiberbank ist voll“]. Bänder füllen das Eingangsfach und leeren das Ausgangsfach. Shabti leeren erst das Ausgangsfach in die Kiste, schnitzen dann und holen sonst Lehmziegel nach [A Reihenfolge].
- Tooltip „Eingang n / 6 · Ausgang n / 6 geschnitzt“, dazu der Wert des zuletzt geschnitzten Ziegels.
- Spielstand 11: Ziegel auf alten Ritzbänken landet im passenden Fach (`SaveSystem.migrate`). Protokoll 56.
- Logik 841/841, Netzwerk 217/217 (Hash 3733059508, fails=0), EXE-Test 217/217 (Hash 2938097800, fails=0).

## Neu in 0.9.44 (getestet)
- Schnitzen von Hand ist jetzt ein Minispiel [V v2 0:57:14–0:57:50]: Ziegel auf die Ritzbank legen, **E** drücken. Nahansicht auf den Ziegel mit blasser Vorlage, mit gedrückter Maustaste nachfahren (Spuren werden dunkel). **Mausrad** wechselt zwischen breitem und feinem Meißel, **Enter** schließt ab, **E/Esc** geht weg und der Stand bleibt (nur auf diesem Rechner gemerkt). Hinweiszeile nennt die nächste fehlende Linie, Randlinien oben und unten gehören wie im Video dazu.
- Anzeige „Hand N % · Bewertung · ×Faktor“ mit Balken; Bewertungen in eigenen Worten (noch nicht geritzt / grobe / ordentliche / saubere Arbeit / Meisterwerk).
- Drei eigene Vorlagen (Lebenszeichen, Wasser, Sonne) in `scripts/core/CarveGlyph.gd`; Wertung: Anteil geritzter Prüfpunkte minus halber Anteil der Ausrutscher [A]. Fenster `scripts/ui/CarveGame.gd`.
- Server: `req_carve_begin` merkt den Beginn, `req_carve(oid, q)` nimmt das Ergebnis nur danach an und begrenzt es auf Zeit/8 s (`Cfg.CARVE_MIN_TIME` [A]; im Video ca. 28 s bis 100 % [B]). Altes „E halten + Maus“ an der Ritzbank entfällt (`req_polish` nur noch Polierstein). Neue Funktion `WorldState.carve_brick`.
- Shabti an der Bank schnitzen weiter mit fester Qualität 90 % [A].
- Protokoll 55. Logik 836/836, Netzwerk 215/215 (Hash 1501393390, fails=0), EXE-Test 215/215 (Hash 16416128, fails=0).

## Neu in 0.9.43 (getestet)
- Schnitzen ist jetzt ein Wert-Faktor auf jede Ziegelart [V Münzprobe]: Qualität 0 % ×0,5 · 24 % ×0,7 · 47 % ×0,9 · 72 % ×1,6 · 99 % ×2,9 · 100 % ×3,0 (`Cfg.CARVE_CURVE`, dazwischen linear [A]). Münzen mit Bruchteilen (wie bei der Sphinx) in `WorldState.apply_place`.
- Jeder Ziegel trägt seine Schnitzqualität: Code = Grundart + 16 × Stufe (1..10 = 10..100 %), passt ins Byte. Hilfen `Cfg.is_carved/kind/base_of/carve_quality/carved_mat/carve_factor/coin_mult/mat_name/mat_color`. Alter Code 5 gilt weiter als Lehm geschnitzt 100 % (×3) – keine Spielstand-Migration, SAVE_VERSION bleibt 10.
- Ritzbank nimmt jede Ziegelart (Hand, Band, Tooltip) [V golden, poliert]; Musterpresse prägt mit ihrer Plattenqualität. Sortierer, Prestige und Zierband behandeln alle geschnitzten als eine Art; Monumente: Grundwert × 0,6 × Schnitz-Faktor [A]. Goldschmelze nimmt kein geschnitztes Gold.
- Qualität von Hand und Shabti vorerst fest 90 % (`CARVE_HAND_QUALITY`, ×2,47); das Nachfahr-Minispiel folgt in 0.9.44.
- Protokoll 54. Logik 820/820, Netzwerk 212/212 (Hash 1963912654, fails=0), EXE-Test 212/212 (Hash 2399629975, fails=0).

## Neu in 0.9.42 (getestet)
- **Schleifrad (Polierrad) mit festen Stehplätzen:** Videoauswertung `build/video_frames/0942/BERICHT_0942.md`: Der Shabti steht am Balkenende und schiebt mit beiden Armen [V v5 1:09:48], zwei Plätze gegenüber [B vG 1:44:48], bis 4 Plätze [V]. Jetzt läuft jeder Shabti zu seinem Platz (`Cfg.WORK_SPOTS.polierrad`, 1,55 m von der Mitte; Platz 3 und 4 schräg neben den Ein-/Ausgabekästen [A]) und blickt in Drehrichtung des Rads.
- **Waschpfanne (Siebschale) mit Ziegelpodest:** Der Shabti steht auf einem gemauerten Ziegelpodest an der Schmalseite neben dem Trichter und blickt in die Schale [V vT 0:19:48, BERICHT_0942b]; zweiter Platz am anderen Ende [A]. Podesthöhe 0,45 m [A] (`Cfg.WORK_STEP`, Shabti-Feld `step`); das Podest belegt sein Feld und erscheint erst mit dem jeweiligen Mannschaftsplatz.
- Sitzen nur noch, wo ein Hocker steht (`Cfg.WORK_SEATED`, neues Shabti-Feld `sit`); Stehplätze ohne Podest belegen keine Bandfelder.
- Protokoll 53, SAVE_VERSION bleibt 10. Logik 808/808, Netzwerk 212/212 (Hash 3806513852, fails=0), EXE-Test 212/212 (Hash 2030747892, fails=0). Screenshots `build/shots/schleifrad4.png` (vier Shabti am Rad, Hook `--spawn polierrad --rworker N`), `build/shots/sieb2.png` (zwei Shabti auf den Podesten, Hook `--spawn siebschale --sworker N`).
- Weiter offen (Video, BERICHT_0942/0942b): Goldtiegel (steht vor der Feuerseite mit Stab [B]); Schlammrad, Tonschöpfer, Glasurofen, Wiegesieb, Schreiberbank, Druckerpresse ohne Bild mit Shabti – nicht gebaut.

## Neu in 0.9.41 (getestet)
- **Nil-Kai versetzen** [V vI 0:46:46, Tooltip „B Move“]: Der Kai lässt sich jetzt wie andere Gebäude mit der Tragen-Taste aufheben und an anderer Stelle absetzen (nur am Ufer, gleiche Prüfung wie beim Bauen). Solange er getragen wird, bleibt ein wartendes Boot da und der Händler-Zähler steht [A, im Video nicht zu sehen]. Neu: `WorldState._kai_held()`; „nilkai“ aus `NOT_CARRYABLE` entfernt. Hilfe-Text ergänzt. Solange der Kai getragen wird, lehnt der Händler das Annehmen ab („Erst den Kai absetzen.“) – sonst ginge bei der Brause-Kiste das Geld verloren (aus dem Code-Audit).
- Protokoll 52, SAVE_VERSION bleibt 10. Logik 800/800, Netzwerk 212/212 (Hash 1920428173, fails=0), EXE-Test 212/212 (Hash 23574424, fails=0). Neuer AutoTest-Schritt: Gast trägt den Kai, Boot bleibt, Annehmen abgelehnt ohne Münzverlust, Kai wieder abgesetzt. Kein Screenshot (nichts Neues zu sehen).
- Nicht umgesetzt, weil nicht belegt: rote Frist/Countdown-Farbe am Ende (im Video nicht gesehen), dritter Gong-Preis (bleibt [A] ×1,5).

## Neu in 0.9.40 (getestet)
- **Feste Arbeitsplätze am Polierstein:** Das Shabti läuft zu seinem Platz (`Cfg.WORK_SPOTS`, ±1,35 m vor der Tischmitte, dreht mit dem Tisch), wird genau dorthin gesetzt und blickt zum Stein (neues Shabti-Feld `face`, wird mit `ev_shabti` an Gäste gesendet). Neu: `ShabtiSim.work_spot()`/`_take_spot()` (keine Doppelbelegung), `ShabtiView.face_yaw()`.
- **Mannschaft:** Anfangs 1 Platz, Upgrade „Mannschaft“ auf 2 Plätze (250 [A]) [V v5 „Mannschaft 1 → 2“]. Damit LEVEL x/5 [V] erhalten bleibt, entfällt die geschätzte dritte Schrubbzeit-Stufe 0,22 s [A]; Schrubbzeit jetzt 0,35 → 0,28 s. Beim Laden werden zu hohe Upgrade-Stufen auf gültige begrenzt.
- **Sitzen am Polierstein (Grafik, eigenes Aussehen nach B vI 0:28:24):** Hocker je Platz aus Ziegelsäule mit zwei Stufen nach außen und Holzbrett in Tischhöhe (`Cfg.WORK_SEAT_H` 0,86 m [A]); der zweite Hocker erst mit Mannschaft 2. Das Shabti sitzt auf dem Brett. Abweichung vom Video: Dort ist der Unterkörper im Hocker verborgen; unsere Mumienfigur hat keine Beine, und Nick wollte nicht, dass sie im Block steckt. Stielschrubber nur im Sitzen in der Hand, bewegt sich beim Schrubben; Arbeitsbewegung „scrub“ ohne Höhenversatz.
- **Bänder an Handstationen (Nick: „an allen Bauelementen prüfen“):** Geprüft für Kiste, Lager, Polierrad, Glasurofen, Druckpresse, Goldtiegel, Polierstein und Schreiberbank (neuer Test `_belt_station_tests`). Polierstein und Schreiberbank nahmen bisher nichts vom Band und gaben nichts ab – jetzt: Lehmziegel vom Band auf den Stein bzw. in die leere Bank, polierte/geschnitzte Ziegel auf wegführende Bänder [A, im Video nicht gesehen]. Die Hocker belegen ihre Felder (`WorldState.object_tiles`), damit kein Band und kein Gebäude durch den Sitz läuft.
- Protokoll 51, SAVE_VERSION bleibt 10. Logik 796/796, Netzwerk 210/210 (Hash 1385732478, fails=0), EXE-Test 210/210 (Hash 1873926440, fails=0). Screenshots `build/shots/platz_echt.png`, `sitzen3.png`, `sitzen_zwei.png` (zwei Shabti an gegenüberliegenden Tischenden).
- Netzwerktest neu: Gast sieht festen Platz und Blick zum Stein (Hostbefehl `TEST_PWORKER`). Keine Kiro-Aufgabe in diesem Schritt (zu klein).
- **Offen:** Feste Plätze für andere Maschinen; Hocker nur Eigenbau, Beine der Figur fehlen.

## Neu in 0.9.39 (getestet)
- **Polierstein nach Video umgebaut** (Entscheidung Nick 05.12.2026) [V vI 0:14:48, 0:27:36, v5 1:18:12; Grundlage `build\video_frames\0938a\BERICHT_0938a.md`]: Eingang 20 Lehmziegel, Ausgang 40 polierte. Linksklick legt alle Lehmziegel aus der Hand auf einmal auf, Linksklick mit freien Händen (oder anderen Ziegeln) nimmt alle fertigen. Schrubben (E halten + Maus) schafft höchstens einen Ziegel je Schrubbzeit, 0,35 s [V-Wert, je Ziegel A: 9 Ziegel in 2–4 s B]. 2 Shabti-Plätze [V]; ein Shabti poliert langsam [A wie bisher], bringt Fertige in die Kiste und holt Lehmziegel nach. Upgrades (F, LEVEL x/5): Behälter ×1 → ×2 (100) → ×4 [A] (300 [A]), Schrubbzeit 0,35 → 0,28 s (150) → 0,22 s [A] (400 [A]). Alte Spielstände: ein Ziegel auf dem Stein bleibt erhalten (SAVE_VERSION 10).
  - Bewusst nicht übernommen: Im Original startet E das Schrubben per Antippen und beendet es wieder; bei uns bleibt E gedrückt halten. Band-Anschluss, Wellenantrieb und Sitzen des Shabti auf Ziegelstufen sind nicht belegt bzw. noch nicht nachgebaut. Abreißen verliert den Inhalt (wie bei den anderen Maschinen).
- **Luftzug wirkt auf die Tiegelhitze:** Die Upgrade-Beschreibung im Original nennt ausdrücklich Trockenbonus und Tiegelhitze [V vT 0:29:01]. Bei uns heizt der Blasebalg den Tiegel um den Luftzug-Faktor schneller an (×1 / ×1,3 / ×1,6, also 10 / 13 / 16 %/s) [A: Art der Wirkung; im Video nur die Zustände 75 % und 100 % zu sehen]. Die Obergrenze bleibt 100 %. Bei mehreren Blasebälgen zählt der stärkste. Tiegel-Tooltip zeigt „Luftzug ×1,3“, Upgrade-Text erwähnt die Glut.
- **Händlerwaren je Besuch gemischt:** Dieselbe Karte kam im Video einmal als 400 Münzen + 420 Lehmziegel und einmal als 350 Münzen + 45 kg Ton + 140 Lehmziegel, beide etwa gleich viel wert [V vT 0:39:12 / 0:43:10]. Karten, die Lehmziegel verlangen, teilen ihren Gesamtwert jetzt bei jedem Besuch neu auf: Münzanteil ±6 Punkte um den der Karte [A], zur Hälfte mit Ton (dann ≈ 70 % des Warenteils als Ton in 5-kg-Schritten [B]), sonst nur Lehmziegel; 1 kg Ton zählt wie 7,3 Münzen [A]. Lehmziegel und Ton wachsen jetzt mit dem Preis mit [B: 115 Ziegel bei 2.528, 310–420 bei 7.323]. Gold sowie glasierte und goldene Ziegel bleiben fest [B]. Kleine Karten bekommen keinen Ton.
- Protokoll 50 (Polierstein-Daten), SAVE_VERSION 10. Logik 752/752, Netzwerk 209/209 (Hash 2473527579, fails=0), EXE-Test 209/209 (Hash 1098412905, fails=0). Kein Screenshot (Modell unverändert, nur Tooltip und Logik).
- **Offen:** ob der Blasebalg ohne Welle wirkt, mehrere Tiegel im Kegel und der Hitzeverlauf sind nicht gemessen. Händler: Preise der Zutaten streuen stärker als ±20 % (eigener Faktor je Karte oder Streuung, offen).

## Neu in 0.9.38 (getestet)
- **Topfblasebalg heizt den Goldtiegel:** Ein angetriebener Blasebalg, dessen Luftkegel einen Tiegel trifft, hebt die Hitze bis 100 % (die Mannschaft allein nur bis 75 %), damit ist Weißglut (−25 % Gold) erreichbar [V vT 0:28:33–0:28:37]. Anheizen 10 %/s [A]. Tiegel-Tooltip „Ein Blasebalg facht die Glut an“, Blasebalg-Tooltip „Facht N Schmelztiegel an“ [V].
- **Händlerpreise wachsen mit den gesetzten Ziegeln:** Münzpreis = Grundpreis × M(jetzt) / M(gesehen), M(Z) = 120 + 0,0513·Z [A aus 3 Punkten derselben Karte, 250/500/1.250 bei 2.528/7.323/22.018 Ziegeln]. Jede Karte kennt die Ziegelzahl, bei der ihr Preis im Video stand (`z`). Waren wachsen nicht mit [B]. Grundlage: `build\video_frames\0938b\BERICHT_0938b.md`.
- Protokoll 49, SAVE_VERSION bleibt 9. Logik 744/744, Netzwerk 209/209 (Hash 3695027192, fails=0), EXE-Test 209/209 (Hash 997286778, fails=0).
- **Offen aus dem Bericht:** Luftzug-Upgrade wirkt noch nicht auf die Tiegelhitze; Waren-Mischung je Besuch würfeln (Münzen/Ziegel/Ton etwa 50/50) [A]; mehrere Tiegel im Kegel und Hitzeverlauf nicht gemessen.

## Neu in 0.9.37 (getestet)
- **HUD-Lieferkarte bei vollständiger Lieferung:** Titel grün „GELIEFERT!“, Countdown verschwindet, alle Zeilen grün „voll / voll“, Balken grün und voll; nach 2 s ist die Karte weg [V vT 0:39:25–29, Dauer B]. Der Händler bleibt danach bis zur normalen Abfahrt [V].
- **Ventilator-Kegel beim Tragen eines Formgestells:** Die Vorschau zeigt die Kegelkanten gebauter Ventilatoren (nur Linien und Scheibe am Fuß, ohne Füllung) [V v5 0:11:20].
- Neuer Screenshot-Hook `--delivered` in `tests/Screenshot.gd`; Screenshot `build\shots\v0937_geliefert.png` geprüft.
- Protokoll bleibt 48, SAVE_VERSION bleibt 9. Logik 740/740, Netzwerk 209/209 (Hash 2469479671, fails=0), EXE-Test 209/209 (Hash 502781995, fails=0).
- **Neu offen** (nicht in den Videos gefunden):
  - Kai mit dem Hammer versetzen („B Move“), mehrere Kais.
  - Frist-Ende ohne vollständige Lieferung, roter Countdown.
  - Dritter Gong-Preis (90 bleibt [A]).
  - Weitere Punkte: nicht durchgesehene Abschnitte in `build/video_frames/0935/BERICHT_0935.md`.

## Neu in 0.9.36 (getestet)
- **Nil-Kai ist ein Bauplan** im Reiter Transport: 1.500 Münzen, frei ab 2.000 Ziegeln [V vI 0:46:42, Toast vI 0:44:10].
  - Nur einer pro Team [A, mehrere nicht belegt]; nur direkt am Flussufer (höchstens 3 m, [A]); der Steg zeigt immer aufs Wasser.
  - Neue Welten haben keinen Kai mehr. Alte Spielstände behalten ihren Kai, er zählt als gebaut.
  - Wird der Kai abgerissen, legt ein wartendes Boot ab und der Händler-Zähler beginnt neu.
  - Eigenes Bild im Baumenü.
  - Abweichung: Im Original lässt sich der Kai mit dem Hammer versetzen („B Move“); bei uns nur abreißen und neu bauen [offen].
- **Händlerkarte annehmen** verlängert die Abfahrt auf mindestens 6:00 [V/B vT 0:39:12–16].
- **HUD-Lieferkarte** rechts oben unter Münzen/Schatten: „LIEFERUNG · Kartenname“, Countdown, „<Händler> wartet am Nil-Kai“, „N bezahlt“, je Ware „x / y …“ mit orangem Balken [V vT 0:39:17].
- **Fehler behoben:** Der Abfahrts-Countdown des Händlers lief beim Gast nicht mit.
- **Ventilator-Vorschau:** Luftkegel als Kreissektor am Boden (weiße Fläche, hell-bläuliche Umrandung, Scheibe am Fuß), auch für gebaute Ventilatoren, solange man einen Ventilator oder ein Formgestell plant [V v5 0:16:04]. Kegelwinkel ±60° als `Cfg.FAN_CONE_DOT` [A] (das Bild wirkt eher wie ±45°, nicht messbar).
- **Shabti-Markt:** Vor 400 Ziegeln hängt ein Faltvorhang hinter der Theke mit „ÖFFNET BEI 400 ZIEGELN / x / 400“ und leeren Podesten [V vG 0:07:24]. Verkaufter Platz: schräges cremefarbenes Brett mit „VERKAUFT“ in Rot und dem Käufernamen [V v2 0:10:27].
- Protokoll 47 → 48, SAVE_VERSION bleibt 9. Logik 740/740, Netzwerk 209/209 (Hash 2683830470, fails=0).
- **Neu offen:**
  - Kai mit dem Hammer versetzen („B Move“).
  - ~~Ventilator-Kegel auch beim Tragen einer Form~~ (erledigt in 0.9.37).
  - ~~HUD-Lieferkarte bei fertig~~ (erledigt in 0.9.37; Fristende offen).
  - Weitere Punkte: nicht durchgesehene Abschnitte in `build/video_frames/0935/BERICHT_0935.md`.

## Neu in 0.9.35 (getestet)
- **Shabti-Markt in der Welt** (VIDEO_DETAILS Abschnitt 2):
  - Drei Podeste mit Figur in Materialfarbe und Schild „Name / MATERIAL · Preis / Eigenschaften“. Darüber steht „Neue Gesichter in m:ss“.
  - Die Schilder wachsen nach oben und werden nicht von Dach oder Kopf verdeckt.
  - Linksklick kauft. Der Shabti landet sofort in den Armen des Käufers, F zeigt sein Profil.
  - Der Platz bleibt bis zur nächsten Erneuerung „verkauft · an <Spieler>“ [V v2 0:10:27].
- **Materialien und Preise:**
  - Vier Materialien Ton/Fayence/Lapis/Gold, frei gemischt [V]. Die Häufigkeit 40/30/20/10 % ist [A].
  - Gold hat drei gute Eigenschaften [V].
  - Grundpreis 350/525/875/1.400 × 1,18 je bereits gekauftem Shabti [B]; offene Angebote werden nach jedem Kauf neu bepreist.
- **Gong:** kostet 40 Münzen, dann ×1,5 je Läuten [V/B], und bringt neue Gesichter. Ersetzt die alten „neue Angebote für 100“. Der Erneuerungs-Timer läuft weiter [A].
- **Umbenennen** im Profil, höchstens 16 Zeichen [A].
- Neue Spielstandfelder `shabti_bought` und `gong_n` mit Standardwerten. SAVE_VERSION bleibt 9.
- Protokoll 46 → 47. Logik 733/733, Netzwerk 205/205 (Hash 3628569426, fails=0).
- **Offen für 0.9.36** (erledigt in 0.9.36; die Profilzeile „#N · von X für N Münzen“ gab es schon seit 0.9.35): Nil-Kai als Bauplan, HUD-Lieferkarte, Ventilator-Kegel, Markt-Vorhang und verkauftes Brett.

## Neu in 0.9.34 (getestet)
- **Gesamtdatei `docs/VIDEO_DETAILS.md`:** Platzierung, Shabti-Markt, Ziegelbasar, Nil-Kai, Gebetsmatten, Startlayout – jeweils mit Beleg und Abgleich „bei uns / Status“. Grundlage sind drei neue Videoauswertungen (`build/video_frames/platzierung/`, `build/video_frames/markt/`).
- **Gebetsmatten an allen fünf Monumenten** [V vT 0:43:21/26]:
  - Stufen 2 → 3 → 4 Matten. Preis Stufe 1 = Bauplanpreis, Stufe 2 = dreifach (Ptah 1.500, Sphinx 9.000 [V], übrige [B]).
  - Shabti auf den Matten beten, sobald das Monument gefüllt ist.
  - Segen × (1 + Mannschaftsbonus/10) [V „+189 % · Segen +19 %“].
  - HUD-Segenzeile „· n beten +x %“, Fenster-Leiste „Beten n/m · Segen +x %“, rote Matten vor dem Monument.
- **Ziegelbasar nach vG/vT:**
  - Ausgeschöpfte Karten grau mit „MAXIMUM“ / „IM BESITZ“.
  - Gesperrte Stufen grau mit „Freigeschaltet bei N Ziegeln“ und Balken: Doppelgriff I ab 120, Greifzange IV ab 7.211. Der Server prüft das.
  - Erste Preise Kupfergewichte 60, Amphore 35. Amphore Stufe 1 = 3 kg, 375 g alle 0,15 s.
- **Bauen:**
  - Die Vorschau nutzt denselben Weg wie der Server (`place_spot`): Einrasten aufs Feld; Kisten, Lager und Arbeitsposten auf der Pyramide sind jetzt auch in der Vorschau grün. Vorher waren sie rot, obwohl der Bau ging.
  - Vorschau grün statt blau.
  - Tooltip „<Name> bauen · Preis“ mit Wirkung an der Stelle: Formgestell-Trockenfaktor, Wedelständer „erreicht N Formgestelle“, Wurfweite.
  - Begründungen statt „Hier ist kein Platz.“: im Weg, zu dicht an der Pyramide, kein fester Boden, Fluss.
  - Mittelklick mit dem Hammer übernimmt Bauplan und Drehung [V v5 0:12:00].
  - Wedelständer-Reichweite 4,5 m [V v5 0:16:04].
- Zahlenformat zeigt ×1,08 statt ×1,1.
- Netztest „Konsole aus“ zeitunabhängig gemacht.
- Protokoll 45 → 46. Logik 719/719, Netzwerk 200/200 (Hash 667467421, fails=0), EXE-Test 200/200.
- **Offen für 0.9.35 (siehe VIDEO_DETAILS):**
  - Shabti-Markt in der Welt: Podeste, Schilder, „Neue Gesichter in m:ss“, Gong in der Welt, verkaufte Plätze bleiben leer.
  - Preise und Materialien: Gold, Grundpreis × 1,18^n.
  - Kauf per Linksklick in die Arme, Umbenennen.
- **Offen danach:** Nil-Kai als Bauplan 1.500 (frei ab 3.000), HUD-Lieferkarte, Kegel-Linie der Ventilator-Vorschau.

## Neu in 0.9.33 (getestet)
- **Preise nach vT** (`t7KuT3rcpVM`, hochgeladen 04.12.2026, neuer als v5 vom 28.11.2026):
  - Ziegelblide 1.000 → 1.400 (×1,4) statt 1.400 → 1.960. vI zeigt ebenfalls 1.000.
  - Ausruhen: Laufband 60, Hantelbank 50, Schattentuch 60 (78 bei Besitz 1 → ×1,3), Wasserkrug 90, Teeküche 150, Spiegelecke 150, Ruhematte 140. Folgepreis ×1,3 nur beim Schattentuch belegt, bei den anderen [A].
  - Löwenwächter 3.000 [V], Steinkönig ca. 6.000 [B]. Palmenwippe 120 → 144 (×1,2) [V].
  - Ziegelbasar: Trockenkunde IV 9.000 (V danach 22.500 [A]), Wurfarm II 1.200, Kupfergewichte bis ×50, Greifzange bis 30 m (I 10 m [V], II/III 15/20 m [A]), Doppelgriff IV 45.000.
- **Peitsche ist ein Bauplan** (erste Karte in „Spaß und Chaos“) [V vT 1:05:14]. Jeder Spieler kauft seine eigene: 40 → 50 → … 98 bei 4 Stück (×1,25) [V vI/vT/v5, Faktor B]. Ohne Peitsche meldet Taste 4, wo es sie gibt; der Server prüft beim Knall und beim Zuruf. Neues RPC `req_buy_plan` / `ev_whip_bought`, Feld `whip` im Spieler.
- **Spielstand 8 → 9:** Wer schon in einer alten Welt war, behält seine Peitsche.
- **Ziegelwagen statt Schubkarre** [V vT 0:27:46, v5 1:00:54]: 60 (×1,3, 101 bei Besitz 2), schiebt 30 Ziegel. Mit F zwei Upgrade-Reihen: Ladefläche 30 → 60 (150) → 90/120/150 [A], Räder ×1 → ×1,08 (300) → ×1,16/×1,24 [A]. Zusammen „Stufe 1/8“ wie im Video.
- Protokoll 44 → 45. Logik 708/708, Netzwerk 199/199 (Hash 2950707602, fails=0), EXE-Test 199/199.
- **Offen für 0.9.34:** Gebetsmatten an Monumenten (Sphinx 3→4 für 9.000, Ptah 2→3 für 1.500, betende Shabti verstärken den Segen), Shabti-Profil (Stimme, Umbenennen, „Arbeitet am … · 96 %“), Web-Funde prüfen (Hantelbank-Schweißband, Tribok-Upgrades, Polierrad-Preise), danach Prestige-Abrechnung, Goldziegel, Blasebalg heizt Goldschmelze. Anzeige „×1,1“ statt „×1,08“ bei den Rädern (Zahlenformat rundet auf eine Stelle).

## Neu in 0.9.32 (getestet)
- **Baumenü-Reihenfolge nach Video vT** (`t7KuT3rcpVM`): neue Liste `Cfg.PLAN_ORDER` und `Cfg.plans_in(cat)`.
  - Transportieren: Schiebeweg, Ziegelkiste, Schubkarre, Arbeitsposten, Lehmhaufen, Ziegelspeicher, (Nil-Kai versteckt), Greifarm.
  - Pyramide: Steinrampe, Meißel, Gerüst, breites Gerüst, Schlittenaufzug, Ziegeltribok. Spaß: Ziegeltribok vor Taubenschlag. Ausruhen beginnt mit Laufband, Hantelbank.
  - Lehmhaufen von „Ton und Formen“ nach „Transportieren“ verschoben [V vT 0:27:46]. Reiter-Reihenfolge war schon richtig. „Ton und Formen“ im Video nie geöffnet, Reihenfolge dort unbelegt.
- **Taste F öffnet bei jedem Bauteil ein Fenster** (`PolierradMenu`): Info-Text des Bauplans; ohne belegte Upgrades „lässt sich nicht verbessern“ und ggf. Mannschaft x/y. Wer einen Shabti trägt, sieht bei Bauteilen ohne Upgrades weiter das Shabti-Profil.
- **Goldschmelze:** Vergoldedauer Stufe 1 kostet 1.000 statt 1.500, Ziegelablage Stufe 1 500 statt 800 [V vT 0:06:12].
- **Topfblasebalg bekommt Upgrades** [V vT 0:29:00, Stufe 1/5]: Luftstrom ×1 → ×1,3 (1.200) → ×1,6 [A] (3.000 [A]); Reichweite 4 → 5,5 m (900) → 7 m [A] (2.400 [A]). Grundreichweite jetzt 4 m [V] statt 5 m [A]. Tooltip zeigt F.
- Protokoll 43 → 44. Logik 697/697, Netzwerk 197/197 (Hash 3686322315, fails=0). Upgrade-Fenster mit dunklen Karten, Stufenbalken, neuem Wert in Grün, Fehlbetrag und Mannschaftsleiste (Aufbau nach Video, Farben eigen).
- **Offen für 0.9.33 (erledigt bis auf Gebetsmatten, Shabti-Profil, Goldschmelze, Prestige)** (aus `build\video_frames\vT\BERICHT_vT.md` Abschnitt 6): Preise (Tribok 1.000, Ausruhen-Karten, Ziegelbasar, Monumente Sphinx 3.000/Koloss), Gebetsmatten der Monumente mit betenden Shabti, Peitsche als Bauplan im Reiter Spaß, Wagen 60 statt Schubkarre 250, Shabti-Profil (Stimme, Umbenennen), Blasebalg heizt auch die Goldschmelze, Prestige-Abrechnung, Goldziegel-Mechanik. Web-Recherche `build\video_frames\web\BERICHT_WEB.md` (Spieler-Guides, z. B. Polierrad-Upgrades 2.500/1.200/2.500) vor Einbau gegen Video prüfen.

**Version 0.9.31 · 04.12.2026 · Upgrade-Reihen für Lehmtrichter, Lehmhaufen und Ziegelspeicher**

## Neu in 0.9.31 (getestet)
- **Drei Gebäude lassen sich aufrüsten** (F öffnet das Upgrade-Menü wie bei den Maschinen; die Teamkasse zahlt). Belegt ist jeweils der erste Schritt [V], die höheren Stufen sind [A]:
  - **Lehmtrichter** (Original: Tontrichter), zusammen Stufe x/9 wie im Video:
    - Fassung 20 → 40 kg für 200 (→ 60)
    - Wurftakt 0,6 → 0,45 s für 250 (→ 0,35 → 0,25)
    - Wurfweite 3,5 → 4,5 m für 300 (→ 5,5 → 6,5)
    - Unser Trichter füllt gleichmäßig statt in Würfen; ein kürzerer Takt macht ihn darum entsprechend schneller (300 → 400 g/s) [A].
  - **Lehmhaufen:** Fassung 40 → 80 kg für 300 (→ 120).
  - **Ziegelspeicher:** Fassung 400 → 1.000 Ziegel für 800 (→ 2.000).
- Tooltips zeigen die aktuelle Fassung und Reichweite und „F Upgrades“. Alte Spielstände starten auf Stufe 1 (keine neue Spielstand-Version).
- Protokoll 42 → 43.
- Der Polierstein bekommt seine Upgrade-Reihe noch nicht. Im Original hat er Ein- und Ausgangsbehälter und eine Mannschaft, unserer fasst nur einen Ziegel; dafür müsste er umgebaut werden.

**Version 0.9.30 · 04.12.2026 · Fayenceofen mit Welle**

## Neu in 0.9.30 (getestet)
- **Der Fayenceofen lässt sich per Welle beschleunigen** [V vI 0:49:54–0:53:54]. Ohne Antrieb brennt er wie bisher alle 3,0 s einen Ziegel. Mit Welle wird er um den Faktor 1 + U/min ÷ 32 schneller; ab 32 U/min ist er doppelt so schnell. Er braucht 4 Belastung je U/min.
  - Die Formel trifft alle Videowerte: 6 U/min → 2,53 s, 7 U/min → 2,46 s, 17 U/min → ×1,53.
  - Bei Überlast brennt er ohne Antrieb weiter.
- Der Tooltip zeigt jetzt „ohne Welle“, „Welle … → Tempo ×…“ oder „überlastet“.
- Protokoll 41 → 42.

**Version 0.9.29 · 04.12.2026 · Werte aus der großen Videoauswertung**

## Neu in 0.9.29 (getestet)
- **Große Videoauswertung** (vorgezogen, Plan `docs/PLAN_VIDEOAUSWERTUNG.md`): 10 Abschnitte aus vG, v5, vI, vS und v3. Ergebnisse in `docs/REFERENZ_VIDEOS.md` (Abschnitt „Große Videoauswertung“), Zusammenfassung und offene Entscheidungen in `docs/BERICHT_VIDEOAUSWERTUNG.md`.
- **Preise nach Video [V]**, jetzt mit Faktor je Exemplar statt fester Aufschläge:
  - Schleifrad 900 × 1,35 (1.215 / 1.640). Vorher kostete schon das erste 1.640; das war der Preis beim zweiten.
  - Ritzbank 900 × 1,35, Fayenceofen 2.000 × 1,4 (vorher 2.800 + 400).
  - Ziegelspeicher 300 × 1,4 (420), Handkurbel 120 × 1,05, Ziegelblide 1.400 × 1,4.
- **Freischaltwerte nach Video [V]:** Ritzbank ab 1.500 (vorher 1.000), Greifarm ab 3.800 (vorher 3.000), Splitter und Merger ab 600 (vorher 800). Schleifrad, Fayenceofen, Gold-Gebäude und Sortierer stimmten schon.
- **Perlbrause wirkt 3 Minuten** statt 2 (im Video 2:48 Restzeit sichtbar, Gesamtdauer [A]).
- **Neue schlechte Shabti-Eigenschaft „Wasserscheu“** [V vG 0:34:36]: 40 % schwächer am Strömungsrad, Schlammschöpfrad, an Waschpfanne und Schüttelsieb; trägt ein Viertel weniger Lehm [A]. Kommt wie die anderen zufällig in Marktangeboten vor.
- Protokoll 40 → 41 (ein alter Gast kennt die neue Eigenschaft nicht). Spielstand-Version 8 bleibt.

**Version 0.9.28 · 04.12.2026 · Arbeitsbewegung der Shabti**

## Neu in 0.9.28 (getestet)
- **Shabti bewegen sich bei der Arbeit** (Aufgabe 6, eigenes Aussehen [A]). Wer am Arbeitsplatz steht und gerade arbeitet, bewegt sich auf eine von drei Arten:
  - **Vorbeugen im Takt:** Lehm oder Ton schöpfen, Ziegel setzen, polieren, schnitzen, Feuer schüren (Tiegel, Ofen), kurbeln, Hantelbank.
  - **Schaukeln:** Waschpfanne und Schüttelsieb.
  - **Stemmen und Treten:** Schleifrad, Tretrad, Laufband.
  - Wer läuft, wartet, döst, streikt, tanzt oder getragen wird, steht still. So sieht man auf einen Blick, wer gerade arbeitet und wer auf Nachschub wartet.
  - Seit 0.9.75 tragen sie Ziegel/Lehm mit nach vorn gestreckten Armen (Arme beim Tragen).
- Technik: Der Server setzt das neue Feld `act` in jedem Schritt (`ShabtiSim._tick_one`), es geht mit dem Shabti an alle Spieler (`_sync_key`). Die Figur rechnet die Bewegung selbst (`ShabtiView.work_act`, `work_motion`).
- Protokoll 39 → 40 (neues Feld im Netz). Spielstand-Version 8 bleibt, alte Stände laden ohne Umbau (das Feld fehlt dann und gilt als leer).
- Screenshot-Hilfe `--shabti 3 --work 1`.

**Version 0.9.27 · 04.12.2026 · Netzwerktest mit der fertigen EXE, strengerer Build**

## Neu in 0.9.27 (getestet)
- **`tools\exetest.ps1`:** Der Netzwerktest läuft jetzt mit der ausgelieferten `PyramidCoop.exe` als Host und als Gast (headless). Damit ist geprüft, dass das fertige Spiel unter Windows hosten, beitreten und gemeinsam spielen kann, nicht nur das Projekt im Editor.
- **`tools\build.ps1` bricht ab** und meldet „FEHLER“, wenn
  - der Export scheitert,
  - die EXE nicht neu geschrieben wurde,
  - oder ihre Version nicht zu `Cfg.GAME_VERSION` passt.
  Den Zeitstempel muss man nicht mehr selbst prüfen.
- Am Spiel selbst ändert sich nichts. Protokoll 39 und Spielstand-Version 8 bleiben gleich.

**Version 0.9.26 · 04.12.2026 · Sitzhaltung in der Prunksänfte**

## Neu in 0.9.26 (getestet)
- **Prunksänfte:** Die Figur sitzt jetzt auf dem Kissen. Vorher hing ihr Unterkörper unter der Sitzfläche durch (in der Third-Person-Sicht zu sehen).
  - Der Baldachin sitzt höher (2,66 → 3,2), damit der Kopf darunter passt. Die Hände liegen auf den Armlehnen, und das Namensschild steht über dem Kopf.
  - Die Ego-Kamera und das Zielen beginnen in der Sänfte auf Augenhöhe der sitzenden Figur (2,5 statt 1,62).
  - Die Werte stehen in `Cfg.LITTER_*` [A, eigenes Modell].
- Screenshot-Hilfe `--litter 1 --ride 1 --tp 1|2`.
- Neuer Test `tools\nettest8.ps1`: Host und 7 Gäste treten unter Windows bei, alle sehen 8 Spieler.
- `CLAUDE.md` steht jetzt in der `.gitignore` und ist nicht mehr im Git (die Datei bleibt lokal erhalten).
- Es ändert sich nur die Anzeige: Protokoll 39 und Spielstand-Version 8 bleiben gleich.

## Neu in 0.9.25 (getestet)
- **Bauen mit dem Hammer:** Nach der Wahl eines Bauplans zeigt die Vorschau das echte Modell durchscheinend am Bauort, statt eines Kastens. Blau heißt „hier baubar“, rot heißt blockiert oder zu wenig Münzen.
  - Gerüstdecks behalten den flachen Kasten.
  - Die Vorschau baut das Modell aus denselben Startwerten wie ein echtes Gebäude (`WorldState.new_object_data`, das jetzt auch `add_object` benutzt).
  - Gebaut wird nur, wenn eine Vorschau sichtbar ist (`PlayerInteraction.ghost_shown`).
- Nur Anzeige: Protokoll 39 und Spielstand-Version 8 bleiben.

## Neu in 0.9.24 (getestet)
- **Gebäude tragen:** Die Vorschau zeigt das echte Modell in Originalgröße, grün oder rot durchscheinend, statt eines Kastens (bekanntes Problem aus Bericht 0.9.5, im Original ein durchscheinendes Modell).
  - Gerüstdecks behalten den flachen Kasten.
  - Die Vorschau hat keine Kollision, keinen Schatten und keine Schrift (`WorldObjectView.ghost`, `WorldBuilder.ghostify`).
  - Schaut man beim Tragen einer Kiste einen Freund an, verschwindet sie wie bisher.
- Nur Anzeige: Protokoll 39 und Spielstand-Version 8 bleiben.

## Neu in 0.9.23 (getestet)
- **Haltungen der Shabti-Figur** (eigenes Aussehen, Ablauf aus 0.9.19):
  - Beim Nickerchen sackt der Kopf nach vorn, die Figur atmet ruhig, und neben dem Kopf steigt ein „z z z“ auf.
  - Beim Innehalten (Schusselig) neigt sie den Kopf zur Seite.
  - Nach dem Stolpern liegt sie flach auf dem Boden, davor ein Lehmfleck, die Ladung ist weg.
  - Danach richtet sie sich wieder auf.
- Technisch: neues Feld `pose` am Shabti (`nap`/`think`/`trip`). Es geht über den normalen Shabti-Abgleich an die Gäste (`ShabtiSim._sync_key`), die Figur kippt mit `ShabtiView.pose_tilt`. Die Spielstand-Version bleibt 8.

## Neu in 0.9.22 (getestet)
- **Schlammschöpfrad wie im Original** (Aufgabe 16): Es schöpft am Ufer von selbst 250 g/s, also 15 kg Lehm pro Minute [V], und braucht keine Welle mehr.
  - Zwei Shabti als Läufer holen viermal so viel [V]. Ein einzelner Läufer gibt ×2,5 [A]. Mit E läuft man selbst darin und zählt wie ein Läufer [A].
  - Eine Welle macht es schneller: ×U/min / 5,66, also „12 U/min ×2,12“ [V-abgeleitet]. Eine langsamere Welle bremst nicht [A]. Es braucht weiter 6 Belastung je U/min [V 72 bei 12].
  - Neu sind vier Upgrades mit F (LEVEL bis 11 [V]):
    - Schöpfleistung ×1 → ×1,6 → ×2,6 [V], Stufen 4–5 [A]
    - Trog 12 → 24 kg [V]
    - Wurfweite 3,5 → 4,5 m [V]
    - Wurftakt 0,6 → 0,4 s [V]
    - Stufe 3 jeweils [A]. Bekannt sind die Kosten 2.000 / 400 / 300 / 600 [V], der Rest ist [A].
  - Es wirft nur in Formen, nicht in Lehmtrichter [V „in Formen“].
  - Der Tooltip zeigt Trog, kg pro Minute, Welle, Läufer und Ziele. Technisch nutzt es den Ablauf des Lehmbaggers (`PowerSim.DIGGERS`).
- Alte Spielstände: Schlammräder starten auf Upgrade-Stufe 1. Die Wurfweite zählt wie bisher ab dem Radrand (+1,5 m [A]), deshalb laufen bestehende Anlagen weiter.

## Neu in 0.9.21 (getestet)

Rest von 0.9.18 (Proviant-Kiste) und von offener Aufgabe 9 (Teeküche).
- **Neue Auswertung der vorhandenen Standbilder** (`build\video_frames\treffer3\vI_0_47_40-08_kolakiste.jpg`): Wer die Kiste trägt, sieht im Original die Zeilen „Freund anschauen zum Bedienen“, „E: absetzen“ und „R: selbst trinken“ [V vI 0:47:40]. Mit welcher Taste man einem Freund etwas reicht, ist in keinem Bild zu sehen.
- **Bedienen:** Wer Kiste oder Tablett trägt und einen Mitspieler anschaut, reicht ihm mit Linksklick eine Flasche oder ein Glas [A Linksklick]. Der Freund muss bis 3 m entfernt stehen [A] und ungefähr in der Blickmitte (Kegel ±20° [A]). Er bekommt die Wirkung, seinen Bauch, die Meldung zum Getränk und den Hinweis „Anna reicht dir eine Flasche Perlbrause.“. Wer reicht, bekommt „Du reichst Bodo …“. Ist der Freund satt, bleibt die Flasche in der Kiste („Bodo hat den Bauch schon voll.“).
- **Selbst trinken:** R trinkt aus der Kiste oder vom Tablett in der Hand [V]. Beim Tragen von Kiste oder Tablett dreht R deshalb nicht mehr. Beide sind klein, die Lage beim Abstellen spielt kaum eine Rolle.
- **Absetzen:** mit der Tragen-Taste (Standard T, im Original E [V]) oder wie bisher per Linksklick ins Leere.
- Der Tooltip beim Tragen zeigt Getränk und Restmenge (z. B. „Perlbrause · noch 4 Flaschen“) und die Tasten. Die Kiste in der Hand zeigt die übrigen Flaschen. Leer verschwindet sie aus der Hand.
- Das Tablett aus der Teeküche geht genauso [A]. Belegt ist der Ablauf nur für die Kiste, beides ist bei uns dasselbe Objekt.
- Protokoll 37, Spielstand-Version bleibt 8.

## Neu in 0.9.20 (getestet)

Offene Aufgabe 5 (Spielende). Damit ist alles aus der Prestige-Tafel des Videos umgesetzt.
- **Neue Videoauswertung:** Auf der Tafel steht „30 frieze bricks in a row on layer 6“ [V v2 1:14:04]. In `docs/REFERENZ_VIDEOS.md` stand bisher „20“, das war verlesen und ist jetzt korrigiert. Ein Symbol, ein Feed-Text oder ein Tooltip zum Fries kommt im Video nicht vor. Während der Posten gezeigt wird, leuchtet auf der Pyramide ein weißes Band, das um eine Ecke biegt [B].
- **Zierband (eigener Name):** ein Teamposten nach der Hieroglyphen-Galerie, +7.500 [V]. Gezählt wird die längste lückenlose Reihe geschnitzter Ziegel am Außenring einer Schicht. Sie darf um Ecken laufen [A, aus dem L-förmigen Band geschlossen]. Der Posten erscheint ab 20 Ziegeln [A]. Der Text nennt Länge und Schicht, etwa „30 geschnitzte Ziegel am Stück rund um Schicht 6“. Bei gleich langen Reihen gilt die tiefere Schicht. Die Spitze zählt nicht, Ziegel im Inneren einer Schicht auch nicht.
- Solange der Posten groß zu sehen ist, leuchtet die gezählte Reihe hell auf der Pyramide (Kamerafahrt am Spielende).
- Annahmen: Ein „Friesziegel“ ist ein geschnitzter Ziegel [A]. Schicht 6 im Video ist der Fundort und keine Bedingung, deshalb zählt bei uns jede Schicht [A]. Der Wert ist fest und hängt nicht von der Länge ab [A].
- Protokoll 36, Spielstand-Version bleibt 8. Die Tafel wird beim Krönen berechnet, schon gekrönte Spielstände ändern sich nicht.

## Neu in 0.9.19 (getestet)

Offene Aufgabe 2 (Shabti-Feinheiten), Liste aus `docs/REFERENZ_VIDEOS.md` „Shabti-Eigenschaften“. Wirkung [V] laut Profiltexten, Namen und Texte eigen (`docs/NAMENSLISTE.md`).
- **Angeglichen:**
  - Zartgefühl: +25 % beim Polieren (Polierstein), Mahlen (Schleifrad), Schüren (Fayenceofen) und Pusten (Goldschmelze). Bisher +30 % nur beim Polieren.
  - Schnitzhand (bisher „Schnelllerner“): ritzt an der Ritzbank doppelt so schnell. Bisher doppeltes Lernen.
  - Leichtfuß: Laufen +30 % statt +20 %, dazu Tretrad und Strömungsrad +15 %.
  - Breite Schultern: zusätzlich +300 g Lehm, und +10 % beim Mahlen, Schaukeln (Schüttelsieb) und Sieben (Waschpfanne).
  - Vielfraß: doppelter Lohn statt +30 % („doppelte Ration“, bei uns ist der Lohn die Ration [A]).
  - Schlafmütze: nickt oft ein, schürt und pustet 10 % schwächer. Bisher „arbeitet 15 % langsamer“, das kommt im Video so nicht vor.
  - Taktgeber wirkt jetzt auch in Maschinen-Mannschaften (Schleifrad, Ofen, Goldschmelze, Schüttelsieb), nicht nur an Arbeitsposten.
- **Neu:** Glückskäfer (+20 % Goldsplitter an Waschpfanne und Schüttelsieb), Standfest (stolpert nie, auf den Pyramidenstufen +30 % [A: „Rampen“]), Hellwach (nickt viermal seltener ein [A], schürt und pustet +10 %), Wissbegierig (lernt 50 % schneller), Genügsam (halber Lohn), Stolperfuß (stolpert dreimal so oft), Begriffsstutzig (lernt halb so schnell), Miesepeter (alle anderen am Platz −10 %), Schusselig (hält alle 2,5 Minuten 4 s inne [A], an Maschinen −8 %).
- **Nickerchen und Stolpern [V als Verhalten, Zeiten A]:** Jeder Shabti bei der Arbeit nickt etwa alle 5 Minuten (±20 %) für 6 s ein. Wer einen vollen Korb trägt (Ziegel zur Kiste oder Lehm zur Form), stolpert jeden 40. Gang und verschüttet die Ladung (2 s am Boden). Eingenickte oder gestolperte Shabti zählen in dieser Zeit nicht zur Mannschaft. Sänftenträger nicken nicht ein.
- Gegensätze (Taktgeber/Miesepeter, Wissbegierig/Begriffsstutzig, Genügsam/Vielfraß, Hellwach/Schlafmütze, Standfest/Stolperfuß) kommen nie zusammen in einem Marktangebot vor.
- **Nicht übernommen**, weil das Spiel die Mechanik nicht hat: Wurfmaschinen +25 % (bei uns bedient kein Shabti Ziegelblide oder Lehmschleuder), Gewicht in den Armen (Tragen bremst bei uns nicht), Scheu vor Wurfmaschinen. Short Legs, Afraid of Heights, Hates Getting Wet: nur die Namen gesehen.
- Erfahrung zählt intern in halben Punkten (2 je Arbeitsschritt), damit +50 % ganzzahlig bleibt. Alte Spielstände laden ohne Umbau; angefangene Erfahrung zählt dann nur halb.
- Protokoll 35, Spielstand-Version bleibt 8.

## Neu in 0.9.18 (getestet)

Letzte fehlende Händlerkarte aus der zweiten Videoauswertung (offene Aufgabe 1).
- **Kiste Perlbrause [V vI 0:47:31–0:48:09: Rubrik Proviant, 250, am Kai abgestellt, 6 Flaschen, +25 % Tempo mit Ziegeln, Schöpfen +25 %, Rülpsen; Name, Text und Aussehen eigen]:** Nach dem Handel steht eine Holzkiste mit sechs grünen Flaschen an Land neben dem Kai. Linksklick nimmt eine Flasche. Freunde trinken aus derselben Kiste. Die Kiste lässt sich wie das Tablett tragen (T halten) und mit dem Hammer wegräumen. Leer verschwindet sie.
  - Wirkung 2 Minuten [A]: Mit Ziegeln in der Hand läuft man 25 % schneller, ohne Ziegel nicht. Jeder Schöpfer bringt 25 % mehr Lehm [V „Schöpfen +25 %“, bei uns als Menge umgesetzt, A]. Die Flasche zählt für den Bauch wie ein Glas aus der Teeküche (zwei, dann voll) [A]. Steht mit Restzeit in der Segensleiste.
  - Nebenwirkung: ein Rülpser (leiser, selbst erzeugter Ton, alle in der Nähe hören ihn) und eine Meldung.
  - Der Händler bietet die Kiste nur an, wenn ein Kai steht, und das immer wieder. Konsole: `karte proviant_brause`.
  - Neues Kartenbild (Kiste mit Flaschen), eigenes Modell.
  - ~~Noch offen: mit der Kiste in der Hand einen Freund bedienen und mit [R] selbst trinken.~~ Erledigt in 0.9.21.
- Netzwerktest: Beim Lager-Abbauen beamte das Mutterschiff alle 2 s von selbst. Je nach Takt holte es das letzte Ding, bevor der Gast nachsehen konnte (Zeitrennen im Test, nicht im Spiel). `TEST_PACK` hält den Selbst-Beam jetzt 30 s an.
- Protokoll 34, Spielstand-Version bleibt 8 (die Kiste ist ein Tablett-Objekt mit eigenem Getränk).

## Neu in 0.9.17 (getestet)

Punkt „Händler“ aus der zweiten Videoauswertung (offene Aufgabe 1) und der Rest der Folgepreise (offene Aufgabe 12).
- **Neun neue Händlerkarten [V Preise und Wirkung, Namen und Texte eigen]:** Bisher brachte der Nilhändler immer dieselben drei Karten. Jetzt zieht er bei jedem Besuch drei verschiedene aus allen Karten, die das Team noch brauchen kann. Was das Team schon hat, bietet er nicht mehr an.
  - **Segen für 10 Minuten:** Gunst des Schreibers (Shabti lernen doppelt so schnell, bei der Arbeit und beim Training, 450), Rückenwind (Förderbänder +25 %, 150 + 115 Lehmziegel), Mittagsglut (Fayenceöfen +25 %, Goldschmelzen 30 % heißer, 180 + 20 Lehmziegel + 25 Goldplättchen). Laufende Segen stehen mit Restzeit in der Segensleiste. Ein zweiter Kauf hängt weitere 10 Minuten an [A].
  - **Handbinden:** 2 Ziegel je Klick fürs Team (400 + 40 kg Ton + 125 Lehmziegel). Die Goldfäustlinge (4) gehen vor.
  - **Gewichte des Kriegers:** Kupfergewichte +1 Stufe für alle (700 + 600 Lehmziegel).
  - **Binsensohlen:** Alle laufen 5 % schneller (1.500).
  - **Zutaten für die Teeküche:** Gerste (1.450), Ziegenmilch (3.600), Sirup (2.700). Einmal gekauft, bleiben sie für immer im Vorrat. **Sirup ist jetzt Händlerware** wie im Original und nicht mehr von Anfang an frei; Rezepte mit Gerste und Ziegenmilch sind weiter unbekannt (sie ergeben eine Rätselbrühe).
  - „30 % heißer“ wirkt bei uns so, dass die Glut der Goldschmelze beim Schmelzen ×1,3 zählt [A].
  - Neue Kartenbilder im Händlerfenster (Binden, Hantel, Sohle, Schreibpalette, Wellen, Sonne, Ähre, Krug, Sirup-Topf). Konsole: alle neuen Kürzel (`karten`, `docs/KONSOLE.md`).
- **Folgepreise für sieben weitere Baupläne [V]** (zweite Videoauswertung v3 und v5 1:55–2:27, Tabelle in `docs/REFERENZ_VIDEOS.md`):
  - Formgestell **60** statt 65 (60 · 1,08ⁿ ergibt 82 / 95 / 111 bei 4 / 6 / 8 Stück wie im Video).
  - Lehmhaufen **100** statt 150, ×1,2. Arbeitsposten **250** statt 260, ×1,2. Schlammschöpfrad **500** statt 977, ×1,25 (977 war der Preis beim vierten).
  - Schüttelsieb ×1,4. Brieftaubenturm **2.000** statt 2.800, ×1,4 (2.800 war der Preis beim zweiten).
  - Tretrad und Strömungsrad ×1,1 [B]: 770 bei einem und 2.130 bei drei Stück passen genau zu unseren Grundpreisen.
  - Lehmtrichter: 188 beim zweiten [V], daraus ×1,25 ab **150** statt 400 [A]; frei ab **400** Ziegeln statt 300 [V].
- Protokoll 33, Spielstand-Version bleibt 8. Alte Spielstände laden ohne Umbau; neue Felder starten leer.

## Neu in 0.9.16 (getestet)

Rest von Punkt 6 aus Nicks Liste vom 03.12. (offene Aufgabe 17 damit erledigt).
- **Bilder für alle Reiter:** Jeder sichtbare Bauplan (62) hat jetzt ein selbst gezeichnetes Bild aus Grundformen (`scripts/ui/PlanIcon.gd`). Neu sind 44 Bilder für:
  - Transport: Schubkarre, Arbeitsposten mit Schild, Kiste mit Ziegeln, Speicher mit Dach, Schiebeweg aus Rollen, Greifarm mit Zahnrad.
  - Förderbänder: Binsenband, Bandrampe, Splitter mit einem Eingang und drei Ausgängen, Merger mit drei Eingängen und einem Ausgang, Sortierer mit zwei Ziegelsorten.
  - Antrieb: Welle auf Lagern, Getriebe mit drei Abgängen, Handkurbel, Tretrad mit Läufer, Wellenaufsatz über eine Stufe, Übersetzungsrad mit zwei Zahnrädern, Strömungsrad im Wasser.
  - Pyramide: Wurfmaschine, Rampe vor einer Stufe, Baugerüst, breites Baugerüst, Schrägaufzug mit Schlitten und Seilrolle, Meißel am Ziegel.
  - Monumente: Säule mit Sonnenscheibe, liegender Schakal, Torbau, Löwe mit Kopftuch, sitzender König.
  - Ausruhen: Hantelbank, Laufband, Tuch auf vier Pfosten, Krug, Matte mit Kissen, Topf über Feuer, Bronzespiegel, Hütte mit Palmdach.
  - Spaß: Horn, Sänfte, Katze, gebogene Palme, Trommel, Lehmschleuder, Taubenturm.

  Die Bilder richten sich nach den Kartentexten, z. B. hat der Splitter drei Ausgänge. Dunkle Figuren (Schakal, Katze) sind heller und haben einen Goldrand, weil die Karten selbst dunkel sind. Neue Hilfen sind Zahnrad, Pfeil, Ellipse und Umriss.
- **Kartentitel:** Lange Einzelwörter wie „Ziegelschubkarre“ brachen mitten im Wort um („…karr / e“). Jetzt wird die Schrift kleiner (17 bis 12 pt), bis das längste Wort in eine Zeile passt (`PlanIcon.title_size`).
- Protokoll 32, Spielstand-Version bleibt 8.

## Neu in 0.9.15 (getestet)

Teil von Punkt 6 aus Nicks Liste vom 03.12. (offene Aufgabe 17).
- **Bilder für Gold und Veredeln:** Neun weitere Bauplan-Karten haben jetzt ein selbst gezeichnetes Bild aus Grundformen (`scripts/ui/PlanIcon.gd`): Polierstein (Steinplatte mit glänzendem Ziegel), Schleifrad (Steinrad im Holzbock), Ritzbank (Bank, Ziegel mit Ritzlinien, Griffel), Fayenceofen (Ofen mit türkisem Glasurtopf), Musterpresse (Rahmen mit Stempel über gemustertem Ziegel), Waschpfanne (Schale mit Wasser und Goldkörnern), Goldschmelze (Steinofen mit Tiegel voll Gold), Schatzkiste (Kiste mit Goldbeschlägen und Gold), Schüttelsieb (schräges Gitter auf Beinen, darunter eine Schale). Neue Farben: Wasser, Ziegel, Grau, Türkis. A-018 (OpenCode) war nicht abnahmefähig, Claude hat die Bilder selbst gezeichnet.
- **Baumenü bündig (Wunsch von Nick):** Überschrift und Linie rechts sind so hoch wie das Suchfeld links, die Karten beginnen auf der Höhe des ersten Reiters. Die Kartenabstände füllen jetzt die Breite (`_fit_grid`), deshalb schließt die fünfte Karte rechts mit der Linie ab. Der Bildlaufbereich zählt die Rasterbreite nicht mehr mit, sodass das Fenster in allen Reitern gleich groß bleibt.
- **Symbole für die Reiter (Wunsch von Nick):** Jeder der 11 Reiter hat ein eigenes, gezeichnetes Symbol, klein (28 px) links im Knopf und größer vor der Überschrift rechts (bei der Suche ausgeblendet): Uhr (Kürzlich), Form mit Lehm und Ziegel (Ton), Schubkarre (Transport), Band mit Ziegel (Förderbänder), Zahnrad (Antrieb), glänzender türkiser Ziegel (Veredeln), Goldbarren (Gold), Stufenpyramide (Pyramide), Obelisk (Monumente), Hantel (Ausruhen & Trainieren), Jonglierbälle (Spaß). Gezeichnet in `PlanIcon.gd` unter `cat_<id>`, Liste `PlanIcon.CATS`. Die linke Spalte ist dadurch etwas breiter, das Fenster bleibt gleich groß.
- Protokoll 31, Spielstand-Version bleibt 8.

## Neu in 0.9.14 (getestet)

Punkt 3 und 4 aus Nicks Liste vom 03.12.
- **Folgepreise mit eigenem Faktor je Bauplan [V].** Die Karten im Original zeigen „Im Besitz“ und den Preis. Die Auswertung (v5, vI) zeigt: Der Preis steigt je Exemplar um einen eigenen Faktor, nicht um einen festen Betrag. Beim Polierstein (80 → 115 bei zwei Stück) geht additiv gar nicht auf. Umgestellt auf `mult`: Formgestell ×1,08 (65 → 70 / 82 / 111; das Original zählt das Startgestell mit), Wedelständer ×1,1 und **Grundpreis 40 statt 150** (48 bei 2, 78 bei 7), Polierstein ×1,2, Waschpfanne ×1,25, Goldschmelze ×1,4, Schatzkiste ×1,2, Ziegelkiste ×1,1, Ziegelspeicher ×1,05, Stufenrampe ×1,02 (27 bei 4). Gerundet wird wie im Original, halbe Werte auf die gerade Zahl (250 · 1,25 = 312,5 → 312). Alle anderen Baupläne behalten ihren festen Aufschlag [A], siehe offene Aufgabe 12.
- **Upgrade-Doku aus den Spieldaten:** `docs/UPGRADES.md` war noch von Hand (Stand 0.9.2) und hatte die alten Namen (Bronzehanteln, Sonnentrocknung …). Jetzt erzeugt `tools\docs.ps1` sie mit, der Doku-Test prüft sie. Grundlage war A-017. OpenCode hat dafür keinen Bericht geliefert, Claude hat die Prüfung selbst gemacht (Ergebnis in A-017).
- **Werkzeuge:** `tools\frames.ps1` nimmt Zeiten auch mit + getrennt. Die Befehle in CLAUDE.md und im Agenten `video-auswertung` sind so umgestellt, dass Claude Code nicht mehr nachfragt.
- Protokoll 30, Spielstand-Version bleibt 8.

## Neu in 0.9.13 (getestet)

Punkt 2 und der erste Teil von Punkt 6 aus Nicks Liste vom 03.12.
- **Bilder auf den Bauplan-Karten (A-016).** Die 8 Karten im Reiter „Ton und Formen“ zeigen jetzt ein kleines, selbst gezeichnetes Bild aus Grundformen. Keine Bilddateien, nichts aus dem Original. Dazu gehören Formgestell, Wedelständer, Lehmtrichter, Lehmhaufen, Schlammschöpfrad, Lehmbagger, Topfblasebalg und Brennofen. Die Glutnadel gibt es nur beim Händler, sie hat ebenfalls ein Bild. Die neue Klasse `scripts/ui/PlanIcon.gd` zeichnet in einer 64er-Fläche, die mit der Kartengröße mitwächst. Pläne ohne eigenes Bild zeigen keins (`PlanIcon.has_icon`), die Karten bleiben gleich groß.
- Der Entwurf von OpenCode war nicht abnahmefähig: Die Formen saßen nicht in der Mitte, und die Speichen waren unsichtbar. Claude hat die Datei neu geschrieben, die Bewertung steht in A-016. Die Reiter „Gold“ und „Veredeln“ folgen über A-018.
- **Straßenband und Formen auf Bändern geprüft (nur Doku):** Ein Straßenband gibt es im Original nicht. Formen auf Bändern sind zurückgestellt, siehe offene Aufgabe 1.
- **Werkzeuge:** `tools\frames.ps1` erzeugt Standbilder und Kontaktbögen aus den Videos. `tools\test.ps1` gibt jetzt die Zählung für die Commit-Zeile aus (`ZAEHLUNG: PASS=… FAIL=…`) und lässt sich direkt als `.\tools\test.ps1` starten.
- Protokoll 29, Spielstand-Version bleibt 8.

## Neu in 0.9.12 (getestet)

Punkt 1 aus Nicks Liste vom 03.12. (offene Aufgabe 13). Zwei Videoauswertungen (Agent `video-auswertung`, Sonnet; Bilder in `build\video_frames\lehmbagger\`).
- **Der „Lehmbagger 3.000“ ist der Tonschöpfer des Originals** [V v5 2:45:58 „BAUEN 3,000“]. In vG war die Karte immer gesperrt, deshalb kannte die Feature-Matrix nur den Preis. Eine eigene Baggermaschine gibt es nicht; das Bagger-Bild der Zahnradhand (bei uns Greifarm) war die Verwechslung.
- **Umgebaut nach Video (v5 2:45–2:56):** gräbt 1,2 kg Ton/s bei 16 U/min, linear mit der Drehzahl [V]; nur mit Fahrer – Shabti (2 Plätze [V]) oder ein Spieler per E [V „treibt es an wie ein Shabti“, Dauer 20 s A]; Kasten 40 kg [V]; wirft in Formen und Lehmtrichter im Umkreis von 3,5 m [V], alle 0,4 s [A] bis 1 kg [A]. **Keine Klumpen mehr auf Bändern** (vorher [A], im Video wirft er nur in Formen/Trichter).
- **Upgrades mit F** [V v5 2:54:50]: Grabkraft ×1 → ×1,5 (3.000), Kasten 40 → 80 kg (1.500), Wurfweite 3,5 → 4,5 → 6 m (600 [A], 1.200), Wurftakt 0,4 [A] → 0,25 → 0,15 s (1.000 [A], 3.000). Höhere Stufen [A]. Stufe bis 10 wie im Video.
- Preis 3.000 [V] (vorher 2.400 [A]), frei ab 6.000. Belastung 10 je U/min [A, aus „braucht 210“ bei 21 U/min].
- **Name im Spiel: „Lehmbagger“** – „Tonschöpfer“ ist der deutsche Originalname und steht jetzt in der Namensprüfung. Interne Kennung bleibt `tonschoepfer` (Spielstände).
- **Eigenes Modell:** hohes dunkles Schöpfrad mit Töpfen, Holzgestell, Kasten vorne mit Füllstand, Antriebskasten mit Goldrand. Tooltip: Kasteninhalt, Grabtempo oder „niemand treibt ihn an“, Mannschaft, Wurfweite und erreichbare Ziele.
- Der Server merkt sich den Fahrer-Faktor im Objekt (`dv`), weil Gäste die Spielzeit nicht mitzählen.
- **Hilfe und README aufgefrischt:** README (Tasten T, F, Strg+K; Spielablauf bis zur Krönung; Links zur Spielerdoku; Befehle über `tools\*.ps1`), HILFE.md (Version, EXE-Eigenschaften, Upgrades/Konsole), Hilfe im Spiel (höhere Ebenen, Stufenrand, Lehmbagger, Verweis auf HILFE.md). Steuerungsdoku: Host darf die Konsole immer.
- Protokoll 28. Spielstand-Version bleibt 8: Alte Tonschöpfer bekommen ihre Upgrades beim Laden (Test).

## Neu in 0.9.11 (getestet)

Rückmeldungen von Nick nach dem Anspielen von 0.9.10.
- **Konsole mit Strg+K** (vorher ^). Tastenbelegungen dürfen jetzt Umschalter tragen (Strg, Alt, Shift). Im Menü „Steuerung“ heißt die Taste „Strg+K“, und beim Neubelegen werden gehaltene Umschalter mitgenommen. K allein öffnet die Konsole nicht.
- **Der Host darf die Konsole immer benutzen.** Der Schalter unter Einstellungen → Spiel heißt jetzt „Konsole für Gäste erlauben (nur der Host)“ und gilt nur noch für Gäste (Standard: aus). Der Server prüft das (`World.req_console`).
- **Ziegel am Stufenrand:** Nick setzte 5 Ziegel auf die erste Ebene, stieg hoch und konnte auf einen davon nichts setzen, ohne Rahmen und ohne Meldung. Grund: Über der äußersten Reihe einer Ebene gibt es keine Zelle, weil die Ebene darüber eine Reihe kleiner ist. Zielt man jetzt auf die Oberseite eines Randziegels, rastet der neue Ziegel eine Reihe weiter innen ein. Der Tooltip sagt dann „Stufenrand: Die Ebene darüber beginnt eine Reihe weiter innen“. Mehr als einen Ziegel neben der Ebene rastet nichts ein.
- **Hinweis ohne Ziegel:** Wer mit leeren Händen auf die Pyramide zielt, sieht „Keine Ziegel in der Hand“ und die Ebene.
- **EXE-Eigenschaften** (Aufgabe 11): `PyramidCoop.exe` zeigt jetzt Datei- und Produktversion 0.9.11.0 statt der Godot-Version. Ursache war `application/modify_resources=false` in `export_presets.cfg`, rcedit wird nicht gebraucht.
- Protokoll 27 (Konsolen-Regel geändert). Spielstand-Version bleibt 8.

## Neu in 0.9.10 (getestet)

Die Namensliste aus `docs/NAMENSLISTE.md` (von Nick am 03.12. mit „passt“ bestätigt) ist umgesetzt, dazu die Spielerdoku (A-015 und offene Aufgabe 14).
- **Eigene Anzeigenamen:** Alle Baupläne, Monumente, Segen, Team- und eigene Upgrades, Shabti-Eigenschaften, Händler und Händlerkarten heißen jetzt wie in der Liste, z. B. Formgestell, Ziegelschubkarre, Werkbude, Goldschmelze, Weckhorn, Stufenrampe, Sonnensäule. Die internen IDs bleiben, deshalb laden alte Spielstände wie bisher.
  - Wo sich das Geschlecht geändert hat (der Karren → die Ziegelschubkarre, das Tonkatapult → die Lehmschleuder, der Ziegelbasar → die Werkbude …), sind Artikel und Pronomen in Beschreibungen, Hilfe und Statuszeilen angepasst.
  - Die Händlerin heißt **Nebet** statt Merit, weil „Merit“ schon ein Shabti-Name ist.
  - Zusätzlich neu formuliert, weil wörtlich aus dem Original: die Unterzeile im Baumenü (vorher englisch), „bezahlt aus der Teamkasse“, die Upgrade-Spalten der Goldschmelze (Schmelztopf, Vergoldedauer, Ziegelablage), „LEVEL“ → „Stufe“ in allen Upgrade-Menüs, der Gold-Hinweis „in die Goldschmelze oder die Schatzkiste“, die Auszeichnung „Stammkunde“ (vorher Basar-Tycoon). Der Shabti-Rang heißt „Fayence“ statt „Faience“.
  - Ein neuer Test liest alle Skripte und meldet jeden alten Namen in einem Spieltext. In Kommentaren dürfen die Originalnamen als Beleg stehen bleiben.
- **Spielerdoku aus den Spieldaten:** `docs/BAUPLAENE.md`, `MASCHINEN.md`, `MONUMENTE.md`, `SHABTI.md` und `STEUERUNG.md` werden jetzt mit `tools\docs.ps1` erzeugt (`scripts/core/DocsGen.gd`). Damit sind auch die bisher fehlenden Einträge drin: Teeküche, Prunksänfte, Gerüste und Schrägaufzug (Folgepreis +8 %), Weckhorn ab 500, alle Upgrades aus 0.9.8, die Tasten T und ^. Ein Test schlägt fehl, wenn die Doku nicht mehr zu den Daten passt.
- **OpenCode eingestellt** (Nick: „nutze opencode nicht mehr“). A-015 hat Claude erledigt, `docs/aufgaben/` bleibt als Verlauf.
- **Sounds:** Der Test „Kein Sound setzt hart ein“ schlug ab und zu beim Schnurren fehl (Zufallsrauschen). Die Klänge entstehen jetzt aus einem festen Zufalls-Startwert, der Rauschfilter startet bei jedem Klang neu, und das Schnurren blendet 40 ms ein.
- **Eigener Fortschritt hängt nicht mehr am Namen** (Wunsch von Nick): Jedes Spiel legt beim ersten Start eine zufällige Kennung an (`settings.cfg`, `[player] id`). Der Host merkt sich in der Welt, welche Kennung zu welchem Spieler gehört. Wer seinen Namen ändert, behält Upgrades, Training und Statistik. Einen Namen, der zu einer anderen Kennung gehört, bekommt niemand (Zahl dahinter). Alte Einträge ohne Kennung übernimmt, wer zuerst mit dem Namen kommt. Kennungen gehen nicht an die Gäste. Spielstand-Version 8 (Migration ergänzt `ids`).
- **Hilfe-Datei `HILFE.md`** (Wunsch von Nick): Welt eröffnen, beitreten, welcher Beitrittscode wann passt, Problemlösungen (Firewall, UPnP, Portweiterleitung, VPN, falsche Version, Verbindung verloren, festgesteckt, Spielstände). `docs/ANLEITUNG_MULTIPLAYER.md` verweist darauf.
- README, AGENTS und das Hauptmenü beschreiben das Projekt nicht mehr als „Nachbau“.
- Protokoll 26. Spielstand-Version 8.

## Neu in 0.9.9 (getestet)

Drei Wünsche von Nick nach dem Anspielen von 0.9.8. Die Namensliste (geplant für 0.9.9) rutscht auf 0.9.10.
- **Baumenü bleibt gleich groß.** Beim Tippen in der Suche wuchs und schrumpfte das Fenster je nach Zahl der Treffer. Es gab zwei Ursachen:
  - Die Höhe richtete sich nach der Zahl der Kartenreihen. Jetzt liegen die Karten in einem festen Bereich mit Scrollleiste (zwei Reihen sichtbar). Alte Karten werden sofort entfernt, nicht erst am Ende des Bildes.
  - Die Breite richtete sich nach der breitesten Karte. Texte ohne Umbruch („WÄHLEN · 3 pro Stück“, „Freigeschaltet bei 2.601 Ziegeln“, lange Reiternamen) machten einzelne Karten breiter als 160 Pixel. Diese Texte brechen jetzt um oder enden mit „…“. Die Beschreibung unten hat zwei Zeilen fest.
  - Der Netzwerktest misst das Fenster bei acht Suchen: immer 1180 × 776.
- **Weichere Sounds** (Nick: „bisschen zu hart, vor allem beim Laufen“):
  - Jeder Sound blendet länger und runder ein (Standard 8 ms statt 4 ms, Schritte 25 ms) und läuft durch einen Tiefpass gegen harte Höhen (Standard ca. 2,4 kHz, Schritte ca. 0,5 kHz).
  - Schlaggeräusche (Ziegel setzen, Aufprall, Trommel, Peitsche, Klick) sind leiser.
  - **Schritte** sind neu: ein weiches, dunkles Rascheln ohne harten Anschlag, Pegel 0,09 statt 0,16. Die Tonhöhe schwankt nur noch um ±6 % statt ±15 %.
  - Der Menü-Klick ist ein tieferer, weicherer Ton.
  - Neue Tests prüfen, dass kein Sound hart einsetzt und dass der Schritt dunkel klingt. Zum Probehören liegen die neuen WAVs in `build/sounds/`, die alten von 0.9.8 in `build/sounds_alt_098/`.
- **Konsole für den Notfall** (eigene Erweiterung, im Original nicht vorhanden):
  - **Nur der Host** schaltet sie an oder aus: Einstellungen → Spiel → „Konsole erlauben (nur der Host)“, Standard aus. Bei Gästen ist der Schalter ausgegraut, darunter steht, ob sie an ist. Die Einstellung liegt in `settings.cfg` des Hosts, nicht im Spielstand.
  - Ist sie an, öffnet jeder Spieler sie mit **^** (frei belegbar). Der Server prüft jeden Befehl. Alles, was etwas ändert, sehen alle im Ereignisfeld („Konsole (Name): geld 5000“).
  - Befehle: `hilfe`, `geld <Zahl>` (±, höchstens 1.000.000 auf einmal, nie unter 0), `karten`, `karte <Kürzel>` (Händlerkarte gratis), `haendler` (Händler sofort an den Kai), `befreien` (zurück ins Lager), `speichern`, `zurueck` (letzten gespeicherten Stand laden), `zurueck sicherung` (Stand davor).
  - Nach `zurueck` bekommen alle Mitspieler den geladenen Stand sofort, niemand muss neu beitreten.
  - Befehlsliste in `docs/KONSOLE.md`, in Einstellungen → Spiel und in der Hilfe, alle aus derselben Liste (`ConsoleCmd.COMMANDS`). Ein Test prüft, dass `docs/KONSOLE.md` alle Befehle enthält.
- **Testfehler behoben:** Seit 0.9.8 kann mit 1 : 400 ein goldener Ziegel (×30 Münzen) trocknen. Im Netzwerktest war das einmal einer der ersten Ziegel, und der Basar-Test „Kauf ohne genug Münzen“ wurde rot. Der Netzwerktest schaltet dieses Glück jetzt ab, goldene Ziegel prüft er gezielt mit `TEST_GOLDEN`.
- Händlerkarten vergibt jetzt eine gemeinsame Funktion `WorldState.trader_grant` (Handel und Konsole).
- Protokoll 25. Spielstand-Version unverändert (7).

## Neu in 0.9.8 (getestet)

Grundlage ist die Videoauswertung in `docs/REFERENZ_VIDEOS.md`, Abschnitt „Veredeln- und Gold-Upgrades“. Belegt ist im Video jeweils der erste Schritt jedes Werts, die höheren Stufen sind [A].
- **Upgrade-Menü (F) für vier weitere Maschinen.** Es ist dasselbe Menü wie beim Polierrad, die Gesamtstufe steht im Tooltip-Titel. Die F-Zeile zeigt, wie viele Upgrades das Team gerade bezahlen kann.
  - **Glasurofen** (LEVEL x/8): Brenndauer 3 s → 2 s für 2.000, Ladung 20 → 30 für 1.500, Mannschaft 2 → 3 Plätze für 4.000 [V].
    - Grundwerte jetzt wie im Video: 20 Ziegel rein, 60 raus, alle 3 s einer. Vorher waren es 8 und 6 s [A].
    - Shabti können am Ofen arbeiten und beschleunigen das Brennen um den Crew-Bonus [A]. Ohne Mannschaft brennt der Ofen weiter.
  - **Druckerpresse** (LEVEL x/5): Takt ×1 → ×1,5 → ×2,2 für 2.500 / 8.000, Prägeplatte 85 % → 90 % für 2.000 [V], → 95 % [A]. Fächer 12 statt 20 [V].
  - **Siebschale** (LEVEL x/12): Waschtempo, Goldgehalt (4,0 → 4,6 Splitter/kg), Tonbehälter (6 → 12 kg), Schale (60 → 120), Mannschaft (1 → 2) [V].
    - Grundgehalt 4,0 Splitter/kg [V], vorher 3,0 [A].
    - Ein zweiter Shabti wäscht mit 60 % [V-Regel „×1, +0,6, …“].
  - **Wiegesieb** (LEVEL x/12): Schaukeltempo ×1 → ×1,5 → ×2, Goldgehalt bis 3,8, Tonbehälter 12 → 24 kg, Schale 120 → 250, Mannschaft 2 → 3 → 4 [V].
    - Shabti am Wiegesieb schaukeln mit, auch ohne Welle [A, im Video „seine Shabti schaukeln die Wiege“].
- **Schnitzqualität:** Jeder gepresste Ziegel bekommt eine Qualität zwischen Prägeplatte und 100 % [V]. Die Schreiberbank zählt mit 90 % [A]. Die Hieroglyphen-Galerie auf der Prestige-Tafel rechnet jetzt 3 × Durchschnittsqualität je Schnitzerei [V] statt pauschal 270. Wird gespeichert (`carve_q`, `carve_n`).
- **Goldener Ziegel in der Form** [V v5 2:01:35]: Selten (1 von 400 [A]) trocknet in einer Form ein goldener Ziegel. Er leuchtet golden, steht im Tooltip und wird gemeldet. Einsammeln, Shabti, Zahnradhand und Kisten daneben holen ihn als goldenen Ziegel heraus (×30 auf der Pyramide).
- Eigene Texte statt wörtlicher Übernahmen im Upgrade-Menü (Fußzeile, Crew-Zeile, Mannschaftstext, Polierzeit) und im Polierrad-Tooltip („Ohne Welle – …“). Ein Shabti mit „Feine Hände“ oder „Meisterpolierer“ wirkt nur noch am Polierrad, Goldwäscher an den Sieben.
- Protokoll 24. Spielstand-Version unverändert: Maschinen aus alten Spielständen starten auf LEVEL 1, die Schnitzqualität wird mit Standardwert gelesen.
- Neu in CLAUDE.md: Abschnitt „Modellwahl“ (für Hilfsagenten das günstigste passende Modell).
- Kleinigkeit: Das Upgrade-Menü schreibt „1 Platz“ statt „1 Plätze“.

**Version 0.9.7 · 02.12.2026 · Teeküche, Sänfte, Horn ab 500 Ziegeln**

## Neu in 0.9.7 (getestet)

- **Horn des Pharaos frei ab 500 Ziegeln** [V vI 0:12:29]. Bis 0.9.6 war es von Anfang an baubar.
- **Teeküche** (Reiter „Ausruhen & Trainieren“, 150 [V]). Eigener Name: Der Originalname ist eine wörtliche Vorlage für „Mittagsherd“ und steht auf Nicks Namensliste (Punkt 10). Ablauf wie im Original [V v2 0:55:46–0:56:50], Texte eigen:
  - E öffnet den **Teamvorrat**: Nilwasser (frei), Datteln, Teeblätter, Sirup. Gerste, Ziegenmilch, Zwiebeln und Rettich, Honig sind grau („Händler“) – der Nilhändler bietet sie noch nicht an.
  - Zwei Zutaten wählen, „Eingießen“: **Linksklick gießt Zutat 1, Rechtsklick Zutat 2, Leertaste beendet**. Ziel: bis zum roten Strich füllen und die Farbe des Musterglases treffen. Anzeige „Farbe X % · Füllung Y %“.
  - **Güte** = 41 % Füllung + 59 % Farbe [A]. Damit ergibt „Farbe 0 % · Füllung 96 %“ wie im Video 39 %. Stufen (eigene Namen): Dünn < 45 %, Trinkbar < 70 %, Lecker < 90 %, Köstlich.
  - **Brauen**: Hitze startet bei 18 % [V], fällt 5 %/s [A]. Rechtsklick aufs Feuer +12 % [A]. Bei voller Glut 6 s [A], mit Pusten etwa 8 s wie im Video [B]. Tooltip: Fortschritt, Güte, Hitze, „Braucht Hitze – ins Feuer pusten“. Die Glut im Modell leuchtet mit der Hitze.
  - **Tablett**: Fertig nimmt man es mit E in die Hände (getragen wie ein Gebäude), LMB stellt es ab, T hebt es wieder auf. 4 Gläser [V]. Jeder trinkt mit Linksklick. Leer verschwindet es [A].
  - **Bauch voll nach zwei Gläsern** [V]. Ein Glas ist verdaut, wenn seine Wirkung vorbei ist [A].
  - **Rezeptbuch**: 6 Einträge [V]. Bekannt ist am Anfang nur der Tee [V]. Ein Rezept gilt fürs ganze Team als entdeckt, sobald es jemand braut (Meldung, wird gespeichert). Drei Einträge brauchen Händlerware und bleiben „???“.
  - **Getränke** (Namen eigen, Wirkung [V], Zutaten und Dauer [A]):
    - Schattentee (Wasser + Teeblätter): kein Umkippen in der Hitze, Setzweite +15 % (Original: „Setzen +15 %“ – was genau gemeint ist, zeigt das Video nicht), 3 Min.
    - Dattelkühle (Wasser + Datteln): sofort 30 % kühler [A], Hitze steigt halb so schnell [V], 3 Min.
    - Sirupsprung (Teeblätter + Sirup): Springen +35 %, Laufen +10 % [V], 2 Min.
    - Alles andere: Rätselbrühe, 1 Min. eine zufällige der drei Wirkungen oder gar nichts [A].
    - Unter 45 % Güte kommt die **Nebenwirkung** „Wackelbeine“ dazu (Laufen −20 %, 45 s) [A; im Video rot, „Watery 39 %“].
  - **Segensleiste** links zeigt die eigenen Getränke mit Restzeit, die Nebenwirkung rot.
  - Getränkewirkungen stehen im Spielerdatensatz (`drinks`, `belly`) und gelten auf Server und Client gleich. Nur die sofortige Abkühlung läuft beim Trinkenden selbst (Hitze ist lokal).
  - Neue Kernlogik: `scripts/core/HerdSim.gd`. Menü mit Gieß-Minispiel: `scripts/ui/HerdMenu.gd`.
- **Prunksänfte** (Reiter „Spaß und Chaos“, 250, frei ab 400 [V vI 0:12:29, 0:19:07]). Eigener Name statt der Übersetzung des Originalnamens. Belegt ist nur die Karte („Vier Shabti tragen dich; ein Peitschenknall treibt sie an“). Gebaut und benutzt wird sie in keinem Video, deshalb ist der ganze Ablauf [A]:
  - Vier Shabti als Träger an die Sänfte setzen, wie an einen Arbeitsplatz (Linksklick mit einem Shabti in der Hand). Sie laufen zu ihren Plätzen an den Tragstangen.
  - E: einsteigen, sobald alle vier dort stehen. Sonst sagt eine Meldung, was fehlt (Träger, Streik, Protest, Polonaise, noch unterwegs). Mit vollen Händen geht es nicht.
  - Der Fahrgast lenkt wie zu Fuß. Das Tempo bestimmt der langsamste Träger (Shabti-Tempo statt Laufen, kein Sprint, kein Klettern, kein Springen).
  - Unter dem Baldachin ist Schatten (Hitze sinkt).
  - Peitsche aus der Sänfte: Der Knall trifft immer alle vier Träger, sie laufen 8 s lang 50 % schneller (Peitschenwerte wie bisher). Wer übertreibt, löst den Protest aus, und die Träger setzen den Fahrgast ab.
  - Aussteigen mit E oder Leertaste. Die Figur tritt seitlich heraus.
  - Andere Spieler sehen die Figur sitzend. Sänfte und Träger folgen ihr flüssig (Anzeige pro Rechner, die Lage kommt vom Server).
  - Modell: roter Tragsessel mit Kissen, Lehne und Armlehnen auf zwei Tragstangen mit Goldkappen, Baldachin auf vier Goldpfosten mit blau-goldenen Streifen.
  - Lässt sich versetzen und abreißen, solange niemand drinsitzt.
- Protokoll 23. Spielstand-Version unverändert (das Rezeptbuch `recipes` wird mit Standardwert gelesen).

**Version 0.9.6 · 02.12.2026 · Blockade-Hinweis**

## Neu in 0.9.6 (getestet)

- **Blockade-Hinweis wie im Original** [V v2 1:07:26, 1:11:52, 1:12:09], Texte eigen:
  - Die rote Zeile unter der Schicht-Leiste nennt jetzt, **wer** blockiert: das Ding mit den meisten Plätzen, Anzahl, Schicht und was zu tun ist.
    Beispiel: „Lagerhaus blockiert 9 Ziegel auf Schicht 4 – T halten zum Versetzen“. Bei Bändern und Wellen heißt es „mit dem Hammer Q halten zum Abreißen“.
  - Bei mehreren Blockern steht die Gesamtzahl dahinter („(10 Ziegel durch 2 Dinge blockiert)“).
  - Sind nur noch blockierte Plätze übrig: „… steht auf den letzten N Plätzen von Schicht X – …, damit die Schicht fertig wird“.
  - Blockierende Gebäude werden rot eingefärbt, über den blockierten Plätzen stehen durchscheinende rote Säulen.
  - Vorher gab es nur die Sammelmeldung „Lager/Bänder blockieren N Ziegel …“ ohne Einfärbung.
- OpenCode-Aufgabe A-015 angelegt (Bauplan-Liste: Gerüste und Schrägaufzug; Steuerung: Taste T).
- Protokoll 22. Spielstand-Version unverändert.

**Version 0.9.5 · 02.12.2026 · Gebäude versetzen, Schrägaufzug, Ziegel in Originalgröße**

## Neu in 0.9.5 (getestet)

- **Gebäude versetzen (T gedrückt halten)** [V v5 0:21:29–0:21:31, v2 1:06:29, vS 0:16:44]:
  - **Taste T statt E** (Nicks Wunsch, bewusste Abweichung vom Original): Auf E kommt man zu leicht. Im Menü „Steuerung“ als „Gebäude aufheben (halten)“ umstellbar. E bleibt fürs Benutzen und wirkt wie vorher sofort.
  - Geht mit jedem Werkzeug. Nach 0,5 s [B: im Original unter 1 s] trägt man das Gebäude, samt Inhalt (ein volles Lager bleibt voll [V]).
  - Beim Tragen: kleines Modell zwischen den Händen [V], am Ziel eine Vorschau in voller Größe, grün = frei, rot = blockiert, mit Grund [V].
  - Tasten: LMB absetzen, R drehen, Q gedrückt halten einpacken. Einpacken erstattet wie Abreißen [V „Einpacken +24“].
  - Absetzen prüft der Server mit denselben Regeln wie beim Bauen (gemeinsame `World.place_spot`).
  - Andere Spieler sehen das Gebäude klein vor der Brust der Figur.
  - Nicht tragbar: Monumente, Ziegelbasar, Shabti-Markt, Nilkai, Karren, Trommel. Gerüste nur leer und ohne Spieler darauf.
  - Technik: Das Gebäude verlässt beim Aufheben die Welt (`WorldState.held`). Maschinen, Bänder und Shabti laufen deshalb nicht gegen ein Gebäude, das unterwegs ist.
  - Ein Shabti, dessen Arbeitsposten getragen wird, wartet und arbeitet danach weiter.
  - Speichern während des Tragens schreibt das Gebäude an seinen alten Platz; verlässt der Träger das Spiel, geht es dorthin zurück.
- **Schrägaufzug** (eigener Name; Original: Schlittenaufzug, 200 Münzen, frei ab 800 [V]):
  - Gehört auf das Feld direkt vor der untersten Schicht und dreht sich selbst zur Pyramide.
  - E: Der Käfig zieht die Figur die Stufen hinauf bis zur obersten fertigen Stufe davor und fährt leer zurück. Was man trägt, fährt mit.
  - Benutzung und Aussehen sind in keinem Video zu sehen, deshalb [A]: Tempo 5 m/s entlang der Schräge (ganze Pyramide ≈ 18 s), mindestens 2 s, Folgepreis ×1,08 wie bei den Gerüsten.
  - Modell: Holzkäfig auf Kufen, Schienen die Stufen hinauf.
- **Ziegel in Originalgröße** (Nicks Wunsch) [B v3 3:40, 6:14, 11:44]:
  - Lose (geworfene, fallen gelassene) Ziegel sind jetzt 1,15 m groß statt 2,45 m. Sie passen in eine Ziegelform, etwa halb so groß wie ein Pyramidenfeld.
  - Der Ziegel in der Hand ist schmaler (knapp 1/5 der Bildbreite) und sitzt wie im Original rechts unter der Bildmitte. Mehrere Ziegel stapeln sich weiter als Säule (Original: 7/7 bis zum oberen Bildrand).
  - Der Stapel auf der Figur ist kleiner.
- **Shabti-Figuren neu** (Nicks Hinweis „sehen komisch aus“), eigenes Aussehen aus Grundformen:
  - Körper in der Materialfarbe, verschränkte Arme, Goldkragen.
  - Gut sichtbares Gesicht mit Augen.
  - Kopftuch mit Laschen und Goldstreifen.
  - Vorher verdeckte ein blauer Kasten fast den ganzen Kopf.
  - Gilt am Markt und bei der Arbeit. Am Stand stehen die Figuren jetzt größer.
- **Shabti-Markt-Tooltip:** zeigt jetzt „E – Shabti anwerben“ wie der Ziegelbasar „E – Einkaufen“ (vorher nur der Name).
- Hilfe ergänzt. Protokoll 21. Spielstand-Version unverändert (getragene Gebäude stehen im Spielstand an ihrem Platz).

**Version 0.9.4 · 02.12.2026 · Baugerüste, „Shabti“ statt „Schabti“**

## Neu in 0.9.4 (getestet)

- **Baugerüst** (40 [V]) und **Breites Baugerüst** (70 [V]), Reiter „Pyramide“, beide ohne Freischaltgrenze [V vS 1:04:49]. Im Original heißen sie „Gerüstplattform“/„Breite Gerüstplattform“; die Namen sind eigene.
  - **Folgepreis ×1,08** [V]: Das zweite Baugerüst kostet 43, das zehnte breite 140, das elfte 151. Alle 14 Erstattungen aus den Videos (bis +1.117) passen genau zu round(70 · 1,08ⁿ) ÷ 2. Dafür kennt `Cfg.plan_price` jetzt das Feld `mult`; alle anderen Baupläne behalten den festen Aufschlag.
  - **Lage:** Mit dem Hammer auf eine Stufenoberseite oder eine Stufenwand zielen, dann hängt das Deck außen an der Kante dieser Stufe, auf Höhe der Oberkante, und ragt nach außen über die tieferen Stufen [V/B vS 1:20:34]. „Außen“ ergibt sich aus der Seite der Pyramide; an einer Ecke entscheidet R. Größe 2×2 bzw. 4×2 Felder (entlang × nach außen) [B, grob aus den Bildern]. Die innere Reihe braucht auf ganzer Länge gesetzte Kantenziegel, nichts darf auf oder direkt unter dem Deck stehen.
  - **Deckfelder sind Boden:** Bänder, Wellen, Steinrampen und Gebäude dürfen darauf, auch Gebäude, die sonst nicht auf die Pyramide dürfen (Ventilator, Maschinen, Ziegeltribok). Ein Lager passt halb auf die Stufe, halb aufs breite Deck. Man kann darauf laufen (Kollision).
  - **Abreißen** nur, wenn nichts darauf steht oder liegt (Band, Welle, Gebäude, lose Ziegel) und kein Spieler darauf ist [V v5 3:03/3:06, eigene Texte]. Die Kantenziegel, an denen ein Gerüst hängt, lassen sich so lange nicht wegmeißeln. Erstattung wie bei allen Bauplänen: voll in der ersten Minute, danach die Hälfte [V passt].
  - Modell aus Grundformen: Bohlendeck, Tragbalken, Pfosten bis zur nächsten Fläche darunter, X-Streben außen, Geländer.
- **„Shabti“ statt „Schabti“** (Nicks Wunsch): Shabti-Markt (Schild, Menü, Meldungen, Hilfe, Übersicht) und Shabti-Profil. Die interne Kennung `schabti_markt` bleibt wegen der Spielstände.
- **Testläufe ändern die Einstellungen nicht mehr:** Mit `--name`, `--autotest` oder `--shot` speichert das Spiel keine `settings.cfg` (vorher schrieb der Testgast „Gast“ als Spielernamen hinein).
- Hilfe ergänzt. Protokoll 20. Spielstand-Version unverändert (Gerüste sind normale Objekte).

**Version 0.9.3 · 02.12.2026 · Steinrampe, neue Sounds, Lautstärke-Regler**

## Neu in 0.9.3 (getestet)

- **Steinrampe** (Reiter „Pyramide“, 25 [V], jedes weitere +5 [A]): ein Steinkeil, drei Felder lang [V „drei Blöcke lang“], steigt eine Stufe an. R dreht beim Bauen (rastet auf die vier Rasterrichtungen ein), sie rastet aufs 2,5-m-Raster. Erlaubt auf dem Boden und auf der Pyramide, wenn alle drei Felder frei und gestützt sind (Boden oder Ziegel darunter); blockiert Pyramidenzellen, auf denen sie liegt; nichts anderes darf auf ihre Felder. Begehbar über eine eigene Keil-Kollision – damit kommt man **auch mit dem Karren** nach oben (Karrenschieber können nicht klettern). Im Zickzack an der Stufenkante entlang erreicht man Stufe um Stufe [V „leg sie im Zickzack“].
- **Neue Sounds:** alle Effekte neu erzeugt – gefiltertes statt rohes Rauschen, Glocken- statt Piepstöne, weiches Ein-/Ausblenden, einheitliche, eher leise Pegel; Schritte haben einen eigenen leisen Sand-Sound statt des Aufprall-Geräuschs. Zum Probehören legen die Logik-Tests alle Sounds als WAV in `build/sounds/` ab.
- **Lautstärke** (Einstellungen → Audio): „Ton an“, Gesamtlautstärke, Effekte, Stimmen (Zurufe). 0 = wirklich stumm (Bus stumm geschaltet). Gilt sofort, gespeichert in `settings.cfg`.
- Hilfe ergänzt. Protokoll 19.

**Version 0.9.2 · 02.12.2026 · Eigene Texte statt Originaltexte**

## Neu in 0.9.2 (getestet)

Neue Projektregel (siehe `CLAUDE.md`): Mechaniken und Werte orientieren sich am Original, **Texte, Namen und Aussehen formulieren wir selbst**.
- **Prestige-Karte:** Unten steht jetzt „PYRAMIDCOOP · gemeinsam gebaut“ statt des Originaltitels.
- **Kartentexte in `Cfg.gd` neu formuliert:** Kurztexte und Beschreibungen der Baupläne, Händlerkarten (dazu zwei Kartentypen), Stufentexte im Ziegelbasar. Alle Zahlen und Wirkungen sind unverändert.
- **Namensvorschläge** für die Pyramide: Die drei übersetzten Originalvorschläge sind durch eigene ersetzt („Der Krumme Kegel“, „Das Gipfelwerk von %s“, „Lehmgebirge“).
- **Texte außerhalb von `Cfg.gd`:** Alle Spieltexte per Skript mit den Zitaten in `docs/REFERENZ_VIDEOS.md` abgeglichen (5 gleiche Wörter am Stück). 18 Stellen neu formuliert: Tooltips (Horn, Bastet, Conga, Garderobe, Palmenschleuder lesen jetzt `Cfg.PLANS.<id>.short` statt einer eigenen Kopie), Blasebalg-Tooltip, Garderoben-Menü, Shabti-Status „Ohne Aufgabe – …“, Meißel-Hinweis, Tastenhinweise in HUD, Bauplan- und Shabti-Menü, Training und Goldfieber; in `Cfg.gd` zusätzlich Tontrichter, Schilfband, Sonnensegel, Conga.
- Noch nicht umbenannt: die **Namen** der Baupläne, Upgrades, Segen und Shabti-Eigenschaften – siehe offene Aufgaben.
- Protokoll 18.
- **OpenCode:** A-013 war schon abgenommen; die Texte in `docs/BAUPLAENE.md` sind durch 0.9.2 veraltet → A-014 (auch `docs/UPGRADES.md`), von Claude erledigt.

**Version 0.9.1 · 02.12.2026 · Conga-Trommel und Garderobe**

## Neu in 0.9.1 (getestet)

- **Conga-Trommel** (Spaß und Chaos, 60 [V]): „Eine Darbuka. Heb sie mit [E] auf und spiel sie mit [LMB]: Shabti in der Nähe lassen alles fallen und tanzen Polonaise hinter dir. Nochmal [LMB], und sie bleiben stehen.“ [V]
  - E hebt die Trommel auf (sie schwebt vor dir), E stellt sie wieder ab.
  - Linksklick trommelt: Alle Shabti in 10 m [A] lassen fallen, was sie tragen (Ziegel landen auf dem Boden), und folgen deiner Spur im Abstand von 1,5 m [A]. Nochmal Linksklick: Sie bleiben stehen und haben keinen Job mehr.
  - Eigener Trommelklang, rote Kelchtrommel mit Goldbändern.
- **Garderobe** (Ausruhen & Trainieren, 150 [V]): „Probier deine Schuhe und Handschuhe an einem Bronzespiegel an.“ E öffnet die Auswahl: 6 Handschuhfarben, 6 Schuhe (oder barfuß) [Farben A]. Alle Spieler sehen deine Wahl an deiner Figur, die Ego-Hände wechseln mit. Wird im Spielstand gespeichert.
- Hilfe ergänzt. Protokoll 17.

**Version 0.9.0 · 02.12.2026 · Wurfmaschinen und Maurermeißel: Ziegeltribok, Taubenschlag, Tonkatapult**

## Neu in 0.9.0 (getestet)

Vier weitere Karten aus den Original-Reitern (Name, Preis, Freischaltung und Kurztext [V], Werte [A]):
- **Ziegeltribok** (Reiter „Pyramide“ und „Spaß und Chaos“, 1.400, frei ab 1.200): „Schleudert Ziegelsalven direkt auf die Pyramide.“ Fasst 20 Ziegel (von Hand, Band oder Zahnradhand). Alle 5 s fliegt eine Salve aus 5 Ziegeln auf die nächsten freien, gestützten Stellen in 30 m; die Ziegel fliegen sichtbar im Bogen, Münzen gehen in die Teamkasse.
- **Taubenschlag** (Spaß und Chaos, 2.800, frei ab 3.000): „Tauben fliegen Ziegel einzeln auf die Pyramide.“ Fasst 20 Ziegel, alle 2 s trägt eine Taube einen Ziegel bis 45 m weit.
- **Tonkatapult** (Spaß und Chaos, 700): „Klatscht Ton auf einen Schwung leerer Formen auf einmal – oder in ein Sieb.“ Fasst 40 kg Ton (Lehmschale oder Band). Alle 6 s füllt es auf einen Schlag alle leeren Formen in 10 m; findet es keine, wirft es den Ton in eine Siebschale oder ein Wiegesieb.
- **Maurermeißel** (Pyramide, 150): „Schlag einen Ziegel wieder heraus, kostenlos. Der Ziegel ist verloren.“ Einmal kaufen (beim ersten Schlag), dann mit dem Hammer auswählen: Linksklick schlägt den Ziegel heraus, nur wenn nichts darauf liegt. Keine Rückerstattung.
- Maschinen-Ziegel zählen bei „Handarbeit“ im Prestige nicht als von Hand gesetzt.
- Hilfe ergänzt. Protokoll 16.
- **OpenCode:** A-012 abgenommen (eine Kleinigkeit korrigiert – deutlich besser als A-011). Neue Aufgabe A-013.

**Version 0.8.9 · 02.12.2026 · Spaß und Chaos: Horn des Pharaos, Bastet, Palmenschleuder; Peitschen-Protest**

## Neu in 0.8.9 (getestet)

Grundlage: Bauplan-Seiten aus v5 (0:25:00, 0:54:06, 2:25:54), vollständig in `docs/REFERENZ_VIDEOS.md` abgeschrieben. Dabei kam heraus, dass dem Nachbau zwei ganze Reiter fehlen: **Pyramide** (6 Karten) und **Spaß und Chaos** (9 Karten). Die ersten drei sind jetzt drin:
- **Horn des Pharaos** (350 [V]): „Ein Stoß: Das ganze Team trocknet und läuft schneller.“ E bläst hinein: 1 Minute Formen +25 % und Laufen +15 % für alle, danach 3 Minuten Pause [Werte A]. Messinghorn auf einem Gestell, eigener Hornklang.
- **Bastet, die Tempelkatze** (150 [V]): „Streichel die Katze; ihr Schnurren trocknet Formen in der Nähe schneller.“ E streichelt: 30 s Schnurren, Formen in 6 m +50 % [Werte A]. Schwarze Katze mit Goldhalsband auf rotem Kissen, schnurrt sichtbar und hörbar.
- **Palmenschleuder** (120 [V]): „Spring rein und lass dich samt Ziegeln auf die Pyramide schleudern.“ E: Die gespannte Palme schnellt vor und wirft dich auf einer Wurfparabel auf die oberste fertige Stufe auf deiner Seite. Was du trägst, fliegt mit.
- **Peitsche, echte Regel** [V „Lass sie über einer Crew knallen: +50 % Arbeit. Übertreib es: Sie protestieren.“]: +50 % stimmte schon. Neu: Wer in 30 s 4-mal getroffen wird, protestiert 20 s lang („Genug gepeitscht!“) und arbeitet nicht [Zahlen A]. Damit ist der offene Punkt „Peitsche: Wirkung klären“ erledigt.
- Sonnensegel-Text wie im Original („Schatten auf vier Pfosten: Stell dich drunter und kühl dich ab.“).
- Hilfe ergänzt. Protokoll 15.
- **OpenCode:** A-011 abgenommen (Inhalt neu geschrieben), neue Aufgabe A-012 (Bauplan-Liste).

**Version 0.8.8 · 01.12.2026 · Spielende Teil 2: Mutterschiff, Lager abbauen, Abflug**

## Neu in 0.8.8 (getestet)

- **Lager abbauen** [V v2 74:25–75:30]: Nach der Krönung kommt ein Mutterschiff (Untertasse mit grüner Kuppel und Lichterring, eigenes Modell) und beamt das Lager hoch.
  - Meldung „Das Mutterschiff beamt das Lager hoch – hilf mit!“; Kasten „LAGER ABBAUEN · N Dinge übrig · Das Mutterschiff mag keine Unordnung.“ mit Fortschrittsbalken.
  - Zu den Dingen zählen alle Gebäude außer den Monumenten, dazu Band- und Wellenfelder, lose Ziegel und Shabti. Monumente bleiben stehen.
  - **Linksklick halten** und übers Lager ziehen: Der Strahl holt alles unter dem Fadenkreuz hoch, ohne Rückerstattung. Das Schiff beamt zusätzlich alle 2 s selbst etwas [A].
  - Bei 0: „Das Lager ist abgebaut. Das Mutterschiff hebt ab …“. Kamerafahrt, das Schiff fliegt über die Spitze und verschwindet im Himmel, unten „Und so haben sie die Pyramiden gebaut.“ Danach geht es zurück in die Welt.
  - Der Stand wird gespeichert; nach dem Laden mitten im Abbau ist das Schiff wieder da.
- Nicht übernommen: der Globus „Wo steht sie?“ mit Weltrangliste (braucht einen Online-Dienst).
- Hilfe ergänzt. Protokoll 14.
- **OpenCode:** A-011 (Spezialgebiete in `docs/SHABTI.md`) in Arbeit.

**Version 0.8.7 · 01.12.2026 · Spielende: Schicht-Bonus, Schlussstein krönen, Prestige-Tafel**

## Neu in 0.8.7 (getestet)

Grundlage: englisches Video v2 (HMlOe4Uk3bA) 72:30–74:20, Einzelbilder in voller Auflösung ausgewertet.

- **Schicht fertig** [V]: großes Banner „SCHICHT 21 / 26 FERTIG!“ mit „+678 Münzen fürs Team“, bei steigendem Wert „ZIEGEL SIND JETZT 9 WERT!“ und „Fleißigste Bauer: Name Anzahl“.
  - Bonus = 80 % des Ziegelwerts der Schicht. Die Formel passt exakt auf alle drei Video-Werte (121 × 7 × 0,8 = 678, 49 × 8 → 314, 9 × 10 → 72).
- **Schlussstein** [V]:
  - Die Spitze lässt sich nicht mehr normal setzen. Fehlt nur noch sie: Meldung „Der Schlussstein wartet – alle auf den Gipfel!“ und Anzeige „ZUM GIPFEL · 1 / 2“ mit den Namen derer, die oben stehen.
  - Auf die Spitze zeigen, **E**: Dialog „Benenne eure Pyramide · Alle werden den Namen sehen. Für immer. Wähl weise.“ mit Namensvorschlag, WÜRFELN, „Noch nicht“ und „KRÖNEN!“.
  - Krönen geht erst, wenn **alle** auf dem Gipfel stehen [A, Anzeige „1 / 1“ im Video]. Der oberste Ziegel in den Händen wird zum Schlussstein.
  - Alte Spielstände, in denen die Spitze schon frei gesetzt wurde, bekommen sie beim Laden wieder frei.
- **Prestige-Tafel** [V]: Kamerafahrt um die fertige Pyramide, HUD ausgeblendet, rechts „DIE PYRAMIDE VON … · PRESTIGE“.
  - Die Posten erscheinen nacheinander, der aktuelle groß im dunklen Kasten, Prestige zählt hoch. Leertaste beschleunigt.
  - Posten: Mauerwerk, Gold in den Mauern (300 je goldenem Ziegel [V]), Verkleidete Ringe, Goldene Spitze (+7.500 [V]), Hieroglyphen-Galerie.
  - Auszeichnungen für Spieler [Name und Wert V]: Chefarchitekt 2.500, Midas 2.500, Der Schreiber 2.000, Schlammschleuderer 1.500, Mittleres Management 1.500, Basar-Tycoon 1.000, Karrenkapitän 1.000. Dafür zählt das Spiel jetzt je Spieler mit: von Hand gesetzt, aus dem Karren, goldene und geschnitzte Ziegel, geschöpfter Lehm, angeheuerte Shabti, Basar-Ausgaben.
  - Multiplikatoren [V]: Handarbeit ×1,15 (ab 90 % von Hand), Flotte Dynastie ×1,25. Rechenweg wie im Video: Summe × 1,15 × 1,25.
  - Rang-Karte mit Buchstabe und Titel, Prestige, Bauzeit, Ziegeln, Schnitzereien, „Gekrönt von / am“ und der Crew. **F10** speichert die Karte als Bild, **Esc** geht zurück ins Spiel. Später wieder über Esc → „Prestige-Tafel“.
  - Geschätzt [A]: Punkte fürs Mauerwerk je Ziegelsorte (≈ Video ±3 %), Punkte je verkleidetem Ring, je Schnitzerei (unsere Schnitzereien haben keine Qualität), die Zeitgrenze von 12 Std. für „Flotte Dynastie“ und die Ränge A–D (nur S „Buchstäblich aus dem All sichtbar“ ist belegt).
  - Nicht übernommen: „Friesmeister“ (es gibt keine Friesziegel), „Combos“ und die Weltrangliste „#59 in the world“ samt Globus – die brauchen einen Online-Dienst (0-€-Budget).
- **EXE im Hauptordner:** `PyramidCoop.exe` liegt jetzt direkt im Projektordner. In `.gitignore` steht dafür eine neue Zeile `/PyramidCoop.exe`, damit die 110-MB-Datei nicht im Commit landet.
- Hilfe um „Die Spitze krönen“ ergänzt. Protokoll 13.

## Neu in 0.8.6 (getestet)

- **Nil-Kai und Nilhändler** (aus Video v5, 2:26–2:28 [V]):
  - Jede Welt hat am Ufer einen Nil-Kai mit Sonnendach, Händlertisch und Waage. Alte Welten bekommen ihn beim Laden (Spielstand-Version 7).
  - Ab 2.000 Ziegeln [A] legt ca. alle 2 Minuten [V „Nächster Händler in ca. 2 Minuten“] ein Boot an und bleibt 4 Minuten [V]. Meldung „Ein Händler legt am Nil-Kai an – 4 Min. zum Handeln!“ [V]. Händler: Händlerin Tiye, Kapitän Ahmose [V].
  - Menü „DER NILHÄNDLER“ mit drei Karten, ANNEHMEN / VERWERFEN, Abfahrt-Countdown und dem Fußtext aus dem Video [V]:
    - **Vergoldete Handschuhe:** 2.400 Münzen + 50 Goldplättchen + 75 glasierte Ziegel → jeder Klick setzt 4 Ziegel [V].
    - **Ras Almanach:** 3.200 Münzen → Sonnentrocknungs-Wissen +1 für alle [V].
    - **Sonnenobelisk:** 1.850 Münzen + 15 goldene Ziegel + 75 kg Ton → Bauplan; Formen in 7 m trocknen 60 % schneller [V]. Baupreis 600 [A].
  - Preise schwanken je Besuch um bis zu ±20 % [A, V „Die Preise ändern sich bei jedem Besuch“]. Gekaufte Karten kommen nicht wieder.
  - Waren bringt man von Hand (Linksklick am Kai) oder per Förderband in den Kai. Münzen werden beim Annehmen bezahlt; fährt das Boot vorher ab, verfällt die Karte ohne Erstattung [A].
- **Shabti-Spezialgebiete** (eigene Ergänzung auf Wunsch, nicht aus dem Original):
  - Jedes Marktangebot kann genau eine Sache besonders gut (★, gold im Markt und im Profil): Lehmgräber (Lehm schöpfen +100 %, dabei 30 % flinker), Krugträger (+50 % Lehm pro Gang), Meistermaurer (trägt beim Bauen doppelt so viele Ziegel, setzt 50 % schneller), Laufbursche (+40 % Tempo beim Schleppen und Bauen), Goldwäscher (Sieben +100 %), Meisterpolierer (Polieren +100 %), Kraftsportler (Training +100 %), Tretradläufer (Tretrad +50 %).
  - „Am besten in“ im Profil berücksichtigt das Spezialgebiet.
  - **Neu würfeln:** Knopf im Shabti-Markt, 100 Münzen, sofort drei neue Angebote (für alle Spieler gleich, Meldung im Verlauf).
  - Alte Marktangebote ohne Spezialgebiet werden beim Laden einmal neu gewürfelt.
- **Trinken:** Ein Schluck aus dem Wasserkrug senkt die Hitze um 20 % (vorher 60 %) und geht nur alle 2 Minuten. Der Tooltip zeigt die Restzeit.
- **„Erste Schritte“ sicher gespeichert:** Der Fortschritt stand schon im Spielstand, hing aber am Spielernamen. Jetzt merkt sich das Spiel die erledigten Schritte zusätzlich je Welt in den Einstellungen und meldet sie dem Host. Bei einem Namenswechsel geht nichts mehr verloren. Der Markt-Timer wird jetzt ebenfalls gespeichert.
- **Hilfe** um Nil-Kai, Spezialgebiete und Trinken ergänzt. Protokoll 12.
- **OpenCode:** A-010 (Bauplan-Liste 0.8.5) abgenommen, Tabellenformat korrigiert. Neue Aufgabe A-011 (Spezialgebiete in `docs/SHABTI.md`).

## Neu in 0.8.5 (getestet)

- **Ziegel überall setzen** (Wunsch Nick):
  - Spieler können jetzt überall auf der Pyramide setzen, auch wenn die Schicht darunter noch Lücken hat. Der Hinweis „Braucht einen Ziegel darunter“ entfällt.
  - Shabti am Arbeitsposten bauen weiter ordentlich von unten nach oben.
- **Lehmhaufen** (Reiter Ton, frei ab 400 Ziegeln [V], Preis 150 [A]):
  - „Lagert 40 kg Ton; Bänder füllen es und tragen ihn ab“ [V].
  - Mit der Lehmschale: leere Schale → Ton nehmen, volle Schale → hineinkippen (wie im Video: „3.9 kg nehmen“, „Put 3.9 kg in“).
  - Der Haufen wächst sichtbar mit dem Füllstand.
- **Ton auf Bändern:**
  - Ton fährt als **Tonklumpen** (1 kg [A]): Bänder, die von einem Lehmhaufen wegführen, tragen ihn ab; Bänder, die in einen Lehmhaufen oder Tontrichter führen, füllen ihn.
  - Nimmt ein Spieler einen Klumpen vom Band, landet er in der Lehmschale, nie im Ziegelstapel.
  - Ziegel passen nicht in den Lehmhaufen, Ton nicht in den Goldtiegel.
- **Tonschöpfer** (frei ab 6.000 Ziegeln [V], Preis 2.400 [A]):
  - „Der große Bruder des Schlammrads: antreiben und eine Fabrik füttern“ [V].
  - Am Flussufer per Welle antreiben; er legt Tonklumpen auf Bänder, die von ihm wegführen. 1,5 kg je Umdrehung, 12 Belastung je U/min [A].
- **Tontrichter fasst 20 kg** statt 40 kg (laut Video „Schluckt 20 kg Ton“, Tooltip „5.8 / 20 kg“).
- **Lager neu geordnet:** Shabti-Markt links und Schattenhütte rechts neben dem Ziegelbasar, wie gewünscht. Alte Welten werden beim Laden umgestellt (Spielstand-Version 6).
- **Hilfe** um Ton auf Bändern und freies Setzen ergänzt. Protokoll 11.


## Neu in 0.8.4 (getestet)

- **Schattenhütte gratis:** Jede Welt hat von Anfang an eine Schattenhütte, rechts neben dem Ziegelbasar (vom Lager aus gesehen); die Öffnung zeigt zum Lager. Sie gehört wie Basar und Fitnessstudio zur Grundausstattung.
- **Wegweiser „Fitnessstudio“** steht jetzt direkt am Fitnessstudio (vorher neben dem Formenregal).
- **Bestehende Welten** bekommen sie beim Laden automatisch dazu (Spielstand-Version 4). Wer schon eine gebaut hat, bekommt keine zweite. Wer die erste 0.8.4-EXE gespielt hat, bei dem rückt die Gratis-Hütte beim Laden an den neuen Platz (Version 5).
- Weitere Hütten lassen sich weiter über die Baupläne kaufen.
- **OpenCode:** A-008 (Tastenliste `docs/STEUERUNG.md`) ohne Korrekturen abgenommen.

## Neu in 0.8.3 (getestet)

- **„Erste Schritte“ statt „Ab ins Fitnessstudio“** (unten links; eigene Ergänzung auf Wunsch, das Original heißt anders):
  - Oben steht der Fortschritt „2 / 6“ mit Balken.
  - Erledigte Schritte sind grün abgehakt, der aktuelle ist hervorgehoben, die nächsten sind gedimmt.
  - Darunter erklärt ein Satz den aktuellen Schritt mit den eigenen Tasten, z. B. „Geh zur großen Pyramide in der Mitte. Zeig auf ein freies Feld … und setz ihn mit [Linksklick]“.
- **Hilfe-Seite:** Einstellungen → Reiter „Hilfe“. Dort steht alles zum Nachlesen:
  - Ziel des Spiels, wie ein Ziegel entsteht, Pyramide bauen, Hitze und Schatten.
  - Training, Münzen und Baupläne, Shabti und Peitsche, Bänder und Antrieb.
  - Bessere Ziegel, Monumente, Mehrspieler und alle Tasten.
  - Alle Tasten stehen in der eigenen Belegung da.
- **Tasten frei belegen:** Einstellungen → Reiter „Steuerung“.
  - 22 Aktionen, jede auf eine beliebige Taste oder Maustaste. Doppelt belegte Tasten werden angezeigt („auch: …“).
  - „Alle Tasten auf Standard zurücksetzen“. Standard ist die bisherige Belegung.
  - Tooltips, Gegenstandsleiste, Erste Schritte und Hilfe zeigen die eigene Taste.
- **Third-Person von vorne:** V schaltet jetzt durch Ego → Third-Person von hinten → Third-Person von vorne (auch in Einstellungen → Spiel).
  - Von vorne zielt man weiter in Blickrichtung der Figur.
  - An Hantelbank, Laufband und in der Schattenhütte sieht man sich in Third-Person aus einer festen Kamera schräg von vorne.
- **Third-Person ruckelt nicht mehr:**
  - Kamera und eigene Figur werden zwischen den Physik-Schritten geglättet (60 Hz Physik bei 165 Hz Bildschirm).
  - Die Blickrichtung folgt der Maus jedes Bild.
- **Spielerfigur von hinten:** gerundeter Kopftuch-Behang mit goldenem Zopf statt Kasten; die Laschen fallen vor die Schultern.
- **Hitze noch langsamer:** Arbeit in der Sonne +0,2 %/s (≈ 8 min bis zum Umkippen), Stillstehen +0,06 %/s [A].
- **OpenCode:** A-007 (`docs/MONUMENTE.md`) ist inhaltlich fehlerfrei und abgenommen; die Aufgabendatei hat Claude bereinigt.

## Neu in 0.8.2 (getestet)

- **Drei neue Monumente** im Reiter „Monumente“ [V v2 28:50, v5 2:27:20]:

  | Monument | Kosten | frei ab | Ziegel | Segen (Lehmziegel) |
  |---|---|---|---|---|
  | Tempel des Ptah | 1.500 [V] | 3.000 | 407 | Handwerk des Ptah · Veredeln +25 % |
  | Große Sphinx | 2.500 [A] | 6.000 | 460 | Gunst der Sphinx · Münzen pro Pyramidenziegel +15 % |
  | Koloss des Ramses | 4.000 [A] | 10.000 | 755 | Stärke des Ramses · +3 Ziegel pro Stapel |

- **Segen hängt von der Ziegelqualität ab**, wie im Original:
  - Jedes Monument merkt sich, welche Ziegel eingesetzt wurden („Qualität ×1.0“ im Tooltip).
  - Faktoren aus dem Obelisk-Text [V]: poliert ×1,36 (+34 %), glasiert ×2,4 (+60 %), golden ×11,16 (+279 %); geschnitzt ×1,8 [A].
  - Der Koloss mit nur goldenen Ziegeln gibt +33 Ziegel pro Stapel, wie im Original.
- **Wirkungen:**
  - Tempel: Polierstein, Polierrad, Schreiberbank, Glasurofen, Druckpresse und Goldschmiedetiegel arbeiten schneller.
  - Sphinx: mehr Münzen pro Pyramidenziegel. Bruchteile werden gesammelt, damit auch 1-Münzen-Ziegel etwas bringen.
  - Koloss: größerer Ziegelstapel für alle.
- **SEGEN-Liste oben links wie im Video:** Name plus Wirkung, Monumente im Bau mit „Im Bau 204 / 407 · Veredeln +25 %, wenn fertig“.
- **Tooltip wie im Video:** „Gebaut 0 / 407 · Qualität ×1.0 · Veredeln +25 % bei Fertigstellung · Braucht Ziegel“.
- **Modelle:** Pylon-Tempel mit Säulen, liegende Sphinx mit Nemes-Tuch, sitzender Koloss auf dem Thron; Anubis jetzt als liegender Schakal. Beim Füllen erscheinen die Teile von unten nach oben.
- **Spielstände:** Alte Saves (Segen als Liste, ohne Qualität) werden als Lehmziegel-Qualität ×1,0 übernommen.
- **Peitsche des Aufsehers** (Werkzeug 4, Taste **4**) [V v5 2:22:45: Name, Hotbar-Symbol und Modell].
  - Was sie im Original bewirkt, zeigt kein Video. Unsere Umsetzung ist deshalb [A]:
    - **Linksklick** knallt. Shabti in 8 m vor dir arbeiten und laufen 8 s lang 50 % schneller.
    - Streikende Shabti lassen sich nicht antreiben; sie antworten „Erst Lohn, dann Arbeit!“.
  - **Rechtsklick:** Zuruf ans Team („Hopp, hopp, Ziegel für Pharao!“ …). Shabti in der Nähe antworten.
  - **Stimmen:** Sprechblasen über den Köpfen, die alle Spieler sehen, plus eine prozedurale Brabbel-Stimme (tief für Aufseher, hoch für Shabti). Es gibt keine Sprachaufnahmen. Dazu ein Peitschenknall-Sound.
  - Netzwerk: `req_whip`/`ev_whip`, `req_shout`/`ev_shout`. Die Position prüft der Server; zwischen zwei Aktionen müssen 0,8 s liegen.
- **Third-Person-Ansicht (Taste V)**, eigene Ergänzung auf Wunsch (das Original ist Ego-Perspektive).
  - Die Kamera sitzt über der Schulter und weicht Wänden aus.
  - Zielen und Reichweite bleiben wie in der Ego-Ansicht.
  - Die Einstellung wird gespeichert.
- **Schattenhütte** (Ausruhen & Trainieren, 90 Münzen), eigene Ergänzung auf Wunsch.
  - Lehmraum mit Dach, Sitzbank für 3 und drehendem Palmblatt-Fächer.
  - Mit **E** hinsetzen und frei umschauen. Aufstehen mit E, Leertaste oder Laufen.
  - Sitzend kühlt man doppelt so schnell ab (−10 %/s), wer nur drinsteht, ist im Schatten.
- **Hitze:**
  - Man überhitzt langsamer: Arbeit in der Sonne +0,35 %/s statt +0,8 %/s (≈ 4–5 min bis zum Umkippen), Stillstehen +0,1 %/s statt +0,25 %/s.
  - Fehler behoben: Auf Hantelbank und Laufband lief die Hitze gar nicht weiter. Jetzt kühlt der Schatten (z. B. unter dem Sonnensegel) auch beim Training, und die Bank selbst gilt nicht als Dach.
- **Übersicht (Tab) neu aufgebaut:**
  - Oben vier Kacheln: Teamkasse, Pyramide mit Balken, Schicht mit Balken, Spielzeit.
  - Darunter zwei Spalten mit Karten: Spieler, Produktion, Gebaut (alphabetisch, 3 Spalten), Shabti, Segen, Verbesserungen.
- **Grafik-Einstellungen** (Einstellungen → Grafik):
  - **Grafikqualität „Realistisch“** (Standard): indirektes Licht im Bildraum (SSIL), Spiegelungen (SSR), Volumennebel mit Sonnenstrahlen, AgX-Tonemapping, feinere und weichere Schatten (8K-Schattenatlas), höhere Umgebungsverdeckung. „Standard“ schaltet zurück auf den bisherigen Look.
  - **Globale Beleuchtung (SDFGI)** zum Zuschalten, kostet FPS.
  - **Hochskalierung:** AMD FSR 1.0 oder **FSR 2.2**. DLSS gibt es in Godot nicht (das NVIDIA-SDK ist nicht eingebaut); FSR 2.2 ist das Gegenstück und läuft auch auf der RTX 4060. Bei FSR 2.2 wird die Renderauflösung auf 77 % („Qualität“) gesetzt.
  - **Kantenglättung:** Aus, FXAA, TAA oder MSAA 4×. Bei FSR 2.2 glättet FSR selbst.
  - **Third-Person** lässt sich auch hier ein- und ausschalten.
  - Alles wird sofort angewendet und gespeichert. Die Wirkung auf die FPS ist nur auf Nicks PC messbar (der Testrechner hat keine GPU).
- **OpenCode:** A-006 (Shabti-Übersicht) ist abgenommen; Formfehler hat Claude korrigiert.
- Protokoll 10.

## Neu in 0.8.1 (getestet)

- **Spielerfigur wie im Original** [V v5 1:47:20] (`scripts/player/Avatar.gd`):
  - Körper und Kopf: brauner Bohnenkörper, große Comic-Augen mit Lächeln.
  - Kleidung: gestreiftes Nemes-Kopftuch (Spielerfarbe und Gold) mit goldenem Stirnband, weißer Schurz mit Goldgürtel.
  - Hände und Bewegung: schwebende Fausthandschuhe, Lauf-Animation; beim Tragen hält die Figur den Ziegelstapel vor sich.
- **Training wirklich an der Station:**
  - **Hantelbank:** Man legt sich auf den Rücken und sieht die Stange mit den Fausthandschuhen über sich. Jeder Treffer im Kombo-Spiel drückt die Hantel hoch, das sehen alle Spieler.
  - **Laufband:** Man läuft auf der Stelle, die Bretter laufen mit.
  - **Für die anderen:** Sie sehen die Figur liegen bzw. laufen. Pro Gerät trainiert immer nur einer.
  - **Netzwerk:** neue RPCs `req_station`, `ev_station`, `ev_train_rep`.
- **Schilder:**
  - Wegweiser, Ziegelbasar und Shabti-Markt bekommen Holzschilder mit Rahmen, deren Breite sich nach dem Text richtet. Nichts wird mehr abgeschnitten.
  - Die Schrift ist auf beiden Seiten lesbar.
- **A-003, Formenregal ×4 und Ziegelkiste wie im Original:**
  - Formenregal: vier hohe, offene Holzformen mit hellem Band und Seilgriff auf Kufen.
  - Ziegelkiste: Bretterkiste mit Seilgriffen, die Ziegel liegen sichtbar drin.
- **Effekte:**
  - Staubwolke beim Setzen jedes Ziegels.
  - Rauch aus Brennofen, Glasurofen (wenn er brennt) und Goldschmiedetiegel (ab 20 % Hitze).
  - Goldglitzern über der Goldtruhe und wenn goldene Ziegel im Tiegel bereitliegen.
- **Neue Welt:**
  - Der vorgeschlagene Name ist immer frei, z. B. „Pyramide von Nick (2)“.
  - Gibt es den Namen schon, erscheint statt nur einer roten Meldung der Knopf „‚Name‘ laden und hosten“.
- **OpenCode:** A-005 (Upgrade-Liste) ist abgenommen, Formfehler hat Claude korrigiert. A-006 (Shabti-Übersicht) ist vergeben.
- Protokoll 9.

## Neu in 0.8 (getestet)

- **Reiter „Gold“ mit allen 4 Bauplänen aus dem Video** [V v5 1:47:20/1:52:50]:
  - Texte und Preise wie im Original: Siebschale 250 (dann 312), Goldschmiedetiegel 1.500 (dann 2.100), Goldtruhe 150 (dann 180), Wiegesieb 2.500.
  - Freischaltung: Wiegesieb ab 9.236 Ziegeln [V], die anderen drei ab 5.002 [B].
- **Siebschale** mit dem Minispiel **„WIRBEL“** wie im Video:
  - Ton mit der Lehmschale hineingießen (Linksklick), dann **E** zum Sieben.
  - **A** drücken, wenn die Schale links ankommt, **D** rechts. Bewertung „PERFECT“, „GOOD early/late“ oder „MISS“, dazu Kombo ×N.
  - Anzeige wie im Original: „Waschen x %“, „+N diese Charge · M diese Sitzung“, „Schale x / 60“, „Ton x kg“, Stärke-XP.
  - Zufälliges **GOLDFIEBER!** („Das Gold wird schneller weggespült – bleib im Rhythmus!“): schneller, doppelte Ausbeute [A].
  - **Nuggets**: „X HAT EIN NUGGET GEFUNDEN! (+8 Splitter)“ [V].
  - **Linksklick** nimmt die Schale, **Space** tritt zurück.
  - Ein **Shabti** siebt auch, langsamer: Er holt sich selbst Ton an der Grube [V].
- **Gold tragen** [V]: bis zu 100 Goldplättchen in den Händen. Die Gegenstandsleiste zeigt „Gold · vergoldet N Ziegel · [Linksklick] in Tiegel oder Truhe legen · x / 100“.
- **Goldtruhe**: Linksklick legt Gold hinein oder nimmt es heraus (500 Plätze [A]).
- **Goldschmiedetiegel** [V v5 1:51–2:20]:
  - **Hitze**: Rechtsklick pustet ins Feuer. Das Feuer verliert 4 %/s, Shabti in der Mannschaft halten es bei 75 %.
  - **Schmelzen**: Splitter (Schale 60) werden zu flüssigem Gold (Topf 40), bis zu 3,0 Goldplättchen pro Sekunde.
  - **Vergolden**: Ein Ziegel kostet 20 Gold, bei **Weißglut ab 85 % spart man 25 %**. Goldene Ziegel zahlen ×30.
  - Ziegel kommen per Linksklick oder Band in den Korb, goldene Ziegel kommen heraus.
  - Tooltip mit allen Original-Zeilen, z. B. „Hitze 75 % · schmilzt“, „Splitter 24 / 60 · flüssiges Gold 18 / 40“, „3 to gild · 1 golden ready · next 20 Goldplättchen“, „Braucht Goldsplitter – siebe Ton an einem Siebtisch“, „Mannschaft 2/2 … up to 75 %“.
  - **Upgrade-Menü (F)** genau wie im Video: „Goldschmiedetiegel · LEVEL x/11“ mit fünf Spalten Tiegel, Gusszeit, Hitzeverlust, Ziegelbehälter, Mannschaft. Die Video-Preise sind übernommen (800, 4.000, 600, 2.000, 1.500), die übrigen Stufen sind [A].
- **Wiegesieb**:
  - Wird mit einer Welle angetrieben und braucht 6 Belastung je U/min [V].
  - 8 U/min ergibt ×0,5 (50 g/s), 16 U/min ×1 (100 g/s), ab 32 U/min ×2 (200 g/s), wie im Video.
  - Ton 12 kg, Schale 120 Goldplättchen.
- **Sounds (A-002)**: Kurbeln, Zahnräder, Bänder und das Pusten ins Feuer haben jetzt eigene Sounds.
- **Maschinen-Upgrade-Menü** allgemein gebaut, deshalb nutzen Polierrad und Tiegel dieselbe Oberfläche.
- **Netzwerk**: Protokoll 8. Neue RPCs: `req_sieve_hit`, `req_sieve_leave`, `req_gold_take`, `req_gold_put`, `req_tiegel_blow`.

## Aus 0.7

- **Reiter „Veredeln“ mit allen 5 Bauplänen aus dem Video** [V v5 1:42:20], Texte und Preise wie im Original: Polierstein 80, Polierrad 1.640, Schreiberbank 900, Glasurofen 2.800, Druckerpresse 4.000.
- **Polierrad** [V v5 1:37:50]:
  - Poliert Lehmziegel von allein, solange Shabti an den Speichen schieben.
  - Mannschaft wie im Original: Der stärkste Shabti zählt ×1, jeder weitere weniger (+0,6, +0,4, +0,3). Fähigkeit und „Feine Hände“ machen schneller [A].
  - Eine Welle am schwarzen Eingangskasten treibt zusätzlich an (+6 % Tempo je U/min [A]).
  - Eingang und Ausgang: Bänder füllen und leeren das Rad. Linksklick legt Lehmziegel ein oder nimmt fertige heraus.
  - **Upgrade-Menü (F)** genau wie im Video: „Polierrad · LEVEL x/8 · bezahlt aus der Teamkasse“ mit drei Spalten:
    - Polierzeit 2 → 1,4 → 0,9 → 0,6 s/Ziegel.
    - Behälter ×1 → ×2 → ×4 (40/80/160).
    - Mannschaft 2 → 3 → 4 Plätze.
    - Darunter die CREW-Zeile mit dem Beitrag jedes Shabti.
    - Video-Preise: 2.500 / 1.200 / 2.500. Die übrigen Stufen sind [A].
  - Tooltip wie im Original: „Lehm 10 / 80 → poliert 7 / 80 · Alle 0,9 s ein Ziegel · Tempo ×1,5 · Mannschaft 2 / 2 · +149 % · Keine Wellenkraft · ihr schwarzer Eingangskasten ist frei“.
- **Glasurofen**: brennt polierte Ziegel zu glasierten (×5), 6 s pro Ziegel, 8 Plätze [A].
- **Druckerpresse**: angetrieben, prägt Lehmziegel zu geschnitzten Ziegeln (×3), alle 10 s einen bei 16 U/min [V]. Ohne Welle steht sie still.
- **Schreiberbank**: Ziegel auflegen und mit E gedrückt halten plus Mausbewegung schnitzen (dauert doppelt so lange wie Polieren [A]). Ein Shabti schnitzt von selbst. Ergebnis: geschnitzter Ziegel (×3).
- **Neue Ziegelsorte „geschnitzt“** (×3 [V]).
- Maschinen mit Ziegeln darin lassen sich nicht abreißen („Erst die Maschine leeren …“).
- **Netzwerk:** Protokoll 7. Alle Maschinen rechnet der Host. Neue RPCs: `req_machine`, `req_machine_upgrade`.
- **Aufgabenteilung:**
  - A-001 (Multiplayer-Anleitung) ist nach zwei Runden abgenommen.
  - A-002 (Sounds) hat Claude fertiggestellt: Die Version von gpt-oss:20b ließ das Spiel nicht starten.
  - OpenCode bekommt vorerst nur Text- und Doku-Aufgaben (A-004 Bauplan-Liste).

## Aus 0.6

- **Antrieb** (Reiter „Antrieb“, 7 Baupläne wie im Original [V v5 1:06/1:31]):
  - **Welle** (4 pro Stück, als Linie ziehen) und **Getriebe** (30, um die Ecke oder verzweigen).
  - **Wellenaufsatz** (40, eine Pyramidenstufe hinauf) und **Tempo-Zahnräder** (80, ×2 Tempo / ÷2 Kraft).
  - Quellen:
    - **Handkurbel**: 8 U/min, 64 Belastung, solange jemand kurbelt (linke Maustaste gedrückt halten oder ein Shabti).
    - **Tretrad**: 6–28 U/min je nach Tempo des Läufers, 20 Belastung je U/min.
    - **Nil-Wasserrad**: am Ufer, 8 U/min, 256 Belastung, zwei Shabti-Pfleger bis +40 %.
  - Regel wie im Original: Jede Maschine braucht Belastung je Umdrehung. Braucht die Leitung mehr, als sie liefert, steht alles still („Überlastet: braucht 96 Belastung, die Leitung liefert 64 → gestoppt“).
  - **DREHZAHLRÄDER-Menü** (F auf Tempo-Zahnräder): Übersetzung ÷2 … ×3, Verbesserungen bis ×5 und ×8.
- **Neue Maschinen:**
  - **Nil-Schlammrad** (977, angetrieben): schöpft Grubenlehm und schleudert ihn in Formen in 3,5 m.
  - **Topfblasebalg** (900, angetrieben): trocknet Formen in seinem Kegel schneller.
  - **Zahnradhand** (1.800, angetrieben): pflückt fertige Ziegel aus dem Regal vorne und legt sie hinten auf ein Band, in eine Kiste oder ein Lager.
  - **Brennofen** (1.200): Formen in 2,4 m trocknen 4× so schnell. Mehrere Trockner addieren sich „je weniger“ [V].
- **Grafik:**
  - Gelände mit Dünen, Sandrippeln und feuchtem Ufer; Nil mit animiertem Wasser.
  - Tafelberge, Palmen mit hängenden Wedeln, Büsche, Felsen.
  - Ziegel mit Fugen und Relief; Holz- und Materialstruktur auf allen Gebäuden.
  - ACES-Tonemapping, weiche Schatten, Umgebungsverdeckung, Glühen, Dunst, 4× MSAA.
  - Fausthandschuh-Hände wie im Original.
- **Steuerungsanzeige wie im Original:** Statt „LMB/RMB“ zeigen die Tooltips ein Maus-Symbol mit markierter Taste und „GEDRÜCKT HALTEN“; in Texten steht „Linksklick“, „Rechtsklick“ und „Mausrad“.

## Aus 0.5

Grundlage sind die Bauplan-Menüs aus den Videos („Belts“ und „Transportieren“), Details stehen in [docs/REFERENZ_VIDEOS.md](docs/REFERENZ_VIDEOS.md).

- **Förderbänder** (neuer Reiter im Bauplan-Menü, Raster aus 2,5-m-Feldern, deckungsgleich mit der Pyramide):
  - **Schilfband**, 3 pro Stück [V]: mit LMB gedrückt eine Linie ziehen. R dreht den Pfeil, Strg kehrt ihn um. Ziegel fahren mit, am Bandende stauen sie sich.
  - **Förderrampe**, 15 [V]: trägt ein Band eine Pyramidenstufe hinauf oder hinunter. Die Richtung ergibt sich aus der Stufe davor oder dahinter.
  - **Splitter**, 40 [V]: verteilt reihum nach vorne, links und rechts.
  - **Merger**, 40 [V]: nimmt abwechselnd von hinten, links und rechts auf. Normale Bänder nehmen nur von hinten auf, zum Zusammenführen braucht es den Merger.
  - **Sortierer**, 90 [V]: E stellt für die Ziegelsorte in der Hand (sonst polierte Ziegel) den Ausgang um: vorne, links oder rechts.
  - Mit den Händen legt **LMB** einen Ziegel auf ein Band, **E** nimmt einen herunter. Mit dem Hammer entfernt **Q halten** ein Feld.
- **Lagerhaus**, 420 bei einem Exemplar [V]: Speicher für 400 Ziegel. Bänder, die hineinzeigen, füllen es; Bänder, die wegführen, leeren es. Es darf auf der Pyramide stehen, blockiert dort aber die Ziegel darunter. Die rote Warnzeile oben zeigt dann wie im Original „… blockieren N Ziegel auf Schicht n“.
- **Ziegelkiste** jetzt mit **40 Plätzen** [V]. Fertige Formen direkt daneben werfen ihre Ziegel selbst hinein [V]. Bänder füllen und leeren die Kiste.
- **Königlicher Rollsteig**, 20 [V]: ein Laufband für Spieler, wer draufsteht, gleitet in Pfeilrichtung.
- **Arbeitsposten mit den drei Original-Jobs** [V]: **Schleppen** (fertige Formen → Kisten/Lager), **Schlammen** (Lehm → leere Formen), **Bauen** (Kisten/Lager → Pyramide). E schaltet weiter. Preis wie im Original: 300 bei einem Exemplar. Alte Spielstände mit „Sammeln“ werden zu „Schleppen“.
- **Geschmierte Rollen** (Team-Verbesserung im Ziegelbasar, 3 Stufen ab 400 [V]): Förderbänder laufen 25 / 50 / 75 % schneller.
- **Netzwerk:** Der Host simuliert die Bänder. Clients rechnen dieselbe Bewegung zur Glättung mit und bekommen 4× pro Sekunde den echten Stand. Bänder blockieren Pyramidenzellen auf allen Rechnern gleich.
- **Übersicht (Tab):** Ziegel auf Bändern, Förderanlagen und Bandtempo.

## Aus 0.4

- **Shabti-Markt** (Stand im Lager, öffnet bei **400 Ziegeln** [V]): drei Angebote, die sich alle 5 Minuten erneuern. **Ton-Shabti** kosten ~110–140, **Faience-Shabti** ~800–1.200, **Lapis-Shabti** ~1.200–1.900 [V/A]. Jeder hat die Werte Stärke, Tempo, Ausdauer, Fähigkeit und 0–3 Eigenschaften.
- **SHABTI-PROFIL** wie im Original: Name, „FAIENCE SHABTI · IM ANGEBOT/IM TEAM“, JETZT, WERTE, EIGENSCHAFTEN, AM BESTEN IN (Polieren/Schleppen/Lehm tragen/Bauen in %), Lohn, KAUFEN/SCHLIESSEN. Es öffnet über den Markt oder mit **F** auf einen Shabti.
- **Shabti als Figur tragen** [V]:
  - **LMB** hebt einen Shabti auf.
  - **LMB auf einen Arbeitsplatz** setzt ihn an die Arbeit.
  - **Q** setzt ihn ab, **Mausrad** wählt den nächsten, **F** öffnet das Profil.
  - Die Gegenstandsleiste zeigt „Shabti · Iti (next) 1/3“. Ohne Job laufen Shabti mit „?“ herum: „Noch kein Job – bau einen Arbeitsposten …“ [V].
- **Arbeitsposten** (Bauplan, Transportieren, 120 Münzen, ab 400 Ziegeln, bis zu 4 Shabti, Reichweite 12 m). **E** wechselt die Aufgabe:
  - **Sammeln:** Lehm an der Tongrube holen, Formen füllen, fertige Ziegel in die nächste Kiste bringen.
  - **Bauen:** Ziegel aus Kisten holen und auf die Pyramide setzen. Die Shabti laufen dabei die Stufen hinauf, die Münzen gehen in die Teamkasse.
- **Weitere Arbeitsplätze:**
  - Am **Polierstein** poliert ein Shabti selbstständig, holt Nachschub aus der nächsten Kiste und legt fertige Ziegel zurück.
  - An **Hantelbank/Laufband** trainiert ein Shabti Stärke bzw. Tempo.
  - Ausdauer und Fähigkeit wachsen mit der Arbeit [V].
- **Lohn** pro Minute aus der Teamkasse: **1 / 3 / 6 Münzen** (Ton / Faience / Lapis). Das ist bewusst niedrig gehalten, auf Nicks Wunsch. Der erste Lohn fällt eine Minute nach dem Kauf an. Ist die Kasse leer, **streiken** alle Shabti, bis wieder gezahlt werden kann [B].
- **Eigenschaften** (Namen teils aus dem Original [V], Wirkungen [A]):
  - Feine Hände: Polieren +30 %
  - Arbeitslied-Vorsänger: +10 % für die anderen am selben Platz
  - Thoths Hand: Fähigkeit wächst doppelt
  - Lastenträger: +2 Ziegel
  - Flinke Füße: +20 % Tempo
  - Brotbauch: +30 % Lohn
  - Träge: −15 %
- **Shabti-Zauber** (Team-Verbesserung im Ziegelbasar, 3 Stufen ab 600 [V]): Shabti laufen und tragen 25 / 50 / 75 % mehr.
- **Übersicht (Tab):** neue Shabti-Zeile mit Anzahl, Lohn pro Minute, Streik und Verteilung auf die Jobs.
- Spielstände von 0.3 bekommen beim Laden automatisch den Shabti-Markt (Spielstandversion 3).

## Aus 0.3

- **Polierstein** (Veredeln, ab 300 Ziegeln, 80 Münzen [B]): Lehmziegel auflegen (LMB), mit **E halten + Maus bewegen** polieren, polierten Ziegel nehmen. Polierte Ziegel zahlen ×2 und sind heller. Der Server begrenzt das Poliertempo.
- **Königlicher Karren** (Transportieren, 90 Ziegel [V]): E schiebt/lässt los, LMB lädt Ziegel ein, beim Schieben landen eingesammelte Ziegel im Karren, und Ziegel werden **direkt aus dem Karren gesetzt** [V]. Karrenposition läuft serverseitig und wird mit 10 Hz an alle verteilt.
- **Übersicht (Tab halten)** – *Nachbau-Ergänzung, im Original nicht gesehen*: Teamkasse, Spieler mit gesetzten Ziegeln/Stärke/Tempo/Last, Produktion (Formen, Trocknung, Trichter, Kisten, Karren), gebaute Anlagen, Segen, Team- und eigene Upgrades.
- Getragene Ziegel zeigen ihr Material (polierte Ziegel heller); Gegenstandsleiste zeigt „Schieben · Königlicher Karren 42/90“.

## Aus 0.2

Grundlage dieser Version: Auswertung der 6 Videos im Ordner `Videos/` → [docs/REFERENZ_VIDEOS.md](docs/REFERENZ_VIDEOS.md).

## Neu in 0.2 (getestet)

- **Maßstab wie im Original:** Ziegel 2,5 m, Schichthöhe 2,5 m (Pyramide 65 m hoch, 127,5 m breit); Klettern an Ziegelstufen.
- **Ziegelwert je Schicht wie im Original:** 1 (Schicht 1–5) … 7 (Schicht 21), Schlussstein 100.
- **HUD nach Original:** „x / 23,426 Ziegel · %“, Zeile „Schicht n von 26 · … · Ziegel im Wert von … · Bodenebene / m up“, Münztafel, „IM SCHATTEN“/„IN DER SONNE“, Aktivitäts-Feed, SEGEN-Liste, Tutorial „AB INS FITNESSSTUDIO“, Gegenstandsleiste, Werkzeugleiste mit Gewicht, Tooltip am Fadenkreuz.
- **Formenregal ×4** (65 Münzen, +5 je weiteres) statt Einzelformen; Lehm füllt die Formen der Reihe nach.
- **Pusten** (RMB mit leeren Händen) beschleunigt Trocknung ×3; **Papyrus-Handfächer** fächelt alle Formen vor dir.
- **Ziegelbasar** mit Team-Verbesserungen (Bronzehanteln, Sonnentrocknungs-Wissen, Weite Reichweite) und persönlichen Upgrades (Papyrus-Handfächer, Amphore, Lange Arme, Zusätzliche Hände) – alle mit echter Wirkung.
- **Fitnessstudio:** Hantelbank (Stärke) und Laufband (Tempo) mit Kombo-Minispiel und XP-Stufen (Lv 1 = 122 XP wie im Original).
- **Hitze:** Sonne heizt auf (Schatten per Sonnenstand-Strahl: Pyramide, Gebäude, Sonnensegel); Wasserkrug, Schilfliege („Ausgeruht −20 %“), Umkippen bei 100 %.
- **Bauplan-Menü im Original-Layout:** Suchfeld, Kategorien (Kürzlich, Ton und Formen, Transportieren, Monumente, Ausruhen & Trainieren), Kartenraster mit Nummern, Freischalt-Balken, Beschreibung, Tastenhilfe; Hammer auch auf **B**; Abreißen mit **Q halten**.
- **Monumente:** Obelisk des Ra (151 Ziegel → Trocknung +25 %), Statue des Anubis (228 Ziegel → Laufen & Klettern +12 %), je einer pro Team.
- Spielstände von 0.1 werden automatisch migriert.
- Netzwerk: Positionsdaten laufen über den Server nur an bereits beigetretene Spieler (keine Fehlermeldungen beim Beitritt); getestet mit **8 Spielern**.

## Unverändert vorhanden

Ziegel tragen/werfen/fallen lassen/aufheben, Kiste, Standventilator, Tontrichter, Host/Join per Code, UPnP, Chat, Reconnect, Autosave mit Backup, Einstellungen, Pausemenü mit Einladungen.

## Offene Aufgaben (nach Original-Reihenfolge)

1. ~~**Transport-Rest**~~ – abgehakt 06.12.2026: in allen bisher gesichteten Abschnitten (zuletzt vG 1:22–2:19, Stichprobe vS 0:31–0:51) nur Ziegel auf Bändern, keine Formen → Formen bleiben vom Band, Rest [A]. (geprüft 03.12.2026): ~~Straßenband~~ gibt es im Original nicht: Der Bänder-Reiter hat nur die 5 Karten, die wir schon haben [V vI 1:00:11]. **Formen auf Bändern zurückgestellt:** Belegt ist nur der Kartentext des Schilfbands („bricks, clay and molds ride along it“) [V]. In den gesichteten Fabrikszenen stehen Formen immer fest am Boden, Bänder tragen nur Ziegel [V vG 1:54:39, 2:04:01, vI 1:29:37]. Wer Formen aufs Band legt und was unterwegs mit ihnen passiert, ist nicht belegt – erst bauen, wenn eine Szene gefunden ist (06.12.2026: auch in v2 0:56–1:01, v3 0:29:50–0:30:30, vS 1:01:30–1:02:30 nur Ziegel auf Bändern; 0.9.55: zusätzlich v2 komplett, vS 0:00–0:31 und 0:51–1:24, vG 1:22–2:19, v5 2:56–3:21 ohne Form auf einem Band; noch nicht durchgesehen: vS 0:31–0:51, vG 0:00–1:22, v5 0:00–2:56, v3, vI). **Händlerkarten:** seit 0.9.18 alle Karten aus der zweiten Videoauswertung, zuletzt die Proviant-Kiste. ~~Freunde aus der Kiste in der Hand bedienen, [R] selbst trinken~~ (seit 0.9.21; Taste fürs Bedienen [A] Linksklick). ~~Wirkdauer der Brause~~: seit 0.9.50 3:15 [B vI 0:47:57]. ~~Händlerpreise steigen mit dem Fortschritt~~: seit 0.9.38 wächst der Münzpreis mit den gesetzten Ziegeln (Formel [A] aus drei Punkten derselben Karte, `Cfg.TRADER_M0`/`TRADER_M_PER_BRICK`), dazu ±20 % je Besuch. Honig seit 0.9.66, Zwiebeln und Rettich seit 0.9.122 (Preis und Wirkung [A]).
2. ~~Shabti-Feinheiten~~ – abgehakt 06.12.2026 (Rest nicht belegt, bleibt [A]): Eigenschaften nach Video seit 0.9.19. Offen: Wurfmaschinen-Tempo, Gewicht in den Armen und Scheu vor Wurfmaschinen (Mechanik fehlt bei uns), ~~Afraid of Heights~~ seit 0.9.49 als „Schwindelkopf“ (Wirkung [A Webquelle], im Video nur der Name); Short Legs ist seit 0.9.46 als „Trippelschritt“ drin; Hates Getting Wet ist seit 0.9.29 als „Wasserscheu“ drin), Häufigkeit von Nickerchen und Stolpern [A]. Ob Shabti aus dem Tablett der Teeküche trinken („serve the crew“), ist nicht belegt – bei uns trinken nur Spieler.
3. ~~Veredeln-Feinheiten~~ – abgehakt 06.12.2026 (höhere Stufen auch in vG 1:22–2:19 nicht gefunden, bleiben [A]; Nebenfund Polierrad „Mannschaft 1/2 +77 %“ [V vG 1:26:00]): Upgrades für Druckerpresse und Glasurofen seit 0.9.8. Offen: die höheren Stufen (im Video nur der erste Schritt je Wert) und was die Ofen-Mannschaft im Original genau bewirkt.
4. ~~**Gold-Feinheiten**~~ – erledigt (06.12.2026 abgehakt, nichts mehr offen): Upgrades für Siebschale und Wiegesieb sowie der goldene Ziegel in der Form gibt es seit 0.9.8. ~~Goldsplitter auf Bändern~~: seit 0.9.47 [V], Aussehen auf dem Band [A]. ~~Wie oft goldene Ziegel kommen~~: seit 0.9.63 1 von 200 („0,5 %“ [B vR 2:27], nur gesagt, nicht im Bild).
5. ~~**Aus Video vR (Bildprüfung 06.12.2026)**~~ – abgehakt 06.12.2026 (Preisformel und Pharaos Eile nicht ableitbar, bleiben [A]): ~~Prestige-Boni Taubenpost/Belagerung/Shabti~~ seit 0.9.64. ~~Händlerkarten Shabti-Tausch, Honig, Gunst des Händlers~~ seit 0.9.66/0.9.67 (Goldwandlung, Honig, Feilscherglück; Sirup gab es schon seit 0.9.17). Offen: Händlerpreise im Vergleich (Formel [A]; aus einem einzigen vR-Besuch nicht ableitbar), Pharaos Eile ×1,5 mit Crew-Stunden (Bildprüfung 06.12.: Rechnung der „angepassten Stunden“ im Bild nicht ablesbar, seit 0.9.120 ×1,5 (`Prestige.TIME_MULTS[0]`, Tafelname „Flotte Dynastie“)), ~~„Ein wieder gefülltes Loch bringt keine Münzen“~~ (seit 0.9.86 umgesetzt), Große Pyramide: Modus existiert und ist seit 0.9.69 geprüft; Freischaltung seit 0.9.70; 16 Spieler bewusst nicht (bleibt 8, Nick).
5. ~~Spielende~~ – abgehakt 06.12.2026 (Rest [A]): vollständig seit 0.9.20 (Zierband, Original „Frieze Master“: „30 frieze bricks in a row on layer 6“ [V v2 1:14:04]). ~~Globus/Weltrangliste~~ ist **gestrichen** (Nick, 03.12.2026: geht ohne Server nicht, 0-€-Budget). Offen [A]: Mindestlänge (bei uns 20), ob nur Schicht 6 zählt, ob die Reihe um Ecken laufen darf. ~~Schnitzen nach Original~~: seit 0.9.43 Faktor je Qualität auf jede Ziegelart, seit 0.9.44 Minispiel. Seit 0.9.45 Ein- und Ausgangsfach je 6 [V]. Seit 0.9.46 schnitzen Shabti mit 62 % [V vG 1:23:40, ein Messpunkt]. Schnitzdauer der Shabti seit 0.9.49 50 s [A Webquelle] (06.12.2026 gesucht in v2, v3, v5 ab 1:48, vI 0:44 und vG 1:22–1:24: keine Szene, in der man sie stoppen kann). Offen [A]: Vorlagen-Reihenfolge.
6. ~~Grafik~~ – abgehakt 08.12.2026 (Rest bleibt [A]/Nachtrag nach 1.0): Shabti-Figuren näher am Original (Gesicht, Augen, Hände, Kopfbedeckung je Material seit 0.9.81; Tragen auf beiden Händen und Goldfunken seit 0.9.82, Hacke seit 0.9.83, Größe seit 0.9.84, Arme bei der Arbeit seit 0.9.97, Streik-Faust seit 0.9.98), mehr Animationen; ~~Musik~~ (seit 0.9.72 eigene berechnete Musik). Seit 0.9.28 haben die Shabti eine Arbeitsbewegung (eigenes Aussehen, ohne Videovorlage); seit 0.9.73 Watschelgang, Blinzeln, Umschauen, Kopfschütteln beim Streik; seit 0.9.74 rundes Kopftuch. Videoauswertung 0.9.29: Am Polierstein sitzt der Shabti im Original auf Ziegelstufen und schrubbt [B vI 0:28:06], am Schlammrad steht er aufrecht [B]. Sitzen am Polierstein seit 0.9.40 (auf dem Brett statt im Hocker, eigenes Aussehen); seit 0.9.42 feste Plätze am Schleifrad (stehend an den Speichen) und an der Waschpfanne (auf Ziegelpodest). Übrige Maschinen: kein Video-Bild mit Shabti gefunden (BERICHT_0942/0942b).
7. ~~Reiter „Pyramide“~~: vollständig seit 0.9.5 (Schrägaufzug mit [A]-Werten). Die große Videoauswertung (0.9.29) hat alle bisher offenen Abschnitte durchgesehen: Der Schrägaufzug kommt nicht vor, die Werte bleiben [A]. Der rote Blockade-Hinweis ist seit 0.9.6 drin.
8. ~~Rest von „Spaß und Chaos“~~: seit 0.9.7 vollständig (Sänfte mit [A]-Ablauf, Horn ab 500). Videoauswertung 0.9.29: Die Sänfte wird in keinem Abschnitt benutzt, Ablauf bleibt [A].
18. ~~**Aus der Videoauswertung 0.9.29, noch zu entscheiden (Nick)**~~ – erledigt (06.12.2026 abgehakt, alles entschieden):
    - ~~Wagen/Karren~~: schon seit 0.9.32 als Ziegelwagen nach Original (60 × 1,3, 30 Ziegel, Upgrades).
    - ~~Polierstein nach Original umbauen~~: erledigt in 0.9.39.
    - ~~Eigenschaften rund um Wurfmaschinen („Eye of Horus“, „Gun-Shy“)~~: seit 0.9.71 als Falkenauge und Schreckhaft (Nick: Shabti sollen Wurfmaschinen bedienen – tun sie seit 0.9.51 an der Ziegelblide).
9. ~~**Teeküche – Rest**~~ – abgehakt 06.12.2026 (Rezepte nicht belegt, bleiben [A]) (seit 0.9.7 gebaut): Gerste, Ziegenmilch und Sirup gibt es seit 0.9.17 beim Händler [V]. Welche Rezepte Gerste und Ziegenmilch ergeben, ist nicht belegt. Honig seit 0.9.66, Zwiebeln und Rettich seit 0.9.122 (Preis und Wirkung [A]). Im Original zeigt sich die Wirkung der Rätselbrühe je Glas, bei uns wird sie einmal beim Brauen gewürfelt. Welche Zutaten im Original welches Getränk ergeben, ist nicht belegt (bei uns [A]). ~~Freunde direkt aus der Hand bedienen~~: seit 0.9.21 wie bei der Kiste [A, belegt nur für die Kiste].

10. ~~Eigene Namen~~ – abgehakt (Gegenprüfung läuft bei jeder Videoauswertung mit): umgesetzt in 0.9.10 (Liste und Abweichungen in `docs/NAMENSLISTE.md`). Offen bleibt nur, Texte, die nicht in `docs/REFERENZ_VIDEOS.md` zitiert sind, bei künftigen Videoauswertungen weiter gegenzuprüfen.
11. ~~EXE-Dateieigenschaften~~: erledigt in 0.9.11 (`application/modify_resources=true`, die EXE zeigt 0.9.11.0).

12. ~~**Folgepreise – Rest**~~ – abgehakt 06.12.2026 (vG 1:47:00 [V]: Standventilator Besitz 2 = 48, Formenregal Besitz 6 = 95, Tontrichter Besitz 1 = 188, Lehmhaufen Besitz 1 = 120 – passen zu den Spielwerten; Rest bleibt fester Aufschlag [A]) (erledigt in 0.9.14 und 0.9.17 für 17 Baupläne): Offen [A]: Grundpreis des Lehmtrichters (nur 188 beim zweiten gesehen), Ziegelschubkarre (Original „Wagen“ 60 × 1,3, in v3 und v5 – unser Karren fasst 90 Ziegel wie in v2 und kostet 250; erst angleichen, wenn klar ist, welcher Karren gemeint ist), ~~Ziegelspeicher~~ (0.9.55: v2 1:06:48 „Owned 1 – BUILD 420“ = 300 × 1,4, Widerspruch aufgelöst), alle übrigen Baupläne ohne Fund (fester Aufschlag). Neu belegt in 0.9.55: Arbeitsposten 3. Stück 360, Ziegelkiste bei Besitz 4 = 59, Greifarm 1.800, Polierrad bei Besitz 1 = 1.215, Glasurofen 3. Stück 3.920 [B]. Durchsucht: v2 komplett, vS 0:00–0:31 und 0:51–1:24, vG 1:22–2:19, v5 2:56–3:21; nicht durchsucht: vS 0:31–0:51, vG 0:00–1:22, v5 0:00–2:56, v3 und vI (Rest).

13. ~~Lehmbagger~~ – abgehakt 06.12.2026 (Fenster in keinem gesichteten Abschnitt, Rest [A]): erledigt in 0.9.12 – ist der Tonschöpfer des Originals, nach Video umgebaut. Offen [A]: Ton pro Wurf, Dauer des Antreibens per E, Wurftakt Stufe 1, höhere Upgrade-Stufen, Wirkung eines zweiten Shabti, Größe in Feldern. 0.9.55: in v5 2:56–3:21 und vG 1:22–2:19 kam kein Tonschöpfer-Fenster vor; nur Wiegesieb-Nebenbefund „Gespeist von Tonschöpfer“, ein Shabti +91 % [V v5 3:10:07].
14. ~~Spielerdoku veraltet~~: erledigt in 0.9.10, die Doku wird jetzt aus den Spieldaten erzeugt (`tools\docs.ps1`).
15. ~~Beitreten per Spielcode~~ – **verworfen** (Nick, 03.12.2026: „wenns nicht kostenlos geht dann lass es lieber so“). Ein Code, der das VPN ersetzt, braucht einen Vermittlungsdienst. Der kostenlose Weg wäre Steam-Lobbys, die setzen aber einen kostenpflichtigen Steam-Eintrag voraus. Ein Code ohne Dienst würde nur IP und Port verpacken und das VPN-Problem nicht lösen. Es bleibt bei IP-Adresse, UPnP und notfalls VPN (Tailscale, ZeroTier, Radmin). Wieder aufgreifen, falls das Spiel auf Steam kommt.

16. ~~**Schlammschöpfrad weicht vom Original ab**~~ – erledigt in 0.9.22, Rest abgehakt 06.12.2026 (Stufen 3–5 nicht gefunden, bleiben [A]). Offen [A]: Wirkung eines einzelnen Läufers, Stufen 4–5 der Schöpfleistung, Stufe 3 der übrigen Werte, ob eine langsame Welle bremst. Alter Text (gefunden in 0.9.12): Im Original läuft es ohne Welle in der Tongrube, schöpft 250 g/s bzw. „15 kg Lehm pro Minute“, man läuft selbst darin oder setzt zwei Shabti ein „für 4x so viel“ [V vG 1:47:22, v5 2:38:11]; Upgrades Lehmleistung, Trog, Gussweite, Wurfintervall [V v5 2:38:11]. Bei uns braucht es eine Welle (600 g je Umdrehung [A]) und hat keine Upgrades.

17. ~~**Bilder im Baumenü**~~ – erledigt in 0.9.16 (alle 62 sichtbaren Baupläne haben ein eigenes Bild).

## Bekannte Probleme / Einschränkungen

- Ziegelkiste (0.9.94): Messpunkt der Fangweite (Kistenmitte bis Gestellrand) ist [A]; Kisten, die in alten Spielständen mehr als 2,2 m vom Gestellrand stehen, fangen erst nach dem Upgrade „Fangweite“. Preise ab Stufe 3 [A]; Höchstwert 4 m seit 0.9.99 [V].
- Folgepreise Topfblasebalg/Musterpresse/Lehmbagger (0.9.99) stammen aus einem Spieler-Leitfaden (Steam, von Steam beanstandet), nicht aus Video – ersetzen, sobald ein Bau-Fenster mit Besitzzahl gefunden wird.

- Brennofen (0.9.87): Reichweite jetzt 3,4 m statt effektiv 3,6 m – Gestelle zwischen 3,4 und 3,6 m in alten Spielständen trocknen nicht mehr schneller. Upgrades seit 0.9.93 (Stufe 2 belegt, höhere Stufen [A]). Tooltip seit 0.9.90 per Screenshot geprüft.

- Schleifrad, Polierstein-Hocker und Sänfte wurden in 0.9.84 für die kleineren Shabti umgebaut; Spieler schieben das Schleifrad jetzt auf Hüfthöhe (nur per Screenshot geprüft, nicht von Hand gespielt).
- Steinrampe: Der geschobene Karren steht seit 0.9.92 auf der Rampenfläche (Strahl nach unten, ±1 m um den Schieber; Screenshot `--rampcart 1`). Er kippt nicht mit der Schräge. Laufen mit Karren die Rampe hinauf ist nur über die Kollision belegt (Figur steht auf der Schräge), nicht von Hand mit Tastatur getestet.
- Sounds: Nick fand die Sounds von 0.9.3 „bisschen zu hart, vor allem beim Laufen“. Seit 0.9.9 sind sie weicher, aber nur über Messwerte geprüft, nicht angehört (kein Lautsprecher-Zugriff). Nicks Rückmeldung steht aus. Seit 0.9.77 schaltet die Taste M den Ton aus und an.
- Ziegel am Stufenrand (0.9.11): nur in Logik-Tests geprüft, noch nicht von Hand im Spiel. Strg+K ebenso nur über Logik-Test (Tastenereignis), nicht auf echter Tastatur.
- Konsole: `zurueck` geht höchstens eine Minute zurück (Autosave alle 60 s), `zurueck sicherung` etwa zwei. Laufende Sachen wie Stationen, Polier- und Siebtakte und die Polonaise werden beim Laden beendet. Von Hand nicht gespielt; geprüft über Logik- und Netzwerktest.
- Prunksänfte: fährt seit 0.9.78 die Pyramide hinauf (nur im Screenshot-Ablauf geprüft, nicht von Hand). (Die Figur, die unter der Sitzfläche durchhing, ist seit 0.9.26 behoben.)
- Aussehen (Modelle, Farben, Kartenlayout) ist noch nicht auf Nähe zum Original geprüft (Bericht 0.9.2).
- Die Windows-EXE ist seit 0.9.27 unter Windows im Netzwerktest geprüft (`tools\exetest.ps1`, headless, beide Instanzen auf einem PC). Mit Fenster von Hand gespielt hat sie bisher nur Nick.
- Reichweitenprüfung (`World._near`) nutzt die Position, die der Gast selbst meldet (`req_pose`). Seit 0.9.96 gibt es eine Sprunggrenze (`World._check_jump`, Ausnahmen in `_pose_grace`). Restgrenze: Ein gezielt umgebauter Gast, der sich in kleinen Schritten bewegt oder nach dem Sprung 0,3 s wartet, kann weiter von überall aus handeln. Unter Freunden ausreichend.
- Einmaliger Netzwerktest-Fehler vor dem Abschluss von 0.9.96: „Baugerüst gebaut für 40 (Client)“ schlug einmal fehl (ohne Sperr-Protokoll im Host-Log, Ursache unklar, danach zweimal grün). Beobachten, falls es wieder auftritt.
- Online über zwei reale Netzwerke noch nicht erprobt (Router, UPnP, Firewall). Alle automatischen Tests laufen über 127.0.0.1.
- Werte mit [A] in `scripts/core/Cfg.gd` sind geschätzt (u. a. Trocknungszeit, spätere Stufenpreise, Hitze-Raten).
- Hitze und die Trink-Pause werden lokal je Spieler berechnet (nicht serverseitig) und nicht gespeichert: Nach dem Laden startet man mit 0 % Hitze.
- Baukosten von Sphinx (2.500) und Koloss (4.000) sind geschätzt [A]; Tempel 1.500 ist belegt.
- Third-Person-Kamera (auch von vorne und an Stationen), Sitzen in der Schattenhütte und das Umbelegen per Maus/Tastatur sind nur in Screenshots und Logik-Tests geprüft, nicht von Hand.
- Bauplan-Menü zeigt nur Kategorien mit funktionierenden Bauplänen (keine leeren Reiter).
- Shabti weichen seit 0.9.80 Gebäuden aus (Raster 2,5 m, Ecken können leicht geschnitten werden; Umweg höchstens 8 Felder seitlich, sonst geradeaus; Bänder und Gerüste gelten als begehbar).
- Shabti-Preise, Lohn und Eigenschaftswirkungen sind teils geschätzt [A].
- Bandtempo (0,6 Felder/s), Ziegelabstand und die Freischaltgrenzen der Bänder sind geschätzt [A]. Auf Bändern fahren Ziegel und Tonklumpen, keine Formen (im Original nur per Kartentext belegt, s. Aufgabe 1).
- Antrieb: Werte für Blasebalg, Zahnradhand, Tretrad-Formel und Freischaltgrenzen sind geschätzt [A]. Mehrere Quellen mit verschiedener Drehzahl in einem Netz: es gilt die schnellste.
- Gold: Ausbeute pro kg Ton, Ton pro Schwenk, Nugget- und Goldfieber-Wahrscheinlichkeit, Hitzegewinn pro Pusten und die höheren Tiegel-Stufen sind geschätzt [A].
- Veredeln: Schreiberbank-Tempo, die höheren Stufen von Polierrad, Glasurofen und Druckerpresse und der Wellenbonus sind geschätzt [A].
- Bänder und Wellen lassen sich nicht tragen (im Original nicht gesehen), nur abreißen.
- Gebäude tragen und Schrägaufzug: headless über Netzwerktest geprüft, nicht von Hand mit Tastatur/Maus gespielt. Ob man beim Tragen klettern kann, ist im Original nicht belegt; bei uns geht es.
- Schrägaufzug: Die Schienen zeigen den Stand beim Bauen bzw. der letzten Fahrt. Man fährt nur über eine durchgehende Reihe fertiger Stufen direkt vor dem Aufzug. Ein Karren, den man schiebt, fährt nicht gezielt mit.
- Baugerüste: Größe nur grob aus den Bildern [B]. Das Geländer ist reine Optik (keine Kollision); seit 0.9.92 spart es Gebäude auf dem Deck aus (Abschnitte zwischen Pfosten). Man kann vom Deck fallen. Pfosten richten sich nach dem Zustand beim Bauen und können durch Dinge auf der tieferen Stufe ragen. Shabti nutzen Decks nicht gezielt.

## Letzte Tests

Siehe [TESTING.md](TESTING.md). Alles bestanden (Stand 0.9.100):
- 1059/1059 Logik-Tests
- 229/229 Netzwerk-Checks (Client), Prüfsummen identisch; 8 Spieler beitreten grün; EXE zuletzt bei 0.9.90 gebaut und getestet (228/228)
- 8-Spieler-Test (Stand 0.9.26)
