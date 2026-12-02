extends Control

signal replay_clip_pressed
signal share_pressed
signal next_pressed
signal replay_level_pressed

const UI = preload("res://scripts/ui_factory.gd")

var _stars: Label
var _heading: Label
var _detail: Label
var _next: Button


func _ready() -> void:
	visible = false
	UI.fill(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var dim := UI.dimmer()
	add_child(dim)

	var center := CenterContainer.new()
	UI.fill(center)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	var panel := VBoxContainer.new()
	panel.custom_minimum_size = Vector2(760, 0)
	panel.add_theme_constant_override("separation", 14)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(panel)

	_stars = UI.label("★★★", 72, Color("f2c14e"))
	_stars.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(_stars)

	_heading = UI.label("Kitchen restored", 48, UI.CREAM)
	_heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(_heading)

	_detail = UI.label("", 28, Color("f3eadf"))
	_detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(_detail)

	var clip := UI.button("Replay clip", true)
	clip.pressed.connect(func() -> void: replay_clip_pressed.emit())
	panel.add_child(clip)

	var share := UI.button("Share")
	share.pressed.connect(func() -> void: share_pressed.emit())
	panel.add_child(share)

	var note := UI.label("Share replays the clip. No system share sheet in this prototype.", 22, Color("d9cfc2"))
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(note)

	_next = UI.button("Next")
	_next.pressed.connect(func() -> void: next_pressed.emit())
	panel.add_child(_next)

	var again := UI.button("Replay level")
	again.pressed.connect(func() -> void: replay_level_pressed.emit())
	panel.add_child(again)


func present(stars: int, level_title: String, detail: String, next_text: String) -> void:
	var glyphs := ""
	for i in 3:
		glyphs += "★" if i < stars else "☆"
	_stars.text = glyphs
	_heading.text = level_title
	_detail.text = detail
	_next.text = next_text
	visible = true


func hide_panel() -> void:
	visible = false


func is_presented() -> bool:
	return visible
