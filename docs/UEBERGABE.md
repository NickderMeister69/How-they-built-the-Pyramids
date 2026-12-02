# Übergabe (Stand 02.12.2026, 14:15 – Claude Code)

Bis 0.9.1 wurde in einer claude.ai-Sitzung entwickelt, ab 0.9.2 arbeitet Claude Code direkt auf Nicks PC.

## Stand
- **Fertig, wartet auf Nicks Commit: v0.9.3** – Steinrampe, neue Sounds, Lautstärke-Regler. Bericht: `docs/BERICHT_0.9.3.md`. Tests 291/291 Logik, 114/114 Netzwerk, EXE gebaut.
- Letzter Commit davor: v0.9.2 (`289a7f9`).
- **Offen von Nick:** Rückmeldung zu den Sounds (`build\sounds\*.wav`).

## Nächste Schritte danach (offene Aufgaben in `DEVELOPMENT_STATUS.md`)
1. Rest Reiter „Pyramide“ (Steinrampe ist fertig): Gerüstplattform (40), Breite Gerüstplattform (70), Schlittenaufzug (frei ab 800) – Texte in `docs/REFERENZ_VIDEOS.md`.
2. Sänfte des Pharaos (250).
3. Punkt 10: eigene **Namen** – Nick eine Vorschlagsliste vorlegen, er entscheidet.
4. Punkte 2, 3, 4, 9 (Mittagsherd u. a.) brauchen Werte aus den Videos – nichts erfinden.

## Hinweise
- Nick lässt die Arbeit von einer zweiten Claude-Sitzung prüfen: pro Version einen Bericht `docs/BERICHT_X.Y.Z.md` (gemacht, Probleme, nicht gemacht, Prüfvorschläge).
- `tools\test.ps1` filtert ERROR-Zeilen; zwei alte Formatfehler in `_gold_tests` (einzelnes `%` in Meldungen) sind bekannt und harmlos.
- Python über stdin-Heredoc mit Umlauten: `python -X utf8` verwenden, sonst kaputte Zeichen.
- Exportvorlagen 4.7.2 sind installiert; `tools\build.ps1` bricht bei Exportfehlern nicht ab – Zeitstempel der EXE prüfen.
- Godot-Benutzerordner: `%APPDATA%\Godot\app_userdata\PyramidCoop\` (Spielstände `saves\`, Einstellungen `settings.cfg`).
