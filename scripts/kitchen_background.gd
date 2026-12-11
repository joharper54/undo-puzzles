extends Node2D

@export var style: String = "counter"

const PLASTER := Color("f4ece3")
const PLASTER_SHADOW := Color("e7d9cb")
const OAK := Color("e4b67e")
const OAK_DEEP := Color("c9956a")
const LIP := Color("a86b42")
const CABINET := Color("3e5c4e")
const CABINET_DOOR := Color("4c705f")
const FLOOR_A := Color("e7c4a6")


func _ready() -> void:
	z_index = 0
	queue_redraw()


func _draw() -> void:
	var tiles := Color("d5e3d4")
	var tiles_alt := Color("c9d9c8")
	if style == "board":
		tiles = Color("f0d2c4")
		tiles_alt = Color("e7c4b4")
	elif style == "sink":
		tiles = Color("d5e0e4")
		tiles_alt = Color("c5d4da")
	elif style == "breakfast":
		tiles = Color("f3e6c8")
		tiles_alt = Color("ead9b4")

	draw_rect(Rect2(0, 0, 1080, 1920), FLOOR_A)
	_floor()
	draw_rect(Rect2(0, 0, 1080, 430), PLASTER)
	draw_rect(Rect2(0, 0, 1080, 36), PLASTER_SHADOW)
	if style != "cupboard":
		_window(Rect2(78, 58, 390, 300))
	else:
		_window(Rect2(860, 70, 180, 200))
	_tiles(tiles, tiles_alt)
	_counter()
	_cabinets()
	if style != "cupboard":
		_light_shaft()
		_peg_rail(80 if style == "sink" else 700)
	if style == "breakfast":
		_clock(Vector2(780, 150))
		_hook(Vector2(280, 430))
	if style == "board":
		_rail_utensils()
	if style == "sink":
		_sink()
	if style == "cupboard":
		_pantry()
	_floor_glow()


func _floor() -> void:
	var plank_w := 150.0
	var plank_h := 38.0
	var y := 1006.0
	var row := 0
	while y < 1920.0:
		var x := -20.0 if row % 2 == 0 else plank_w * 0.5 - 20.0
		var col := 0
		while x < 1100.0:
			var shade := FLOOR_A if (col + row) % 2 == 0 else Color("e0b894")
			draw_rect(Rect2(x + 2, y + 2, plank_w - 5, plank_h - 4), shade)
			x += plank_w
			col += 1
		y += plank_h
		row += 1


func _window(frame: Rect2) -> void:
	_round(frame, 10, Color("f7f3ec"))
	var glass := Rect2(frame.position + Vector2(12, 12), frame.size - Vector2(24, 24))
	_round(glass, 6, Color("f6d7a2"))
	draw_rect(Rect2(glass.position.x + glass.size.x * 0.5 - 5, glass.position.y, 10, glass.size.y), Color("f7f3ec"))
	draw_rect(Rect2(glass.position.x, glass.position.y + glass.size.y * 0.48, glass.size.x, 10), Color("f7f3ec"))
	var hill_y := glass.end.y - 28
	_oval(Vector2(glass.position.x + glass.size.x * 0.35, hill_y), glass.size.x * 0.28, 22, Color("c5d6b8"))
	_oval(Vector2(glass.position.x + glass.size.x * 0.68, hill_y + 6), glass.size.x * 0.22, 16, Color("b7cbae"))
	# Sill succulent.
	_round(Rect2(frame.position.x + 28, frame.end.y - 8, 36, 16), 4, Color("c46a4a"))
	_oval(Vector2(frame.position.x + 46, frame.end.y - 16), 10, 14, Color("6e8b74"))


func _tiles(base: Color, alt: Color) -> void:
	var tw := 86.0
	var th := 42.0
	var y := 430.0
	for row in 3:
		var x := 8.0
		for col in 13:
			var color := base if (row + col) % 2 == 0 else alt
			_round(Rect2(x, y, tw - 8, th - 8), 5, color)
			x += tw
		y += th


func _counter() -> void:
	draw_rect(Rect2(0, 552, 1080, 18), Color("f0d2a6"))
	draw_rect(Rect2(0, 570, 1080, 120), OAK)
	for i in 8:
		draw_line(Vector2(0, 590 + i * 12), Vector2(1080, 594 + i * 12), Color(1, 1, 1, 0.05), 2.0)
	draw_rect(Rect2(0, 690, 1080, 22), LIP)


func _cabinets() -> void:
	draw_rect(Rect2(0, 712, 1080, 270), CABINET)
	for i in 3:
		var x := 28.0 + float(i) * 350.0
		_round(Rect2(x, 736, 314, 210), 12, CABINET_DOOR)
		draw_line(Vector2(x + 18, 760), Vector2(x + 296, 760), Color(1, 1, 1, 0.06), 8.0)
		_oval(Vector2(x + 157, 860), 9, 9, Color("e0b07a"))
	draw_rect(Rect2(0, 982, 1080, 16), Color("f6f0e6"))
	draw_rect(Rect2(0, 998, 1080, 14), Color(0.15, 0.08, 0.05, 0.08))


func _light_shaft() -> void:
	draw_colored_polygon(PackedVector2Array([
		Vector2(90, 70),
		Vector2(450, 70),
		Vector2(820, 1560),
		Vector2(220, 1560),
	]), Color(1, 0.94, 0.78, 0.11))


