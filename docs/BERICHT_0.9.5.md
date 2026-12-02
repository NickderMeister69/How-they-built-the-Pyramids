# Bericht zur Version 0.9.5 – Gebäude versetzen, Schrägaufzug, Ziegel in Originalgröße

Verfasst von Claude Code (Sitzung in VS Code, 02.12.2026) zur Kontrolle durch eine zweite Prüfung.
Nichts ist committet; Grundlage ist `git diff` gegen `a72e023` (v0.9.4).

## 1. Auftrag (von Nick)
1. „Ja, mach weiter“ → laut Übergabe zuerst Gebäude verschieben (E halten), dann der Schlittenaufzug mit [A]-Werten.
2. Mitten in der Arbeit: „Die Ziegel sollen nicht so groß sein, wenn ich sie hinwerfe, und auch nicht so groß in der Hand – halte dich an das Original.“
3. Frage: Gibt es schon mehr Stapeln mit Stärke, Setzweite und mehrere Ziegel pro Klick? → Ja, alles seit früheren Versionen drin (Stärke +2 je Stufe, „Lange Arme“, „Weite Reichweite“, „Zusätzliche Hände“, vergoldete Handschuhe). Nichts geändert.
4. Nach dem Screenshot: „Der Aufzug geht durch die Blöcke, ändere das.“ → Schienen liegen jetzt auf den Stufenkanten (siehe 3.2).
5. Nach der ersten Fassung von 0.9.5: Aufheben nicht auf E, sondern z. B. G; Shabti sehen im Markt komisch aus; am Shabti-Markt fehlt die Taste zum Kaufen → siehe 3.5.

## 2. Videoauswertung
- **Ziegelgröße:** selbst angesehen v3 1:50, 3:40, 3:45, 6:14, 11:44, 20:10 und einen Kontaktbogen v3 6:20–11:20 (`build/video_frames/ziegel/`).
  - Loser Ziegel passt in eine Form und ist etwa halb so breit wie ein Pyramidenfeld [B].
  - In der Hand ein Ziegel rechts unter der Bildmitte (54–73 % der Bildbreite) [B]. Bei 6/6 und 7/7 stehen die Ziegel als Säule bis zum oberen Bildrand [B]. Deshalb bleibt der Stapel; nur Größe und Lage ändern sich.
- **Aufheben/Verschieben:** Ein Hilfsagent hat 46 Bilder ausgewertet (`build/video_frames/treffer2/`). Ergebnis in `docs/REFERENZ_VIDEOS.md`, Abschnitt „Gebäude aufheben und verschieben“.
  - Auslöser E halten, mit jedem Werkzeug [V].
  - Haltezeit unter 1 s [B].
  - Modell klein in der Hand, Vorschau grün/rot [V].
  - LMB setzen, R drehen, Q halten einpacken (Erstattung wie Abreißen) [V].
  - Ein volles Lager behält seinen Inhalt [V/B].
  - Die Bilder habe ich nicht alle selbst geprüft, nur die Zusammenfassung übernommen.
- **Schlittenaufzug:** wieder nicht gefunden (Liste der durchgesehenen Abschnitte in REFERENZ_VIDEOS). Deshalb Bedienung, Tempo und Aussehen [A].

## 3. Was gemacht wurde

### 3.1 Gebäude versetzen
- `WorldState`:
  - `held` (Objekt-ID → {by, o}), `NOT_CARRYABLE`, `can_carry_type`, `held_of`, `pick_up`, `put_down`.
  - Ein getragenes Gebäude steht nicht in `objects`. Dadurch sehen Caches, Maschinen, Bänder und Shabti es nicht.
  - `to_dict` schreibt getragene Gebäude an ihren alten Platz und zusätzlich `held_by` (nur für beitretende Gäste; `from_dict` ignoriert es → nach dem Laden stehen sie am alten Platz).
- `ShabtiSim._tick_one`: Ein Shabti mit getragenem Posten wartet und behält seine Aufgabe (vorher hätte er sie verloren).
- `World`:
  - `req_carry` (nah ≤ 8 m [A], tragbar, Hände frei, Gerüst leer und ohne Spieler, niemand an der Station), `req_put` (Lage über die neue gemeinsame `place_spot`), `req_pack` (zurückstellen, dann `_sell`).
  - `ev_held`/`ev_put`. Verbindung weg → Gebäude zurück an den alten Platz.
  - Beim Beitritt nimmt der Gast getragene Gebäude aus seiner Welt.
