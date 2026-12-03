# Bericht 0.9.19 – Shabti-Eigenschaften nach Video

Auftrag: „mach weiter“ → nächster Schritt laut `docs/UEBERGABE.md`: Shabti-Eigenschaften nach Video (offene Aufgabe 2).

## Grundlage (nichts Neues aus Videos ausgewertet)
`docs/REFERENZ_VIDEOS.md`, Abschnitt „Shabti-Eigenschaften“ (zweite Videoauswertung nach 0.9.8): 12 positive und 8 negative Eigenschaften mit Profiltext und Zeitstempel. Abgleich mit dem Nachbau stand dort schon unter „Abgleich mit dem Nachbau (Stand 0.9.8)“.

## Umsetzung
- `Cfg.SHABTI_TRAITS`: 16 Eigenschaften (vorher 7), Feld `opp` für Gegensätze. Neue Werte `TRAIT_*` [V] und `SHABTI_NAP_*`, `SHABTI_FORGET_*`, `SHABTI_STUMBLE_*` [A].
- `ShabtiSim`:
  - `trait_mult(sh, art)` bündelt die Wirkung je Arbeitsplatz (Zartgefühl, Schnitzhand, Breite Schultern, Hellwach/Schlafmütze, Schusselig).
  - `crew_mood(sh, crew)`: Taktgeber und Miesepeter wirken auf alle anderen am Platz.
  - `scarab_mult(crew)`: Glückskäfer.
  - `learn_trait`, `nap_every`, `paused`, `_idle_check` (Nickerchen, Innehalten), `_stumble` (Korb kippt).
  - `work_mult` nutzt `crew_mood`. `wage` ×0,5 bzw. ×2. `speed` bekommt Leichtfuß ×1,3 und Standfest ×1,3 auf der Pyramide.
  - `carry_cap` und `clay_cap` bekommen Breite Schultern +2 bzw. +300 g. `gen_offer` würfelt keine Gegensätze zusammen.
- `MachineSim.shabti_factor(sh, art, crew)` nutzt `trait_mult` und `crew_mood`. `crew_bonus` gibt die Mannschaft mit, die einen Platz hat. `PolierradMenu` zeigt die Anteile damit.
- `PowerSim._shabti_at` lässt eingenickte und gestolperte Shabti weg. Das Strömungsrad gibt Leichtfuß-Pflegern +15 %, ebenso `shabti_rpm` am Tretrad.
- `GoldSim`: Das Schüttelsieb rechnet mit dem Glückskäfer in der Mannschaft. Die Waschpfanne rechnet es je Shabti in `ShabtiSim._job_sieve`.
- Erfahrung (`wxp`) zählt in halben Punkten (2 je Schritt, Schwelle verdoppelt), damit +50 % ganzzahlig bleibt.
- Hilfe im Spiel (Absatz Eigenschaften), NAMENSLISTE, DEVELOPMENT_STATUS, FEATURE_MATRIX, TESTING. Version 0.9.19, Protokoll 35, Spielerdoku neu erzeugt (`docs/SHABTI.md`).

## Abweichungen und Annahmen
- **Nicht übernommen (Mechanik fehlt bei uns):**
  - Eye of Horus (Wurfmaschinen +25 %): Bei uns bedient kein Shabti eine Wurfmaschine.
  - Featherweight und Heavy-Boned (Gewicht in den Armen): Shabti tragen bremst bei uns nicht.
  - Gun-Shy (Scheu vor Wurfmaschinen).
  - Short Legs, Afraid of Heights und Hates Getting Wet: Davon sind nur die Namen belegt.
- **Annahmen [A]:**
  - „Rampen +30 %“ gilt bei uns auf den Pyramidenstufen.
  - „Ration“ ist bei uns der Lohn.
  - Nickerchen alle 5 Min. ±20 % für 6 s, bei Hellwach viermal seltener, bei der Schlafmütze dreimal so oft.
  - Schusselig hält alle 2,5 Min. 4 s inne.
  - Stolpern trifft jeden 40. Gang mit vollem Korb, also Ziegel zur Kiste oder Lehm zur Form. Die Ladung ist dann weg, und der Shabti liegt 2 s am Boden.
  - Am Schüttelsieb reicht ein Glückskäfer in der Mannschaft für +20 % auf alles.
- Nickerchen und Stolpern laufen fest getaktet je Shabti, nicht zufällig. Die Abstände sind je Shabti leicht verschieden, damit nicht alle gleichzeitig einnicken. So bleiben die Tests sicher reproduzierbar.
- Umgedeutet: „Schnelllerner“ heißt jetzt Schnitzhand (Wirkung laut Video). „Schlafmütze“ ist der Sun-Dozer des Originals. Alte Spielstände behalten die internen IDs, die Eigenschaften wirken dann nach den neuen Regeln.

## Tests
- Logik 580/580 (neu `_traits0919_tests`, 26 Prüfungen). Angepasst: Vielfraß ×2 (6 → 12), Segen-Erfahrung in halben Punkten (4).
- Netzwerk 184/184, Prüfsummen gleich (3901857906), fails=0. Neu: `TEST_NAP` lässt den Shabti am Arbeitsposten einnicken. Der Gast sieht „eingenickt“, nach 7 s arbeitet der Shabti wieder.
- Screenshot `build\shots\eigenschaften019.png` angesehen (`--demo 1200 --shabti 2 --traits skarabaeus+gelehrig+noergler+vergesslich --menu shabti_profile`). Die vier Eigenschaften stehen grün bzw. rot mit den eigenen Texten im Profil, nichts läuft über. Neue Screenshot-Option `--traits`.
- EXE 0.9.19.0 gebaut.
- Nicht geprüft: Nickerchen und Stolpern von Hand im Spiel. Die Shabti-Figur hat keine eigene Schlaf- oder Stolper-Haltung, nur der Status-Text ändert sich.

## Für die Zweitprüfung
- `ShabtiSim.crew_mood` vergleicht mit `is_same` (gleiches Dictionary). Wer Kopien übergibt, zählt den Shabti selbst mit.
- `trait_mult` ist bei „Schusselig“ an Waschpfanne und Schüttelsieb −8 %, weil sie in `GoldSim.SIEVES` stehen. Der Polierstein zählt nicht als Maschine.
- `_idle_check` läuft vor der Peitschen-Wirkung. Ein Nickerchen lässt sich nicht wegpeitschen.
