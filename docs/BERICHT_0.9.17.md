# Bericht 0.9.17 – Neue Händlerkarten, Folgepreise Rest

## Inhalt
1. **Neun neue Händlerkarten** aus der zweiten Videoauswertung (`docs/REFERENZ_VIDEOS.md`, „Händler am Nil-Kai“). Preise und Wirkungen sind [V], Namen und Texte eigen (Thoth's Wisdom → Gunst des Schreibers, Swift Current → Rückenwind, Sun of Ra → Mittagsglut, Linen Wraps → Handbinden, Weights of Montu → Gewichte des Kriegers, Schilfläufer → Binsensohlen; Zutaten Gerste, Ziegenmilch, Sirup).
   - `Cfg.TRADER_CARDS` hat jetzt 12 Karten. `WorldState.trader_offers` zieht 3 verschiedene aus den brauchbaren (`trader_card_useful`), gemischt mit dem Server-Zufall.
   - Neue Felder in `WorldState`: `linen`, `shoes`, `pantry` (gekaufte Zutaten), `boons` (Karten-ID → Ende in `play_time`). Gespeichert in `to_dict`/`from_dict`. Alte Spielstände laden ohne Umbau, deshalb bleibt `SAVE_VERSION` 8.
   - Wirkungen: `BeltSim.speed` (Rückenwind ×1,25), `MachineSim._raw_spb` Fayenceofen (Mittagsglut ÷1,25), `GoldSim.melt_rate` (Mittagsglut: Glut zählt ×1,3 [A]), `ShabtiSim.learn_mult` (×2 für Arbeit und Training; `work_done` bekommt dafür `ws`), `move_mult` (Sohlen ×1,05), `bricks_per_click` (Binden 2, Fäustlinge 4 gehen vor), `HerdSim.in_pantry(ws, id)`.
   - **Sirup ist jetzt Händlerware** [V v2 0:55:24], vorher war er von Anfang an frei. Wer in einem alten Spielstand Sirup benutzt hat, muss ihn erst kaufen.
   - Netzwerk: `ev_trader_reward(id, perks)` schickt alles auf einmal (`trader_perks()` / `set_trader_perks()`), statt einzeln Handschuhe, Baupläne und Team.
   - HUD: laufende Segen stehen mit Restzeit in der Segensleiste. Händlerfenster: 9 neue gezeichnete Kartenbilder. Teeküche: gekaufte Zutaten sind wählbar.
   - Test-Hook `WorldState.forced_offers` (nicht gespeichert), Screenshot-Option `--offers a+b+c`.
2. **Folgepreise Rest** (zweite Videoauswertung, Agent `video-auswertung`, Bilder in `build\video_frames\folgepreise2\`):
   - Formgestell 60 statt 65 (× 1,08ⁿ, passt zu 82 / 95 / 111 bei 4 / 6 / 8). Lehmhaufen 100 ×1,2, Arbeitsposten 250 ×1,2, Schlammschöpfrad 500 ×1,25, Schüttelsieb ×1,4, Brieftaubenturm 2.000 ×1,4 [V].
   - Tretrad und Strömungsrad ×1,1 [B]: Nur je ein Wert mit Besitzzahl, der passt aber genau zu unseren Grundpreisen (700 → 770, 1.600 · 1,1³ = 2.130).
   - Lehmtrichter: 188 beim zweiten [V], Grundpreis 150 daraus mit ×1,25 [A]. Freischaltung 400 statt 300 [V].
   - Nicht übernommen: Königlicher Wagen 60 ×1,3 (unser Karren ist der 90-Ziegel-Karren aus v2), Ziegelspeicher (v3 300 gegen v5 400 → 420).
3. Hilfe im Spiel, `docs/KONSOLE.md` (alle Kürzel), DEVELOPMENT_STATUS (Aufgaben 1, 9, 12), FEATURE_MATRIX, REFERENZ_VIDEOS (Tabelle „Zweite Auswertung“), Spielerdoku neu erzeugt. Version 0.9.17, Protokoll 33.

## Tests
- Logik 534/534, Ladeprüfung 0 Fehler („Parse JSON failed“ kommt vom absichtlich kaputten Spielstand im alten Test).
- Netzwerk 180/180, HOST_HASH = CLIENT_HASH = 3385877564, `fails=0`.
- Screenshot `build\shots\haendler017.png` angesehen: drei neue Karten (Mittagsglut, Sirup, Handbinden), Bilder erkennbar, Texte passen in die Karte, Preise schwanken (200 statt 180 usw.).
- EXE 0.9.17.0.

## Für die Zweitprüfung
- Erster Testlauf meldete „Sennefer“ als alten Namen. Ich hatte die Händlernamen aus dem Video in die Prüfliste aufgenommen, „Sennefer“ steht aber schon länger in unserer Shabti-Namensliste. Es ist ein gewöhnlicher altägyptischer Name, deshalb habe ich ihn aus der Prüfliste wieder entfernt.
- „30 % heißer“ ist bei uns eine Annahme: Die Glut zählt beim Schmelzen ×1,3, die Weißglut-Ersparnis bleibt unverändert.
- Ein zweiter Kauf desselben Segens verlängert um 10 Minuten [A]. Ob das Original das so macht, ist nicht belegt.
- Die Händlerpreise steigen im Original mit dem Fortschritt [B]. Bei uns schwanken sie weiter nur um ±20 %.
- Die Segensleiste mit den neuen Segen ist nicht im Screenshot geprüft.
- Die Proviant-Kiste fehlt noch (braucht ein eigenes Objekt am Kai) und ist der nächste Schritt.
