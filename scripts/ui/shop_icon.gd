class_name ShopIcon
extends Control
## Ícones desenhados em código para as melhorias da loja (grade lógica de 48x48).

var kind := "boots"

const OUT := Color(0.09, 0.05, 0.12)
const GOLD := Color(1.0, 0.83, 0.35)
const GOLD_D := Color(0.72, 0.52, 0.11)
const SILVER := Color(0.82, 0.86, 0.94)
const SILVER_D := Color(0.52, 0.56, 0.68)
const BROWN := Color(0.62, 0.38, 0.22)
const BROWN_D := Color(0.38, 0.22, 0.14)


static func make(icon_kind: String, px: float) -> ShopIcon:
	var i := ShopIcon.new()
	i.kind = icon_kind
	i.custom_minimum_size = Vector2(px, px)
	i.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return i


func _draw() -> void:
	var k := minf(size.x, size.y) / 48.0
	if k <= 0.0:
		return
	draw_set_transform(Vector2((size.x - 48.0 * k) * 0.5, (size.y - 48.0 * k) * 0.5), 0.0, Vector2(k, k))
	match kind:
		"boots": _boots()
		"cape": _cape()
		"glove": _glove()
		"hourglass": _hourglass()
		"sparkle": _sparkle()
		"spoon": _spoon()
		"knife": _knife()
		"pestle": _pestle()
		"purse": _purse()
		"tea": _tea()
		"feather": _feather()
		_: draw_circle(Vector2(24, 24), 14.0, GOLD)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _poly(points: PackedVector2Array, fill: Color) -> void:
	draw_colored_polygon(points, fill)
	var closed := points.duplicate()
	closed.append(points[0])
	draw_polyline(closed, OUT, 2.0, true)


func _boots() -> void:
	# cano + pé
	_poly(PackedVector2Array([Vector2(14, 6), Vector2(27, 6), Vector2(27, 26), Vector2(40, 31), Vector2(43, 37), Vector2(43, 42), Vector2(10, 42), Vector2(10, 30)]), BROWN)
	draw_rect(Rect2(14, 6, 13, 5), GOLD)
	draw_rect(Rect2(10, 38, 33, 4), BROWN_D)
	draw_line(Vector2(14, 16), Vector2(24, 16), BROWN_D, 2.0)
	draw_line(Vector2(14, 21), Vector2(24, 21), BROWN_D, 2.0)
	# asinha mágica
	_poly(PackedVector2Array([Vector2(8, 14), Vector2(1, 10), Vector2(4, 17), Vector2(1, 22), Vector2(9, 22)]), Color(0.96, 0.96, 1.0))


func _cape() -> void:
	_poly(PackedVector2Array([Vector2(13, 7), Vector2(35, 7), Vector2(41, 24), Vector2(44, 42), Vector2(24, 37), Vector2(4, 42), Vector2(7, 24)]), Color(0.42, 0.28, 0.82))
	_poly(PackedVector2Array([Vector2(24, 12), Vector2(34, 9), Vector2(38, 24), Vector2(41, 40), Vector2(24, 36)]), Color(0.32, 0.2, 0.68))
	draw_line(Vector2(24, 14), Vector2(24, 36), Color(0.62, 0.48, 1.0), 2.0)
	draw_circle(Vector2(24, 9), 4.0, GOLD)
	draw_circle(Vector2(24, 9), 4.0, OUT, false, 1.5)


func _glove() -> void:
	var skin := Color(0.9, 0.28, 0.22)
	var skin_d := Color(0.62, 0.14, 0.14)
	var xs: Array[float] = [13.0, 18.5, 24.0, 29.5]
	var tops: Array[float] = [9.0, 6.0, 6.0, 9.0]
	for i in 4:
		var fy: float = tops[i]
		draw_rect(Rect2(xs[i], fy, 5.0, 24.0 - fy), skin)
		draw_rect(Rect2(xs[i], fy, 5.0, 24.0 - fy), OUT, false, 1.5)
	_poly(PackedVector2Array([Vector2(13, 22), Vector2(35, 22), Vector2(35, 36), Vector2(13, 36)]), skin)
	_poly(PackedVector2Array([Vector2(33, 28), Vector2(42, 20), Vector2(44, 25), Vector2(36, 34)]), skin)
	draw_rect(Rect2(12, 36, 24, 7), skin_d)
	draw_rect(Rect2(12, 36, 24, 7), OUT, false, 1.5)
	for sx: float in [18.0, 24.0, 30.0]:
		draw_circle(Vector2(sx, 29), 2.0, GOLD)


func _hourglass() -> void:
	draw_rect(Rect2(10, 5, 28, 5), GOLD)
	draw_rect(Rect2(10, 38, 28, 5), GOLD)
	draw_rect(Rect2(10, 5, 28, 5), OUT, false, 1.5)
	draw_rect(Rect2(10, 38, 28, 5), OUT, false, 1.5)
	_poly(PackedVector2Array([Vector2(14, 10), Vector2(34, 10), Vector2(26, 24), Vector2(34, 38), Vector2(14, 38), Vector2(22, 24)]), Color(0.7, 0.88, 1.0, 0.85))
	draw_colored_polygon(PackedVector2Array([Vector2(18, 13), Vector2(30, 13), Vector2(25, 21), Vector2(23, 21)]), GOLD)
	draw_colored_polygon(PackedVector2Array([Vector2(24, 25), Vector2(25, 36), Vector2(31, 36), Vector2(27, 31)]), GOLD)
	draw_colored_polygon(PackedVector2Array([Vector2(24, 25), Vector2(23, 36), Vector2(17, 36), Vector2(21, 31)]), GOLD)


