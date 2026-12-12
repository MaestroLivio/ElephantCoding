class_name MissionRepository
extends RefCounted

## Loads worlds and missions from data/. The same data feeds the native,
## web and classroom builds. No mission logic lives in the UI.

static var _missions: Dictionary = {}
static var _worlds: Dictionary = {}
static var _loaded := false
static var _issues := PackedStringArray()


static func data_root() -> String:
	# Exported builds keep data inside the PCK; only res:// paths work there.
	# Editor runs also prefer res://data (the synced mirror of ../data).
	if DirAccess.open("res://data/missions") != null:
		return "res://data"
	var candidates := [
		ProjectSettings.globalize_path("res://").path_join("../data").simplify_path(),
		ProjectSettings.globalize_path("res://../data"),
	]
	for c in candidates:
		if DirAccess.dir_exists_absolute(c.path_join("missions")):
			return c
	return candidates[0]


static func load_all() -> void:
	if _loaded:
		return
	_loaded = true
	var root := data_root()
	_load_folder(root.path_join("worlds"), _worlds, false)
	_load_folder(root.path_join("missions"), _missions, true)


static func _load_folder(path: String, records: Dictionary, mission_data: bool) -> void:
	var folder := DirAccess.open(path)
	if folder == null:
		_reject(path, "cartella non leggibile")
		return
	for file in folder.get_files():
		if not file.ends_with(".json") or file == "source_catalog.json":
			continue
		var source := path.path_join(file)
		var json := JSON.new()
		if json.parse(FileAccess.get_file_as_string(source)) != OK:
			_reject(source, "JSON non valido alla riga %d: %s" % [json.get_error_line() + 1, json.get_error_message()])
			continue
		var data = json.data
		if not (data is Dictionary) or data.get("id") != file.get_basename():
			_reject(source, "l'identificativo non corrisponde al nome del file")
			continue
		var reason := _mission_issue(data) if mission_data else ""
		if not mission_data and (not (data.get("code") is String) or not (data.get("title") is String)):
			reason = "mancano codice o titolo del mondo"
		if not reason.is_empty():
			_reject(source, reason)
			continue
		records[data.id] = data


static func _mission_issue(data: Dictionary) -> String:
	var world = data.get("world")
	if not (world is String) or not _worlds.has(world):
		return "mondo non disponibile"
	var grid = data.get("grid")
	var spawn = data.get("spawn")
	if not (grid is Dictionary) or not (spawn is Dictionary):
		return "mancano griglia o partenza"
	for key in ["min_x", "max_x", "min_y", "max_y"]:
		var boundary = grid.get(key)
		if not _integer(boundary) or absf(float(boundary)) > 64.0:
			return "limite della griglia non valido: " + key
	if grid.max_x < grid.min_x or grid.max_y < grid.min_y or (grid.max_x - grid.min_x + 1) * (grid.max_y - grid.min_y + 1) > 1024:
		return "dimensioni della griglia non valide"
	if not _valid_cell(spawn.get("cell"), grid) or spawn.get("heading") not in ["N", "E", "S", "W"]:
		return "partenza fuori dalla griglia o direzione mancante"
	var goal = data.get("goal")
	if not (goal is Dictionary) or not (data.get("reference_program") is String):
		return "mancano obiettivo o programma di riferimento"
	if goal.has("reach") and not _valid_cell(goal.reach, grid):
		return "meta fuori dalla griglia"
	var obstacles = data.get("obstacles", [])
	var entities = data.get("entities", [])
	if not (obstacles is Array) or not (entities is Array):
		return "ostacoli ed elementi devono essere liste"
	for cell in obstacles:
		if not _valid_cell(cell, grid):
			return "ostacolo fuori dalla griglia"
	for entity in entities:
		if not (entity is Dictionary) or not (entity.get("id") is String) \
				or not (entity.get("label") is String) or not _valid_cell(entity.get("cell"), grid):
			return "elemento senza identificativo, nome o cella valida"
	return ""


static func _integer(value) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and float(value) == floorf(float(value))


static func _valid_cell(cell, grid: Dictionary) -> bool:
	return cell is Array and cell.size() == 2 and _integer(cell[0]) and _integer(cell[1]) \
		and cell[0] >= grid.min_x and cell[0] <= grid.max_x and cell[1] >= grid.min_y and cell[1] <= grid.max_y


static func _reject(path: String, reason: String) -> void:
	var message := "%s: %s." % [path, reason]
	_issues.append(message)
	push_warning(message)


static func issues() -> PackedStringArray:
	load_all()
	return _issues.duplicate()


static func missions() -> Array:
	load_all()
	var out: Array = _missions.values()
	out.sort_custom(func(a, b): return str(a.id) < str(b.id))
	return out


static func mission(id: String, variant_id := "") -> Dictionary:
	load_all()
	var original: Dictionary = _missions.get(id, {})
	if variant_id.is_empty() or original.is_empty():
		return original
	for variant in original.get("variants", []):
		if variant is Dictionary and variant.get("id") == variant_id:
			var data := original.duplicate(true)
			for key in ["title", "narrative", "coding_goal", "narration_line", "success_text", "extension",
					"goal", "entities", "starter_program", "reference_program", "tests", "hints"]:
				if variant.has(key):
					data[key] = variant[key]
			data.erase("variants")
			if _mission_issue(data).is_empty():
				return data
	return {}


static func worlds() -> Array:
	load_all()
	var out: Array = _worlds.values()
	out.sort_custom(func(a, b): return str(a.code) < str(b.code))
	return out


static func world(id: String) -> Dictionary:
	load_all()
	return _worlds.get(id, {})


static func world_missions(world_id: String) -> Array:
	var out: Array = []
	for m in missions():
		if str(m.get("world", "")) == world_id:
			out.append(m)
	return out


static func mission_ids(world_id: String) -> Array:
	var out: Array = []
	for m in world_missions(world_id):
		out.append(str(m.id))
	return out


static func total_missions() -> int:
	return missions().size()
