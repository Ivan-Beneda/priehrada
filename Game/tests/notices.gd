extends SceneTree
## Dump the engine's bundled licences for the offline release.

func _initialize() -> void:
	var out := OS.get_environment("PRIEHRADA_OUT")
	if out.is_empty() or FileAccess.file_exists(out.path_join("Godot.txt")):
		quit(1)
		return
	var file := FileAccess.open(out.path_join("Godot.txt"), FileAccess.WRITE)
	if not file:
		quit(1)
		return
	var doc := Engine.get_license_text() + "\n\n"
	for work in Engine.get_copyright_info():
		doc += work.name + "\n"
		for part in work.parts:
			doc += "Files: " + ", ".join(part.files) + "\n"
			doc += "Licence: " + part.license + "\n"
			for author in part.copyright:
				doc += "Copyright " + author + "\n"
		doc += "\n"
	var terms := Engine.get_license_info()
	for key in terms:
		doc += key + "\n" + terms[key] + "\n\n"
	file.store_string(doc)
	file.close()
	var success := doc == FileAccess.get_file_as_string(out.path_join("Godot.txt"))
	print("PRIEHRADA notices ", success)
	quit(0 if success else 1)
