extends SceneTree

const Rules = preload("res://scripts/restore_rules.gd")
const Catalog = preload("res://scripts/level_catalog.gd")
const HostScene = preload("res://scenes/level_host.tscn")
const MainScene = preload("res://scenes/main.tscn")

var _failures: Array[String] = []
var _checks := 0


func _initialize() -> void:
	process_frame.connect(_validate, CONNECT_ONE_SHOT)


func _validate() -> void:
	print("Undo Puzzles level validation")
	print("Godot %s" % Engine.get_version_info().string)
	var levels := Catalog.load_all("res://levels")
	_check(levels.size() == 5, "expected 5 level files, found %d" % levels.size())
	_check_catalog_matches_directory(levels)
	for level in levels:
		_validate_level(level)
	_check_rules_oracle(levels)
	_check_level1_orders(levels)
	_check_messages(levels)
	_check_hit_test()
	_check_stars()
	_check_synthetic_graphs()
	if _failures.is_empty():
		await _check_playthroughs(levels)
	_finish()


func _finish() -> void:
	if _failures.is_empty():
		print("PASS %d checks" % _checks)
		quit(0)
		return
	for failure in _failures:
		print("FAIL %s" % failure)
	print("FAILED %d of %d checks" % [_failures.size(), _checks])
	quit(1)


func _validate_level(level: Dictionary) -> void:
	var label := str(level.get("id", level.get("__path", "?")))
	for key in ["id", "title", "story", "pack", "index", "design_resolution", "background", "props", "pieces", "preferred_order", "replay_order", "stars"]:
		_check(level.has(key), "%s missing %s" % [label, key])
	if not level.has("pieces"):
		return
	_check(str(level.get("pack", "")) != "", "%s empty pack" % label)
	_check(str(level.get("title", "")) != "", "%s empty title" % label)
	_check(str(level.get("story", "")) != "", "%s empty story" % label)
	var resolution = level.get("design_resolution", [])
	_check(resolution is Array and resolution.size() == 2 and int(resolution[0]) == 1080 and int(resolution[1]) == 1920, "%s design_resolution" % label)
	var background := str(level.get("background", ""))
	_check(ResourceLoader.exists(background), "%s background missing: %s" % [label, background])
	var stars: Dictionary = level.get("stars", {})
	_check(stars.has("two_max_misses") and int(stars["two_max_misses"]) >= 0, "%s stars" % label)

	var pieces: Array = level["pieces"]
	var ids: Array = []
	for piece in pieces:
		var piece_id := str(piece.get("id", ""))
		_check(piece_id != "" and not ids.has(piece_id), "%s duplicate or empty piece id %s" % [label, piece_id])
		ids.append(piece_id)
		for key in ["name", "pinned_by", "requires", "wrecked", "restored", "tap", "rewind_duration_s"]:
			_check(piece.has(key), "%s piece %s missing %s" % [label, piece_id, key])
		var duration := float(piece.get("rewind_duration_s", 0))
		_check(duration >= 0.55 and duration <= 0.8, "%s %s rewind_duration_s %s" % [label, piece_id, duration])
		_check_pose(label, piece_id, "wrecked", piece.get("wrecked", {}))
		_check_pose(label, piece_id, "restored", piece.get("restored", {}))
		var tap: Dictionary = piece.get("tap", {})
		_check(float(tap.get("w", 0)) >= 200.0 and float(tap.get("h", 0)) >= 200.0, "%s %s tap smaller than 200" % [label, piece_id])
		var rect := Rect2(float(tap.get("x", 0)), float(tap.get("y", 0)), float(tap.get("w", 0)), float(tap.get("h", 0)))
		_check(rect.position.x >= 0 and rect.position.y >= 0 and rect.end.x <= 1080 and rect.end.y <= 1920, "%s %s tap outside 1080x1920" % [label, piece_id])
		var center := Vector2(float(piece["wrecked"]["x"]), float(piece["wrecked"]["y"]))
		_check(rect.has_point(center), "%s %s wrecked pose is outside its tap rect" % [label, piece_id])
	for piece in pieces:
		for dep in piece.get("pinned_by", []):
			_check(ids.has(str(dep)) and str(dep) != str(piece["id"]), "%s %s pinned_by %s" % [label, piece["id"], dep])
		for dep in piece.get("requires", []):
			_check(ids.has(str(dep)) and str(dep) != str(piece["id"]), "%s %s requires %s" % [label, piece["id"], dep])
	for prop in level.get("props", []):
		_check(prop.has("id") and prop.has("label") and prop.has("pose"), "%s prop fields" % label)
		_check(prop.get("interactive", true) == false, "%s prop %s is interactive" % [label, prop.get("id", "")])
	_check(_is_permutation(level.get("preferred_order", []), ids), "%s preferred_order is not a permutation" % label)
	_check(_is_permutation(level.get("replay_order", []), ids), "%s replay_order is not a permutation" % label)
	var solvable := Rules.is_solvable(pieces)
	var valid_orders := Rules.count_valid_orders(pieces)
	_check(solvable, "%s dependency graph is not solvable" % label)
	_check(valid_orders > 0, "%s has no valid restore order" % label)
	_check(Rules.order_is_valid(pieces, level["preferred_order"]), "%s preferred_order is illegal" % label)
	_check(Rules.order_is_valid(pieces, level["replay_order"]), "%s replay_order is illegal" % label)
	_check_always_tappable(label, pieces)
	print("  %s  pieces=%d  valid_orders=%d" % [label, pieces.size(), valid_orders])


