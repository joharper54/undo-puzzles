extends Node2D

const Looks = preload("res://scripts/piece_looks.gd")

const SIZES := {
	"counter": Vector2(860, 30),
	"fruit_bowl": Vector2(170, 64),
	"kettle": Vector2(120, 140),
	"toaster": Vector2(160, 108),
	"plant": Vector2(90, 120),
	"soap": Vector2(96, 52),
	"canister": Vector2(78, 120),
	"salt": Vector2(64, 88),
}

const COLORS := {
	"counter": Color("6d4c41"),
	"fruit_bowl": Color("8aa36b"),
	"kettle": Color("4e342e"),
	"toaster": Color("cfd8dc"),
	"plant": Color("2e7d32"),
	"soap": Color("f48fb1"),
	"canister": Color("90a4ae"),
	"salt": Color("efebe9"),
}

var _size := Vector2(120, 80)
var _color := Color("a89880")
var _caption := ""


func setup(prop: Dictionary) -> void:
	var prop_id := str(prop.get("id", ""))
	_caption = str(prop.get("label", prop_id))
	_size = SIZES.get(prop_id, Vector2(120, 80))
	_color = COLORS.get(prop_id, Color("a89880"))
	var pose: Dictionary = prop.get("pose", {})
	position = Vector2(float(pose.get("x", 0)), float(pose.get("y", 0)))
	rotation_degrees = float(pose.get("rot_deg", 0))
	z_as_relative = false
	z_index = int(pose.get("z", 0))
	queue_redraw()


func _draw() -> void:
	var rect := Rect2(-_size * 0.5, _size)
	draw_rect(rect, _color)
	draw_rect(rect, _color.darkened(0.35), false, 4.0)
	var font := ThemeDB.fallback_font
	if font == null:
		return
	var font_size := 22
	var text_color := Looks.text_on(_color)
	var measured := font.get_string_size(_caption, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	var baseline := Vector2(-measured.x * 0.5, font_size * 0.32)
	draw_string(font, baseline, _caption, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, text_color)
