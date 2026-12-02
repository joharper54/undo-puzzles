extends Node

signal exit_to_select
signal restart_level
signal play_level(level: Dictionary)
signal win_presented(stars: int)

const Rules = preload("res://scripts/restore_rules.gd")
const PieceScene: PackedScene = preload("res://scenes/piece.tscn")
const PropScene: PackedScene = preload("res://scenes/prop.tscn")
const HudScene: PackedScene = preload("res://scenes/hud.tscn")
const PauseScene: PackedScene = preload("res://scenes/pause_menu.tscn")
const WinScene: PackedScene = preload("res://scenes/win_overlay.tscn")
const ReplayScript: Script = preload("res://scripts/replay_director.gd")

const DESIGN := Vector2(1080, 1920)

var _level: Dictionary = {}
var _pieces: Array = []
var _mode := "play" # play, replay, won
var _peeking := false
var _reason_flashing := false
var _reason_token := 0
var _stars := 0
var cinematics_finished := 0
var _world: Node2D
var _backdrop: ColorRect
var _hud: Control
var _pause: Control
var _win: Control
var _replay: Node
var _whoosh: AudioStreamPlayer
var _clink: AudioStreamPlayer


func _ready() -> void:
	_backdrop = ColorRect.new()
	_backdrop.color = Color("e6d3b3")
	_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_backdrop.z_as_relative = false
	_backdrop.z_index = -50
	add_child(_backdrop)

	_world = Node2D.new()
	_world.name = "World"
	add_child(_world)

	var ui_layer := CanvasLayer.new()
	ui_layer.layer = 5
	add_child(ui_layer)
	_hud = HudScene.instantiate()
	ui_layer.add_child(_hud)
	_hud.hint_pressed.connect(_on_hint)
	_hud.before_held.connect(_set_peek)
	_hud.pause_pressed.connect(_on_pause_pressed)

	var menu_layer := CanvasLayer.new()
	menu_layer.layer = 10
	add_child(menu_layer)
	_pause = PauseScene.instantiate()
	menu_layer.add_child(_pause)
	_pause.resume_pressed.connect(_on_resume)
	_pause.restart_pressed.connect(func() -> void: restart_level.emit())
	_pause.select_pressed.connect(func() -> void: exit_to_select.emit())

	_win = WinScene.instantiate()
	menu_layer.add_child(_win)
	_win.replay_clip_pressed.connect(_on_replay_clip)
	_win.share_pressed.connect(_on_replay_clip)
	_win.next_pressed.connect(_on_next)
	_win.replay_level_pressed.connect(func() -> void: restart_level.emit())

	_replay = ReplayScript.new()
	_replay.name = "ReplayDirector"
	add_child(_replay)

	_whoosh = AudioStreamPlayer.new()
	_whoosh.stream = load("res://audio/whoosh.wav")
	_whoosh.volume_db = -8.0
	add_child(_whoosh)
	_clink = AudioStreamPlayer.new()
	_clink.stream = load("res://audio/clink.wav")
	_clink.volume_db = -4.0
	add_child(_clink)

	get_viewport().size_changed.connect(_fit)
	_fit()


func start_level(level: Dictionary) -> void:
	_level = level
	_mode = "play"
	_peeking = false
	_reason_flashing = false
	_stars = 0
	cinematics_finished = 0
	var state = _state()
	if state:
		state.begin_attempt()
	_clear_world()
	_pause.close()
	_win.hide_panel()
	_hud.set_play_enabled(true)
	_hud.set_reason("")
	var total := 1
	if state:
		total = max(state.level_count(), 1)
	_hud.set_level_text(int(level.get("index", 1)), total, str(level.get("title", "")), str(level.get("story", "")))

	var background_path := str(level.get("background", ""))
	if ResourceLoader.exists(background_path):
		var background = load(background_path).instantiate()
		_world.add_child(background)
	for prop in level.get("props", []):
		var node = PropScene.instantiate()
		_world.add_child(node)
		node.setup(prop)
	for piece_data in level.get("pieces", []):
		var piece := PieceScene.instantiate() as UndoPiece
		_world.add_child(piece)
		piece.setup(piece_data)
		piece.motion_finished.connect(_on_motion_finished)
		_pieces.append(piece)
	_refresh_assistance()