func _check_pose(label: String, piece_id: String, which: String, pose: Dictionary) -> void:
	for key in ["x", "y", "rot_deg", "z"]:
		_check(pose.has(key), "%s %s %s missing %s" % [label, piece_id, which, key])


func _check_catalog_matches_directory(levels: Array) -> void:
	var files := DirAccess.get_files_at("res://levels")
	var json_count := 0
	for file_name in files:
		if str(file_name).ends_with(".json"):
			json_count += 1
	_check(json_count == levels.size(), "catalog dropped a json file")
	var indexes := {}
	for level in levels:
		var index := int(level.get("index", -1))
		_check(not indexes.has(index), "duplicate level index %d" % index)
		indexes[index] = true


func _check_rules_oracle(levels: Array) -> void:
	for level in levels:
		var pieces: Array = level["pieces"]
		var n := pieces.size()
		for mask in range(1 << n):
			var restored := {}
			for i in n:
				if mask & (1 << i):
					restored[str(pieces[i]["id"])] = true
			for piece in pieces:
				var expect := true
				for dep in piece["pinned_by"]:
					if not restored.has(str(dep)):
						expect = false
				for dep in piece["requires"]:
					if not restored.has(str(dep)):
						expect = false
				var actual := Rules.is_legal(piece, restored)
				if actual != expect:
					_fail("%s is_legal mismatch for %s mask=%d" % [level["id"], piece["id"], mask])
					return
		_checks += 1


