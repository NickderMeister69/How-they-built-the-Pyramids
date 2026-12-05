# Video-Details: Platzierung, Märkte, Gebetsmatten (Stand 05.12.2026)

Gesammelte Funde aus den Referenzvideos für den Umbau ab 0.9.34. Die Einzelberichte mit Standbildern liegen unter `build/video_frames/` (nicht im Git):

| Thema | Einzelbericht |
|---|---|
| Platzierung | `platzierung/BERICHT_PLATZIERUNG.md` |
| Shabti-Markt | `markt/BERICHT_SHABTI_MARKT.md` |
| Ziegelbasar und Nil-Kai | `markt/BERICHT_MAERKTE.md` |
| Monumente | `vT/BERICHT_vT.md` 3.6 |
| Web-Recherche | `web/BERICHT_0934.md` |

**Kennzeichnung:** [V] im Bild lesbar, [B] beobachtet oder abgeleitet, [A] Annahme.

**Video-Kürzel:**

| Kürzel | Video-ID | hochgeladen |
|---|---|---|
| v5 | g4vUBZ2sdNc | 28.11.2026 |
| v2 | HMlOe4Uk3bA | |
| v3 | VYJcqSnMb9o | |
| vG | GVfMKFmRMow | |
| vI | _IeH21HMqcY | |
| vS | s9tnORyvLQc | |
| vT | t7KuT3rcpVM | 04.12.2026 |

vT ist das neueste Video und gilt bei Widersprüchen.

Wortlaute aus den Videos stehen hier nur als Beleg. Im Spiel formulieren wir alle Texte selbst.

Status: ✅ = umgesetzt in der genannten Version, 🔜 = geplant, ⚪ = bewusst anders oder offen.

## 1. Platzieren mit dem Hammer

| Original | Beleg | Bei uns | Status |
|---|---|---|---|
| Keine Gitterlinien. Gebäude stehen bündig, Bänder und Wellen in Feldern (3 je Feld). | [B] v5 0:11:20, [V] v2 0:29:35 | Gebäude mit `grid` rasten auf Felder ein; Bänder und Wellen in Feldern | ✅ |
| R dreht, Schrittweite nicht gesehen | [V] v2 0:29:20 | R = 90° | ⚪ [A] |
| Vorschau in voller Größe: grün = frei, rot = blockiert | [V] v5 0:11:20, vS 1:18:52 | 0.9.34: grün statt blau. Die Vorschau nutzt jetzt denselben Weg wie der Server (`place_spot`): Einrasten, und Kisten/Lager dürfen auf die Pyramide. | ✅ 0.9.34 |
| Tooltip „<Name> bauen · <Preis>“, R drehen | [V] v5 0:16:04 | „Wedelständer bauen · 40“, Linksklick Bauen, R Drehen | ✅ 0.9.34 |
| Formgestell-Vorschau zeigt den Trockenfaktor an der Stelle | [V] v5 0:11:20 | „Hier trocknet es ×2 schneller“ / „Hier hilft nichts beim Trocknen“ | ✅ 0.9.34 |
| Ventilator-Vorschau: „+100 % · 4,5 m · würde N Formen erreichen“, Kegel als Linie am Boden | [V] v5 0:16:04 | Text ✅, Reichweite 4,5 m statt 5 m. Kegel als Kreissektor am Boden seit 0.9.36 umgesetzt (±60° [A]). Seit 0.9.37 auch beim Tragen eines Formgestells: nur Kegelkanten und Scheibe am Fuß gebauter Ventilatoren, ohne Füllung [V v5 0:11:20]. | ✅ |
| Wurfgerät-Vorschau: Salvenreichweite | [V] vS 1:19:04 (104 m, ausgebaut); Web 63 m Grundwert [B] | „Wurfweite 30 m“ [A] | ⚪ Wert offen |
| Meldung „etwas im Weg“ und „zu nah an der Pyramide“ | [V] vT 0:34:28, 0:52:30 | Eigene Begründungen: „Hier steht etwas im Weg.“, „Zu dicht an der Pyramide.“, „Hier fehlt fester Boden.“, „Das ist schon der Fluss.“ Vorher hieß es überall nur „Hier ist kein Platz.“ | ✅ 0.9.34 |
| Bauplan bleibt nach dem Bauen aktiv; Monumente beenden ihn | [V] v5 0:16:08, [B] v2 0:29:26 | Schon so (`unique` → Plan endet) | ✅ |
| Mittelklick mit Hammer auf Gebäude/Band/Welle übernimmt den Bauplan samt Drehung | [V] v5 0:12:00 | Neu | ✅ 0.9.34 |
| Leiste unten „LMB bauen · R drehen · RMB Baupläne · Q halten abreißen“ | [V] vT 0:34:28 | Leiste mit Linksklick, R, Rechtsklick, Esc | ✅ |
| Bänder: ziehen, „N Felder · Preis“, R andere Ecke, Strg umkehren, Mausrad Ebene, Rampe braucht 2 gerade Felder | [V] v2 0:29:35, vS 1:21:41 | Schon so | ✅ |
| Abriss: Q halten, Staubwolke, Erstattung im Tooltip „+Betrag“ | [V] vS 1:21:31 | Schon so | ✅ |
| Funken beim Bauen | [B] vI 0:50:49 | – | ⚪ |

