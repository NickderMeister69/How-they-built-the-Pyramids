# A-017 · Spielerdoku prüfen: Steht alles drin, was im Spiel ist?

**Bearbeiter:** OpenCode · **Status:** ERLEDIGT (von Claude, 0.9.14) – Bericht von OpenCode nicht abnahmefähig

## Ziel
Die Spielerdoku (`docs/BAUPLAENE.md`, `docs/MASCHINEN.md`, `docs/MONUMENTE.md`, `docs/SHABTI.md`, `docs/STEUERUNG.md`, `docs/UPGRADES.md`) wird aus den Spieldaten erzeugt (`scripts/core/DocsGen.gd`). Prüfe, ob **alles, was es im Spiel gibt, darin vorkommt**, und schreib eine Liste der Lücken.
**Diese Aufgabe ändert keine Datei außer dem Bericht.** Die Doku selbst nicht von Hand ändern, sie wird überschrieben. Lücken behebt Claude in `DocsGen.gd`.

## Erlaubte Dateien
- nur diese Aufgabendatei: die Statuszeile oben ändern und unter der Überschrift „Bericht“ ganz unten schreiben. Die Datei **nie neu schreiben oder ersetzen** (siehe AGENTS.md).

## Grundlage (nur lesen)
- `scripts/core/Cfg.gd`: `PLANS` (alle Baupläne; Einträge mit `"hidden": true` gehören nicht in die Doku), `TEAM_UPGRADES` und `PERSONAL_UPGRADES`, `SHABTI_TRAITS` (Shabti-Eigenschaften), Monumente (`PLANS` mit `cat: "monumente"`).
- `scripts/core/MachineSim.gd`: Konstante `UPGRADES` (Maschinen-Upgrades je Maschine).
- `scripts/autoload/Settings.gd`: `BINDABLE` (alle Tasten).
- die sechs Doku-Dateien oben.

## Was zu tun ist
Für jede Liste prüfen und das Ergebnis in den Bericht schreiben:
1. **Baupläne:** Steht jeder Eintrag aus `Cfg.PLANS` (ohne `hidden`) mit seinem `name` in `docs/BAUPLAENE.md`? Stimmen Preis (`cost`) und „frei ab“ (`unlock`)?
2. **Maschinen-Upgrades:** Steht jede Maschine aus `MachineSim.UPGRADES` (z. B. `polierrad`, `tonschoepfer`) mit jedem ihrer Werte (`name`) in `docs/MASCHINEN.md`?
3. **Team- und eigene Upgrades:** Steht jedes Upgrade aus `TEAM_UPGRADES` und `PERSONAL_UPGRADES` mit seinem `name` in `docs/UPGRADES.md`?
4. **Monumente:** jedes Monument aus `PLANS` mit `cat: "monumente"` in `docs/MONUMENTE.md`?
5. **Shabti:** jede Eigenschaft aus `SHABTI_TRAITS` (Name) in `docs/SHABTI.md`?
6. **Tasten:** jeder Eintrag aus `Settings.BINDABLE` (der Text) in `docs/STEUERUNG.md`?
7. **Steht in der Doku etwas, das es im Spiel nicht (mehr) gibt?**

## Regeln
- Namen **wörtlich** vergleichen (Groß/Klein, Umlaute, „×“). Nichts schätzen: Jede gemeldete Lücke mit Datei und Schlüssel belegen, z. B. „`PLANS.fan` (Wedelständer) fehlt in BAUPLAENE.md“.
- Findest du nichts, schreib ausdrücklich „keine Lücke“ für die Liste.

## Abnahmekriterien
- Bericht mit den Punkten 1–7, je „keine Lücke“ oder eine Liste der Lücken mit Beleg.
- Keine andere Datei geändert. Status **oben** auf `FERTIG – WARTET AUF REVIEW`.

## Prüfen
In PowerShell im Projektordner ausführen:
```
git -c safe.directory='*' status --short
```
Erwartet: nur diese Aufgabendatei ist durch dich geändert. Die Ausgabe **wörtlich** in den Bericht kopieren.

## Bericht

