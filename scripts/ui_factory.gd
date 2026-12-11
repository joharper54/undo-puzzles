extends RefCounted
class_name UIFactory

const INK := Color("2a2420")
const CREAM := Color("fff9f2")
const CREAM_DIM := Color("f0e4d4")
const ACCENT := Color("e07a5f")
const ACCENT_DARK := Color("c65b42")
const SAGE := Color("3e5c4e")
const SAGE_DEEP := Color("24352c")
const MUTED := Color("6d6258")

static var _bold: Font
static var _semi: Font


static func bold() -> Font:
	if _bold == null:
		_bold = load("res://fonts/Inter-Bold.ttf")
	return _bold


static func semi() -> Font:
	if _semi == null:
		_semi = load("res://fonts/Inter-SemiBold.ttf")
	return _semi


static func fill(control: Control) -> void:
	control.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE


static func button(text: String, accent: bool = false) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(0, 104)
	button.focus_mode = Control.FOCUS_NONE
	var font := semi()
	if font:
		button.add_theme_font_override("font", font)
	button.add_theme_font_size_override("font_size", 34)
	button.add_theme_color_override("font_color", INK)
	button.add_theme_color_override("font_hover_color", INK)
	button.add_theme_color_override("font_pressed_color", INK)
	button.add_theme_color_override("font_disabled_color", MUTED)
	var normal := _box(ACCENT if accent else CREAM)
	var hover := _box(ACCENT_DARK if accent else Color("fffdf8"))
	var pressed := _box(ACCENT_DARK.darkened(0.06) if accent else CREAM_DIM)
	var disabled := _box(Color("ddd4c8"))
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
	var font := bold() if size >= 40 else semi()
	if font:
		node.add_theme_font_override("font", font)
	return node


static func card(min_width: float = 780.0) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(min_width, 0)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var box := _box(CREAM)
	box.set_corner_radius_all(36)
	box.content_margin_left = 40
	box.content_margin_right = 40
	box.content_margin_top = 36
	box.content_margin_bottom = 32
	box.shadow_color = Color(0.16, 0.09, 0.05, 0.32)
	box.shadow_size = 32
	box.shadow_offset = Vector2(0, 16)
	panel.add_theme_stylebox_override("panel", box)
	return panel


static func dimmer() -> ColorRect:
	var rect := ColorRect.new()
	fill(rect)
	rect.mouse_filter = Control.MOUSE_FILTER_STOP
	rect.color = Color(0.08, 0.12, 0.1, 0.58)
	return rect


static func _box(color: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(26)
	box.content_margin_left = 22
	box.content_margin_right = 22
	box.content_margin_top = 12
	box.content_margin_bottom = 12
	box.shadow_color = Color(0.22, 0.12, 0.08, 0.14)
	box.shadow_size = 8
	box.shadow_offset = Vector2(0, 4)
	return box