- `World.req_build` nutzt jetzt ebenfalls `place_spot` (Raster, Rampe, Gerüst, Aufzug, Uferregeln). Die Logik ist unverändert, nur zusammengefasst.
- `req_sell` aufgeteilt in `sell_block` (Gründe), `sell_refund` und `_sell`. Neu: Basar/Shabti-Markt melden jetzt „Das bleibt stehen.“ statt still nichts zu tun.
- `PlayerInteraction`:
  - Die Tragen-Taste startet auf einem tragbaren Gebäude einen Halte-Timer (`Cfg.MOVE_HOLD` 0,5 s [B]). Seit 3.5 ist das T. In der ersten Fassung war es E, und die normale E-Aktion kam erst beim Loslassen.
  - (Erste Fassung: Polierstein und Schreiberbank mit Ziegel nahmen E halten fürs Polieren. Seit 3.5 unnötig, Aufheben liegt auf T.)
  - Beim Tragen: Vorschau-Box in voller Größe grün/rot mit Grund, LMB/R/Q. Werkzeug wird auf Hände gestellt.
- Anzeige:
  - `ViewModel.set_carry`: Miniatur des echten Modells (`WorldObjectView.miniature`, nach größter Kante auf 0,3 m skaliert, ohne Kollision).
  - `Avatar.set_held`: Miniatur vor der Brust für andere Spieler.
  - HUD-Leiste „Trägt · …“; Fortschrittsbalken fürs Halten.
  - Tooltip-Zeile „T gedrückt halten – Aufheben“ (erste Fassung: E, siehe 3.5).

### 3.2 Schrägaufzug
- Cfg: Plan `schlittenaufzug`, Anzeigename „Schrägaufzug“, 200 [V], frei ab 800 [V], Folgepreis ×1,08 [A], `LIFT_SPEED` 5 m/s [A], `LIFT_MIN_TIME` 2 s [A].
- `WorldState.lift_place`: nur auf dem Boden direkt vor Schicht 0, Blick zur Pyramide. `lift_top` liefert die oberste fertige Stufe in gerader Linie. `lift_time` berechnet die Fahrzeit.
- `World.req_lift`/`ev_lift`: Der Server sperrt den Käfig für Hin- und Rückfahrt. Der Fahrgast bewegt sich auf seinem Rechner (`Player.ride`, Eingaben aus, Pose wird gesendet).
- Modell: Holzkäfig auf Kufen; der Käfig fährt hinauf und leer zurück.
  - **Korrektur nach Nicks Hinweis:** Die Schienen liefen als gerade Linie vom Käfig zur Zielstufe und schnitten durch die Stufenkanten. Jetzt liegen sie auf den Kanten (Höhe = Abstand + halbe Stufe), unten auf einem Bock.
  - Käfig und Figur fahren auf derselben Höhe über den Kanten.

### 3.3 Ziegelgröße
- `Cfg.LOOSE_BRICK` 1,15 m [B] (vorher fest 2,45 m in `World.gd`). Mesh und Kollision der losen Ziegel nutzen die Konstante.
- `Cfg.HAND_BRICK` 0,26 (vorher 0,34) und `HAND_STACK_SHOW` 10. Lage in der Hand (0,25, −0,31, −0,75) statt (0,42, −0,42, −0,75).
- Stapel auf der Figur (`Avatar`): 0,36er Würfel statt 0,5 × 0,32 × 0,4, höchstens 6.
- Vorher/Nachher: `build/shots/v095_ziegel_vorher.png`, `docs/screenshots/v095_ziegel.png`. Handziegel nachher 55–71 % der Bildbreite (Original 54–73 %).

### 3.5 Nachbesserung nach Nicks Rückmeldung
- **Taste für Aufheben:** neue Aktion `carry`, Standard **T** („Tragen“), im Menü „Steuerung“ umstellbar. G ging nicht, weil G schon „Ziegel fallen lassen“ ist; mit Ziegeln in der Hand hätte man beim Zielen auf ein Gebäude die Ziegel fallen lassen.
  - E wirkt wieder sofort beim Drücken (die Verzögerung bis zum Loslassen ist raus).
  - Polierstein/Schreiberbank brauchen keine Sonderregel mehr.
  - Geht Aufheben nicht (Hände voll, Gerüst belegt), steht der Grund als Meldung da.
  - `Settings.LABEL_ACTION` kennt „T“, Tooltip und Hilfe zeigen die eigene Belegung.
- **Shabti-Figuren** (`ShabtiView.figure`), eigenes Aussehen:
  - Körper als sich verjüngender Zylinder in der Materialfarbe, Sockel, verschränkte Arme, Goldkragen.
  - Kopf mit Augen (weiß/schwarz).
  - Kopftuch aus Haube, Rückenteil und zwei Laschen mit Goldstreifen [V: blau-gold].
  - Vorher verdeckte ein blauer Kasten den Kopf fast ganz. Am Stand Größe 0,75 statt 0,55.
