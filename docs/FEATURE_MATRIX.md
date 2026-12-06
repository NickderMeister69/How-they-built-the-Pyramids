# Feature-Matrix – Referenzspiel vs. Nachbau

> **Update 0.9.10:** Alle Anzeigenamen sind jetzt eigene (Liste alt → neu in `docs/NAMENSLISTE.md`). In dieser Matrix stehen in den älteren Zeilen noch die Originalnamen bzw. unsere früheren Namen, damit der Abgleich mit den Videos möglich bleibt. Globus und Weltrangliste am Spielende sind gestrichen (brauchen einen Server, 0-€-Budget).

> **Update 0.9.3:** Steinrampe (Reiter „Pyramide“). Neue, weichere eigene Sounds; Lautstärke für Effekte und Stimmen getrennt, Ton ganz aus.
>
> **Update 0.9.2:** Mechaniken und Werte bleiben am Original ausgerichtet; Kartentexte, Namensvorschläge und der Titel auf der Prestige-Karte sind jetzt eigene Formulierungen. Die Spalte „Original“ beschreibt weiter das Referenzspiel.
>
> **Update 0.5:** Förderbänder (Schilfband, Rampe, Splitter, Merger, Sortierer), Lagerhaus, Rollsteig, Kiste 40 mit Formen daneben, Arbeitsposten-Jobs schleppen/schlammen/bauen und Geschmierte Rollen – Namen, Texte und Preise aus den Bauplan-Menüs der Videos.
>
> **Update 0.4:** Shabti-System umgesetzt (siehe DEVELOPMENT_STATUS.md). Der Lohn ist auf Wunsch bewusst niedrig gewählt (1/3/6 Münzen pro Minute).
>
> **Update 0.2:** Viele zuvor unverifizierte Punkte sind jetzt durch die Videos belegt (Ziegel 2,5 m, Ziegelwert je Schicht, Steuerung, Ziegelbasar, Fitnessstudio, Baupläne, Monumente, Hitze, Shabti-Profil). Details: [REFERENZ_VIDEOS.md](REFERENZ_VIDEOS.md). Status siehe DEVELOPMENT_STATUS.md.
>
> **Nachbau-Ergänzungen (nicht im Original belegt):** Übersicht auf Tab (Team/Spieler/Produktion). Rein informativ, ändert kein Spielsystem.

Stand: 01.12.2026 · Referenz: *How They Built the Pyramids* (Pattez Games, Release 13.11.2026, Patch 0.43)

**Legende Quelle:** S = Steam-Shopseite (offiziell) · G = Steam-Community-Guide (Fan, Werte teils aus Spieldaten berechnet) · W = Fan-Wikis/Guides (teils widersprüchlich, niedrigere Verlässlichkeit) · B = eigene Screenshots im Ordner `Bilder/` (116×65-Vorschaubilder)

**Legende Status Nachbau:** ✅ umgesetzt & getestet · 🟡 teilweise · ⬜ offen

> Hinweis zur Quellenlage: Die offiziellen YouTube-Videos aus dem Master-Prompt konnten aus der Entwicklungsumgebung nicht abgerufen werden (YouTube-Rate-Limit). Viele Fan-Wikis zum Spiel wirken automatisch generiert und widersprechen sich teilweise; Werte daraus sind als „unverifiziert“ markiert.

## 1. Bestätigte Funktionen des Originals