func _check_level1_orders(levels: Array) -> void:
	var level := _find(levels, "kitchen_01_the_mug")
	if level.is_empty():
		_fail("level 1 missing")
		return
	var pieces: Array = level["pieces"]
	var by := Rules.by_id(pieces)
	var none := {}
	_check(Rules.is_legal(by["book"], none), "level 1 book should be a legal first tap")
	_check(Rules.is_legal(by["lemon"], none), "level 1 lemon should be a legal first tap")
	_check(not Rules.is_legal(by["mug"], none), "level 1 mug should be rejected first")
	_check(not Rules.is_legal(by["towel"], none), "level 1 towel should be rejected first")
	var after_book := {"book": true}
	_check(Rules.is_legal(by["towel"], after_book), "towel should be legal after the book")
	_check(not Rules.is_legal(by["mug"], after_book), "mug should still wait on the towel")
	var after_towel := {"book": true, "towel": true}
	_check(Rules.is_legal(by["mug"], after_towel), "mug should be legal after book then towel")
	var orders := [
		["lemon", "book", "towel", "mug"],
		["book", "lemon", "towel", "mug"],
		["book", "towel", "lemon", "mug"],
		["book", "towel", "mug", "lemon"],
	]
	for order in orders:
		_check(Rules.order_is_valid(pieces, order), "level 1 order should win: %s" % str(order))
	_check(not Rules.order_is_valid(pieces, ["mug", "book", "towel", "lemon"]), "mug first should lose")
	_check(not Rules.order_is_valid(pieces, ["towel", "book", "mug", "lemon"]), "towel before book should lose")
	_check(not Rules.order_is_valid(pieces, ["book", "mug", "towel", "lemon"]), "mug before towel should lose")
	_check(Rules.count_valid_orders(pieces) == 4, "level 1 should have exactly 4 valid orders, got %d" % Rules.count_valid_orders(pieces))
	_check(Rules.recommended_id(level["preferred_order"], by, {}) == "book", "first hint target should be the book")
	_check(Rules.recommended_id(level["preferred_order"], by, {"lemon": true}) == "book", "lemon first should still recommend the book")
	_check(Rules.recommended_id(level["preferred_order"], by, {"book": true}) == "towel", "after the book the hint should be the towel")


func _check_messages(levels: Array) -> void:
	var level2 := _find(levels, "kitchen_02_the_board")
	var by2 := Rules.by_id(level2["pieces"])
	_check(Rules.fail_reason(by2["bowl"], by2, {}) == "The Spatula is still on it.", "bowl names the spatula before the board")
	_check(Rules.fail_reason(by2["bowl"], by2, {"spatula": true}) == "It needs the Cutting board back first.", "bowl then asks for its home")
	_check(Rules.fail_reason(by2["cup"], by2, {}) == "It needs the Cutting board back first.", "cup names the board")
	var level3 := _find(levels, "kitchen_03_the_cupboard")
	var by3 := Rules.by_id(level3["pieces"])
	_check(Rules.fail_reason(by3["dinner_plate"], by3, {}) == "The Side plate is still on it.", "dinner plate names the side plate first")
	_check(Rules.fail_reason(by3["dinner_plate"], by3, {"side_plate": true}) == "It needs the Stool back first.", "dinner plate then names the stool")
	_check(
		Rules.fail_reason(by3["dinner_plate"], by3, {"side_plate": true, "stool": true}) == "It needs the Mixing bowl back first.",
		"dinner plate then names the mixing bowl"
	)
	var level1 := _find(levels, "kitchen_01_the_mug")
	var by1 := Rules.by_id(level1["pieces"])
	_check(Rules.fail_reason(by1["mug"], by1, {}) == "The Tea towel is still on it.", "mug soft-fail copy")
	_check(Rules.fail_reason(by1["towel"], by1, {}) == "The Cookbook is still on it.", "towel soft-fail copy")


