extends Node2D

var warm := true
var _age := 0.0
var _life := 0.5
var _bits: Array = []


func _ready() -> void:
	z_as_relative = false
	z_index = 220
	var count := 16 if warm else 9
	_life = 0.52 if warm else 0.4
	var palette: Array[Color] = []
	if warm:
		palette = [Color("fff6d4"), Color("f2c14e"), Color("fffaf3"), Color("e07a5f")]
	else:
		palette = [Color("efe4d4"), Color("d9cfc2"), Color("f7f1e8")]
	for i in count:
		_bits.append({
			"ang": TAU * float(i) / float(count) + randf_range(-0.2, 0.2),
			"spd": randf_range(110.0, 340.0) if warm else randf_range(40.0, 140.0),
			"rad": randf_range(3.5, 8.0) if warm else randf_range(2.5, 6.0),
			"col": palette[i % palette.size()],
			"star": warm and i % 3 == 0,
		})


func _process(delta: float) -> void:
	_age += delta
	queue_redraw()
	if _age >= _life:
		queue_free()


func _draw() -> void:
	var u := clampf(_age / _life, 0.0, 1.0)
	var alpha := (1.0 - u) * (1.0 - u)
	for bit in _bits:
		var dir := Vector2(cos(bit["ang"]), sin(bit["ang"]))
		var at: Vector2 = dir * float(bit["spd"]) * _age
		if not warm:
			at.y += 220.0 * _age * _age
		var color: Color = bit["col"]
		color.a = alpha
		var radius := float(bit["rad"]) * (1.0 - u * 0.45)
		if bit["star"]:
			draw_line(at + Vector2(-radius, 0), at + Vector2(radius, 0), color, 2.2, true)
			draw_line(at + Vector2(0, -radius), at + Vector2(0, radius), color, 2.2, true)
		else:
			draw_circle(at, radius, color)
