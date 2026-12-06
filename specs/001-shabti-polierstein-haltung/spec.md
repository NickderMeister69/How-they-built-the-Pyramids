# Feature Specification: Shabti-Arbeitshaltung am Polierstein

**Feature Branch**: `001-shabti-polierstein-haltung` (nur Spec-Ordner; es wurde kein Git-Branch angelegt)

**Created**: 2026-12-06

**Status**: Draft

**Input**: User description: "Verbesserung der Shabti-Arbeitsanimation am Polierstein: Shabti sitzt erhöht
auf einem Holzpodest am kurzen Ende des Arbeitstisches, Oberkörper ungefähr 10–20 Grad zum Polierstein
ausgerichtet, Kopf zum Polierstein gerichtet, räumlich korrekte Arbeitsanimation, kein Einsinken in Tisch
oder Podest, bestehende Multiplayer-Synchronisation erhalten. Noch keinen Spielcode verändern."

## Ausgangslage und Referenzbelege

Kennzeichnung nach Projektverfassung: `[V]` = im Video belegt, `[B]` = Beobachtung, `[A]` = Annahme.

**Was das Referenzspiel zeigt**

- Der Shabti sitzt am Polierstein erhöht auf Stufen neben dem Stein und schrubbt mit einem Stab
  [B vI 0:28:06]. Die Sitzfläche liegt etwa auf Tischhöhe; der Unterkörper ist im Sitzblock verborgen
  [B vI 0:28:24].
- Im Video ist nur ein arbeitender Shabti am Stein zu sehen; der zweite Platz gegenüber ist bei uns [A].
- Mannschaft 1 → 2 Plätze ist belegt [V v5].
- Neigungswinkel, Kopfhaltung und Bewegungstakt sind im Video **nicht** abgelesen. Die Zielwerte dieser
  Spezifikation (10–20°, Kopf zum Stein) sind Gestaltungsvorgaben von Nick [A].

**Was es heute im Spiel gibt (Stand 0.9.61)**

- Zwei feste Plätze an gegenüberliegenden Seiten des Tisches, je eine Armlänge vom Stein entfernt; der
  zweite Platz erscheint erst mit dem Upgrade „Mannschaft“.
- Je Platz ein Sitz aus einer Ziegelsäule mit zwei Stufen und einem Holzbrett auf etwa Tischhöhe [B; Maß A].
- Die Figur steht mit ihrem Sockel auf dem Brett, blickt als Ganzes zum Stein und kippt beim Schrubben als
  starrer Block um ihren Fußpunkt nach vorn. Kopf und Oberkörper bewegen sich nicht für sich.
- Der Schrubbstab ist nur im Sitzen sichtbar und pendelt vor und zurück.
- Gäste sehen Platz, Blickrichtung, Sitzen und Arbeitsbewegung aus den Daten, die der Host verteilt.
- Bekannte Mängel: Beim Vorkippen um den Fußpunkt taucht die hintere Sockelkante ins Brett ein; die
  Haltung wirkt wie „stehen auf dem Hocker“ statt sitzen; der Kopf schaut geradeaus statt auf den Stein.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Shabti sitzt glaubwürdig auf dem Holzpodest und schrubbt (Priority: P1)

Ein Spieler setzt einen Shabti am Polierstein an die Arbeit. Der Shabti geht zu seinem Platz, setzt sich
erhöht auf ein Holzpodest am Tischende und schrubbt den Ziegel auf dem Stein. Die Figur ist dabei leicht
zum Stein geneigt, der Kopf schaut auf den Stein, und kein Teil der Figur oder des Werkzeugs steckt in
Tisch, Stein, Ziegel oder Podest.

**Why this priority**: Das ist der Kern des Wunsches; ohne ihn bleibt die sichtbare Verbesserung aus.

**Independent Test**: Polierstein bauen, einen Shabti zuweisen, Screenshot im Sitzen und in mehreren
Phasen der Schrubbbewegung aus Seiten- und Schrägansicht prüfen.

**Acceptance Scenarios**:

1. **Given** ein Polierstein mit Lehmziegeln, **When** ein Shabti dort zu arbeiten beginnt, **Then** sitzt
   er auf dem Holzpodest am Tischende, mit dem Gesicht zum Stein, und das Podest ist sichtbar unter ihm.