func debug_tap(point: Vector2) -> String:
	return _handle_point(point)


func debug_hint() -> void:
	_on_hint()


func debug_set_before(down: bool) -> void:
	_set_peek(down)


func piece_status(piece_id: String) -> String:
	var piece: UndoPiece = _piece(piece_id)
	if piece == null:
		return ""
	return piece.status


func piece_visual_position(piece_id: String) -> Vector2:
	var piece: UndoPiece = _piece(piece_id)
	if piece == null:
		return Vector2.ZERO
	return piece.visual_position()


func is_win_visible() -> bool:
	return _win.is_presented()


func is_replaying() -> bool:
	return _mode == "replay" or _replay.playing


func stars_awarded() -> int:
	return _stars


func design_from_viewport(viewport_pos: Vector2) -> Vector2:
	return _world.make_input_local(_mouse_event(viewport_pos)).position


func viewport_from_design(design: Vector2) -> Vector2:
	return _world.get_global_transform() * design


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		if mouse.button_index != MOUSE_BUTTON_LEFT or not mouse.pressed:
			return
		var local := _world.make_input_local(mouse)
		var result := _handle_point(local.position)
		if result != "miss":
			get_viewport().set_input_as_handled()


func _input(event: InputEvent) -> void:
	if not _peeking:
		return
	if event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		if mouse.button_index == MOUSE_BUTTON_LEFT and not mouse.pressed:
			_set_peek(false)


func _handle_point(point: Vector2) -> String:
	if _blocked():
		return "blocked"
	var hit := Rules.hit_test(_hit_entries(), point)
	if hit.is_empty():
		return "miss"
	_activate(str(hit["id"]))
	return str(hit["id"])


func _activate(piece_id: String) -> void:
	var piece: UndoPiece = _piece(piece_id)
	if piece == null or piece.status != "wrecked":
		return
	var restored := _restored_map()
	if Rules.is_legal(piece.data, restored):
		if _whoosh.stream:
			_whoosh.play()
		piece.play_rewind()
		_refresh_assistance()
		return
	var state = _state()
	if state:
		state.wrong_taps += 1
	piece.play_shake()
	if _clink.stream:
		_clink.play()
	var reason := Rules.fail_reason(piece.data, _data_by_id(), restored)
	_flash_reason(reason)


func _blocked() -> bool:
	if _mode != "play":
		return true
	if _peeking or _pause.is_open():
		return true
	for piece in _pieces:
		if piece.status == "rewinding":
			return true
	return false


func _on_hint() -> void:
	if _mode != "play" or _pause.is_open():
		return
	for piece in _pieces:
		if piece.status == "rewinding":
			return
	_reason_token += 1
	_reason_flashing = false
	var state = _state()
	if state:
		state.hints_used = true
		if state.hint_rung < 3:
			state.hint_rung += 1
	_refresh_assistance()


func _set_peek(down: bool) -> void:
	if down:
		if _mode != "play" or _pause.is_open():
			return
		for piece in _pieces:
			if piece.status == "rewinding":
				return
		if _replay.playing:
			return
		_peeking = true
		for piece in _pieces:
			piece.enter_peek()
		return
	if not _peeking:
		return
	_peeking = false
	for piece in _pieces:
		piece.exit_peek()
	_refresh_assistance()


func _on_pause_pressed() -> void:
	if _mode != "play" or _replay.playing:
		return
	_set_peek(false)
	_pause.open()


func _on_resume() -> void:
	_pause.close()


func _on_motion_finished() -> void:
	if _mode != "play":
		return
	_refresh_assistance()
	if not _all_restored():
		return
	_mode = "replay"
	_run_cinematic_then_win()


func _run_cinematic_then_win() -> void:
	_hud.set_play_enabled(false)
	_set_peek(false)
	await _replay.play_cinematic(_piece_map(), _level.get("replay_order", []), _whoosh)
	cinematics_finished += 1
	_mode = "won"
	_present_win()


