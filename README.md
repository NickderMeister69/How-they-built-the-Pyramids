# PyramidCoop

Koop-Bauspiel für 1–8 Spieler: Lehm am Nil schöpfen, Ziegel formen und trocknen, gemeinsam eine Stufenpyramide aus **23.426 einzelnen Ziegeln** errichten. Nachbau des Gameplays von *How They Built the Pyramids* (Pattez Games) mit **eigenem Code und eigenen, prozedural erzeugten Assets** – keine Originaldateien, keine Originalnamen/-logos.

## Spielen (Windows)

1. `build/windows/PyramidCoop.exe` starten (keine Installation, keine Godot-Installation nötig).
2. **Neue Welt erstellen** → du bist Host.
3. Freunde einladen: **Esc → Freunde einladen** → Code weitergeben. Freund: **Spiel beitreten** → Code eingeben.

### Steuerung

| Taste | Aktion |
|---|---|
| WASD / Maus | Laufen / Umsehen |
| Leertaste / Shift | Springen (eine Ziegelstufe hoch) / Rennen |
| 1 / 2 / 3 | Hände / Lehmschale / Baumeisterhammer |
| LMB | Lehm schöpfen, in Form gießen, Ziegel nehmen, Ziegel setzen, Bauplan platzieren |
| RMB | Hände: Ziegel werfen · Hammer: Baupläne öffnen / Platzierung abbrechen |
| G | Ziegel fallen lassen |
| E | Ziegel aus Kiste nehmen · im Bauplan-Menü: nächster Tab |
| Q | im Bauplan-Menü: vorheriger Tab |
| F | Körpertraining öffnen (an der Trainingsbank) · im Bauplan-Menü: Suche |
| R | Bauplan drehen |
| X | Hammer: Objekt verkaufen |
| Enter | Chat |
| Esc | Pausemenü |

### Spielablauf

1. Lehmschale [2] → am Nilufer Lehm schöpfen (3× = 600 g).
2. Lehm in eine Lehmform gießen → trocknet ca. 20 s.
3. Hände [1] → fertigen Ziegel nehmen → zur Pyramide tragen → auf eine grün markierte Stelle setzen. Jede Stelle braucht einen Ziegel darunter.
4. Münzen für weitere Formen, Ventilatoren, Lehmtrichter, Kisten (Hammer [3] → RMB) und Körpertraining ausgeben.

## Online spielen ohne Kosten

Der Host-PC ist der Server (UDP-Port **24680**). Kein Abo, kein Relay, kein Mietserver. Drei Wege:

| Weg | Was zu tun ist |
|---|---|
| **UPnP** (automatisch) | Unterstützt der Router UPnP, öffnet das Spiel den Port selbst. Code „Internet“ weitergeben. |
| **Portweiterleitung** | Im Router UDP 24680 an den Host-PC weiterleiten. Code „Internet“ weitergeben. |
| **Virtuelles LAN** (empfohlen bei CGNAT/DS-Lite) | Alle installieren z. B. Tailscale, ZeroTier oder Radmin VPN (kostenlose Stufen). Code „VPN“ weitergeben. |

Die Windows-Firewall fragt beim ersten Hosten nach – **Zugriff erlauben**. Kostenlose VPN-Stufen können vom Anbieter geändert werden; das Spiel selbst hängt von keinem Dienst ab.

## Entwickeln

- Godot **4.7.2** (Standard-Version, kein .NET) öffnen → `project.godot` importieren → F5.
- Tests: siehe [TESTING.md](TESTING.md). Architektur: [ARCHITECTURE.md](ARCHITECTURE.md). Stand: [DEVELOPMENT_STATUS.md](DEVELOPMENT_STATUS.md). Referenzanalyse: [docs/FEATURE_MATRIX.md](docs/FEATURE_MATRIX.md).
- Windows-Build: `godot --headless --export-release "Windows Desktop" build/windows/PyramidCoop.exe` (Exportvorlagen 4.7.2 nötig).

Spielstände: `%APPDATA%\Godot\app_userdata\PyramidCoop\saves\` (mit automatischem `.bak`).
