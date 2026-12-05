# PONYTAIL.md – Arbeitsweise „kleinste vollständige Änderung“

Ponytail ist ein Claude-Code-Plugin (seit 05.12.2026 aktiv). Claude arbeitet damit wie ein „fauler“ erfahrener Entwickler: Die Aufgabe wird vollständig gelöst, aber mit so wenig neuem Code wie möglich.
Bei Widerspruch gilt **CLAUDE.md** (Harte Regeln, Original als Referenz, Tests, Doku je Version).

## Vor dem Schreiben
- Aufgabe und betroffenen Code lesen.
- Alle Stellen auflisten, die die Änderung erreichen muss: Aufrufer, Tests (`tests/run_tests.gd`, `tests/AutoTest.gd`), Werte in `Cfg.gd`, Speicherstand (`SaveSystem.migrate`), Netzwerk (`req_*`/`ev_*` in `World.gd`), Doku.
- Prüfen, was für Spieler kaputtgehen kann (Spielstände, Gäste mit alter Version).

## Reihenfolge – die erste Lösung nehmen, die vollständig funktioniert
1. **Braucht es das?** Nicht verlangte Optionen und Funktionen weglassen und in einer Zeile nennen.
2. **Gibt es das schon im Projekt?** (z. B. `MachineSim.UPGRADES`, `ShabtiSim.job_slots`, `PowerSim._shabti_at`) – so nutzen wie der Code drumherum.
3. **Kann Godot/GDScript das schon?** Dann das nehmen.
4. **Eine Zeile, die man sofort versteht?** Eine Zeile.
5. Sonst: das Minimum, das funktioniert.

## Regeln
- Faul bei der Lösung, nie bei der Vollständigkeit: alle Aufrufer, Tests und Daten mitziehen.
- Keine Abstraktionen, Wrapper, Optionen oder „für später“-Code, die niemand verlangt hat. Struktur des Projekts beibehalten (`scripts/core/` ohne Nodes und ohne Autoloads).
- Löschen schlägt Hinzufügen. Der kürzeste funktionierende Diff gewinnt.
- Kommentare nur für das „Warum“, eine Zeile.
- Fehlerbehebung: erst alle Aufrufer der Funktion suchen, dann die Ursache einmal an der gemeinsamen Stelle beheben.
- Neue nicht-triviale Logik bekommt mindestens einen Test (`check(...)` in einer `_xyz_tests()`-Funktion).
- Bewusste Abkürzung mit bekannter Grenze im Code markieren: `# shortcut: <Grenze>, <wann ausbauen>`.

## Nie weglassen
Prüfung von Client-Werten auf dem Server (`_near()`), Fehlerbehandlung gegen Datenverlust (Spielstände), Sicherheit, alles, was Nick ausdrücklich verlangt hat.

## Antworten
Kurz, in einem Durchgang verständlich. Am Ende ein bis zwei Zeilen: was weggelassen oder nicht geprüft wurde und welches Risiko Nick kennen muss.

## Befehle
| Befehl | Zweck |
|---|---|
| `/ponytail lite` / `full` / `ultra` | Stufe wechseln (Standard: `full`) |
| `stop ponytail` oder `normal mode` | Ponytail für die Sitzung abschalten |
| `/ponytail-review` | Änderung prüfen (Logik, Sicherheit, Last, Tests, unnötige Zeilen) |
| `/ponytail-audit` | ganzes Projekt prüfen, ändert nichts |
| `/ponytail-debt` | alle `shortcut:`-Kommentare auflisten |
| `/ponytail-help` | Kurzübersicht |



# Ponytail – Projektanalyse und Entwicklungsprüfung für PyramidCoop

Du arbeitest am bestehenden Projekt **PyramidCoop**, einem eigenständigen Online-Koop-Aufbauspiel in Godot 4.7.2 für Windows mit 1–8 Spielern.

## Deine Aufgabe

Analysiere das gesamte Projekt gründlich und verschaffe dir einen technischen Überblick.

Berücksichtige insbesondere:

1. **Projektstruktur**
   - Architektur und Verantwortlichkeiten
   - Codequalität und Wartbarkeit
   - Doppelte oder unnötige Implementierungen
   - Unübersichtliche oder veraltete Dateien

2. **Gameplay und Spiellogik**
   - Funktionalität der Spielmechaniken
   - Fehlerhafte Berechnungen und Grenzfälle
   - Ressourcenverwaltung und Wirtschaftssystem
   - Bau-, Maschinen- und Produktionssysteme

3. **Multiplayer**
   - Server-authoritative Architektur
   - Synchronisation zwischen Host und Clients
   - Validierung von Client-Anfragen
   - Race Conditions und mögliche Desynchronisationen
   - Unterstützung von bis zu 8 Spielern

4. **Performance**
   - CPU- und RAM-Verbrauch
   - Godot-Performance
   - unnötige Berechnungen und Nodes
   - Optimierungsmöglichkeiten ohne Gameplay-Verlust

5. **Speichern und Laden**
   - Savegames und Migrationen
   - Datenintegrität
   - mögliche Datenverluste
   - Fehlerbehandlung

6. **Tests und Build**
   - vorhandene Tests überprüfen
   - fehlende Testfälle identifizieren
   - Build-Prozess kontrollieren
   - reproduzierbare Fehler suchen

## Verbindliche Regeln

- Lies zuerst `CLAUDE.md`, `AGENTS.md`, `DEVELOPMENT_STATUS.md` und `docs/UEBERGABE.md`, sofern vorhanden.
- Beachte alle Projektregeln.
- Keine Git-Commits oder Pushes.
- `.gitignore` niemals überschreiben.
- Keine bestehenden Spielmechaniken eigenmächtig verändern.
- Keine Dateien löschen.
- Keine Änderungen ohne vorherige Analyse und nachvollziehbare Begründung.
- Keine unbelegten Behauptungen über erfolgreiche Tests.
- Verwende vorhandene Testskripte und führe Tests headless aus.
- Arbeite mit Godot 4.7.2.

## Zusammenarbeit

Du bist ein unabhängiger Prüf- und Entwicklungsagent.

Claude bleibt für die Architektur und die Koordination verantwortlich.

Deine Aufgabe ist es, Probleme zu erkennen, konkrete Lösungen vorzuschlagen und klar abgegrenzte Aufgaben vorzubereiten.

## Ergebnis

Erstelle einen Bericht mit:

- Gesamtzustand des Projekts
- Kritischen Fehlern
- Mittelschweren Problemen
- Kleinen Verbesserungsmöglichkeiten
- Multiplayer-Risiken
- Performance-Potenzial
- Fehlenden Tests
- Konkreten Handlungsempfehlungen

Priorisiere nach:
1. Kritische Fehler
2. Datenverlust und Multiplayer-Probleme
3. Gameplay-Fehler
4. Performance
5. Codequalität

**Wichtig:** Beginne ausschließlich mit der Analyse. Verändere zunächst keine Dateien. Warte anschließend auf meine Freigabe.