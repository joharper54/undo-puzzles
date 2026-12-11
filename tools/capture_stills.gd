extends SceneTree

## Renders the title, level select, and each kitchen at the start and put back.
## Run with a display: godot --path . --fixed-fps 30 -s res://tools/capture_stills.gd


func _initialize() -> void:
	call_deferred("_capture")


func _capture() -> void:
	var dir := "/tmp/undo_shots"
	DirAccess.make_dir_recursive_absolute(dir)
	var state = root.get_node("GameState")
	if state.has_method("reset_progress"):
		state.reset_progress()

	var view := _viewport()
	var title = load("res://scenes/title.tscn").instantiate()
	view.add_child(title)
	await _frames(4)
	await _shot(view, dir + "/title.png")
	title.queue_free()
	await process_frame

	var select = load("res://scenes/level_select.tscn").instantiate()
	view.add_child(select)
	await _frames(4)
	await _shot(view, dir + "/level_select.png")
	select.queue_free()
	await process_frame

	for i in state.levels.size():
		var level: Dictionary = state.levels[i]
		var host = load("res://scenes/level_host.tscn").instantiate()
		view.add_child(host)
		await process_frame
		host.start_level(level)
		await _frames(8)
		if i == 0:
			await _shot(view, dir + "/level_1_story.png")
		await _frames(150)
		await _shot(view, "%s/level_%d_wrecked.png" % [dir, i + 1])
		if i == 0:
			host.debug_tap(Vector2(485, 1495))
			await _frames(8)
			await _shot(view, dir + "/level_1_wrong.png")
			host.debug_hint()
			await _frames(6)
			await _shot(view, dir + "/level_1_hint.png")
		var stage: Node = host.get_node("World/Stage")
		for child in stage.get_children():
			if child.has_method("snap_restored"):
				child.snap_restored()
		await _frames(3)
		await _shot(view, "%s/level_%d_restored.png" % [dir, i + 1])
		if i == 0:
			var win := _find_win(host)
			if win:
				win.present(3, "The Mug", "A clean rewind.", "Level 2")
				await _frames(28)
				await _shot(view, dir + "/level_1_win.png")
		host.queue_free()
		await process_frame

	print("CAPTURE_DONE")
	quit()


func _viewport() -> SubViewport:
	var view := SubViewport.new()
	view.size = Vector2i(1080, 1920)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	view.disable_3d = true
	root.add_child(view)
	return view


func _frames(count: int) -> void:
	for _i in count:
		await process_frame


func _shot(view: SubViewport, path: String) -> void:
	await RenderingServer.frame_post_draw
	var image := view.get_texture().get_image()
	image.save_png(path)
	print("saved ", path, " ", image.get_width(), "x", image.get_height())


func _find_win(node: Node) -> Control:
	if node.has_method("present") and node.has_method("hide_panel"):
		return node
	for child in node.get_children():
		var found := _find_win(child)
		if found:
			return found
	return null