| System | Bestätigter Inhalt | Quelle | Nachbau |
|---|---|---|---|
| Spieleranzahl | Online-Koop 1–8 Spieler, Singleplayer | S | ✅ getestet mit 6 gleichzeitigen Instanzen |
| Perspektive | Ego-Perspektive, schwebende Hände mit Werkzeug | S (Tag „First-Person“), B | ✅ |
| Pyramide | 26 Ebenen, 23.426 Ziegel, „65 m“ | S | ✅ 26 Ebenen / 23.426 Einzelziegel (Höhe s. unverifiziert) |
| Pyramidengeometrie | Ebene 1 = 2.601 Ziegel (51×51), Ebene 2 = 2.401 (49×49), Summe 5.002; Ebene 1 hat 200 Außenziegel, Ebene 2 192 | G (rechnerisch exakt konsistent mit 23.426 = 1²+3²+…+51²) | ✅ exakt so modelliert |
| Große Pyramide | 43 Ebenen, 105.995 Ziegel, bis 16 Spieler (Patch 0.42) | G, W | 🟡 Geometrie wählbar, Spielerlimit 8 |
| Ziegelherstellung | Nilschlamm/Lehm → Ziegel, Qualität verbessern | S | ✅ Grundkette |
| Startausrüstung | Lehmschale + Lehmformen | W (mehrere Quellen übereinstimmend) | ✅ |
| Lehmform | Starter-Form braucht 600 g Lehm, trocknet bis „Fertig“, LMB nimmt Ziegel | W (übereinstimmend) | ✅ |
| Transport | Selbst tragen, Freunden zuwerfen, eigene Wege nach oben finden; herabfallendes Material | S | ✅ Tragen, Werfen, Fallenlassen, Aufheben (physikalisch) |
| Ziegelgröße | Loser Ziegel passt in eine Form, etwa halb so breit wie ein Pyramidenfeld; in der Hand ein Ziegel rechts unter der Bildmitte, mehrere als Säule | v3 3:40, 6:14, 11:44 | ✅ 0.9.5 [B]: 1,15 m lose, Handziegel ≈ 1/5 Bildbreite |
| Gebäude versetzen | „E GEDRÜCKT HALTEN Aufheben“ mit jedem Werkzeug; Modell klein in der Hand, Vorschau grün/rot; LMB setzen, R drehen, Q halten einpacken; Inhalt bleibt | v5 0:21:29, 0:26:07; v2 1:06:29 | ✅ 0.9.5; **bei uns Taste T** (Nicks Wunsch, umstellbar); Haltezeit 0,5 s [B]; 0.9.6: roter Blockade-Hinweis ✅ (Gebäude rot, rote Säulen, Meldung mit Blocker, Anzahl und Tipp; Texte eigen); 0.9.24: Vorschau als durchscheinendes Modell statt Kasten ✅; 0.9.25: auch beim Bauen mit dem Hammer (blau statt grün, rot wenn blockiert oder zu teuer) ✅ |
| „Launch“ | Freunde über die Pyramide katapultieren, Ziegel durch die Luft schicken | S | ⬜ (Trebuchet/Katapult geplant) |
| Stärker werden | Fähigkeiten verbessern, mehr tragen | S | ✅ Körpertraining: Stärke + Tempo |
| Shabti | Anheuerbare kleine Helfer für langweilige Arbeiten, müssen „glücklich“ gehalten werden | S | ✅ 0.4: Markt ab 400 (seit 0.9.36 Faltvorhang „öffnet bei 400 Ziegeln“ davor, verkaufter Platz als schräges Brett „VERKAUFT“ mit Käufername [V vG 0:07:24, v2 0:10:27]), Ton/Faience/Lapis, Profil, tragen/zuweisen, Arbeitsposten, Polierstein, Training, Lohn/Streik, Shabti-Zauber |
| Nil-Kai / Nilhändler | Boot legt am Kai an, 4 Min. Handelszeit, „DER NILHÄNDLER“ mit 3 Karten (Vergoldete Handschuhe, Ras Almanach, Sonnenobelisk), ANNEHMEN/VERWERFEN, Waren per Band oder von Hand | Video v5 2:26–2:28 | ✅ 0.8.6; seit 0.9.36 Bauplan im Reiter Transport (1.500, frei ab 2.000 Ziegeln [V vI 0:46:42], einer pro Team [A], nur am Ufer ≤ 3 m [A]; Annehmen verlängert die Abfahrt auf mindestens 6:00 [V/B]; HUD-Lieferkarte rechts oben [V vT 0:39:17]; seit 0.9.37 bei vollständiger Lieferung grün „GELIEFERT!“ für 2 s [V vT 0:39:25–29, Dauer B]); seit 0.9.41 lässt sich der Kai mit der Tragen-Taste versetzen [V „B Move“], absetzen nur am Ufer, beim Tragen warten Boot und Zähler [A]; Preisschwankung ±20 % und keine Erstattung sind [A]; seit 0.9.38 wachsen die Münzpreise mit den gesetzten Ziegeln (M(Z) = 120 + 0,0513·Z [A aus 3 Punkten]) |
| Weitere Händlerkarten | Segen 10 Min. (Shabti-Lernen ×2, Bänder +25 %, Glasurofen/Tiegel), Leinenhandschuhe 2/Klick, Trainingsgerät +1, Schuhwerk 5 %, Gerste/Ziegenmilch/Sirup, Proviant-Kiste | vI 0:47:24, v2 0:55:24, vS 0:58:47, v5 2:58:12 | ✅ 0.9.17 (3 zufällige Karten je Besuch), Proviant-Kiste seit 0.9.18, Bedienen aus der Hand und R selbst trinken seit 0.9.21 (Taste fürs Bedienen [A]); Preise wachsen seit 0.9.38 mit den gesetzten Ziegeln [A], seit 0.9.39 werden Münzen, Ton und Lehmziegel je Besuch neu gemischt [V/A]; „30 % heißer“ [A] |
| Shabti-Spezialgebiete | – (nicht im Original gesehen) | Spielerwunsch | ✅ 0.8.6 als **eigene Ergänzung**: 8 Spezialgebiete (★). „Neu würfeln“ wurde 0.9.35 durch den Gong aus dem Video ersetzt |
| Shabti-Markt in der Welt | 3 Podeste mit schwebenden Schildern (Name, „MATERIAL · Preis“, Eigenschaften ±), verkaufter Platz bleibt bis zur Erneuerung leer, „Neue Gesichter in m:ss“, Gong (40, dann 60), LMB kauft direkt in die Arme, F Profil | V (v2 0:09:41–0:10:36, vT 0:17:49–0:19:52) | ✅ 0.9.35: Ton/Fayence/Lapis/**Gold** frei gemischt (Häufigkeit [A]), Startwerte nach Profilen [V], Preis = Grundpreis × 1,18^gekaufte [B], Gong ×1,5 je Läuten [B/A], Umbenennen und „#N · von X für P“ im Profil. Stimme (Mikrofon) ⚪ nicht geplant |
| Reiter „Spaß und Chaos“ | 9 Karten: Peitsche des Aufsehers, Conga-Trommel, Bastet, Sänfte des Pharaos, Horn des Pharaos, Palmenschleuder, Tonkatapult, Ziegeltribok, Taubenschlag | Video v5 0:54:06 | 🟡 0.8.9/0.9.0: Peitsche (mit Protest), Horn, Bastet, Palmenschleuder, Tonkatapult, Ziegeltribok, Taubenschlag, Conga-Trommel ✅ (0.9.1); Horn erst ab 500 Ziegeln ✅ (0.9.7); Sänfte (eigener Name „Prunksänfte“) ✅ 0.9.7 mit geschätztem Ablauf [A] – im Video nie benutzt |
| Reiter „Pyramide“ | 6 Karten: Steinrampe, Maurermeißel, Gerüstplattform, Breite Gerüstplattform, Schlittenaufzug, Ziegeltribok | Video v5 0:25:00 | 🟡 0.9.0: Maurermeißel, Ziegeltribok ✅; 0.9.3: Steinrampe ✅; 0.9.4: beide Gerüstplattformen ✅ (bei uns „Baugerüst“/„Breites Baugerüst“, Folgepreis ×1,08 [V]); 0.9.5: Schlittenaufzug ✅ (bei uns „Schrägaufzug“, 200 [V]; Benutzung in keinem Video zu sehen → Tempo und Aussehen [A]) |
| Spielende | Schicht-Banner mit Bonus, Schlussstein „TO THE SUMMIT“, „Name your pyramid“, Prestige-Tafel mit Posten, Auszeichnungen, Multiplikatoren und Rang; danach Mutterschiff „PACK UP THE CAMP“ und Globus mit Weltrangliste | Video v2 72:30–75:55 | ✅ 0.8.7/0.8.8: Banner, Krönung, Prestige-Tafel, Mutterschiff mit Lagerabbau und Abflug; 0.9.20: Zierband (Original „Frieze Master“, 30 Friesziegel in Reihe auf Schicht 6 [V v2 1:14:04], bei uns ab 20 [A], leuchtet auf der Pyramide); Globus/Weltrangliste nicht machbar ohne Online-Dienst |
| Automatisierung | Produktion bauen, verbinden, automatisieren | S | 🟡 Lehmtrichter, Formen → Kiste daneben, Förderbänder, Lager, Shabti-Jobs; Antrieb offen |
| Nach der Pyramide | Monumente errichten, Segnungen erhalten | S | ⬜ Phase 8 |
| Münzen | Platzierter Ziegel zahlt Ebenenwert × Material (1/2/5/30) | G | ✅ (Ebenenwert-Formel s. unverifiziert) |
| Steam-Features | Achievements (18), Cloud, Family Sharing | S, W | ⬜ (kein Steam) |

## 2. Noch nicht eindeutig verifizierte Funktionen

| Thema | Was Quellen behaupten | Quelle | Umgang im Nachbau |
|---|---|---|---|
| Steuerung | 1 Hände, 2 Lehmschale, 3 Baumeisterhammer; LMB schöpfen/nehmen/setzen; RMB Baupläne; E Form aufheben/Trebuchet feuern; F Suche/Shabti-Profil; Q Tab wechseln; R drehen; Enter Chat | W | ✅ so übernommen; RMB mit Händen = Werfen ist **eigene Annahme** |
| Ziegelgröße / 65 m | 26 Ebenen × 2,5 m = 65 m würde 2,5-m-Ziegel bedeuten | S + Rechnung | Ziegelkante 1,25 m (`Cfg.BRICK`), eine Konstante |
| Ebenenwert | „layer value“ unbekannt | G | Annahme: Ebene n zahlt n Münzen |
| Trocknungszeit | keine Zahl gefunden | – | Annahme 20 s (`Cfg.DRY_TIME`) |
| Stapelgröße/Training | Basiswert und Kosten unbekannt; Koloss gibt +3 (golden +33) | G | Annahme 4 + 2/Stufe, Kosten 30·1,8^Stufe |
| Lehmtrichter | 40 kg, 3,5 m Reichweite | W | ✅ Werte übernommen, Füllrate angenommen |
| Standventilator / Lehm-&-Form-Ofen | beschleunigen Trocknung im Wirkbereich | W | ✅ Ventilator (seit 0.9.36 Luftkegel als Kreissektor am Boden in der Vorschau, ±60° [A]; seit 0.9.37 auch beim Tragen eines Formgestells: Kegelkanten gebauter Ventilatoren als Linien und Scheibe am Fuß [V v5 0:11:20]); Ofen offen |
| Bauplan-Preise | Polierstein 80 (ab 300 Ziegeln), Glasurofen 2.000 (ab 2.601), Wasserrad 1.600 (ab 3.500), Blasebalg 900, Siebschale 250 (ab 5.002), Goldtiegel 1.500, Druckpresse 4.000 (ab 6.000), Tonschöpfer 3.000 (frei ab 6.000, v5 2:45:58), Goldwiege 2.500 (ab 9.236) | G | 🟨 0.7: Polierstein (seit 0.9.39 nach Video: Lehm 20 → poliert 40, Upgrades Behälter ×2 (100) und Schrubbzeit 0,35 → 0,28 s (150) [V]; seit 0.9.40: feste Arbeitsplätze mit Blick zum Stein (seit 0.9.42 auch am Schleifrad: bis 4 Stehplätze an den Speichenenden, schieben in Drehrichtung [V v5 1:09:48]; Waschpfanne: Stehplatz auf einem Ziegelpodest an der Schmalseite [V vT 0:19:48]), Mannschaft 1 → 2 Plätze (Upgrade „Mannschaft“, 250 [A]; [V v5]), Shabti sitzt auf einem Hocker-Brett (eigenes Aussehen, im Original steckt der Unterkörper im Hocker [B vI 0:28:24]), Stielschrubber im Sitzen), Polierrad 1.640, Schreiberbank 900, Glasurofen 2.800 (seit 0.9.29 2.000 × 1,4; seit 0.9.30 mit Welle bis ×2), Druckerpresse 4.000 umgesetzt; 0.8: Siebschale (Minispiel WIRBEL), Goldschmiedetiegel (Hitze, Upgrades), Goldtruhe, Wiegesieb umgesetzt; 0.9.47: Goldsplitter fahren auf Bändern von Siebschale/Wiegesieb in die Goldtruhe [V v5 1:47:41], Aussehen auf dem Band [A], Bänder bringen Ton in die Siebe [A]; 0.9.8: Upgrades (F) für Glasurofen, Druckerpresse, Siebschale, Wiegesieb, Prägequalität 85–100 %, goldener Ziegel in der Form; 0.9.12: Tonschöpfer (bei uns „Lehmbagger“) nach Video umgebaut, 3.000; 0.9.14: Folgepreise mit eigenem Faktor je Bauplan [V] für 10 Baupläne (Formgestell, Wedelständer, Polierstein, Gold, Kiste, Speicher, Rampe), Rest fester Aufschlag [A]; 0.9.17: sieben weitere (Lehmhaufen, Arbeitsposten, Schlammschöpfrad, Schüttelsieb, Brieftaubenturm, Tretrad, Strömungsrad), Formgestell 60, Lehmtrichter 150 ×1,25 [A]; 0.9.22: Schlammschöpfrad nach Video (schöpft ohne Welle 15 kg/min, zwei Läufer ×4, Welle ×U/min/5,66, vier Upgrades bis Stufe 11); 0.9.51: Polierrad Stufe 1 Polierzeit 600 und Behälter 300 [V vG 1:44:50], Ziegeltribok mit Upgrades Korb/Salve/Schützen/Reichweite (LEVEL x/9, Stufe 1 [V vS 0:48:04], Stufe 2→3 [A]) und Shabti-Schützen, glasierter Ziegel 5 Münzen [V vS 0:47:58]; 0.9.52: Arbeitsposten mit Upgrades (Plätze 2→3 für 250, Arbeitsradius 14→18 m für 300, Grundradius 14 m [V vG 0:41:01]; Regler „Arbeitsbereich“ 4 m bis Radius fehlt noch), Glasurzeit Stufe 2→3 1,4 s für 7.000 [V vS 1:00:45], Basar Kupfergewichte III 1.500 [V vG 1:40:20], Trockenkunde II 800 [V], Greifzange III 450 [V vS 0:35:15], Freischaltschwellen Antrieb (2.500/2.800/3.000/3.200/3.500 [V vS 0:31:45]) und Brennofen 800, Schlammrad 1.500, Topfblasebalg 3.600 [V vG 0:46:20] |
| Verkauf | innerhalb 60 s 100 %, danach 50 % | G | ✅ |
| Startausstattung | erst ab 1.000 Ziegeln entfernbar | W | ✅ |
| Energie | Wasserrad 8 rpm / 256 Last; Wellen, Getriebe, Speed-Cogs, Überlast | G, W | ⬜ |
| Förderbänder | Band, Splitter (3 Ausgänge), Merger, Sorter mit Regeln | W, V | ✅ 0.5: Schilfband 3, Förderrampe 15, Splitter 40, Merger 40, Sortierer 90 [V]; Tempo/Abstand [A]; Ziegel, Tonklumpen, Goldsplitter (0.9.47); 0.9.48 Sackgassen-Hinweis am Bandende [V v3 0:30:26] |
| Shabti-Details | Lohn pro Minute aus Teamkasse, Streik bei leerer Kasse, Arbeitsposten (Sammeln/Bauen), Werte Stärke/Tempo/Ausdauer/Geschick/Gebet, Merkmale, Mittagsherd-Getränke | G, W | 🟡 Lohn/Streik/Arbeitsposten/Werte umgesetzt; Lohnhöhe und Preise geschätzt [A]. **0.9.19:** 16 Eigenschaften mit Wirkung nach Video (9 neu, 5 angeglichen; seit 0.9.29 auch „Wasserscheu“, seit 0.9.46 „Trippelschritt“, seit 0.9.49 „Schwindelkopf“ = Afraid of Heights mit Wirkung [A Webquelle]), Shabti-Schnitzdauer 50 s [A Webquelle], Nickerchen und Stolpern (Häufigkeit [A]), seit 0.9.23 auch als Haltung der Figur zu sehen (eigenes Aussehen); nicht übernommen: Wurfmaschinen-Tempo, Gewicht in den Armen, Scheu vor Wurfmaschinen (Mechanik fehlt). Getränke für Shabti nicht belegt (Teeküche nur für Spieler, siehe eigene Zeile) |
| Teeküche (Original-Name übersetzt „Mittagsherd“) | 150 Münzen, Teamvorrat (Wasser frei, Händlerware grau), zwei Zutaten, Gieß-Minispiel (LMB/RMB/Leertaste, Strich und Musterfarbe, Güte in %), Brauen mit Pusten, Tablett mit 4 Gläsern, Bauch voll nach 2 Gläsern, Rezeptbuch mit 6 Einträgen, Getränke-Segen mit Nebenwirkung | Video v2 0:55:46–0:56:50 | 🟡 0.9.7: Ablauf und Wirkungen umgesetzt, Namen eigen; Zutaten-Zuordnung, Dauer, Brauzeit geschätzt [A]; Händlerware und ihre drei Rezepte fehlen; Shabti trinken nicht |
| Peitsche des Aufsehers | Werkzeug 4 in der Hotbar, Griff mit Goldkappe und Lederschnur; Wirkung im Video nicht erklärt | V (v5 2:22:45) | ✅ 0.8.2, Wirkung [A]: Shabti 8 s lang +50 %; ✅ 0.9.33 Bauplan in „Spaß“, jeder kauft seine eigene (40 ×1,25) [V vT 1:05:14], Zurufe mit Sprechblasen |
| Königlicher Wagen | 60 (×1,3), schiebt 30 Ziegel; Upgrade-Fenster Lv 1/8: Kapazität 30 → 60 (150), Räder ×1 → ×1,08 (300) | V (vT 0:27:46, v5 1:00:54) | ✅ 0.9.33 als „Ziegelwagen“; weitere Stufen [A] |
| Gebetsmatten an Monumenten | Stufe n/3, 2 → 3 → 4 Matten (Ptah 1.500, Sphinx 9.000); betende Shabti verstärken den Segen („+189 % · Segen +19 %“) | V (vT 0:43:21) | ✅ 0.9.34 – Details und weitere Abgleiche in docs/VIDEO_DETAILS.md |
| Lehmhaufen, Tonschöpfer, Ton auf Bändern | „Lagert 40 kg Ton; Bänder füllen es und tragen ihn ab“ (ab 400); Tonschöpfer „antreiben und eine Fabrik füttern“ (ab 6.000); Tontrichter 20 kg | V (v5 0:04:54, 0:21:30, 0:26:06) | ✅ 0.8.5; Klumpengröße 1 kg [A]. 0.9.12: Tonschöpfer („Lehmbagger“) legt keine Klumpen mehr auf Bänder, sondern wirft wie im Original in Formen und Trichter (1,2 kg/s bei 16 U/min, Fahrer nötig, 4 Upgrades) [V v5 2:45–2:56] |
| Ziegel ohne Stütze setzen | nicht belegt; Wunsch Nick | – | ✅ 0.8.5 für Spieler (Shabti bauen weiter von unten) |
| Third-Person, Schattenhütte | nicht im Original (Wunsch Nick) | – | ✅ 0.8.2 als markierte Ergänzung |
| Monumente | Obelisk 151 (Trocknung +25 %), Anubis 228 (Laufen/Klettern +12 %), Tempel 407 (Veredeln +25 %), Sphinx 460 (Münzen +15 %), Koloss 755 (+3 Ziegel/Stapel); bessere Ziegel segnen mehr | G | ✅ 0.8.2: alle 5, Segen nach Ziegelqualität, Baukosten Tempel 1.500 [V], Sphinx 2.500 und Koloss 4.000 [A] |
| Goldenes Ereignis | ab 200 Ziegeln alle 150–300 s ein Goldziegel, 90 s Zeit, ×30 | G | ⬜ |
| Schnitzen | Wert-Faktor auf jede Ziegelart je nach Qualität 0–100 % (×0,5 … ×3,0), Minispiel Hieroglyphe nachfahren | V | ✅ 0.9.43: Faktor-Kurve, Qualität je Ziegel, Ritzbank nimmt jede Art; 0.9.44: Minispiel Vorlage nachfahren (breiter/feiner Meißel, Enter fertig, Stand bleibt). 0.9.45: Ein- und Ausgangsfach je 6 [V]. 0.9.46: Shabti schnitzen mit 62 % [V, ein Messpunkt]. Offen: Shabti-Schnitzdauer [A] |
| Wertung/Prestige | Punkte je Material, Multiplikatoren (Golden Skin, Hand-Made …), Zeitlimits | G | ⬜ |
| Menüs im Detail | Aufbau von Bauplan-Menü (Tabs), Shabti-Markt, Gold-Menü | W, B | 🟡 Bauplan-Menü mit Tabs/Q-E/F-Suche; exaktes Layout unbekannt. 0.9.13: Karten im Reiter „Ton und Formen“ mit eigenem, gezeichnetem Bild (keine Originalbilder). 0.9.15: auch „Gold“ und „Veredeln“ (18 Bilder), dazu ein eigenes Symbol je Reiter. 0.9.16: alle Reiter, jeder sichtbare Bauplan (62) hat ein eigenes Bild. 0.9.32: Kartenreihenfolge je Reiter nach Video vT (`Cfg.PLAN_ORDER`, `Cfg.plans_in`), Lehmhaufen von „Ton und Formen“ nach „Transportieren“ [V vT 0:27:46]; Reiter „Ton und Formen“ im Video nie geöffnet, Reihenfolge dort unbelegt |
| Upgrade-Fenster je Bauteil | F öffnet bei jedem Bauteil ein Fenster mit Info; Upgrades nur, wo belegt | V (vT) | 🟡 0.9.32: `PolierradMenu` zeigt bei jedem Bauteil den Info-Text, ohne Upgrades „lässt sich nicht verbessern“ (ggf. Mannschaft x/y); Shabti-Profil beim Tragen bleibt. Goldschmelze: Vergoldedauer Stufe 1 = 1.000, Ziegelablage Stufe 1 = 500 [V vT 0:06:12] |
| Topfblasebalg-Upgrades | Luftstrom und Reichweite, Stufe 1/5 | V (vT 0:29:00) | 🟡 0.9.32: Luftstrom ×1 → ×1,3 (1.200) → ×1,6 [A] (3.000 [A]); Reichweite 4 → 5,5 m (900) → 7 m [A] (2.400 [A]); Grundreichweite 4 m [V]. Seit 0.9.38 heizt der angetriebene Blasebalg Goldtiegel im Kegel bis 100 % [V vT 0:28:37]; seit 0.9.39 heizt höherer Luftzug den Tiegel schneller an [A] |

## 3. Technische Umsetzung im Nachbau

| Bereich | Umsetzung | Datei |
|---|---|---|
| Engine | Godot 4.7.2 (MIT, kostenlos), Forward+, Jolt-Physik | `project.godot` |
| Pyramide | `PackedByteArray` (1 Byte/Zelle, Material), Stützregel, Ebenenzähler | `scripts/core/WorldState.gd`, `PyramidLayout.gd` |
| Rendering | 1 MultiMesh pro Ebene (GPU-Instancing), unplatzierte Instanzen auf Skalierung 0 | `scripts/world/PyramidRenderer.gd` |
| Kollision | Einzelboxen nur für Ebenen im Bau, fertige Ebene = 1 Box; nie simuliert | `PyramidRenderer.gd` |
| Netzwerk | ENet Listen-Server, Server-Autorität (req_* → ev_*), Snapshot bei Beitritt, danach nur Deltas | `scripts/world/World.gd` |
| Konflikte | Server verarbeitet Anfragen sequentiell; zweite Platzierung derselben Zelle wird abgelehnt | `World.req_place` |
| Physik-Sync | Lose Ziegel simuliert nur der Host, 20 Hz Posen an Clients, „settle“-Nachricht beim Einschlafen | `World._broadcast_loose` |
| Speichern | JSON + Deflate/Base64 für die Pyramide, .tmp → .bak → Rotation, Autosave 60 s, Migrationshook | `scripts/core/SaveSystem.gd` |
| Reconnect | Inventar ist an den Spielernamen gebunden; „Erneut verbinden“-Button | `Main.gd` |
| Join-Code | IPv4+Port → 10-stelliger Code (z. B. `AFQS2-TZTHZ`) | `scripts/core/JoinCode.gd` |
| Konsole (0.9.9, eigene Erweiterung, nicht im Original) | Der Host darf sie immer benutzen, Gäste nur, wenn er sie freigibt (Einstellungen → Spiel, Standard aus; seit 0.9.11). Taste Strg+K (vorher ^). Server prüft jeden Befehl, Eingriffe erscheinen für alle im Ereignisfeld. Befehle: hilfe, geld, karten, karte, haendler, befreien, speichern, zurueck (Sicherung) | `scripts/core/ConsoleCmd.gd`, `World.req_console`, `docs/KONSOLE.md` |
