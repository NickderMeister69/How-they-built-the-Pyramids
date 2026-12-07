# Referenz aus den Gameplay-Videos

> **Neu (05.12.2026):** Platzierung, Märkte und Gebetsmatten sind in `docs/VIDEO_DETAILS.md` zusammengefasst – mit Abgleich zum Nachbau.

Quelle: 6 Videos im Ordner `Videos/` (≈ 11 h, 1080p). Ausgewertet über Einzelbilder (alle 90 s) und Vollbilder zentraler Szenen.
Zeitangaben: `v2` = „I played 100% of How They Built the Pyramids“ (englisch), `v3` = „Die PYRAMIDE STEIN für STEIN BAUEN“ (deutsch).
Die deutschen Begriffe stammen aus der offiziellen deutschen Lokalisierung (v3) und werden 1:1 übernommen.

## Maße und Werte (abgelesen, sicher)

| Wert | Original | Beleg |
|---|---|---|
| Schichthöhe | 2,5 m („2.5 m up“ auf Schicht 2, „62.5 m up“ auf Schicht 26) | v2 HUD |
| Ziegelgröße | Würfel 2,5 m | aus Schichthöhe |
| Ziegelwert je Schicht | 1 (Schicht 1–5), 2 (6, 10), 3 (13, 14), 5 (18), 7 (21), **100** (Schlussstein 26) → passt exakt auf `round(1,1^(Schicht−1))` | v2 HUD 43:20–73:20 |
| Erster Ziegel | „Lehmziegel · 1 Münze“ | v3 1:50 |
| Lehmschale Start | zeigt 950 g in der Werkzeugleiste | v3 1:50 |
| Formenregal ×4 | 65 Münzen, danach 70 (+5) | v3 10:50 |
| Ton und Formen (OCR v5 0:04:54) | Formenregal ×4 „Vier Formen auf einem Rahmen: vier Ziegel pro Füllung“, frei bei 60 Ziegeln · Tontrichter „Schluckt 20 kg Ton und schleudert ihn in nahe Formen“, frei bei 400 · Lehmhaufen „Lagert 40 kg Ton; Bänder füllen es und tragen ihn ab“, frei bei 400 · Topfblasebalg „Braucht eine drehende Welle: Formen in seinem Kegel trocknen schneller“, frei bei 3.600 · Tonschöpfer „Der große Bruder des Schlammrads: antreiben und eine Fabrik füttern“, frei bei 6.000 | v5 0:04:54 |
| Lehmhaufen-Tooltip | „Lehmhaufen · Ton 3.9 / 40 kg · 3.9 kg nehmen“, mit voller Schale „Put 3.9 kg in“; Hammer: „GEDRÜCKT HALTEN Abreißen +100 · Aufheben · F Upgrades“ | v5 0:21:30–0:25:54 |
| Peitsche | Hotbar-Platz 4 „Peitsche des Aufsehers“ (Name beim Wechseln eingeblendet), gedrechselter Griff mit Goldkappe, lange Lederschnur; mit der Peitsche auf Maschinen zeigt der Tooltip nur „F Upgrades“. Im englischen v2 noch nicht vorhanden (nur 3 Plätze) | v5 2:22:45, 2:30:30 |
| Monument-Text Anubis | „Fill it with 228 bricks … Walk & climb +12 % forever. Better bricks bless more – all polished +16 %, all glazed +29 %, all golden +134 %“ (gleiche Faktoren wie beim Obelisk) | v2 ≈ 29:00 |
| Monumente | Obelisk des Ra 300 Münzen, 151 Ziegel, Trocknung +25 % (poliert +34 %, glasiert +60 %, golden +279 %), einer pro Team; Statue des Anubis 800, Team läuft und klettert schneller; Tempel des Ptah ab 3.000 Ziegeln; Große Sphinx ab 6.000; Koloss des Ramses ab 10.000 | v2 28:50 |
| Gold-Baupläne | Siebschale 250 (dann 312), Goldschmiedetiegel 1.500 (dann 2.100, ×30 wert), Goldtruhe 150 (dann 180) ab 5.002; Wiegesieb 2.500 ab 9.236 | v3 34:50, v5 1:47:20/1:52:50 |
| Siebschale | Tooltip „Schale 0 / 60 Goldplättchen · Ton 6 / 6 kg · 0 % washed · [E] Sieben (A / D)“. Minispiel „WIRBEL“: A/D-Balken, „GOOD early“, Kombo ×64, „Waschen 49 %“, „+3 diese Charge · 23 diese Sitzung“, „Schale 24 / 60“, „Ton 2.6 kg“, „[LMB] Schale nehmen · [Space] zurücktreten“, „GOLDFIEBER! Das Gold wird schneller weggespült – bleib im Rhythmus!“, Feed „… HAT EIN NUGGET GEFUNDEN! (+8 Splitter)“ | v5 1:47:50–1:48:50 |
| Gold tragen | „Gold · gilds 1 brick · [LMB] in Tiegel oder Truhe legen · [Q] abstellen · 31 / 100“ | v5 1:48:50 |
| Goldschmiedetiegel | „Hitze 0 % · zu kalt zum Schmelzen · Splitter 31 / 60 · flüssiges Gold 0 / 40 · Schmilzt bis zu 3.0 Goldplättchen pro Sekunde · 4 to gild · 0 golden ready · next 12/20 Goldplättchen · White-hot at 85 % saves 25 % gold · Mannschaft 2/2 … +127 % · up to 75 % · [Maus] In das Feuer pusten“; Upgrade-Menü „LEVEL 3/11“: Tiegel 40 → 80 (800), Gusszeit 1,5 → 1 s (4.000), Hitzeverlust 4 → 3 %/s (600), Ziegelbehälter ×2 → ×4 (2.000), Mannschaft 2 → 3 (1.500) | v5 1:51:20, 2:07:50, 2:10:50, 2:19:50 |
| Wiegesieb | „Schale 1 / 120 · Ton 12 / 12 kg · 64 % washed · Wiegen · 50 g/s · ×0.5 · Welle 8 U/min → ×0.5 Tempo · Braucht 48 Belastung“; bei 36 U/min „200 g/s · ×2.0 · max at 32 U/min · Braucht 216 Belastung“ | v5 2:03:20, 2:16:50, 3:01:50 |
| Shabti-Markt | „Öffnet bei 400 Ziegeln“ | v2 9:50 |

## HUD

- **Oben Mitte:** Tafel „`1,505 / 23,426 Ziegel · 6.4%`“ mit Fortschrittsbalken; darunter kleine Zeile „`Schicht 1 von 26 · 1,505 / 2,601 · Ziegel im Wert von 1 · Bodenebene`“ (ab Schicht 2: „`2.5 m up`“) mit dünnem Balken. Rote Warnzeile darunter bei Blockaden („Lager blockiert 6 Ziegel auf Schicht 2 – E halten …“).
- **Oben rechts:** Münztafel mit Münzstapel-Symbol; darunter Status „IM SCHATTEN“ (Hitze-System).
- **Oben links:** Aktivitätsmeldungen („You hat Formenregal ×4 gebaut (-65)“), Block „SEGEN“ mit aktiven Boni (z. B. „Ausgeruht · Hitzeaufnahme −20 % · 1:29“, „Segen des Ra · Trocknung +60 %“).
- **Unten links:** Tutorial-/Tipp-Tafel („AB INS FITNESSSTUDIO“ mit Häkchen; „TIP …“; „NEW BLUEPRINT — HAMMER [B]“).
- **Unten Mitte:** Gegenstandsleiste („Hände leer“, „Ziegel · 16 poliert 16/16“, „Shabti · Iti (next) 1/5“, Bauplan mit Preis und Tastenhilfe) und darunter Werkzeugleiste 1 Hände · 2 Lehmschale (mit Gewicht, z. B. „950 g“) · 3 Hammer.
- **Fadenkreuz-Tooltip:** dunkle Box rechts neben dem Fadenkreuz: Titel, farbige Unterzeile, Tastenzeilen („Platzieren (1 übrig)“, „F Upgrades“, „Q GEDRÜCKT HALTEN Abreißen +65“, „E GEDRÜCKT HALTEN Aufheben“).

## Steuerung (abgelesen)

1 Hände · 2 Lehmschale · 3/B Hammer · LMB schöpfen/gießen/nehmen/setzen · RMB Hände: pusten bzw. mit Handfächer fächeln; Hammer: Baupläne · E halten aufheben · Q halten abreißen · F Upgrades/Profil · R drehen · Space im Minispiel einrasten · A/D Goldwaschen.

## Tutorial „AB INS FITNESSSTUDIO“ (v3 1:50)

1. Schöpf Lehm aus einem Lehmhaufen · 2. Gieß es in eine Form · 3. Puste drauf, damit es schneller trocknet · 4. Ziegel einsammeln · 5. Setz ihn auf die Pyramide · 6. Trainier einmal im Fitnessstudio – Hantelbank oder Laufband [E]

## Fitnessstudio (v3 3:20, 7:50)

- Wegweiser „FITNESSSTUDIO“, Geräte **Hantelbank** (Stärke) und **Laufband** (Tempo); Tooltip „Laufband · Rumathra is training here · F Upgrades“.
- Minispiel „KOMBO“: Nadel läuft über einen Balken mit Goldzone; „[LMB] wenn die Nadel im Gold ist · [Space] einrasten“; Kombo-Multiplikator „×1 XP“, „+42 XP“, „COMBO BROKEN“; Fortschritt „Stärke Lv 1 · 59 / 122 XP“.

## Ziegelbasar (v3 27:20)

Marktstand „ZIEGELBASAR“. Fenster mit zwei Reihen:

**TEAM-VERBESSERUNGEN** – für alle · bezahlt aus der Teamkasse

| Name | Stufen | Wirkung | Preis (abgelesen) |
|---|---|---|---|
| Bronzehanteln | 5 | Trainings-XP für alle ×10 | 1.500 (bei Stufe 2) |
| Sonnentrocknungs-Wissen I | 5 | Jede Form trocknet 20 % schneller | 200 |
| Shabti-Zauber I | 3 | Shabti laufen und tragen 25 % mehr | 600 |
| Geschmierte Rollen I | 3 | Jedes Förderband läuft 25 % schneller | 400 |
| Weite Reichweite I | 4 | Ziegel bis 12 m zuwerfen (vorher 9) · Fangen bei ±95° · 1,5 m weiter platzieren | 300 |

**PERSÖNLICHE UPGRADES** – nur für dich · Gebäude kommen vom Hammer [B] · [F] wertet sie vor Ort auf

| Name | Stufen | Wirkung | Preis |
|---|---|---|---|
| Papyrus-Handfächer | 2 | Halt RMB, um jeder trocknenden Form vor dir mit 2,5-fachem Tempo Luft zuzufächeln | 15 |
| Amphore | 6 | Trag 8 kg Ton, schöpf 600 g alle 0,14 s (mehr, wenn du stärker wirst) | 250 (Stufe 1→2) |
| Lange Arme I | 4 | Setze Ziegel aus 10 m Entfernung | 25 |
| Zusätzliche Hände I | 4 | Jeder Klick setzt 2 Ziegel auf einmal (nur deine eigenen). Handschuhe bringen mehr. | 300 |

## Baupläne (v3 34:50, v2 28:50)

Titel „BAUPLÄNE“, Unterzeile „THE BUILDER'S HAMMER · BUILT WHERE YOU AIM · PAID FROM THE TEAM WALLET“, Münzbox rechts, Suchfeld „Suchen … [F]“.
Kategorien links (Anzahl): **Kürzlich, Ton und Formen 9, Transportieren 8, Förderbänder 5, Antrieb 7, Veredeln 5, Gold 4, Pyramide 6, Monumente 5, Ausruhen & Trainieren 7, Spaß und Chaos 9** (rote Raute = neu).
Karten: Nummer 1–0, Kategorie-Etikett, Bild, Name, Kurztext, Preis-Knopf „BAUEN 300“ oder „Freigeschaltet bei 5,002 Ziegeln“ mit Balken. Unten Beschreibung der markierten Karte; Fußzeile „[1–0] Karte wählen · [Q] [E] / Pfeile wechseln Reiter · [F] suchen, [Enter] nimmt die erste · [RMB] / [Esc] schließen“.
Bauleiste beim Platzieren: „TON UND FORMEN · Formenregal ×4 · LMB bauen · R drehen · RMB Baupläne · Q halten zum Abreißen · 70“.
Förderband: „Schilfband · 3 pro Stück · LMB ziehen zum Verlegen · R Pfeil · Ctrl umkehren · Shift gerade · Ctrl+R gebautes drehen · Scroll Ebene · Q gedrückt halten entfernen“.

Bekannte Einträge: Formenregal ×4, Tontrichter, Standventilator, Ton-&-Formen-Ofen, Ziegelkiste, Lager (Storehouse), Königlicher Karren (Royal Trolley, 90 → 240 Ziegel), Schilfband, Förderrampe (Belt Ramp), ~~Straßenband (Road Belt)~~ (unbelegt: der Bänder-Reiter hat nur 5 Karten, s. „Förderbänder und Transportieren“, geprüft vI 1:00:11 und v5 1:19:50), Polierstein, Polierrad (2 Sitzplätze), Schreiberbank (Schnitzen), Glasurofen, Druckpresse, Siebschale, Goldschmiedetiegel, Goldtruhe, Wiegesieb, Mittagsherd (Lunch Hearth), Wiegenrüttler (Rocker Cradle), Monumente (5).

## Hitze („THE SUN IS UP“, v3 10:50)

„Arbeiten in der Sonne heizt dich auf. Wird's zu heiß, siehst du Dinge … oder kippst um! Kühl dich im Schatten ab, unter einem Sonnensegel, mit einem Schluck aus einem Wasserkrug oder bei einem Nickerchen auf einer Schilfliege.“ Statusanzeige „IM SCHATTEN“; Segen „Ausgeruht · Hitzeaufnahme −20 %“.

## Shabti (v3 13:50, 28:50, 30:20; v2 10:50, 15:20, 33:20)

- Kauf auf dem **Schabti-Markt** (Stand mit Gong). Typen nach Material: Ton-, **Faience**- (z. B. 730–865), **Lapis**-Shabti (1.220–1.440). Über den Figuren Name, Material · Preis, Eigenschaften (+ Feine Hände, + Thoths Hand, − Gun-Shy …).
- **SCHABTI-PROFIL**: Name, „FAIENCE SHABTI · IM ANGEBOT“, JETZT (Zustand), WERTE Stärke/Tempo/Ausdauer/Fähigkeit mit XP (Stärke an Hantelbank, Tempo auf Laufband, Rest wächst mit der Arbeit), EIGENSCHAFTEN, AM BESTEN IN (Pflege 83 % · Schleppen 82 % · Lehm tragen 82 %), Knöpfe KAUFEN 865 / SCHLIESSEN.
- Shabti werden **als Figur getragen** („Shabti · Iti (next) 1/5 · LMB an die Arbeit · Q absetzen · Mausrad nächster · F Profil“) und in Gebäude gesetzt („Polierrad · Noch keine Mannschaft · 2 Plätze · Iti an die Arbeit +121 % (0/2)“).
- Ohne Job laufen sie mit „?“ herum: „Noch kein Job – bau einen Arbeitsposten oder ein Gebäude mit Mannschaft“.

## Spielende (v2 73:50)

Kamerafahrt um die fertige Pyramide, Tafel „THE PYRAMID OF Mud Mountain · PRESTIGE 1,201,230 · Masonry +1,201,230 (23,426 Blöcke · … poliert · … glasiert)“, danach Abflug-Sequenz.

