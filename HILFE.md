# Pyramid Coop – Hilfe

Ihr baut zusammen eine Stufenpyramide aus 23.426 Ziegeln. Es spielen 1 bis 8 Leute. Einer eröffnet die Welt (der **Host**), die anderen treten bei (die **Gäste**).
Ein Konto braucht ihr nicht: Es gibt keinen Server und keine Anmeldung. Ihr verbindet euch direkt mit dem PC des Hosts.

---

## 1. Vor dem ersten Spiel
- Alle brauchen **dieselbe Version** von `PyramidCoop.exe`. Die Versionsnummer steht im Hauptmenü unten (z. B. „Version 0.9.11“). Unter Windows siehst du sie auch mit Rechtsklick auf die EXE → Eigenschaften → Details. Mit unterschiedlichen Versionen lehnt der Host den Gast ab: „Falsche Spielversion (Host: …)“.
- Trag im Hauptmenü oben deinen **Namen** ein. Du kannst ihn jederzeit ändern, dein Fortschritt bleibt erhalten. Deine eigenen Upgrades (z. B. von der Werkbude) und Trainingswerte hängen nicht am Namen, sondern an einer Kennung, die das Spiel auf deinem PC beim ersten Start anlegt.
- **Anderer PC:** Dort hat das Spiel eine andere Kennung, und du fängst mit deinen eigenen Upgrades neu an. Willst du deinen Stand mitnehmen, kopier die Zeile `id=…` im Abschnitt `[player]` aus `settings.cfg` (Ort siehe Abschnitt 5, „Wo liegen die Spielstände?“) in die `settings.cfg` auf dem neuen PC. Gib diese Kennung niemandem weiter, wer sie hat, spielt mit deinem Stand.
- Will jemand einen Namen, den schon ein anderer Spieler benutzt (auch wenn der gerade nicht da ist), hängt das Spiel eine Zahl an (aus „Nick“ wird „Nick2“).
- Welten aus Versionen vor 0.9.10: Wer als Erster mit seinem alten Namen beitritt, übernimmt den alten Stand dieses Namens.

## 2. Als Host eine Welt eröffnen
1. Hauptmenü → **Neue Welt erstellen**. Gib einen Namen ein, wähl die Größe (Klassisch oder Groß) und klick **Erstellen und hosten**.
   Eine gespeicherte Welt öffnest du über **Welt laden**.
2. Beim ersten Mal fragt Windows, ob PyramidCoop ins Netzwerk darf → **Zugriff zulassen**.
3. Im Spiel **Esc → Freunde einladen**. Dort stehen deine **Beitrittscodes**, jeder mit **Kopieren**-Knopf, und ob die Portfreigabe (UPnP) geklappt hat.
4. Schick deinem Freund den passenden Code (siehe Abschnitt 4).

Die Welt läuft auf deinem PC. Gäste können nur spielen, solange du im Spiel bist. Gespeichert wird beim Host, automatisch jede Minute und beim Verlassen. Von Hand geht es mit **Esc → Speichern**.

## 3. Als Gast beitreten
1. Hauptmenü → **Spiel beitreten**.
2. Den Code vom Host einfügen (z. B. `K7Q2M-4XH9P`) oder direkt eine Adresse wie `100.64.1.2:24680` → **Beitreten**.

## 4. Welcher Code ist der richtige?
Ein Code ist nur die IP-Adresse und der Port des Hosts in kurzer Form. Der Host sieht bis zu drei Arten:

| Code | Wann nehmen | Voraussetzung |
|---|---|---|
| **Internet** | Freund ist woanders, ihr nutzt kein VPN | Beim Host steht „UPnP: aktiv“ **oder** der Host hat am Router UDP-Port 24680 weitergeleitet |
| **VPN** | Ihr seid beide im selben virtuellen Netz (Tailscale `100.…`, Radmin VPN `26.…`) | Beide haben dasselbe Programm an und sind im selben Netz |
| **LAN** | Ihr seid im selben Heimnetz (gleiches WLAN), oder ZeroTier | Gleiches Netz |

Faustregel: **Gleiches WLAN → LAN-Code. Sonst erst den Internet-Code probieren, und wenn der nicht geht, ein VPN nehmen.**

## 5. Wenn es nicht klappt

