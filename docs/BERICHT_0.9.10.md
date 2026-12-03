# Bericht zur Version 0.9.10 – Eigene Namen für alles, Spielerdoku aus den Spieldaten

Datum: 03.12.2026 · Bearbeiter: Claude Code (Opus 5.5) · Vorher: 0.9.9 (`518c05d`)

## 1. Auftrag (von Nick)
- Weiter mit der nächsten Aufgabe laut `docs/UEBERGABE.md`: 0.9.10 Namensliste (`docs/NAMENSLISTE.md`, von Nick mit „passt“ bestätigt).
- Während der Arbeit: „mach du die aufgabe, nutze opencode nicht mehr“ (A-015) und „mach alles nach der reihe“.
- Globus und Weltrangliste am Spielende streichen (brauchen einen Server, 0-€-Budget). Der „Friesmeister“ bleibt offen.

## 2. Videoauswertung
Keine neue. Für den Friesmeister nur die vorhandene Stelle in `docs/REFERENZ_VIDEOS.md` (Prestige-Tafel, v2) nachgelesen: +7.500 für „20 frieze bricks in a row on layer 6“.

## 3. Was gemacht wurde

### 3.1 Anzeigenamen
- Ein Skript hat die alten Namen **nur in String-Literalen** der `.gd`-Dateien ersetzt, Kommentare blieben unverändert. Dort stehen die Originalnamen weiter als Beleg (`[V] "Formenregal ×4"` usw.). Danach habe ich alle geänderten Zeilen im Diff einzeln gelesen.
- Von Hand korrigiert, wo sich das Geschlecht geändert hat:
  - Pronomen in den Beschreibungen von Greifarm („vor ihm“), Lehmschleuder und Ziegelblide („sie“).
  - Kurztexte und „Nur einer/eine/eins pro Team“ bei den fünf Monumenten.
  - In der Hilfe: „An der Werkbude“, „Die Ziegelblide“, „Die Lehmschleuder“, „der Bauplan für die Glutnadel“ und die Monumentliste.
- Die Glutnadel hat eine neue Beschreibung („schlanke, vergoldete Steinnadel“), vorher hieß es „goldüberzogener Obelisk“.
- Die Händlerin heißt **Nebet** statt Merit. „Merit“ steht schon in `SHABTI_NAMES`, ein neuer Test verhindert solche Doppelungen.
- Zusätzlich gefunden und neu formuliert, weil wörtlich aus dem Original:
  - Englische Unterzeile im Baumenü, jetzt „Baumeisterhammer · Linksklick setzt den Bau ans Fadenkreuz · die Teamkasse zahlt“.
  - „bezahlt aus der Teamkasse“ (Baumenü, Werkbude).
  - Upgrade-Spalten der Goldschmelze: Tiegel → Schmelztopf, Gusszeit → Vergoldedauer, Ziegelbehälter → Ziegelablage, jeweils mit neuem Erklärtext.
  - „LEVEL x/y“ → „Stufe x/y“ (Upgrade-Menüs, Werkbude, Tooltip der Maschinen).
  - „[Linksklick] in den Tiegel oder die Truhe“ → „in die Goldschmelze oder die Schatzkiste“.
- Allgemeine Wörter wie „Mannschaft“, „Hitzeverlust“, „Polierzeit“ und „Teamkasse“ bleiben. Das entspricht der Grundregel in der Namensliste.
- „Basar-Tycoon“ heißt jetzt „Stammkunde“. Der Shabti-Rang „Faience“ heißt jetzt „Fayence“.

