# Bericht zur Version 0.9.7 – Teeküche, Sänfte, Horn ab 500 Ziegeln

Verfasst von Claude Code (Sitzung in VS Code, 02.12.2026) zur Kontrolle durch eine zweite Prüfung.
Nichts ist committet. Grundlage ist `git diff` gegen `173f734` (v0.9.6).

## 1. Auftrag (von Nick)
„Lies docs/UEBERGABE.md und docs/BERICHT_0.9.6.md und mach mit 0.9.7 weiter. Reihenfolge: zuerst Horn-Korrektur und Mittagsherd, danach die Sänfte.“
Damit ist die offene Entscheidung aus der Übergabe beantwortet. Alle drei Teile stecken in 0.9.7, mit einem Bericht und einer Commit-Zeile.

## 2. Videoauswertung
Nichts Neues angesehen. Grundlage ist der Abschnitt „Sänfte des Pharaos und Mittagsherd“ in `docs/REFERENZ_VIDEOS.md` (nach 0.9.6 ausgewertet):
- Horn frei ab 500 [V vI 0:12:29].
- Herd: Ablauf, Menü, Gieß-Minispiel, Hitze 18 %, Tablett mit 4 Gläsern, „Bauch voll“ nach 2 Gläsern, drei Wirkungen und eine Nebenwirkung [V v2 0:55:46–0:56:50].
- Sänfte: nur die Karte (250, frei ab 400, „vier Shabti tragen dich, die Peitsche treibt sie an“) [V]. Benutzt wird sie in keinem Video.

## 3. Was gemacht wurde

### 3.1 Horn des Pharaos
`Cfg.PLANS.horn.unlock` 0 → 500. Der Netzwerktest baut das Horn erst nach über 5.000 gesetzten Ziegeln, deshalb musste dort nichts angepasst werden.

### 3.2 Teeküche (Original „Lunch Hearth“)
**Name:** „Mittagsherd“ ist eine wörtliche Übersetzung des Originalnamens und verstößt gegen die Namensregel in CLAUDE.md. Vorläufig heißt der Herd „Teeküche“ (Bauplan-ID `herd`). Der Name steht auf Nicks Namensliste (offene Aufgabe 10).

**Logik** (`scripts/core/HerdSim.gd`, neue Klasse ohne Nodes und Autoloads):
- Rezept aus zwei Zutaten, Reihenfolge egal: `recipe_for`. Jede andere Mischung ergibt die „Rätselbrühe“.
- Güte: `quality = 0,41·Füllung + 0,59·Farbe` [A].
  - Die Gewichte sind so gewählt, dass „Farbe 0 % · Füllung 96 %“ wie im Video 39 % ergibt. Ein Test prüft das.
  - Füllung über dem Strich gibt Abzug.
  - Farbe = wie nah das Mischverhältnis am Musterglas liegt (Toleranz ±25 % [A]).
- Brauen:
  - Hitze startet bei 18 % [V] und fällt 5 %/s [A]. Jedes Pusten gibt +12 % [A].
  - Bei voller Glut dauert es 6 s [A]. Im Test mit Pusten 8,2 s, im Video etwa 8–10 s [B].
  - Fertig → `stage = "fertig"`. Ein neues Getränk geht erst, wenn jemand das Tablett genommen hat [V].
- Tablett: eigenes Objekt `tablett` (versteckter Bauplan, kostet nichts).
  - E an der fertigen Teeküche legt es dem Spieler direkt in die Hände, über den Tragen-Mechanismus aus 0.9.5.
  - LMB stellt es ab, T hebt es wieder auf.
  - Linksklick auf das abgestellte Tablett: ein Glas trinken. Leer verschwindet es [A].
- Trinken (`HerdSim.drink`):
  - Wirkung bis `play_time + Dauer` in `players[name].drinks`.
  - Bauch: `players[name].belly`, eine Liste von Zeitpunkten. Höchstens 2 [V], ein Glas gilt als verdaut, wenn seine Wirkung endet [A].
  - Unter 45 % Güte kommt die Nebenwirkung dazu [A].
- Wirkungen, alles im Spielerdatensatz und damit auf Server und Client gleich:
  - `move_mult` (Sirupsprung +10 %, Wackelbeine −20 %),
  - `place_reach` (Schattentee +15 %),
  - Sprung ×1,35 (`Player`),
  - Hitze ×0,5 (`Player._update_heat`),
  - kein Umkippen (`Player`).
  - Die sofortige Abkühlung −30 % [A] schickt der Server mit `ev_drank` nur an den Trinkenden, weil die Hitze nur lokal geführt wird.
- Rezeptbuch: `WorldState.recipes`. Am Anfang ist nur der Tee bekannt [V]. Neue Einträge kommen per `ev_recipes` an alle und werden gespeichert. Das Laden alter Spielstände setzt den Standardwert, deshalb gibt es keine neue Spielstand-Version.
- Rätselbrühe: Der Server würfelt beim Brauen eine der drei Wirkungen oder „nichts“ [A] (`_herd_rng`).