func _star4(c: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 8:
		var a := -PI / 2.0 + float(i) * PI / 4.0
		var rr := r if i % 2 == 0 else r * 0.38
		pts.append(c + Vector2(cos(a), sin(a)) * rr)
	draw_colored_polygon(pts, col)


func _sparkle() -> void:
	_star4(Vector2(24, 24), 20.0, GOLD)
	_star4(Vector2(24, 24), 11.0, Color(1.0, 0.96, 0.7))
	_star4(Vector2(38, 10), 7.0, GOLD)
	_star4(Vector2(9, 38), 6.0, GOLD)


func _spoon() -> void:
	draw_line(Vector2(9, 41), Vector2(31, 19), SILVER_D, 6.0)
	draw_line(Vector2(9, 41), Vector2(31, 19), SILVER, 3.0)
	draw_circle(Vector2(35, 15), 10.0, SILVER_D)
	draw_circle(Vector2(35, 15), 8.0, SILVER)
	draw_circle(Vector2(37, 13), 3.0, Color(1, 1, 1, 0.8))
	draw_circle(Vector2(35, 15), 10.0, OUT, false, 1.5)


func _knife() -> void:
	_poly(PackedVector2Array([Vector2(7, 42), Vector2(26, 8), Vector2(34, 12), Vector2(33, 28), Vector2(12, 43)]), SILVER)
	draw_line(Vector2(9, 40), Vector2(28, 11), Color(1, 1, 1, 0.8), 2.0)
	_poly(PackedVector2Array([Vector2(26, 8), Vector2(34, 12), Vector2(41, 5), Vector2(35, 1)]), BROWN)
	draw_line(Vector2(27, 9), Vector2(33, 12), GOLD, 3.0)


func _pestle() -> void:
	_poly(PackedVector2Array([Vector2(7, 27), Vector2(41, 27), Vector2(36, 42), Vector2(12, 42)]), Color(0.55, 0.52, 0.62))
	draw_rect(Rect2(5, 23, 38, 6), Color(0.7, 0.67, 0.78))
	draw_rect(Rect2(5, 23, 38, 6), OUT, false, 1.5)
	_poly(PackedVector2Array([Vector2(27, 4), Vector2(34, 7), Vector2(26, 25), Vector2(21, 22)]), Color(0.86, 0.72, 0.5))
	draw_circle(Vector2(31, 5.5), 4.0, Color(0.86, 0.72, 0.5))
	draw_circle(Vector2(31, 5.5), 4.0, OUT, false, 1.5)
	_star4(Vector2(14, 14), 5.0, GOLD)


func _purse() -> void:
	var velvet := Color(0.55, 0.22, 0.7)
	draw_circle(Vector2(24, 30), 14.0, velvet)
	draw_circle(Vector2(24, 30), 14.0, OUT, false, 2.0)
	_poly(PackedVector2Array([Vector2(17, 20), Vector2(31, 20), Vector2(34, 8), Vector2(30, 11), Vector2(24, 7), Vector2(18, 11), Vector2(14, 8)]), velvet)
	draw_rect(Rect2(15, 18, 18, 4), GOLD)
	draw_rect(Rect2(15, 18, 18, 4), OUT, false, 1.0)
	draw_circle(Vector2(24, 32), 6.0, GOLD)
	draw_circle(Vector2(24, 32), 6.0, GOLD_D, false, 1.5)
	draw_line(Vector2(24, 29), Vector2(24, 35), GOLD_D, 2.0)


func _tea() -> void:
	draw_arc(Vector2(38, 26), 6.0, -PI / 2.0, PI / 2.0, 12, Color(0.95, 0.95, 1.0), 3.0)
	_poly(PackedVector2Array([Vector2(7, 19), Vector2(37, 19), Vector2(33, 37), Vector2(11, 37)]), Color(0.92, 0.94, 1.0))
	draw_rect(Rect2(7, 19, 30, 3), GOLD)
	draw_rect(Rect2(4, 37, 36, 4), Color(0.8, 0.84, 0.95))
	draw_rect(Rect2(4, 37, 36, 4), OUT, false, 1.5)
	draw_colored_polygon(PackedVector2Array([Vector2(9, 22), Vector2(35, 22), Vector2(34, 26), Vector2(10, 26)]), Color(0.5, 0.82, 0.6))
	_star4(Vector2(22, 31), 4.0, Color(0.55, 0.45, 0.9))
	for sx: float in [15.0, 22.0, 29.0]:
		draw_polyline(PackedVector2Array([Vector2(sx, 14), Vector2(sx + 3, 10), Vector2(sx - 1, 6), Vector2(sx + 2, 2)]), Color(1, 1, 1, 0.6), 2.0, true)


func _feather() -> void:
	_poly(PackedVector2Array([Vector2(8, 42), Vector2(10, 28), Vector2(20, 14), Vector2(34, 5), Vector2(42, 4), Vector2(38, 18), Vector2(28, 30), Vector2(14, 38)]), GOLD)
	draw_line(Vector2(8, 42), Vector2(40, 6), GOLD_D, 2.5)
	for i in 5:
		var t := 0.25 + float(i) * 0.14
		var p := Vector2(8, 42).lerp(Vector2(40, 6), t)
		draw_line(p, p + Vector2(8, 2), Color(1.0, 0.92, 0.55), 1.5)
		draw_line(p, p + Vector2(-5, -6), Color(1.0, 0.92, 0.55), 1.5)