### 3.2 Spielerdoku (A-015 und offene Aufgabe 14)
- Neu ist `scripts/core/DocsGen.gd` (ohne Autoloads). Es erzeugt die fünf Spielerdokumente aus `Cfg.PLANS`, `MachineSim.UPGRADES`, den Monument- und Shabti-Werten und den Konstanten in `Settings.gd`. Aufruf: `tools\docs.ps1` (ruft `tools/docs_gen.gd` auf).
- Ein Logik-Test vergleicht die Dateien mit dem erzeugten Text. Wer Daten ändert und die Doku nicht neu erzeugt, bekommt einen roten Test. Der Fußtext enthält die Spielversion, deshalb muss die Doku auch bei jedem Versionswechsel neu erzeugt werden (Schritt 5 in CLAUDE.md ergänzt).
- Inhaltlich neu gegenüber dem alten Stand: Teeküche, Spiegelecke, Prunksänfte, Tanztrommel, Baugerüst, Breites Baugerüst und Schrägaufzug (Folgepreis „+8 %“), Weckhorn ab 500, alle Upgrades aus 0.9.8 (Fayenceofen, Musterpresse, Waschpfanne, Schüttelsieb), die Tasten T (Gebäude tragen) und ^ (Konsole). Der Text zum Gebäudetragen folgt der Hilfe im Spiel.
- `docs/aufgaben/README.md`, A-015, `CLAUDE.md` und `AGENTS.md` vermerken, dass OpenCode nicht mehr genutzt wird.

### 3.3 Schwankender Sound-Test
Beim ersten Testlauf schlug „Kein Sound setzt hart ein“ beim Schnurren fehl (Wert 0,57, Grenze 0,5), obwohl `Sfx.gd` unverändert war. Dafür gab es drei Ursachen:
- Das Rauschen kam aus dem globalen Zufall.
- Der Rauschfilter nahm den Endwert des vorigen Klangs mit.
- Das Schnurren hatte nur den Standard-Einblender von 8 ms.

Jetzt nutzt `Sfx.gd` beim Erzeugen einen eigenen Zufallsgenerator mit festem Startwert, setzt die Filter bei jedem Klang zurück und blendet das Schnurren 40 ms ein. Die Tonhöhen-Schwankung beim Abspielen bleibt zufällig.

### 3.4 Hilfe-Datei (Wunsch von Nick während der Arbeit)
- Neu: `HILFE.md` im Hauptordner für Spieler. Inhalt: Ablauf ohne Konto oder Anmeldung, gleicher Name für eigene Upgrades, Welt eröffnen, beitreten, welcher Beitrittscode wann passt, und Problemlösungen (nicht erreichbar, Firewall, UPnP, Portweiterleitung, CGNAT/DS-Lite und VPN, falsche Version, Verbindung verloren, festgesteckt, Spielstände, Ton). Alle Angaben habe ich im Code nachgesehen: Meldungstexte, Port 24680, höchstens 8 Spieler, Namenszusatz bei doppeltem Namen, Autosave 60 s, Reiternamen der Einstellungen.
- `docs/ANLEITUNG_MULTIPLAYER.md` verweist jetzt nur noch auf `HILFE.md`, die README verlinkt sie.
- Das Hauptmenü zeigte „Fan-Nachbau mit eigenen Assets“, jetzt steht dort „eigenständiges Koop-Spiel mit eigenen Assets“. „Nachbau“ steht jetzt auch in der Liste des Namenstests.
- Nick wollte einen Spielcode statt VPN. Das ist nur kostenlos, wenn der Code die IP verpackt, und **das gibt es schon** (Beitrittscodes im Pausemenü). Ein Code, der das VPN ersetzt, bräuchte einen Vermittlungsdienst. Nick: „wenns nicht kostenlos geht dann lass es lieber so“ → Aufgabe 15 verworfen.

### 3.5 Fortschritt an Kennung statt Name (Wunsch von Nick)
Nick: „mach das nicht so dass die upgrades an dem spielernamen hängen“.
- Im Code ist `players` überall nach Namen geschlüsselt (rund 330 Stellen). Statt alles umzubauen, merkt sich die Welt `ids` (Kennung → Name) und zieht den Eintrag beim Beitritt bei Bedarf auf den neuen Namen um: `WorldState.claim_player(pid, name, online)`.
- `Settings.player_id`: 32 Hexzeichen aus `Crypto.generate_random_bytes`, angelegt beim ersten Start und erst am Ende von `load_settings`, weil das Anlegen speichert. Beim ersten Entwurf stand der Aufruf mitten in `load_settings`, das hätte alle übrigen Einstellungen auf die Standardwerte zurückgesetzt. Vor dem Testen bemerkt und verschoben.
- `req_join` hat den zusätzlichen Parameter `pid` (Protokoll 26 ist ohnehin neu). Gäste bekommen den Spielstand über `to_client_dict()` ohne `ids`.
- Sonderfälle: dieselbe Kennung zweimal im Spiel (zwei Fenster am selben PC) → wie ohne Kennung. Beim Umziehen werden ein geschobener Karren und eine Sänfte unter dem alten Namen freigegeben. Alte Einträge ohne Kennung werden nicht überschrieben.
- Grenze: Die Kennung schickt der Gast selbst. Wer die Kennung eines anderen kennt, kann mit dessen Stand spielen. Für ein Spiel unter Freunden ohne Server ist das vertretbar, die Hilfe sagt, dass man sie nicht weitergeben soll.
- Spielstand-Version 8, die Migration legt eine leere `ids`-Liste an. Der Netzwerktest startet den Gast mit `--pid gast_autotest` (`tools/nettest.ps1`, neues Argument in `Main.gd`).

