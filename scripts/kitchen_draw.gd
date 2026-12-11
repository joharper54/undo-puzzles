extends RefCounted

## Sunday Kitchen illustrations. Original vector-style drawing.
## Light comes from the upper left, matching the kitchen window.


static func paint(canvas: CanvasItem, kind: String, box: Vector2, intact: float, tint: Color, fill: float = 1.0) -> void:
	match kind:
		"book":
			_book(canvas, box)
		"towel":
			_towel(canvas, box)
		"mug":
			_mug(canvas, box, intact)
		"lemon":
			_lemon(canvas, box)
		"spatula":
			_spatula(canvas, box)
		"bowl":
			_bowl(canvas, box, intact, Color("d9856a"), Color("f6efe6"))
		"cup":
			_cup(canvas, box, intact)
		"board":
			_board(canvas, box)
		"onion":
			_onion(canvas, box)
		"foil":
			_foil(canvas, box)
		"stool":
			_stool(canvas, box)
		"mixing_bowl":
			_bowl(canvas, box, 1.0, Color("7ba3b0"), Color("f7f3ec"))
		"plate":
			_plate(canvas, box, intact, tint)
		"brush":
			_brush(canvas, box)
		"jar":
			_jar(canvas, box, tint, 0.72)
		"spoon":
			_spoon(canvas, box)
		"phone":
			_phone(canvas, box)
		"banana":
			_banana(canvas, box)
		"napkin":
			_napkin(canvas, box)
		"chair":
			_chair(canvas, box)
		"jam":
			_jar(canvas, box, Color("a32030"), fill)
		"loaf":
			_loaf(canvas, box)
		"pan":
			_pan(canvas, box)
		"kettle":
			_kettle(canvas, box)
		"fruit_bowl":
			_fruit_bowl(canvas, box)
		"canister":
			_canister(canvas, box)
		"plant":
			_plant(canvas, box)
		"soap":
			_soap(canvas, box)
		"toaster":
			_toaster(canvas, box)
		_:
			_card(canvas, Rect2(-box * 0.5, box), 16.0, Color("c4a574"))


static func oval(canvas: CanvasItem, center: Vector2, rx: float, ry: float, color: Color, n: int = 28) -> void:
	if rx < 0.4 or ry < 0.4 or color.a <= 0.004:
		return
	var pts := PackedVector2Array()
	for i in n:
		var a := TAU * float(i) / float(n)
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	canvas.draw_colored_polygon(pts, color)


