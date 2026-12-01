# Testen

## 1. Logik-Tests (ohne Grafik)

```
godot --headless --path . --script res://tests/run_tests.gd
```

## 2. Netzwerk-Integrationstest – zwei echte Instanzen

```
godot --headless --path . -- --host autotest_welt --autotest
godot --headless --path . -- --join 127.0.0.1:24680 --autotest --name Gast
```

Der Client spielt über das Netzwerk: Lehm schöpfen → Form füllen → Trocknung abwarten → Ziegel nehmen → setzen, werfen (Physik) → aufheben → setzen, Kiste befüllen/leeren, abgelehnte Aktionen (ungestützt, belegt, zu wenig Münzen), Chat. Danach vergleicht der Host die Zustands-Prüfsumme und testet Speichern/Laden.

## 3. Mehrspieler-Test

```
godot --headless --path . -- --host mp --autotest --joinonly --port 24690
godot --headless --path . -- --join 127.0.0.1:24690 --autotest --joinonly --name C1   (mehrfach, C1..C7)
```

## 4. Screenshots zur Sichtprüfung

```
godot --path . -- --host demo --demo 6200 --cam 8,1,-45,200,8 --shot shot.png
```

## Testbericht – 01.12.2026

| Test | Umgebung | Ergebnis |
|---|---|---|
| Logik-Tests | Linux headless, Godot 4.7.2 | ✅ 26/26 |
| 2-Instanzen-Netzwerktest | Linux headless, localhost | ✅ 38/38 Client + 3/3 Host, Prüfsummen identisch |
| Gleicher Test mit dem exportierten Windows-Paket (PCK aus der EXE) | Linux headless | ✅ 38/38, Prüfsummen identisch |
| 6 gleichzeitige Instanzen (Host + 5 Clients) | Linux headless | ✅ alle sehen 6 Spieler |
| Rendering Forward+ (Vulkan) | Software-GPU (lavapipe) | ✅ Welt, Pyramide, HUD, Bauplan-, Pause-, Hauptmenü sichtgeprüft (`docs/screenshots/`) |
| Windows-EXE starten | **nicht möglich** (kein Windows/Wine in der Testumgebung) | ⬜ offen – erster Test auf deinem PC |
| Online über zwei echte PCs / Router (UPnP, Portweiterleitung, VPN) | **nicht möglich** in der Testumgebung | ⬜ offen |
| Eingabe per Maus/Tastatur, Spielgefühl, FPS auf RTX 4060 | nur auf echter Hardware prüfbar | ⬜ offen |

### Manuelle Checkliste für den ersten Windows-Test

1. EXE startet, Hauptmenü erscheint.
2. Neue Welt → Lehm schöpfen (2, LMB am Ufer) → Form füllen → nach ~20 s Ziegel nehmen (1, LMB) → an Pyramide setzen.
3. Ziegel werfen (RMB) und aufheben.
4. Hammer (3) → RMB → Lehmform kaufen (25 Münzen) → platzieren.
5. Esc → Speichern → Hauptmenü → Welt laden → Zustand identisch.
6. Zweite Instanz auf demselben PC: Spiel beitreten → `127.0.0.1` → beide sehen sich, Ziegel synchron.
7. Freund im Internet: Code aus Esc → Freunde einladen.
