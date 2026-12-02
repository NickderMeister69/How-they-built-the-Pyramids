# Bericht zur Version 0.9.8 – Upgrades für Glasurofen, Druckerpresse, Siebschale und Wiegesieb, goldener Ziegel in der Form

Verfasst von Claude Code (VS Code, 02.–03.12.2026) für die zweite Prüfung.
Nichts ist committet. Grundlage ist `git diff` gegen `47adb3e` (nach v0.9.7).
Die Arbeit lief über ein /clear hinweg: gebaut und mit Logik-Tests geprüft vor dem /clear, Netzwerktest, Screenshots, Doku und EXE danach.

## 1. Auftrag (von Nick)
„Mach alles der Reihe nach, was noch fehlt“ (02.12.), nach dem /clear „gut weiter“. Grundlage sind die offenen Punkte 3 und 4 in `DEVELOPMENT_STATUS.md` (Druckerpresse-Upgrades, Gold-Feinheiten).

## 2. Videoauswertung
Neuer Abschnitt „Veredeln- und Gold-Upgrades“ in `docs/REFERENZ_VIDEOS.md`. Belegt [V] ist jeweils der **erste** Schritt jedes Werts mit Preis:
- Glasurofen [V v5 1:55:30], Druckerpresse [V v2 0:58:27], Siebschale [V vI 1:13:13], Wiegesieb [V v5 2:17:14].
- Goldener Ziegel in einer Form [V v5 2:01:35], Leuchten [B v5 2:01:31].
- Höhere Stufen und Preise darüber sind [A] und in `Cfg.gd` so markiert.

## 3. Was gemacht wurde

### 3.1 Upgrade-Menü (F) für vier Maschinen
Dasselbe Menü wie beim Polierrad (`PolierradMenu.gd`), die Daten stehen in `MachineSim.UPGRADES`, alle Werte und Preise in `Cfg.gd`.

| Maschine | Spalten | Belegter erster Schritt |
|---|---|---|
| Glasurofen (LEVEL x/8) | Brenndauer, Ladung, Mannschaft | 3 s → 2 s für 2.000; 20 → 30 für 1.500; 2 → 3 Plätze für 4.000 |
| Druckerpresse (LEVEL x/5) | Takt, Prägeplatte | ×1 → ×1,5 für 2.500 (→ ×2,2 für 8.000); 85 % → 90 % für 2.000 |
| Siebschale (LEVEL x/12) | Waschtempo, Goldgehalt, Tonbehälter, Schale, Mannschaft | ×1 → ×1,3 für 400; 4,0 → 4,6 für 600; 6 → 12 kg für 200; 60 → 120 für 150; 1 → 2 für 1.500 |
| Wiegesieb (LEVEL x/12) | Schaukeltempo, Goldgehalt, Tonbehälter, Schale, Mannschaft | ×1 → ×1,5 für 2.000 (→ ×2 für 6.000); Gold Stufe 2 = 3,4; 12 → 24 kg; 120 → 250; 2 → 3 → 4 |

Geänderte Grundwerte, weil das Video sie zeigt:
- Glasurofen: 20 Ziegel rein, 60 raus (`out_capacity` = Ladung × 3), alle 3 s einer. Vorher 8 Ziegel und 6 s [A].
- Druckerpresse: 12 Fächer statt 20.
- Siebschale: Goldgehalt 4,0 Splitter/kg statt 3,0 [A].

Weitere Änderungen:
- `MachineSim.slots(o)`: Plätze kommen aus dem Mannschafts-Upgrade, wenn es eines gibt, sonst aus `ShabtiSim.job_slots`.
- Shabti arbeiten jetzt auch am Glasurofen (beschleunigt um den Crew-Bonus [A], der Ofen brennt auch ohne Mannschaft) und am Wiegesieb (schaukeln ohne Welle [A, Video: „seine Shabti schaukeln die Wiege“]). Ein zweiter Shabti an der Siebschale wäscht mit 60 % [V-Regel „×1, +0,6, …“].
- Eigenschaften wirken nur noch an der passenden Maschine: „Feine Hände“ und „Meisterpolierer“ am Polierrad, „Goldwäscher“ an den Sieben.
- Die F-Zeile im Tooltip zeigt, wie viele Upgrades das Team gerade bezahlen kann (`MachineSim.affordable`).
- Meldung beim Kauf: „Siebschale · Schale jetzt 120 Goldsplitter (Name, −150)“.

### 3.2 Prägequalität und Hieroglyphen-Galerie
- Jeder gepresste Ziegel bekommt eine Qualität gleichmäßig zwischen Prägeplatte und 100 % (`MachineSim.press_quality`) [V „85 bis 100 %“, Verteilung A].
- Von Hand an der Schreiberbank geschnitzt zählt 90 % [A] (`Cfg.CARVE_HAND_QUALITY`).
- `WorldState.carve_q`/`carve_n` summieren mit, `carve_avg()` liefert den Schnitt. Die Galerie auf der Prestige-Tafel rechnet 3 × Durchschnittsqualität je Schnitzerei [V „average quality 93“] statt pauschal 270.