static func rounded_points(rect: Rect2, radius: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var r := minf(radius, minf(rect.size.x, rect.size.y) * 0.5)
	_arc_into(pts, rect.position.x + r, rect.position.y + r, r, PI, PI * 1.5)
	_arc_into(pts, rect.end.x - r, rect.position.y + r, r, -PI * 0.5, 0.0)
	_arc_into(pts, rect.end.x - r, rect.end.y - r, r, 0.0, PI * 0.5)
	_arc_into(pts, rect.position.x + r, rect.end.y - r, r, PI * 0.5, PI)
	return pts


static func star(canvas: CanvasItem, center: Vector2, radius: float, color: Color, filled: bool) -> void:
	var pts := PackedVector2Array()
	for i in 10:
		var a := -PI * 0.5 + float(i) * TAU / 10.0
		var r := radius if i % 2 == 0 else radius * 0.46
		pts.append(center + Vector2(cos(a), sin(a)) * r)
	if filled:
		for i in 5:
			var a_out := -PI * 0.5 + float(i) * TAU / 5.0
			var left := a_out - TAU / 10.0
			var right := a_out + TAU / 10.0
			var outer := center + Vector2(cos(a_out), sin(a_out)) * radius
			var p_l := center + Vector2(cos(left), sin(left)) * radius * 0.46
			var p_r := center + Vector2(cos(right), sin(right)) * radius * 0.46
			canvas.draw_colored_polygon(PackedVector2Array([center, p_l, outer, p_r]), color)
	else:
		pts.append(pts[0])
		canvas.draw_polyline(pts, color, 5.0, true)


static func _a(color: Color, alpha: float) -> Color:
	return Color(color.r, color.g, color.b, clampf(color.a * alpha, 0.0, 1.0))


static func _arc_into(pts: PackedVector2Array, cx: float, cy: float, r: float, a0: float, a1: float) -> void:
	var steps := 6
	for i in steps + 1:
		var a := lerpf(a0, a1, float(i) / float(steps))
		pts.append(Vector2(cx + cos(a) * r, cy + sin(a) * r))


static func _fill_round(canvas: CanvasItem, rect: Rect2, radius: float, color: Color) -> void:
	if color.a <= 0.004 or rect.size.x < 1.0 or rect.size.y < 1.0:
		return
	canvas.draw_colored_polygon(rounded_points(rect, radius), color)


static func _card(canvas: CanvasItem, rect: Rect2, radius: float, color: Color, alpha: float = 1.0) -> void:
	_fill_round(canvas, Rect2(rect.position + Vector2(3, 4), rect.size), radius, _a(color.darkened(0.2), alpha))
	_fill_round(canvas, rect, radius, _a(color, alpha))
	if rect.size.x > 28.0 and rect.size.y > 18.0 and alpha > 0.2:
		var gloss := Rect2(rect.position + Vector2(8, 6), Vector2(rect.size.x * 0.38, maxf(8.0, rect.size.y * 0.2)))
		_fill_round(canvas, gloss, minf(radius, 10.0), _a(Color(1, 1, 1, 0.28), alpha))


static func _shaded_oval(canvas: CanvasItem, center: Vector2, rx: float, ry: float, color: Color, alpha: float = 1.0) -> void:
	oval(canvas, center + Vector2(rx * 0.1, ry * 0.16), rx * 0.98, ry * 0.96, _a(color.darkened(0.2), alpha))
	oval(canvas, center, rx, ry, _a(color, alpha))
	oval(canvas, center + Vector2(-rx * 0.28, -ry * 0.32), rx * 0.4, ry * 0.34, _a(Color(1, 1, 1, 0.34), alpha))


static func _spin(pts: PackedVector2Array, origin: Vector2, deg: float) -> PackedVector2Array:
	if absf(deg) < 0.05:
		return pts
	var r := deg_to_rad(deg)
	var co := cos(r)
	var si := sin(r)
	var out := PackedVector2Array()
	for p in pts:
		var d: Vector2 = p - origin
		out.append(origin + Vector2(d.x * co - d.y * si, d.x * si + d.y * co))
	return out


static func _shards(canvas: CanvasItem, specs: Array, color: Color, scatter: float) -> void:
	var wedge := PackedVector2Array([
		Vector2(-1.0, -0.15),
		Vector2(-0.15, -0.95),
		Vector2(0.95, -0.35),
		Vector2(0.72, 0.78),
		Vector2(-0.55, 0.62),
	])
	for spec in specs:
		var at: Vector2 = spec["at"] * scatter
		var scale: Vector2 = spec["scale"]
		var rot := deg_to_rad(float(spec["rot"]))
		var pts := PackedVector2Array()
		var co := cos(rot)
		var si := sin(rot)
		for p in wedge:
			var d := Vector2(p.x * scale.x, p.y * scale.y)
			pts.append(at + Vector2(d.x * co - d.y * si, d.x * si + d.y * co))
		canvas.draw_colored_polygon(pts, color)
		if pts.size() > 2:
			canvas.draw_line(pts[1], pts[2], Color(1, 1, 1, 0.35 * color.a), 2.0, true)


static func _scatter_rects(canvas: CanvasItem, specs: Array, color: Color, scatter: float) -> void:
	for spec in specs:
		var at: Vector2 = spec["at"] * scatter
		var sz: Vector2 = spec["size"]
		var rect := Rect2(at - sz * 0.5, sz)
		var pts := _spin(rounded_points(rect, float(spec.get("rad", 8.0))), at, float(spec["rot"]) * scatter)
		canvas.draw_colored_polygon(pts, color)


static func _book(canvas: CanvasItem, box: Vector2) -> void:
	var page := Rect2(-box.x * 0.46, -box.y * 0.4, box.x * 0.9, box.y * 0.82)
	_card(canvas, page, 5.0, Color("f4efe4"))
	var cover := Rect2(-box.x * 0.48, -box.y * 0.46, box.x * 0.86, box.y * 0.9)
	_card(canvas, cover, 8.0, Color("c4543a"))
	canvas.draw_rect(Rect2(cover.position.x, cover.position.y, 18, cover.size.y), Color("8e3424"))
	var label := Rect2(-box.x * 0.22, -box.y * 0.24, box.x * 0.46, box.y * 0.48)
	_fill_round(canvas, label, 5.0, Color("f7f1e6"))
	oval(canvas, label.position + label.size * 0.5, 9, 9, Color("e0b07a"))
	canvas.draw_rect(Rect2(cover.end.x - 28, cover.end.y - 8, 12, 22), Color("3e5c4e"))


static func _towel(canvas: CanvasItem, box: Vector2) -> void:
	var cloth := Rect2(-box.x * 0.48, -box.y * 0.46, box.x * 0.96, box.y * 0.92)
	_card(canvas, cloth, 8.0, Color("f6f1e8"))
	var stripe := Color("3d7f8c")
	var y := cloth.position.y + 14.0
	var band := 0
	while y < cloth.end.y - 10.0:
		if band % 2 == 0:
			canvas.draw_rect(Rect2(cloth.position.x + 10, y, cloth.size.x - 20, 7), stripe)
		y += 12.0
		band += 1
	var fold := PackedVector2Array([
		Vector2(cloth.end.x - 36, cloth.position.y),
		Vector2(cloth.end.x, cloth.position.y),
		Vector2(cloth.end.x, cloth.position.y + 28),
	])
	canvas.draw_colored_polygon(fold, Color("e7dccb"))


static func _mug(canvas: CanvasItem, box: Vector2, intact: float) -> void:
	var ceramic := Color("f7f1e8")
	var stripe := Color("e07a5f")
	var scatter := 1.0 - smoothstep(0.15, 0.82, intact)
	var whole := smoothstep(0.25, 0.95, intact)
	if scatter > 0.04:
		var col := _a(ceramic, scatter)
		_shards(canvas, [
			{"at": Vector2(-34, 10), "scale": Vector2(34, 22), "rot": -28.0},
			{"at": Vector2(18, -22), "scale": Vector2(28, 24), "rot": 18.0},
			{"at": Vector2(30, 18), "scale": Vector2(22, 16), "rot": 42.0},
			{"at": Vector2(-6, 28), "scale": Vector2(18, 12), "rot": -8.0},
		], col, scatter)
		canvas.draw_arc(Vector2(36, -4) * scatter, 18, -1.2, 1.2, 12, col, 6.0, true)
		canvas.draw_line(Vector2(-22, 4) * scatter, Vector2(8, 10) * scatter, _a(stripe, scatter), 5.0, true)
	if whole > 0.04:
		var body := Rect2(-box.x * 0.34, -box.y * 0.4, box.x * 0.66, box.y * 0.78)
		_card(canvas, body, 18.0, ceramic, whole)
		var band := Rect2(body.position.x + 4, -7, body.size.x - 6, 16)
		canvas.draw_rect(band, _a(stripe, whole))
		oval(canvas, Vector2(0, body.position.y + 2), body.size.x * 0.48, 13, _a(Color("f7f1e8"), whole))
		oval(canvas, Vector2(0, body.position.y + 4), body.size.x * 0.32, 8, _a(Color("c9b2a2"), whole))
		canvas.draw_arc(Vector2(body.end.x - 2, 4), box.y * 0.2, -1.15, 1.15, 16, _a(ceramic.darkened(0.06), whole), 8.0, true)


static func _lemon(canvas: CanvasItem, box: Vector2) -> void:
	var rx := box.x * 0.42
	var ry := box.y * 0.4
	_shaded_oval(canvas, Vector2.ZERO, rx, ry, Color("f2c83a"))
	_shaded_oval(canvas, Vector2(rx * 0.92, 0), rx * 0.16, ry * 0.18, Color("e6b423"))
	_shaded_oval(canvas, Vector2(-rx * 0.9, 0), rx * 0.14, ry * 0.16, Color("e6b423"))
	_card(canvas, Rect2(-rx * 0.95, -4, 12, 8), 3.0, Color("6e8b74"))
	for i in 7:
		var a := float(i) * 1.3
		canvas.draw_circle(Vector2(cos(a) * rx * 0.45, sin(a * 1.7) * ry * 0.35), 1.5, Color(1, 1, 1, 0.35))


static func _spatula(canvas: CanvasItem, box: Vector2) -> void:
	var handle := Rect2(-box.x * 0.48, -7, box.x * 0.62, 14)
	_card(canvas, handle, 7.0, Color("c48a56"))
	canvas.draw_circle(Vector2(handle.position.x + 12, 0), 3.5, Color("f3e6d4"))
	var head := Rect2(box.x * 0.05, -box.y * 0.42, box.x * 0.4, box.y * 0.84)
	_card(canvas, head, 16.0, Color("e07a5f"))
	for i in 3:
		var y := head.position.y + 16 + i * (head.size.y - 28) / 3.0
		canvas.draw_line(Vector2(head.position.x + 10, y), Vector2(head.end.x - 10, y), Color(1, 1, 1, 0.35), 2.0, true)


static func _bowl(canvas: CanvasItem, box: Vector2, intact: float, outside: Color, inside: Color) -> void:
	var top := box.x * 0.48
	var bot := box.x * 0.3
	var lip := -box.y * 0.18
	var foot := box.y * 0.4
	var scatter := 1.0 - smoothstep(0.2, 0.84, intact)
	var whole := smoothstep(0.28, 0.96, intact) if intact < 0.999 else 1.0
	if scatter > 0.04:
		_shards(canvas, [
			{"at": Vector2(-32, 4), "scale": Vector2(top * 0.55, box.y * 0.28), "rot": -20.0},
			{"at": Vector2(28, -6), "scale": Vector2(top * 0.48, box.y * 0.24), "rot": 24.0},
			{"at": Vector2(2, 24), "scale": Vector2(top * 0.4, box.y * 0.18), "rot": 8.0},
		], _a(outside, scatter), scatter)
	if whole > 0.04:
		var body := PackedVector2Array([
			Vector2(-top, lip), Vector2(top, lip), Vector2(bot, foot), Vector2(-bot, foot),
		])
		canvas.draw_colored_polygon(body, _a(outside.darkened(0.12), whole))
		var inner := PackedVector2Array([
			Vector2(-top * 0.82, lip + 8), Vector2(top * 0.82, lip + 8), Vector2(bot * 0.7, foot - 8), Vector2(-bot * 0.7, foot - 8),
		])
		canvas.draw_colored_polygon(inner, _a(outside, whole))
		oval(canvas, Vector2(0, lip), top, 14, _a(inside.darkened(0.08), whole))
		oval(canvas, Vector2(0, lip + 1), top * 0.72, 9, _a(inside, whole))
		oval(canvas, Vector2(-top * 0.28, lip - 2), top * 0.28, 5, _a(Color(1, 1, 1, 0.4), whole))


static func _cup(canvas: CanvasItem, box: Vector2, intact: float) -> void:
	var clay := Color("edd5c3")
	var scatter := 1.0 - smoothstep(0.15, 0.82, intact)
	var whole := smoothstep(0.25, 0.95, intact)
	if scatter > 0.04:
		_shards(canvas, [
			{"at": Vector2(-24, 8), "scale": Vector2(26, 20), "rot": -22.0},
			{"at": Vector2(20, -14), "scale": Vector2(22, 18), "rot": 16.0},
			{"at": Vector2(4, 24), "scale": Vector2(16, 12), "rot": 40.0},
		], _a(clay, scatter), scatter)
		canvas.draw_arc(Vector2(28, 2) * scatter, 14, -1.0, 1.1, 10, _a(clay, scatter), 5.0, true)
	if whole > 0.04:
		var body := Rect2(-box.x * 0.32, -box.y * 0.38, box.x * 0.62, box.y * 0.74)
		_card(canvas, body, 16.0, clay, whole)
		for i in 6:
			var px := sin(float(i) * 2.1) * body.size.x * 0.22
			var py := cos(float(i) * 1.4) * body.size.y * 0.22
			canvas.draw_circle(Vector2(px, py), 1.6, _a(Color("c4a48e"), whole))
		oval(canvas, Vector2(0, body.position.y + 2), body.size.x * 0.46, 11, _a(Color("f6efe6"), whole))
		oval(canvas, Vector2(0, body.position.y + 3), body.size.x * 0.28, 6, _a(Color("d8c2b0"), whole))
		canvas.draw_arc(Vector2(body.end.x - 2, 2), box.y * 0.16, -1.0, 1.05, 12, _a(clay.darkened(0.05), whole), 6.0, true)


static func _board(canvas: CanvasItem, box: Vector2) -> void:
	var rect := Rect2(-box.x * 0.48, -box.y * 0.42, box.x * 0.96, box.y * 0.84)
	_card(canvas, rect, 18.0, Color("e4b67e"))
	for i in 5:
		var y := rect.position.y + 18 + i * (rect.size.y - 30) / 5.0
		canvas.draw_line(Vector2(rect.position.x + 28, y), Vector2(rect.end.x - 16, y + 2), Color("c9956a"), 2.0, true)
	oval(canvas, Vector2(rect.position.x + 22, 0), 9, 9, Color("c48a56"))
	oval(canvas, Vector2(rect.position.x + 22, 0), 5, 5, Color("f3e6d4"))


static func _onion(canvas: CanvasItem, box: Vector2) -> void:
	_shaded_oval(canvas, Vector2(0, 4), box.x * 0.4, box.y * 0.4, Color("c96b86"))
	_shaded_oval(canvas, Vector2(-4, -2), box.x * 0.28, box.y * 0.3, Color("e29aaf"))
	canvas.draw_arc(Vector2(0, 6), box.x * 0.22, -1.2, 1.2, 14, Color(1, 1, 1, 0.28), 2.0, true)
	canvas.draw_arc(Vector2(-8, 8), box.x * 0.16, -1.0, 1.0, 10, Color(1, 1, 1, 0.18), 2.0, true)
	_card(canvas, Rect2(-5, -box.y * 0.48, 10, 16), 4.0, Color("7d9b76"))
	canvas.draw_line(Vector2(-6, box.y * 0.36), Vector2(-12, box.y * 0.48), Color("a68462"), 2.0, true)
	canvas.draw_line(Vector2(2, box.y * 0.38), Vector2(6, box.y * 0.48), Color("a68462"), 2.0, true)


static func _foil(canvas: CanvasItem, box: Vector2) -> void:
	var rect := Rect2(-box.x * 0.48, -box.y * 0.42, box.x * 0.96, box.y * 0.84)
	_card(canvas, rect, 8.0, Color("d5dbe0"))
	_fill_round(canvas, Rect2(rect.position.x, rect.position.y, rect.size.x, 26), 8.0, Color("2f6280"))
	var zig := PackedVector2Array()
	var x := rect.position.x + 12
	var tooth := 0
	while x < rect.end.x - 10:
		zig.append(Vector2(x, rect.end.y - (16 if tooth % 2 == 0 else 8)))
		x += 12
		tooth += 1
	if zig.size() >= 2:
		canvas.draw_polyline(zig, Color("f4f7f8"), 3.0, true)
	oval(canvas, Vector2(-10, 4), 16, 8, Color(1, 1, 1, 0.45))


static func _stool(canvas: CanvasItem, box: Vector2) -> void:
	var wood := Color("a86b42")
	var seat_y := -box.y * 0.16
	for i in 4:
		var a := 0.5 + float(i) * TAU / 4.0
		var hip := Vector2(cos(a) * box.x * 0.16, seat_y + sin(a) * 6.0)
		var foot := Vector2(cos(a) * box.x * 0.38, box.y * 0.42)
		canvas.draw_line(hip, foot, wood.darkened(0.08), 7.0, true)
	canvas.draw_line(Vector2(-box.x * 0.22, box.y * 0.12), Vector2(box.x * 0.22, box.y * 0.12), wood.darkened(0.15), 5.0, true)
	_shaded_oval(canvas, Vector2(0, seat_y), box.x * 0.4, box.y * 0.16, Color("c9844a"))


static func _plate(canvas: CanvasItem, box: Vector2, intact: float, tint: Color) -> void:
	var color := tint if tint.a > 0.5 and (tint.r + tint.g + tint.b) < 2.9 else Color("f6f1e8")
	if color.get_luminance() > 0.96:
		color = Color("f6f1e8")
	var rx := box.x * 0.46
	var ry := box.y * 0.42
	var scatter := 1.0 - smoothstep(0.18, 0.82, intact)
	var whole := smoothstep(0.3, 0.96, intact)
	if scatter > 0.04:
		_shards(canvas, [
			{"at": Vector2(-rx * 0.35, -ry * 0.05), "scale": Vector2(rx * 0.55, ry * 0.7), "rot": -18.0},
			{"at": Vector2(rx * 0.32, ry * 0.12), "scale": Vector2(rx * 0.5, ry * 0.62), "rot": 22.0},
			{"at": Vector2(-rx * 0.05, ry * 0.42), "scale": Vector2(rx * 0.42, ry * 0.5), "rot": 6.0},
			{"at": Vector2(rx * 0.08, -ry * 0.38), "scale": Vector2(rx * 0.36, ry * 0.46), "rot": -40.0},
		], _a(color, scatter), scatter)
	if whole > 0.04:
		_shaded_oval(canvas, Vector2.ZERO, rx, ry, color.darkened(0.06), whole)
		oval(canvas, Vector2.ZERO, rx * 0.72, ry * 0.7, _a(color, whole))
		oval(canvas, Vector2(-rx * 0.22, -ry * 0.2), rx * 0.22, ry * 0.16, _a(Color(1, 1, 1, 0.4), whole))


static func _brush(canvas: CanvasItem, box: Vector2) -> void:
	var handle := Rect2(-9, -box.y * 0.48, 18, box.y * 0.52)
	_card(canvas, handle, 8.0, Color("d7a15e"))
	var ferrule := Rect2(-12, handle.end.y - 4, 24, 16)
	_fill_round(canvas, ferrule, 3.0, Color("c5ccd1"))
	for i in 8:
		var x := -16 + i * 4.6
		canvas.draw_line(Vector2(x, ferrule.end.y - 2), Vector2(x + 2, box.y * 0.46), Color("3f8f6b"), 3.0, true)


static func _jar(canvas: CanvasItem, box: Vector2, tint: Color, fill: float) -> void:
	var body := Rect2(-box.x * 0.38, -box.y * 0.36, box.x * 0.76, box.y * 0.74)
	_card(canvas, body, 12.0, Color("f4f7f8"))
	var jam_h := body.size.y * clampf(fill, 0.2, 1.0) * 0.72
	var jam := Rect2(body.position.x + 7, body.end.y - 8 - jam_h, body.size.x - 14, jam_h)
	_fill_round(canvas, jam, 8.0, tint)
	var lid := Rect2(body.position.x - 4, body.position.y - 12, body.size.x + 8, 18)
	_card(canvas, lid, 5.0, Color("e0b34a"))
	var label := Rect2(body.position.x + 8, -8, body.size.x - 16, 22)
	_fill_round(canvas, label, 4.0, Color("fffaf3"))
	oval(canvas, label.position + Vector2(12, 11), 5, 5, tint)
	canvas.draw_line(Vector2(body.position.x + 8, body.position.y + 10), Vector2(body.position.x + 8, body.end.y - 12), Color(1, 1, 1, 0.55), 3.0, true)


static func _spoon(canvas: CanvasItem, box: Vector2) -> void:
	var handle := Rect2(-box.x * 0.15, -6, box.x * 0.62, 12)
	_card(canvas, handle, 6.0, Color("e6c99a"))
	_shaded_oval(canvas, Vector2(-box.x * 0.28, 0), box.x * 0.2, box.y * 0.42, Color("f0d7ae"))
	oval(canvas, Vector2(-box.x * 0.3, -2), box.x * 0.08, box.y * 0.16, Color(1, 1, 1, 0.35))


static func _phone(canvas: CanvasItem, box: Vector2) -> void:
	var body := Rect2(-box.x * 0.42, -box.y * 0.48, box.x * 0.84, box.y * 0.96)
	_card(canvas, body, 14.0, Color("1c1e22"))
	var screen := Rect2(body.position.x + 5, body.position.y + 12, body.size.x - 10, body.size.y - 22)
	_fill_round(canvas, screen, 8.0, Color("2f6f86"))
	_fill_round(canvas, Rect2(screen.position.x, screen.position.y, screen.size.x, screen.size.y * 0.42), 8.0, Color("67a9c0"))
	canvas.draw_circle(Vector2(0, body.position.y + 6), 3.0, Color("c5ccd1"))
	_fill_round(canvas, Rect2(-10, body.end.y - 12, 20, 5), 2.0, Color("3a3e44"))


static func _banana(canvas: CanvasItem, box: Vector2) -> void:
	var steps := 14
	var pts: Array[Vector2] = []
	for i in steps:
		var t := float(i) / float(steps - 1)
		var a := lerpf(0.4, 2.35, t)
		pts.append(Vector2(cos(a), sin(a)) * box.x * 0.32 + Vector2(0, box.y * 0.04))
	for i in range(steps - 1, -1, -1):
		var t := float(i) / float(steps - 1)
		var thick := lerpf(box.y * 0.2, box.y * 0.06, t)
		oval(canvas, pts[i], thick * 1.2, thick * 0.78, Color("c9852a"))
	for i in range(steps - 1, -1, -1):
		var t := float(i) / float(steps - 1)
		var thick := lerpf(box.y * 0.13, box.y * 0.035, t)
		oval(canvas, pts[i] + Vector2(-1.5, -2.0), thick, thick * 0.62, Color("f6de6a"))
	canvas.draw_circle(pts[0], 6.5, Color("6b4428"))
	_card(canvas, Rect2(pts[0].x - 4, pts[0].y - 14, 9, 14), 3.0, Color("6e8b74"))
	canvas.draw_circle(pts[pts.size() - 1], 4.5, Color("d7a23a"))


static func _napkin(canvas: CanvasItem, box: Vector2) -> void:
	var cloth := Rect2(-box.x * 0.46, -box.y * 0.42, box.x * 0.92, box.y * 0.84)
	_card(canvas, cloth, 6.0, Color("f7f1e6"))
	var fold := Rect2(cloth.position.x + 8, cloth.position.y + 8, cloth.size.x * 0.55, cloth.size.y * 0.48)
	_fill_round(canvas, fold, 5.0, Color("efe2d0"))
	canvas.draw_rect(Rect2(cloth.position.x + 6, cloth.end.y - 12, cloth.size.x - 12, 4), Color("e07a5f"))


static func _chair(canvas: CanvasItem, box: Vector2) -> void:
	var wood := Color("6b4632")
	var seat := Rect2(-box.x * 0.36, -8, box.x * 0.72, 22)
	canvas.draw_line(Vector2(-box.x * 0.28, seat.end.y), Vector2(-box.x * 0.38, box.y * 0.46), wood, 7.0, true)
	canvas.draw_line(Vector2(box.x * 0.28, seat.end.y), Vector2(box.x * 0.38, box.y * 0.46), wood, 7.0, true)
	canvas.draw_line(Vector2(-box.x * 0.22, seat.position.y), Vector2(-box.x * 0.26, box.y * 0.2), wood.darkened(0.1), 6.0, true)
	canvas.draw_line(Vector2(box.x * 0.22, seat.position.y), Vector2(box.x * 0.26, box.y * 0.2), wood.darkened(0.1), 6.0, true)
	_card(canvas, seat, 6.0, Color("f3e6d4"))
	canvas.draw_line(Vector2(-box.x * 0.26, -box.y * 0.46), Vector2(-box.x * 0.26, seat.position.y), wood, 7.0, true)
	canvas.draw_line(Vector2(box.x * 0.26, -box.y * 0.46), Vector2(box.x * 0.26, seat.position.y), wood, 7.0, true)
	_fill_round(canvas, Rect2(-box.x * 0.26, -box.y * 0.4, box.x * 0.52, 8), 3.0, wood)
	_fill_round(canvas, Rect2(-box.x * 0.26, -box.y * 0.24, box.x * 0.52, 8), 3.0, wood.lightened(0.05))


static func _loaf(canvas: CanvasItem, box: Vector2) -> void:
	_shaded_oval(canvas, Vector2(0, 6), box.x * 0.46, box.y * 0.36, Color("c4843e"))
	_shaded_oval(canvas, Vector2(0, -2), box.x * 0.4, box.y * 0.26, Color("e2b068"))
	for x in [-30, -8, 16]:
		canvas.draw_line(Vector2(x, -box.y * 0.12), Vector2(x + 10, box.y * 0.08), Color("a86432"), 2.5, true)
	for i in 5:
		canvas.draw_circle(Vector2(-20 + i * 11, 8), 1.4, Color(1, 1, 1, 0.35))


static func _pan(canvas: CanvasItem, box: Vector2) -> void:
	_shaded_oval(canvas, Vector2(-box.x * 0.12, 0), box.x * 0.32, box.y * 0.4, Color("3c4450"))
	oval(canvas, Vector2(-box.x * 0.12, -2), box.x * 0.22, box.y * 0.24, Color("2a3038"))
	oval(canvas, Vector2(-box.x * 0.2, -6), box.x * 0.08, box.y * 0.08, Color(1, 1, 1, 0.18))
	var handle := Rect2(box.x * 0.12, -7, box.x * 0.36, 14)
	_card(canvas, handle, 7.0, Color("2c3138"))
	canvas.draw_circle(Vector2(handle.position.x + 10, 0), 2.5, Color("b0b6be"))
	canvas.draw_circle(Vector2(handle.position.x + 22, 0), 2.5, Color("b0b6be"))


static func _kettle(canvas: CanvasItem, box: Vector2) -> void:
	var body := Color("2f3438")
	_shaded_oval(canvas, Vector2(6, 8), box.x * 0.32, box.y * 0.3, body)
	var spout := PackedVector2Array([
		Vector2(-8, -8), Vector2(-box.x * 0.48, -box.y * 0.22), Vector2(-box.x * 0.4, -box.y * 0.08), Vector2(4, 6),
	])
	canvas.draw_colored_polygon(spout, body)
	canvas.draw_arc(Vector2(box.x * 0.16, -6), box.y * 0.24, -0.4, 2.4, 16, body.lightened(0.08), 7.0, true)
	oval(canvas, Vector2(6, -box.y * 0.16), box.x * 0.16, 8, Color("3e454a"))
	canvas.draw_circle(Vector2(6, -box.y * 0.24), 5, Color("e0b07a"))
	oval(canvas, Vector2(-6, -4), 10, 16, Color(1, 1, 1, 0.12))


static func _fruit_bowl(canvas: CanvasItem, box: Vector2) -> void:
	_bowl(canvas, box, 1.0, Color("7d9a78"), Color("f4efe4"))
	_shaded_oval(canvas, Vector2(-18, -box.y * 0.22), 16, 14, Color("c44536"))
	canvas.draw_circle(Vector2(-18, -box.y * 0.34), 3, Color("6e8b74"))
	_shaded_oval(canvas, Vector2(16, -box.y * 0.16), 15, 14, Color("e07a3a"))
	_shaded_oval(canvas, Vector2(0, -box.y * 0.28), 12, 11, Color("6e8b74"))


static func _canister(canvas: CanvasItem, box: Vector2) -> void:
	var body := Rect2(-box.x * 0.4, -box.y * 0.32, box.x * 0.8, box.y * 0.68)
	_card(canvas, body, 10.0, Color("f7f3ec"))
	oval(canvas, Vector2(0, body.position.y), body.size.x * 0.5, 10, Color("e0b07a"))
	_card(canvas, Rect2(-box.x * 0.44, body.position.y - 16, box.x * 0.88, 18), 6.0, Color("c9956a"))
	_fill_round(canvas, Rect2(body.position.x + 6, -4, body.size.x - 12, 24), 4.0, Color("3e5c4e"))


static func _plant(canvas: CanvasItem, box: Vector2) -> void:
	var pot := Rect2(-box.x * 0.32, 4, box.x * 0.64, box.y * 0.4)
	_card(canvas, pot, 6.0, Color("c46a4a"))
	_fill_round(canvas, Rect2(pot.position.x - 4, pot.position.y - 6, pot.size.x + 8, 12), 4.0, Color("a8563c"))
	oval(canvas, Vector2(0, pot.position.y), pot.size.x * 0.4, 6, Color("5c4030"))
	var leaves := [
		{"at": Vector2(-16, -28), "rx": 14.0, "ry": 26.0, "rot": -28.0, "col": Color("3f6b45")},
		{"at": Vector2(18, -24), "rx": 13.0, "ry": 24.0, "rot": 32.0, "col": Color("4e7d52")},
		{"at": Vector2(0, -40), "rx": 12.0, "ry": 28.0, "rot": 4.0, "col": Color("6e8b74")},
		{"at": Vector2(-4, -18), "rx": 10.0, "ry": 18.0, "rot": -8.0, "col": Color("2f5a3c")},
	]
	for leaf in leaves:
		var center: Vector2 = leaf["at"]
		var pts := PackedVector2Array()
		for i in 16:
			var a := TAU * float(i) / 16.0
			pts.append(center + Vector2(cos(a) * float(leaf["rx"]), sin(a) * float(leaf["ry"])))
		canvas.draw_colored_polygon(_spin(pts, center, float(leaf["rot"])), leaf["col"])


static func _soap(canvas: CanvasItem, box: Vector2) -> void:
	var bar := Rect2(-box.x * 0.46, -box.y * 0.36, box.x * 0.92, box.y * 0.72)
	_card(canvas, bar, 16.0, Color("f2b7c6"))
	oval(canvas, Vector2.ZERO, box.x * 0.18, box.y * 0.16, Color(1, 1, 1, 0.35))
	canvas.draw_circle(Vector2(box.x * 0.28, -box.y * 0.35), 6, Color(1, 1, 1, 0.55))
	canvas.draw_circle(Vector2(box.x * 0.38, -box.y * 0.22), 4, Color(1, 1, 1, 0.4))


static func _toaster(canvas: CanvasItem, box: Vector2) -> void:
	var body := Rect2(-box.x * 0.46, -box.y * 0.32, box.x * 0.92, box.y * 0.64)
	_card(canvas, body, 12.0, Color("f7f1e8"))
	_fill_round(canvas, Rect2(body.position.x + 16, body.position.y + 10, 22, body.size.y * 0.35), 4.0, Color("2a2420"))
	_fill_round(canvas, Rect2(body.position.x + 46, body.position.y + 10, 22, body.size.y * 0.35), 4.0, Color("2a2420"))
	var lever := Rect2(body.end.x - 6, body.position.y + 8, 12, 28)
	_card(canvas, lever, 4.0, Color("c5ccd1"))
	canvas.draw_rect(Rect2(body.position.x + 8, body.end.y - 8, body.size.x - 16, 4), Color("e6d9c8"))
