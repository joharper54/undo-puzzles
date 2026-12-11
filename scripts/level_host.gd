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
const SparkScript = preload("res://scripts/spark_burst.gd")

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
var _stage: Node2D
var _backdrop: ColorRect
var _hud: Control
var _pause: Control
var _win: Control
var _replay: Node
var _whoosh: AudioStreamPlayer
var _clink: AudioStreamPlayer
var _chime: AudioStreamPlayer
var _fanfare: AudioStreamPlayer
var _fx: ColorRect
var _fx_mat: ShaderMaterial
var _fx_strength := 0.0
var _fx_time := 0.0
var _fx_tween: Tween
var _flash: ColorRect
var _badge: Label
var _hud_tween: Tween
var _shake_amp := 0.0
var _shake_t := 0.0


func _ready() -> void:
	_backdrop = ColorRect.new()
	_backdrop.color = Color("f3e6d4")
	_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_backdrop.z_as_relative = false
	_backdrop.z_index = -50
	add_child(_backdrop)

	_world = Node2D.new()
	_world.name = "World"
	add_child(_world)
	_stage = Node2D.new()
	_stage.name = "Stage"
	_world.add_child(_stage)

	var fx_layer := CanvasLayer.new()
	fx_layer.layer = 3
	add_child(fx_layer)
	_build_fx(fx_layer)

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
	_replay.phase_changed.connect(_on_replay_phase)

	_whoosh = _player("res://audio/whoosh.wav", -8.0)
	_clink = _player("res://audio/clink.wav", -3.0)
	_chime = _player("res://audio/chime.wav", -5.0)
	_fanfare = _player("res://audio/fanfare.wav", -4.0)

	get_viewport().size_changed.connect(_fit)
	_fit()


func start_level(level: Dictionary) -> void:
	_level = level
	_mode = "play"
	_peeking = false
	_reason_flashing = false
	_stars = 0
	cinematics_finished = 0
	_shake_amp = 0.0
	_stage.position = Vector2.ZERO
	if _hud_tween and _hud_tween.is_valid():
		_hud_tween.kill()
	_hud.modulate.a = 1.0
	_set_badge("")
	_set_fx(0.0)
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
		_stage.add_child(background)
	for prop in level.get("props", []):
		var node = PropScene.instantiate()
		_stage.add_child(node)
		node.setup(prop)
	for piece_data in level.get("pieces", []):
		var piece := PieceScene.instantiate() as UndoPiece
		_stage.add_child(piece)
		piece.setup(piece_data)
		piece.motion_finished.connect(_on_motion_finished)
		piece.landed.connect(_on_piece_landed)
		piece.impacted.connect(_on_piece_impact)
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


func _process(delta: float) -> void:
	_fx_time += delta
	if _fx_mat and _fx and _fx.visible:
		_fx_mat.set_shader_parameter("time", _fx_time)
	if _badge and _badge.visible:
		_badge.modulate.a = 0.72 + 0.28 * sin(_fx_time * 22.0)
	if _shake_amp > 0.01:
		_shake_t += delta
		_shake_amp = maxf(0.0, _shake_amp - delta * 3.4)
		var mag := _shake_amp * _shake_amp * 18.0
		_stage.position = Vector2(sin(_shake_t * 52.0), cos(_shake_t * 41.0) * 0.4) * mag
	elif _stage.position != Vector2.ZERO:
		_stage.position = Vector2.ZERO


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
		_play(_whoosh, -8.0, randf_range(0.94, 1.08))
		piece.play_rewind()
		_refresh_assistance()
		return
	var state = _state()
	if state:
		state.wrong_taps += 1
	piece.play_shake()
	_play(_clink, -2.0, randf_range(0.92, 1.08))
	_kick_shake(1.0)
	Input.vibrate_handheld(28)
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
	for piece in _pieces:
		piece.celebrate = false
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
	var detail := "Perfect rewind."
	if misses == 1:
		detail = "One miss."
	elif misses > 1:
		detail = "%d misses." % misses
	var next := {}
	if state:
		next = state.next_after(int(_level.get("index", 0)))
	var next_text := "Next" if not next.is_empty() else "Level select"
	_play(_fanfare, -4.0, 1.0)
	Input.vibrate_handheld(40)
	_burst_at(Vector2(280, 980))
	_burst_at(Vector2(540, 860))
	_burst_at(Vector2(800, 1000))
	_win.present(_stars, str(_level.get("title", "Restored")), detail, next_text)
	win_presented.emit(_stars)


func _on_replay_clip() -> void:
	if _mode == "replay":
		return
	_win.hide_panel()
	_mode = "replay"
	_hud.set_play_enabled(false)
	for piece in _pieces:
		piece.celebrate = false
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


func _on_piece_landed() -> void:
	_play(_chime, -5.0, randf_range(0.97, 1.05))
	if _mode != "play" or _all_restored():
		return
	_pulse_fx(0.5)