Genauer ausgewertet (Einzelbilder 72:30–75:55, Stand 0.8.7):
- **Schicht fertig:** „LAYER 21 / 26 COMPLETE! · +678 coins for the team · Top builders: Rizzo 121“, „LAYER 23 / 26 COMPLETE! · +314 coins · BRICKS NOW WORTH 9! · Top builders: Rizzo 49“, „LAYER 25 / 26 COMPLETE! · +72 coins · BRICKS NOW WORTH 100!“. Bonus = 0,8 × Ziegel der Schicht × Ziegelwert.
- **Schlussstein:** Feed „The capstone waits — everyone to the summit!“, Kasten „TO THE SUMMIT · 1 / 1“ mit Spielernamen; Tooltip „Crown the pyramid“; Dialog „Name your pyramid · Everyone will see it. Forever. Choose wisely.“ mit Namensfeld (Vorschläge „The Leaning Tower of Giza“, „The Great Pyramid of Rizzo“), ROLL, „Not yet“, „CROWN IT!“. Erfolg „Capstone – Crown the finished pyramid“.
- **Prestige-Tafel** („[Space] faster“): Masonry +1,201,230 (23,426 blocks · 2,602 polished · 18,882 glazed), Gold in the Walls +484,800 (1,616 golden bricks, shining in the sun), Dressed Rings ×24 +114,240, Gilded Cap +7,500 (A golden capstone, as tradition demands), Hieroglyph Gallery +559,686 (2,010 carvings · average quality 93), Frieze Master +7,500 (30 frieze bricks in a row on layer 6 – früher als „20“ verlesen, scharf abgelesen v2 1:14:04, `build\video_frames\fries\v2_1_14_04.png`), Chief Architect +2,500 (… bricks laid by hand. Their back hurts.), Midas +2,500, The Scribe +2,000 (best carving on the pyramid: quality 100), Mudslinger +1,500, Middle Manager +1,500 (Hired 23 Shabti. Delegated everything.), Bazaar Tycoon +1,000, Trolley Captain +1,000; Hand-Made ×1.15 (90 % laid by hand. Artisanal.), Brisk Dynasty ×1.25 (Built in 9h 11m). Summe 2,386,956 × 1,15 × 1,25 = 3,431,249.
- **Frieze Master genauer (Auswertung 0.9.20):** Kasten „Frieze Master · +7,500 · 30 frieze bricks in a row on layer 6“, kein Symbol [V v2 1:14:03–1:14:04]. Dabei leuchtet auf der Pyramide ein weißes Band: ein kurzes Stück und ein langes, das am Schichtrand um die Ecke biegt; dazwischen hängt das Seil des Aufzugs davor [B] → die Reihe läuft am Außenring und darf um Ecken biegen [A aus dem Bild]. Geschnitzte Ziegel sind auf der Pyramide orange mit Glyphen und bilden lange Bänder [B v2 1:03:59, 1:14:10–1:14:20]; dass „frieze brick“ = geschnitzter Ziegel ist, ist [A]. Schicht 6 hat 1.681 Ziegel (41×41) [V v2 1:01:20]. Kein Feed-Text, Tooltip oder Erfolg dazu gefunden. Schreiberbank im Original: Auch goldene Ziegel lassen sich schnitzen („GOLDEN BRICK · worth x30 — carved x0.7 = x22“, „Carve the Ankh“, „Scribe's hand 24 %“) [V v2 0:57:27] – bei uns nur Lehmziegel.
- **Rang-Karte:** „S · Literally Visible From Space · PRESTIGE 3,431,249“, Built in 9h 11m, Bricks 23,426 (1,616 golden), Combos 4, Carvings 2,010, Crowned by, Crowned on 14 Nov 2026, THE CREW, „#59 in the world · #650 fastest“, „[F10] Save card“.
- **Danach:** „THE GREAT PYRAMID IS COMPLETE!“; Feed „The Mothership starts beaming up the camp — help it!“; Kasten „PACK UP THE CAMP · 329 things left · The Mothership doesn't do mess.“ mit grünen Strahlen; Abflug des Schiffs, Schlusssatz „And that is how they built the pyramids.“; Globus „WHERE DOES IT STAND? · PLACE IT HERE“ mit Weltrangliste (online).

## Förderbänder und Transportieren (v4 1:00:20, v5 1:19:50)

Bauplan-Reiter **Belts / Förderbänder** (5):
- **Reed Belt** (Schilfband): „Drag a line; bricks, clay and molds ride along it.“ · *Drag to lay a line* · 3 each.
- **Belt Ramp**: „Carries a belt up or down one pyramid step.“ · 15 each.
- **Splitter**: „Deals a belt's items out front, left and right.“ · 40 each.
- **Merger**: „Joins up to three belts into one, taking turns.“ · 40 each.
- **Sorter**: „Sends each kind to the exit you choose.“ · 90 each.

**Formen und Bänder (ausgewertet 03.12.2026, Bilder in `build/video_frames/formen_band/`):**
- In keiner gesichteten Szene fährt eine Form auf einem Band. Formen stehen fest am Boden (einzeln oder als Formenregal ×4), Bänder daneben tragen Ziegel [V vG 1:54:39, 2:04:01, 2:05:18, vI 1:29:37, vG 1:27:41, 1:44:08].
- Tooltip Formenregal ×4: „Trocknet · 17 % · Trocknung ×4.5 — Brennofen +300 %, Standventilator +50 % (gestapelt) · eingesammelt von Ziegelkiste · gespeist von Tontrichter · E GEDRÜCKT HALTEN Aufheben · [Maus] Pust darauf“ [V vG 2:04:01]; mit Ton „Ton 1.8 kg / 2.4 kg“ und „2 Take out your clay bucket to pour“ [V vG 2:05:18]. Englisch: „Mold Rack ×4 · Drying · 44 % · Drying ×2.5 — Standing Fan +100 %, Standing Fan +50 % (stacked) · collected by Brick Crate · fed by Clay Hopper“ [V vI 1:29:37].
- Einzelne Form am Boden: „Trocknung ×2 — Standventilator +100 % · eingesammelt von Ziegelkiste · gespeist von Tontrichter“ [V vG 1:54:39]. Ob die Einzelform ein eigener Bauplan ist, ist nicht erkennbar.
- Tontrichter: „Schleudert Ton · 4.5 m · would reach 2 molds“ [V vG 1:58:57].
- Zahnradhand: „Collects ready bricks · 4.5 m around a spot 5.5 m ahead · 7 molds“ [V vI 1:30:24].

Reiter **Transportieren** (8):
- **Königlicher Rollsteig**, 20: „Ein Laufband: Tritt drauf und gleite in Pfeilrichtung davon.“
- **Ziegelkiste**, 44 bei einem Exemplar: „Lagert 40 Ziegel; fertige Formen daneben werfen ihre rein.“
- **Königlicher Wagen**, 101 bei zwei Exemplaren: „Schieb 30 Ziegel mit Stil durch die Gegend. Supermarkt-Technik.“
- **Arbeitsposten**, 300 bei einem Exemplar: „Gib deinen Shabti einen Job: schleppen, schlammen oder bauen – sogar oben auf …“
- **Lehmhaufen**, 100: „Lagert 40 kg Ton; Bänder füllen es und tragen ihn ab.“
- **Lagerhaus**, 420 bei einem Exemplar: „Ein Speicher für 400 Ziegel, den Förderbänder füllen und leeren.“
- **Nil-Kai**, 1.500: Anleger für das Boot des Händlers mit seltener Ware.
- **Zahnradhand**, 1.800: „Eine angetriebene Klaue, die Ziegel aus den Formen vor ihr pflückt.“

Optik: Bänder aus Holzbohlen auf Böcken mit blauer Seitenleiste und Pfeilen, Ziegel fahren in voller Größe darauf; Splitter, Merger und Sorter sind Holzkästen mit roten Pfeilen.

## Bauplan-Seiten „Pyramide“, „Spaß und Chaos“, „Ausruhen & Trainieren“ (v5, ausgewertet für 0.8.9)

Einzelbilder in voller Auflösung: v5 0:25:00, 0:54:06, 2:25:54. Kategorienleiste im Original: Kürzlich, Ton und Formen 9, Transportieren 8, Förderbänder 5, Antrieb 7, Veredeln 5, Gold 4, **Pyramide 6**, Monumente 5, Ausruhen & Trainieren 7–9, **Spaß und Chaos 9**.

**Pyramide** (0:25:00):
| Karte | Preis / frei ab | Kurztext |
|---|---|---|
| Steinrampe | 25 | „Eine Rampe um eine Stufe nach oben. Wagen willkommen!“ – lang: „Ein geneigter Steinweg, eine Stufe hoch, drei Blöcke lang. Lauf oder schieb einen Wagen hinauf und roll vom Absatz auf die nächste Stufe; leg sie im Zickzack, um zu klettern.“ |
| Maurermeißel | 150 | „Schlag einen Ziegel wieder heraus, kostenlos. Der Ziegel ist verloren.“ |
| Gerüstplattform | 40 | „Eine Holzplattform auf einer Pyramidenstufe zum Weiterbauen.“ |
| Breite Gerüstplattform | 70 | „Ein doppelt breites Stufendeck für größere Gebäude.“ |
| Schlittenaufzug | frei ab 800; danach 200 (vS 1:04:49) | „Ein Käfig, der dich und ein Gebäude eine Pyramidenseite hinaufhievt.“ |
| Ziegeltribok | frei ab 1.200 (später 1.400 Münzen) | „Schleudert Ziegelsalven direkt auf die Pyramide.“ |

**Spaß und Chaos** (0:54:06):
| Karte | Preis / frei ab | Kurztext |
|---|---|---|
| Peitsche des Aufsehers | (im Besitz: 3) | „Lass sie über einer Crew knallen: +50 % Arbeit. Übertreib es: Sie protestieren.“ |
| Conga-Trommel | 60 | „Schlag die Trommel, und die Shabti tanzen in einer Polonaise hinter dir her.“ – lang: „Eine Darbuka. Heb sie mit [E] auf und spiel sie mit [LMB]: Shabti in der Nähe lassen alles fallen und tanzen Polonaise hinter dir. Nochmal [LMB], und sie bleiben stehen.“ |
| Bastet, die Tempelkatze | 150 | „Streichel die Katze; ihr Schnurren trocknet Formen in der Nähe schneller.“ |
| Sänfte des Pharaos | 250 | „Vier Shabti tragen dich; lass die Geißel knallen, um sie anzutreiben.“ |
| Horn des Pharaos | 350 | „Ein Stoß: Das ganze Team trocknet und läuft schneller.“ |
| Palmenschleuder | 120 | „Spring rein und lass dich samt Ziegeln auf die Pyramide schleudern.“ |
| Tonkatapult | 700 | „Klatscht Ton auf einen Schwung leerer Formen auf einmal – oder in ein Sieb, da…“ (abgeschnitten) |
| Ziegeltribok | 1.400 | „Schleudert Ziegelsalven direkt auf die Pyramide.“ |
| Taubenschlag | frei ab 3.000 (Preis 2.800) | „Tauben fliegen Ziegel einzeln auf die Pyramide.“ |

**Ausruhen & Trainieren** (2:25:54, Preise mit Mehrfachkäufen):
| Karte | Preis | Kurztext |
|---|---|---|
| Laufband | 60 | „Halt mit dem rasenden Band mit, um Tempo zu trainieren: Lauf schneller (oh…“ |
| Hantelbank | 50 | „Heb im Takt der Nadel, um Stärke zu trainieren: Du trägst mehr (ohne Limit).“ |
| Sonnensegel | 60 | „Schatten auf vier Pfosten: Stell dich drunter und kühl dich ab.“ |
| Wasserkrug | 90 | „Tipp [E] für einen kühlen Schluck: Die Hitze ist sofort weg.“ (im Nachbau auf Wunsch −20 % alle 2 Min.) |
| Mittagsherd | 150 | „Getränke brauen, Crew bedienen. Jedes Glas ist ein Segen.“ – lang: „Eine Feuerstelle mit doppelter türkischer Teekanne. Tipp [E], um aus zwei Zutaten ein Getränk zu brauen, und bring das Tablett herum: Jedes Glas ist ein Segen (mit Nebenwirkung).“ |
| Garderobe | 150 | „Probier deine Schuhe und Handschuhe an einem Bronzespiegel an.“ |
| Schilfliege | 140 | „Hinlegen, Himmel schauen, schnell abkühlen. Zzz.“ |

Außerdem: Der Königliche Wagen heißt in v5 „Königlicher Wagen“ („Schieb 30 Ziegel mit Stil durch die Gegend“, „Ziegel 12 / 30“, Taste „Glocke“); in v2 (ältere Version) „Royal Trolley“ mit 90 Ziegeln.
Shabti-Eigenschaften aus dem Profil (v5 0:24:12, 1:09:18, Texte nur teilweise lesbar): „… am Siebtablett und an der Wiegenschaukel; trägt weniger Schlamm“, „… an der Wiegenschaukel 20 % mehr Goldsplitter“, „… betreut das Wasserrad 15 % schneller“.

## Gerüstplattformen und Schlittenaufzug (ausgewertet für 0.9.4)

Kürzel vS = Video `s9tnORyvLQc`. Einzelbilder in `build/video_frames/treffer/` (nicht im Git).

- **Bauplan-Seite „Pyramide“** (vS 1:04:49, 14.152 Ziegel): Steinrampe 25, Maurermeißel 150, Gerüstplattform 40, Breite Gerüstplattform 70, Schlittenaufzug **200**, Ziegeltribok 1.400 [V].
- **Gerüstplattform:** vS 1:04:14 „… hat Gerüstplattform gebaut (-40)“, danach zeigt die Leiste **43** [V]; vS 1:04:18 „abgebaut (+40)“ direkt nach dem Bau (volle Erstattung) [V]. Vorschau setzt an der Außenkante einer Stufe an und ragt über die tiefere Stufe [B].
- **Breite Gerüstplattform:** vS 1:19:01 „gebaut (-140)“, danach **151** [V]; vS 1:21:39 „abgebaut (+75)“ [V]; vS 1:22:10 Tooltip „Q GEDRÜCKT HALTEN Abreißen +151 · E GEDRÜCKT HALTEN Verschieben“ [V]. vS 1:20:34 Seitenansicht: Deck auf Höhe der Stufenoberkante, ragt über die Kante, Holzpfosten mit Schrägstreben bis auf die tiefere Stufe [B]. vS 1:16:05: Schilfband-Feld auf dem Deck, Ziegelstapel darauf [B].
- v5 3:02:23: Ziegeltribok auf einem Deck an Schicht 20 [V Tooltip „Salvenreichweite · 63 m · Abreißen +980“]. v5 3:03:11: zwei Shabti, ein Spieler und Ziegel auf einem breiten Deck; Hinweis „… lässt sich nicht verschieben: Jemand steht darauf“ [V]. v5 3:05:50/3:06:00: „Räume zuerst die Plattform frei“ [V]. v5 3:05:40: Decks als Kranz um Schicht 20–22 [B].
- v5 3:06:30–3:07:14: Das Team reißt alle breiten Plattformen ab. Erstattungen [V]: +38, +88, +103, +111, +163, +443, +479, +603, +652, +821, +887, +1.034, +1.117. **Alle 14 Werte (mit +75 aus vS) passen genau zu Preis = round(70 · 1,08ⁿ), Erstattung = Preis ÷ 2 (abgerundet)**, n = Zahl der vorher gebauten Plattformen (bis n = 45). Auch 40 → 43 passt zu ×1,08.
- Kein Preisaufschlag fürs Bauen auf der Pyramide: Förderbandrampe (15) und Schilfband (3) kosten auf Schicht 19–22 dasselbe wie am Boden [V].
- Größe [B], unsicher: breites Deck etwa 2 Felder tief und 3–4 lang.
- **Schlittenaufzug:** Nur die Karte (vS 1:04:49) ist zu sehen. Bau, Aussehen und Fahrt kommen in keinem der durchgesehenen Abschnitte vor.
- Durchgesehen (Bögen alle 18 s): v2 komplett, v5 0:00–0:30 und 1:21–3:22, vS 0:41–1:24, vI (`_IeH21HMqcY`) 0:00–0:11, 0:35–0:47, 1:10–1:53, vG (`GVfMKFmRMow`) 1:53–2:19, v3 0:44–0:56. Nicht durchgesehen: v5 0:30–1:21, vS 0:00–0:41, vI 0:11–0:35 und 0:47–1:10, vG 0:00–1:53, v3 0:00–0:44.

## Ziegelgröße (ausgewertet für 0.9.5)
- **Loser Ziegel** (fallen gelassen, geworfen): passt genau in eine Ziegelform (v3 11:44) und ist etwa halb so breit wie ein Pyramidenfeld (v3 6:14, Ziegel in der Hand vor dem gelb markierten Feld) [B]. Nachbau: 1,15 m Kante (Feld 2,5 m, Forminneres 1,1 m).
- **Ziegel in der Hand** (Ego-Sicht): ein Ziegel zwischen beiden Händen, rechts unter der Bildmitte, etwa 54–73 % der Bildbreite, Oberkante bei etwa 2/3 der Bildhöhe (v3 3:40, 3:45, 6:14 mit 1/4) [B].
- **Mehrere Ziegel** stehen als Säule übereinander an derselben Stelle. Bei 6/6 und 7/7 reicht sie bis zum oberen Bildrand (v3 zwischen 6:50 und 11:00, Kontaktbogen `build/video_frames/ziegel/hand_sheet.jpg`) [B].

## Gebäude aufheben und verschieben (ausgewertet für 0.9.5)
Einzelbilder in `build/video_frames/treffer2/` (nicht im Git).
- **Auslöser:** E gedrückt halten; Tooltip „E GEDRÜCKT HALTEN Aufheben“ [V]. Das geht auch mit Händen oder Lehmschale in der Hand, nicht nur mit dem Hammer [V] (v5 0:21:31, v3 20:10).
- **Haltezeit:** Fortschrittsring am Fadenkreuz („Picking up …“). Das Halten dauert unter 1 s (Ring bei v5 0:21:29,7, Gebäude bei 0:21:29,95 getragen) [B].
- **Beim Tragen:**
  - Werkzeugplatz 1 zeigt das Gebäude [V].
  - Gegenstandsleiste: „Trägt · Standventilator – LMB setzen · R drehen · Q gedrückt halten einpacken“ [V] (v5 0:21:30, v2 1:06:30).
  - Das Modell hängt verkleinert in den Händen vor der Kamera [V] (Lager v2 1:06:30; Ventilator, Ziegelform, Formenregal v5 0:26:07, vS 0:16:44). Nachgeprüft 03.12.2026: Das Bild v5 0:26:07 zeigt einen Ventilator und Formen am Boden, keine getragene Ziegelform – „Ziegelform in den Händen“ ist damit nicht belegt.
  - Am Ziel steht ein Geistermodell in voller Größe: grün = frei, rot = blockiert [V]. Der Tooltip nennt den Grund („Da ist etwas im Weg“) [V].
- **Einpacken:** Q halten beim Tragen gibt denselben Betrag wie Abreißen (+24 beim Ventilator) [V] (v5 0:26:07).
- **Absetzen:** LMB. Danach hat man sofort wieder leere Hände [V] (v5 0:21:31).
- **Laufen:** frei über die Pyramidenstufen [V] (v2 1:04–1:06). Ob man beim Tragen klettern kann, ist nicht belegt.
- **Gefülltes Lager** lässt sich aufheben, der Inhalt bleibt (950/2500 → danach 927/2500) [V/B] (v2 1:06:29). Eine Meldung „erst leeren“ gibt es nirgends.
- **Blockade-Hinweis:** Gebäude, die Ziegelplätze einer Schicht blockieren, werden rot gefärbt. Dazu kommt eine HUD-Meldung („… blockiert 2 Ziegel auf Schicht 13 – E halten, um es zu verschieben“) [V] (v2 1:07:26, 1:11:52, 1:12:09). Den Text formulieren wir selbst.
- Auch Arbeitsposten und Fahrzeuge sind aufhebbar [V] (v5 0:42:41, klein).
- **Schlittenaufzug, zweite Suche (0.9.5):** wieder nicht gefunden. Durchgesehen: v5_ts 03–08 (0:20–1:22), vS_ts 02–03 (0:10–0:31), vI_ts 06 (0:58–1:10), vG_ts 11 (1:43–1:53), v2_ts 06–08 (0:50–1:15). In den noch offenen Abschnitten ist die Pyramide meist erst 1–3 Schichten hoch [B]. Der Nachbau („Schrägaufzug“) nutzt deshalb [A]-Werte.

## Sänfte des Pharaos und Mittagsherd (ausgewertet nach 0.9.6)

Ausgewertet von einem Hilfsagenten. Einzelbilder liegen in `build/video_frames/treffer3/` (nicht im Git). Selbst nachgeprüft habe ich nur die Sänften-Karten vI 0:12:29 und 0:19:07, die übrigen Angaben stammen aus dem Bericht des Agenten.

**Sänfte des Pharaos** (Reiter „Spaß und Chaos“):
- Karte [V]: „Four Shabti carry you; crack the flail to hurry them.“ Bild: Tragsessel mit Baldachin auf zwei Tragstangen (vI 0:12:29).
- Frei ab **400 Ziegeln** [V] (vI 0:12:29), Preis **250** [V] (vI 0:19:07, v5 0:54:18). Folgepreis unbekannt: In keinem Video besitzt jemand eine Sänfte.
- **Nicht belegt:** Bau, Benutzung, Aussehen in der Welt, Tasten, Tooltip, Tempo, ob echte Shabti aus der Crew gebraucht werden, Wirkung der Geißel. Die Sänfte wird in keinem der sechs Videos gebaut (durchgesehen über die 18-s-Bögen aller Videos, dichter v3 und v5 bis 3:12).
- Nebenbefund **Horn des Pharaos**: frei ab **500 Ziegeln** [V] (vI 0:12:29, „Unlocks at 500 br…“, Zahl lesbar). Bei uns bisher `unlock: 0`, Korrektur in 0.9.7. Preis 350 bestätigt (vI 0:19:07).
- Nebenbefund Conga-Trommel: In vI kostet sie 75 („Owned 1“ bei 0:19:07, bei 0:12:29 ohne Besitzanzeige ebenfalls 75), in v5 60. Vermutlich eine andere Spielversion [A]. Bleibt bei 60.

**Mittagsherd** (Reiter „Ausruhen & Trainieren“, 150) – v2 0:55:46–0:56:50:
- Lange Karte [V] (v2 0:55:49): „Tap [E] to brew from the team pantry: two ingredients make a drink (water is free). Blow on the fire with [RMB] to brew faster. A tray of glasses comes out – carry it round and serve the crew. Every drink is a blessing for whoever drinks it (and a side effect).“
- Aussehen [B]: Lehmziegelblock mit Feuerloch vorn, darauf eine zweistöckige Kanne. Daneben ein Holztisch mit Gläsern, Tuch und Datteln.
- **Menü** [V] (0:55:56):
  - Vorratsliste: Flusswasser „free“, Datteln, Teeblätter und gelber Sirup verfügbar. Gerste, Ziegenmilch, Zwiebeln & Rettich und Honig grau mit Vermerk „Trader“, also beim Händler zu kaufen.
  - Zwei Felder „Empty + Empty“ und ein Knopf zum Brauen.
  - Rezeptliste: ein bekanntes Rezept (Wasser + Teeblätter → „No fainting · placing +15 %“), fünf unbekannte „???“. Alles andere ergibt einen „Mystery Sludge“ mit unklarer Wirkung („Something… maybe“).
- **Gieß-Minispiel** [V] (0:56:04–0:56:11):
  - [LMB] gießt Zutat 1, [RMB] Zutat 2, [Leertaste] beendet.
  - Ziel: bis zur Linie füllen und die Farbe eines Musterglases treffen. Anzeige „Colour 0 % · Fill 96 %“.
  - Ergebnis ist eine Güte mit Prozentwert: „Watery – 39 %“, später auch „Fine“.
- **Brauen** [V] (0:56:13–0:56:22):
  - Tooltip mit Fortschritt in %, Güte und Hitze in %. Ohne Hitze steht da „braucht Hitze – ins Feuer pusten“.
  - Maustaste: pusten (Hitze 18 % → 100 %). E: brauen, E halten: aufheben.
  - Mit Pusten fertig nach etwa 8–10 s [B]. Danach muss zuerst das Tablett genommen werden.
- **Tablett** [V] (0:56:24–0:56:32):
  - 4 Gläser. Tooltip: Getränk, Güte, Wirkung, Maustaste zum Trinken („4 left“), E halten zum Aufheben.
  - Nach zwei Gläsern: „Your belly is full“ [V].
- **Wirkungen** in der Segensleiste [V] (0:56:24–0:56:50). Die Namen der Getränke sind Originalnamen und werden nicht übernommen:
  - Getränk A: kühlt sofort, Hitze ×0,5, Dauer 2:46 (Watery) bzw. 2:44 (Fine).
  - Getränk B: Sprung +35 %, Laufen +10 %, 1:46 (Fine).
  - Getränk C (Teerezept): kein Ohnmächtigwerden, Setzen +15 %.
  - Nebenwirkung „Trippelschritte“: rot, 0:37 (Watery).
  - Welche Zutaten welches Getränk ergeben, ist nicht belegt [A].
- **Kiste mit Brause** beim Händler [V] (vI 0:47:31–0:48:09):
  - Rubrik „Provisions“, wird am Kai abgestellt, 250.
  - 6 Flaschen, „+25 % Tempo mit Ziegeln, Schöpfen +25 %“, Nebenwirkung Rülpsen.
  - Einen Freund anschauen und bedienen, [R] selbst trinken.
  - Tooltip beim Tragen [V vI 0:47:40, Bild `treffer3\vI_0_47_40-08_kolakiste.jpg`]: Name, „6 bottles of …“, Wirkung, „Look at a friend to serve“, „E Put the tray down“, „R Drink one yourself“. Am Boden: „Drink a … (6 left)“ mit Maustaste, „E HOLD Pick up tea tray“. Die Kiste heißt in den Tasten also auch „tray“. Mit welcher Taste man den Freund bedient, ist nicht zu sehen (bei uns Linksklick [A]).
- Nicht belegt: die übrigen fünf Rezepte, Preise der Händler-Zutaten, ob Shabti aus dem Tablett trinken (laut Kartentext „serve the crew“ wohl ja [A]).

## Veredeln- und Gold-Upgrades, goldener Ziegel in der Form (ausgewertet nach 0.9.7)

Ausgewertet von einem Hilfsagenten. Die Bilder liegen in `build/video_frames/treffer4/` (nicht im Git). Die Zeiten hat der Agent an Einzelbildern in voller Auflösung geprüft. Die Zitate unten dienen nur als Beleg, im Spiel stehen eigene Texte. Alle Upgrade-Menüs haben denselben Aufbau wie beim Polierrad: „Name · LEVEL x/y · bezahlt aus der Teamkasse“, jeder Wert steigt für sich auf, mit Crew-Zeile.

**Druckerpresse** (v5 1:42:30 Karte, v2 0:58:22–0:58:30 Tooltip und Menü):
- Bauen 4.000 [V]. Laut Karte bringt sie „85 bis 100 % Qualität“ und prägt alle 10 s einen Ziegel bei 16 rpm [V].
- Fächer: „In-tray 12 / 12“, „Out-tray 1 / 12 carved“, also je 12 [V]. Bei 32 rpm doppeltes Tempo [V]. Belastung: 384 bei 32 rpm, also 12 je rpm [V].
- Menü mit 5 Stufen insgesamt und zwei Werten [V]:
  - **Speed:** ×1 → ×1,5 für 2.500, dann ×1,5 → ×2,2 für 8.000, danach Höchststufe.
  - **Stamp plate** („lowest quality its plate cuts, best is always 100 %“): 85 % → 90 % für 2.000. Die dritte Stufe ist nicht gesehen [A 95 % für 6.000].
- Keine Crew [V], es gibt nur die zwei Werte.

**Glasurofen** (v5 1:42:30 Karte, v5 1:55:30–1:55:31 Tooltip und Menü):
- Bauen 2.800 [V]. Tooltip: „Poliert 20 / 20 → glasiert 0 / 60“, „Alle 3.0 s ein Ziegel“ [V]. Eingang 20, Ausgang 60 [V], unser Verhältnis Ausgang = 3 × Eingang ist [A].
- Menü mit 8 Stufen insgesamt [V]:
  - **Glasurzeit** (4 Stufen): 3 s → 2 s für 2.000 [V]. Die weiteren Stufen sind [A]: 1,5 s für 5.000, 1 s für 10.000.
  - **Charge** (4 Stufen): 20 → 30 Ziegel für 1.500 [V]. Weiter [A]: 45 für 3.500, 60 für 7.000.
  - **Mannschaft** (2 Stufen): 2 → 3 Plätze für 4.000 [V]. Crew-Text wie beim Polierrad „×1, +0,6, +0,4, …“ [V]. Was die Crew bewirkt, ist nicht abgelesen. Bei uns [A]: Sie beschleunigt das Brennen um den Crew-Bonus, der Ofen läuft aber auch ohne Crew.

**Siebschale** (vI 1:13:11–1:13:13 englisch, v5 1:47:41 deutscher Tooltip):
- Menü mit 12 Stufen und fünf Werten [V]:
  - **Waschtempo** (4 Stufen): ×1 → ×1,25 für 400.
  - **Gold je kg** (4 Stufen): 4,0 → 4,6 Splitter/kg für 600.
  - **Tonbehälter** (3 Stufen): 6 → 12 kg für 200.
  - **Schale** (3 Stufen): 60 → 120 Splitter für 150.
  - **Mannschaft** (2 Stufen): 1 → 2 Plätze für 1.500.
- Höhere Stufen sind nicht gesehen. Bei uns [A]: Waschtempo ×1,5 / ×2 für 1.200 / 3.000, Gold je kg 5,2 / 5,8 für 1.800 / 4.000, Tonbehälter 24 kg für 600, Schale 250 für 450.
- Grundwert 4,0 Splitter/kg [V], bisher bei uns 3,0 [A].

**Wiegesieb** (v5 2:17:14–2:17:21):
- Menü mit 12 Stufen [V]:
  - **Schaukeltempo** (4 Stufen): ×1 → ×1,5 für 2.000, dann ×1,5 → ×2 für 6.000. Stufe 4 ist [A]: ×2,5 für 12.000.
  - **Gold pro kg** (3 Stufen): Stufe 2 = 3,4, dann 3,4 → 3,8 für 6.000 als Höchststufe [V]. Stufe 1 ist [A] 3,0, der Preis 1 → 2 ist [A] 2.000.
  - **Tonbehälter** (3 Stufen): 12 → 24 kg für 500 [V]. Stufe 3 ist [A] 48 kg für 1.500.
  - **Schale** (3 Stufen): 120 → 250 für 400 [V]. Stufe 3 ist [A] 500 für 1.200.
  - **Mannschaft**: 2 → 3 Plätze für 3.000, bis zu 4 Plätze [V]. Der Preis 3 → 4 ist [A] 6.000.
- Beschreibung „Wie schnell seine Shabti die Wiege schaukeln“ [V]: Das Wiegesieb hat eine Crew, die es schaukelt. Bei uns [A]: Die Crew wirkt wie beim Polierrad zusätzlich zur Welle.

**Goldener Ziegel in der Form** (v5 2:01:31–2:01:35):
- Meldung „Eine Kiste hat einen GOLDENEN Ziegel gefangen! (×30 beim Setzen)“ [V]. Tooltip an der Form: „A GOLDEN brick!“, Linksklick „Grab the GOLDEN brick! (×30 when placed)“ [V].
- Eine Form leuchtet golden, mit Lichtstrahl und Funken [B]. Das Ereignis passiert beim Trocknen in den Formen [B].
- Wie oft es vorkommt, ist nicht ablesbar. Bei uns [A]: 1 von 400 fertig getrockneten Ziegeln wird golden.

**Gold auf Bändern** (v5 1:47:41): Laut Hilfetext fahren Goldsplitter auf Bändern und füllen eine Goldtruhe [V]. Wie die Splitter auf dem Band aussehen, ist nicht sicher erkennbar [B]. Seit 0.9.47 umgesetzt: ein Bandstück = 1 Splitter, kleiner goldener Würfel [A].

**Auswertung v2/v3/vS (06.12.2026, nur Ausschnitte: v2 0:10–0:11 und 0:56–1:01, v3 0:29:50–0:30:30, vS 1:01:30–1:02:30):**
- Auf Bändern fahren ganze Ziegel jeder Art, auch geschnitzte (v2 0:57:08, v3 0:30:26) [V]. Formen, Shabti, Ton oder Splitter auf Bändern dort nicht zu sehen.
- Bandende ohne Abnehmer hat einen eigenen Hinweis („nothing takes the bricks“ sinngemäß) und Ziegel lassen sich dort von Hand aufheben (v3 0:30:26) [V]. Seit 0.9.48 umgesetzt (Sackgassen-Hinweis im Band-Tooltip; Aufheben mit E gab es schon).
- Schreiberbank-Eingangsfach „0 / 6“, „4 Ziegel einlegen (4/6)“ (v2 0:57:10) [V] – bestätigt 0.9.45.
- Goldziegel im Schnitz-Minispiel: x30, geschnitzt x0,5 → x15 (v2 0:57:14) [V].
- Shabti-Schnitzdauer: nichts gefunden. „Afraid of Heights“: nur der Name als Nachteil am Markt-Shabti (v3 0:30:08) [V], Wirkung unbekannt – nicht umgesetzt. Bessere Fundorte vermutlich v5 und vI.
- Nachprüfung v5/vI (06.12.2026): wieder nichts zu Schnitzdauer und „Afraid of Heights“. Shabti schnitzt Goldziegel an der Bank, Tooltip ohne Dauer (vI 0:44:49) [V]. „Afraid of Heights“ als Nachteil auch bei Seneb, Ton 415 (v5 0:30:42) [V]. Zeitstempel korrigiert: bei vI 1:11:30 und 1:24:12 sind keine Profile zu sehen; Ox-Shoulders/Work-Song Leader stehen bei vI 1:04:10–1:04:20. Noch nicht durchgesehen: v5 nach 1:48:00 (Bank-Bedienung, Dauer stoppbar), vI 0:47–1:03 und 1:16–1:24.

**Auswertung ungesehener Abschnitte (06.12.2026, 0.9.50, Raster 20 s; Bericht `build/video_frames/0950/BERICHT_0950.md`):**
- Formen auf Bändern: kein Bild. Kartentexte: Tontrichter füllt auch Formen, die auf einem Band vorbeifahren, und lädt sonst ein Katapult (v5 0:13:28, Wort verdeckt) [V]; Zahnradhand „7 molds · 4.5 m … alle 1.8 s“ (vI 1:30:24) [V]; Ziegelkiste „3 m · 12 Formen“ (v5 0:31:44) [V].
- Baupreise bestätigt: Lehmhaufen 120 bei 1 im Besitz, Wagen 78 (1), Arbeitsposten 250, Ziegelkiste 40, Lagerhaus 300 (v5 0:23:36); Ventilator 48 (2), Formenregal 82 (v5 0:13:28) [V]. Dritter Kauf von Tontrichter/Lagerhaus nicht gesehen.
- Nil-Schlammrad Level 1/11: Lehmleistung ×1 → ×1,6 für 500, Trog 12 → 24 kg für 400, Gussweite 3,5 → 4,5 m für 300, Wurfintervall 0,6 → 0,4 s für 600 (v5 1:02:17) [V].
- Glasurofen Level 1/8: 3 → 2 s für 2.000, Charge 20 → 30 für 1.500, Mannschaft 2 → 3 Plätze für 4.000, Gewichte „x1, +0.6, +0.4, +0.3“ (vI 1:25:20) [V].
- Sarı-Kola-Restzeit direkt nach dem Trinken 3:14, dann sekündlich fallend (vI 0:47:57) [B] → Dauer ≈ 3:15. Später 2:33 (vI 0:48:17) und 1:35 (0:48:40) – Uhr fällt schneller als die Videozeit, vermutlich Schnitt.
- Nichts gefunden: Händlerkarten Zwiebeln/Rettich und Honig, Shabti trinken aus Tablett/Kiste, Stufe 2+ von Druckerpresse/Glasurofen/Tonschöpfer.

**Auswertung vG komplett, vS 0:31–1:02, v3 0:20–0:56 (06.12.2026, 0.9.51; Bericht `build/video_frames/0951/BERICHT_0951.md`):**
- Polierrad LEVEL 1/8 (vG 1:44:50) [V]: Polierzeit „2 s/brick → 1.4 s/brick“ für 600; Behälter ×1 → ×2 für 300; Mannschaft 2 → 3 Plätze für 2.500; Crew bis 4. (Cfg hatte 1.200/600 als [A], korrigiert in 0.9.51.)
- Ziegeltribok LEVEL 1/9 (vS 0:48:04) [V]: Kapazität ×1 → ×1,5 für 1.000; Salve ×1 → ×1,5 für 600; Schützen 2 → 3 für 2.000; Reichweite ×1 → ×1,3 für 3.000; Crew bis 4. Stufe 2 → 3 nicht gesehen, bei uns [A].
- Bauplankarte Schilfband (vG 1:30:30) [V]: „Zieh eine Linie; Ziegel, Ton und Formen fahren darauf.“ – Ton und Formen auf Bändern sind als Kartentext belegt, im Bild nicht gesehen (offen).
- Sortierer-Fenster (vG 1:42:20) [V]: Filterliste Lehmziegel, Polierte, Glasierte, Goldene Ziegel, Ton, Goldplättchen, „Alles andere“, Geschlossen; Ausgänge GERADEAUS/LINKS/RECHTS; „Jeder Ausgang nimmt alles: Der Sortierer verteilt der Reihe nach, wie ein Teiler“. Preise vG 1:30:30/1:42:30: Teiler je 40, Zusammenführer je 40, Sortierer je 90 (Schilfband 3, Rampe 15 bekannt).
- Lehmhaufen-Tooltip (vG 0:58:40) [V]: gespeist von Förderbändern, Schlammrad-Rinne oder Shabti auf Schlamm; „Ton 0 / 40 kg“.
- Glasierter Ziegel 5 Münzen (vS 0:47:58 „1 glasiert 1/7 = 5 Münzen“; vS 0:57:30 „4 glasiert = 20“) [V]; poliert 2 je Stück bekannt.
- Schreiberbank-Abriss +450 bei Baupreis 900 (vG 1:30:34) [V] – bestätigt halbe Erstattung.
- Bestätigungen: Bauplan „Ton und Formen“ mit Nil-Schlammrad 781 = 500 × 1,25² (vG 1:57:20); Veredeln-Seite Polierstein 80, Polierrad 1.215 bei 1 im Besitz, Schreiberbank 900 (vG 1:30:44).
- Kein Befund: Stufe 2+ eines Schlammrad-, Band- oder Maschinenfensters; neue Händlerkarten (nur bekannter Sun-of-Ra-Besuch vS 0:58:30, Schabti-Markt vS 1:00:30).

**Nachgeholte Fenster (06.12.2026, 0.9.52; Bericht `build/video_frames/0952/BERICHT_0952.md`):** Zeitlesung: Ein Kontaktbogenfeld mit Start S und Schritt T zeigt das Bild bei S + k·T + T/2 (erklärt den „Zeitversatz“ aus 0951).
- Arbeitsposten-Fenster (vG 0:41:01) [V]: LEVEL 1/6; Plätze LEVEL 1/4: 2 → 3 für 250; Arbeitsradius LEVEL 1/3: 14 m → 18 m für 300; JOB Schleppen/Mud/Bauen; Regler „Work Range“ 4 m bis 14 m (Standard = ganzer Radius); Plätze 1/2, +70 %. Bei uns Stufen 2/3/4/5 und 22 m [A].
- Antrieb-Seite (vS 0:31:45) [V], alles gesperrt; die Zahlen sind Freischaltschwellen („bei … Ziegeln“), keine Preise: Welle, Getriebe, Handkurbel 2.500; Tretrad 2.800; Wellenaufsatz 3.000; Tempo-Zahnräder 3.200; Nil-Wasserrad 3.500. Kartentexte: Handkurbel 8 U/min bei 64 Belastung; Tretrad 6–28 rpm bis 560 Stress; Nil-Wasserrad 8 rpm, 256 Stress; Tempo-Zahnräder ×2 Tempo, +8 Kraft.
- Ton und Formen (vG 0:46:20) [V]: Brennofen „bei 800 Ziegeln“, Nil-Schlammrad 1.500, Topfblasebalg 3.600, Tonschöpfer 6.000; Standventilator 44 bei Besitz 1; Formenregal x4 95.
- Transport (vG 0:57:00) [V]: Königlicher Rollsteig 20, Ziegelkiste 48 (Besitz 2), Wagen 60, Arbeitsposten 300 (Besitz 1), Lehmhaufen 120 (Besitz 1), Lagerhaus 300; Nil-Kai/Zahnradhand-Schwelle wegen kleiner Schrift unleserlich.
- Ausruhen & Trainieren (vG 1:41:00) [V]: Laufband 60, Hantelbank 50, Sonnensegel 60, Wasserkrug 90, Mittagsherd 150, Garderobe 150, Schilfliege 140. Förderbänder (vG 0:59:00) und Gold (vG 1:57:40): bestätigt.
- Ziegelbasar (vS 0:35:15, vG 1:40:20, vG 1:56:20, v3 0:35:40) [V]: „Schweißband“ LEVEL 0/5 „Trainings-XP ×2“ 60 = unsere Kupfergewichte Stufe I; Kupfergewichte LEVEL 2/5 „×10“ 1.500 (= Stufe III); Sonnentrocknungs-Wissen II 40 % für 800; Lange Arme III „aus 22 m“ 450; Weite Reichweite I 300; Shabti-Zauber I 600; Geschmierte Rollen I 400; Papyrus-Handfächer 15; Amphore 250; Zusätzliche Hände 300.
- Glasurofen LEVEL 2/8 (vS 1:00:45) [V]: Glasurzeit LEVEL 2/4: 2 s → 1,4 s für 7.000; Charge 20 → 30 für 1.500; Mannschaft 2 → 3 für 4.000; Crew +151 %.
- Siebschale LEVEL 1/12 (v3 0:53:40) [V]: bestätigt die Werte aus 0950 vollständig.
- Nicht gelesen: vG Antrieb-Seite, vS Förderbänder-Seite, Shabti-Profile vG 1:03–1:20 (nachgeholt in 0.9.53, siehe unten).

**Nachgeholte Fenster (06.12.2026, 0.9.53; Bericht `build/video_frames/0953/BERICHT_0953.md`):**
- Antrieb-Seite (vG 1:40:48) [V], 2.961 Ziegel: Welle „je 4“, Getriebe „je 30“, Handkurbel 120, Tretrad 700; Schwellen Wellenaufsatz 3.000, Tempo-Zahnräder 3.200, Nil-Wasserrad 3.500 (bestätigt vS 0:31:45).
- Förderbänder-Seite (vS 0:40:12) [V]: Schilfband 3, Rampe 15, Teiler 40, Zusammenführer 40, Sortierer 90; nichts Neues.
- Transport-Schwellen (vG 0:57:00) [V]: Nil-Kai „bei 2.000 Ziegeln“, Zahnradhand „bei 3.200“ (Balken 813/2.000 und 813/3.200 passen); Karten Rollsteig 20, Ziegelkiste 48, Wagen 60, Arbeitsposten 300, Lehmhaufen 120, Lagerhaus 300. Widerspricht der alten Angabe Nil-Kai 3.000 / Zahnradhand 3.800 (siehe Korrektur oben).
- Shabti-Profile (vG 1:10:25–1:18:05, vS 0:56:47) [V]: XP-Schwelle je Wert 2 = 147, 3 = 174, 4 = 197, 5 = 218, 6 = 237, 7 = 255, 8 = 271, 9 = 287, 10 = 301. Werte Ton 2–6, Faience 4–7, Lapis 6–10 (wenige Proben). Marktpreise Ton 485/1.550, Faience 620/730, Lapis 1.220 (Preis hängt an den Werten). Eigenschaft „Schwerknochig“: „Kurbelt und mahlt 10 % kräftiger“ [V vG 1:14:55]. „Am besten in“ mit Prozenten (z. B. Brennen 114 %). Nach dem Kauf: Feld STIMME, Knopf UMBENENNEN, „Arbeitet am Polierrad 89 %“ [V vG 1:18:05]. Stärke trainiert an der Hantelbank, Tempo auf dem Laufband, Ausdauer/Fähigkeit wächst mit der Arbeit.
- Offen: Profilfenster vG 1:03–1:10 und 1:19–1:20 (Raster 10 s, kurze Fenster könnten fehlen); die vS-Seite für „Nil-Kai 3.000 / Zahnradhand 3.800“ wurde nie gefunden.

**Nicht durchgesehen (laut Bericht 0951; teils in 0952 nachgeholt, siehe oben):** Arbeitsposten-Fenster vG ~0:41, Baupläne-Seiten Antrieb/Gold/Transport vG, Ziegelbasar vG (1:40, 1:56) / vS (0:35) / v3 (0:30–0:50), Schabti-Profile vG 1:03–1:20, Glasurofen-Fenster vS ~1:00:30, Förderbänder-Seite vS, Siebschale v3 ~0:53:20, Antrieb-Seite vS 0:31:30; vS 0:00–0:31 und 1:02–1:24, v3 0:00–0:20 nicht erneut gesichtet. Fenster unter 40 s Öffnungsdauer können fehlen.

## Händler am Nil-Kai, Mittagsherd-Rezepte, Shabti-Eigenschaften (ausgewertet nach 0.9.8)
Agent `video-auswertung` (Sonnet), alle 6 Videos im 6-s-Raster per OCR, Treffer im Einzelbild nachgelesen, rund um Händlerankünfte 2–4 s. Zeitstempel ±3 s. Belegbilder: `build\video_frames\treffer5\belege\` (Name = Kürzel_h_mm_ss). Zitate nur als Beleg, nicht ins Spiel übernehmen.

### Händlerbesuch allgemein [V]
- Karte: Kopf „Nilhändler · <Name>“ mit Abfahrt-Countdown, drei Karten je Besuch, je Annehmen/Verwerfen. Fußtext: Preise ändern sich bei jedem Besuch, Waren per Band oder von Hand zum Kai, „Das Boot wartet nicht!“.
- Ablauf-Meldungen: Boot fährt den Nil hinauf → legt an („… min to trade!“, etwa 4:00) → „legt in 30 s ab – letzte Geschäfte!“ → fährt weiter.
- Kai: Bauplan 1.500 [V vI 0:46:42], nur ein Kai pro Welt [V]. Tooltip ohne Boot: „kommt in etwa 2 Minuten wieder“ [V vI 0:46:48, v5 2:26:20].
- Preise steigen mit dem Fortschritt: Sarı-Kola-Kiste 250 (vI 0:47) gegenüber 1.250 (v5 2:58) [B].
- Kartenarten: Team-Segen (10 Min.), Proviant (auf dem Kai), Mittagsherd-Zutat (Freischaltung), Handschuhe fürs Team, Team-Upgrade für alle, Bauplan fürs Team, Schuhwerk fürs Team [V].

### Alle gefundenen Karten
| Video/Zeit | Händler, Kasse | Karte (Original) | Art | Wirkung [V] | Preis [V] |
|---|---|---|---|---|---|
| vI 0:47:24 | Old Sennefer, 863 | Thoth's Wisdom | Segen 10 Min. | Shabti lernen doppelt so schnell | 450 |
| | | Swift Current | Segen 10 Min. | Bänder +25 % | 150 + 115 Lehmziegel |
| | | Crate of Sarı Kola | Proviant | 6 Flaschen auf dem Kai: mit Ziegeln schneller laufen +25 %, Schöpfen +25 %, rülpsen; Freunde bedienen, Tablett abstellen, selbst trinken (Tooltip vI 0:47:42) | 250 |
| v2 0:55:24 | Auntie Meritamun, 14,3K, Abfahrt 3:25 | Linen Wraps | Handschuhe | 2 Ziegel pro Klick (Ziel + nächster freier) | 400 + 40 kg Ton + 125 Lehmziegel |
| | | Yellow Syrup | Herd-Zutat | dauerhaft frei, geht nie aus | 2.700 (gewählt, Kasse danach 11,5K [B]) |
| | | Weights of Montu | Team-Upgrade | Trainingsgerät +1 für alle (Stufe 3 → 4 von 5) | 700 + 600 Lehmziegel |
| vS 0:58:47 | Kapitän Chaemwese, 613, Abfahrt 0:17 | Sun of Ra | Segen 10 Min. | Glasuröfen +25 %, Schmelztiegel 30 % heißer | 180 + 20 Lehmziegel + 25 Goldplättchen (angenommen) |
| | | Gerste | Herd-Zutat | dauerhaft frei | 1.450 (Kasse 613, 877 fehlen) |
| | | Schilfläufer | Schuhwerk | 5 % schneller laufen | 1.500 |
| v5 2:28:24 | Händlerin Tiye, 5.102, Abfahrt 3:49 | Vergoldete Handschuhe | Handschuhe, selten | 4 Ziegel pro Klick | 2.400 + 50 Goldplättchen + 75 glasierte |
| | | Ras Almanach | Team-Upgrade | Sonnentrocknung +1 (Stufe 1 → 2 von 5) | 3.200 |
| | | Sonnenobelisk | Bauplan | Formen im Umkreis 7 m trocknen 60 % schneller | 1.850 + 15 goldene + 75 kg Ton |
| v5 2:58:12 | Kapitän Ahmose, 4.214, Abfahrt 3:51 | Kiste Sarı Kola | Proviant | wie oben | 1.250 |
| | | Ziegenmilch | Herd-Zutat | dauerhaft frei | 3.600 |
| | | Vergoldete Handschuhe | Handschuhe | 4 Ziegel pro Klick | 5.500 + 25 goldene Ziegel |

- Besuche ohne geöffnete Karte [B]: vI 0:57, 1:01, 1:09, 1:13, 1:29, 1:40; v2 0:58:30–1:01:30; v5 2:44, 3:13; vS 0:01, 1:09 (Endsequenz). v3 und vG: kein Boot.
- **Nicht gefunden:** Karten für Zwiebeln und Rettich sowie Honig.

### Mittagsherd [V v2 0:55:54–0:56:42]
- Vorrat 8 Felder: Wasser (frei), Datteln, Teeblätter, Gerste, Ziegenmilch, Zwiebeln und Rettich, Honig (alle vier „Händler“), Sirup (nach dem Kauf ohne Händler-Vermerk).
- Rezeptbuch: 1 bekannt („Çay = Wasser + Teeblätter · kein Umkippen · Setzen +15 %“) und 5 × „???“. Nach dem Brauen kommt „Rätselbrühe – alles andere – irgendwas … vielleicht“ als 7. Zeile dazu.
- **Datteln + Teeblätter = Rätselbrühe** („Watery 39 %“). Die Wirkung zeigt sich erst beim Trinken: Glas 1 „… es ist Ayran!“, Glas 2 „… Tiny Steps!“ (rot), danach Bauch voll.
- Wirkungen in der Segensleiste: Ayran „kühlt sofort · Hitze ×0,5“ (2:42 bei Watery, 2:44 bei Fine); Ra Bull „Sprung +35 % · Laufen +10 %“ (1:46 bei Fine); Tiny Steps rot, 0:35, Wirkung nicht lesbar [B]. Woher Ra Bull und das gute Ayran kommen, ist nicht belegt (Zwischenbild fehlt). Ob Ra Bull aus Sirup gebraut wird [A].
- Bauplan-Banner [V v3 0:11:42]: Çay hält die Hitze fern, Ayran kühlt ab, der Händler bringt manchmal Sarı Kola, mit dem Tablett die Freunde per LMB bedienen.

### Shabti-Eigenschaften
Positive (grün):

| Original (en/de) | Wirkung [V] | Beleg |
|---|---|---|
| Fine Hands / Feine Hände | poliert, mahlt, schürt, pustet 25 % besser | v2 0:36:36, v3 0:30:06 |
| Thoth's Hand | schnitzt an der Schreiberbank doppelt so schnell | v3 0:30:12, v5 2:07:00 |
| Work-Song Leader / Vorsänger | jeder andere Shabti am selben Platz +10 % | vI 0:44:50, vG 1:38:24 |
| Scarab-Kissed | +20 % Goldsplitter an Siebschale und Wiegesieb | vI, v3 0:19:12 |
| Sure-Footed / Trittsicher | stolpert nie, Rampen +30 % | v5 0:51:00 |
| Swift Feet / Flinke Füße | Laufen +30 %, Räder und Wasserrad +15 % | v2 0:10:30, v5 0:40:24 |
| Tireless / Unermüdlich | nickt viel seltener ein, pustet/schürt +10 % | vS 1:02:00, v5 2:04:12 |
| Eye of Horus | Wurfmaschinen +25 % schneller | v2, vI, vG |
| Featherweight | zählt in den Armen als halber Shabti | v2 0:10:30, vI 0:44:30 |
| Ox-Shoulders | +2 Ziegel (oder +300 g Ton) am Arbeitsposten; mahlt, kurbelt, schaukelt, siebt, lädt +10 % | vI 1:04:10 |
| Scribe-Taught | lernt 50 % schneller (alle XP) | v2 0:36:36, v5 2:05:00 |
| Eats Like a Sparrow | halbe Ration | vI 0:46:36 |

Negative (rot):

| Original (en/de) | Wirkung [V] | Beleg |
|---|---|---|
| Gun-Shy | geht nicht in die Nähe von Tribok oder Katapult | v3 0:30:06 |
| Butterfinger | stolpert dreimal so oft (Korb kippt) | v5 1:14:00 |
| Sun-Dozer | nickt oft ein, pustet/schürt −10 % | vI 0:44:30, v3 |
| Heavy-Boned | zählt in den Armen als zwei Shabti (bremst wie zwei); kurbelt/mahlt +10 % | v2 0:10:30 |
| Bread-Belly / Brotbauch | doppelte Ration | vI 1:14:00 |
| Thick-Headed | lernt halb so schnell | v5 2:07:30, Name auch vI ~0:45 (Profil Sau) |
| Grumbler | jeder andere Shabti am selben Platz −10 % | vG 1:38:24, v5 1:07:12 |
| Vergesslich | hält alle paar Minuten inne, an Maschinen −8 % | v5 1:15:12 |
| Short Legs, Afraid of Heights, Hates Getting Wet, Cr…mbler | nur Namen gesehen, kein Text | v3 0:30:08, v5 0:30:42 u. a. |

Marktpreise der Shabti [V Namensschilder]: Ton 350–1.830, Fayence 525–2.750, Lapis 815–3.880, Gold ab 1.400 (Gold-Shabti für 3.205 und 8.645 gekauft, v2 1:00:30). Preise steigen mit dem Fortschritt [B].

Lücken der Auswertung: nur OCR-gefiltert, Dialoge unter 6 s können fehlen, gesprochene Hinweise nicht ausgewertet.

### Abgleich mit dem Nachbau (Stand 0.9.8, noch nichts geändert)
- **Eigenschaften weichen ab:** Feine Hände bei uns +30 % nur Polieren (Video +25 % auf Polieren, Mahlen, Schüren, Pusten); Thoths Hand bei uns „Fähigkeit wächst doppelt so schnell“ (Video: Schnitzen ×2); Flinke Füße +20 % (Video +30 % und Räder +15 %); Brotbauch „30 % mehr Lohn“ (Video: doppelte Ration); „Träge“ kommt im Video so nicht vor. Die Spezialgebiete (Lehmgräber, Meisterpolierer usw.) sind ein eigener Spielerwunsch aus 0.8.6.
- **Fehlen bei uns:** Scarab-Kissed, Trittsicher, Unermüdlich, Eye of Horus, Featherweight, Ox-Shoulders, Scribe-Taught, Isst wie ein Spatz sowie alle negativen außer Brotbauch.
- **Händler:** bei uns 3 Karten (Handschuhe, Almanach, Obelisk). Es fehlen: Segen (Shabti-Lernen, Bänder, Glasurofen/Tiegel), Proviant-Kiste, Leinenhandschuhe (2 pro Klick), Trainingsgerät +1, Schuhwerk 5 %, Herd-Zutaten Gerste 1.450, Ziegenmilch 3.600, Sirup 2.700. Sirup ist bei uns von Anfang an frei, im Video ist er Händlerware.
- **Herd:** Datteln + Teeblätter ergibt bei uns wie im Video die Rätselbrühe. Bei uns wird die Wirkung einmal beim Brauen gewürfelt, im Video zeigt sie sich je Glas einzeln. „Tiny Steps“ (rot) passt zu unserer Nebenwirkung „Wackelbeine“.

## Tonschöpfer (ausgewertet für 0.9.12)
Zwei Auswertungen (vG, dann v2/v5). Bilder in `build\video_frames\lehmbagger\`. In vG ist die Karte bis ca. 5.400 Ziegel gesperrt, in v2 kommt sie nicht vor.
- **Preis** 3.000 [V v5 2:45:58, Baumenü „Ton und Formen“, Karte 9; v5 2:52:52 Bauleiste „Tonschöpfer 3,000“]. Frei bei 6.000 [V v5 0:04:54, vG 1:47:22]. Kartentext: „Der große Bruder des Schlammrads: antreiben und eine Fabrik füttern.“
- **Bedienung** [V v5 2:53:34]: „E · Bagger anwerfen (treibt es an wie ein Shabti)“, „F Upgrades“. Ohne Fahrer: „Leerlauf · needs a driver“ [V v5 2:54:14]. Mannschaft „0/2 · +0 % · 2 frei“ [V v5 2:54:50].
- **Leistung** [V v5 2:54:50]: „Ton, den er pro Antriebseinheit gräbt (1.200 g/s bei Antrieb ×1 wie gekauft)“. [V v5 2:56:27]: „16 U/min = ×1 Tempo · doppelte Drehzahl, doppeltes Tempo“, „Welle 21 U/min → ×1.31 Tempo“.
- **Ausgabe:** „Sekunden zwischen den Würfen des Trogs in Formen und Tontrichter“ [V]; „Ton 0 / 40 kg“, „Schleudert Ton · 4.5 m · nichts in Reichweite“ [V v5 2:54:14]; beim Platzieren „Schleudert Ton · 3.5 m · would reach 1 machine“ [V v5 2:52:52]. Keine Bänder gesehen [B].
- **Belastung:** „braucht 264 Belastung, die Leitung liefert 256 → gestoppt“ [V v5 2:54:14]; „Braucht 210 Belastung · Leitung nutzt 462 von 512“ bei 21 U/min [V v5 2:56:27]. Warum die Werte abweichen, ist offen.
- **Upgrades** [V v5 2:54:50, „LEVEL 3/10“]: Baggerleistung 1/4 ×1 → ×1.5 für 3.000 · Trog 1/3 40 → 80 kg für 1.500 · Gussweite 2/3 4.5 → 6 m für 1.200 · Wurfintervall 2/3 0.25 → 0.15 s für 3.000. Höhere Stufen nicht gesehen.
- **Aussehen** [B v5 2:53:34, 2:54:14]: großes hölzernes Schöpfrad mit Eimern im Holzgestell, unten ein Kasten mit Goldrand und blauer Kante (Antrieb); am Ufer neben einem Lehmvorkommen gebaut. Größe in Feldern nicht ablesbar.
- **Zum Vergleich Nil-Schlammrad** [V vG 1:47:22]: 500 bzw. 977 (v5), „Stell es in die Tongrube: Es schöpft 15 kg Lehm pro Minute und schleudert ihn in Formen im Umkreis von 3,5 m. Lauf selbst drin oder setz zwei Shabti ein, für 4x so viel Lehm.“ Upgrades [V v5 2:38:11, LEVEL 2/11]: Lehmleistung 2/5 ×1.6 → ×2.6 (2.000), Trog 1/3 12 → 24 kg (400), Gussweite 1/3 3.5 → 4.5 m (300), Wurfintervall 1/3 0.6 → 0.4 s (600); „250 g/s wie gekauft“. Tooltip „Braucht 72 Belastung · Leitung nutzt 216 von 256“, „12 U/min ×2.12“ [V v5 2:52:35].
- **Nebenbei vG:** Zahnradhand 1.800 („Eine angetriebene Klaue, die Ziegel aus den Formen vor ihr pflückt.“, Kartenbild ein Bagger) [V vG 1:58:00]; Wellenaufsatz frei bei 3.000 [V vG 1:40:48].

## Folgepreise (ausgewertet für 0.9.14)
Die Karten im Baumenü zeigen Preis und „Im Besitz“. Ergebnis: Jeder Bauplan hat einen eigenen Faktor je Exemplar, gerundet wie C# `Math.Round` (halbe Werte auf die gerade Zahl).

| Bauplan (Original) | im Besitz | Preis | Fundstelle | daraus |
|---|---|---|---|---|
| Standventilator | 2 / 7 | 48 / 78 | v5 0:13:28 / 2:45:58 [V] | 40 × 1,1ⁿ |
| Polierstein | 0 / 2 | 80 / 115 | v5 0:23:56 / 1:42:32 [V] | 80 × 1,2ⁿ (additiv unmöglich) |
| Steinrampe | 0 / 4 | 25 / 27 | v5 0:25:00 / 1:42:52 [V] | 25 × 1,02ⁿ |
| Formenregal ×4 | ? / 8 | 82 / 111 | v5 0:13:28 / 2:45:58 [V] | 65 × 1,08ⁿ⁻¹ (Startregal mitgezählt) [A] |
| Königlicher Wagen | 1 / 2 | 78 / 101 | v5 0:23:36 [V] | ×1,3 ab 60 [A], nicht übernommen |
| Tontrichter | 1 | 188 | v5 2:45:58 [V] | Faktor offen |
| Nil-Schlammrad | 3 | 977 | v5 2:45:58 [V] | Faktor offen |
| Siebschale, Goldtiegel, Goldtruhe, Ziegelkiste, Lagerhaus | 1 | 312, 2.100, 180, 44, 420 | frühere Auswertung [V] | ×1,25, ×1,4, ×1,2, ×1,1, ×1,05 |

Ohne „Im Besitz“-Zeile (vermutlich 0): Ziegelform 12, Gerüstplattform 40, Breite 70, Maurermeißel 150, Schlittenaufzug 200, Ziegeltribok 1.960, Polierrad 1.640, Schreiberbank 900, Glasurofen 2.800, Lehmhaufen 100, Topfblasebalg 900, Brennofen 1.200, Tonschöpfer 3.000 (v5 1:42:32, 1:42:52, 2:45:58). v5 0:23:36: Rollsteig 20, Ziegelkiste 40, Arbeitsposten 250, Lehmhaufen 120 (Besitzzahl nicht lesbar).
Bilder: `build\video_frames\folgepreise\`.

### Zweite Auswertung (für 0.9.17)
Agent `video-auswertung` (Sonnet), v3 0:00–0:56 und v5 1:54–2:50 über die Zeitstempelbögen, ca. 31 Einzelbilder in `build\video_frames\folgepreise2\` (Name = Kürzel_h_mm_ss). Faktoren nachgerechnet [B].

| Bauplan (Original) | im Besitz | Preis [V] | Fundstelle | daraus |
|---|---|---|---|---|
| Formenregal ×4 | 0 / 6 | 60 / 95 | v3 0:05:52 / 0:17:14, 0:38:08 | 60 × 1,08ⁿ (passt auch zu 82 bei 4 und 111 bei 8) |
| Standventilator | 0 / 1 / 2 | 40 / 44 / 48 | v3 0:05:52 / 0:17:14 / 0:38:08 | ×1,1 bestätigt |
| Ziegelform | 3 | 14 (12 ohne Zeile) | v3 0:05:52 | ×1,05 (bei uns kein eigener Bauplan) |
| Lehmhaufen | 0 / 1 | 100 / 120 | v3 0:17:14 / 0:38:08 | ×1,2 |
| Arbeitsposten | 1 | 300 (Leiste unten) | v3 0:16:08 | 250 × 1,2 |
| Tontrichter | 1 | 188 | v3 0:17:14, 0:38:08 | ×1,25 ab 150 [A]; gesperrt „frei ab 400 Ziegeln“ (v3 0:05:52) [V] |
| Nil-Schlammrad | 0 | 500 | v3 0:38:08 | 500 × 1,25³ = 977 ✓ |
| Königlicher Wagen | 0 | 60 | v3 0:16:08 | 60 × 1,3ⁿ (78, 101) – nicht übernommen, unser Karren ist ein anderer |
| Ziegelkiste | 2 | 48 | v3 0:16:08 | ×1,1 bestätigt |
| Lagerhaus | 0 | 300 | v3 0:16:08 | widerspricht 400 → 420 (v5); offen |
| Wiegesieb | 0 / 1 | 2.500 / 3.500 | v5 1:55:53 / 2:22:58 | ×1,4 |
| Taubenschlag | 0 / 1 | 2.000 / 2.800 (Leiste) | v5 2:24:46 / 2:26:06 | ×1,4 |
| Tretrad | 1 | 770 | v5 2:26:06 | 700 × 1,1 [B] |
| Nil-Wasserrad | 3 | 2.130 | v5 2:26:06 | 1.600 × 1,1³ = 2.129,6 [B] |
| Handkurbel, Tonkatapult, Nil-Kai | 0 | 120, 700, 1.500 | v5 2:26:06, 2:23:40, 2:27:09 | Grundpreise bestätigt |
| Goldschmiedetiegel, Goldtruhe, Siebschale | 0/1 | 1.500/2.100, 150/180, 312 bei 1 | v3 0:49:08, 0:50:14, v5 1:55:53 | bestätigt |

Nicht durchsucht: v2, vG, vS komplett, v5 vor 1:54 (außer den früheren Stellen) und nach 2:50, vI außerhalb der früheren Stellen.

## Große Videoauswertung (04.12.2026, für 0.9.29)
Plan: `docs/PLAN_VIDEOAUSWERTUNG.md`. 10 Abschnitte mit dem Agent `video-auswertung` (Sonnet): vG 0:00–2:00 (vier Teile), v5 0:30–1:21, vI 0:11–0:35 und 0:47–1:10, vS 0:00–0:41, v3 0:00–0:44. Rohberichte und Bilder liegen lokal in `build\video_frames\rest\` (`BERICHT_<Kürzel>_<Start>.md`, nicht im Git). Zusammenfassung und Entscheidungen: `docs/BERICHT_VIDEOAUSWERTUNG.md`.

### Folgepreise (dritte Auswertung)
| Bauplan (Original) | im Besitz | Preis [V] | Fundstelle | daraus |
|---|---|---|---|---|
| Polishing Wheel | 0 / 1 / 2 | 900 / 1.215 / 1.640 | vI 0:49:06, v5 | 900 × 1,35ⁿ (1.640 von früher war schon „2 im Besitz“) |
| Scribe's Bench | 1 | 1.215 | vI 0:49:06 | 900 × 1,35 |
| Glaze Kiln | 0 / 1 | 2.000 / 2.800 | vI 0:49:06, v5 | 2.000 × 1,4ⁿ |
| Lagerhaus | 0 / 1 | 300 / 420 | v3 0:16:24, v5 | 300 × 1,4ⁿ (löst den Widerspruch 300 / 400 auf) |
| Handkurbel | 0 / 1 | 120 / 126 | v5 | ×1,05 |
| Brick Trebuchet | 0 / 1 | 1.400 / 1.960 | vI 0:49:54, v5 | ×1,4 (vI 0:11 zeigt einmal 1.000 [B], vermutlich früherer Spielstand) |
| Mold Rack | 7 | 103 | vI 1:05:41 | 60 × 1,08⁷ = 102,8 ✓ |
| Clay Hopper | 1 | 188 | vI, v3 | 150 × 1,25 ✓ |
| Wagen (Trolley) | 0 / 2 | 60 / 101 | v3, vI | 60 × 1,3ⁿ, 30 Ziegel – bei uns nicht übernommen (anderer Karren) |

### Shabti-Eigenschaften (neu belegt)
- „Hates Getting Wet – 40 % worse at the water wheel, mud wheel, sifting tray and rocker cradle; carries less mud“ [V vG 0:34:36] → bei uns „Wasserscheu“ (0.9.29). Wie viel weniger Lehm, steht nicht da [A ¾].
- „Ox Shoulders – Carries 2 more bricks (or 300 g more clay) at a Work Post; grinds, cranks, rocks, sifts and reloads 10 % harder“ [V vI 1:04:17]. Bestätigt unsere Breiten Schultern. „cranks“: unsere Handkurbel läuft fest mit 8 U/min ohne Kraftwert, darum dort keine Wirkung; „reloads“ betrifft Wurfmaschinen.
- „Forgetful … 8 % worse“, „Scarab-Kissed 20 % more gold chips“, „Fine Hands 25 %“, „Tireless … 10 %“, „Eats Like a Sparrow“ bestätigen die Werte von 0.9.8.
- „Eye of Horus – Fires siege engines 25 % faster“ und „Gun-Shy“ [V vI 0:27:06, v3 0:30:12]: Wurfmaschinen-Besatzung fehlt bei uns, nicht übernommen.
- Nur Namen ohne Text: Short Legs, Afraid of Heights, Heavy-Boned, Butterfinger, Featherweight, Sun-Dozer.
- Shabti am Polierstein sitzt auf Ziegelstufen und schrubbt [B vI 0:28:06]; am Schlammrad steht er aufrecht [B v3].

### Upgrades (gelesen, noch nicht übernommen)
- Tontrichter: 20 → 40 kg (200), 0,6 → 0,45 s (250), Reichweite 3,5 → 4,5 m (300) [V v5].
- Polierstein Stufe 1/5: Behälter ×1 → ×2 (100), Schrubbzeit 0,35 → 0,28 s (150), Mannschaft 1 → 2 [V v5].
- Wagen: 30 → 60 Ziegel (150), Räder ×1 → ×1,08 (300) [V v5]. Lagerhaus 400 → 1.000 (800) [V v5].
- Polierrad-Mannschaft abnehmend „×1, +0,6, +0,4“ [V] – passt zu `POLIERRAD_SEAT_WEIGHT`.
- Lehmhaufen Kapazität 40 → 80 kg (300) [B vI 0:15:36].

### Sonstiges
- Glasurofen mit Welle [V vI 0:49:54–0:53:54]: 3,0 s ohne Welle; 6 U/min ×1,19 (2,53 s, 24 Belastung), 7 U/min ×1,22 (28), 17 U/min ×1,53 [B], höchstens ×2 bei 32 U/min; 4 Belastung je U/min.
- Perlbrause-Gegenstück: „6 bottles · +25 % speed with bricks · scoop +25 %“, HUD-Restzeit 2:48 [V vI 1:06:54] → Dauer ≥ 2:48, bei uns 3 Min. [A].
- Horn: „ganzes Team trocknet und läuft 45 s schneller, dann 3 Minuten Pause“ [V vI 0:18:54].
- Händler: „Prices change every visit“ [V vI 0:47:18]; Steigerung selbst nicht ablesbar.
- Freischaltungen [V v3 0:16:36, 0:34:36]: Polierrad 1.500, Schreiberbank 1.500, Glasurofen 2.601, Druckerpresse 6.000; Siebschale/Goldtiegel/Goldtruhe 5.002, Wiegesieb 9.236; Sortierer 1.200, Teiler/Zusammenführer 600 [V vS]. KORREKTUR 0.9.53: „Zahnradhand 3.800 [V v3 0:34:36]“ war falsch (das Bild zeigt die Ton-Seite ohne Zahnradhand), „Nil-Kai 3.000“ ist nicht belegt; richtig sind Zahnradhand 3.200 und Nil-Kai 2.000 [V vG 0:57:00]. v3 0:34:36 bestätigt Topfblasebalg 3.600, Tonschöpfer 6.000 (gesperrt), Brennofen/Schlammrad bereits frei bei 2.961 Ziegeln.
- Nichts gefunden zu: Formen auf Bändern, Preissteigerung beim Händler, Presse-/Ofen-Stufen, Fries, Schrägaufzug, Nutzung der Sänfte, Mittagsherd-Rezepte, Tonschöpfer-Werte.


## Videoauswertung 0.9.46 (05.12.2026, Bericht `build/video_frames/0946/BERICHT_0946.md`)
- Shabti an der Schreiberbank: gesetzter Ziegel „Gezeichnet von Hesy (Shabti) · gerade eben · Qualität 62 %“, schwebend „+2“ [V vG 1:23:40]; Hesy hat Thots Hand [V vG 1:15:00]. Nur ein Messpunkt. Dauer je Ziegel nicht gefunden (Web: 50 s / 20 s, unbestätigt [A]).
- Short Legs (Profil Sobekef): „Läuft 25 % langsamer; treibt Räder an und betreut das Wasserrad 15 % langsamer“ [V vG 1:32:03]. Afraid of Heights weiter ohne Text.
- Schilfband-Langtext: „bricks, clay, molds and riders travel along it. A belt pointing into a machine feeds it, one pointing away pulls from it.“ [V vI 1:25:09]. Eine Form auf einem Band ist weiter in keinem Bild zu sehen.
- Gold-Hinweis: Goldsplitter fahren auf Bändern und füllen eine Goldtruhe, zum Tiegel bringt man sie von Hand [V v5 1:47:41]. Aussehen auf dem Band nicht gefunden.

## Videoauswertung 0.9.55 (06.12.2026, Bericht `build/video_frames/0955/BERICHT_0955.md`)
- Arbeitsposten, Upgrade-Fenster [V v2 1:06:44–1:06:58, Kopf „LEVEL 3/6“ und „LEVEL 5/6“]: Plätze 4 Stufen (2, 3, 4, 6), „4 slots -> 6 slots“ kostet 2.500; Preis 3 → 4 nicht gelesen. Arbeitsradius 3 Stufen (14, 18, 24 m), 14 → 18 m für 300 [V v2 1:06:55], danach „MAXED – 24 m“ [V v2 1:06:56]; Preis 18 → 24 m nicht lesbar (Kasse 303K → 301K). Neuer Posten: „Shabti 0 / 2“, Arbeitsbereich 6 m [V v2 1:06:53].
- Nachtrag 0.9.61 (Bilder `build/video_frames/ups/`): Plätze 3 → 4 kostet 800 [V v2 1:06:37, Kasse 307K → 306K]; Radius 18 → 24 m „BUY 1,000“ [V v2 1:06:55,85 und 0:43:08]. Druckerpresse LEVEL 1/5: Tempo ×1 → ×1,5 für 2.500, Stempelplatte 85 → 90 % für 2.000 [V v2 0:49:36, 0:58:17]. In v2, vS, v3 0:00–0:33 und vI 0:00–1:21 nicht zu sehen: Stufe 2+ von Druckerpresse/Polierrad/Goldtiegel/Siebschale/Wiegesieb, Ventilator Stufe 4, Schlammrad 3–5, Tribok-Upgrades, Folgepreise Tontrichter/Lehmbagger.
- Tontrichter, Upgrade-Fenster [V vG 1:51:31 „LEVEL 1/9“, 2:07:13 „LEVEL 3/9“, 2:07:19 „LEVEL 4/9“]: Wurfintervall 0,6 → 0,45 s für 250, → 0,3 s für 1.000 (Kasse 4.153 → 3.153), → 0,2 s für 3.500 (4 Werte). Wurfweite 3,5 → 4,5 m für 300, → 6 m für 1.200 (3 Werte). Kapazität 20 → 40 kg für 200 (LEVEL 1/4), weitere Stufen nicht gesehen. Zusammen LEVEL x/9. Brennofen-Tooltip „Hitze +300 % · 3.4 m · 6 Formen“ [V vG 2:01:43].
- Folgepreise: Arbeitsposten 3. Stück 360 [V v2 1:06:53, „You built Work Post (-360)“]; Ziegelkiste bei Besitz 4 = 59 (40 × 1,1^4) [V v2 1:06:48]; Lagerhaus bei Besitz 1 = 420 („Owned 1 – BUILD 420“, 300 × 1,4) [V v2 1:06:48], damit ist der Widerspruch 400/420 aufgelöst; Greifarm (Zahnradhand) 1.800 [V v2 1:06:48]; Glasurofen 3. Stück 3.920 (2.000 × 1,4²) [B vS 1:00:04]; Polierrad bei Besitz 1 = 1.215 (900 × 1,35) [V vS 1:00:04]; Ziegeltribok Grundpreis 1.000, bei Besitz 1 1.400 [V vG 1:57:59, vS 1:03:56].
- Zierband: Kasten „30 frieze bricks in a row on layer 6“ [V v2 1:14:02]; die Markierung läuft dort als Band um eine Ecke [B]; ob nur Schicht 6 zählt, bleibt [A]. Prestigetafel (v2 1:14:10): Gold in the Walls +484.800, Dressed Rings ×24 +114.240, Gilded Cap +7.500, Hieroglyph Gallery +559.686, Frieze Master +7.500, Chief Architect +2.500, Midas +2.500 [V].
- Wiegesieb: „Mannschaft 1/2 · +91 %“, „Gespeist von Tonschöpfer“ [V v5 3:10:07]; der Tonschöpfer speist das Sieb direkt.

## Videoauswertung 0.9.57 (06.12.2026, Bericht `build/video_frames/0957/BERICHT_0957.md`)
- Standventilator, Upgrade-Fenster [V v5 2:47:28/32, Kopf „LEVEL 3/7“, je Wert LEVEL x/4]: Fächerkraft +100 → +150 % für 60, +150 → +200 % für 250; Windreichweite 5,5 → 6,5 m für 800 (LEVEL 3/4). Tooltip „Brise +100 % · 5 m · 5 Formen“ [V v5 2:47:25] → Reichweite Stufe 2 = 5 m; Grundreichweite 4,5 m [V v5 0:16:04].
- Tontrichter LEVEL 3/9: Kapazität 40 → 80 kg für 900 (LEVEL 2/4) [V v5 1:43:29].
- Arbeitsposten: Regler „Work range“ 4–14 m, Job-Texte Bauen/Schleppen 14 m, Schlammen 6 m; Baupreis 300 in der Leiste [V vG 1:00:36, 1:01:04, v5 1:25:28].

## Videoauswertung 0.9.58 (06.12.2026, Bericht `build/video_frames/0958/BERICHT_0958.md`)
- Drehzahlräder [V v5 1:30:00–1:33:20]: Regler stufenlos ÷2 … ×3 auf Stufe 1/3, „VERBESSERN · 250“, „×5 mit einer Verbesserung“; „Auf ×1.75 gesetzt“: 8 → 14 U/min, 128 → 73 Belastung; ×3: 8 → 24 U/min, 128 → 42.
- Ziegelbasar [V v5 1:13:43, 2:36:12]: Geschmierte Rollen II (50 %) 1.500, III 75 % MAXIMUM; Lange Arme II 15 m für 100; Tonfass LEVEL 2/6 „Trag 16 kg Ton, schöpf 900 g alle 0,13 s“, freigeschaltet bei 5.002 Ziegeln.
- Nilhändler Tiye [V v5 2:28:34]: Karten wie bekannt (Handschuhe, Almanach, Obelisk), Abfahrt 3:42.
- Nicht gefunden: Formen auf Bändern (v2 komplett, vS 0:00–0:31 und 0:51–1:24, vG 1:22–2:19, v5 2:56–3:21), Stufe 2+ von Druckerpresse, Polierrad, Tonschöpfer, Schlammrad 3–5, Goldtiegel, Siebschale; Ton pro Wurf, Wurftakt und zweiter Shabti am Tonschöpfer.

## Videoauswertung 0.9.59 (06.12.2026, Bericht `build/video_frames/0959/BERICHT_0959.md`)
- vI 1:32:21 Ziegelblide LEVEL 6/9: Korb ×1,5 → ×2,5 für 3.500; Salve Spitze ×2; Reichweite Spitze ×1,65; Schützen 2 → 3 für 2.000; Gewichte ×1, +0,6, +0,4, +0,3 [V].
- v5 0:51:27 Ziegelblide-Tooltip auf Stufe 1: 60/60 Ziegel, Salvenreichweite 63 m, Schützen 2/2, alle 4,3 s, Salve bis zu 12 [V].
- vI 1:44:03 Brieftaubenturm LEVEL 3/5: Schwarm ×1,5 → ×2,2 für 6.000, Fassung ×2 → ×3 für 5.000 [V]; 1:45:13 voll ausgebaut 72/72 Ziegel, 54 m (halb verdeckt) [B].
- vI 1:42:06 Lehmbagger LEVEL 1/10: Gussweite 3,5 → 4,5 m 300, Wurftakt 0,4 → 0,25 s 800 [V]; zweites Exemplar kostete 4.500 (Folgefaktor ×1,5?) [B].
- vG 1:57:15 Schlammrad bei Besitz 2: 781 (Faktor 1,25 bestätigt) [V]. v5 0:36:16 Basarkarte Trainings-XP ×4 Stufe I 300 [V] (nicht übernommen).
- vI 1:30:24 Zahnradhand: Tablett 24 Ziegel, Welle 27 U/min → ×1,69 [V].

## Videoauswertung 0.9.60 (06.12.2026, Bericht `build/video_frames/0960/BERICHT_0960.md`)
- v3 0:49:30 Basar: Zusätzliche Hände II, LEVEL 1/4, 3 Ziegel pro Klick, 2.500 [V]; Bronzehanteln LEVEL 2/5 ×10 für 1.500 [V].
- vG 1:41:06 Peitsche „BAUEN 50“ ohne Besitzanzeige; v5 0:54:08 „Im Besitz: 3“, Leiste 98 (= 50 × 1,25³) [V]. vT 1:05:14 zeigt 40 – im Spiel 40 (neuere Fassung).
- Bestätigt [V/B]: Standventilator 48 (Besitz 2), 71 (6); Formenregal 95 (6); Lehmhaufen 100/120; Schlammrad 781/977; Handkurbel 120/126; Polierrad „alle 2,59 s bei Tempo ×0,77“ → 2,0 s.

## Videoauswertung 0.9.63 (06.12.2026, Bilder `build/video_frames/ups2/`)
- Polierrad: Polierzeit 2 → 1,4 s 600, 1,4 → 0,9 s 2.500, 0,9 → 0,6 s **8.000** [V v5 1:13:08, 1:24:25, 2:43:30]; Behälter ×1 → ×2 300, ×2 → ×4 1.200; Mannschaft 2 → 3 2.500.
- Goldschmiedetiegel (LEVEL x/11): Tiegel 40 → 80 800, 80 → 160 3.000 [v5 3:12:52]; Gusszeit 2 → 1,5 s 1.000, 1,5 → 1 s 4.000 (oberste Stufe); Hitzeverlust 4 → 3 %/s 600, 3 → 2 %/s 2.500; Ziegelbehälter ×1 → ×2 500, ×2 → ×4 2.000; Mannschaft 2 → 3 1.500.
- Wiegesieb (LEVEL x/12): Schaukeltempo ×1 → ×1,5 2.000, ×1,5 → ×2 6.000; Gold je kg 3,0 → 3,4 **1.500** (3,4 → 3,8: Preis nicht gesehen); Tonbehälter 12 → 24 kg 500, 24 → 48 kg **2.000**; Schale 120 → 250 400, 250 → 500 **1.500**; Mannschaft 2 → 3 3.000 [v5 2:10:40, 2:17:26, 3:09:07].
- Tonschöpfer: Baggerleistung ×1 → ×1,5 3.000, ×1,5 → ×2 **9.000** [v5 2:54:47, 2:56:43]; Trog 40 → 80 kg 1.500; Gussweite 4,5 → 6 m 1.200; Wurfintervall 0,25 → 0,15 s 3.000.
- Tontrichter: Kapazität 20 → 40 200, 40 → 80 900; Wurfintervall 0,6 → 0,45 250, 0,45 → 0,3 1.000, 0,3 → 0,2 3.500; Wurfweite 3,5 → 4,5 300, 4,5 → 6 m 1.200 (bestätigt).
- Nil-Schlammrad: Lehmleistung ×1 → ×1,6 500, ×1,6 → ×2,6 2.000; Wurfintervall 0,6 → 0,4 s 600, 0,4 → 0,25 s **2.500** [v5 2:38:25]; Trog 12 → 24 400; Gussweite 3,5 → 4,5 300.
- Ziegeltribok: Salve ×1 → ×1,5 600, ×1,5 → ×2 **2.000**; Schützen 2 → 3 2.000; Reichweite ×1 → ×1,3 3.000, ×1,3 → ×1,65 **9.000** (danach MAXED) [vT 0:58:22, vI 1:19:31, 1:26:17]; Kapazität ×1 → ×1,5 1.000.
- Standventilator Stufe 2, Siebschale Stufe 1, Druckerpresse Stufe 1: bestätigt.
- Nicht gesehen: Druckerpresse und Siebschale ab Stufe 2, Ventilator Stufe 4, Schlammrad Stufe 3–5, Tribok-Kapazität ×1,5 → ×2,5 (Preis), Salve ab ×2, Tontrichter nach 80 kg.

## Video vR: „XXXXL Pyramide in GOLD bauen“ (Trymacs mit Rumathra, YouTube omEkdug88l0, 06.12.2026, 53 Min., deutsch)
Nur das automatische Transkript ausgewertet (noch keine Bilder; das Video liegt noch nicht in `Videos/`). Zahlen aus der Sprache: Hörfehler sind möglich, deshalb nur dort [V], wo eine Anzeige vorgelesen wird.
- **Riesenpyramide** wird freigeschaltet, wenn die normale Pyramide fertig ist; „sechsfach so groß“, „110 000 Blöcke“ bzw. „106 000 Ziegel“, **43 Ebenen** [B 1:02, 8:03, 51:52]. Ziel der beiden: Weltrangliste (Prestige) [B 0:15]. Bei uns nicht vorhanden; Weltrangliste bleibt gestrichen (Server nötig).
- Goldene Ziegel aus der normalen Produktion: „Goldblock hat eine Chance von 0,5 %“ [B 2:27 – nur gesagt, im Bild nichts zu sehen; um 5:42 fragt er selbst, ob es 1 zu 200 ist] → `GOLDEN_MOLD_CHANCE` 0,005 (vorher 0,0025 [A]).
- Ein Ziegel bringt beim ersten Setzen Münzen; ersetzt man ihn später durch einen goldenen, gibt es kein weiteres Geld [B 0:31, 15:29].
- Ritzen: Spieler 90, Shabti 42 Münzen für denselben Ziegel – „die Shabti können nicht pusten und nicht gravieren“ [B 13:24].
- Preise genannt: Formenregal 70 [5:25], Polierbank 80 [6:43], Ritzbank 900 [8:18], Goldschmiedetiegel 1.500 [9:55], Arbeitsposten 300 [10:11], erster Shabti 350 [12:52], Blasebalg 2.300 [23:41], Wiegesieb-Upgrade Schaukeltempo 2.000 [26:20, 27:08], Tiegel-Upgrade 1.000 [27:39], Tonschöpfer 10.000 [37:15].
- Prestige: „alles per Hand“ +15 %; Taubenpost +5 % (15 % der Pyramide mit Tauben gebaut) und Belagerungstechnik +10 % (25 % mit Katapulten); die Boni werden multipliziert (1,1 × 1,05 = 1,155) [B 48:07–49:11]. Bei uns gibt es bisher nur die Handarbeit (×1,15).
- Neu im Update (laut Video): Händlerkarte „Shabti-Tausch“ (tauscht den Shabti im Arm gegen einen besonderen, z. B. „arbeitet überall 20 % besser“) [B 40:36–41:07]; „Gunst des Händlers: 10 Minuten lang sind Neuwürfe am Shabti-Markt gratis“ [V 42:28]; „24er Monsterhaufen“ im Update [B 38:55]; man kann 8 Shabti tragen [B 43:32].
- Monumente: Statue des Anubis „Trocknen 300 % schneller fürs gesamte Team“ (bei voller Stufe) [B 35:23]; vier betende Shabti „+240 % mehr Coins fürs gesamte Team“ [B 39:43]; „390 % mehr Veredelung“ [B 43:32].
- Lohnende Bildprüfung, sobald das Video in `Videos/` liegt: 2:27 (Goldchance), 13:24 (Ritzwert Shabti), 30:03 (Bau mit +167 % Geld je Ziegel), 40:36–43:32 (Shabti-Tausch, Gunst des Händlers), 48:07–49:11 (Prestige-Tafel), 51:04–51:52 (Aufzug, Ebenenzahl).

### vR – Bildprüfung (06.12.2026, Bilder `build/video_frames/vr/`)
- **Prestige-Tafel** [V vR 0:49:00]: Handgemacht ×1,15 „braucht 90 %“, „Die Shabti haben alles gemacht“ ×1,05 „braucht 70 %“, Belagerungstechnik ×1,1 „braucht 25 %“, Taubenpost ×1,05 „braucht 15 %“, Pharaos Eile ×1,5 („… von 4.0 an die Crew angepassten Stunden verbraucht (Crew aus 2)“). Seit 0.9.64 bei uns als Gesindewerk, Schleuderkunst, Federpost (eigene Namen). Pharaos Eile ×1,5 mit Crew-Stunden ist neu gegenüber ×1,25 [V v2]; Berechnung unklar → bleibt ×1,25 [A].
- **Riesenpyramide** [V vR 0:30:03 u. a.]: „105.995 Ziegel“, „Schicht 1 von 43“, Schicht 1 = 7.225 Ziegel (85 × 85), Schicht 3 = 6.561 (81 × 81), Schichthöhe 5,0 m.
- **Ziegelwert** [V vR 0:30:03, 0:40:36]: „Golden brick · 87 Münzen · Schicht 1: 1 × 30 · geschnitzt 98 % ×2.9“ (30 × 2,9 = 87); bei 100 % „×3.0“, 300 Münzen auf Schicht 2 mit „Sphinx +234,2 %“ [vR 0:48:07]; „Ein wieder gefülltes Loch bringt keine Münzen“ (0 Münzen) [vR 0:43:32]; „6 von 6 Ziegeln pro Klick“ [vR 0:43:32].
- **Händlerkarten** [V vR 0:40:36]: Shabti-Tausch „Tausche den nächsten Shabti in deinen Armen gegen einen Gold-Shabti …“ 1.300 + 1 Shabti; Sun of Ra (Teamsegen 10 Min.: Glasurbrennöfen 25 % schneller, Schmelztiegel 30 % heißer) 1.050; **Honig** 1.550 und **Gelber Sirup** 1.650 (beide „Mittagsherd – freischalten“); Vergoldete Handschuhe 4.600 („Jeder Klick setzt 4 Ziegel“, SELTEN). Preise bei 4.467 gesetzten Ziegeln (Karten kosten mehr als bei uns bei gleichem Stand → Formel [A] prüfen).
- **Goldschmiedetiegel** [V vR 0:13:24]: „Hitze 100 % · weißglühend · Splitter 37/60 · flüssiges Gold 8/40 · Schmilzt 3.0 Goldplättchen pro Sekunde · 18 to gild · next 16 Goldplättchen“.
- **Bauplan-Fenster** [V vR 0:51:30]: Reiter „Pyramide 7“ mit Architektentisch 500, Steinrampe 25, Maurermeißel 234, Gerüstplattform 40, Breite Gerüstplattform 82, Schlittenaufzug (230 in der Leiste) und Ziegeltribok 1.000; Preise steigen mit dem Besitz („im Besitz: 1/2“).
- **Segen-Liste links** [V vR 0:42:28]: Gunst der Sphinx (Münzen pro Ziegel +234 %), Handwerk des Ptah (Veredeln +279…390 %), Flinkheit des Anubis (Gehen & Klettern +134 %), Ras Segen (Trocknet +279 %), Macht des Ramses (Tragen +33 Ziegel), Hitzeaufnahme −20 % (1:26 Rest).

### vR – Bildauswertung durch den Agenten (06.12.2026, Bilder `build/video_frames/vr2/`)
- **Architektentisch** (eigenes Fenster, Hammer → Reiter Pyramide) [V vR 0:48:14, 0:48:54]: „Was die Riesenpyramide erzielen würde, wenn sie jetzt gekrönt würde, und was du für mehr bauen kannst“, Knopf AKTUALISIEREN; links die Posten, rechts „DESIGNZIELE“ mit Fortschrittsbalken. Posten bei 12.038 Ziegeln: Gold in den Wänden +3.611.400 (300 je goldenem Ziegel ✓), Goldener Ring +54.260 („Lage 1 · 336 Ziegel rundherum“, ≈ 161,5 je Ziegel), Gravierter Fries +60.480 („Lage 1 · ein durchgehender Fries rundherum“, 180 je Ziegel), Hieroglyphen-Galerie +3.504.081 (3 × Qualität 97 je Gravur ✓), **Friesmeister +84.000 = 336 × 250 („+250 pro Ziegel“)**, Oberarchitekt +2.500, Midas +2.500; Prestige 12.637.733, Rang S. Daraus 0.9.65: Zierband = 250 je Ziegel der Reihe (30 Ziegel → 7.500 wie v2). Offen: „Goldener Ring“ und „Gravierter Fries“ (ganze Außenringe) als eigene Posten, Mindestlänge Friesmeister („336 / 4“ unklar, bleibt 20 [A]).
- **Pharaos Eile ×1,5** [V]: „1.0 von 4.0 an die Crew angepassten Stunden verbraucht (Crew aus 2)“, Balken ≈ 25 %. Die Summe der sichtbaren Posten ×1,15 (Handgemacht) ×1,5 ergibt ≈ den Endwert → der Faktor wirkt. Rechnung der „angepassten Stunden“ nicht ablesbar → bleibt ×1,25 [A].
- **Nilhändler** (ein Besuch, 0:40:37, 4.467 Ziegel, 25,5K Münzen) [V]: Shabti-Tausch „RARE SHABTI · A SWAP“ 1.300 + 1 Shabti; Sun of Ra „TEAM BLESSING · 10 MIN“ 1.050; Honig und Gelber Sirup „LUNCH HEARTH · UNLOCK“ 1.550 / 1.650 (schalten die Zutat am Mittagsherd für immer frei – „geht nie aus“); Vergoldete Handschuhe „GLOVES · FOR THE TEAM“ 4.600 („SELTEN“, jeder Klick setzt 4 Ziegel). Wirkung des Sirups steht nirgends. Preisformel mit einem Datenpunkt nicht ableitbar.
- **Gunst des Händlers** [V 0:45:20]: Segen „kostenlose Markt-Neuwürfe“ mit Restzeit; Gong am Shabti-Markt „Ring for new faces · frei (Merchant's Favour)“. Dauer ≈ 10 Min [A]. Die Karte selbst nicht gesehen. Hotbar-Anzeige „Schabti · Name (nächster) 1/8“ → 8 Shabti tragbar [V].
- **Monumente** [V vR 0:31:14]: Obelisk 300, Statue 800, Tempel 1.500, Große Sphinx 3.000 (Maximum 1), Koloss 6.000 – alle schon so im Spiel. Segen links: Gunst der Sphinx +167 % → +194 % (2 beten) → +228 % (3) → +234 % (4 beten +40 %).
- **Goldschmiedetiegel** [V 0:24:06, 0:31:38]: Stufe 1 Preise wie bekannt; Tooltip mit Upgrades „Schmilzt 6.0 Goldplättchen pro Sekunde ×2.0 Tempo“. **Druckerpresse Stufe 1** [V 0:24:14]: Tempo ×1 → ×1,5 2.500, Stempelplatte 85 → 90 % 2.000.
- **Bauplan-Fenster** [V 0:31:14]: Reiter Kürzlich 6, Ton und Formen 9, Transportieren 8, Förderbänder 6, Antrieb 7, Veredeln 5, Gold 4, Pyramide 6 (später 7), Monumente 5, Ausruhen & Trainieren 7, Spaß und Chaos 9; Suchfeld F, Karten 1–0, Q/E wechseln Reiter.
- **Ziegelwert** [V]: „Golden brick · 85 Münzen · Schicht 1: 1 × 30 · geschnitzt 97 % ×2.8“; „87 Münzen · 98 % ×2.9“; bei 100 % ×3.0, dazu „Sphinx +x %“ (Beispiel 283 Münzen bei Sphinx +227,9 %, ×2,9). Formel [A]: Basis × F(Qualität) × (1 + Sphinx). „Gezeichnet von … vor 8 Min. · Qualität 99 %“ im Tooltip (Gravur durch Spieler oder Druckerpresse). „Ein wieder gefülltes Loch bringt keine Münzen“ [V 0:36:00].
- Banner „DAS RIESENFUNDAMENT IST GELEGT! – Siebentausend Ziegel in einer einzigen Schicht · +7.688 Münzen fürs Team“ [V 0:44:40]; Schicht 1 braucht 7.225 Ziegel.
- Nicht gesehen: Mittagsherd, Preise/Fähigkeiten goldener Shabti, weitere Händlerbesuche, Upgrade-Fenster von Siebschale, Ventilator Stufe 4, Schlammrad, Tribok, Tontrichter, Förderband, Wasserrad, Taubenschlag.

## Klettern (ausgewertet 07.12.2026)
- v2 1:03:08–1:03:10 [B], Ego-Ansicht an einer Schichtkante (Banner „ABOVE THE DUNES!“): Die Kamera schnellt in ≈ 0,15–0,2 s über die Kante und nickt dabei nach unten, danach nach vorn auf die Fläche; gesamt ≈ 0,6 s. Fausthandschuhe bleiben in Ruhe, keine Kletteranimation. Ob die Sprungtaste nötig ist, nicht erkennbar.
- Nur ein Fall gefunden; Third-Person-Klettern nicht gefunden. Nicht durchsucht: v2 außerhalb 1:03–1:06, v3, v5, vG, vS, vI. Bilder: `build/video_frames/klettern/`.

## Aussehen der Shabti (Auswertung 0.9.81)
- Körper: Mumien-/Sargform ohne sichtbare Beine, Arme vorn gekreuzt mit kleinen runden Händen, Brustkragen blau/gold, senkrechter dunkler Streifen mit Gold auf dem Bauch [B v3 0:13:50, v3 0:28:50, v2 0:11:07].
- Kopf: Ton-Shabti mit blau-gold gestreiftem Tuch [B v3 0:13:50, v2 0:11:19]; Fayence mit dunkelblauer Haube und schwarzen Seitenlocken [B v3 0:28:50, vI 0:44:49]; Lapis durchgehend tiefblau, nur Kragen/Zierstreifen gold [B v3 0:28:50].
- Gesicht: sehr große runde Augen, dicke Brauen, kleine Nase [B v3 0:28:50, v3 0:14:00].
- Größe: im Feld nur etwa 1/3 bis 1/2 der Spielerhöhe [B v3 0:13:50, v5 3:03:11]; Meterwert nicht ablesbar [A].
- Bewegung: Gehen mit Werkzeug in der Hand, watschelnd [B v3 0:14:00]; getragen waagerecht quer in beiden Händen [B v2 0:11:07]; Absetzen mit goldenen Funken [B v2 0:11:09]. Gehzyklus und Ziegeltragen nicht geklärt. Bilder: `build/video_frames/shabti_aussehen/`.

## Upgrade-Fenster weiterer Maschinen (Auswertung 07.12.2026, nach 0.9.93, Bericht `build/video_frames/upgrades0994/BERICHT.md`)
- Tontrichter (bei uns Lehmtrichter) vG 1:58:42 „LEVEL 2/9“: Fassung 20 → 40 kg für 200, Wurfintervall Stufe 2/4 0,45 → 0,3 s für 1.000, Wurfweite 1/3 3,5 → 4,5 m für 300 [V] – stimmt mit `Cfg.HOPPER_*` überein.
- Formgestell hat **keine Upgrades**: Tooltip ohne F-Zeile [V vG 2:05:15, 2:06:45].
- Kein Fenster gefunden für Ziegelkiste, Greifarm, Tretrad, Wasserrad, Bänder, Palmenwippe, Handkurbel, Getriebe. Durchsucht: vG 1:57:30–2:02:30, 2:05:00–Ende (2:19:20), vG 0:00–0:10, v5 0:00–0:10. Nicht durchgesehen: vG 2:02:30–2:05:00, vG 0:10–1:22, v5 0:10–2:56. (Teils überholt durch „Nachtrag 2“ unten.)
- **Nachtrag 2** (Einzelbilder, Bericht „Nachtrag 2“): Zählregel [B]: Kopf-LEVEL = 1 + Summe(Reihenstufe − 1), Maximum = 1 + Summe(Reihenmax − 1); stimmt bei allen Fenstern (Tontrichter 1+3+3+2 = 9).
  - Ziegelkiste vG 0:54:49, LEVEL 1/6: Kapazität 1/4 „40 → 80 Ziegel“ für 80; Sammelradius 1/3 „2,2 → 3 m“ für 100 [V].
  - Hantelbank vG 1:03:30, LEVEL 1/4: Trainings-XP 1/4 ×1 → ×1,25 für 100 [V]. Laufband vG 1:03:38, LEVEL 1/5: Trainings-XP ×1 → ×1,25 für 100; Bahnen 1/2 „1 → 2 Trainierende“ für 600 [V].
  - Taubenschlag v5 2:25:09, LEVEL 1/5: Schwarm 1/3 ×1 → ×1,5 für 2.000; Kapazität 1/3 ×1 → ×2 für 1.500 [V].
  - Goldschmiedetiegel v5 2:19:24, LEVEL 4/11: Hitzeverlust 2/3 3 → 2 %/s für 2.500 [V] (außerdem Tiegel 40 → 80 für 800, Gusszeit 1,5 → 1 s für 4.000, Ziegelbehälter ×2 → ×4 für 2.000, Mannschaft 2 → 3 für 1.500).
  - Passt schon (unverändert): Lehmtrichter, Ziegelblide (Katapult v5 1:45:36), Schlammschöpfrad (v5 2:37:52), Lehmbagger (v5 2:54:46), Schleifrad (Polierrad vG 2:04:51), Fayenceofen (Glasurofen v5 1:55:29), Brennofen (vG 2:02:52).
  - Weiter ohne Fenster: Greifarm, Nil-Wasserrad (nur Tooltip), Bänder, Palmenwippe, Ziegelspeicher, Teeküche.
  - Nachtrag 3 (v5 1:06–1:30 im 3-s-Raster): Handkurbel-Tooltip **ohne** F-Zeile („Erzeugt 8 U/min · 64 Belastung“, Überlast-Zeile, LMB kurbeln) [V v5 1:27:00] → keine Upgrades. Tempo-Zahnräder: „F … Verhältnis ändern“ öffnet nur den Regler „Drehzahlräder ×3“, kein LEVEL/KAUFEN [V v5 1:28:33]. Tretrad/Wellenaufsatz: kein Fenster gesehen.

## Wyzcorn-Shorts (Auswertung 07.12.2026 für 0.9.101, Bericht `build/video_frames/wyz/BERICHT.md`)
Vier kurze YouTube-Videos (Yqz8w8OUtvs, lli9-Mmzta8, Bq3jRw1-aTk, FpJR4V3I4h8), ohne Untertitel, nur aus Standbildern gelesen.
- Ventilator-Upgradefenster [V Bq3jRw1-aTk 0:18]: Fächerkraft +100 → +150 % für 60, Windreichweite 4,5 → 5 m für **50** (Gold 119 → 69 nach dem Kauf). → 0.9.101 eingebaut (vorher [A] 100).
- Bestätigt [V]: Polierstein Lehm 0/20, poliert 0/40, baubar für 96 (80 × 1,2); Freischaltungen Polierrad/Ritzbank 1.500, Fayenceofen 2.601; Amphore 8 kg für 250; Palmwedel 2,5-fach für 15; Lange Arme II 15 m für 100; Zusätzliche Hände I für 300; Sonnentrocknung I +20 % für 200; Shabti-Zauber I +25 % für 600; Geschmierte Rollen I +25 % für 400; Weite Reichweite I 9 → 12 m für 300.
- Offen, nicht eingebaut (nur ein Messpunkt oder unklar):
  - Kraft Lv 6: „9 Ziegel, 5,7 kg Lehm“ [V FpJR4V3I4h8 0:42]; bei uns 4 + 2 × 6 = 16 [A]. Ob Upgrades mitzählen, ist offen.
  - Tempo Lv 1/2/3: Höchsttempo 6,8 / 7,1 / 7,3 m/s [V lli9-Mmzta8 0:22–0:42]; unklar, ob Lauf- oder Laufbandtempo. Tempo-XP Lv 1 = 73, Lv 2 = 95. Kein Widerspruch zu Stärke Lv 1 = 122 [V]: Stärke und Tempo haben eigene Kurven (Nachtrag 0.9.104).
  - „Lifting Belt“ Lv 1/5: Trainings-XP ×4 für 300 [V FpJR4V3I4h8 0:21]; bei uns Kupfergewichte I ×2 für 60 [V vG]. Vermutlich anderes Spielstand-/Versionsbild.
  - Polierte Ziegel „×2 wert beim Setzen“ [V Yqz8w8OUtvs]; Gold +2 je Ziegel im Video [B].
- Nachtrag 0.9.102 (Bericht `build/video_frames/wyz/BERICHT2.md`): Stapel bei Stärke 0 „1/3“ [V WXyRdc0To78 0:43]; Stärke 0 → 1: „carry 4 bricks · 1.2 kg clay“, „Lv 0 · 0/60 XP“, danach „Lv 1 · 2/122 XP“ [V H7jvIwo_1Kw 0:16–0:42]. Mit Lv 6 = 9 → Stapel 3 + 1 je Stufe (eingebaut). Lehm je Stärke 1,0 / 1,2 / 5,7 kg (Lv 0/1/6) offen → 0.9.107: × (1 + 0,15·Stärke), Lv 6 mit Amphore I [A]. Bestätigt: Wagen 60 (30 Ziegel), Rollsteig 20, Ziegelkiste 40, Steinrampe 25 [V Bahfub7TLxA]; Lange Arme I 25 [V ERj1ZchTio0].
- Nachtrag 0.9.103 (Bericht `build/video_frames/wyz/BERICHT3.md`, Shabti/Koop/Sonne): Teeküche „210“ bei Besitz 1 [V T3XqYdXG8RQ 0:13,5] → ×1,4 eingebaut. Bestätigt [V]: Shabti-Markt Fayence 620 / Lapis 1.035 (1 Shabti), 3.240 / 5.405 (11 Shabti); Gong 40; Markt ab 400 Ziegeln; Profil Stärke 5 (218 XP), Tempo 6 (237), Ausdauer 4 (197), Geschick 5 (218); Tollpatsch 3× Stolpern; Polierstein-Upgrades Behälter ×1 → ×2 für 100, Schrubbzeit 0,35 → 0,28 s für 150; Laufband 60, Hantelbank 50, Krug 90, Spiegelecke 150, Liege 140; Schattendach 60 → 78; Koop 2–8 Spieler, Öffentlich/Freunde/Einladung, Passwort. Offen: „Am besten in“ Pflege 83 %, Schleppen 82 %, Lehm 82 %, Polierstein 80 % bei diesen Werten (bei uns 47–54 %); Polierstein-Crew „+80 %, speed ×0.8“, Siebschale „+89 %“ [V iGDwI-kL6FU, A8k0R3s2hg0, AzTQ_Kj9mD0]. Große Pyramide in der Spielliste mit x/16 Plätzen [V Q_-gyloeQU8 0:52] (bei uns 8, Nick).
- Nachtrag 0.9.104 (lange Streams vJ = M9KOlY7FN80, vR2 = lgNkG_Y2yrs; Bericht `build/video_frames/lang/BERICHT.md`): Waschpfanne Tempo ×1 → 1,25 (400) → 1,5 (1.500) → max 1,8; Gold/kg 4,0 → 4,6 (600) → 5,3 (2.500) → 6,0 (8.000); Tonkiste 12 → 24 für 800; Schale 120 → 250 für 600 [V vR2]. Wiege max ×3 [V]. Schmelztopf max 160 [V]. Shabti-XP Lv 12 = 329 [V vJ]. Spieler-Tempo „Stufe 28 · Höchstgeschwindigkeit 9,8 m/s“ [V vR2 1:07:07], Tempo Lv 27 braucht 314 XP [V, leicht unscharf, vR2 1:07:00]. 8 Shabti-Profile mit Werten und „Am besten in“ (z. B. S4 T6 A6 G8 → Pflege 99 %; S3 T5 A4 G4 → 79/79/79) – keine Formel ableitbar; Mannschaft = Summe der Einzelwerte [B]. Sänftenlift mit Upgrades (Höhe 10 → 16 Stufen für 500, Winde max ×3) [V].
- Nachtrag 0.9.105: Tempo-Punkte Lv 1/2/3 = 6,8/7,1/7,3 m/s [V Wyzcorn] und Lv 28 = 9,8 m/s [V vR2] passen auf 6,1 + 0,7·√Stufe (±0,01). Eingebaut als Faktor 1 + 0,115·√Stufe. Tempo-XP: 73 (Lv 1), 95 (Lv 2), 314 (Lv 27) → 15,6 + 57,4·√Stufe.
- Nachtrag 0.9.108 (Bericht `build/video_frames/BERICHT_STAERKE_LIFT.md`): Stärke-XP Lv 1 = 122 [V H7jvIwo_1Kw], Lv 6 = 295 [V vG 1:03:32], Lv 19 = 571 [V vT 0:09:42], Lv 51 = 1.022 [V vT 0:42:45]. Kurve round(36 + 86·Lv^0,62) trifft alle Punkte ±2 XP; Zwischenstufen [A]; Lv 0 = 60 [V]. Offen: Lehm Lv 51 = 19 kg bei 39 Ziegeln [V vT 0:42:45] passt nicht sicher zu unserer Lehm-Formel × (1 + 0,15·Stärke), Amphorenstufe unbekannt. Sänftenlift heißt im Original „Schlittenlift“ [V vR2 lgNkG_Y2yrs 0:58:52]: Stufe 5/8 aus der Gemeinschaftskasse, „Wegehöhe“ 10 → 16 Stufen für 500, „Windengeschwindigkeit“ ×3 = Maximum, braucht Wellenantrieb, Versetzen nur mit leerer, abgesenkter Kabine [V]; übrige Stufen und Preise unbekannt, nicht eingebaut.

## Nachtrag 0.9.111 (Stream vRU = Hqgj7KMQA8U, Auswertung build/video_frames/lang/BERICHT_RU.md)
- Taubenschlag-Fenster 4:07:40 („Stufe 4/7“): Kapazität ×2 → ×3 5.000; Reichweite ×1 → ×1,25 **2.500** [V]. Eingebaut als Upgrade Flugweite (×1; 1,25; 1,5), ×1,5 für 7.500 [A].
- Stempelpresse 3:27:52 („Stufe 3/5“): Tempo ×2,2 **8.000**, Prägeplatte 95 % **6.000** [V].
- Zahnradhand 4:05:25 („Stufe 2/5“): Reichweite 6 → 7,5 m 5.000; Tablett 24 → 60 Ziegel 800 [V]; noch nicht gebaut.
- Bestätigt: Stärke-XP Lv 5/6/15/19/22 = 267/295/497/571/622, Tempo-XP Lv 20–28, Lv 22 „25 Ziegel und 13 kg Lehm“ (Amphore I). Offen: Sonnenkalender Stufe 1→2 = 300 + 370 Lehmziegel bei 8.015 Ziegeln; Tempo Lv 38 = 10,1 m/s.

## Nachtrag 0.9.110 (Stream vPT = PTAFovzbW8Q, Auswertung build/video_frames/lang/BERICHT_PTA2.md)
- Belebungsformel (Team-Upgrade shabti_zauber) Stufe II kostet 2.500 [V vPT 0:44:09] (vorher [A] 1.800).
- Händlerkarte Goldwandlung: Preise 4.100/4.600/3.100/2.200 bei 12–19k Ziegeln [V] → Grundpreis 1.400 mit eigener Streuung ±40 % [A].
- Händlerkarte „Gerberhandschuhe“: 3 Ziegel pro Klick fürs Team, 1.150 Münzen + 320 polierte Ziegel bei 18.732 Ziegeln [V vPT 2:27:29]; Rangfolge Handbinden 2 < Gerber 3 < Goldfäustlinge 4.
- Stempelpresse, Ziegelbasar und übrige Bazar-Werte bestätigt.
- Noch nicht gebaut: Nil-Kai-Upgrades (Handelskarten 3→4 für 5.000, Wartezeit ×0,8 für 4.000, Liegezeit ×1,25 für 2.000 [V], Folgestufen unbekannt), Papyrus-Schuhe (Sprung +10 %), Kamel-Polsterschuhe (Last bremst 30 % weniger), Karte Shabti-Belebung +1, Bauplan Ziegelpresse; Straußenfeder-Fächer/Lehmfass im Bazar unklar.

## Nachtrag 0.9.112 (Stream vKL = qvPdY7jUZOI, Auswertung build/video_frames/lang/BERICHT_KL.md)
- Händlerkarte „Belebungsrolle“: Belebungsformel +1 Stufe für alle, 400 Münzen + 160 polierte Ziegel bei 9.221 Ziegeln [V 5:05:29] (vPT 1:43:09: 250 polierte).
- Handbinden: zusätzlich Sonnenhitze −40 % [V 5:06:29]. Palmwedel Stufe I 15 / ×2,5 [V]; Stufe II 3.000 / ×3,5 [A, vPT 0:44:09].
- Bestätigt: Bazarpreise (Amphore, Kupfergewichte, Trockenkunde II, Belebungsformel I, Talgachsen, Wurfarm I/II, Lange Arme II, Zusatzhände I/II), Händlerpreise Gerste/Thoth/Goldwandlung, Schlammrad-Fenster Level 1/11.
- Offen: Wurfarm-Fangwinkel ±95° (I) / ±120° (II), Setzweite +3 m (II); Palmwedel II „4,5 m, 8 Formen“; Sonnenkalender 300 + 370 Lehmziegel bei 8.015; Zutat Zwiebel+Rettich 1.600; „Schaft-Lifter“ (Antrieb-Bauplanseite 5:02:48).

## Nachtrag 0.9.117 (Streams vHA = LCyq4p38_-w, 53 min persisch, und vHK = UYNIo11qxqQ, Hiura Kuro, neue Partie 4–5 Spieler; Auswertung build/video_frames/lang/BERICHT_HIURA.md)
- Übernommen: Greifzange Stufe IV 20.000 [V vHA 0:43:19]; Doppelgriff Stufe III 12.000 [V vHA 0:43:19]; Händlerkarte „Flutsegen“ (Segen 10 Min., Formen trocknen 25 % schneller, 300 Münzen + 55 kg Ton bei ca. 11.600 Ziegeln) [V vHK 3:23:42], Name eigen.
- Bestätigt: Wurfarm II Fangwinkel ±120° [V vHA 0:43:19]; Schnitzkurve passt [V vHA 0:19:26–0:19:54]; Spieler-Lehm 3 × (1 + 0,15·Stärke) [V vHA 0:42:56]; Shabti-Preise Grundpreis × 1,18^n [V vHA 0:09:00]; Sonnenkalender 300 + 370, Zwiebel 1.600, Belebungsrolle 400 + 160 [V vHK].
- Offen: Teamfaktor T (Schichtbonus/Meilensteine) = 0,80 (vHA), 1,281 (vSE), 1,369 (vHK), Ursache unklar (Spielerzahl? [A]). Meilenstein-Prämien = T × b(N), b: 50→50, 100→100, 250→150, 350→200, 500–800→300, 1.000→400, 1.250–2.000→500, 2.300→600, 3.000→525, 3.500–10.000→375, 11.000→750, 12.000–16.000→1.500, 20.000/21.000→2.250 (ab 11.000 × Ziegelwert der Schicht); keine Prämie bei 2.500 und 11.500 [V vHK, vSE]. Tretrad-Mannschaft 2 → 3 Läufer für 1.500 [V vHA 0:34:17]. Ziegenmilch 1.850 bei ca. 11.600 [V vHK] gegen Cfg 3.600 bei 22.018.

## Nachtrag 0.9.116 (Streams vTI = LXg5AkYU3EQ und vSE = fFhYectuOH0, Auswertung build/video_frames/lang/BERICHT_TIER.md und BERICHT_SETO.md)
- vTI ist dieselbe Live-Sitzung wie vKL (Versatz ca. 2:00:39): keine neuen Händler oder Preise. Bestätigt: Glasurofen Glasurzeit Stufe II 7.000, Durchgang 1.500, Crew 4.000 [V vTI 2:40:33].
- Kupfergewichte Stufe IV: 6.000 Münzen für ×25 [V vSE 2:15:06] (vorher [A] 4.000 / ×20) – übernommen.
- Polierstein Level 3/5: Behälter ×2 → ×4 für 400, Reibzeit 0,28 → 0,2 s für 600 [V vSE 1:26:35]. Das Fenster zeigt nur 2 Karten und „Crew 1/2“: kein Mannschafts-Upgrade, fest 2 Plätze – übernommen.
- Laufband Trainings-XP ×1,25 → ×1,5 für 400 [V vSE 1:32:32] – bestätigt.
- Shabti-Marktpreise passen zu Grundpreis 350/525/875 × 1,18 je gehaltenem Shabti [V vSE 1:29:15, 1:37:01, 1:23:02, 2:10:02].
- Offen, NICHT eingebaut: Münzprämien bei Ziegel-Meilensteinen (25 → +64, 50 → +64, 100 → +128, 250 → +192, 500 → +384, 800 → +384, 1.000 → +512, 1.250 → +640, 1.500/1.750/2.000 → +640, 2.300 → +768, 3.000 → +672, 4.000–6.500 je +480; Regel unbekannt) [V vSE 0:17:57–2:15:04].
- Offen: Schichtbonus vSE 1,281 × Ziegel (Schicht 1: +3.332 bei 2.601; Schicht 2: +3.076 bei 2.401) gegen unser LAYER_BONUS_SHARE 0,8 × Ziegelwert [B, Widerspruch zu v2, zu prüfen].

## Nachtrag 0.9.120 (Stream s12 = M9KOlY7FN80, 2 Spieler, 10 h 28 min; Auswertung build/video_frames/s12/BERICHT.md, nicht im Git)
- **Wertungstafel der Krönung (2 Spieler)** [V]: Steinmetz +1.003.480 (23.426 Ziegel, davon poliert 4.038); Gold in der Wand +1.129.500 (3.765 Goldziegel); Veredelte Ringe ×24 +197.960; Gravierter Fries ×11 +95.040; Goldene Spitze +40.000 (×1,15); Goldkrone +7.500; Hieroglyphen-Galerie +734.568 (2.839 Skulpturen, Ø-Qualität 86); Friesmeister +22.000 (Schicht 15, 88 Friesziegel in Folge); Hauptarchitekt +2.500 (9.317 von Hand); Midas +2.500 (1.022 Goldziegel); Schreiber +2.000 (Skulpturenqualität 100); Schlammwurf-Meister +1.500; Katapult-Fan +1.500 (1.424 Salven); Mittelmanager +1.500 (22 Shabti gemietet); Bazar-Tycoon +1.000 (3.477.574 Münzen); Trostpreis +1.
- Rechnung [V, nachgerechnet]: Zwischensumme 3.242.549 × 1,15 (Goldspitze) × 1,1 (53 % Katapult) × 1,25 (Bauzeit 10:28) = 5.127.281; Rang S.
- **Zeitbonus nach Spielerzahl** (seit 0.9.120, `Prestige.TIME_TIERS`): Leitfaden F4llen 0.44.0 (Drittquelle) [V]; Bauzeit-Grenzen für ×1,5 / ×1,25 / ×1,0, darüber ×0,9: 1 Spieler 8:00 / 16:00 / 30:00; 2 Spieler 5:39 / 11:19 / 21:13; 3 Spieler 4:37 / 9:14 / 17:19; 4 Spieler 4:00 / 8:00 / 15:00. 5+ Spieler wie 4 [A].
- Belege für ×1,25: s12 (2 Spieler, 10:28 liegt zwischen 5:39 und 11:19) [V]; älteres Video 9 h 11 min (2 Spieler) → ×1,25 [V].
- Annahmen [A]: Stufen statt gleitendem Übergang; Spielerzahl = alle im Spielstand, nicht nur die bei der Krönung Anwesenden; Weltzeit statt „längster Spielzeit“. Die frühere feste Grenze von 12 h war [A] und entfällt.
- Noch nicht ausgewertet: Punkte 1–3 aus s12 und Stream s14 (lgNkG_Y2yrs).

## Nachtrag 0.9.121 (Teamfaktor T nach Spielerzahl, Streams s12/s14)
- Teamfaktor T (Schichtbonus = T × Ziegel × Ziegelwert, Meilenstein-Prämie = T × b(N)):

| Spieler | T | Beleg |
|---|---|---|
| 1 | 0,80 | [B s14] (3 Schichten), [V v2] |
| 2 | 1,0644 | [B s12] konstant Schicht 14–24; trifft 1.996/2.252/1.878/1.538/902 exakt (1,0645 träfe nicht alle) |
| 3 | 1,1727 | [A] Mittelwert aus 2 und 4 |
| 4 | 1,281 | [B vSE] 4 gleichzeitig online, T [V] |
| 5 | 1,369 | [V vHK], Spielerzahl 4–5 offen, als 5 gewertet [A] (nur so passt die Kurve) |
| 6–8 | 1,369 | [A] nicht hochgerechnet |

- vSE (fFhYectuOH0): 4 Spieler, T = 1,281 [V]. Belege (`build/video_frames/lang/BERICHT_SPIELERZAHL.md`, nicht im Git): Schicht 1 Top builders HACCHAAN 1.360 / BubbleCake 1.209 / matchka 21; Schicht 2 BubbleCake 1.286 / HACCHAAN 1.101 / SetoAsahi 14; vier Spieler gleichzeitig ab ca. 1:21 [B]. vLC = vHA (Solo, AliArena) → 1 Spieler 0,8 [B].
- Kurve abflachend: +0,264, +0,108, +0,108, +0,088. Offen: ob gleichzeitig Online oder alle je Beigetretenen zählen; ob vHK 4 oder 5 Spieler hatte.
- Meilenstein-Funde: s14 b(17.000) = 1.500, b(18.000) = 2.250 [V s14]; s12 b(22.000) = 3.000, b(23.000) = 4.500 [V s12], im Video 3.192 / 4.788 bei 2 Spielern (mit 1,0644 ergibt das 3.193 / 4.790, Rundung ±2 ungeklärt).
- Ziegenmilch-Preis: in s14 nicht gefunden (Frage offen: 1.850 bei ca. 11.600 [V vHK] gegen Cfg 3.600 bei 22.018).