func _check_hit_test() -> void:
	var pieces := [
		{"id": "low", "status": "wrecked", "wrecked": {"z": 1}, "tap": {"x": 0, "y": 0, "w": 300, "h": 300}},
		{"id": "high", "status": "wrecked", "wrecked": {"z": 4}, "tap": {"x": 40, "y": 40, "w": 200, "h": 200}},
		{"id": "gone", "status": "restored", "wrecked": {"z": 9}, "tap": {"x": 0, "y": 0, "w": 400, "h": 400}},
	]
	_check(Rules.hit_test(pieces, Vector2(80, 80))["id"] == "high", "higher wrecked z wins the pile")
	_check(Rules.hit_test(pieces, Vector2(10, 10))["id"] == "low", "a clear lower piece is still tappable")
	var same_z := [
		{"id": "wide", "status": "wrecked", "wrecked": {"z": 2}, "tap": {"x": 0, "y": 0, "w": 400, "h": 400}},
		{"id": "narrow", "status": "wrecked", "wrecked": {"z": 2}, "tap": {"x": 20, "y": 20, "w": 200, "h": 200}},
	]
	_check(Rules.hit_test(same_z, Vector2(40, 40))["id"] == "narrow", "same z picks the smaller tap")
	var tie := [
		{"id": "first", "status": "wrecked", "wrecked": {"z": 2}, "tap": {"x": 0, "y": 0, "w": 200, "h": 200}},
		{"id": "second", "status": "wrecked", "wrecked": {"z": 2}, "tap": {"x": 0, "y": 0, "w": 200, "h": 200}},
	]
	_check(Rules.hit_test(tie, Vector2(20, 20))["id"] == "first", "equal z and area keep file order")
	_check(Rules.hit_test(pieces, Vector2(900, 900)).is_empty(), "empty space is a miss")


func _check_stars() -> void:
	_check(Rules.star_count(0, false, 2) == 3, "clean clear is 3 stars")
	_check(Rules.star_count(0, true, 2) == 2, "a hint alone still allows 2 stars")
	_check(Rules.star_count(2, false, 2) == 2, "two wrong taps are 2 stars")
	_check(Rules.star_count(1, true, 2) == 2, "one wrong tap plus a hint is 2 stars")
	_check(Rules.star_count(2, true, 2) == 1, "two wrong taps plus a hint is 1 star")
	_check(Rules.star_count(3, false, 2) == 1, "three wrong taps is 1 star")


func _check_synthetic_graphs() -> void:
	var cycle := [
		{"id": "a", "name": "A", "pinned_by": ["b"], "requires": []},
		{"id": "b", "name": "B", "pinned_by": ["a"], "requires": []},
	]
	_check(not Rules.is_solvable(cycle), "a pin cycle is unsolvable")
	_check(Rules.count_valid_orders(cycle) == 0, "a pin cycle has no orders")
	var chain := [
		{"id": "top", "name": "Top", "pinned_by": [], "requires": []},
		{"id": "mid", "name": "Mid", "pinned_by": ["top"], "requires": []},
		{"id": "bot", "name": "Bot", "pinned_by": ["mid"], "requires": []},
	]
	_check(Rules.is_solvable(chain) and Rules.count_valid_orders(chain) == 1, "a pure chain has one order")
	var pair := [
		{"id": "a", "name": "A", "pinned_by": [], "requires": []},
		{"id": "b", "name": "B", "pinned_by": [], "requires": []},
	]
	_check(Rules.count_valid_orders(pair) == 2, "independent pieces have both orders")
	var missing := [
		{"id": "a", "name": "A", "pinned_by": ["ghost"], "requires": []},
	]
	_check(not Rules.is_solvable(missing), "a missing dependency is unsolvable")


func _check_always_tappable(label: String, pieces: Array) -> void:
	var restored := {}
	var notes: Array[String] = []
	_walk_taps(label, pieces, restored, notes)
	if not notes.is_empty():
		_fail(notes[0])
	else:
		_checks += 1


func _walk_taps(label: String, pieces: Array, restored: Dictionary, notes: Array[String]) -> void:
	if not notes.is_empty() or restored.size() == pieces.size():
		return
	for piece in pieces:
		var piece_id := str(piece["id"])
		if restored.has(piece_id):
			continue
		if not Rules.is_legal(piece, restored):
			continue
		if _hit_point(pieces, restored, piece_id) == Vector2.INF:
			notes.append("%s %s is legal but not tappable with restored=%s" % [label, piece_id, str(restored.keys())])
			return
		restored[piece_id] = true
		_walk_taps(label, pieces, restored, notes)
		restored.erase(piece_id)
		if not notes.is_empty():
			return


