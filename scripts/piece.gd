extends Node2D
class_name UndoPiece

signal motion_finished
signal landed
signal impacted(heavy: bool)

const Looks = preload("res://scripts/piece_looks.gd")
const ArtScript = preload("res://scripts/kitchen_art.gd")
const Draw = preload("res://scripts/kitchen_draw.gd")
const SparkScript = preload("res://scripts/spark_burst.gd")
const NAME_FONT = preload("res://fonts/Inter-SemiBold.ttf")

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
var celebrate := true

var _pose: Node2D
var _visual: Node2D
var _art
var _ghost
var _body_size := Vector2(160, 120)
var _kind := "book"
var _tint := Color.WHITE
var _broken := false
var _has_spill := false
var _home_ready := false
var _outlined := false
var _peeking := false
var _shaking := false
var _lift := 0.0
var _spill_t := 0.0
var _shadow_c := Vector2.ZERO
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
	_kind = str(style["kind"])
	_tint = style["tint"]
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
	_outlined = false
	queue_redraw()


func play_rewind() -> void:
	_stop_motion()
	status = "rewinding"
	_peeking = false
	modulate.a = 1.0
	_ghost.visible = false
	_outlined = false
	_apply_blend(0.0, false)
	z_index = 80
	_tween = create_tween()
	_tween.tween_method(_on_rewind_blend, 0.0, 1.0, rewind_duration) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	_tween.tween_method(_on_land, 0.0, 1.0, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_tween.finished.connect(_finish_rewind, CONNECT_ONE_SHOT)


func play_collapse(duration: float) -> void:
	_stop_motion()
	status = "replaying"
	_peeking = false
	modulate.a = 1.0
	_ghost.visible = false
	_outlined = false
	_apply_blend(1.0, false)
	z_index = 70
	_tween = create_tween()
	_tween.tween_method(_on_collapse_blend, 0.0, 1.0, duration) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_tween.tween_method(_on_land, 0.0, 1.0, 0.08)
	_tween.finished.connect(_finish_collapse, CONNECT_ONE_SHOT)


func play_shake() -> void:
	if _shake and _shake.is_valid():
		_shake.kill()
	var origin := _pose.position
	_shaking = true
	_visual.modulate = Color(1.2, 0.72, 0.66)
	_shake = create_tween()
	for i in 5:
		var dir := 14.0 if i % 2 == 0 else -14.0
		_shake.tween_property(_pose, "position", origin + Vector2(dir, 0.0), 0.04)
	_shake.tween_property(_pose, "position", origin, 0.04)
	_shake.parallel().tween_property(_visual, "modulate", Color.WHITE, 0.22)
	_shake.finished.connect(func() -> void:
		_shaking = false
		_pose.position = origin
		_shadow_c = origin + Vector2(6, _body_size.y * 0.36)
		queue_redraw()
	, CONNECT_ONE_SHOT)


func set_outline(on: bool) -> void:
	_outlined = on and not _peeking and status == "wrecked"
	queue_redraw()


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
	_outlined = false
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


func _process(_delta: float) -> void:
	if _shaking:
		_shadow_c = _pose.position + Vector2(6, _body_size.y * 0.36)
		queue_redraw()


func _finish_rewind() -> void:
	status = "restored"
	_apply_blend(1.0, false)
	_visual.scale = Vector2.ONE
	_visual.modulate = Color.WHITE
	_visual.rotation_degrees = 0.0
	z_index = int(restored_pose.get("z", 1))
	_ghost.visible = false
	_outlined = false
	_burst(true)
	if celebrate:
		_float_name()
	queue_redraw()
	landed.emit()
	motion_finished.emit()


func _finish_collapse() -> void:
	status = "replaying"
	_apply_blend(0.0, false)
	_visual.scale = Vector2.ONE
	_visual.modulate = Color.WHITE
	_visual.rotation_degrees = 0.0
	z_index = int(wrecked.get("z", 1))
	_burst(false)
	queue_redraw()
	impacted.emit(_broken)
	motion_finished.emit()


func _on_rewind_blend(t: float) -> void:
	_apply_blend(t, true)


func _on_collapse_blend(t: float) -> void:
	_apply_blend(1.0 - t, true)


func _on_land(k: float) -> void:
	var squash := sin(k * PI)
	_visual.scale = Vector2(1.0 + squash * 0.14, 1.0 - squash * 0.12)
	var flash := 1.0 - k
	_visual.modulate = Color(1.0 + flash * 0.4, 1.0 + flash * 0.28, 1.0 + flash * 0.12)
	queue_redraw()


func _apply_blend(t: float, lift: bool) -> void:
	var from_pos := _vec(wrecked)
	var to_pos := _vec(restored_pose)
	var along := from_pos.lerp(to_pos, t)
	var pos := along
	if lift:
		var air := sin(t * PI)
		pos.y -= air * 96.0
		_lift = air
		_visual.scale = Vector2(lerpf(1.0, 0.9, air), lerpf(1.0, 1.1, air))
		_visual.rotation_degrees = sin(t * TAU) * 4.0 * (1.0 - t)
	else:
		_lift = 0.0
		_visual.scale = Vector2.ONE
		_visual.rotation_degrees = 0.0
		_visual.modulate = Color.WHITE
	_pose.position = pos
	_pose.rotation_degrees = lerpf(float(wrecked["rot_deg"]), float(restored_pose["rot_deg"]), t)
	_shadow_c = along + Vector2(6, _body_size.y * 0.36)
	if _broken:
		_art.intact = t
	else:
		_art.intact = 1.0
	if _has_spill:
		_spill_t = 1.0 - t
		_art.fill = lerpf(0.38, 1.0, t)
	queue_redraw()


func _draw() -> void:
	if _pose == null:
		return
	var fade := lerpf(1.0, 0.35, _lift)
	var width := _body_size.x * lerpf(0.34, 0.2, _lift)
	var height := maxf(8.0, _body_size.y * 0.1) * lerpf(1.0, 0.65, _lift)
	Draw.oval(self, _shadow_c, width * 1.35, height * 1.35, Color(0.22, 0.12, 0.06, 0.08 * fade))
	Draw.oval(self, _shadow_c, width, height, Color(0.22, 0.12, 0.06, 0.16 * fade))
	_draw_spill()
	if status != "wrecked" or _peeking or not _outlined:
		return
	var halo_rect := Rect2(_pose.position - _body_size * 0.5 - Vector2(14, 14), _body_size + Vector2(28, 28))
	var halo := Draw.rounded_points(halo_rect, 20)
	halo.append(halo[0])
	draw_polyline(halo, Color(0.95, 0.72, 0.25, 0.4), 16.0, true)
	draw_polyline(halo, Color("ffe08a"), 5.0, true)


func _draw_spill() -> void:
	if not _has_spill or _spill_t <= 0.03:
		return
	var puddle := _vec(wrecked) + Vector2(46, 30)
	var mouth := _pose.position
	Draw.oval(self, puddle, 52.0 * lerpf(0.25, 1.0, _spill_t), 20.0 * lerpf(0.3, 1.0, _spill_t), Color(0.72, 0.1, 0.16, 0.78 * _spill_t))
	Draw.oval(self, puddle + Vector2(-8, -4), 16.0 * _spill_t, 7.0 * _spill_t, Color(1, 0.75, 0.75, 0.35 * _spill_t))
	var travel := 1.0 - _spill_t
	for i in 5:
		var u := (float(i) + 1.0) / 6.0
		if u > travel + 0.2:
			continue
		var p := puddle.lerp(mouth, minf(u, maxf(travel, 0.05)))
		draw_circle(p, lerpf(8.0, 2.5, u), Color(0.78, 0.14, 0.2, 0.85 * _spill_t))


func _build() -> void:
	_pose = Node2D.new()
	_pose.name = "Pose"
	add_child(_pose)
	_visual = Node2D.new()
	_visual.name = "Visual"
	_pose.add_child(_visual)
	_art = ArtScript.new()
	_art.kind = _kind
	_art.box = _body_size
	_art.tint = _tint
	_art.show_shadow = false
	_art.intact = 0.0 if _broken else 1.0
	_visual.add_child(_art)

	_ghost = ArtScript.new()
	_ghost.name = "Ghost"
	_ghost.kind = _kind
	_ghost.box = _body_size
	_ghost.tint = _tint
	_ghost.intact = 1.0
	_ghost.fill = 1.0
	_ghost.show_shadow = false
	_ghost.position = _vec(restored_pose)
	_ghost.rotation_degrees = float(restored_pose["rot_deg"])
	_ghost.modulate = Color(1, 1, 1, 0.4)
	_ghost.visible = false
	_ghost.z_as_relative = false
	_ghost.z_index = 46
	add_child(_ghost)


func _burst(warm: bool) -> void:
	var spark = SparkScript.new()
	spark.warm = warm
	spark.position = _pose.position
	add_child(spark)


func _float_name() -> void:
	var label := Label.new()
	label.text = display_name
	label.position = _pose.position + Vector2(-90, -_body_size.y * 0.7)
	label.size = Vector2(180, 44)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font", NAME_FONT)
	label.add_theme_font_size_override("font_size", 28)
	label.add_theme_color_override("font_color", Color("fffaf3"))
	label.add_theme_color_override("font_outline_color", Color(0.16, 0.09, 0.06, 0.9))
	label.add_theme_constant_override("outline_size", 10)
	label.z_as_relative = false
	label.z_index = 230
	add_child(label)
	var tw := create_tween()
	tw.tween_property(label, "position:y", label.position.y - 46.0, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(label, "modulate:a", 0.0, 0.7)
	tw.finished.connect(label.queue_free)


func _vec(pose: Dictionary) -> Vector2:
	return Vector2(float(pose["x"]), float(pose["y"]))


func _stop_motion() -> void:
	if _tween and _tween.is_valid():
		_tween.kill()
	_tween = null
	if _shake and _shake.is_valid():
		_shake.kill()
	_shake = null
	_shaking = false
