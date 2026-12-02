extends Control

signal play_pressed
signal select_pressed
signal quit_pressed

const UI = preload("res://scripts/ui_factory.gd")
const Margins = preload("res://scripts/safe_margins.gd")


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

	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_child(center)

	var column := VBoxContainer.new()
	column.custom_minimum_size = Vector2(720, 0)
	column.add_theme_constant_override("separation", 18)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(column)

	var title := UI.label("Undo Puzzles", 84, UI.CREAM)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var subtitle := UI.label("The kitchen is already a mess. Tap the pieces back, in an order the pile allows.", 32, Color("e7dccb"))
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(subtitle)

	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 28)
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(gap)

	var play := UI.button("Play", true)
	play.pressed.connect(func() -> void: play_pressed.emit())
	column.add_child(play)
	var select := UI.button("Level select")
	select.pressed.connect(func() -> void: select_pressed.emit())
	column.add_child(select)
	var quit := UI.button("Quit")
	quit.pressed.connect(func() -> void: quit_pressed.emit())
	column.add_child(quit)
