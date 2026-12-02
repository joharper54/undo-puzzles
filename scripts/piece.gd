extends Node2D
class_name UndoPiece

signal motion_finished

const Looks = preload("res://scripts/piece_looks.gd")

var piece_id: String = ""
var display_name: String = ""
var status: String = "wrecked"
var pinned_by: Array = []
var requires: Array = []
var wrecked: Dictionary = {}
var restored_pose: Dictionary = {}
var tap: Dictionary = {}
var rewind_duration: float = 0.7
var data: Dictionary = {}

var _pose: Node2D
var _visual: Node2D
var _frame: ColorRect
var _hint_ring: ColorRect
var _solid: ColorRect
var _fragments: Node2D
var _spill: ColorRect
var _label: Label
var _ghost: Node2D
var _body_size := Vector2(160, 120)
var _broken := false
var _has_spill := false
var _spill_home := Vector2(46, 52)
var _home_ready := false
var _peeking := false
var _color := Color.WHITE
var _tween: Tween
var _shake: Tween
var _pulse: Tween


func setup(piece: Dictionary) -> void:
	data = piece
	piece_id = str(piece["id"])
	display_name = str(piece["name"])
	pinned_by = piece.get("pinned_by", [])
	requires = piece.get("requires", [])
	wrecked = piece["wrecked"]
	restored_pose = piece["restored"]
	tap = piece["tap"]
	rewind_duration = float(piece["rewind_duration_s"])
	var style: Dictionary = Looks.style_for(piece_id)
	_body_size = style["size"]
	_color = style["color"]
	_broken = bool(style["broken"])
	_has_spill = bool(style["spill"])
	z_as_relative = false
	_build()
	snap_wrecked()


func snap_wrecked() -> void:
	_stop_motion()
	status = "wrecked"
	_peeking = false
	modulate.a = 1.0
	_apply_blend(0.0, false)
	z_index = int(wrecked.get("z", 0))
	queue_redraw()


func snap_restored() -> void:
	_stop_motion()
	status = "restored"
	_peeking = false
	modulate.a = 1.0
	_apply_blend(1.0, false)
	z_index = int(restored_pose.get("z", 0))
	_ghost.visible = false
	_hint_ring.visible = false
	queue_redraw()


func play_rewind() -> void:
	_stop_motion()
	status = "rewinding"
	_peeking = false
	modulate.a = 1.0
	_ghost.visible = false
	_hint_ring.visible = false
	_apply_blend(0.0, false)
	z_index = 80
	_tween = create_tween()
	_tween.tween_method(_on_rewind_blend, 0.0, 1.0, rewind_duration) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	_tween.finished.connect(_finish_rewind, CONNECT_ONE_SHOT)


func play_collapse(duration: float) -> void:
	_stop_motion()
	status = "replaying"
	_peeking = false
	modulate.a = 1.0
	_ghost.visible = false
	_hint_ring.visible = false
	_apply_blend(1.0, false)
	z_index = 70
	_tween = create_tween()
	_tween.tween_method(_on_collapse_blend, 0.0, 1.0, duration) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_tween.finished.connect(_finish_collapse, CONNECT_ONE_SHOT)


func play_shake() -> void:
	if _shake and _shake.is_valid():
		_shake.kill()
	var origin := _pose.position
	_shake = create_tween()
	for i in 4:
		var dir := 18.0 if i % 2 == 0 else -18.0
		_shake.tween_property(_pose, "position", origin + Vector2(dir, 0.0), 0.05)
	_shake.tween_property(_pose, "position", origin, 0.0)


func set_outline(on: bool) -> void:
	_hint_ring.visible = on and not _peeking and status == "wrecked"


func set_pulse(on: bool) -> void:
	if _pulse and _pulse.is_valid():
		_pulse.kill()
	_pulse = null
	_visual.scale = Vector2.ONE
	if not on or _peeking or status != "wrecked":
		return
	_pulse = create_tween()
	_pulse.set_loops()
	_pulse.tween_property(_visual, "scale", Vector2(1.08, 1.08), 0.32).set_trans(Tween.TRANS_SINE)
	_pulse.tween_property(_visual, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_SINE)


func set_ghost(on: bool) -> void:
	_ghost.visible = on and not _peeking and status == "wrecked"


func set_home_ready(ready: bool) -> void:
	_home_ready = ready
	queue_redraw()


func enter_peek() -> void:
	_peeking = true
	if _pulse and _pulse.is_valid():
		_pulse.kill()
	_visual.scale = Vector2.ONE
	_apply_blend(1.0, false)
	modulate.a = 0.6
	_hint_ring.visible = false
	_ghost.visible = false
	queue_redraw()


func exit_peek() -> void:
	_peeking = false
	modulate.a = 1.0
	if status == "restored":
		_apply_blend(1.0, false)
	else:
		_apply_blend(0.0, false)
	queue_redraw()


func visual_position() -> Vector2:
	return _pose.position


func _finish_rewind() -> void:
	status = "restored"
	_apply_blend(1.0, false)
	z_index = int(restored_pose.get("z", 1))
	_ghost.visible = false
	_hint_ring.visible = false
	queue_redraw()
	motion_finished.emit()


func _finish_collapse() -> void:
	status = "replaying"
	_apply_blend(0.0, false)
	z_index = int(wrecked.get("z", 1))
	queue_redraw()
	motion_finished.emit()


