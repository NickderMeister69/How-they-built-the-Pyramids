# Bericht 0.9.26 – Sitzhaltung in der Prunksänfte, Mehrspieler-Prüfung

## Was geändert wurde
- **Sänfte:** In der Third-Person-Sicht hing der Unterkörper der Figur (weißer Schurz) unter der Sitzfläche durch (`build\shots\saenfte026a.png`). Die Figur wird jetzt um 0,98 angehoben und sitzt auf dem Kissen (Oberkante 1,02).
  - Der Baldachin sitzt höher (3,2 statt 2,66), die Pfosten sind länger.
  - Die Hände liegen auf den Armlehnen, das Namensschild steht über dem Kopf.
  - Ego-Kamera und Zielen beginnen in der Sänfte bei 2,5 statt 1,62, also auf Augenhöhe der sitzenden Figur. Beim Aussteigen gilt wieder 1,62.
  - Die Werte stehen in `Cfg.LITTER_CUSHION_TOP`, `LITTER_CANOPY_Y`, `LITTER_SEAT_LIFT` und `LITTER_EYE` (alle [A], eigenes Modell).
- **Mehrspieler:** Neues Skript `tools\nettest8.ps1` startet einen Host und 7 Gäste (headless, `--joinonly`). Der Host wartet jetzt 40 s statt 20 s, bis alle Gäste geladen sind.
- **`.gitignore`:** Eine Zeile `/CLAUDE.md` ist angehängt, und `git rm --cached CLAUDE.md` nimmt die Datei aus dem Git. Lokal bleibt sie erhalten.

## Geprüft
- Logik 631/631 (neu: `_litter0926_tests`), Ladeprüfung 0 Fehler.
- Netzwerk 194/194, Prüfsummen von Host und Gast gleich, `fails=0`.
- 8 Spieler: Alle 7 Gäste melden `roster=8 players=8`, der Host meldet `HOST_MAX_ROSTER 8`.
- Screenshots `saenfte026b.png` (von hinten) und `saenfte026c.png` (von vorne).

## Offen / bitte prüfen
- **Beitritt über das Internet ist nicht getestet.** Alle automatischen Tests laufen auf einem PC über 127.0.0.1. Ob Router (UPnP oder Portweiterleitung, UDP 24680) und die Windows-Firewall mitspielen, lässt sich nur mit einem zweiten PC prüfen. Wenn es nicht klappt, ist der Weg über ein VPN (Tailscale) in HILFE.md beschrieben.
- Die Sänfte wirkt mit dem höheren Baldachin größer. Bitte im Spiel ansehen.
- Die Sänfte fährt weiterhin nicht die Pyramide hinauf (bekannt seit 0.9.7).