### 3.6 Version, Doku
- `GAME_VERSION` 0.9.10, `NET_PROTOCOL` 26, `export_presets.cfg` 0.9.10.0. Spielstand-Version 8 (Kennungen, siehe 3.5).
- Aktualisiert: `DEVELOPMENT_STATUS.md` (Neu in 0.9.10; Aufgaben 10 und 14 erledigt; Aufgabe 5 mit gestrichenem Globus und Plan für den Friesmeister), `TESTING.md`, `docs/FEATURE_MATRIX.md` (Hinweis), `docs/NAMENSLISTE.md` (umgesetzt, Abweichungen), `README.md`.

## 4. Testergebnisse
| Test | Ergebnis |
|---|---|
| Logik | ✅ 465/465 (vorher 444). Neu auch `_player_id_tests` (11 Prüfungen: Umbenennen mit Upgrades, fremder Name, alter Eintrag, kein Überschreiben, zweites Fenster, ohne Kennung, Speichern/Laden, nicht an Gäste, Migration v7 → v8). Neu: `_namen0910_tests` mit 10 Prüfungen: String-Suche, keine alten Namen in Spieltexten, eindeutige Bauplannamen, Händler ≠ Shabti-Namen, Stichproben, Doku passt zu den Daten, keine alten Namen in der Doku, T und ^ in der Steuerung, Schrägaufzug +8 % und Weckhorn ab 500 |
| Netzwerk | ✅ 166/166, Prüfsummen gleich (1470609680), `fails=0`. Letzter von drei Läufen, mit dem fertigen Code |
| Screenshots | ✅ `docs/screenshots/v0910_baumenue.png` (Reiter „Spaß und Chaos“, deutsche Unterzeile, neue Namen), `docs/screenshots/v0910_upgrade_goldschmelze.png` („Stufe 3/11“, Schmelztopf, Vergoldedauer, Ziegelablage) |
| EXE | ✅ gebaut 03.12.2026 02:06, startet headless mit Exitcode 0 |

## 5. Nicht gemacht / offen
- Ältere Testberichte in `TESTING.md` und ältere Zeilen der Feature-Matrix nennen weiter die alten Namen. Das ist Absicht (Verlauf bzw. Abgleich mit den Videos).
- Die Netzwerktest-Meldungen in `tests/AutoTest.gd` (z. B. „Basar: …“) sind Testtexte, keine Spieltexte, und sind nicht umbenannt.
- Friesmeister: noch nicht gebaut. Der Plan steht in Aufgabe 5.
- Shabti-Namen (`SHABTI_NAMES`, laut Kommentar aus dem Original) sind historische ägyptische Namen und wurden nicht geändert. Falls Nick das anders sieht, wäre das eine kleine Folgeänderung.

## 6. Prüfvorschläge für die zweite Sitzung
- Im Spiel durch alle Reiter des Baumenüs, die Werkbude, den Shabti-Markt, die Händlerkarten und die Hilfe klicken und auf falsche Artikel achten (der Test findet nur alte Namen, keine Grammatik).
- `git diff` von `scripts/core/Cfg.gd`: Kein Wert darf sich geändert haben, nur Texte.
- `tools\docs.ps1` laufen lassen, danach darf `git status` keine Änderung an `docs/*.md` zeigen.
