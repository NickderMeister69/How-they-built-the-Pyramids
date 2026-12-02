# Bericht zur Version 0.9.6 – Blockade-Hinweis

Verfasst von Claude Code (Sitzung in VS Code, 02.12.2026) zur Kontrolle durch eine zweite Prüfung.
Nichts ist committet; Grundlage ist `git diff` gegen `9a7d1cd` (v0.9.5).

## 1. Auftrag (von Nick)
„Okay, gut, weiter“ → laut `docs/UEBERGABE.md` Schritt 1: der Rest zum Gebäude-Versetzen, also der rote Blockade-Hinweis des Originals (offene Aufgabe 7). Dazu Schritt 4: OpenCode-Aufgabe für Bauplan-Liste und Steuerung schreiben.

## 2. Videoauswertung
Schon in 0.9.5 abgelesen (`docs/REFERENZ_VIDEOS.md`, Abschnitt „Gebäude aufheben und verschieben“), diesmal nichts Neues angesehen:
- v2 1:07:26 und 1:11:52: Ein Gebäude, das Ziegelplätze der aktuellen Schicht belegt, wird rot. Oben steht eine Meldung mit Gebäude, Anzahl der Ziegel und Schicht und dem Hinweis, es per Halten zu versetzen [V].
- v2 1:12:09: Sind nur noch die blockierten Plätze übrig, sagt die Meldung, dass das Gebäude auf den letzten Plätzen steht [V].
- Die genaue Wortwahl übernehmen wir nicht. Die Texte sind eigen (siehe 3.1).
- Rote Säulen über den Plätzen: Im Original ist der Platz selbst markiert, die Form der Markierung ist [B]. Bei uns sind es durchscheinende rote Säulen.

## 3. Was gemacht wurde

### 3.1 Logik (`WorldState`)
- `layer_blockers(l)`: Sie sucht alle noch leeren Pyramidenplätze der Schicht l, auf denen ein Gebäude (`obj_tiles`), ein Band (`belts`) oder eine Welle (`shafts`) steht.
  Ergebnis: `{cells, free, list}`. `list` enthält `[art, id, anzahl]`, das Ding mit den meisten Plätzen zuerst. `free` zählt die freien, nicht blockierten Plätze.
- `blocker_name(e)`: Anzeigename über die Bauplan-Namen.
- `blocker_text(l, taste)`: die Warnzeile, eigene Texte:
  - „Lagerhaus blockiert 9 Ziegel auf Schicht 4 – T halten zum Versetzen“
  - Bei Bändern und Wellen: „… – mit dem Hammer Q halten zum Abreißen“. Bänder kann man nicht tragen, deshalb Abreißen.
  - Mehrere Blocker: dahinter „(10 Ziegel durch 2 Dinge blockiert)“.
  - Nur noch blockierte Plätze frei: „Lagerhaus steht auf den letzten 9 Plätzen von Schicht 4 – T halten zum Versetzen, damit die Schicht fertig wird“. Bei mehreren Dingen: „… und N weitere Dinge stehen auf den letzten …“.
  - Die Taste kommt aus der eigenen Belegung (`Settings.key_name("carry")`), nicht fest „T“.
- Getragene Gebäude stehen nicht in `objects` und `obj_tiles` (seit 0.9.5) und blockieren deshalb nicht. Das prüft auch ein Test.

### 3.2 Anzeige
- `HUD`: ersetzt die alte Sammelmeldung („Lager/Bänder blockieren N Ziegel …“) durch `blocker_text`. Sie wird alle 0,5 s neu berechnet, wie vorher.
- `World.show_blockers(l)`:
  - färbt blockierende Gebäude über `WorldObjectView.set_blocked` rot und nimmt die Farbe wieder weg, sobald sie nicht mehr blockieren;
  - setzt über ein `MultiMeshInstance3D` rote, durchscheinende Säulen über die blockierten Plätze.
  - Nur Anzeige, jeder Rechner rechnet selbst. Nichts geht übers Netz, deshalb gibt es keine neuen Netzwerkprüfungen.