## 2. Shabti-Markt

| Original | Beleg | Bei uns (0.9.34) | Status |
|---|---|---|---|
| Schilfstand mit Strohdach, bunte Würfel an Seilen, Theke mit Paneelen, Gong rechts auf der Theke | [B] v2 0:10:03, vT 0:19:14 | Stand mit gestreiftem Dach und Schild, Gong im Holzrahmen rechts (eigene Farben) | ✅ 0.9.35 |
| 3 Podeste mit Figuren in Materialfarbe | [V] | 3 helle Podeste, Figuren in Materialfarbe | ✅ 0.9.35 |
| Schwebende Schilder über jeder Figur: Name (Materialfarbe), „MATERIAL · Preis“ (Preis gelb), Eigenschaften grün „+“ oder rot „−“ | [V] vT 0:17:50 | Label3D je Platz: Name, „MATERIAL · Preis“, Eigenschaften ±; ganzes Schild in Materialfarbe (Label3D kann nur eine Farbe) | ✅ 0.9.35 (Farbe je Zeile ⚪) |
| Verkaufter Platz bleibt bis zur Erneuerung leer, mit Schild „verkauft“ und Käufername | [V] v2 0:10:27, vG 1:38:39 | Figur weg, Schild „verkauft · Name · an Käufer“ | ✅ 0.9.35 |
| Erneuerung alle 5:00, Anzeige „Neue Gesichter in m:ss“ über dem Stand, Meldung bei Erneuerung | [V] v2 0:09:57, 0:14:50 | 300 s, Anzeige über dem Schild, Meldung im Verlauf | ✅ 0.9.35 |
| Gong: LMB läutet neue Gesichter für 40, später 60 Münzen; Funken. Der Zähler setzt sich wohl nicht zurück. | [V] vT 0:17:49, 0:19:24 | Gong in der Welt, 40 × 1,5 je Läuten [B/A], Timer läuft weiter, eigener Gong-Klang | ✅ 0.9.35 (Funken ⚪) |
| Materialien Ton, Fayence, Lapis, **Gold**, frei gemischt, keine Freischaltung nach Ziegeln. Markt öffnet bei 400. | [V] v2 0:09:41 (Gold bei 415) | 4 Stufen, Häufigkeit 40/30/20/10 % [A] | ✅ 0.9.35 |
| Preis = Grundpreis × 1,18^(gekaufte Shabti). Grundpreise Ton 350, Fayence 525, Lapis ~875, Gold 1.400. | [B] aus 8 Preisen | so umgesetzt, nach jedem Kauf neu bepreist | ✅ 0.9.35 |
| Startwerte Ton 2–6, Fayence 4–8, Lapis 6–10, Gold 8–12. Gold hat 3 gute Eigenschaften, Ton oft schlechte. | [V] Profile | so umgesetzt (Gold: Spezialgebiet + 2 gute) | ✅ 0.9.35 |
| Tooltip auf der Figur: „LMB kaufen · Material · Preis“, F Profil, rote Zeile bei Geldmangel | [V] v3 0:30:06 | „Linksklick Kaufen · Preis“, F Profil, „Es fehlen N Münzen“ | ✅ 0.9.35 |
| Profil: Porträt, Name, Material · „im Angebot“, JETZT, WERTE mit Balken und XP, EIGENSCHAFTEN, AM BESTEN IN (3 %), KAUFEN/SCHLIESSEN | [V] v2 0:10:15 | vorhanden (ShabtiMenu) | ✅ (Feinschliff 🔜) |
| Gekaufter Shabti: Umbenennen, „#N · von X für N gekauft“, JETZT „Arbeitet am … · 84 %“, STIMME (Aufnahme) | [V] v2 0:10:36, vT 0:19:52 | Umbenennen (Eingabefeld), „#N · von X für P Münzen angeworben“ | ✅ 0.9.35; ⚪ Stimme (Mikrofon) |
| Nach dem Kauf liegt der Shabti sofort in den Armen. Hinweis zum Einsetzen. | [V] v2 0:10:27 | so umgesetzt, Hinweis als Meldung | ✅ 0.9.35 |
| Lohn und Streik nicht gesehen, Unterhalt über Rationen | [B] | Lohn je Minute (Nicks Wunsch: niedrig) | ⚪ bleibt |