func _on_piece_impact(heavy: bool) -> void:
	_kick_shake(0.55 if heavy else 0.16)
	if heavy:
		_play(_clink, -10.0, randf_range(0.86, 1.05))


func _on_replay_phase(phase: String) -> void:
	match phase:
		"hold":
			_fade_hud(0.0)
		"forward":
			_set_fx(0.34)
		"wreck":
			_set_fx(0.14)
			_flash_screen(Color("fff6ea"), 0.58)
			_kick_shake(0.4)
		"rewind":
			_set_fx(0.9)
			_set_badge("REWIND")
			_flash_screen(Color("e9fff6"), 0.24)
		"done":
			_set_fx(0.0)
			_set_badge("")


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
	for child in _stage.get_children():
		_stage.remove_child(child)
		child.queue_free()
	_pieces.clear()


func _fit() -> void:
	var vp := get_viewport().get_visible_rect().size
	_backdrop.position = Vector2.ZERO
	_backdrop.size = vp
	_world.position = (vp - DESIGN) * 0.5
	if _badge:
		_badge.position = Vector2(0, _world.position.y + 148)
		_badge.size = Vector2(vp.x, 88)


func _mouse_event(position: Vector2) -> InputEventMouseButton:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.position = position
	return event


func _player(path: String, volume: float) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.stream = load(path)
	player.volume_db = volume
	add_child(player)
	return player


func _play(player: AudioStreamPlayer, volume: float, pitch: float) -> void:
	if player == null or player.stream == null:
		return
	player.volume_db = volume
	player.pitch_scale = pitch
	player.play()


func _kick_shake(amount: float) -> void:
	_shake_amp = maxf(_shake_amp, amount)
	_shake_t = 0.0


func _fade_hud(alpha: float) -> void:
	if _hud_tween and _hud_tween.is_valid():
		_hud_tween.kill()
	_hud_tween = create_tween()
	_hud_tween.tween_property(_hud, "modulate:a", alpha, 0.28)


func _build_fx(layer: CanvasLayer) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var shader = load("res://shaders/rewind.gdshader")
	_fx = ColorRect.new()
	_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fx.visible = false
	if shader:
		_fx_mat = ShaderMaterial.new()
		_fx_mat.shader = shader
		_fx_mat.set_shader_parameter("strength", 0.0)
		_fx_mat.set_shader_parameter("time", 0.0)
		_fx.material = _fx_mat
	layer.add_child(_fx)

	_flash = ColorRect.new()
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash.color = Color("fff6ea")
	_flash.modulate.a = 0.0
	_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(_flash)

	_badge = Label.new()
	_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_badge.add_theme_font_size_override("font_size", 64)
	_badge.add_theme_color_override("font_color", Color("e9fff4"))
	_badge.add_theme_color_override("font_outline_color", Color(0.08, 0.16, 0.12, 0.85))
	_badge.add_theme_constant_override("outline_size", 14)
	var font = load("res://fonts/Inter-Bold.ttf")
	if font:
		_badge.add_theme_font_override("font", font)
	_badge.visible = false
	layer.add_child(_badge)


func _set_fx(amount: float) -> void:
	if _fx == null or _fx_mat == null:
		return
	if _fx_tween and _fx_tween.is_valid():
		_fx_tween.kill()
	var from := _fx_strength
	if amount > 0.02:
		_fx.visible = true
	_fx_tween = create_tween()
	_fx_tween.tween_method(_apply_fx_strength, from, amount, 0.25)
	if amount <= 0.02:
		_fx_tween.finished.connect(func() -> void:
			if _fx and _fx_strength <= 0.03:
				_fx.visible = false
		, CONNECT_ONE_SHOT)


func _pulse_fx(amount: float) -> void:
	if _fx_mat == null:
		return
	if _fx_tween and _fx_tween.is_valid():
		_fx_tween.kill()
	_fx.visible = true
	_apply_fx_strength(amount)
	_fx_tween = create_tween()
	_fx_tween.tween_method(_apply_fx_strength, amount, 0.0, 0.4)
	_fx_tween.finished.connect(func() -> void:
		if _mode != "replay" and _fx and _fx_strength <= 0.03:
			_fx.visible = false
	, CONNECT_ONE_SHOT)


func _apply_fx_strength(value: float) -> void:
	_fx_strength = value
	if _fx_mat:
		_fx_mat.set_shader_parameter("strength", value)


func _set_badge(text: String) -> void:
	if _badge == null:
		return
	_badge.text = text
	_badge.visible = text != ""


func _flash_screen(color: Color, amount: float) -> void:
	if _flash == null:
		return
	_flash.color = color
	_flash.modulate.a = amount
	var tw := create_tween()
	tw.tween_property(_flash, "modulate:a", 0.0, 0.42)


func _burst_at(at: Vector2) -> void:
	var spark = SparkScript.new()
	spark.warm = true
	spark.position = at
	_stage.add_child(spark)