2. **Given** ein sitzender, arbeitender Shabti, **When** die Schrubbbewegung läuft, **Then** bleibt die
   Neigung des Oberkörpers zum Stein in jeder Phase zwischen 10° und 20°.
3. **Given** ein sitzender, arbeitender Shabti, **When** man die Szene aus beliebigem Winkel betrachtet,
   **Then** ist der Kopf zum Stein bzw. zum Ziegel darauf gerichtet.
4. **Given** ein sitzender, arbeitender Shabti, **When** die Schrubbbewegung ihren tiefsten bzw. weitesten
   Punkt erreicht, **Then** dringt weder die Figur noch der Stab in Tisch, Stein, Ziegel oder Podest ein, und
   der Stab berührt den Ziegel höchstens an dessen Oberfläche.

---

### User Story 2 - Zweiter Platz und Wechsel zwischen Arbeit und Pause (Priority: P2)

Mit dem Upgrade „Mannschaft“ arbeitet ein zweiter Shabti am gegenüberliegenden Tischende. Beide sitzen
gleich korrekt. Hat ein Shabti nichts zu tun (Stein leer, Pause, Streik, Nickerchen), sitzt er ruhig ohne
Schrubbbewegung oder zeigt seine bekannte Haltung, ohne in Podest oder Tisch einzusinken. Wird er
weggerufen oder getragen, verlässt er das Podest ohne Sprung oder Hänger.

**Why this priority**: Der zweite Platz und die Übergänge kommen im Spiel häufig vor; Fehler dort fallen
sofort auf, sind aber nach P1 nachrangig.

**Independent Test**: Mannschaft-Upgrade kaufen, zwei Shabti zuweisen, Stein leerlaufen lassen, einen
Shabti aufnehmen und wieder absetzen; jeweils Screenshot und Sichtprüfung.

**Acceptance Scenarios**:

1. **Given** Mannschaft 2 und zwei zugewiesene Shabti, **When** beide arbeiten, **Then** sitzt jeder auf
   seinem eigenen Podest an einem Tischende, beide zum Stein gerichtet, ohne sich zu überschneiden.
2. **Given** ein sitzender Shabti, **When** keine Lehmziegel mehr auf dem Stein liegen, **Then** hört die
   Schrubbbewegung auf und die Figur sitzt ruhig, weiterhin ohne Durchdringung.
3. **Given** ein sitzender Shabti, **When** er eine Haltung wie Nickerchen oder Innehalten einnimmt,
   **Then** bleibt der Sockel auf der Sitzfläche und nichts dringt in Podest oder Tisch ein.
4. **Given** ein sitzender Shabti, **When** ein Spieler ihn aufnimmt oder er zu einer anderen Arbeit läuft,
   **Then** steht er innerhalb von höchstens 0,5 s vom Podest auf, ohne sichtbaren Ruck oder Teleport.

---

### User Story 3 - Mitspieler sehen dieselbe Haltung (Priority: P3)

In einer Online-Runde sehen Gäste den arbeitenden Shabti am Polierstein mit derselben Sitzposition,
Ausrichtung und Bewegung wie der Host.

**Why this priority**: Die Synchronisation besteht schon; die Story sichert ab, dass sie durch die neue
Darstellung nicht kaputtgeht.

**Independent Test**: Netzwerktest mit Host und Gast: Gast prüft Platz, Blickrichtung, Sitzen und
Arbeitsbewegung des Shabti am Polierstein.

**Acceptance Scenarios**:

1. **Given** Host und Gast in einer Runde, **When** auf dem Host ein Shabti am Polierstein arbeitet,
   **Then** sieht der Gast ihn am selben Platz, sitzend, zum Stein gerichtet und schrubbend.
2. **Given** dieselbe Runde, **When** der Netzwerktest läuft, **Then** stimmen Host- und Gast-Spielstand
   überein und es gibt keine Fehlschläge.
3. **Given** ein Gast tritt einer laufenden Runde bei, **When** ein Shabti bereits am Polierstein sitzt,
   **Then** sieht der Gast ihn sofort sitzend auf dem Podest, nicht stehend am Boden.

### Edge Cases

- Der Polierstein ist gedreht (90°, 180°, beliebiger Winkel): Podest, Sitzplatz und Blickrichtung drehen
  mit, und die Haltung bleibt korrekt.
