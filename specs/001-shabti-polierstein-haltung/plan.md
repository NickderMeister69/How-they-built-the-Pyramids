# Implementation Plan: Shabti-Arbeitshaltung am Polierstein

**Branch**: `001-shabti-polierstein-haltung` (nur Spec-Ordner, Arbeit auf `main`) | **Date**: 2026-12-06 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/001-shabti-polierstein-haltung/spec.md`

## Summary

Reine Darstellungsänderung am Polierstein: Holzpodest statt Ziegelhocker, Vorneigung beim Schrubben
dauerhaft 10–20°, Kopf als eigener Teil, der auf den Ziegel blickt, Ausgleich gegen Einsinken beim
Kippen, Schrubbklotz liegt an der Ziegelfläche an und fährt darüber hin und her, weiches Hinsetzen und
Aufstehen (≤ 0,5 s). Alles wird aus dem schon verteilten Shabti-Zustand (`sit`, `face`, `act`, `pose`)
abgeleitet; keine neuen Netzwerkfelder, keine Logikänderung.

## Technical Context

**Language/Version**: GDScript, Godot 4.7.2
**Primary Dependencies**: keine neuen; Grundformen über `WorldBuilder`
**Storage**: N/A (kein Spielstand-Feld; `SAVE_VERSION` bleibt 11)
**Testing**: `tests/run_tests.gd` (statische Funktionen von `ShabtiView`), `tests/AutoTest.gd` (Gast sieht
`sit`/`act`), Screenshot-Hook `--pworker` in `tests/Screenshot.gd`; Ausführung über `tools\*.ps1`
**Target Platform**: Windows-Desktop
**Project Type**: Mehrspieler-Spiel (1–8 Spieler, Host-autoritativ)
**Performance Goals**: keine Mehrkosten spürbar – je Shabti einige Rechenoperationen pro Bild
**Constraints**: FR-012/FR-013 – andere Maschinen und Spiellogik unverändert
**Scale/Scope**: 2 Dateien Spielcode (`scripts/world/ShabtiView.gd`, `scripts/world/WorldObjectView.gd`)

## Constitution Check

*GATE: vor Phase 0 und nach Phase 1 geprüft.*

| Prinzip | Prüfung | Ergebnis |
|---|---|---|
| I. Architekturtreue | Nur `scripts/world/` (Darstellung); Figur bekommt einen Kopf-Knoten, Aussehen unverändert; keine neuen Systeme | ✅ |
| II. Referenztreue | Lage/Höhe [B vI 0:28:06/0:28:24]; Holz statt Ziegel als eigene Gestaltung; Winkel [A, Nick] | ✅ |
| III. Multiplayer | Keine neuen Felder; Gäste rechnen aus `sit`/`face`/`act`/`pose` | ✅ |
| IV. Testpflicht | Logik-Tests für Neigung, Blick, Bodenausgleich, Klotzlage; AutoTest bleibt; Screenshots | ✅ |
| V. Dokumentation | Versionen hochzählen, `docs.ps1`, Status/Testing/Feature-Matrix | ✅ |
| VI. Agenten | Zwei kleine, eng gekoppelte Dateien – keine Delegation sinnvoll | ✅ |
| VII. Automatisierung | Commit/Push nach Tests | ✅ |

Nach Phase 1 unverändert ✅. Keine Abweichungen → „Complexity Tracking“ entfällt.

## Project Structure

### Documentation (this feature)

```text
specs/001-shabti-polierstein-haltung/
├── spec.md
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── checklists/requirements.md
└── tasks.md
```

Kein `contracts/`: die Funktion hat keine Schnittstelle nach außen und keine neuen Netzwerknachrichten.

### Source Code (repository root)

```text
scripts/world/ShabtiView.gd        # Haltung, Kopf, Bodenausgleich, Schrubber, weiches Sitzen
scripts/world/WorldObjectView.gd   # _build_polish(): Holzpodest statt Ziegelhocker
tests/run_tests.gd                 # neue _polish_pose_tests()
scripts/core/Cfg.gd, export_presets.cfg   # Versionen
```

**Structure Decision**: bestehende Ordner, keine neuen Dateien im Spielcode.
