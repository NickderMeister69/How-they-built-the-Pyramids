# PyramidCoop

Koop-Bauspiel für 1–8 Spieler: Lehm am Nil schöpfen, Ziegel formen und trocknen, gemeinsam eine Stufenpyramide aus **23.426 einzelnen Ziegeln** errichten. Mechaniken und Werte orientieren sich an *How They Built the Pyramids* (Pattez Games); Code, Texte, Namen und die prozedural erzeugten Assets sind eigene – keine Originaldateien, keine Originalnamen/-logos.

## Spielen (Windows)

1. `PyramidCoop.exe` im Hauptordner starten (keine Installation, keine Godot-Installation nötig).
   > **Windows-Warnung „Der Computer wurde durch Windows geschützt“?** Das Spiel ist (noch) nicht digital signiert, deshalb warnt Windows SmartScreen bei heruntergeladenen Programmen ohne Signatur. Klick auf **„Weitere Informationen“** und dann auf **„Trotzdem ausführen“**. Alternativ vor dem ersten Start: Rechtsklick auf `PyramidCoop.exe` → **Eigenschaften** → unten Haken bei **„Zulassen“** → OK. Das Spiel installiert nichts und ändert keine Windows-Einstellungen. Es sendet Daten nur an die Mitspieler, mit denen du dich selbst verbindest; als Host bittet es deinen Router per UPnP, den Spiel-Port freizugeben (beim Beenden wird die Freigabe wieder entfernt).
2. **Neue Welt erstellen** → du bist Host.
3. Freunde einladen: **Esc → Freunde einladen** → Code weitergeben. Freund: **Spiel beitreten** → Code eingeben.

### Steuerung

Alle Tasten lassen sich unter **Einstellungen → Steuerung** ändern. Unter **Einstellungen → Hilfe** steht alles zum Nachlesen.

| Taste | Aktion |
|---|---|
| WASD / Maus | Laufen / Umsehen · gegen eine Stufe laufen = klettern |
| Leertaste / Shift | Springen / Rennen |
| 1 / 2 / 3 oder B / 4 | Hände / Lehmschale / Baumeisterhammer / Peitsche des Aufsehers |
| LMB | Lehm schöpfen (halten), in Formen gießen, Ziegel nehmen, Ziegel setzen, Bauplan bauen |
| RMB | Hände: auf Formen pusten (bzw. fächeln) oder Ziegel werfen · Hammer: Baupläne · Peitsche: Zuruf ans Team |
| LMB mit Peitsche | Knallen: Shabti vor dir arbeiten 8 s lang schneller |
| V | Ansicht: Ego → Third-Person von hinten → von vorne (eigene Ergänzung) |
| E | Benutzen: Basar, Nil-Kai (Händler), Hantelbank/Laufband, Schattenhütte (hinsetzen), Wasserkrug (alle 2 Min.), Schilfliege, Ziegel aus Kiste, Karren schieben/loslassen · am Polierstein halten + Maus bewegen = polieren |
| Tab (halten) | Übersicht: Team, Spieler, Produktion, Shabti, Segen, Upgrades |
| Q halten | Hammer: Abreißen |
| Shabti | LMB aufheben · LMB auf Arbeitsposten/Polierstein/Hantelbank/Laufband = an die Arbeit · Q absetzen · Mausrad nächster · F Profil |
| E am Arbeitsposten | Job wechseln: Schleppen → Schlammen → Bauen |
| Förderbänder (Hammer) | LMB gedrückt halten und ziehen = Linie verlegen · R Pfeil drehen · Strg umkehren · Q halten entfernen |
| Kurbel / Tretrad | Linke Maustaste gedrückt halten |
| F auf Tempo-Zahnräder | Drehzahlräder: Übersetzung wählen und verbessern |
| Förderbänder (Hände) | LMB Ziegel drauflegen · E Ziegel nehmen · E am Sortierer: Ausgang umstellen |
| R / G | Bauplan drehen / Ziegel fallen lassen |
| T halten | Gebäude aufheben und samt Inhalt versetzen (LMB absetzen, R drehen) |
| F | Upgrades an Maschinen / Shabti-Profil |
| Enter / Esc | Chat / Pausemenü |
| Strg+K | Konsole für den Notfall (Host immer, Gäste nur mit Freigabe; Befehle in [docs/KONSOLE.md](docs/KONSOLE.md)) |

### Spielablauf