- Der zweite Platz ist noch nicht freigeschaltet: Sein Podest ist nicht zu sehen, und niemand setzt sich dort.
- Ein Shabti mit Arbeitsbewegung anderer Art (Polierrad, Siebschale, Gebetsmatte) wird nicht verändert.
- Der Polierstein wird abgerissen oder versetzt, während ein Shabti sitzt: Der Shabti steht auf und bleibt
  nicht in der Luft schweben.
- Shabti verschiedener Materialstufen (gleiche Figurform, andere Farbe) sitzen gleich.
- Langes Zuschauen (mehrere Minuten): Die Bewegung driftet nicht weg, und die Figur rutscht nicht langsam
  vom Podest.
- Alte Spielstände mit sitzenden Shabti laden ohne Fehler und zeigen die neue Haltung.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Jeder Arbeitsplatz am Polierstein MUSS ein erhöhtes **Holzpodest** am Tischende zeigen.
  Das ist eine bewusst eigene Gestaltung; das Referenzspiel zeigt Ziegelstufen [B vI 0:28:06].
- **FR-002**: Die Sitzfläche des Podests MUSS etwa auf Tischhöhe liegen [B vI 0:28:24; Maß A], und die
  Figur MUSS mit ihrem Sockel auf der Sitzfläche aufliegen.
- **FR-003**: Ein arbeitender Shabti MUSS seinen Oberkörper in jeder Phase der Schrubbbewegung um
  10–20° zum Polierstein ausrichten [A, Vorgabe Nick]. Gemeint ist eine **Vorneigung** zum Stein; die
  Drehung zum Stein besteht schon über die Blickrichtung des Platzes (siehe Clarifications).
- **FR-004**: Der Kopf eines sitzenden Shabti MUSS zum Stein bzw. zum Ziegel darauf gerichtet sein; die
  Abweichung der Blickrichtung zur Steinmitte beträgt höchstens 10° [A].
- **FR-005**: Weder Figur noch Werkzeug DÜRFEN in irgendeiner Bewegungsphase in Tisch, Stein, Ziegel
  oder Podest eindringen. Der Stab DARF den Ziegel an der Oberfläche berühren.
- **FR-006**: Die Schrubbbewegung MUSS als Arbeit am Ziegel lesbar sein: Der Stab bewegt sich über der
  Ziegeloberfläche hin und her, und der Oberkörper begleitet die Bewegung im Rahmen von FR-003.
- **FR-007**: Ohne Arbeit (Stein leer) MUSS der Shabti ruhig sitzen bleiben, ohne Schrubbbewegung.
  Bekannte Haltungen (Nickerchen, Innehalten) MÜSSEN im Sitzen ebenfalls FR-005 erfüllen.
- **FR-008**: Das Aufstehen und Hinsetzen MUSS fließend in höchstens 0,5 s ablaufen [A], ohne Sprung.
- **FR-009**: Der zweite Platz MUSS am gegenüberliegenden Tischende liegen und sein Podest erst mit dem
  Mannschafts-Upgrade erscheinen (wie bisher) [V „Mannschaft 1 → 2“ v5; Lage A].
- **FR-010**: Die Podeste MÜSSEN wie die bisherigen Hocker ihre Bodenfelder belegen, damit keine Bänder
  oder Gebäude hindurchlaufen.
- **FR-011**: Gäste MÜSSEN Platz, Sitzen, Blickrichtung und Arbeitsbewegung genauso sehen wie der Host. Die
  Darstellung MUSS sich vollständig aus dem bereits verteilten Shabti-Zustand ableiten. Neue Zustandsfelder
  sind nur zulässig, wenn sie vom Host kommen und im Netzwerktest geprüft werden.
- **FR-012**: Spiellogik und Werte (Polierzeit, Mannschaft, Plätze, Spielstand) DÜRFEN sich durch diese
  Funktion NICHT ändern; sie ist eine reine Darstellungsänderung.
- **FR-013**: Die Arbeitshaltungen an anderen Maschinen (Polierrad, Siebschale, Gebetsmatten) DÜRFEN sich
  NICHT ändern.
- **FR-014**: Der Sitzplatz MUSS am Tischende liegen. Der Tisch bleibt quadratisch (1,6 × 1,6 m); die
  heutigen Seiten mit den Plätzen gelten als „Tischende“ (siehe Clarifications).

## Clarifications

### Session 2026-12-06

