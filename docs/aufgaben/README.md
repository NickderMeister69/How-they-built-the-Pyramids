# Aufgaben für OpenCode

> Von 0.9.10 bis 0.9.12 eingestellt. **Seit 03.12.2026 nachmittags wieder aktiv** (Nick: „gib opencode aufgaben“). Die Spielerdoku wird weiter aus den Spieldaten erzeugt (`tools\docs.ps1`) und nicht von Hand geändert.

Jede Datei `A-xxx-….md` ist eine abgeschlossene Aufgabe. Ablauf:

1. **Claude** schreibt die Aufgabe (Ziel, erlaubte Dateien, Abnahmekriterien, Prüfbefehle). Status `OFFEN`.
2. **Nick** startet OpenCode im Projektordner und schreibt: `Bearbeite docs/aufgaben/A-001-….md nach AGENTS.md`.
3. **OpenCode** setzt um, prüft mit den Befehlen aus der Aufgabe, schreibt den Bericht, Status `FERTIG – WARTET AUF REVIEW`.
4. **Nick** sagt Claude Bescheid. **Claude** prüft den Diff, lässt alle Tests laufen, schaut sich das Ergebnis an
   (Screenshots) und setzt `ABGENOMMEN` oder schreibt unter `## Nachbesserung`, was fehlt.
5. Erst nach `ABGENOMMEN` committet Nick.

Regel gegen Konflikte: Eine Datei gehört immer nur einer KI gleichzeitig. Was OpenCode gerade bearbeitet,
steht in der Aufgabe unter „Erlaubte Dateien“ – Claude fasst diese Dateien so lange nicht an.

| Aufgabe | Thema | Bearbeiter | Status |
|---|---|---|---|
| A-001 | Multiplayer-Anleitung für Freunde | OpenCode (qwen3.5:9b) | ABGENOMMEN (2 Runden) |
| A-002 | Neue Soundeffekte für Antrieb und Bänder | OpenCode (gpt-oss:20b) → Claude | ABGENOMMEN (von Claude fertiggestellt) |
| A-003 | Schöneres Modell: Ziegelkiste und Formenregal | Claude (übernommen) | ABGENOMMEN |
| A-004 | Bauplan-Liste für Spieler (`docs/BAUPLAENE.md`) | OpenCode (gpt-oss:20b) | ABGENOMMEN (2 Runden) |
| A-005 | Upgrade-Liste für Spieler (`docs/UPGRADES.md`) | OpenCode (gpt-oss:20b) | ABGENOMMEN (Form von Claude korrigiert) |
| A-006 | Shabti-Übersicht für Spieler (`docs/SHABTI.md`) | OpenCode | ABGENOMMEN (mit Korrekturen) |
| A-007 | Monumente-Übersicht für Spieler (`docs/MONUMENTE.md`) | OpenCode (gpt-oss:20b) | ABGENOMMEN (Aufgabendatei von Claude bereinigt) |
| A-008 | Tastenliste für Spieler (`docs/STEUERUNG.md`) | OpenCode (gpt-oss:20b) | ABGENOMMEN (ohne Korrekturen) |
| A-009 | Maschinen-Upgrades für Spieler (`docs/MASCHINEN.md`) | OpenCode (gpt-oss:20b) | ABGENOMMEN (2 Runden, Form von Claude korrigiert) |
| A-010 | Bauplan-Liste auf Stand 0.8.5 (`docs/BAUPLAENE.md`) | OpenCode (gpt-oss:20b) | ABGENOMMEN (Tabellenformat von Claude korrigiert) |
| A-011 | Shabti-Übersicht: Spezialgebiete und Neu würfeln (`docs/SHABTI.md`) | OpenCode (gpt-oss:20b) | ABGENOMMEN (Werte erfunden, Inhalt von Claude neu geschrieben) |
| A-012 | Bauplan-Liste: „Spaß und Chaos“ und Sonnensegel (`docs/BAUPLAENE.md`) | OpenCode (gpt-oss:20b) | ABGENOMMEN (eine Kleinigkeit korrigiert) |
| A-013 | Bauplan-Liste: Wurfmaschinen, Maurermeißel, Reiter „Pyramide“ (`docs/BAUPLAENE.md`) | OpenCode (gpt-oss:20b) | ABGENOMMEN (desc statt short, Zahlenformat korrigiert) |
| A-014 | Eigene Kartentexte in Bauplan- und Upgrade-Liste (`docs/BAUPLAENE.md`, `docs/UPGRADES.md`) | Claude (statt OpenCode) | ABGENOMMEN |
| A-015 | Bauplan-Liste: Gerüste und Schrägaufzug; Steuerung: Taste T (`docs/BAUPLAENE.md`, `docs/STEUERUNG.md`) | OpenCode → Claude | ERLEDIGT (0.9.10, von Claude; OpenCode wird nicht mehr genutzt) |
| A-016 | Eigene Bilder für die Bauplan-Karten im Reiter „Ton“ (`scripts/ui/PlanIcon.gd`, neu) | OpenCode → Claude | ERLEDIGT (Ergebnis unbrauchbar, von Claude neu geschrieben) |
| A-017 | Spielerdoku prüfen: steht alles drin? (nur Bericht) | OpenCode | ERLEDIGT (0.9.14) |
| A-018 | Eigene Bilder für die Reiter „Gold“ und „Veredeln“ (`scripts/ui/PlanIcon.gd` ergänzen) | Claude (OpenCode nicht abgenommen) | ERLEDIGT in 0.9.15 – nicht mehr an OpenCode geben |
