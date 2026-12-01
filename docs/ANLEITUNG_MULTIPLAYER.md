# Pyramid Coop – Multiplayer-Anleitung für Freunde

Willkommen! In **Pyramid Coop** baut ihr gemeinsam eine riesige Stufenpyramide aus 23.426 Ziegeln.  
Dies ist ein lokaler Nachbau von *How They Built the Pyramids* mit eigenem Code und eigenen Assets.

---

## 🎮 Spiel starten

Alle Spieler brauchen **dieselbe Version** der Datei `PyramidCoop.exe` aus dem Hauptordner (dieselbe Build-Version).  
Startet sie, wählt im Hauptmenü:

- als Host: **„Neue Welt erstellen"**
- als Gast: **„Spiel beitreten"**

Die Steuerung steht in der `README.md`.

---

## 📡 Online spielen – wer ist Host, wer Gast?

### Der Host (startet die Welt)

1. Startet das Spiel und wählt **„Neue Welt erstellen"**.
2. Gebt einen **Namen** ein (z. B. „Unsere Pyramide") → klickt auf **„Erstellen und hosten"** (falls der Name existiert: via **„Welt laden"** öffnen).
3. Beim ersten Hosten fragt Windows, ob PyramidCoop auf das Netzwerk zugreifen darf → klickt auf **„Zugriff zulassen"**.
4. Nach dem Starten erscheint im **Pausemenü (Esc → Freunde einladen)** ein **Beitrittscode** – dieser wird weitergegeben an die Gäste.

### Der Gast (tritt der Welt bei)

1. Startet das Spiel und wählt **„Spiel beitreten"**.
2. Gebt den **Beitrittscode** des Hosts in das Feld **„Code oder IP"** ein → klickt auf **„Beitreten"**.
3. Codes kopiert der Host im Pausemenü mit dem Button **„Kopieren"**.

---

## 🔑 Beitrittscodes verstehen

Der Code (z. B. `K7Q2M-4XH9P`) ist eine verkürzte Darstellung von **IP-Adresse + Port** des Hosts.  
Es gibt drei Arten von Codes:

| Code-Typ | Wann er erscheint | Wie du ihn weitergibst |
|---|---|---|
| **Internet** | Wenn dein Router UPnP unterstützt oder manuell Port 24680 (UDP) weitergeleitet hast | Gib den Code weiter, der mit **„Internet"** beschriftet ist |
| **VPN** | Bei IP-Adressen mit `100.` (Tailscale) oder `26.` (Radmin VPN) | Gib den Code mit **„VPN"** weiter |
| **LAN** | Heimisches Netzwerk oder ZeroTier (andere IPs) | Gib den Code mit **„LAN"** weiter |

---

## 🛠️ Wenn es nicht klappt – Lösungen

### Windows-Firewall blockiert den Host?

Beim ersten Hosten fragt Windows, ob PyramidCoop auf das Netzwerk zugreifen darf → **„Zugriff zulassen"** klicken.  
Hast du das versehentlich abgelehnt: Windows-Einstellungen → „Firewall- und Netzwerkschutz“ → „Zugriff von App durch Firewall zulassen“ → PyramidCoop anhaken.

Den UPnP-Status siehst du im Pausemenü unter **„Freunde einladen"**:
- **„UPnP: aktiv (Port 24680 geöffnet)"** oder
- **„nicht verfügbar – Portweiterleitung oder VPN nutzen"**

### Port 24680 nicht erreichbar?

Falls der Code „Internet" beim Gast die Meldung zeigt:  
**„Verbindung fehlgeschlagen (Host nicht erreichbar?)"** (siehe unten bei Fehler).

#### Option A: UPnP am Router aktivieren

1. Logge dich bei deinem Router ein
2. Such nach **UPnP** in den Einstellungen und aktiviere ihn
3. Starte neu als Host – das Spiel öffnet dann automatisch den Port 24680 (UDP)

#### Option B: Manuelle Portweiterleitung

1. Im Router-Interface eine Portweiterleitung finden (meist unter „Port Forwarding" oder „Virtual Server")
2. Erstelle eine neue Regel:
   - Dienstname: `PyramidCoop`
   - Protokoll: `UDP`
   - Interner Port: `24680` → Externer Port: `24680`
   - Ziel-IP: Die IP deines PCs im lokalen Netzwerk (z. B. 192.168.1.50)
3. Speichere die Regel und starte den Host neu

#### Option C: Virtuelles LAN verwenden (empfohlen bei CGNAT/DS-Lite)

Wenn du keinen Zugriff auf deinen Router hast oder kein UPnP funktioniert:

1. Installiere ein kostenloses virtuelles Netz wie **Tailscale** (IP beginnt mit `100.`), **Radmin VPN** (`26.`) oder **ZeroTier** (andere IP-Bereiche)
2. Alle Spieler installieren die gleiche App und verbinden sich mit demselben Netzwerk
3. Hole deine neue IP-Adresse aus der App (z. B. 100.x.x.x bei Tailscale)
4. Starte als Host – das Spiel erkennt das VPN-Netzwerk automatisch und bietet einen **„VPN"-Code** (nur Tailscale/Radmin) oder **„LAN"-Code** (ZeroTier) an

---

## 📜 Lizenzhinweis

Dies ist ein Fan-Nachbau des Spiels *How They Built the Pyramids* (Pattez Games).  
Das Projekt verwendet keinen offiziellen Code von Pattez, keine Original-Assets und nutzt eigene Namen.  

---

## 🆘 Hilfe?

Falls ihr Probleme beim Multiplayer habt:

- Prüfe, ob die Windows-Firewall den Zugriff erlaubt
- Prüfe bei deinem Router: UPnP aktiv oder Portweiterleitung 24680/UDP
- Siehe im Pausemenü („Freunde einladen"), ob UPnP aktiv ist
- Versuche ein virtuelles LAN (Tailscale/Radmin VPN) als Alternative – ZeroTier erscheint als LAN-Code
- Lies die Fehlermeldung genau: „Verbindung fehlgeschlagen (Host nicht erreichbar?)" zeigt meist Firewall/Portprobleme

**Viel Spaß beim gemeinsamen Bauen!** 🏗️✨