- `WorldObjectView.set_blocked(on)`: legt ein rotes, halbdurchsichtiges Material als `material_overlay` über alle Teile des Modells.

### 3.3 Tests, Version, Doku
- `tests/run_tests.gd`: `_blocker_tests` mit 6 Prüfungen:
  - ohne Blocker keine Warnung;
  - ein Lagerhaus auf Schicht 1 wird mit der richtigen Platzzahl genannt;
  - der Text nennt Gebäude, Anzahl, Schicht und Taste;
  - ein zweiter Blocker (Band) erzeugt die Klammer mit der Gesamtzahl;
  - nur noch blockierte Plätze → „steht auf den letzten …“;
  - Lager aufgehoben → Warnung weg.
- `tests/Screenshot.gd`: Hook `--block 1` (Lagerhaus und Schilfband auf Schicht 4).
- `GAME_VERSION` 0.9.6, `NET_PROTOCOL` 22, `export_presets.cfg` 0.9.6.0. `SAVE_VERSION` unverändert.
- Doku: `DEVELOPMENT_STATUS.md`, `TESTING.md`, `docs/FEATURE_MATRIX.md`, Hilfe in `SettingsMenu.gd`, `docs/UEBERGABE.md`.
- Neue OpenCode-Aufgabe `docs/aufgaben/A-015-geruest-aufzug-taste.md` (Status OFFEN): `docs/BAUPLAENE.md` um Baugerüst, Breites Baugerüst und Schrägaufzug („+8 %“) ergänzen, `docs/STEUERUNG.md` um Taste T. Zeile in `docs/aufgaben/README.md` angehängt.

## 4. Testergebnisse
| Test | Ergebnis |
|---|---|
| Ladeprüfung | 0 Fehler, kein SCRIPT ERROR |
| Logik-Tests | 351/351 PASS (vorher 345) |
| Netzwerktest | 135/135 Client (unverändert, keine neuen Prüfungen), HOST_HASH = CLIENT_HASH = 1843737818, `fails=0`, kein SCRIPT ERROR |
| Screenshot | `docs/screenshots/v096_blockade.png`: Lagerhaus rot, rote Säulen über den Plätzen, Warnzeile „Lagerhaus blockiert … – T halten zum Versetzen (… durch 2 Dinge blockiert)“ |
| EXE | gebaut 02.12.2026 16:33 (112.417.064 Byte), startet headless mit Exitcode 0 |

## 4a. Probleme unterwegs
1. Im ersten Testlauf erwartete der Test den Namen „Lager“. Der Bauplan heißt aber „Lagerhaus“. Die Erwartung im Test wurde angepasst, der Code blieb.

## 4b. Videoauswertung für die nächsten Versionen
Ein Hilfsagent hat parallel Sänfte und Mittagsherd gesucht. Das Ergebnis steht in `docs/REFERENZ_VIDEOS.md`, Abschnitt „Sänfte des Pharaos und Mittagsherd“. Selbst nachgeprüft: Sänfte 250 und frei ab 400, Horn 350 und frei ab 500 (vI 0:12:29, 0:19:07). Code nicht geändert. Die Horn-Korrektur (bei uns `unlock: 0`) kommt in 0.9.7.

## 5. Nicht gemacht / offen
- Von Hand nicht gespielt. Geprüft sind die Logik und der Screenshot.
- Die Warnzeile nennt nur die **aktuelle** Schicht, wie im Original. Blocker auf höheren Schichten werden erst gemeldet, wenn man dort ankommt.
- Lose Ziegel und Spieler auf Plätzen blockieren bei uns nicht (Ziegel kann man dort trotzdem setzen). Im Original ist das nicht anders belegt.
- Die rote Färbung ersetzt bei einem Gebäude kurz ein anderes `material_overlay`. Bisher nutzt kein Gebäude-Modell eins.
