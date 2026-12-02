extends SceneTree

const Catalog = preload("res://scripts/level_catalog.gd")
const HostScene = preload("res://scenes/level_host.tscn")


func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var out := "/opt/cursor/artifacts"
	DirAccess.make_dir_recursive_absolute(out)
	root.borderless = true
	root.position = Vector2i(80, 40)
	root.size = Vector2i(540, 960)
	root.title = "Undo Puzzles"
	var host = HostScene.instantiate()
	root.add_child(host)
	for _i in 3:
		await process_frame
	var levels: Array = Catalog.load_all()
	if OS.get_environment("CAPTURE_GALLERY") == "1":
		for level_data in levels:
			host.start_level(level_data)
			for _frame in 3:
				await process_frame
			await _shot("%s/open-%d.png" % [out, int(level_data["index"])])
	var level: Dictionary = levels[0]
	host.start_level(level)
	for _i in 4:
		await process_frame
	await create_timer(0.8).timeout
	await _shot(out + "/level1-wrecked.png")
	for piece_id in level["preferred_order"]:
		var point: Vector2 = _center(level, str(piece_id))
		var picked := ""
		for _attempt in 40:
			picked = host.debug_tap(point)
			if picked != "blocked":
				break
			await process_frame
		while host.piece_status(str(piece_id)) != "restored":
			await process_frame
		if str(piece_id) == "book":
			await _shot(out + "/level1-book-restored.png")
	while not host.is_win_visible():
		await process_frame
	await create_timer(1.1).timeout
	await _shot(out + "/level1-complete.png")
	quit(0)


func _center(level: Dictionary, piece_id: String) -> Vector2:
	for piece in level["pieces"]:
		if str(piece["id"]) == piece_id:
			var tap: Dictionary = piece["tap"]
			return Vector2(float(tap["x"]) + float(tap["w"]) * 0.5, float(tap["y"]) + float(tap["h"]) * 0.5)
	return Vector2.ZERO


func _shot(path: String) -> void:
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	if image == null or image.is_empty():
		push_error("empty frame %s" % path)
		return
	var err := image.save_png(path)
	print("saved ", path, " ", image.get_width(), "x", image.get_height(), " err=", err)
