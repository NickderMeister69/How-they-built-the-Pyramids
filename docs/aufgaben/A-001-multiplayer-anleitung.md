# A-001 · Multiplayer-Anleitung für Freunde

**Bearbeiter:** OpenCode · **Status:** OFFEN

## Ziel
Eine leicht verständliche Anleitung `docs/ANLEITUNG_MULTIPLAYER.md` (Deutsch) für Freunde ohne Technikwissen:
Spiel starten, Welt hosten, Beitrittscode weitergeben, beitreten, was tun, wenn es nicht klappt.

## Erlaubte Dateien
- `docs/ANLEITUNG_MULTIPLAYER.md` (neu)

## Grundlage (lesen, nicht ändern)
- `README.md` (Abschnitt Online spielen), `scripts/autoload/Net.gd` (Port 24680, UPnP), `scripts/core/JoinCode.gd`,
  `scripts/ui/MainMenu.gd`, `scripts/ui/PauseMenu.gd` (wo der Code angezeigt wird)

## Abnahmekriterien
- Schritt-für-Schritt für Host und für Mitspieler, mit den echten Menütexten aus `MainMenu.gd`/`PauseMenu.gd`.
- Abschnitt „Klappt nicht?“: Windows-Firewall-Abfrage zulassen, UPnP am Router, manuelle Portfreigabe 24680 (UDP),
  Alternative ohne Router-Zugriff: kostenloses VPN wie Tailscale oder ZeroTier, dann mit der VPN-IP beitreten.
- Nichts versprechen, was das Spiel nicht kann (z. B. keinen Server, der ohne Host läuft).
- Höchstens 2 Seiten.

## Prüfen
Nur lesen: Stimmen alle Menütexte mit dem Code überein?

## Bericht
