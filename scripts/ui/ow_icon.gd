class_name OWIcon
extends Control
## Ícones desenhados em código (nítidos em qualquer resolução, sem depender de emoji/fonte).

enum Kind { COIN, STAR, CLOCK, LOCK, SPARKLE }

@export var kind: Kind = Kind.COIN:
	set(value):
		kind = value
		queue_redraw()
@export var filled := true:
	set(value):
		filled = value
		queue_redraw()
@export var tint := Color.WHITE:
	set(value):
		tint = value
		queue_redraw()
## Usado pelo relógio (ponteiro dos minutos) em radianos.
var spin := 0.0:
	set(value):
		spin = value
		queue_redraw()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(32, 32)


func _draw() -> void:
	var c := size * 0.5
	var r := minf(size.x, size.y) * 0.5 - 1.0
	match kind:
		Kind.COIN:
			_draw_coin(c, r)
		Kind.STAR:
			_draw_star(c, r)
		Kind.CLOCK:
			_draw_clock(c, r)
		Kind.LOCK:
			_draw_lock(c, r)
		Kind.SPARKLE:
			_draw_sparkle(c, r)


func _draw_coin(c: Vector2, r: float) -> void:
	draw_circle(c + Vector2(0, r * 0.08), r, Color(0, 0, 0, 0.35))
	draw_circle(c, r, Color(0.62, 0.42, 0.08) * tint)
	draw_circle(c, r * 0.88, Color(1.0, 0.83, 0.3) * tint)
	draw_arc(c, r * 0.62, 0.0, TAU, 28, Color(0.8, 0.58, 0.12) * tint, maxf(r * 0.1, 1.0), true)
	draw_arc(c, r * 0.72, PI * 1.05, PI * 1.6, 12, Color(1, 1, 0.85, 0.85), maxf(r * 0.12, 1.0), true)
	var d := r * 0.26
	draw_colored_polygon(PackedVector2Array([c + Vector2(0, -d), c + Vector2(d, 0), c + Vector2(0, d), c + Vector2(-d, 0)]), Color(0.8, 0.58, 0.12) * tint)


func _star_points(c: Vector2, ro: float, ri: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 10:
		var a := -PI * 0.5 + i * PI / 5.0
		var rad := ro if i % 2 == 0 else ri
		pts.append(c + Vector2(cos(a), sin(a)) * rad)
	return pts


func _draw_star(c: Vector2, r: float) -> void:
	var pts := _star_points(c, r, r * 0.45)
	var shadow := PackedVector2Array()
	for p in pts:
		shadow.append(p + Vector2(0, r * 0.07))
	draw_colored_polygon(shadow, Color(0, 0, 0, 0.35))
	var closed := pts.duplicate()
	closed.append(pts[0])
	if filled:
		draw_colored_polygon(pts, Color(1.0, 0.83, 0.3) * tint)
		draw_polyline(closed, Color(0.72, 0.5, 0.08) * tint, maxf(r * 0.1, 1.5), true)
		draw_colored_polygon(_star_points(c + Vector2(0, -r * 0.05), r * 0.5, r * 0.22), Color(1, 1, 0.85, 0.5))
	else:
		draw_colored_polygon(pts, Color(0.16, 0.11, 0.26))
		draw_polyline(closed, Color(0.38, 0.3, 0.52), maxf(r * 0.1, 1.5), true)


func _draw_clock(c: Vector2, r: float) -> void:
	draw_circle(c, r, Color(0.95, 0.9, 1.0) * tint)
	draw_circle(c, r * 0.82, Color(0.12, 0.07, 0.22))
	for i in 4:
		var a := i * PI * 0.5
		draw_line(c + Vector2(cos(a), sin(a)) * r * 0.62, c + Vector2(cos(a), sin(a)) * r * 0.74, Color(0.8, 0.7, 1.0), maxf(r * 0.08, 1.0))
	draw_line(c, c + Vector2(cos(spin - PI * 0.5), sin(spin - PI * 0.5)) * r * 0.62, Color(1.0, 0.83, 0.3), maxf(r * 0.1, 1.5), true)
	draw_line(c, c + Vector2(r * 0.34, r * 0.1), Color(0.95, 0.9, 1.0), maxf(r * 0.12, 1.5), true)
	draw_circle(c, r * 0.09, Color(1.0, 0.83, 0.3))


func _draw_lock(c: Vector2, r: float) -> void:
	var col := Color(0.62, 0.58, 0.72) * tint
	draw_arc(c + Vector2(0, -r * 0.1), r * 0.42, PI, TAU, 16, col, maxf(r * 0.16, 2.0), true)
	var body := Rect2(c + Vector2(-r * 0.62, -r * 0.1), Vector2(r * 1.24, r * 0.95))
	draw_rect(body, col)
	draw_rect(body, Color(0.2, 0.16, 0.3), false, maxf(r * 0.08, 1.0))
	draw_circle(c + Vector2(0, r * 0.3), r * 0.14, Color(0.2, 0.16, 0.3))


func _draw_sparkle(c: Vector2, r: float) -> void:
	var pts := PackedVector2Array()
	for i in 8:
		var a := i * PI * 0.25
		var rad := r if i % 2 == 0 else r * 0.2
		pts.append(c + Vector2(cos(a), sin(a)) * rad)
	draw_colored_polygon(pts, tint)
