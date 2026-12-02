extends SceneTree
## Ladeprüfung: lädt alle Skripte einmal und meldet Kompilierfehler („LOADFAIL …“).
## Aufruf: godot --headless --path . -s res://tests/check_load.gd
## Nach einer neuen class_name vorher einmal: godot --headless --path . --editor --quit (Klassen-Cache).
func _initialize() -> void:
	var bad := 0
	for d in ["res://scripts/player", "res://scripts/world", "res://scripts/ui", "res://scripts/core", "res://scripts/autoload", "res://tests"]:
		for f in DirAccess.get_files_at(d):
			if f.ends_with(".gd"):
				if load(d + "/" + f) == null:
					print("LOADFAIL ", d, "/", f)
					bad += 1
	print("LADEPRUEFUNG: %d Fehler" % bad)
	quit(1 if bad > 0 else 0)