func _peg_rail(x0: float) -> void:
	draw_rect(Rect2(x0, 392, 250, 8), Color("a86b42"))
	for i in 3:
		var x := x0 + 36.0 + float(i) * 80.0
		draw_rect(Rect2(x - 3, 386, 6, 22), Color("e0b07a"))
		_oval(Vector2(x, 408), 7, 7, Color("8d5a3b"))


func _clock(center: Vector2) -> void:
	_oval(center, 34, 34, Color("f7f3ec"))
	_oval(center, 28, 28, Color("fffaf3"))
	draw_circle(center, 3, Color("e07a5f"))
	draw_line(center, center + Vector2(0, -16), Color("2a2420"), 3.0, true)
	draw_line(center, center + Vector2(10, 8), Color("2a2420"), 3.0, true)


func _hook(at: Vector2) -> void:
	draw_line(at, at + Vector2(0, 28), Color("c5ccd1"), 4.0, true)
	draw_arc(at + Vector2(0, 28), 10, 0.2, PI - 0.2, 10, Color("c5ccd1"), 4.0, true)


func _rail_utensils() -> void:
	draw_rect(Rect2(760, 250, 220, 10), Color("2a2420"))
	for i in 4:
		var x := 790.0 + float(i) * 46.0
		draw_line(Vector2(x, 250), Vector2(x, 250 - 36 - float(i % 2) * 10), Color("d7dce0"), 4.0, true)


func _sink() -> void:
	_round(Rect2(690, 590, 360, 680), 18, Color("d5dee2"))
	_round(Rect2(714, 630, 312, 590), 16, Color("8ea0a6"))
	_round(Rect2(734, 660, 272, 520), 12, Color("7d9198"))
	_oval(Vector2(870, 1120), 80, 18, Color(0, 0, 0, 0.16))
	_oval(Vector2(870, 1140), 16, 8, Color("5e7076"))
	draw_rect(Rect2(980, 500, 14, 100), Color("f4f1ea"))
	draw_rect(Rect2(968, 492, 78, 14), Color("f4f1ea"))
	draw_circle(Vector2(1036, 530), 8, Color("e7e2da"))


func _pantry() -> void:
	var shell := Rect2(230, 150, 620, 900)
	_round(shell, 12, Color("355446"))
	_round(Rect2(268, 188, 544, 820), 6, Color("24382e"))
	for shelf_y in [430, 792, 960]:
		draw_rect(Rect2(268, shelf_y, 544, 16), Color("e0b07a"))
		draw_rect(Rect2(268, shelf_y + 16, 544, 6), Color(0, 0, 0, 0.18))
	# Open doors, hinged at the carcass edges, leaving the shelves readable.
	var left := PackedVector2Array([
		Vector2(268, 188),
		Vector2(168, 220),
		Vector2(156, 1000),
		Vector2(268, 1040),
	])
	draw_colored_polygon(left, Color("4e725f"))
	draw_line(Vector2(190, 250), Vector2(180, 960), Color(1, 1, 1, 0.08), 10.0)
	_oval(Vector2(200, 620), 8, 8, Color("e0b07a"))
	var right := PackedVector2Array([
		Vector2(812, 188),
		Vector2(912, 230),
		Vector2(924, 990),
		Vector2(812, 1040),
	])
	draw_colored_polygon(right, Color("46705c"))
	_oval(Vector2(880, 620), 8, 8, Color("e0b07a"))
	draw_rect(Rect2(300, 150, 480, 18), Color("2c4538"))


func _floor_glow() -> void:
	_oval(Vector2(540, 1460), 420, 180, Color(1, 0.93, 0.8, 0.14))
	draw_rect(Rect2(0, 0, 40, 1920), Color(0.2, 0.1, 0.05, 0.04))
	draw_rect(Rect2(1040, 0, 40, 1920), Color(0.2, 0.1, 0.05, 0.04))
	draw_rect(Rect2(0, 1800, 1080, 120), Color(0.25, 0.12, 0.06, 0.06))


func _round(rect: Rect2, radius: float, color: Color) -> void:
	draw_colored_polygon(_round_pts(rect, radius), color)


func _round_pts(rect: Rect2, radius: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var r := minf(radius, minf(rect.size.x, rect.size.y) * 0.5)
	_corner(pts, rect.position.x + r, rect.position.y + r, r, PI, PI * 1.5)
	_corner(pts, rect.end.x - r, rect.position.y + r, r, -PI * 0.5, 0.0)
	_corner(pts, rect.end.x - r, rect.end.y - r, r, 0.0, PI * 0.5)
	_corner(pts, rect.position.x + r, rect.end.y - r, r, PI * 0.5, PI)
	return pts


func _corner(pts: PackedVector2Array, cx: float, cy: float, r: float, a0: float, a1: float) -> void:
	for i in 5:
		var a := lerpf(a0, a1, float(i) / 4.0)
		pts.append(Vector2(cx + cos(a) * r, cy + sin(a) * r))


func _oval(center: Vector2, rx: float, ry: float, color: Color) -> void:
	var pts := PackedVector2Array()
	for i in 24:
		var a := TAU * float(i) / 24.0
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts, color)
