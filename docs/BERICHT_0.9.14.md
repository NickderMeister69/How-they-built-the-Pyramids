# Bericht zur Version 0.9.14 – Folgepreise je Bauplan, Upgrade-Doku aus den Spieldaten

Datum: 03.12.2026 · Bearbeiter: Claude Code (Opus 5.5) · Vorher: 0.9.13 (`cfb6a05`)

## 1. Auftrag (von Nick, 03.12.2026)
- „mach weiter“: Punkt 3 der Liste vom 03.12. (Folgepreise der Baupläne prüfen, Aufgabe 12).
- „opencode ist fertig“: A-017 (Spielerdoku prüfen) und A-018 (Bilder Gold/Veredeln) prüfen.
- „keine permission anfragen mehr“: Rückfragen bei Befehlen abstellen.

## 2. Was gemacht wurde

### 2.1 Folgepreise [V]
- Videoauswertung (Agent `video-auswertung`, Sonnet): Paare aus Bauplan, „Im Besitz“ und Preis in v5 und vI. Bilder liegen in `build/video_frames/folgepreise/`, die Tabelle steht in `docs/REFERENZ_VIDEOS.md` unter „Folgepreise“.
- **Befund:** Jeder Bauplan hat einen eigenen Faktor je Exemplar. Beim Polierstein ist additiv ausgeschlossen: 80, dann 115 bei 2 Stück, das wären +17,5 pro Stück. Beim Wedelständer passen 48 (2 Stück) und 78 (7 Stück) nur zu 40 · 1,1ⁿ, nicht zu einem festen Aufschlag.
- **Rundung:** 250 · 1,25 = 312,5, das Original zeigt 312. Halbe Werte werden also auf die gerade Zahl gerundet (wie `Math.Round` in C#). Neu: `Cfg.round_half_even`.
- **Umgestellt auf `mult`:** Formgestell ×1,08, Wedelständer ×1,1, Polierstein ×1,2, Waschpfanne ×1,25, Goldschmelze ×1,4, Schatzkiste ×1,2, Ziegelkiste ×1,1, Ziegelspeicher ×1,05, Stufenrampe ×1,02. Die Gerüste waren schon so.
- **Wedelständer-Grundpreis 150 → 40** [V v5]. Der alte Wert hatte keinen Beleg. Das ist die einzige spürbare Spieländerung, der Ständer wird deutlich billiger.
- **Formgestell:** 82 und 111 passen nur, wenn das Original das kostenlose Startgestell bei „Im Besitz“ mitzählt [A]. Bei uns zählt `plans_bought` nur gekaufte Exemplare, dadurch stimmt die Rechnung.
- **Nicht übernommen** (zu wenig Daten oder andere Spielversion): Lehmtrichter, Ziegelschubkarre, Schlammschöpfrad, Lehmhaufen, Arbeitsposten. Sie behalten ihren festen Aufschlag [A], siehe offene Aufgabe 12.
- Kein Spielstand-Wechsel: Gezahlte Preise werden nicht gespeichert, nur `plans_bought`.

### 2.2 Spielerdoku (A-017)
- Der Bericht von OpenCode war nicht abnahmefähig: Er enthielt nur einen alten Git-Status und Testausgaben. Claude hat die Prüfung selbst an `DocsGen.gd` gemacht.
- **Lücke:** `docs/UPGRADES.md` wurde nicht erzeugt (Stand 0.9.2, alte Originalnamen). Neu: `DocsGen.upgrades_md` für Team- und eigene Upgrades, Stufen I–n mit Preis und Wirkung. Der Doku-Test prüft die Datei jetzt mit.
- Der Namens-Test fand dabei „Ziegelbasar“ (Originalname) im neuen Text, im Spiel heißt der Ort „Werkbude“. Korrigiert.

### 2.3 Bilder Gold/Veredeln (A-018)
- Nicht abnahmefähig und zurückgesetzt: `PlanIcon.gd` kompilierte nicht (`//`-Kommentare, falsche Einrückung, Zweige im Glutnadel-Zweig). Der Netzwerktest zeigte dadurch Fehler im Hauptmenü. Den Entwurf hat Claude unter `build/PlanIcon_A018_opencode.gd` gesichert. Die Bilder zeichnet Claude später selbst.

### 2.4 Keine Rückfragen mehr
- Ursache: Aufrufe wie `powershell -ExecutionPolicy Bypass -File …`, verkettete Befehle (`;`, `|`) und Kommas in Argumenten fragen trotz `bypassPermissions` nach.
- `CLAUDE.md`: Alle Befehle stehen jetzt als `.\tools\x.ps1`, dazu eine feste Regel.
- Agent `video-auswertung`: ohne Bash (nur PowerShell), Zeiten mit `+` statt Komma, keine Prüf- oder Erkundungsbefehle. `tools/frames.ps1` versteht `-Times 1:35:14+1:42:32`.

## 3. Tests
- Logik: 501/501 (neu `_folgepreis_tests` mit 6 Prüfungen; Rampen-Test durch Arbeitsposten ersetzt, weil die Rampe jetzt einen Faktor hat).
- Netzwerk: 178/178, Prüfsummen identisch (792583248), `fails=0`.
- Kein Screenshot: Es gibt keine neue Anzeige, nur andere Zahlen auf den Karten.

## 4. Offen / Risiken
- Die Faktoren stammen meist aus einem einzigen Folgepreis. Bei Waschpfanne, Goldschmelze, Schatzkiste, Kiste und Speicher ist das Muster „Faktor statt Aufschlag“ nur aus den anderen Bauplänen übertragen.
- v5 ist eine neuere Spielversion als v2. Der Wedelständer-Preis 40 stammt aus v5.
- OpenCode hat zweimal hintereinander nichts Brauchbares geliefert (A-017, A-018). Vorschlag an Nick: OpenCode nur noch für reine Such- und Listenaufgaben nutzen.
