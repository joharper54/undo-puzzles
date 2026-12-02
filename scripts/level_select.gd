extends Control

signal level_chosen(level: Dictionary)
signal back_pressed

const UI = preload("res://scripts/ui_factory.gd")
const Margins = preload("res://scripts/safe_margins.gd")

var _list: VBoxContainer


func _ready() -> void:
	UI.fill(self)
	var background := ColorRect.new()
	UI.fill(background)
	background.color = UI.PANEL_DEEP
	add_child(background)

	var margin := MarginContainer.new()
	UI.fill(margin)
	add_child(margin)
	Margins.bind(margin)

	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 16)
	margin.add_child(column)

	var title := UI.label("Kitchen", 64, UI.CREAM)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var blurb := UI.label("All five levels are open. Cleared puzzles stay marked on this device.", 28, Color("e7dccb"))
	blurb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(blurb)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.mouse_filter = Control.MOUSE_FILTER_STOP
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)

	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 14)
	_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scroll.add_child(_list)

	var reset := UI.button("Reset progress")
	reset.pressed.connect(_on_reset)
	column.add_child(reset)
	var back := UI.button("Title")
	back.pressed.connect(func() -> void: back_pressed.emit())
	column.add_child(back)

	_rebuild()


func _rebuild() -> void:
	for child in _list.get_children():
		child.queue_free()
	var state := get_node_or_null("/root/GameState")
	if state == null:
		return
	for level in state.levels:
		var index := int(level.get("index", 0))
		var title := str(level.get("title", "Level"))
		var cleared: bool = bool(state.is_cleared(str(level.get("id", ""))))
		var text := "%d    %s" % [index, title]
		if cleared:
			text += "    Cleared"
		var button := UI.button(text)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.pressed.connect(_choose_level.bind(level))
		_list.add_child(button)


func _choose_level(level: Dictionary) -> void:
	level_chosen.emit(level)


func _on_reset() -> void:
	var state := get_node_or_null("/root/GameState")
	if state:
		state.reset_progress()
	_rebuild()
