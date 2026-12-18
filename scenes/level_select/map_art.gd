extends Node2D
## Arte procedural do mapa. Duas instâncias:
##  - animated = true  -> céu, lua e estrelas piscando (redesenha todo frame)
##  - animated = false -> cenário estático: castelo, vila, chão, trilha e árvores (desenha uma vez)

const HORIZON := 430.0
const SIL := Color(0.09, 0.06, 0.17)

var animated := false
var road_points := PackedVector2Array()
var road_half_width := 85.0

var _stars: Array = []
var _cobbles: Array = []
var _trees: Array = []
var _houses: Array = []
var _moss: Array = []
var _time := 0.0


func setup(points: PackedVector2Array, half_width: float) -> void:
	road_points = points
	road_half_width = half_width
	_generate()
	queue_redraw()


func _process(delta: float) -> void:
	if animated:
		_time += delta
		queue_redraw()


func _generate() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7

	for i in 150:
		_stars.append([Vector2(rng.randf_range(0, 1920), rng.randf_range(0, HORIZON - 50)),
			rng.randf_range(1.0, 2.6), rng.randf_range(0.0, TAU)])

	var x := -20.0
	while x < 1940.0:
		var w := rng.randf_range(70.0, 120.0)
		var h := rng.randf_range(50.0, 95.0)
		var windows: Array = []
		for k in rng.randi_range(1, 3):
			windows.append([Vector2(rng.randf_range(10.0, w - 22.0), rng.randf_range(14.0, h - 18.0)), rng.randf_range(0.0, TAU)])
		_houses.append([x, w, h, rng.randf_range(28.0, 48.0), windows])
		x += w + rng.randf_range(4.0, 26.0)

	for i in 90:
		_moss.append([Vector2(rng.randf_range(0, 1920), rng.randf_range(HORIZON + 40.0, 1080)),
			rng.randf_range(6.0, 22.0), rng.randf() < 0.5])

	var tries := 0
	while _trees.size() < 22 and tries < 600:
		tries += 1
		var p := Vector2(rng.randf_range(20, 1900), rng.randf_range(HORIZON + 90.0, 1060))
		if _distance_to_road(p) > road_half_width + 70.0:
			_trees.append(p)
	_trees.sort_custom(func(a, b): return a.y < b.y)

	for i in range(0, road_points.size(), 2):
		var p: Vector2 = road_points[i]
		var nxt: Vector2 = road_points[mini(i + 1, road_points.size() - 1)]
		var dir := (nxt - p).normalized()
		if dir == Vector2.ZERO:
			continue
		var normal := Vector2(-dir.y, dir.x)
		for k in 2:
			var off := rng.randf_range(-road_half_width + 18.0, road_half_width - 18.0)
			var shade := rng.randf_range(0.22, 0.42)
			_cobbles.append([p + normal * off, rng.randf_range(5.0, 11.0), rng.randf_range(3.0, 6.0),
				Color(shade, shade * 0.78, shade * 0.85)])


func _distance_to_road(p: Vector2) -> float:
	var best := INF
	for rp in road_points:
		best = minf(best, p.distance_to(rp))
	return best


func _ellipse(center: Vector2, rx: float, ry: float, n: int = 24) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in n:
		var a := TAU * i / n
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	return pts


func _draw() -> void:
	if animated:
		_draw_sky()
	else:
		_draw_scenery()


func _draw_sky() -> void:
	draw_polygon(
		PackedVector2Array([Vector2(0, 0), Vector2(1920, 0), Vector2(1920, HORIZON + 80), Vector2(0, HORIZON + 80)]),
		PackedColorArray([Color(0.04, 0.03, 0.13), Color(0.04, 0.03, 0.13), Color(0.32, 0.17, 0.38), Color(0.32, 0.17, 0.38)]))

	for s in _stars:
		var a := 0.5 + 0.5 * sin(_time * 2.0 + float(s[2]))
		draw_circle(s[0], s[1], Color(1.0, 1.0, 0.9, 0.3 + 0.7 * a))

	var moon := Vector2(1620, 160)
	for k in 4:
		draw_circle(moon, 70.0 + k * 26.0, Color(0.9, 0.85, 1.0, 0.045))
	draw_circle(moon, 70.0, Color(0.96, 0.94, 0.82))
	draw_circle(moon + Vector2(-22, -10), 14.0, Color(0.86, 0.84, 0.72))
	draw_circle(moon + Vector2(20, 22), 10.0, Color(0.86, 0.84, 0.72))
	draw_circle(moon + Vector2(18, -26), 7.0, Color(0.88, 0.86, 0.75))


