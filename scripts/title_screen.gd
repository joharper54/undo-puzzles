extends Control

signal play_pressed
signal select_pressed
signal quit_pressed

const UI = preload("res://scripts/ui_factory.gd")
const Margins = preload("res://scripts/safe_margins.gd")
const ArtScript = preload("res://scripts/kitchen_art.gd")

var _world: Node2D


func _ready() -> void:
	UI.fill(self)
	_world = Node2D.new()
	add_child(_world)
	var background = load("res://scenes/backgrounds/counter_closeup.tscn").instantiate()
	_world.add_child(background)
	_deco("book", Vector2(228, 152), Vector2(340, 1560), -12)
	_deco("towel", Vector2(200, 108), Vector2(430, 1660), 18)
	_deco("mug", Vector2(128, 156), Vector2(520, 1740), 14, 0.05)
	_deco("lemon", Vector2(124, 104), Vector2(820, 1680), 26)
	_deco("kettle", Vector2(150, 156), Vector2(940, 640), 0)

	var shade := ColorRect.new()
	UI.fill(shade)
	shade.color = Color(0.12, 0.1, 0.08, 0.28)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)

	var margin := MarginContainer.new()
	UI.fill(margin)
	add_child(margin)
	Margins.bind(margin)

	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_child(center)

	var card := UI.card(760)
	center.add_child(card)
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", 14)
	card.add_child(column)

	var icons := HBoxContainer.new()
	icons.alignment = BoxContainer.ALIGNMENT_CENTER
	icons.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icons.add_theme_constant_override("separation", 8)
	column.add_child(icons)
	for kind in ["lemon", "mug", "book"]:
		var slot := Control.new()
		slot.custom_minimum_size = Vector2(140, 120)
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var art = ArtScript.new()
		art.kind = kind
		art.box = Vector2(120, 110)
		art.position = Vector2(70, 78)
		art.scale = Vector2(0.72, 0.72)
		slot.add_child(art)
		icons.add_child(slot)

	var title := UI.label("Undo", 92, UI.INK)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var puzzles := UI.label("Puzzles", 40, UI.ACCENT)
	puzzles.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(puzzles)
	var subtitle := UI.label("The mess is already made. Tap it back, in the only orders the pile allows.", 26, UI.MUTED)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(subtitle)

	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 8)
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

	resized.connect(_place_world)
	_place_world()


func _deco(kind: String, box: Vector2, at: Vector2, rot: float, intact: float = 1.0) -> void:
	var art = ArtScript.new()
	art.kind = kind
	art.box = box
	art.intact = intact
	art.position = at
	art.rotation_degrees = rot
	_world.add_child(art)


func _place_world() -> void:
	if _world == null:
		return
	_world.position = (get_viewport_rect().size - Vector2(1080, 1920)) * 0.5
