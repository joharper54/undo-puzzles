extends Control

signal level_chosen(level: Dictionary)
signal back_pressed

const UI = preload("res://scripts/ui_factory.gd")
const Margins = preload("res://scripts/safe_margins.gd")
const ArtScript = preload("res://scripts/kitchen_art.gd")

const ICONS := {
	"kitchen_01_the_mug": {"kind": "mug", "box": Vector2(120, 140)},
	"kitchen_02_the_board": {"kind": "board", "box": Vector2(200, 100)},
	"kitchen_03_the_cupboard": {"kind": "plate", "box": Vector2(160, 80), "tint": Color("f4efe6")},
	"kitchen_04_spice_run": {"kind": "jar", "box": Vector2(100, 140), "tint": Color("d24b3a")},
	"kitchen_05_breakfast": {"kind": "loaf", "box": Vector2(160, 90)},
}

var _list: VBoxContainer


func _ready() -> void:
	UI.fill(self)
	var background := ColorRect.new()
	UI.fill(background)
	background.color = Color("f4ece1")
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

	var title := UI.label("The Kitchen", 64, UI.INK)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var blurb := UI.label("Five mornings. All of them are open.", 26, UI.MUTED)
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
		var level_id := str(level.get("id", ""))
		var cleared: bool = bool(state.is_cleared(level_id))
		var text := "%d      %s" % [index, title]
		if cleared:
			text += "      Cleared"
		var button := UI.button(text)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var style: StyleBoxFlat = button.get_theme_stylebox("normal")
		if style:
			style.content_margin_left = 150
		for state_name in ["hover", "pressed", "focus"]:
			var other: StyleBoxFlat = button.get_theme_stylebox(state_name)
			if other:
				other.content_margin_left = 150
		button.pressed.connect(_choose_level.bind(level))
		var spec: Dictionary = ICONS.get(level_id, {"kind": "lemon", "box": Vector2(100, 90)})
		var art = ArtScript.new()
		art.kind = str(spec["kind"])
		art.box = spec["box"]
		art.tint = spec.get("tint", Color.WHITE)
		art.position = Vector2(78, 62)
		art.scale = Vector2(0.55, 0.55)
		button.add_child(art)
		_list.add_child(button)


func _choose_level(level: Dictionary) -> void:
	level_chosen.emit(level)


func _on_reset() -> void:
	var state := get_node_or_null("/root/GameState")
	if state:
		state.reset_progress()
	_rebuild()
