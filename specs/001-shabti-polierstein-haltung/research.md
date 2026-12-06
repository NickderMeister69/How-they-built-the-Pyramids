# Research: Shabti-Arbeitshaltung am Polierstein

Maße aus dem Code (Stand 0.9.61): Tisch 1,6 × 0,8 × 1,6 m; Stein bis y 1,045; Ziegel 0,9 m Würfel,
Mitte (0; 1,5; 0), dem Shabti zugewandte Fläche 0,45 m vor der Tischmitte; Platz 1,35 m von der Mitte
(`Cfg.WORK_SPOTS.polierstein`), Sitzhöhe 0,86 m (`Cfg.WORK_SEAT_H`); Figur: Sockelradius 0,22 m,
Kopfmitte 1,25 m über dem Fußpunkt, Hals bei 1,05 m.

## R1 – Vorneigung 10–20°

- Decision: `work_motion("scrub")` = Neigung 0,26 ± 0,07 rad (14,9° ± 4°, also 10,9°–18,9°), Seitenwiegen
  ± 0,05 rad bleibt.
- Rationale: Heute 0,18 ± 0,06 rad = 6,9°–13,8° – unterschreitet 10°. Mittelwert mit Abstand zu beiden
  Grenzen, damit die Glättung (lerp) nicht hinausschwingt.
- Alternatives: feste Neigung ohne Takt – wirkt starr, verletzt FR-006 (Oberkörper begleitet Bewegung).

## R2 – Kein Einsinken beim Kippen

- Decision: Beim Sitzen wird die Figur um `0,22 · sqrt(sin²(rx) + sin²(rz))` angehoben (rx/rz = aktuelle
  Neigung). So bleibt der tiefste Punkt der Sockelkante auf der Sitzfläche (SC-004).
- Rationale: Die Figur kippt um den Fußmittelpunkt; die Sockelkante taucht sonst um r·sin(Winkel) ein.
- Alternatives: Drehpunkt an die Vorderkante verlegen – verschiebt die Figur je Richtung anders und
  ändert alle anderen Haltungen (verletzt FR-013).
- Nur im Sitzen, damit Polierrad, Siebschale und Stehhaltungen unverändert bleiben.

## R3 – Kopf zum Ziegel

- Decision: Kopf, Gesicht und Kopftuch kommen in einen Unterknoten `Kopf` mit Drehpunkt am Hals. Im
  Sitzen bekommt er die Zusatzneigung `atan2(Kopfhöhe − Ziegelmitte, Abstand) − Körperneigung`, also
  blickt der Kopf in jeder Phase genau auf die Ziegelmitte (Abweichung ≈ 0° ≤ 10°, SC-003).
- Rationale: Bei 1,35 m Abstand und 0,61 m Höhenunterschied liegt der Ziel-Blickwinkel bei ≈ 24°; der
  Körper liefert 11–19°, der Kopf den Rest (5–13°).
- Die seitliche Richtung kommt aus `face` (Server) und zeigt schon zur Steinmitte.
- Aussehen der Figur bleibt gleich (gleiche Teile, nur anders gruppiert); Markt-Figuren nutzen dieselbe
  Funktion und ändern sich nicht.

## R4 – Schrubbklotz an der Ziegelfläche

- Decision: Der Werkzeugknoten wird je Bild so verschoben, dass die Vorderkante des Klotzes genau
  0,005 m vor der Ziegelfläche liegt (Abstand 0,895 m vom Sitz), egal wie weit die Figur geneigt ist;
  die Schrubbbewegung läuft seitlich über die Fläche (± 0,08 m) statt in den Ziegel hinein.
- Rationale: Heute fährt der Klotz bei Neigung bis ~0,1 m in den Ziegel (FR-005 verletzt).
- Höhe des Klotzes liegt bei allen Neigungen zwischen 1,6 und 1,75 m – innerhalb der Ziegelfläche
  (1,05–1,95 m).

## R5 – Weiches Hinsetzen/Aufstehen

- Decision: Der Sitzhub folgt dem Zielwert mit `move_toward` und 0,86 m / 0,4 s.
- Rationale: Heute springt die Figur beim ersten Schritt sofort 0,86 m nach unten (FR-008).

## R6 – Holzpodest

- Decision: Gleiche Maße und Stufen wie der bisherige Hocker, aber aus Holz (dunkler Kasten, hellere
  Stufen, Brett obenauf, zwei Leisten).
- Rationale: Sitzhöhe, Bodenfelder und Mannschafts-Sichtbarkeit bleiben unverändert (FR-002, FR-009,
  FR-010); nur das Material ändert sich (FR-001).

## R7 – Version

- Decision: `GAME_VERSION` 0.9.62 und `NET_PROTOCOL` 73 wie bei jeder Version (`CLAUDE.md`); kein neues
  Feld, `SAVE_VERSION` bleibt 11.
