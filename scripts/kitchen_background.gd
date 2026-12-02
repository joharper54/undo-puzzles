extends Node2D

@export var style: String = "counter"

const WALL := Color("f3eadf")
const SPLASH := Color("d5e4dc")
const COUNTER := Color("8d6e63")
const EDGE := Color("5d4037")
const CABINET := Color("6d4c41")
const FLOOR := Color("e6d3b3")
const GROUT := Color(0.25, 0.16, 0.1, 0.08)


func _ready() -> void:
	z_index = 0
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(0, 0, 1080, 1920), FLOOR)
	draw_rect(Rect2(0, 0, 1080, 460), WALL)
	draw_rect(Rect2(0, 460, 1080, 100), SPLASH)
	draw_rect(Rect2(0, 548, 1080, 210), COUNTER)
	draw_rect(Rect2(0, 736, 1080, 26), EDGE)
	draw_rect(Rect2(0, 762, 1080, 150), CABINET)
	for i in 8:
		var y := 980 + i * 120
		draw_line(Vector2(0, y), Vector2(1080, y), GROUT, 3.0)
	match style:
		"cupboard":
			_draw_cupboard()
		"sink":
			_draw_sink()
		"breakfast":
			_draw_breakfast()
		_:
			pass


func _draw_cupboard() -> void:
	draw_rect(Rect2(230, 160, 620, 820), Color("78909c"))
	draw_rect(Rect2(270, 210, 540, 700), Color("455a64"))
	draw_rect(Rect2(270, 430, 540, 16), Color("cfd8dc"))
	draw_rect(Rect2(270, 690, 540, 18), Color("b0bec5"))
	draw_rect(Rect2(270, 900, 540, 16), Color("90a4ae"))
	draw_rect(Rect2(40, 230, 170, 700), Color("90a4ae"))
	draw_rect(Rect2(870, 250, 170, 680), Color("90a4ae"))
	draw_rect(Rect2(300, 150, 480, 28), Color("546e7a"))


func _draw_sink() -> void:
	draw_rect(Rect2(640, 560, 400, 620), Color("90a4ae"))
	draw_rect(Rect2(668, 600, 344, 540), Color("546e7a"))
	draw_rect(Rect2(820, 500, 22, 80), Color("eceff1"))
	draw_rect(Rect2(790, 492, 90, 16), Color("eceff1"))


func _draw_breakfast() -> void:
	draw_rect(Rect2(280, 860, 320, 36), Color("424242"))
	draw_circle(Vector2(360, 878), 22, Color("616161"))
	draw_circle(Vector2(500, 878), 22, Color("616161"))
	draw_rect(Rect2(80, 500, 14, 180), Color("8d6e63"))
	draw_rect(Rect2(80, 500, 70, 14), Color("8d6e63"))