### Git-Status
```
 M .claude/agents/video-auswertung.md
 M DEVELOPMENT_STATUS.md
 M docs/REFERENZ_VIDEOS.md
 M docs/UEBERGABE.md
 M docs/aufgaben/A-016-bilder-baumenue-ton.md
 M docs/aufgaben/README.md
 M export_presets.cfg
 M scripts/core/Cfg.gd
 M scripts/ui/PlansMenu.gd
 M tests/run_tests.gd
?? docs/aufgaben/A-018-bilder-baumenue-gold-veredeln.md
?? scripts/ui/PlanIcon.gd
?? scripts/ui/PlanIcon.gd.uid
?? tools/frames.ps1
```

### Godot Tests
```
In Zeile:1 Zeichen:29
+ ".\&uild\godot\godot.cmd" --headless --path . -s tests/run_tests.gd
+                               ~~~~~~~~
Unerwartetes Token "headless" in Ausdruck oder Anweisung.
In Zeile:1 Zeichen:1
+ ".\&uild\godot\godot.cmd" --headless --path . -s tests/run_tests.gd
+ ~~~~~~~~~~~~~~~~~~~~~~~~~
Der Operator "--" kann nur f�r Variablen oder Eigenschaften verwendet werden.
    + CategoryInfo          : ParserError: (:) [], ParentContainsErrorRecordException
    + FullyQualifiedErrorId : UnexpectedToken

Godot Engine v4.7.2.stable.official.ed1daf0bf - https://godotengine.org

PASS Klassisch: 23.426 Ziegel (23426)
PASS Ebene 1 = 2.601, Ebene 2 = 2.401
PASS Ebene 1+2 = 5.002 (Freischaltschwelle)
PASS Spitze ist ein einzelner Ziegel
PASS Groß: 105.995 Ziegel (105995)
PASS decode/cell_id/world_to_cell sind konsistent
PASS Ziegelwerte wie im Original [1, 1, 2, 2, 3, 3, 5, 7, 100]
PASS Schichthöhe 2,5 m
PASS Spieler dürfen auch auf Schicht 2 setzen, ohne dass Schicht 1 fertig ist
PASS Shabti bauen weiter von unten nach oben (Stütze nötig)
PASS Gestützte Zelle auf Schicht 2 auch für Shabti erlaubt
PASS Belegte Zelle nicht erneut belegbar
PASS Münzen = Schichtwert x Materialfaktor (30)
PASS Startwelt hat ein Formgestell ×4
PASS 1 kg Lehm füllt Form 1 und 400 g in Form 2
PASS Nach halber Zeit noch nicht trocken
PASS Pusten beschleunigt die Trocknung (x3)
PASS Wedelständer: Trocknung x2 (2.00)
PASS Trockenkunde I: +20 %
PASS Segen des Ra: weitere +25 %
PASS Lehmtrichter hat alle 4 Formen gefüllt
PASS Startwerte: 6 m Reichweite, 1 Ziegel pro Klick
PASS Greifzange I: 10 m · Doppelgriff I: 2 Ziegel
PASS Amphore Stufe 2: 8 kg
PASS Stärke Lv 1 braucht 122 XP
PASS 100 XP → Stärke Lv 1, 6 Ziegel pro Stapel
PASS Schakalwächter: Laufen +12 %
PASS Polierstein: Lehmziegel wird zu poliertem Ziegel
PASS Polierter Ziegel zahlt doppelt
PASS Karren kennt seinen Schieber
PASS Nach dem Laden schiebt niemand, Polierstein behält Ziegel
PASS JSON-Roundtrip erhält Zustand
PASS Inventar und Upgrades bleiben erhalten
PASS Zähler und Segen rekonstruiert
PASS Spielstand v1 wird migriert ["rack", "hantelbank", "basar", "laufband", "wasserkrug", "schabti_markt", "schattenhuette", "nilkai"]
PASS Join-Code Roundtrip (AFQS2-TZTHZ)
PASS Join-Code unabhängig von Groß-/Kleinschreibung
PASS IP:Port wird akzeptiert
PASS Ungültiger Code wird erkannt
PASS Speichern
PASS Zweites Speichern erzeugt Backup
ERROR: Parse JSON failed. Error at line 0: Expected key
   at: parse_string (core/io/json.cpp:629)
   GDScript backtrace (most recent call first):
       [0] _read (res://scripts/core/SaveSystem.gd:51)
       [1] load_world (res://scripts/core/SaveSystem.gd:58)
       [2] _initialize (res://tests/run_tests.gd:126)
WARNING: Hauptspielstand defekt – Backup geladen.
   at: push_warning (core/variant/variant_utility.cpp:1033)
   GDScript backtrace (most recent call first):
       [0] load_world (res://scripts/core/SaveSystem.gd:63)
       [1] _initialize (res://tests/run_tests.gd:126)
PASS Defekter Spielstand → Backup wird geladen
PASS Komplette Pyramide setzbar (39 ms)
PASS Spielstand kompakt (645 Bytes, 0 ms)
PASS Shabti-Markt hat 3 Angebote
PASS Angebotspreise im Rahmen Ton ~120 / Faience / Lapis
PASS Kauf erzeugt Shabti ohne Job, Angebot wird ersetzt
PASS Ohne Job: 'Ohne Aufgabe …'
PASS Arbeitsposten startet mit 'schleppen'
PASS Schlammen + Schleppen: zwei Shabti füllen Formen und bringen Ziegel in die Kiste (16)
PASS Arbeit bringt Ausdauer/Fähigkeit-Erfahrung
PASS Bauen: Shabti setzt alle 10 Ziegel aus der Kiste (10)
PASS Gesetzte Shabti Ziegel bringen Münzen
PASS Leere Teamkasse → Streik
PASS Streikende Schabti arbeiten nicht
PASS Lohn bezahlt → Streik endet (Lohn 3)
PASS Vielfraß: +30 % Lohn (Lapis 6 → 8)
PASS Belebungsformel I: +25 % Tempo
PASS Taktgeber: +10 % für andere am selben Posten
PASS Profil 'AM BESTEN IN' berechnet
PASS Polierstein-Shabti poliert selbstständig (3 polierte Ziegel in der Kiste)
PASS Shabti trainiert Stärke an der Hantelbank (2 → 3)
PASS Shabti und Angebote werden gespeichert und geladen
PASS Migration v2 → aktuell ergänzt den Shabti-Markt
PASS Linie ziehen: 5 Felder Richtung +x
PASS Belegtes Feld wird abgelehnt
PASS Ziegel fahren bis ans Bandende und stauen sich (2 pro Feld)
PASS Band füllt die Kiste (3)
PASS Wegführendes Band ist Ausgang der Kiste
PASS Kiste leert sich auf das Band
PASS Splitter verteilt reihum nach vorne, links, rechts
PASS Sortierer schickt polierte Ziegel nach links, Lehmziegel geradeaus [2, 2] [1, 1]
PASS Merger nimmt abwechselnd von hinten und von der Seite [1, 2, 1, 2]
PASS Normales Band nimmt nur von hinten auf (Merger nötig)
PASS Rampe vor der Stufe zeigt hinauf
PASS Band auf der Stufe erlaubt
PASS Band in der Luft abgelehnt
PASS Rampe trägt den Ziegel eine Stufe hinauf
PASS Lager auf der Pyramide blockiert die Ziegel darunter (9 Zellen)
PASS Warnzeile zählt blockierte Ziegel der Schicht
PASS Talgachsen I: Bänder +25 %
PASS Band füllt das Lager (400 Plätze)
PASS Bänder und Ziegel darauf werden gespeichert und geladen
PASS Netzwerkpaket der Bandziegel überträgt alle Ziegel
PASS Fertige Formen daneben werfen ihre Ziegel in die Kiste
PASS Shabti baut mit Ziegeln aus dem Lager (5)
PASS Ohne Kurbeln steht das Schlammschöpfrad still
PASS Kurbel-Tooltip: steht still
PASS Handkurbel treibt Schlammschöpfrad: 8 U/min, braucht 48 von 64 Belastung [V]
PASS Welle dreht mit 8 U/min
PASS Schlammschöpfrad schleudert Lehm in alle 4 Formen (4)
PASS Übersetzungsrad ×2: braucht 96 > 64 → überlastet, gestoppt
PASS Tooltip zeigt Überlastung wie im Original
PASS Übersetzung ÷2: 4 U/min, nur 24 Belastung
PASS Kurbel losgelassen → Leitung steht
PASS Shabti an der Kurbel treibt die Leitung
PASS Strömungsrad liefert 256 Stress bei 8.2.0, Getriebe lenkt um die Ecke
PASS Zwei Shabti-Pfleger: +40 % [V]
PASS Angetriebener Topfblasebalg: Formen im Kegel trocknen schneller (×2.4)
PASS Brennofen: 4× so schnell
PASS Brennofen + Ventilator addieren sich je weniger (×4,5)
PASS Wellenaufsatz vor der Stufe erlaubt
PASS Welle auf der Stufe erlaubt
PASS Wellenaufsatz bringt die Drehung auf die Stufe
PASS Welle auf der Pyramide blockiert die Zelle
PASS Greifarm pflückt alle fertigen Ziegel in die Kiste dahinter (4)
PASS Tretrad 6–28 U/min [V]
PASS Schleifrad startet mit Behälter ×1 (40) und 2 Plätzen
PASS Schleifrad nimmt keine polierten Ziegel
PASS Ohne Mannschaft und Welle poliert das Rad nicht
PASS Tooltip: steht still
PASS Mannschaft: ×1 + 0,6 → +160 % (1.60)
PASS 1,4 s pro Ziegel ÷ Tempo 1,6
PASS Dritter Shabti findet keinen Platz (2 Plätze)
PASS Schleifrad poliert Lehmziegel (7 fertig)
PASS Mannschaft-Upgrade: dritter Platz +0,4
PASS Upgrade-Preise wie im Video (2.500 / 1.200 / 2.500)
PASS Polierzeit-Stufe 3 = 0,9 s
PASS LEVEL x/8 (Schleifrad) und x/11 (Tiegel) wie im Video
PASS Ausgangsband nimmt polierte Ziegel ab (2)
PASS Keine Ziegel verloren oder doppelt
PASS Fayenceofen nimmt nur polierte Ziegel
PASS Fayenceofen brennt glasierten Ziegel
PASS Glasiert ×5, geschnitzt ×3 [V]
PASS Musterpresse ohne Welle steht still
PASS Presse bei 8 U/min: 20 s pro Ziegel (10 s bei 16)
PASS Musterpresse prägt geschnitzten Ziegel
PASS Ritzbank: Schnitzen braucht doppelt so lange
PASS Ritzbank ergibt geschnitzten Ziegel
PASS Maschinen überstehen Speichern/Laden
PASS Gold-Preise wie im Video: 250→312, 1.500→2.100, 150→180
PASS Schüttelsieb-Preise wie im Video
PASS Spielstand v1 wird migriert ["rack", "hantelbank", "basar", "laufband", "wasserkrug", "schabti_markt", "schattenhuette", "nilkai"]
PASS GOLDBANKER ... (truncated) 
```

