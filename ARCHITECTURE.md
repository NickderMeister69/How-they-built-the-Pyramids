# Architektur

## Engine-Entscheidung: Godot 4.7.2

| Kriterium | Godot 4 | Unity 6 |
|---|---|---|
| Kosten | MIT-Lizenz, 0 € | Personal kostenlos bis Umsatzgrenze, Konto-Login nötig |
| Multiplayer | ENet + RPC + UPnP eingebaut | Netcode for GameObjects + meist Unity Relay (Kontingent, danach kostenpflichtig) |
| 23.426 Ziegel | MultiMesh-Instancing, trivial | GPU-Instancing, ebenso gut |
| Physik | Jolt integriert | PhysX |
| Automatisierbarkeit | Text-Szenen, Headless-Tests, Headless-Export | Editor-gebunden, Builds schwer headless automatisierbar |
| Build-Größe | ~110 MB EXE, eine Datei | größer, mehrere Dateien |

Entscheidend: kostenloser direkter Multiplayer ohne Relay-Zwang und vollständig automatisierbare Tests/Builds. Godot bleibt die Engine – kein Wechsel geplant.

## Verzeichnisstruktur

```
project.godot            Engine-Konfiguration, Autoloads
scenes/Main.tscn         einzige Szene; alles andere wird im Code aufgebaut
scripts/core/            reine Logik ohne Nodes (testbar)
  Cfg.gd                 alle Konstanten; [A]=Annahme, [B]=belegt
  PyramidLayout.gd       Geometrie: Zell-ID ↔ (Ebene,x,z) ↔ Weltposition, Stützregel
  WorldState.gd          kompletter Spielzustand + Regeln + Serialisierung
  SaveSystem.gd          atomisches Speichern, Backup, Migration
  BeltSim.gd             Förderbänder: 2,5-m-Raster mit Stufenhöhe, Bewegung, Splitter/Merger/Sortierer, Kisten/Lager-Ein- und Ausgabe
  PowerSim.gd            Antrieb: Wellennetz, Drehzahl/Übersetzung, Belastung, Überlast, angetriebene Maschinen
  ShabtiSim.gd           Shabti-Helfer: Markt, Lohn/Streik, Jobs (Sammeln, Bauen, Polieren, Training), Bewegung
  JoinCode.gd            IP:Port ↔ Beitrittscode
scripts/autoload/        Settings (Einstellungen + Tastenbelegung), Net (ENet/UPnP), Sfx (prozedurale Sounds)
scripts/world/           World (Server-Autorität, RPCs), WorldBuilder (Umgebung),
                         PyramidRenderer (Instancing/Kollision), WorldObjectView (Formen, Kisten …),
                         ShabtiView (Shabti-Figur, geglättete Position),
                         BeltRenderer (Bandfelder + alle fahrenden Ziegel als ein MultiMesh),
                         PowerRenderer (Wellen, Getriebe, Zahnräder, drehend)
scripts/player/          Player (Bewegung, Pose-Sync), PlayerInteraction (Zielen/Aktionen),
                         ViewModel (Ego-Hände/Werkzeuge), Avatar (fremde Spieler)
scripts/ui/              HUD, MainMenu, PauseMenu, PlansMenu, BasarMenu, TrainingGame, ShabtiMenu (Markt + Profil),
                         OverviewPanel, SettingsMenu, Ui (Theme)
tests/                   run_tests.gd (Logik), AutoTest.gd (Netzwerk), Screenshot.gd (QA-Bilder)
```

## Netzwerkmodell

```
Client                         Host (Peer 1, Server-Autorität)               alle Peers
  |-- req_place(cell) ------->  prüft: Name, Reichweite, Stapel, can_place
  |                             WorldState.apply_place()  ------------------> ev_placed(cell, mat, coins)
  |-- net_pose (20 Hz, unzuverlässig, vom Server weitergeleitet) ----------> andere Clients interpolieren
```

- **Autorität:** Jede Zustandsänderung (Lehm, Formen, Ziegel, Münzen, Käufe, Training, lose Ziegel) passiert nur auf dem Host. Clients übernehmen Ergebnisse aus `ev_*`.
- **Eindeutige IDs:** Pyramidenzellen sind 0…23.425; Objekte und lose Ziegel bekommen `WorldState.new_id()` vom Server.
- **Doppelvergabe/Konflikte:** RPCs werden auf dem Host nacheinander ausgeführt; die zweite Anfrage für dieselbe Form/Zelle/denselben Ziegel findet den Zustand bereits geändert und wird abgelehnt.
- **Beitritt:** `req_join` → Host schickt einmal einen Snapshot (Pyramide komprimiert), danach nur Deltas.
- **Physik:** Geworfene Ziegel sind `RigidBody3D` nur auf dem Host; Clients bekommen Posen (20 Hz) und eine endgültige Ruhelage.
- **Reconnect:** Inventar und Position hängen am Spielernamen; nach Verbindungsabbruch bietet das Hauptmenü „Erneut verbinden“ an.
- **Shabti:** laufen nur auf dem Host (`ShabtiSim.tick`, 10 Hz, reine Logik auf `WorldState`). Zustandswechsel gehen zuverlässig als `ev_shabti` an alle, Positionen 5×/s gebündelt und unzuverlässig (`ev_shabti_poses`). Gesetzte Ziegel laufen über dasselbe `ev_placed` wie bei Spielern.
- **Förderbänder:** Verlegen und Entfernen laufen über `req_belt_line`/`req_belt_remove` → `ev_belts_add`/`ev_belt_remove`. Ziegel auf Bändern simuliert der Host (`BeltSim.tick`); Clients rechnen die reine Band-zu-Band-Bewegung mit und bekommen 4×/s den echten Stand als gepackte Arrays (`ev_belt_items`). Kisten/Lager ändert nur der Host. `WorldState.rebuild_caches()` führt Felder → Objekt, Objekt → Ausgangsbänder und blockierte Pyramidenzellen nach.
- **Bewegung:** client-autoritativ (Koop unter Freunden); der Host nutzt die gemeldete Position für Reichweitenprüfungen.

## Performance

- 26 MultiMeshes statt 23.426 Nodes; eine Platzierung ändert genau eine Instanz.
- Kollision: höchstens die Ebenen im Bau haben Einzel-Shapes, fertige Ebenen sind eine Box.
- Platzierte Ziegel werden nie physikalisch simuliert.
- Spielstand einer kompletten Pyramide < 1 KB (Deflate).

## Erweiterung

Neuer Bauplan: Eintrag in `Cfg.PLANS`, Logik in `WorldState.tick()`/`add_object()`, Darstellung in `WorldObjectView`. Neue Aktion: `req_*` + `ev_*` in `World.gd`, Auslöser in `PlayerInteraction`.