func _hit_point(pieces: Array, restored: Dictionary, target_id: String) -> Vector2:
	var entries: Array = []
	var target: Dictionary = {}
	for piece in pieces:
		var piece_id := str(piece["id"])
		entries.append({
			"id": piece_id,
			"status": "restored" if restored.has(piece_id) else "wrecked",
			"wrecked": piece["wrecked"],
			"tap": piece["tap"],
		})
		if piece_id == target_id:
			target = piece
	if target.is_empty():
		return Vector2.INF
	var tap: Dictionary = target["tap"]
	var points: Array[Vector2] = [Vector2(float(tap["x"]) + float(tap["w"]) * 0.5, float(tap["y"]) + float(tap["h"]) * 0.5)]
	for i in range(1, 5):
		for j in range(1, 5):
			points.append(Vector2(
				float(tap["x"]) + float(tap["w"]) * i / 5.0,
				float(tap["y"]) + float(tap["h"]) * j / 5.0
			))
	for point in points:
		var hit := Rules.hit_test(entries, point)
		if not hit.is_empty() and str(hit["id"]) == target_id:
			return point
	return Vector2.INF


func _check_playthroughs(levels: Array) -> void:
	var state := root.get_node_or_null("GameState")
	if state == null:
		var script = load("res://scripts/game_state.gd")
		state = script.new()
		state.name = "GameState"
		root.add_child(state)
		await process_frame
	_check(state.levels.size() == levels.size(), "GameState did not load every level file")
	var main = MainScene.instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	_check(main.get_child_count() > 0, "main scene did not build a screen")
	main.queue_free()
	await process_frame
	var select = load("res://scenes/level_select.tscn").instantiate()
	root.add_child(select)
	await process_frame
	_check(select.get_child_count() > 0, "level select did not build")
	select.queue_free()
	await process_frame

	var host = HostScene.instantiate()
	root.add_child(host)
	await process_frame
	var level1 := _find(levels, "kitchen_01_the_mug")
	host.start_level(level1)
	await process_frame
	var design := Vector2(420, 1280)
	var roundtrip: Vector2 = host.design_from_viewport(host.viewport_from_design(design))
	_check(roundtrip.distance_to(design) < 1.5, "viewport/design conversion drifted: %s" % str(roundtrip))

	var book_before: Vector2 = host.piece_visual_position("book")
	host.debug_set_before(true)
	var peeked: Vector2 = host.piece_visual_position("book")
	var book_home := Vector2(float(Rules.by_id(level1["pieces"])["book"]["restored"]["x"]), float(Rules.by_id(level1["pieces"])["book"]["restored"]["y"]))
	_check(peeked.distance_to(book_home) < 1.5, "Before should show the restored pose")
	_check(not state.hints_used, "Before must not spend a hint")
	host.debug_set_before(false)
	_check(host.piece_visual_position("book").distance_to(book_before) < 1.5, "releasing Before returns the wreck")

	var mug_pos: Vector2 = host.piece_visual_position("mug")
	var mug_hit: String = host.debug_tap(_center_of(level1, "mug"))
	_check(mug_hit == "mug", "tapping the mug should select the mug, got %s" % mug_hit)
	await create_timer(0.35).timeout
	_check(host.piece_status("mug") == "wrecked", "a wrong tap must leave the mug wrecked")
	_check(host.piece_visual_position("mug").distance_to(mug_pos) < 1.5, "a wrong tap must not move the mug")
	_check(state.wrong_taps == 1, "wrong tap should increment the miss count")

	var blocked: String = host.debug_tap(_center_of(level1, "book"))
	_check(blocked == "book", "book should be accepted, got %s" % blocked)
	var during: String = host.debug_tap(_center_of(level1, "lemon"))
	_check(during == "blocked", "taps during a rewind should be ignored")
	_check(host.piece_status("lemon") == "wrecked", "a blocked tap must not take the lemon")
	_check(await _until_status(host, "book", "restored"), "book rewind did not finish")

	host.debug_hint()
	_check(state.hints_used and state.hint_rung == 1, "hint should spend a hint and reach rung 1")
	host.debug_hint()
	host.debug_hint()
	_check(state.hint_rung == 3, "three hint presses should reach rung 3")
	host.debug_hint()
	_check(state.hint_rung == 3, "further hints stay on rung 3")

	for piece_id in ["towel", "mug", "lemon"]:
		var point := _hit_point(level1["pieces"], _restored_ids(host, level1), piece_id)
		var picked: String = host.debug_tap(point)
		_check(picked == piece_id, "level 1 could not tap %s (got %s)" % [piece_id, picked])
		_check(await _until_status(host, piece_id, "restored"), "%s did not finish restoring" % piece_id)
	var stars: int = await _await_win(host)
	_check(host.cinematics_finished >= 1, "win overlay appeared before the cinematic")
	_check(stars == 2, "one miss plus a hint should be 2 stars, got %s" % str(stars))
	_check(state.is_cleared("kitchen_01_the_mug"), "winning should set the local clear flag")

	for level in levels:
		if str(level["id"]) == "kitchen_01_the_mug":
			continue
		await _play_preferred(host, level, state)
	host.queue_free()