- **Shabti-Markt-Tooltip:** eigener Eintrag mit „E – Shabti anwerben“ (wie „E – Einkaufen“ am Ziegelbasar).
- Screenshot: `docs/screenshots/v095_markt.png`, vorher: `build/shots/v095_markt_vorher.png`.
- `docs/STEUERUNG.md` (OpenCode) kennt Taste T noch nicht → als OpenCode-Aufgabe vormerken.

### 3.4 Tests, Version, Doku
- `tests/run_tests.gd`: `_brick_size_tests` (3), `_lift_tests` (12), `_move_tests` (14, davon 2 zur Tastenbelegung: T als Standard, keine Standardtaste doppelt).
- `tests/AutoTest.gd`:
  - `_carry_lift_run` nach `_deck_run`: Ventilator bauen, aufheben, Basar abgelehnt, absetzen gedreht, Aufzug bauen (200, Richtung), Stufe 6 am Rand, Fahrt mit getragenem Ventilator, oben angekommen, auf der Pyramide absetzen abgelehnt, einpacken mit Erstattung, Aufzug abreißen.
  - Test-Befehle `TEST_SHIP_HOLD`/`TEST_SHIP_GO` halten das Mutterschiff an (siehe 4a).
- `tests/Screenshot.gd`: Hooks `--bricks N` und `--lift 1` (mit `--demo 7300`).
- `GAME_VERSION` 0.9.5, `NET_PROTOCOL` 21, `export_presets.cfg` 0.9.5.0. `SAVE_VERSION` unverändert.
- Doku: `DEVELOPMENT_STATUS.md`, `TESTING.md`, `docs/FEATURE_MATRIX.md`, `docs/REFERENZ_VIDEOS.md`, Hilfe in `SettingsMenu.gd`, `docs/UEBERGABE.md`.

## 4. Testergebnisse
| Test | Ergebnis |
|---|---|
| Ladeprüfung | 0 Fehler, kein SCRIPT ERROR |
| Logik-Tests | 345/345 PASS (vorher 316) |
| Netzwerktest | 135/135 Client (vorher 124), HOST_HASH = CLIENT_HASH = 2146733237, `fails=0`, kein SCRIPT ERROR. Letzter Lauf nach allen Korrekturen (Miniatur, Schienen, HUD-Leiste, Taste T, Shabti-Figuren) |
| Screenshots | `docs/screenshots/v095_ziegel.png`, `docs/screenshots/v095_aufzug.png` (Seitenansicht: Schienen auf den Stufenkanten, Ventilator klein in der Hand, Leiste „Trägt · Standventilator“) |
| EXE | gebaut 02.12.2026 16:25 (112.417.848 Byte), startet headless mit Exitcode 0 |

## 4a. Probleme unterwegs
1. Namenskonflikt: `req_pickup` gab es schon (lose Ziegel). Die neue Funktion heißt deshalb `req_carry`.
2. 1. Netzwerklauf 132/132, aber SCRIPT ERROR in `_pack_run`: Nach der Krönung holt das Mutterschiff alle paar Sekunden ein Ding ab. Der neue Ablauf dauert etwa 25 s, in der Zeit war der Basar weg. Behoben mit `TEST_SHIP_HOLD`/`TEST_SHIP_GO`, nur im Test.
3. 2. Netzwerklauf startete nicht („Couldn't create an ENet host“): Port noch vom 1. Lauf belegt. Danach lief kein Godot mehr; der 3. Lauf lief normal (135/135).
4. Der erste Aufzug-Screenshot zeigte zwei Fehler: Das getragene Modell war zu groß (skaliert nach Grundfläche, der Ventilator ist hoch), und die Schienen schnitten durch die Stufen. Beides korrigiert und neu fotografiert, danach nochmals alle Tests.

## 5. Nicht gemacht / offen
- Roter Blockade-Hinweis des Originals (Gebäude, die Ziegelplätze blockieren, rot färben, Meldung „E halten zum Versetzen“) → offene Aufgabe 7.
- Von Hand mit Maus/Tastatur nicht gespielt: Halten von E, Vorschau, Drehen, Aufzugfahrt. Geprüft sind Logik, Netzwerkablauf und Screenshots.
- Klettern beim Tragen: im Original nicht belegt, bei uns erlaubt.
- Schrägaufzug: Werte und Aussehen [A]. Ein geschobener Karren fährt nicht gezielt mit (aus dem Kartentext genommen). Die Schienen zeigen den Stand beim Bauen bzw. der letzten Fahrt.
- Die Vorschau beim Tragen ist eine Box wie beim Bauen, kein durchscheinendes Modell wie im Original.