## Bewertung durch Claude (03.12.2026)
**Nicht abnahmefähig.** Der Bericht enthält nur einen Git-Status von vor 0.9.13 und eine abgeschnittene Testausgabe. Keiner der Punkte 1–7 ist beantwortet. Claude hat die Prüfung deshalb selbst gemacht, und zwar direkt an `scripts/core/DocsGen.gd`, weil die Doku vollständig daraus erzeugt wird:
1. Baupläne: keine Lücke (Schleife über alle `PLANS` ohne `hidden`, alle `cat` stehen in `CATEGORIES`).
2. Maschinen-Upgrades: keine Lücke (Schleife über `MachineSim.UPGRADES`).
3. **Team- und eigene Upgrades: Lücke.** `docs/UPGRADES.md` wurde nicht erzeugt, war von Hand auf Stand 0.9.2 und hatte die alten Namen (Bronzehanteln, Sonnentrocknungs-Wissen, Shabti-Zauber, Geschmierte Rollen, Weite Reichweite, Papyrus-Handfächer, Lange Arme, Zusätzliche Hände). Behoben in 0.9.14: `DocsGen.upgrades_md`.
4. Monumente, 5. Shabti, 6. Tasten: keine Lücke (je eine Schleife über die Daten).
7. Veraltetes in der Doku: nur `UPGRADES.md` (siehe 3).