func _play_preferred(host, level: Dictionary, state) -> void:
	var label := str(level["id"])
	host.start_level(level)
	await process_frame
	_check(state.wrong_taps == 0 and not state.hints_used and state.hint_rung == 0, "%s did not reset the attempt" % label)
	var restored := {}
	for piece_id in level["preferred_order"]:
		var point: Vector2 = _hit_point(level["pieces"], restored, str(piece_id))
		var picked := ""
		for _attempt in 30:
			picked = host.debug_tap(point)
			if picked != "blocked":
				break
			await process_frame
		_check(picked == str(piece_id), "%s tap %s returned %s" % [label, piece_id, picked])
		if picked != str(piece_id):
			return
		_check(await _until_status(host, str(piece_id), "restored"), "%s %s did not restore" % [label, piece_id])
		restored[str(piece_id)] = true
	var stars = await _await_win(host)
	_check(host.cinematics_finished >= 1, "%s skipped the cinematic" % label)
	_check(stars == 3, "%s clean clear should be 3 stars, got %s" % [label, str(stars)])
	_check(state.is_cleared(label), "%s was not marked cleared" % label)


func _await_win(host) -> int:
	var frames := 0
	while not host.is_win_visible() and frames < 6000:
		await process_frame
		frames += 1
	if host.is_win_visible():
		return host.stars_awarded()
	_fail("win overlay did not appear")
	return -1


func _until_status(host, piece_id: String, status: String) -> bool:
	var frames := 0
	while host.piece_status(piece_id) != status and frames < 4000:
		await process_frame
		frames += 1
	return host.piece_status(piece_id) == status


func _restored_ids(host, level: Dictionary) -> Dictionary:
	var restored := {}
	for piece in level["pieces"]:
		if host.piece_status(str(piece["id"])) == "restored":
			restored[str(piece["id"])] = true
	return restored


func _center_of(level: Dictionary, piece_id: String) -> Vector2:
	for piece in level["pieces"]:
		if str(piece["id"]) == piece_id:
			var tap: Dictionary = piece["tap"]
			return Vector2(float(tap["x"]) + float(tap["w"]) * 0.5, float(tap["y"]) + float(tap["h"]) * 0.5)
	return Vector2.ZERO


func _find(levels: Array, id: String) -> Dictionary:
	for level in levels:
		if str(level.get("id", "")) == id:
			return level
	return {}


func _is_permutation(order: Array, ids: Array) -> bool:
	if order.size() != ids.size():
		return false
	var seen := {}
	for id in order:
		var key := str(id)
		if seen.has(key) or not ids.has(key):
			return false
		seen[key] = true
	return true


func _check(condition: bool, message: String) -> void:
	_checks += 1
	if not condition:
		_failures.append(message)


func _fail(message: String) -> void:
	_checks += 1
	_failures.append(message)