Nick: „mach alles alleine“ – offene Punkte nach Verfassung (Spec-Driven Development, Schritt 3) mit
begründeten Annahmen entschieden statt nachzufragen:

- Q: Sind die 10–20° Vorneigung, seitliche Drehung oder beides? → A: Vorneigung zum Stein [A]. Die
  Figur ist über die Blickrichtung des Platzes schon zum Stein gedreht; eine zusätzliche Schrägstellung
  würde den Kopf vom Stein wegdrehen und FR-004 verletzen.
- Q: Soll der Tisch länglich werden, damit es ein „kurzes Ende“ gibt? → A: Nein, Tisch bleibt quadratisch
  [A]. Ein neuer Tisch würde Kollision, Bodenfelder und Bänder ändern (Verfassung I: keine Umbauten ohne
  Not); die Plätze liegen schon mittig an zwei gegenüberliegenden Seiten.

### Key Entities

- **Arbeitsplatz am Polierstein**: Platz-Nummer (1 oder 2), Lage relativ zum Tisch (dreht mit), freigeschaltet
  ja/nein, Podest mit Sitzhöhe.
- **Shabti-Darstellungszustand**: am Platz ja/nein, sitzt ja/nein, Blickrichtung, aktuelle Arbeitsbewegung,
  Haltung (z. B. Nickerchen). Alles kommt vom Host.
- **Holzpodest**: sichtbares Bauteil je Platz, Sitzfläche auf Tischhöhe, belegt sein Bodenfeld.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: In Screenshots aus mindestens 3 Blickwinkeln (seitlich, schräg vorn, von oben) und in
  mindestens 4 Phasen der Schrubbbewegung ist in 100 % der Bilder keine Durchdringung von Figur oder Stab
  mit Tisch, Stein, Ziegel oder Podest zu sehen.
- **SC-002**: Die gemessene Oberkörperneigung zum Stein liegt über einen vollständigen Bewegungszyklus
  in 100 % der Stichproben zwischen 10° und 20°.
- **SC-003**: Die Blickrichtung des Kopfes weicht in 100 % der Stichproben höchstens 10° von der Richtung
  zur Steinmitte ab.
- **SC-004**: Der tiefste Punkt der Figur liegt in jeder Bewegungsphase nicht unter der Sitzfläche des Podests.
- **SC-005**: Der Netzwerktest (Host + Gast) endet mit übereinstimmendem Spielstand auf beiden Seiten und
  0 Fehlschlägen; der Gast sieht den Shabti sitzend und zum Stein gerichtet.
- **SC-006**: Alle bestehenden Logik- und Netzwerktests bleiben grün; die Zahl der Fehler bleibt 0.
- **SC-007**: Nick bestätigt bei der Sichtprüfung der Screenshots, dass der Shabti „sitzt und schrubbt“
  und nicht „auf dem Hocker steht“.

## Assumptions

- Die Figur behält ihre beinlose Mumienform; „Sitzen“ heißt: Sockel liegt auf der Sitzfläche, der
  Unterkörper wird nicht im Podest versenkt (Nick 05.12.2026: nicht im Block stecken). Das weicht bewusst
  vom Video ab, wo der Unterkörper im Sitzblock verborgen ist [B vI 0:28:24].
- Holz statt Ziegelstufen ist eine eigene Gestaltung im Sinne von Grundsatz II; Lage und Höhe folgen der
  Referenz [B], Maße sind [A].
- Die Winkelvorgaben 10–20° und „Kopf zum Stein“ sind Gestaltungsziele von Nick [A]; im Video gibt es
  dafür keine Messwerte.
- Für die Kopfausrichtung darf sich der Kopf getrennt vom Körper bewegen; die äußere Form der Figur bleibt
  gleich.
- Die Bewegungsgeschwindigkeit der Schrubbbewegung bleibt etwa wie heute [A]; sie ist nicht an die
  Polierzeit gekoppelt.
- Keine Änderung an Spielstand-Version oder Spiellogik. Ob die Netzwerk-Protokollnummer steigt, hängt
  davon ab, ob neue Zustandsfelder nötig sind (laut FR-011 möglichst nicht).
- Abhängigkeiten: bestehende feste Arbeitsplätze, Sitz-Kennzeichen und Blickrichtung des Shabti sowie der
  Netzwerkabgleich der Shabti-Daten; Screenshot-Werkzeug mit Shabti-am-Polierstein-Hook.
