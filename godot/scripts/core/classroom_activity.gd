extends RefCounted

const ID := "DOC-01"
const WORLD := "giardino"
const MAX_FILE_BYTES := 20_000
const MAX_SOURCE := 4000


static func validate(payload: Variant) -> Dictionary:
	if not (payload is Dictionary) or payload.get("schema_version") != 1 or payload.get("app") != "ElephantCoding-attivita":
		return {"error": "Il file non è una scheda attività ElephantCoding."}
	var title = payload.get("title")
	var source = payload.get("example")
	var target = payload.get("target")
	if not (title is String) or title.strip_edges().is_empty() or title.length() > 70:
		return {"error": "Inserisci un titolo da 1 a 70 caratteri."}
	if not (source is String) or source.strip_edges().is_empty() or source.length() > MAX_SOURCE:
		return {"error": "Inserisci un programma d'esempio entro 4000 caratteri."}
	if not (target is Array) or target.size() != 2 or not _coord(target[0]) or not _coord(target[1]):
		return {"error": "La meta deve avere due coordinate intere da 0 a 5."}
	if target == [0, 0]:
		return {"error": "Scegli una meta diversa dalla partenza (0, 0)."}
	var data := {
		"schema_version": 1, "app": "ElephantCoding-attivita",
		"title": title.strip_edges(), "example": source, "target": [int(target[0]), int(target[1])],
	}
	var sim := CodingSimulator.new()
	sim.setup(mission(data))
	var result := sim.run(source)
	if not result.success:
		return {"error": "L'esempio non raggiunge la meta: " + str(result.failure_reason)}
	return {"error": "", "data": data}


static func _coord(value: Variant) -> bool:
	return (value is int or value is float) and value >= 0 and value <= 5 and floorf(float(value)) == value


static func mission(data: Dictionary) -> Dictionary:
	var target: Array = data.target
	var description := "Porta Nilo dal punto (0, 0) alla meta (%d, %d)." % [target[0], target[1]]
	return {
		"id": ID, "world": WORLD, "title": data.title, "editor": "coordinates",
		"grid": {"min_x": 0, "max_x": 5, "min_y": 0, "max_y": 5},
		"spawn": {"cell": [0, 0], "heading": "E"},
		"goal": {"reach": target}, "reference_program": data.example,
		"coding_goal": description, "narration_line": description,
		"success_text": "Hai raggiunto la meta della scheda.",
		"scene_theme": MissionRepository.world(WORLD).get("theme", {}),
	}
