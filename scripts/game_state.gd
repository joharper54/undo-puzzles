extends Node

const SAVE_PATH := "user://progress.cfg"
const Catalog = preload("res://scripts/level_catalog.gd")

var levels: Array = []
var cleared: Dictionary = {}
var wrong_taps: int = 0
var hints_used: bool = false
var hint_rung: int = 0


func _ready() -> void:
	reload_catalog()
	load_progress()


func reload_catalog() -> void:
	levels = Catalog.load_all()


func begin_attempt() -> void:
	wrong_taps = 0
	hints_used = false
	hint_rung = 0


func mark_cleared(level_id: String) -> void:
	cleared[level_id] = true
	save_progress()


func is_cleared(level_id: String) -> bool:
	return bool(cleared.get(level_id, false))


func reset_progress() -> void:
	cleared.clear()
	save_progress()


func first_level() -> Dictionary:
	if levels.is_empty():
		return {}
	return levels[0]


func level_count() -> int:
	return levels.size()


func next_after(index: int) -> Dictionary:
	var best: Dictionary = {}
	for level in levels:
		var level_index := int(level.get("index", 0))
		if level_index <= index:
			continue
		if best.is_empty() or level_index < int(best["index"]):
			best = level
	return best


func save_progress() -> void:
	var cfg := ConfigFile.new()
	var ids: Array = []
	for id in cleared.keys():
		if cleared[id]:
			ids.append(str(id))
	ids.sort()
	cfg.set_value("progress", "cleared", ",".join(ids))
	cfg.save(SAVE_PATH)


func load_progress() -> void:
	cleared.clear()
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	var raw := str(cfg.get_value("progress", "cleared", ""))
	if raw == "":
		return
	for id in raw.split(",", false):
		cleared[str(id)] = true
