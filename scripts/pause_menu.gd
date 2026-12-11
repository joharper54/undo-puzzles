extends Control

signal resume_pressed
signal restart_pressed
signal select_pressed

const UI = preload("res://scripts/ui_factory.gd")

var _open := false


func _ready() -> void:
	visible = false
	UI.fill(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var dim := UI.dimmer()
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var center := CenterContainer.new()
	UI.fill(center)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	var card := UI.card(680)
	center.add_child(card)
	var panel := VBoxContainer.new()
	panel.add_theme_constant_override("separation", 16)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(panel)

	var title := UI.label("Paused", 64, UI.INK)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(title)
	var note := UI.label("The kitchen will wait.", 24, UI.MUTED)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(note)

	var resume := UI.button("Resume", true)
	resume.pressed.connect(func() -> void: resume_pressed.emit())
	panel.add_child(resume)
	var restart := UI.button("Restart")
	restart.pressed.connect(func() -> void: restart_pressed.emit())
	panel.add_child(restart)
	var select := UI.button("Level select")
	select.pressed.connect(func() -> void: select_pressed.emit())
	panel.add_child(select)


func open() -> void:
	_open = true
	visible = true


func close() -> void:
	_open = false
	visible = false


func is_open() -> bool:
	return _open
