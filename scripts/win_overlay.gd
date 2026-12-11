extends Control

signal replay_clip_pressed
signal share_pressed
signal next_pressed
signal replay_level_pressed

const UI = preload("res://scripts/ui_factory.gd")

var _stars: Array = []
var _heading: Label
var _detail: Label
var _next: Button
var _card: PanelContainer


func _ready() -> void:
	visible = false
	UI.fill(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(UI.dimmer())

	var center := CenterContainer.new()
	UI.fill(center)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 8)
	center.add_child(column)

	_card = UI.card(800)
	column.add_child(_card)
	var panel := VBoxContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_constant_override("separation", 12)
	_card.add_child(panel)

	var star_row := HBoxContainer.new()
	star_row.alignment = BoxContainer.ALIGNMENT_CENTER
	star_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	star_row.add_theme_constant_override("separation", 4)
	panel.add_child(star_row)
	for i in 3:
		var star := StarGlyph.new()
		star_row.add_child(star)
		_stars.append(star)

	var kicker := UI.label("Kitchen restored", 26, UI.ACCENT)
	kicker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(kicker)

	_heading = UI.label("", 52, UI.INK)
	_heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(_heading)

	_detail = UI.label("", 26, UI.MUTED)
	_detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(_detail)

	var clip := UI.button("Replay clip", true)
	clip.pressed.connect(func() -> void: replay_clip_pressed.emit())
	panel.add_child(clip)

	var share := UI.button("Share")
	share.pressed.connect(func() -> void: share_pressed.emit())
	panel.add_child(share)

	var note := UI.label("Share plays the clip again.", 20, UI.MUTED)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(note)

	_next = UI.button("Next")
	_next.pressed.connect(func() -> void: next_pressed.emit())
	panel.add_child(_next)

	var again := UI.button("Replay level")
	again.pressed.connect(func() -> void: replay_level_pressed.emit())
	panel.add_child(again)


func present(stars: int, level_title: String, detail: String, next_text: String) -> void:
	_heading.text = level_title
	_detail.text = detail
	_next.text = next_text
	visible = true
	for i in _stars.size():
		var star: StarGlyph = _stars[i]
		star.filled = i < stars
		star.pivot_offset = Vector2(52, 52)
		star.scale = Vector2(0.15, 0.15)
		star.queue_redraw()
		var tw := create_tween()
		tw.tween_interval(0.12 + 0.12 * i)
		tw.tween_property(star, "scale", Vector2.ONE, 0.38).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_card.pivot_offset = Vector2(400, 220)
	_card.scale = Vector2(0.92, 0.92)
	_card.modulate.a = 0.0
	var card_tw := create_tween()
	card_tw.tween_property(_card, "modulate:a", 1.0, 0.2)
	card_tw.parallel().tween_property(_card, "scale", Vector2.ONE, 0.36).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func hide_panel() -> void:
	visible = false


func is_presented() -> bool:
	return visible


class StarGlyph extends Control:
	const Stars = preload("res://scripts/kitchen_draw.gd")
	var filled := false

	func _init() -> void:
		custom_minimum_size = Vector2(104, 104)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		Stars.star(self, Vector2(52, 52), 36, Color("f2c14e"), filled)