func _present_win() -> void:
	var state = _state()
	var wrong: int = int(state.wrong_taps) if state else 0
	var hinted: bool = bool(state.hints_used) if state else false
	var cap := int(_level.get("stars", {}).get("two_max_misses", 2))
	_stars = Rules.star_count(wrong, hinted, cap)
	if state:
		state.mark_cleared(str(_level.get("id", "")))
	var misses: int = wrong + (1 if hinted else 0)
	var detail := "No misses."
	if misses == 1:
		detail = "1 miss."
	elif misses > 1:
		detail = "%d misses." % misses
	var next := {}
	if state:
		next = state.next_after(int(_level.get("index", 0)))
	var next_text := "Next" if not next.is_empty() else "Level select"
	_win.present(_stars, str(_level.get("title", "Restored")), detail, next_text)
	win_presented.emit(_stars)


func _on_replay_clip() -> void:
	if _mode == "replay":
		return
	_win.hide_panel()
	_mode = "replay"
	_hud.set_play_enabled(false)
	await _replay.play_cinematic(_piece_map(), _level.get("replay_order", []), _whoosh)
	_mode = "won"
	_win.visible = true


func _on_next() -> void:
	var state = _state()
	var next: Dictionary = {}
	if state:
		next = state.next_after(int(_level.get("index", 0)))
	if next.is_empty():
		exit_to_select.emit()
	else:
		play_level.emit(next)


func _refresh_assistance() -> void:
	var restored := _restored_map()
	var by_id := _data_by_id()
	var rung := 0
	var state = _state()
	if state:
		rung = int(state.hint_rung)
	var recommended := ""
	if rung >= 2:
		recommended = Rules.recommended_id(_level.get("preferred_order", []), by_id, restored)
	for piece in _pieces:
		var legal: bool = piece.status == "wrecked" and Rules.is_legal(piece.data, restored)
		piece.set_outline(rung >= 1 and legal)
		piece.set_pulse(rung >= 2 and piece.piece_id == recommended)
		piece.set_ghost(rung >= 3 and piece.piece_id == recommended)
		var home_ready := true
		for dep in piece.requires:
			if not restored.has(str(dep)):
				home_ready = false
				break
		piece.set_home_ready(home_ready)
	if _reason_flashing:
		return
	if rung >= 3 and recommended != "":
		_hud.set_reason("Put the %s back." % str(by_id[recommended]["name"]))
	else:
		_hud.set_reason("")


func _flash_reason(text: String) -> void:
	_reason_token += 1
	var token := _reason_token
	_reason_flashing = true
	_hud.set_reason(text)
	get_tree().create_timer(1.2).timeout.connect(func() -> void:
		if token != _reason_token:
			return
		_reason_flashing = false
		_refresh_assistance()
	)


func _all_restored() -> bool:
	if _pieces.is_empty():
		return false
	for piece in _pieces:
		if piece.status != "restored":
			return false
	return true


func _restored_map() -> Dictionary:
	var restored := {}
	for piece in _pieces:
		if piece.status == "restored":
			restored[piece.piece_id] = true
	return restored


func _data_by_id() -> Dictionary:
	var by_id := {}
	for piece in _pieces:
		by_id[piece.piece_id] = piece.data
	return by_id


func _piece_map() -> Dictionary:
	var pieces := {}
	for piece in _pieces:
		pieces[piece.piece_id] = piece
	return pieces


func _piece(piece_id: String) -> UndoPiece:
	for piece in _pieces:
		if piece.piece_id == piece_id:
			return piece
	return null


func _state() -> Node:
	return get_node_or_null("/root/GameState")


func _hit_entries() -> Array:
	var entries: Array = []
	for piece in _pieces:
		entries.append({
			"id": piece.piece_id,
			"status": piece.status,
			"wrecked": piece.wrecked,
			"tap": piece.tap,
		})
	return entries


func _clear_world() -> void:
	for child in _world.get_children():
		_world.remove_child(child)
		child.queue_free()
	_pieces.clear()


func _fit() -> void:
	var vp := get_viewport().get_visible_rect().size
	_backdrop.position = Vector2.ZERO
	_backdrop.size = vp
	_world.position = (vp - DESIGN) * 0.5


func _mouse_event(position: Vector2) -> InputEventMouseButton:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.position = position
	return event
