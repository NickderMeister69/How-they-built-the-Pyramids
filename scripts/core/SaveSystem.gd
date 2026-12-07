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
	var js := JSON.new()   # statt JSON.parse_string: dessen Engine-Fehler nennt keine Datei
	if js.parse(txt) != OK:
		push_warning("Spielstand defekt (%s, Zeile %d): %s – Aufrufer nimmt das Backup" % [path, js.get_error_line(), js.get_error_message()])
		return {}
	var data = js.data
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
	var ws := WorldState.from_dict(d)
	if ws:
		ShabtiSim.dedupe_all(ws)   # 0.9.76: doppelte Namen aus älteren Spielständen durchnummerieren
	return ws

## Migration älterer Spielstand-Versionen.
static func migrate(d: Dictionary) -> Dictionary:
	var v := int(d.get("save_version", 1))
	if v < 2:
		# v0.1 → v0.2: 2,5-m-Ziegel (Lager verschoben), Einzelformen → Formenregale, Trainingsbank → Fitnessstudio.
		var objs: Dictionary = d.get("objects", {})
		var types := []
		for k in objs.keys():
			var o: Dictionary = objs[k]
			var pos: Array = o.pos
			o.pos = [pos[0], pos[1], float(pos[2]) - 34.0]
			if o.type == "mold":
				o.type = "rack"
				var molds := []
				for i in Cfg.MOLDS_PER_RACK:
					molds.append({"clay": 0, "state": 0, "t_left": 0.0})
				o.molds = molds
				o.blow_until = 0.0
				o.blow_mult = 1.0
			elif o.type == "training":
				o.type = "hantelbank"
			types.append(o.type)
		var nid := int(d.get("next_id", 1)) + 100
		for extra in [["basar", [14.0, 0.0, -82.0]], ["laufband", [-21.0, 0.0, -80.0]], ["wasserkrug", [8.0, 0.0, -90.0]]]:
			if not extra[0] in types:
				objs[str(nid)] = {"type": extra[0], "pos": extra[1], "rot": 0.0, "t": 0.0, "starter": true}
				nid += 1
		d.next_id = nid
		d.loose = {}
		for pn in d.get("players", {}):
			d.players[pn].pos = [0.0, 1.0, -78.0]
		v = 2
	if v < 3:
		# v0.3 → v0.4: Shabti-Markt ergänzen
		var objs3: Dictionary = d.get("objects", {})
		var nid3 := int(d.get("next_id", 1)) + 10
		objs3[str(nid3)] = {"type": "schabti_markt", "pos": [24.0, 0.0, -82.0], "rot": -PI * 0.5, "t": 0.0, "starter": true}
		d.objects = objs3
		d.next_id = nid3 + 1
		v = 3
	if v < 4:
		# v0.8.3 → v0.8.4: Schattenhütte gratis rechts neben dem Ziegelbasar
		var objs4: Dictionary = d.get("objects", {})
		var has_hut := false
		for k in objs4:
			has_hut = has_hut or str(objs4[k].get("type", "")) == "schattenhuette"
		if not has_hut:
			var nid4 := int(d.get("next_id", 1)) + 10
			var hp := WorldState.HUT_POS
			objs4[str(nid4)] = {"type": "schattenhuette", "pos": [hp.x, hp.y, hp.z], "rot": PI * 0.5, "t": 0.0, "starter": true}
			d.objects = objs4
			d.next_id = nid4 + 1
		v = 4
	if v < 5:
		# Gratis-Hütte aus der ersten 0.8.4-EXE an ihren endgültigen Platz rechts neben dem Ziegelbasar
		var objs5: Dictionary = d.get("objects", {})
		var hp5 := WorldState.HUT_POS
		for k in objs5:
			var o: Dictionary = objs5[k]
			if str(o.get("type", "")) == "schattenhuette" and bool(o.get("starter", false)):
				o.pos = [hp5.x, hp5.y, hp5.z]
				o.rot = PI * 0.5
		v = 5
	if v < 6:
		# Shabti-Markt links neben den Ziegelbasar (Startausstattung)
		var objs6: Dictionary = d.get("objects", {})
		var mp := WorldState.MARKET_POS
		for k in objs6:
			var o: Dictionary = objs6[k]
			if str(o.get("type", "")) == "schabti_markt" and bool(o.get("starter", false)):
				o.pos = [mp.x, mp.y, mp.z]
		v = 6
	if v < 7:
		# Nil-Kai am Ufer ergänzen (Händlerboote, 0.8.6)
		var objs7: Dictionary = d.get("objects", {})
		var has_kai := false
		for k in objs7:
			has_kai = has_kai or str(objs7[k].get("type", "")) == "nilkai"
		if not has_kai:
			var nid7 := int(d.get("next_id", 1)) + 10
			var kp := WorldState.KAI_POS
			objs7[str(nid7)] = {"type": "nilkai", "pos": [kp.x, kp.y, kp.z], "rot": 0.0, "t": 0.0, "starter": true}
			d.objects = objs7
			d.next_id = nid7 + 1
		# Marktangebote ohne Spezialgebiet neu würfeln (World füllt leere Angebote auf)
		d.offers = []
		v = 7
	if v < 8:
		# 0.9.10: Spieler-Kennungen (eigener Fortschritt hängt nicht mehr am Namen); alte Einträge übernimmt, wer zuerst mit dem Namen kommt
		if not d.has("ids"):
			d["ids"] = {}
		v = 8
	if v < 9:
		# 0.9.33: Peitsche wird gekauft; wer schon in der Welt war, behält sie
		var pl9: Dictionary = d.get("players", {})
		for pn in pl9:
			pl9[pn]["whip"] = 1
		if not d.has("plans_bought"):
			d["plans_bought"] = {}
		d.plans_bought["peitsche"] = pl9.size()
		v = 9
	if v < 10:
		# 0.9.39: Polierstein mit Ein- und Ausgang statt eines einzelnen Ziegels
		var objs: Dictionary = d.get("objects", {})
		for k in objs:
			var o: Dictionary = objs[k]
			if str(o.get("type", "")) == "polierstein" and o.has("brick"):
				var b := int(o.brick)
				o["mud"] = 1 if b == 1 else 0                # 1 = Lehmziegel
				o["pol"] = 1 if b == 2 else 0                # 2 = polierter Ziegel
				o.erase("brick")
				o["progress"] = float(o.get("progress", 0.0)) if b == 1 else 0.0
		v = 10
	if v < 11:
		# 0.9.45: Ritzbank mit Ein- und Ausgangsfach statt eines einzelnen Ziegels
		var objs11: Dictionary = d.get("objects", {})
		for k in objs11:
			var o: Dictionary = objs11[k]
			if str(o.get("type", "")) == "schreiberbank" and o.has("brick"):
				var b := int(o.brick)
				o["inp"] = [b] if b != 0 and not Cfg.is_carved(b) else []
				o["out"] = [b] if Cfg.is_carved(b) else []
				o.erase("brick")
				if (o.inp as Array).is_empty():
					o["progress"] = 0.0
		v = 11
	if v < 12:
		# 0.9.86: Löcher (ausgemeißelt) und bezahlte Schichtboni – fehlen sie, leitet WorldState.from_dict sie ab
		v = 12
	d["save_version"] = v
	return d

## Liste der vorhandenen Welten: [{name, file, placed, modified}]
## 0.9.70: Die Große Pyramide gibt es erst nach einer fertigen normalen Pyramide [B vR 1:02, 8:03, 51:52].
## worlds = Einträge wie aus list_worlds(); true, wenn eine klassische Welt gekrönt ist.
static func classic_crowned(worlds: Array) -> bool:
	for w in worlds:
		if int(w.get("layers", Cfg.LAYERS_CLASSIC)) == Cfg.LAYERS_CLASSIC and bool(w.get("crowned", false)):
			return true
	return false

## Gespeicherte Welt (Dictionary wie aus der Datei) schon gekrönt?
static func is_crowned(d: Dictionary) -> bool:
	var c = d.get("crowned", {})
	return c is Dictionary and not (c as Dictionary).is_empty()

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
			"coins": d.get("coins", 0), "layers": d.get("layers", 26),
			"crowned": is_crowned(d)})
	out.sort_custom(func(a, b): return a.modified > b.modified)
	return out
