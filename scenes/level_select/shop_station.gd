extends Node2D
## A loja do mapa: um casebre de Hogsmeade com janelas acesas e placa dourada.
## A origem (0,0) fica no centro da base da plataforma (igual às paradas das fases).

var focused := false

var _time := 0.0
var _pulse := 0.0
var _label: Label


func _ready() -> void:
	_label = Label.new()
	_label.text = "LOJA"
	_label.size = Vector2(240, 56)
	_label.position = Vector2(-120, -292)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.add_theme_font_size_override("font_size", 40)
	_label.add_theme_constant_override("outline_size", 10)
	_label.add_theme_color_override("font_outline_color", Color(0.25, 0.1, 0.04))
	_label.add_theme_color_override("font_color", Color(1.0, 0.86, 0.4))
	add_child(_label)


func _process(delta: float) -> void:
	_time += delta
	_pulse = move_toward(_pulse, 1.0 if focused else 0.0, delta * 5.0)
	scale = Vector2.ONE * (1.0 + 0.06 * _pulse)
	_label.position.y = -292.0 + sin(_time * 2.2) * 4.0
	queue_redraw()


func _ellipse(center: Vector2, rx: float, ry: float, n: int = 40) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in n:
		var a := TAU * float(i) / float(n)
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	return pts