## 3. Ziegelbasar

| Original | Beleg | Bei uns | Status |
|---|---|---|---|
| Rote Bude mit goldener Leiste, gestreifte Markise, Schild, Regal mit Krügen und Münzstapeln. Tooltip „E stöbern“ | [V] v3 0:27:17 | eigene Bude | ⚪ Aussehen eigen |
| Fenster: Team-Verbesserungen (5) und persönliche Upgrades (4), Etikett „Stufe n/m“ | [V] vG 0:07:12 | ✅ | ✅ |
| Ausgeschöpft: ganze Karte grau, Etikett „· MAXIMUM“, grauer Knopf (persönlich „im Besitz“) | [V] vT 1:00:38 | 0.9.34: grau, „MAXIMUM“ / „IM BESITZ“ | ✅ 0.9.34 |
| Gesperrt: graue Karte, „Freigeschaltet bei N Ziegeln“ mit Fortschrittsbalken. Doppelgriff I ab 120, Greifzange IV ab 7.211. | [V] vG 0:07:12, vS 0:35:24 | 0.9.34: `unlocks` je Stufe, der Server prüft | ✅ 0.9.34 |
| Zu wenig Geld: nur der Knopf wird grau | [V] | ✅ | ✅ |
| Erste Preise: Schweißband 60 (×2), Toneimer 35 (3 kg, 375 g / 0,15 s) | [V] vG 0:07:12 | 0.9.34: Kupfergewichte 60, Amphore 35, Stufe 1 = 3 kg / 375 g / 0,15 s | ✅ 0.9.34 |
| Kartennamen wechseln mit der Stufe (Schweißband → Bronzehanteln → Sphinx-Ausrüstung) | [V] vG/vT | fester Name | ⚪ |

## 4. Nil-Kai und Händler