### „Verbindung fehlgeschlagen (Host nicht erreichbar?)“
Der Gast erreicht den PC des Hosts nicht. Prüft der Reihe nach:
1. **Läuft die Welt beim Host?** Der Host muss im Spiel sein, nicht im Hauptmenü.
2. **Richtiger Code?** Bei Freunden außerhalb des Heimnetzes funktioniert ein LAN-Code nie.
3. **Windows-Firewall beim Host:** Windows-Einstellungen → „Firewall- und Netzwerkschutz“ → „Zugriff von App durch Firewall zulassen“ → PyramidCoop für privat **und** öffentlich anhaken. Danach die Welt neu hosten.
4. **Steht beim Host „UPnP: nicht verfügbar“?** Dann geht der Internet-Code nicht von allein. Möglichkeiten:
   - **UPnP im Router einschalten** (Router-Oberfläche, meist unter „Netzwerk“ oder „Freigaben“), dann die Welt neu hosten.
   - **Port von Hand weiterleiten:** Protokoll **UDP**, Port **24680** außen und innen, Ziel ist die PC-Adresse des Hosts im Heimnetz (steht beim LAN-Code in Klammern, z. B. 192.168.1.50).
   - **VPN nehmen** (nächster Punkt). Das klappt fast immer.
5. **VPN statt Router:** Viele Anschlüsse (Glasfaser, Kabel, Mobilfunk, oft „DS-Lite“ oder „CGNAT“) lassen von außen gar nichts herein, dann hilft auch keine Portweiterleitung. Installiert alle dasselbe virtuelle Netz, z. B. **Tailscale**, **Radmin VPN** oder **ZeroTier** (für ein paar Freunde kostenlos; die Bedingungen legt der Anbieter fest und kann sie ändern), tretet demselben Netz bei, und der Host hostet neu. Danach den **VPN-Code** (bei ZeroTier den **LAN-Code**) nehmen.
6. **Antivirus oder fremde Firewall** (z. B. aus einem Sicherheitspaket): PyramidCoop dort ebenfalls erlauben.

### „Falsche Spielversion“
Host und Gast haben unterschiedliche EXE-Dateien. Beide nehmen dieselbe, am besten vom Host weitergegeben.

### „Verbindung zum Host verloren“
Der Host hat das Spiel beendet, ist abgestürzt, oder seine Internetverbindung ist weg. Gäste landen im Hauptmenü. Der Fortschritt ist beim Host gespeichert, höchstens die letzte Minute fehlt. Host neu hosten lassen und wieder beitreten.

### Es ruckelt oder Dinge springen
- Meist ist die Verbindung zum Host langsam. Beim VPN hilft es, wenn alle denselben Dienst nutzen und niemand nebenbei große Downloads laufen hat.
- Hat der Host einen schwachen PC, sollte ein anderer hosten. Der Host rechnet die ganze Welt.

### Ich habe etwas kaputt gemacht oder hänge fest
- **Festgesteckt?** In der Konsole bringt `befreien` dich zurück ins Lager. Der Host darf sie immer benutzen, Gäste nur, wenn er sie freigibt (Einstellungen → Spiel). Taste **Strg+K**, alle Befehle in `docs/KONSOLE.md`.
- **Etwas falsch gebaut oder abgerissen?** In der Konsole lädt `zurueck` den letzten gespeicherten Stand (höchstens eine Minute alt), `zurueck sicherung` den davor. Das trifft alle Spieler.

### Wo liegen die Spielstände?
Beim Host unter `%APPDATA%\Godot\app_userdata\PyramidCoop\saves\` (in die Adresszeile des Explorers einfügen). Für eine Sicherung den Ordner kopieren. Die Einstellungen stehen eine Ebene höher in `settings.cfg`.

### Kein Ton oder zu laut
Einstellungen → Audio: Gesamtlautstärke, Effekte und Stimmen (Zurufe) haben eigene Regler, „Ton an“ schaltet alles aus.

## 6. Im Spiel nachlesen
- **Esc → Einstellungen → Hilfe:** alles zum Spielablauf, mit deiner aktuellen Tastenbelegung.
- **Einstellungen → Steuerung:** Tasten ändern.
- Übersichten zum Nachschlagen: `docs/STEUERUNG.md`, `docs/BAUPLAENE.md`, `docs/MASCHINEN.md`, `docs/MONUMENTE.md`, `docs/SHABTI.md`, `docs/UPGRADES.md`, Konsolenbefehle in `docs/KONSOLE.md`.

---
Pyramid Coop ist ein eigenständiges Koop-Spiel mit eigenem Code, eigenen Texten und selbst erzeugten Grafiken und Sounds. Es läuft ohne eigenen Server, deshalb kostet es nichts, und ohne Anmeldung.
