# Quickstart: Prüfung der Polierstein-Haltung

Alle Befehle in PowerShell im Projektordner.

1. Logik-Tests: `.\tools\test.ps1` → `ERGEBNIS: 0 Fehler`; die neuen Prüfungen
   „Polierstein-Haltung …“ (Neigung 10–20°, Blick ≤ 10°, kein Einsinken, Klotz an der Fläche) sind grün.
2. Screenshots (ein Shabti, dann zwei):
   `.\tools\shot.ps1 polish1 --host shot_polish --spawn polierstein --pworker 1 --cam x,y,z,yaw,pitch`
   `.\tools\shot.ps1 polish2 --host shot_polish2 --spawn polierstein --pworker 2 --cam x,y,z,yaw,pitch`
   Erwartet: Shabti sitzt auf dem Holzpodest, leicht vorgebeugt, Kopf zum Ziegel, Klotz liegt an der
   Ziegelfläche, nichts steckt im Tisch oder Podest (SC-001, SC-007).
3. Netzwerk (gebündelt): `.\tools\nettest.ps1` → `HOST_HASH = CLIENT_HASH`, `fails=0` (SC-005).
