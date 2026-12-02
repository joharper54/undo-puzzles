extends RefCounted
class_name SafeMargins

## Keeps HUD controls below a notch and above the home indicator.
## Always applies a thumb-sized minimum, then adds the display safe area
## when the platform reports one.

static func bind(margin: MarginContainer) -> void:
	apply(margin)
	var tree := margin.get_tree()
	if tree == null:
		return
	tree.process_frame.connect(func() -> void:
		if is_instance_valid(margin):
			apply(margin)
	, CONNECT_ONE_SHOT)


static func apply(margin: MarginContainer) -> void:
	var insets := _insets(margin)
	margin.add_theme_constant_override("margin_left", int(insets.x))
	margin.add_theme_constant_override("margin_top", int(insets.y))
	margin.add_theme_constant_override("margin_right", int(insets.z))
	margin.add_theme_constant_override("margin_bottom", int(insets.w))


static func _insets(control: Control) -> Vector4:
	var viewport := control.get_viewport()
	if viewport == null:
		return Vector4(36, 28, 36, 36)
	var vp := viewport.get_visible_rect().size
	var win := Vector2(DisplayServer.window_get_size())
	var safe := DisplayServer.get_display_safe_area()
	var left := 36.0
	var top := 28.0
	var right := 36.0
	var bottom := 36.0
	if win.x > 1.0 and safe.size.x > 0:
		var safe_pos := Vector2(safe.position)
		var safe_size := Vector2(safe.size)
		var cut_l := safe_pos.x / win.x
		var cut_t := safe_pos.y / win.y
		var cut_r := (win.x - safe_pos.x - safe_size.x) / win.x
		var cut_b := (win.y - safe_pos.y - safe_size.y) / win.y
		left = maxf(left, cut_l * vp.x)
		top = maxf(top, cut_t * vp.y)
		right = maxf(right, cut_r * vp.x)
		bottom = maxf(bottom, cut_b * vp.y)
	return Vector4(left, top, right, bottom)
