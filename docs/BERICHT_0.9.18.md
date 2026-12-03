# Bericht 0.9.18 – Proviant-Kiste vom Händler

Auftrag: „mach weiter“ → nächster Schritt laut `docs/UEBERGABE.md`: die letzte fehlende Händlerkarte (Proviant-Kiste am Kai).

## Grundlage (nichts Neues aus Videos ausgewertet)
`docs/REFERENZ_VIDEOS.md`, Abschnitt „Händler am Nil-Kai“ und „Kiste mit Brause“:
- [V vI 0:47:31–0:48:09] Rubrik Proviant, 250 Münzen, wird am Kai abgestellt, 6 Flaschen, „+25 % Tempo mit Ziegeln, Schöpfen +25 %“, Nebenwirkung Rülpsen, Freund anschauen und bedienen, [R] selbst trinken.
- [V v5 2:58:12] dieselbe Karte für 1.250 (Preisanstieg mit dem Fortschritt, bei uns weiter nur ±20 %).

## Umsetzung
- `Cfg.TRADER_CARDS.proviant_brause` („Kiste Perlbrause“, eigener Name und Text, Flag `provision`), `PROVISION_BOTTLES` 6 [V], `BRAUSE` (Dauer 120 s [A]), `BRAUSE_CARRY_WALK` 1,25 [V], `BRAUSE_SCOOP` 1,25 [V, als Menge je Schöpfer umgesetzt A], `PROVISION_OFFSET`.
- Die Kiste ist ein Objekt `tablett` mit `drink = "brause"`. So gelten Tragen, Wegräumen, Trinken per Linksklick, Bauch (2 Getränke) und Entfernen bei leer ohne neuen Code. Keine Spielstand-Änderung.
- `HerdSim`: `drink_def` (Rezept/Brause/Rätselbrühe), `provision_crate`, `is_crate`, `scoop_mult`; `walk_mult` gibt ×1,25 nur mit Ziegeln im Stapel; Segensleiste und Tooltip kennen die Brause.
- `WorldState.trader_grant` stellt die Kiste neben den Kai (dreht mit) und merkt sie in `provisions_new` (nur Server). `trader_card_useful` bietet sie nur mit Kai an. Neu `kai_id()`.
- `World`: `_send_provisions()` nach Handel und Konsolen-Karte (ev_obj_add, Klang, Meldung). `req_scoop` × `scoop_mult`. Beim Trinken aus der Kiste „burp“ statt „pour“, Meldung beim Trinkenden.
- `Sfx`: neuer leiser Klang „burp“ (prozedural). `WorldObjectView._build_bottle_crate` (eigenes Modell), Tooltip „Proviant-Kiste“. `TraderMenu`: Kartenbild „crate“.
- Hilfe im Spiel, `docs/KONSOLE.md`, DEVELOPMENT_STATUS, FEATURE_MATRIX, TESTING. Version 0.9.18, Protokoll 34, Spielerdoku neu erzeugt.

## Abweichungen und Annahmen
- **Nicht umgesetzt:** einen Freund mit der Kiste in der Hand bedienen und mit [R] selbst trinken. R dreht beim Tragen das Gebäude. Bei uns stellt man die Kiste ab, und jeder nimmt sich eine Flasche. Steht als offen in DEVELOPMENT_STATUS (Aufgaben 1 und 9).
- Dauer 2 Min. [A], Bauch zählt die Flasche wie ein Glas [A], Schöpfen als Menge statt als Takt [A] (Server-seitig, kein Vertrauen in den Client nötig).

## Tests
- Logik 554/554 (neu `_provision0918_tests`, 20 Prüfungen). `_trader0917_tests` stellt einen Kai auf, sonst käme die Kiste nie vor.
- Netzwerk 182/182, Prüfsummen gleich (1775936614), fails=0. Neu: Kiste per Konsole, Gast sieht sie und trinkt.
- **Testkorrektur:** `_pack_run` schlug mit „Nur noch ein Ding übrig (0)“ fehl. Ursache: Das Mutterschiff beamt im Abbau alle 2 s selbst (`World.gd` `_ship_t`). Durch die längeren Wartezeiten im Konsolen-Teil holte es das letzte Ding vor der Prüfung des Gastes. Gegentest ohne Kistenkauf: Abbau grün. `TEST_PACK` setzt jetzt `_ship_t = -30`. Im Spiel ist das kein Fehler.
- Screenshot `build\shots\brause018.png` angesehen: Modell, Flaschenzahl, Tooltip, Segensleiste stimmen.
- EXE 0.9.18.0 gebaut.
- Nicht geprüft: Rülpser angehört, Kiste von Hand getragen, Händlerfenster mit der neuen Karte (Kartenbild nur im Code).

## Für die Zweitprüfung
- `HerdSim.drink` benutzt jetzt `drink_def().time`. Für Rezepte und Rätselbrühe ist das dieselbe Dauer wie vorher.
- `trader_grant` legt bei `provision` ein Objekt an. Wer es ohne `World` aufruft (Tests, Konsole), muss `provisions_new` selbst leeren. `World` tut das in `_send_provisions`.