**Getränke** (Namen eigen, Wirkung [V], welche Zutaten und wie lange [A]):

| Getränk | Zutaten (Anteil) | Wirkung | Dauer |
|---|---|---|---|
| Schattentee | Wasser 70 % + Teeblätter | kein Umkippen, Setzweite +15 % | 3:00 |
| Dattelkühle | Wasser 60 % + Datteln | sofort −30 % Hitze, Hitze ×0,5 | 3:00 |
| Sirupsprung | Teeblätter 50 % + Sirup | Springen +35 %, Laufen +10 % | 2:00 |
| Rätselbrühe | alles andere | zufällig eine der drei oder nichts | 1:00 |
| Nebenwirkung „Wackelbeine“ | Güte < 45 % | Laufen −20 % | 0:45 |

Zur Deutung „Setzen +15 %“: Das Original schreibt „placing +15 %“, was genau gemeint ist, zeigt das Video nicht. Bei uns gibt es kein Setztempo (ein Klick, ein Ziegel), deshalb habe ich die Setzweite genommen [A]. **Bitte prüfen.**

**Server** (`World.gd`):
- `req_herd_brew`: Der Client schickt Zutaten, Füllung und Anteil, der Server begrenzt sie und rechnet Rezept und Güte selbst.
- `req_herd_blow`: Rechtsklick, höchstens alle 0,18 s, wie beim Tiegel.
- `req_herd_tray`: Hände müssen frei sein.
- `req_tray_drink`.
- `_tick_herd` im Server-Takt: schickt Änderungen in 5-%-Schritten, bei „fertig“ eine Meldung und einen Klang.

**Anzeige:**
- `HerdMenu.gd`, eigenes Menü:
  - Vorrat mit 8 Zutaten. 4 davon sind grau („Händler“), der Nilhändler bietet sie noch nicht an.
  - Zwei Felder, Hinweis auf das Ergebnis, Rezeptbuch mit 6 Einträgen [V] und „Eingießen“.
  - Gießen: LMB Zutat 1, RMB Zutat 2, Leertaste fertig. Musterglas, eigenes Glas mit rotem Strich, „Farbe X % · Füllung Y %“.
- Modell der Teeküche: Lehmblock mit Feuerloch (die Glut leuchtet mit der Hitze), zweistöckige Messingkanne, Tisch mit Tuch, Datteln und vier Gläsern. Die Gläser färben sich, wenn das Getränk fertig ist.
- Modell des Tabletts: kleiner Ständer, darauf ein Tablett mit so vielen Gläsern, wie noch voll sind, in der Getränkefarbe.
- Tooltips für Teeküche (frei, braut, fertig) und Tablett (Getränk, Güte, Wirkung, Nebenwirkung, Gläser übrig, „Bauch voll“).
- Segensleiste links: eigene Getränke mit Restzeit, die Nebenwirkung rot.

### 3.3 Prunksänfte (Original „Pharaoh's Litter“)
Belegt sind nur Preis, Freischaltung und Kartentext. Der Ablauf ist meine Auslegung der Karte [A]. Neue Systeme gibt es nicht, alles nutzt Vorhandenes: Shabti an einen Arbeitsplatz setzen, Peitsche mit Protest.
- `ShabtiSim`:
  - `job_slots("saenfte") = 4`.
  - Im Job laufen die Träger zu ihren Plätzen an den Stangen (`LITTER_POLES`). Sitzt jemand drin, stehen sie fest an diesen Plätzen und gehen mit.
  - `litter_block`: Grund, warum es nicht losgeht.
  - `litter_speed`: Tempo des langsamsten Trägers, angetriebene ×1,5.
  - `whip(..., extra)`: Aus der Sänfte trifft der Knall immer alle vier Träger, auch die hinten. Sonst gilt der Kegel nach vorn.
- `World`:
  - `req_litter` (ein- und aussteigen),
  - `_tick_litter`: Die Sänfte folgt der Server-Position des Fahrgasts, `speed` wird mitgeschickt. Bei Protest, Streik oder fehlenden Trägern setzen die Träger den Fahrgast ab, mit Meldung.
  - Tragen und Abreißen sind gesperrt, solange jemand drinsitzt.
- `Player`:
  - Tempo = `speed` vom Server, kein Sprint, kein Klettern. Leertaste und E steigen aus.
  - Unter dem Baldachin gilt Schatten.
  - Beim Aussteigen tritt die Figur 1,4 m zur Seite, weil die Sänfte wieder eine Kollision bekommt.
- `Avatar`: neue Pose „litter“ (sitzend, auf Sitzhöhe).
- `WorldObjectView`:
  - Modell (siehe DEVELOPMENT_STATUS).
  - Mit Fahrgast keine Kollision.
  - Auf jedem Rechner folgen Sänfte und Träger jedes Bild der (geglätteten) Figur des Fahrgasts. Dadurch hängen die Träger nicht 0,2 s hinterher.