func _draw_scenery() -> void:
	# Montanhas distantes
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, HORIZON + 40), Vector2(0, 330), Vector2(180, 380), Vector2(380, 300), Vector2(640, 380),
		Vector2(900, 320), Vector2(1180, 395), Vector2(1450, 310), Vector2(1700, 375), Vector2(1920, 330),
		Vector2(1920, HORIZON + 40)]), Color(0.13, 0.09, 0.24))

	# Castelo
	draw_colored_polygon(_ellipse(Vector2(440, HORIZON + 10), 260, 70, 32), Color(0.1, 0.08, 0.19))
	draw_rect(Rect2(380, 300, 130, 140), SIL)
	var towers := [[330.0, 36.0, 150.0], [405.0, 40.0, 215.0], [470.0, 36.0, 185.0], [540.0, 34.0, 130.0]]
	for t in towers:
		var tx: float = t[0]
		var tw: float = t[1]
		var th: float = t[2]
		var top := HORIZON + 10.0 - th
		draw_rect(Rect2(tx, top, tw, th), SIL)
		draw_colored_polygon(PackedVector2Array([Vector2(tx - 5, top), Vector2(tx + tw + 5, top), Vector2(tx + tw * 0.5, top - 54)]), SIL)
		draw_rect(Rect2(tx + tw * 0.5 - 3, top + 28, 6, 11), Color(1.0, 0.8, 0.4, 0.85))
		draw_rect(Rect2(tx + tw * 0.5 - 3, top + 62, 6, 11), Color(1.0, 0.8, 0.4, 0.6))

	# Vila (casinhas de Hogsmeade)
	for h in _houses:
		var hx: float = h[0]
		var hw: float = h[1]
		var hh: float = h[2]
		var rh: float = h[3]
		var base := HORIZON + 40.0
		var body := Color(0.13, 0.09, 0.22)
		draw_rect(Rect2(hx, base - hh, hw, hh), body)
		draw_colored_polygon(PackedVector2Array([Vector2(hx - 6, base - hh), Vector2(hx + hw + 6, base - hh), Vector2(hx + hw * 0.5, base - hh - rh)]), Color(0.08, 0.05, 0.16))
		for w in h[4]:
			var wp: Vector2 = w[0]
			draw_rect(Rect2(hx + wp.x, base - hh + wp.y, 11, 15), Color(1.0, 0.78, 0.38, 0.85))

	# Chão
	draw_polygon(
		PackedVector2Array([Vector2(0, HORIZON + 30), Vector2(1920, HORIZON + 30), Vector2(1920, 1080), Vector2(0, 1080)]),
		PackedColorArray([Color(0.11, 0.18, 0.21), Color(0.11, 0.18, 0.21), Color(0.05, 0.09, 0.13), Color(0.05, 0.09, 0.13)]))
	for m in _moss:
		var c := Color(0.16, 0.26, 0.24, 0.35) if m[2] else Color(0.04, 0.08, 0.1, 0.35)
		draw_colored_polygon(_ellipse(m[0], m[1], m[1] * 0.4, 12), c)

	# Trilha
	if road_points.size() >= 2:
		draw_polyline(road_points, Color(0.1, 0.07, 0.1), road_half_width * 2.0 + 16.0, true)
		draw_polyline(road_points, Color(0.28, 0.21, 0.25), road_half_width * 2.0, true)
		draw_polyline(road_points, Color(0.34, 0.26, 0.29), road_half_width * 2.0 - 36.0, true)
		draw_circle(road_points[0], road_half_width + 8.0, Color(0.1, 0.07, 0.1))
		draw_circle(road_points[0], road_half_width, Color(0.28, 0.21, 0.25))
		var last := road_points[road_points.size() - 1]
		draw_circle(last, road_half_width + 8.0, Color(0.1, 0.07, 0.1))
		draw_circle(last, road_half_width, Color(0.28, 0.21, 0.25))
	for c in _cobbles:
		draw_colored_polygon(_ellipse(c[0], c[1], c[2], 10), c[3])

	# Árvores
	for p in _trees:
		var s := remap(p.y, 520.0, 1060.0, 0.6, 1.3)
		draw_rect(Rect2(p.x - 6 * s, p.y - 28 * s, 12 * s, 28 * s), Color(0.16, 0.1, 0.1))
		var greens := [Color(0.06, 0.17, 0.16), Color(0.07, 0.21, 0.18), Color(0.09, 0.25, 0.2)]
		var layers := [[34.0, 20.0, 80.0], [28.0, 55.0, 110.0], [20.0, 90.0, 140.0]]
		for i in 3:
			var l: Array = layers[i]
			draw_colored_polygon(PackedVector2Array([
				Vector2(p.x - l[0] * s, p.y - l[1] * s), Vector2(p.x + l[0] * s, p.y - l[1] * s),
				Vector2(p.x, p.y - l[2] * s)]), greens[i])