func _draw() -> void:
	var gold := Color(1.0, 0.82, 0.35)
	var wood := Color(0.22, 0.13, 0.11)
	var wood_l := Color(0.38, 0.23, 0.16)
	var wall := Color(0.62, 0.5, 0.44)
	var wall_d := Color(0.5, 0.4, 0.38)
	var roof := Color(0.2, 0.27, 0.42)
	var roof_d := Color(0.14, 0.19, 0.32)
	var lit := Color(1.0, 0.8, 0.4)
	var flicker := 0.85 + 0.15 * sin(_time * 7.0) * sin(_time * 3.1)

	# sombra e plataforma
	draw_colored_polygon(_ellipse(Vector2(0, 18), 122, 38), Color(0, 0, 0, 0.35))
	if _pulse > 0.0:
		draw_colored_polygon(_ellipse(Vector2(0, 4), 138, 44), Color(gold, 0.22 * _pulse))
	draw_colored_polygon(_ellipse(Vector2(0, 14), 116, 32), Color(0.12, 0.1, 0.16))
	draw_colored_polygon(_ellipse(Vector2(0, 0), 116, 32), Color(0.3, 0.24, 0.26))
	var ring := _ellipse(Vector2(0, 0), 116, 32, 48)
	ring.append(ring[0])
	draw_polyline(ring, gold, 4.0, true)

	# paredes
	draw_rect(Rect2(-92, -150, 184, 140), wall)
	draw_rect(Rect2(-92, -150, 184, 20), wall_d)
	draw_rect(Rect2(-100, -14, 200, 12), Color(0.36, 0.33, 0.38))      # soleira de pedra
	# enxaimel (vigas de madeira)
	for bx: float in [-92.0, -30.0, 30.0, 86.0]:
		draw_rect(Rect2(bx, -150, 6, 140), wood)
	draw_rect(Rect2(-92, -150, 184, 6), wood)
	draw_rect(Rect2(-92, -86, 184, 6), wood)
	draw_line(Vector2(-86, -80), Vector2(-34, -144), wood, 5.0)
	draw_line(Vector2(86, -80), Vector2(34, -144), wood, 5.0)

	# janelas acesas
	for wx: float in [-78.0, 40.0]:
		var wr := Rect2(wx, -134, 38, 40)
		draw_circle(wr.get_center(), 54.0, Color(1.0, 0.7, 0.3, 0.14 * flicker))
		draw_rect(wr, lit * Color(flicker, flicker, flicker, 1.0))
		draw_rect(wr, wood, false, 4.0)
		draw_line(Vector2(wr.position.x + 19, wr.position.y), Vector2(wr.position.x + 19, wr.end.y), wood, 3.0)
		draw_line(Vector2(wr.position.x, wr.position.y + 20), Vector2(wr.end.x, wr.position.y + 20), wood, 3.0)
		# potinhos no parapeito
		draw_circle(Vector2(wr.position.x + 9, wr.end.y - 5), 4.0, Color(1.0, 0.4, 0.6))
		draw_circle(Vector2(wr.position.x + 29, wr.end.y - 5), 4.0, Color(0.4, 1.0, 0.55))

	# porta em arco
	draw_circle(Vector2(0, -58), 40.0, Color(1.0, 0.7, 0.3, 0.12 * flicker))
	draw_rect(Rect2(-24, -76, 48, 66), wood_l)
	draw_circle(Vector2(0, -76), 24.0, wood_l)
	draw_rect(Rect2(-24, -76, 48, 66), wood, false, 3.0)
	draw_arc(Vector2(0, -76), 24.0, PI, TAU, 20, wood, 3.0)
	draw_line(Vector2(0, -100), Vector2(0, -10), wood, 3.0)
	draw_circle(Vector2(12, -42), 3.5, gold)

	# telhado com neve
	var roof_pts := PackedVector2Array([Vector2(-116, -146), Vector2(0, -236), Vector2(116, -146)])
	draw_colored_polygon(roof_pts, roof)
	draw_colored_polygon(PackedVector2Array([Vector2(-116, -146), Vector2(0, -236), Vector2(0, -150)]), roof_d)
	draw_polyline(PackedVector2Array([Vector2(-116, -146), Vector2(0, -236), Vector2(116, -146)]), wood, 5.0, true)
	var snow := Color(0.94, 0.96, 1.0)
	draw_colored_polygon(PackedVector2Array([Vector2(-46, -204), Vector2(0, -238), Vector2(46, -204), Vector2(30, -198), Vector2(14, -206), Vector2(-6, -196), Vector2(-24, -206)]), snow)
	draw_colored_polygon(PackedVector2Array([Vector2(-116, -146), Vector2(-86, -170), Vector2(-76, -160), Vector2(-96, -146)]), snow)
	draw_colored_polygon(PackedVector2Array([Vector2(116, -146), Vector2(86, -170), Vector2(76, -160), Vector2(96, -146)]), snow)

	# chaminé + fumaça
	draw_rect(Rect2(56, -230, 20, 46), Color(0.3, 0.22, 0.24))
	draw_rect(Rect2(52, -236, 28, 8), Color(0.4, 0.3, 0.3))
	for i in 4:
		var t := fmod(_time * 0.45 + float(i) * 0.25, 1.0)
		draw_circle(Vector2(66.0 + sin(_time + float(i)) * 8.0 * t, -240.0 - t * 54.0), 6.0 + 9.0 * t, Color(0.85, 0.85, 0.95, 0.4 * (1.0 - t)))

	# placa pendurada com moeda
	draw_line(Vector2(92, -118), Vector2(122, -118), wood, 4.0)
	draw_line(Vector2(114, -118), Vector2(114, -104), Color(0.5, 0.4, 0.2), 2.0)
	draw_circle(Vector2(114, -88), 17.0, wood)
	draw_circle(Vector2(114, -88), 14.0, gold)
	draw_arc(Vector2(114, -88), 14.0, 0.0, TAU, 24, Color(0.6, 0.4, 0.05), 2.0)
	draw_line(Vector2(114, -95), Vector2(114, -81), Color(0.6, 0.4, 0.05), 3.0)

	# lanterna ao lado da porta
	draw_circle(Vector2(-44, -58), 30.0, Color(1.0, 0.7, 0.3, 0.16 * flicker))
	draw_rect(Rect2(-50, -70, 12, 20), Color(1.0, 0.82, 0.4))
	draw_rect(Rect2(-50, -70, 12, 20), wood, false, 2.0)

	# seta "você está aqui"
	if _pulse > 0.0:
		var ay := -318.0 + sin(_time * 6.0) * 6.0
		draw_colored_polygon(PackedVector2Array([Vector2(-14, ay - 16), Vector2(14, ay - 16), Vector2(0, ay + 4)]), Color(1.0, 0.9, 0.5, _pulse))
