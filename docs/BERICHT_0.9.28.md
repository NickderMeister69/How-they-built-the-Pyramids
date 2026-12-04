# Bericht 0.9.28 – Arbeitsbewegung der Shabti

## Was geändert wurde
- Shabti, die an ihrem Platz stehen und gerade arbeiten, bewegen sich jetzt (Aufgabe 6 „mehr Animationen“). Das Aussehen ist eigenes, es gibt keine Videovorlage [A].
  - `bow` – im Takt vorbeugen: Lehm/Ton schöpfen, Ziegel setzen, polieren, schnitzen, Tiegel und Ofen schüren, Handkurbel, Hantelbank.
  - `rock` – seitlich schaukeln: Waschpfanne, Schüttelsieb.
  - `push` – vorgebeugt stemmen und treten: Schleifrad, Tretrad, Laufband.
- Keine Bewegung bei: laufen, warten (z. B. „Wartet am Schleifrad auf Lehmziegel“), dösen, innehalten, gestolpert, Streik, Protest, Polonaise, getragen, Strömungsrad, Sänfte.
- Umsetzung:
  - Der Server bestimmt `sh.act` in jedem Schritt neu (`ShabtiSim._tick_one` setzt es zuerst auf leer). Das Feld ist im `_sync_key`, deshalb geht eine Änderung an alle Spieler.
  - Die Figur entscheidet in `ShabtiView.work_act`, ob sie sich bewegt, und rechnet die Bewegung in `work_motion`.
- Protokoll 40, Spielstand-Version unverändert 8.

## Geprüft
- Logik 640/640. Neu ist `_act0928_tests` mit 9 Prüfungen: Hantelbank → `bow`, Laufband → `push`, Schleifrad ohne Ziegel → nichts, unterwegs → nichts, Update an die Gäste, Anzeige-Regeln, Bewegungen.
- Netzwerk 196/196, Prüfsummen von Host und Gast gleich. Zwei Prüfungen sind neu: Der Gast sieht `bow`, während der Shabti Ziegel setzt, und beim Nickerchen ist `act` leer.
- Screenshot `build\shots\arbeit028.png` (`--coins 5000 --shabti 3 --work 1 --delay 1.13 --fly 1 --cam "1.5,0,-64.5,40,-8"`): links vorgebeugt, Mitte zur Seite geneigt, rechts nach vorn gestemmt. Ohne `--coins` streiken die drei, und die Bewegung bleibt dann zu Recht aus.
- Hinweis zum Screenshot: Die Kamerawerte bei `--cam` müssen in Anführungszeichen stehen, sonst zerlegt PowerShell die Kommaliste.

## Bitte prüfen
- Ob Tempo und Stärke der Bewegungen im Spiel gut aussehen. Ein Standbild zeigt nur einen Moment.
- Ob die Bewegung im Original anders aussieht. Danach in der Videoauswertung suchen.
