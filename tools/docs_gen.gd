extends SceneTree
## Schreibt die Spielerdoku aus den Spieldaten neu (DocsGen). Aufruf über tools\docs.ps1.

func _init() -> void:
	var docs := DocsGen.all()
	for path in docs:
		var f := FileAccess.open("res://" + path, FileAccess.WRITE)
		if f == null:
			printerr("Kann nicht schreiben: ", path)
			continue
		f.store_string(docs[path])
		f.close()
		print("geschrieben: ", path)
	quit()