### 3.4 Tests, Version, Doku
- `tests/run_tests.gd`:
  - `_herd_tests`: 33 Prüfungen, darunter Horn ab 500, 39-%-Rechnung, Brauzeit mit und ohne Pusten, Bauch voll, alle drei Wirkungen und Nebenwirkung, Speichern des Rezeptbuchs.
  - `_litter_tests`: 13 Prüfungen, darunter Preis und eigener Name, ohne Träger gesperrt, Träger laufen hin, langsamster bestimmt das Tempo, Träger gehen mit, Peitsche ×1,5, Protest stoppt, drei Träger reichen nicht.
- `tests/AutoTest.gd`:
  - `_herd_run`: bauen, brauen, pusten, Tablett nehmen und abstellen, drei Mal trinken, Wirkung beim Gast.
  - `_litter_run`: bauen, ohne Träger abgelehnt, `TEST_LITTER` (Host gibt vier Träger), einsteigen, Sänfte folgt, Peitsche, aussteigen.
- `tests/Screenshot.gd`: Hooks `--herd 1` und `--litter 1`.
- `GAME_VERSION` 0.9.7, `NET_PROTOCOL` 23, `export_presets.cfg` 0.9.7.0. `SAVE_VERSION` unverändert (7).
- Doku: `DEVELOPMENT_STATUS.md`, `TESTING.md`, `docs/FEATURE_MATRIX.md`, Hilfe in `SettingsMenu.gd`, `docs/UEBERGABE.md`.

## 4. Testergebnisse
| Test | Ergebnis |
|---|---|
| Ladeprüfung | 0 Fehler, kein SCRIPT ERROR |
| Logik-Tests | 397/397 PASS (vorher 351; +33 Teeküche/Horn, +13 Sänfte) |
| Netzwerktest | 149/149 Client (vorher 135; +7 Teeküche, +7 Sänfte), HOST_HASH = CLIENT_HASH = 447064621, `fails=0`, kein SCRIPT ERROR in beiden Logs |
| Screenshots | `docs/screenshots/v097_teekueche.png` (eine Teeküche braut mit Glut, eine ist fertig mit gelben Gläsern, Tablett mit 3 Gläsern, Segensleiste mit Sirupsprung und roten Wackelbeinen), `docs/screenshots/v097_saenfte.png` (Sänfte mit vier Trägern an den Stangenenden) |
| EXE | gebaut 03.12.2026 00:03 (112.507.280 Byte), startet headless mit Exitcode 0 |

## 4a. Probleme unterwegs
1. Im ersten Lauf der Sänften-Tests kamen die Träger nie „an“: `ShabtiSim._move` hält 1,6 m vor dem Ziel an, die Bereitschaftsgrenze war 1,5 m. Jetzt treten die Träger am Ende auf ihren Platz.
2. Die Meldung „Parse JSON failed“ im Logik-Testlauf stammt aus dem alten Test für einen kaputten Spielstand (absichtlich), nicht aus 0.9.7.

## 5. Nicht gemacht / offen
- Von Hand nicht gespielt. Gieß-Minispiel mit echter Maus, Fahren in der Sänfte mit Tastatur und die Sitzpose aus der Third-Person-Sicht sind nur über Code, Tests und Screenshots geprüft.
- Händlerware für die Teeküche (Gerste, Ziegenmilch, Zwiebeln und Rettich, Honig) und ihre drei Rezepte fehlen. Preise und Wirkungen kommen in keinem Video vor.
- Shabti trinken nicht aus dem Tablett. „Serve the crew“ kann auch die Mitspieler meinen, das ist nicht belegt.
- Freunde aus der Hand bedienen (ohne das Tablett abzustellen) gibt es nicht.
- Die Sänfte fährt nicht die Pyramide hinauf (kein Klettern). Die Träger würden sonst durch die Stufen schweben.
- Sitzpose: Die Figur hat gerade Beine. In der Sänfte stecken die Beine deshalb unter der Sitzfläche (nur in der Third-Person-Sicht zu sehen).
- Namen „Teeküche“ und „Prunksänfte“ sind Vorschläge. Nick entscheidet mit Punkt 10.

## 6. Prüfvorschläge für die zweite Sitzung
1. Stimmt die Deutung „Setzen +15 %“ → Setzweite? Alternativen: Münzen je Ziegel oder ein Setztempo, das es bei uns nicht gibt.
2. `HerdSim.drink`: Ein Glas desselben Getränks verlängert die Wirkung, zählt aber als zweites Glas im Bauch. Ist das sinnvoll?
3. `req_herd_brew` glaubt dem Client Füllung und Anteil (begrenzt auf 0–1,3 bzw. 0–1). Ein manipulierter Client kann also immer „Köstlich“ brauen. Das ist dieselbe Vertrauensstufe wie beim Sieb-Minispiel.
4. `_tick_litter` nimmt die Server-Position des Fahrgasts. Bei hoher Latenz hinkt die Server-Sänfte hinterher, die Anzeige folgt aber jedem Rechner selbst.