### 3.3 Goldener Ziegel in der Form
- Beim Trocknen wird mit `Cfg.GOLDEN_MOLD_CHANCE` (1 von 400 [A]) eine Form golden (`m.gold = true`). Der Server meldet es („Glückstreffer! …“, eigener Text) mit Münzklang.
- `WorldState.take_mold(m)` ist jetzt die eine Stelle, die eine fertige Form leert. Sie gibt `MAT_GOLD` oder `MAT_PLAIN` zurück. Benutzt von: Spieler (Einsammeln), Shabti, Zahnradhand (`PowerSim`), Kisten neben dem Regal.
- Modell: goldene Form in Goldfarbe mit Leuchten, Tooltip nennt den goldenen Ziegel.

### 3.4 Texte
Eigene Texte statt wörtlicher Übernahmen: Fußzeile, Crew-Zeile, Mannschaftstext (`CREW_TEXT`), Polierzeit im Upgrade-Menü und „Ohne Welle – …“ im Polierrad-Tooltip. Nach dem /clear noch korrigiert: „1 Platz“ statt „1 Plätze“ (`MachineSim.value_text`).

### 3.5 Tests, Version, Doku
- `tests/run_tests.gd`: `_upgrade098_tests`, 23 neue Prüfungen (Liste in `TESTING.md`).
- `tests/AutoTest.gd`: `_upgrade098_run` mit den Host-Hooks `TEST_GOLDEN` (legt einen goldenen Ziegel in die erste Form) und `TEST_STACK_CLEAR`.
- `tests/Screenshot.gd`: neuer Schalter `--goldmold 1`. Das Upgrade-Menü geht mit `--spawn siebschale --menu polierrad --target siebschale`.
- `GAME_VERSION` 0.9.8, `NET_PROTOCOL` 24, `export_presets.cfg` 0.9.8.0. `SAVE_VERSION` unverändert: `from_dict` setzt fehlende Upgrade-Stufen auf LEVEL 1 und liest `carve_q`/`carve_n` mit Standardwert.
- Doku: `DEVELOPMENT_STATUS.md`, `TESTING.md`, `docs/FEATURE_MATRIX.md`, Hilfe in `SettingsMenu.gd`, `docs/REFERENZ_VIDEOS.md`, `docs/UEBERGABE.md`. Neu in `CLAUDE.md`: Abschnitt „Modellwahl“.

## 4. Testergebnisse
| Test | Ergebnis |
|---|---|
| Ladeprüfung | 0 Fehler, kein SCRIPT ERROR |
| Logik-Tests | 420/420 PASS (vorher 397; +23), auch nach der Textkorrektur „1 Platz“ |
| Netzwerktest | 152/152 Client (vorher 149; +3), HOST_HASH = CLIENT_HASH = 713021226, `fails=0` |
| Screenshots | `docs/screenshots/v098_upgrade_sieb.png`, `docs/screenshots/v098_goldform.png` |
| EXE | gebaut 03.12.2026 00:41 (112.464.448 Byte), nach der letzten Codeänderung, startet headless mit Exitcode 0 |

Hinweis: Der Netzwerktest lief um 00:39, die Textkorrektur „1 Platz“ kam um 00:40. Sie ändert nur einen Anzeigetext in `MachineSim.value_text`, der nicht übers Netz geht. Deshalb habe ich den Netzwerktest (4 Min.) nicht wiederholt.

## 4a. Probleme unterwegs
- Die „FAIL“-Treffer beim Zählen sind keine Fehler: `fails=0` in der Hash-Zeile und „Parse JSON failed“ vom absichtlich kaputten Spielstand im alten Test (Zeile 124).

## 5. Nicht gemacht / offen
- Von Hand nicht gespielt. Upgrade-Menü mit echter Maus und Shabti am Ofen und am Wiegesieb sind nur über Tests und Screenshots geprüft.
- Höhere Upgrade-Stufen und ihre Preise sind geschätzt [A]. Die Videos zeigen jeweils nur den ersten Schritt.
- Die Chance für den goldenen Ziegel (1 : 400) ist geschätzt [A].
- Lehmbagger fehlt weiter.
- Namensliste (`docs/NAMENSLISTE.md`) kommt in 0.9.9.

## 6. Prüfvorschläge für die zweite Sitzung
1. `MachineSim.press_quality` und die goldene Form würfeln mit `ws.rng`. Das passiert nur auf dem Server, der Client bekommt die Ergebnisse. Bitte prüfen, dass kein Client-Tick dieselbe Stelle ausführt (die gleichen Prüfsummen sprechen dafür).
2. `out_capacity` = Ladung × 3 gilt auch nach dem Ladungs-Upgrade (30 → 90). Belegt ist nur 20/60.
3. Shabti am Glasurofen: Crew-Bonus teilt die Brenndauer (`zeit / (1 + Bonus)`). Ist das plausibel, oder sollten Shabti den Ofen nur befüllen?
4. `from_dict` übernimmt nur Upgrade-Schlüssel, die es noch gibt. Alte Schlüssel fallen still weg.