| Original | Beleg | Bei uns | Status |
|---|---|---|---|
| Kai ist ein Bauplan (1.500, Reiter Transportieren, frei bei 2.000 [V vI 0:44:10; früher irrtümlich 3.000]), einer pro Welt, später gebaut | [V] vI 0:46:42, vI 0:44:10, v3 | Start-Gebäude (kostenlos) | ✅ seit 0.9.36 als Bauplan, alte Welten behalten ihren Kai; Versetzen („B Move“) offen |
| Plattform am Ufer mit Steg, Tisch, Waage, Säcken, Krügen | [V] vI 0:46:46 | eigenes Modell | ⚪ Aussehen eigen |
| Ohne Boot: „nächster Händler in ca. 2 Minuten“, Fenster mit Hinweis | [V] v5 2:26:30 | ✅ 120 s | ✅ |
| Ankunft: Meldung „Boot segelt den Nil hinauf“, Boot fährt sichtbar heran, Fenster schon offen („legt in 0:01 an“) | [V] vT 0:38:50–0:39:06 | Boot vorhanden | ✅ (prüfen) |
| Aufenthalt 3:54 bis 5:xx, Meldung 30 s vor Abfahrt | [V] vI 0:47:24, vT 0:43:49 | 240 s | ✅ |
| Händlerkarte: 3 Karten mit Farbstreifen je Art, Annehmen/Verwerfen, Fußtext | [V] vI 0:47:24 | ✅ | ✅ |
| **HUD-Karte „Lieferung“** rechts unter der Münzbox: Ware, Countdown (~6 min), wer wartet, bezahlter Betrag, „0 / 310 einfache Ziegel“ mit Balken | [V] vT 0:39:17, 0:39:23 | seit 0.9.36 da; seit 0.9.37 bei voller Lieferung grün „GELIEFERT!“ (Countdown weg, Zeilen „voll / voll“, Balken grün), nach 2 s weg [V vT 0:39:25–29, Dauer B]; Händler bleibt bis zur Abfahrt | ✅ |
| Münzanteil wird sofort beim Annehmen abgezogen | [V] vT 0:39:17 | prüfen | 🔜 |

## 5. Gebetsmatten an Monumenten

| Original | Beleg | Bei uns | Status |
|---|---|---|---|
| Upgrade „Gebetsmatten“ Stufe n/3: 2 → 3 → 4 Matten. Ptah 2 → 3 für 1.500, Sphinx 3 → 4 für 9.000. | [V] vT 0:43:21/26 | Preise: Stufe 1 = Bauplanpreis, Stufe 2 = dreifach [B]. Gilt für alle 5 Monumente. | ✅ 0.9.34 |
| Betende Shabti verstärken den Segen: Leiste „BETEN 3/3 · +189 % · Segen +19 %“, Kacheln +102/+55/+31 % | [V] vT 0:43:21 | Mannschaftsbonus (stärkster voll, dann 0,6, 0,4 …) / 10 als Faktor auf den Segen | ✅ 0.9.34 |
| Segenleiste „3 beten +19 %“ | [V] | HUD „· n beten +x %“ | ✅ 0.9.34 |
| Sie beten erst, wenn das Monument fertig ist | [V] Kartentext | Status „Wartet, bis das Monument gefüllt ist“ | ✅ 0.9.34 |
| Matten vor dem Monument | [B] | rote Webmatten in einer Reihe vor der Vorderseite | ✅ 0.9.34 (Aussehen eigen) |

## 6. Startlayout

Das Original-Startlayout [V/B] (v3 0:00:30–0:01:25, vG 0:07:07):
- Der Nil liegt quer hinter den Ständen.
- Ziegelbasar und Shabti-Markt stehen nebeneinander am Ufer, etwa 2–3 m auseinander [A].
- Lehmhaufen liegen am Wasser.
- Das Sonnensegel steht 15–20 m entfernt.
- Davor stehen 8–10 Formen und Wasserkrüge.
- Ein Wegweiser zeigt „Tongrube / Pyramide“.

Bei uns sieht es ähnlich aus. Die Abstände sind nur geschätzt, deshalb wird nichts geändert ⚪.
