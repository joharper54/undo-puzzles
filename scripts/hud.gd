extends Control

signal hint_pressed
signal before_held(down: bool)
signal pause_pressed

const UI = preload("res://scripts/ui_factory.gd")
const Margins = preload("res://scripts/safe_margins.gd")

var _title: Label
var _story: Label
var _reason: Label
var _reason_panel: PanelContainer
var _hint: Button
var _before: Button
var _pause: Button
var _margin: MarginContainer


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI.fill(self)
	_margin = MarginContainer.new()
	UI.fill(_margin)
	add_child(_margin)
	Margins.bind(_margin)

	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 12)
	_margin.add_child(column)

	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_theme_constant_override("separation", 16)
	column.add_child(top)

	_title = UI.label("", 40, Color("3a2a22"))
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	top.add_child(_title)

	_pause = UI.button("Pause")
	_pause.custom_minimum_size = Vector2(210, 96)
	_pause.pressed.connect(func() -> void: pause_pressed.emit())
	top.add_child(_pause)

	_story = UI.label("", 26, Color("4a3b32"))
	column.add_child(_story)

	var spacer := Control.new()
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(spacer)

	_reason_panel = PanelContainer.new()
	_reason_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_reason_panel.visible = false
	var reason_box := StyleBoxFlat.new()
	reason_box.bg_color = Color("f6f0e6")
	reason_box.set_corner_radius_all(18)
	reason_box.content_margin_left = 22
	reason_box.content_margin_right = 22
	reason_box.content_margin_top = 14
	reason_box.content_margin_bottom = 14
	_reason_panel.add_theme_stylebox_override("panel", reason_box)
	column.add_child(_reason_panel)

	_reason = UI.label("", 32, UI.INK)
	_reason.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_reason_panel.add_child(_reason)

	var actions := HBoxContainer.new()
	actions.mouse_filter = Control.MOUSE_FILTER_IGNORE
	actions.add_theme_constant_override("separation", 16)
	column.add_child(actions)

	_hint = UI.button("Hint")
	_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hint.pressed.connect(func() -> void: hint_pressed.emit())
	actions.add_child(_hint)

	_before = UI.button("Before (hold)")
	_before.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_before.button_down.connect(func() -> void: before_held.emit(true))
	_before.button_up.connect(func() -> void: before_held.emit(false))
	actions.add_child(_before)


func set_level_text(index: int, total: int, title: String, story: String) -> void:
	_title.text = "%d/%d  %s" % [index, total, title]
	_story.text = story


func set_reason(text: String) -> void:
	_reason.text = text
	_reason_panel.visible = text != ""


func set_play_enabled(enabled: bool) -> void:
	_hint.disabled = not enabled
	_before.disabled = not enabled
	_pause.disabled = not enabled
	if not enabled:
		before_held.emit(false)
