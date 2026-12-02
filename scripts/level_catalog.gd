extends RefCounted
class_name LevelCatalog

## Loads every JSON file in a directory. A new level is a new file; nothing
## in the game lists level filenames by hand.

static func load_all(dir_path: String = "res://levels") -> Array:
	var file_names := DirAccess.get_files_at(dir_path)
	file_names.sort()
	var levels: Array = []
	for file_name in file_names:
		if not str(file_name).ends_with(".json"):
			continue
		var path: String = dir_path.path_join(str(file_name))
		var text := FileAccess.get_file_as_string(path)
		if text.strip_edges() == "":
			push_error("Empty level file: %s" % path)
			continue
		var parsed = JSON.parse_string(text)
		if typeof(parsed) != TYPE_DICTIONARY:
			push_error("Level is not a JSON object: %s" % path)
			continue
		parsed["__path"] = path
		levels.append(parsed)
	levels.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var ai := int(a.get("index", 0))
		var bi := int(b.get("index", 0))
		if ai == bi:
			return str(a.get("id", "")) < str(b.get("id", ""))
		return ai < bi
	)
	return levels
