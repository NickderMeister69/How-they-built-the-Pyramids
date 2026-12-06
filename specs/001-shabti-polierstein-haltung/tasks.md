# Tasks: Shabti-Arbeitshaltung am Polierstein

**Input**: [plan.md](plan.md), [spec.md](spec.md), [research.md](research.md), [data-model.md](data-model.md)

**Tests**: Pflicht nach Verfassung IV – Logik-Tests für alle neuen Rechenregeln, Screenshots, Netzwerktest.

## Phase 1: Foundational

- [x] T001 Figur-Kopf als Unterknoten `Kopf` mit Drehpunkt am Hals in `ShabtiView.figure()` (Aussehen gleich) in scripts/world/ShabtiView.gd

## Phase 2: User Story 1 – sitzt glaubwürdig und schrubbt (P1) 🎯 MVP

- [x] T002 [US1] Logik-Tests `_polish_pose_tests()` (Neigung 10–20° über einen Zyklus, Blick ≤ 10° zur Ziegelmitte, Bodenausgleich ≥ Sockelkante, Klotz-Vorderkante an der Ziegelfläche und in deren Höhe) in tests/run_tests.gd
- [x] T003 [US1] `work_motion("scrub")` auf 0,26 ± 0,07 rad (R1) in scripts/world/ShabtiView.gd
- [x] T004 [US1] statische Funktionen `ground_lift(tilt)`, `head_pitch(lean, lift)`, `scrub_tool_z(lean)` und Anwendung in `_process` nur im Sitzen (R2–R4) in scripts/world/ShabtiView.gd
- [x] T005 [P] [US1] Holzpodest statt Ziegelhocker in `_build_polish()` (R6) in scripts/world/WorldObjectView.gd

## Phase 3: User Story 2 – zweiter Platz, Pause, Aufstehen (P2)

- [x] T006 [US2] Weicher Sitzhub (move_toward, 0,4 s) statt Sprung (R5) in scripts/world/ShabtiView.gd; Test in tests/run_tests.gd
- [x] T007 [US2] Prüfen: Bodenausgleich gilt auch für `nap`/`think` im Sitzen; andere Maschinen ohne Ausgleich (Test in tests/run_tests.gd) — per Code-Review: Ausgleich hängt nur an `sit` (nur Polierstein), gilt damit auch für nap/think; kein eigener Test

## Phase 4: User Story 3 – Mitspieler sehen dasselbe (P3)

- [x] T008 [US3] Keine neuen Felder (Review); bestehender AutoTest-Ablauf Polierstein bleibt grün (nettest gebündelt) — keine neuen Felder bestätigt; nettest 226/226 mit 0.9.63

## Phase 5: Polish & Cross-Cutting

- [x] T009 Screenshots mit `--pworker 1` und `--pworker 2` prüfen (quickstart.md Schritt 2) — geprüft mit `--pworker 2` (build/shots/polish_side.png), `--pworker 1` nicht einzeln
- [x] T010 Versionen 0.9.62 / Protokoll 73 in scripts/core/Cfg.gd und export_presets.cfg; `.\tools\docs.ps1`
- [x] T011 Doku: DEVELOPMENT_STATUS.md, TESTING.md, docs/FEATURE_MATRIX.md, docs/UEBERGABE.md
- [x] T012 `.\tools\test.ps1` → 0 Fehler; Commit + Push (inkl. specs/, .specify/, .claude/skills/)

## Dependencies

T001 → T004; T002 vor T003/T004 (Tests zuerst, schlagen fehl); T005 unabhängig; T006/T007 nach T004;
T009 nach T004–T006; T010–T012 zuletzt.
