class_name SaveSystem
## Versionierte, absturzsichere Spielstände.
## Schreibvorgang: <name>.tmp schreiben -> alte Datei zu .bak -> .tmp zu .json umbenennen.
## Beim Laden wird bei defekter Hauptdatei automatisch das Backup verwendet.

const DIR := "user://saves"

static func _ensure_dir() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)

static func slug(name: String) -> String:
	var s := name.strip_edges().to_lower()
	var out := ""
	for ch in s:
		if (ch >= "a" and ch <= "z") or (ch >= "0" and ch <= "9"):
			out += ch
		elif ch in ["ä", "ö", "ü", "ß"]:
			out += {"ä": "ae", "ö": "oe", "ü": "ue", "ß": "ss"}[ch]
		else:
			out += "_"
	return out if out != "" else "welt"

static func path_for(name: String) -> String:
	return DIR + "/" + slug(name) + ".json"

static func save(ws: WorldState) -> bool:
	_ensure_dir()
	var path := path_for(ws.world_name)
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		push_error("Speichern fehlgeschlagen: %s" % FileAccess.get_open_error())
		return false
	f.store_string(JSON.stringify(ws.to_dict()))
	f.flush()
	f.close()
	var abs_path := ProjectSettings.globalize_path(path)
	var abs_tmp := ProjectSettings.globalize_path(tmp)
	if FileAccess.file_exists(path):
		var bak := abs_path + ".bak"
		if FileAccess.file_exists(path + ".bak"):
			DirAccess.remove_absolute(bak)
		DirAccess.rename_absolute(abs_path, bak)
	var err := DirAccess.rename_absolute(abs_tmp, abs_path)
	return err == OK

static func _read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var txt := FileAccess.get_file_as_string(path)
	var data = JSON.parse_string(txt)
	if typeof(data) != TYPE_DICTIONARY or not data.has("placed"):
		return {}
	return migrate(data)

static func load_world(name: String) -> WorldState:
	var path := path_for(name)
	var d := _read(path)
	if d.is_empty():
		d = _read(path + ".bak")
		if d.is_empty():
			return null
		push_warning("Hauptspielstand defekt – Backup geladen.")
	return WorldState.from_dict(d)

## Migration älterer Spielstand-Versionen.
static func migrate(d: Dictionary) -> Dictionary:
	var v := int(d.get("save_version", 1))
	# Beispiel für spätere Versionen:
	# if v < 2: d["neues_feld"] = ...; v = 2
	d["save_version"] = v
	return d

## Liste der vorhandenen Welten: [{name, file, placed, modified}]
static func list_worlds() -> Array:
	_ensure_dir()
	var out := []
	var dir := DirAccess.open(DIR)
	if dir == null:
		return out
	for f in dir.get_files():
		if not f.ends_with(".json"):
			continue
		var d := _read(DIR + "/" + f)
		if d.is_empty():
			continue
		out.append({"name": d.get("world_name", f), "file": f,
			"modified": FileAccess.get_modified_time(DIR + "/" + f),
			"coins": d.get("coins", 0), "layers": d.get("layers", 26)})
	out.sort_custom(func(a, b): return a.modified > b.modified)
	return out