1. Lehmschale [2] → am Nil (Tongrube) LMB halten.
2. Lehm ins Formgestell gießen, mit RMB pusten, bis die Ziegel trocken sind.
3. Ziegel nehmen [1] → zur Pyramide → setzen. Jeder Ziegel zahlt den Wert seiner Schicht. Gesetzt wird frei, auch schon auf höheren Ebenen.
4. Münzen an der **Werkbude** (E) und für **Baupläne** (B, RMB) ausgeben; im **Fitnessstudio** Stärke und Tempo trainieren.
5. Bleib im Schatten oder trink aus dem Wasserkrug – sonst kippst du in der Hitze um.
6. Ab 400 Ziegeln öffnet der **Shabti-Markt**: Shabti kaufen, zu einem **Arbeitsposten** tragen und sie schleppen, schlammen oder bauen lassen. Sie kosten ein wenig Lohn pro Minute aus der Teamkasse – ist sie leer, streiken sie.
7. **Förderbänder** bringen Ziegel aus Kisten und Lagern automatisch dorthin, wo sie gebraucht werden, mit Rampen auch die Pyramidenstufen hinauf.
8. **Antrieb:** Handkurbel, Tretrad oder Nil-Wasserrad per Welle mit Maschinen verbinden (Schlammrad, Blasebalg, Zahnradhand). Jede Maschine braucht Belastung je Umdrehung – zu viel, und alles steht.
9. Fünf **Monumente** mit Ziegeln füllen (Segen für immer), ab 2.000 Ziegeln **Händlerboote** am Nil-Kai bedienen, am Ende die Spitze gemeinsam **krönen**.

Alle Baupläne, Maschinen, Monumente, Shabti und Upgrades zum Nachschlagen: [docs/BAUPLAENE.md](docs/BAUPLAENE.md), [docs/MASCHINEN.md](docs/MASCHINEN.md), [docs/MONUMENTE.md](docs/MONUMENTE.md), [docs/SHABTI.md](docs/SHABTI.md), [docs/UPGRADES.md](docs/UPGRADES.md), [docs/STEUERUNG.md](docs/STEUERUNG.md) (aus den Spieldaten erzeugt).

## Online spielen ohne Kosten

Der Host-PC ist der Server (UDP-Port **24680**). Kein Abo, kein Relay, kein Mietserver. Drei Wege:

| Weg | Was zu tun ist |
|---|---|
| **UPnP** (automatisch) | Unterstützt der Router UPnP, öffnet das Spiel den Port selbst. Code „Internet“ weitergeben. |
| **Portweiterleitung** | Im Router UDP 24680 an den Host-PC weiterleiten. Code „Internet“ weitergeben. |
| **Virtuelles LAN** (empfohlen bei CGNAT/DS-Lite) | Alle installieren z. B. Tailscale, ZeroTier oder Radmin VPN (kostenlose Stufen). Code „VPN“ weitergeben. |

Die Windows-Firewall fragt beim ersten Hosten nach – **Zugriff erlauben**. Kostenlose VPN-Stufen können vom Anbieter geändert werden; das Spiel selbst hängt von keinem Dienst ab.

**Schritt für Schritt und Hilfe bei Problemen:** [HILFE.md](HILFE.md).

## Entwickeln

Mit Claude Code: Regeln und Abläufe stehen in `CLAUDE.md`, der Übergabestand in `docs/UEBERGABE.md`. Tests, Netzwerktest und Build laufen über die Skripte in `tools\` (PowerShell).

- Godot **4.7.2** (Standard-Version, kein .NET) öffnen → `project.godot` importieren → F5.
- Tests: siehe [TESTING.md](TESTING.md). Architektur: [ARCHITECTURE.md](ARCHITECTURE.md). Stand: [DEVELOPMENT_STATUS.md](DEVELOPMENT_STATUS.md). Referenzanalyse: [docs/FEATURE_MATRIX.md](docs/FEATURE_MATRIX.md).
- Befehle (PowerShell im Projektordner):
  - Logik-Tests: `powershell -ExecutionPolicy Bypass -File tools\test.ps1`
  - Netzwerktest (2 Instanzen): `powershell -ExecutionPolicy Bypass -File tools\nettest.ps1`
  - Spielerdoku neu erzeugen: `powershell -ExecutionPolicy Bypass -File tools\docs.ps1`
  - Windows-EXE: `powershell -ExecutionPolicy Bypass -File tools\build.ps1` → `PyramidCoop.exe` im Hauptordner (per `.gitignore` ausgenommen, Exportvorlagen 4.7.2 nötig)

Spielstände: `%APPDATA%\Godot\app_userdata\PyramidCoop\saves\` (mit automatischem `.bak`).