func _on_rewind_blend(t: float) -> void:
	_apply_blend(t, true)


func _on_collapse_blend(t: float) -> void:
	_apply_blend(1.0 - t, true)


func _apply_blend(t: float, lift: bool) -> void:
	var from_pos := _vec(wrecked)
	var to_pos := _vec(restored_pose)
	var pos := from_pos.lerp(to_pos, t)
	if lift:
		pos.y -= sin(t * PI) * 72.0
	_pose.position = pos
	_pose.rotation_degrees = lerpf(float(wrecked["rot_deg"]), float(restored_pose["rot_deg"]), t)
	_label.rotation_degrees = -_pose.rotation_degrees
	if _broken:
		_solid.modulate.a = t
		_fragments.modulate.a = 1.0 - t
		_frame.modulate.a = lerpf(0.4, 1.0, t)
	else:
		_solid.modulate.a = 1.0
		_fragments.modulate.a = 0.0
		_frame.modulate.a = 1.0
	if _spill:
		_spill.modulate.a = 1.0 - t
		_spill.position = (_spill_home - Vector2(43, 18)).lerp(Vector2(-61, -26), t)
		_spill.scale = Vector2.ONE * lerpf(1.0, 0.12, t)
	queue_redraw()


func _draw() -> void:
	if _pose == null:
		return
	var shadow_center := _pose.position + Vector2(0, _body_size.y * 0.32)
	draw_circle(shadow_center, minf(_body_size.x, _body_size.y) * 0.28, Color(0, 0, 0, 0.14))
	if status != "wrecked" or _peeking:
		return
	var center := _vec(restored_pose)
	var rect := Rect2(center - _body_size * 0.5, _body_size)
	var alpha := 0.7 if _home_ready else 0.2
	var width := 6.0 if _home_ready else 3.0
	draw_rect(rect, Color(1, 0.96, 0.82, alpha), false, width)


func _build() -> void:
	_pose = Node2D.new()
	_pose.name = "Pose"
	add_child(_pose)
	_visual = Node2D.new()
	_visual.name = "Visual"
	_pose.add_child(_visual)

	_frame = _rect(_body_size + Vector2(12, 12), _color.darkened(0.38))
	_visual.add_child(_frame)
	_hint_ring = _rect(_body_size + Vector2(26, 26), Color("f2c14e"))
	_hint_ring.visible = false
	_visual.add_child(_hint_ring)

	_fragments = Node2D.new()
	_fragments.name = "Fragments"
	_visual.add_child(_fragments)
	if _broken:
		_add_fragments()
	_fragments.modulate.a = 0.0

	if _has_spill:
		_spill = _rect(Vector2(86, 36), Color("e24b4b"))
		_spill.position = _spill_home - Vector2(43, 18)
		_visual.add_child(_spill)

	_solid = _rect(_body_size, _color)
	_visual.add_child(_solid)

	_label = Label.new()
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.text = display_name
	_label.size = _body_size - Vector2(12, 10)
	_label.position = -_label.size * 0.5
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var font_size := 22 if _body_size.x < 150 else 26
	_label.add_theme_font_size_override("font_size", font_size)
	_label.add_theme_color_override("font_color", Looks.text_on(_color))
	_visual.add_child(_label)

	_ghost = Node2D.new()
	_ghost.name = "Ghost"
	_ghost.position = _vec(restored_pose)
	_ghost.rotation_degrees = float(restored_pose["rot_deg"])
	_ghost.modulate = Color(1, 1, 1, 0.4)
	_ghost.visible = false
	_ghost.z_as_relative = false
	_ghost.z_index = 45
	add_child(_ghost)
	var ghost_body := _rect(_body_size, _color)
	_ghost.add_child(ghost_body)
	var ghost_label := Label.new()
	ghost_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ghost_label.text = display_name
	ghost_label.size = _body_size - Vector2(12, 10)
	ghost_label.position = -ghost_label.size * 0.5
	ghost_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ghost_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ghost_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ghost_label.rotation_degrees = -_ghost.rotation_degrees
	ghost_label.add_theme_font_size_override("font_size", font_size)
	ghost_label.add_theme_color_override("font_color", Looks.text_on(_color))
	_ghost.add_child(ghost_label)


func _add_fragments() -> void:
	var specs := [
		{"at": Vector2(-30, 12), "size": Vector2(78, 52), "rot": -16.0},
		{"at": Vector2(24, -18), "size": Vector2(64, 58), "rot": 18.0},
		{"at": Vector2(8, 26), "size": Vector2(52, 42), "rot": 8.0},
	]
	for spec in specs:
		var shard := _rect(spec["size"], _color.lightened(0.06))
		shard.position = spec["at"] - Vector2(spec["size"]) * 0.5
		shard.rotation_degrees = spec["rot"]
		_fragments.add_child(shard)


func _rect(size: Vector2, color: Color) -> ColorRect:
	var rect := ColorRect.new()
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.color = color
	rect.size = size
	rect.position = -size * 0.5
	return rect


func _vec(pose: Dictionary) -> Vector2:
	return Vector2(float(pose["x"]), float(pose["y"]))


func _stop_motion() -> void:
	if _tween and _tween.is_valid():
		_tween.kill()
	_tween = null
	if _shake and _shake.is_valid():
		_shake.kill()
	_shake = null
