extends Control

signal hint_pressed
signal before_held(down: bool)
signal pause_pressed

const UI = preload("res://scripts/ui_factory.gd")
const Margins = preload("res://scripts/safe_margins.gd")

var _kicker: Label
var _title: Label
var _story: Label
var _story_pill: PanelContainer
var _reason: Label
var _reason_panel: PanelContainer
var _hint: Button
var _before: Button
var _pause: Button
var _story_tween: Tween


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI.fill(self)
	var margin := MarginContainer.new()
	UI.fill(margin)
	add_child(margin)
	Margins.bind(margin)

	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 14)
	margin.add_child(column)

	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_theme_constant_override("separation", 16)
	column.add_child(top)

	var title_pill := PanelContainer.new()
	title_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_pill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	title_pill.add_theme_stylebox_override("panel", UI._box(UI.CREAM))
	top.add_child(title_pill)
	var title_box := VBoxContainer.new()
	title_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_pill.add_child(title_box)
	_kicker = UI.label("1 / 5", 20, UI.SAGE)
	_kicker.autowrap_mode = TextServer.AUTOWRAP_OFF
	title_box.add_child(_kicker)
	_title = UI.label("", 36, UI.INK)
	_title.autowrap_mode = TextServer.AUTOWRAP_OFF
	_title.clip_text = true
	title_box.add_child(_title)

	_pause = UI.button("Pause")
	_pause.custom_minimum_size = Vector2(168, 80)
	_pause.size_flags_horizontal = Control.SIZE_SHRINK_END
	_pause.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_pause.pressed.connect(func() -> void: pause_pressed.emit())
	top.add_child(_pause)

	_story_pill = PanelContainer.new()
	_story_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var story_box := UI._box(Color(1, 0.98, 0.95, 0.92))
	story_box.shadow_size = 0
	_story_pill.add_theme_stylebox_override("panel", story_box)
	column.add_child(_story_pill)
	_story = UI.label("", 22, UI.INK)
	_story_pill.add_child(_story)

	var flex := Control.new()
	flex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flex.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(flex)

	_reason_panel = PanelContainer.new()
	_reason_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_reason_panel.visible = false
	_reason_panel.add_theme_stylebox_override("panel", UI._box(UI.CREAM))
	column.add_child(_reason_panel)
	_reason = UI.label("", 30, UI.INK)
	_reason.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_reason_panel.add_child(_reason)

	var actions := HBoxContainer.new()
	actions.mouse_filter = Control.MOUSE_FILTER_IGNORE
	actions.add_theme_constant_override("separation", 16)
	column.add_child(actions)

	_hint = UI.button("Hint")
	_hint.custom_minimum_size = Vector2(0, 100)
	_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hint.pressed.connect(func() -> void: hint_pressed.emit())
	actions.add_child(_hint)

	_before = UI.button("Before")
	_before.custom_minimum_size = Vector2(0, 100)
	_before.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_before.button_down.connect(func() -> void: before_held.emit(true))
	_before.button_up.connect(func() -> void: before_held.emit(false))
	actions.add_child(_before)

	var hint_caption := UI.label("Hold Before to see the room put back.", 20, Color("fffaf3"))
	hint_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(hint_caption)


func set_level_text(index: int, total: int, title: String, story: String) -> void:
	_kicker.text = "%d  /  %d" % [index, total]
	_title.text = title
	_story.text = story
	if _story_tween and _story_tween.is_valid():
		_story_tween.kill()
	_story_pill.modulate.a = 1.0
	_story_tween = create_tween()
	_story_tween.tween_interval(4.4)
	_story_tween.tween_property(_story_pill, "modulate:a", 0.0, 0.45)


func set_reason(text: String) -> void:
	_reason.text = text
	_reason_panel.visible = text != ""
	if text == "":
		return
	_reason_panel.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(_reason_panel, "modulate:a", 1.0, 0.12)


func set_play_enabled(enabled: bool) -> void:
	_hint.disabled = not enabled
	_before.disabled = not enabled
	_pause.disabled = not enabled
	if not enabled:
		before_held.emit(false)
