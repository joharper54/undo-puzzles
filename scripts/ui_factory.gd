extends RefCounted
class_name UIFactory

const INK := Color("1c1916")
const CREAM := Color("f6f0e6")
const CREAM_DIM := Color("e7dccb")
const ACCENT := Color("e07a5f")
const ACCENT_DARK := Color("c4624a")
const PANEL := Color("3a312b")
const PANEL_DEEP := Color("241c17")


static func fill(control: Control) -> void:
	control.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE


static func button(text: String, accent: bool = false) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(0, 112)
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 36)
	button.add_theme_color_override("font_color", INK)
	button.add_theme_color_override("font_hover_color", INK)
	button.add_theme_color_override("font_pressed_color", INK)
	button.add_theme_color_override("font_disabled_color", Color("6e675f"))
	var normal := _box(ACCENT if accent else CREAM)
	var hover := _box(ACCENT_DARK if accent else Color("fff9f1"))
	var pressed := _box(ACCENT_DARK.darkened(0.08) if accent else CREAM_DIM)
	var disabled := _box(Color("c8bfb4"))
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("disabled", disabled)
	button.add_theme_stylebox_override("focus", normal)
	return button


static func label(text: String, size: int, color: Color) -> Label:
	var node := Label.new()
	node.text = text
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	node.add_theme_font_size_override("font_size", size)
	node.add_theme_color_override("font_color", color)
	return node


static func dimmer() -> ColorRect:
	var rect := ColorRect.new()
	fill(rect)
	rect.mouse_filter = Control.MOUSE_FILTER_STOP
	rect.color = Color(0.08, 0.06, 0.05, 0.62)
	return rect


static func _box(color: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(22)
	box.content_margin_left = 22
	box.content_margin_right = 22
	box.content_margin_top = 12
	box.content_margin_bottom = 12
	return box
