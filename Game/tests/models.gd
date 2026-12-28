extends SceneTree

const MODELS := {"induktor": 7, "vazka": 4, "raja": 6, "rak": 6, "karusel": 7, "rozvadzac": 2, "boja": 1, "prievoz": 1,
	"ihla": 7, "volavka": 7, "stavidlo": 7, "lucerna": 4, "merac": 4, "cln": 1,
	"navijak": 6, "svorka": 6, "zeriav": 5, "klieste": 7, "raznik": 1,
	"kotva": 1, "zapadka": 3, "list": 1, "zvon": 3, "postovka": 3, "ema": 4}

func _initialize() -> void:
	var total := 0
	var ok := true
	for label in MODELS:
		var root_model: Node = load("res://models/" + label + ".glb").instantiate()
		var meshes := root_model.find_children("*", "MeshInstance3D", true, false)
		if root_model is MeshInstance3D:
			meshes.push_front(root_model)
		var count := 0
		var names := PackedStringArray()
		for piece in meshes:
			names.push_back(piece.name)
			var m: Mesh = piece.mesh
			ok = ok and m.get_surface_count() == 1
			var arrays := m.surface_get_arrays(0)
			ok = ok and arrays[Mesh.ARRAY_COLOR] != null
			count += int(arrays[Mesh.ARRAY_INDEX].size() / 3)
		total += count
		print("PRIEHRADA ", label, " ", count, " tris ", ", ".join(names))
		ok = ok and meshes.size() == MODELS[label] and count > 900
		root_model.free()
	print("PRIEHRADA models ", ok, " ", total, " triangles")
	quit(0 if ok else 1)
