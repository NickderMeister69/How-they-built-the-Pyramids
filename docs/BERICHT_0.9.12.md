# Bericht zur Version 0.9.12 – Lehmbagger nach Video, Hilfe und README aufgefrischt

Datum: 03.12.2026 · Bearbeiter: Claude Code (Opus 5.5) · Vorher: 0.9.11 (`de41608`)

## 1. Auftrag (von Nick, 03.12.2026)
- „update die hilfe, readme von git und bearbeite die nächste aufgabe“.
- Nächste Aufgabe laut Übergabe: Punkt 1 der Liste, Lehmbagger (offene Aufgabe 13, „Bauplan 3.000“ aus der Feature-Matrix).

## 2. Videoauswertung
Zwei Läufe über den Agenten `video-auswertung` (Sonnet). Bilder in `build\video_frames\lehmbagger\`, alle Werte in `docs/REFERENZ_VIDEOS.md`, Abschnitt „Tonschöpfer“.
- **Lauf 1 (vG):** keine Karte „Lehmbagger“. Bagger-artig ist nur das Kartenbild der Zahnradhand (1.800). Die Tonschöpfer-Karte ist dort immer gesperrt (höchstens ca. 5.400 Ziegel).
- **Lauf 2 (v2, spätes v5):** Der Tonschöpfer kostet 3.000 [V v5 2:45:58] und heißt im Tooltip selbst „Bagger“. Damit ist der „Lehmbagger 3.000“ der Tonschöpfer. In v2 kommt er nicht vor.
- Die wichtigsten Bilder (Upgrade-Menü 2:54:50, Tooltip 2:54:14, Platzieren 2:52:52) hat die Hauptsitzung selbst angesehen und die Werte bestätigt.

## 3. Was gemacht wurde

### 3.1 Lehmbagger (Original: Tonschöpfer)
- **Vorher** (0.8.5, alles [A]): 2.400, am Ufer per Welle, legte Klumpen auf wegführende Bänder.
- **Jetzt:**
  - `PowerSim._dredge`: Graben mit 1,2 kg/s × U/min/16 × Grabkraft × Fahrer-Faktor in den Kasten (bis zur Kastengröße).
  - Alle Wurftakt-Sekunden ein Wurf von bis zu 1 kg [A] auf das nächste Ziel in Wurfweite: ein Formgestell mit leerer Form oder ein Lehmtrichter mit Platz.
- **Fahrer-Faktor** (`dredger_drive`):
  - Shabti der Mannschaft (2 Plätze) und ein Spieler, der E gedrückt hat, zählen wie bei anderen Mannschaften (×1, +0,6). Diese Gewichte sind [A].
  - Ohne Fahrer steht er still.
  - E nutzt `req_crank`; für den Bagger gilt ein Druck 20 s [A].
- **Upgrades** in `MachineSim.UPGRADES.tonschoepfer` (dig, trog, weite, takt) mit Werten aus `Cfg.TONSCHOEPFER_*`. Das Menü (F) ist das vorhandene `PolierradMenu`, ergänzt um die feste Mannschaftszeile „Mannschaft n/2“.
- **Bänder:** Der Tonschöpfer ist aus `BeltSim` (Klumpen-Ausgabe) und aus `WorldState.rebuild_caches` (Ausgänge) entfernt.
- **Gäste:** Der Server speichert den Fahrer-Faktor als `dv` im Objekt und schickt es bei Änderung. Grund: Gäste zählen `play_time` nicht mit, ein Vergleich mit `crank_until` wäre dort falsch.
- **Name:** „Lehmbagger“. „Tonschöpfer“, „Baggerleistung“, „Gussweite“, „Wurfintervall“ und „Bagger anwerfen“ stehen jetzt in `OLD_NAMES_0910`. Die eigenen Upgrade-Namen sind Grabkraft, Tonkasten, Wurfweite und Wurftakt; alle Texte sind selbst formuliert.
- **Modell** `_build_dredger`: großes dunkles Rad (r 1,9) mit 12 Töpfen, Gestell mit Streben, Kasten vorne mit Füllstand (`apply`), Antriebskasten mit Gold- und Blaurand. Kollider 2,4 × 4,2 × 2,4.
- **Spielstand:** keine neue Version. Die vorhandene Migration ergänzt fehlende `up`-Werte für jede Maschine in `UPGRADES` (Test). Alte Tonschöpfer haben kein `wt`/`dv`; das fangen `get(...)`-Standardwerte ab.

### 3.2 Hilfe und README
- README: Steuerungstabelle (T, F, Strg+K), Spielablauf bis zur Krönung, Links auf die erzeugte Spielerdoku, Entwickler-Befehle über `tools\*.ps1` statt eines rohen Godot-Aufrufs.
- HILFE.md: Versionsbeispiel 0.9.11, Hinweis auf EXE-Eigenschaften, Verweise auf UPGRADES.md und KONSOLE.md.
- Hilfe im Spiel: Setzen auf höheren Ebenen und am Stufenrand, Lehmbagger im Abschnitt Förderbänder/Antrieb, Verweis auf HILFE.md statt der aufgelösten ANLEITUNG_MULTIPLAYER.md.
- `DocsGen`: Die Steuerungsdoku sagte noch, die Konsole gehe nur mit Erlaubnis des Hosts. Jetzt steht dort: Host immer, Gäste mit Freigabe.

### 3.3 Nebenbei (nicht im Spiel)
- `.claude/settings.json` war ungültig (`permissions` lag in `hooks`), `settings.local.json` hatte eine verklebte Regel. Beides bereinigt.
- Graphify geprüft: Es unterstützt GDScript nicht, deshalb kein Graph. Nick hat Graphify danach deinstalliert. Reste (Hooks, Skill, `graphify-out/`, `.claude/CLAUDE.md`, Abschnitt in `CLAUDE.md`) sind entfernt.

## 4. Tests
- Logik 492/492 (neu `_dredger_tests`, 15 Prüfungen; alter Band-Test entfernt).
- Netzwerk 178/178, Prüfsummen gleich, `fails=0` (neu `_dredge_run`).
  - Der erste Lauf hatte 1 Fehler: Das Regal stand 3,7 m entfernt und damit außerhalb von 3,5 m.
  - Das war ein Fehler in der Testgeometrie (ein Feld ist 2,5 m groß), nicht in der Logik. Der Test kauft jetzt vorher die Wurfweite 4,5 m und prüft so auch das Upgrade.
- Screenshot `build\shots\lehmbagger.png`: Modell sichtbar, ragt nicht durch. Der erste Versuch zeigte das Pausemenü (Fenster ohne Fokus).

## 5. Unsicherheiten / zu prüfen
- [A]-Werte: Ton pro Wurf (1 kg), Dauer des Antreibens per E (20 s), Wurftakt Stufe 1 (0,4 s) und deren Preise, höhere Stufen von Grabkraft und Kasten, Belastung 10 je U/min.
  - Im Video stehen bei 21 U/min 210 Belastung, bei unbekannter Drehzahl 264. Die Belastung ist also vielleicht nicht linear.
- Was die Mannschaft genau bewirkt („+0 %“ bei 0 Shabti), ist nicht gesehen. Hier: Ohne Fahrer läuft nichts, ein zweiter Fahrer bringt +60 %.
- Ob der Bagger auf einem Lehmvorkommen stehen muss, ist offen (Zuschauer-Chat). Hier gilt wie bisher: nah am Ufer (9 m).
- Neu gefunden: Das Schlammschöpfrad weicht vom Original ab (ohne Welle, 250 g/s, ×4 mit Mannschaft, Upgrades). Als offene Aufgabe 16 eingetragen, nicht geändert.
- **Nick soll prüfen:** Lehmbagger bauen (ab 6.000), mit E antreiben und einen Shabti einsetzen, Upgrade-Menü mit F.
