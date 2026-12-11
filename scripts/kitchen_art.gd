extends Node2D

const Draw = preload("res://scripts/kitchen_draw.gd")

var kind := ""
var box := Vector2(120, 120)
var tint := Color.WHITE
var show_shadow := true
var intact := 1.0:
	set(value):
		intact = value
		queue_redraw()
var fill := 1.0:
	set(value):
		fill = value
		queue_redraw()


func _draw() -> void:
	if kind == "" or kind == "none":
		return
	if show_shadow:
		Draw.oval(self, Vector2(4, box.y * 0.42), box.x * 0.32, maxf(7.0, box.y * 0.08), Color(0.25, 0.14, 0.08, 0.18))
	Draw.paint(self, kind, box, intact, tint, fill)
