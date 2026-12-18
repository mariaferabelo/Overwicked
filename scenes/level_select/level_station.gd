extends Node2D
## Uma "parada" do mapa: plataforma de pedra com um caldeirão, número da fase e estrelas.
## A origem (0,0) fica no centro da base da plataforma.

var level_number := 1
var unlocked := false
var stars := 0
var focused := false

var _time := 0.0
var _pulse := 0.0
var _shake := 0.0
var _badge_label: Label
var _stars_label: Label


func _ready() -> void:
	_time = level_number * 0.7
	_badge_label = _make_label(44, Vector2(80, 60))
	_stars_label = _make_label(36, Vector2(180, 44))
	_stars_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	_refresh_labels()


func refresh(is_unlocked: bool, earned_stars: int) -> void:
	unlocked = is_unlocked
	stars = earned_stars
	if _badge_label != null:
		_refresh_labels()


func shake() -> void:
	var tw := create_tween()
	tw.tween_property(self, "_shake", 12.0, 0.05)
	tw.tween_property(self, "_shake", -12.0, 0.08)
	tw.tween_property(self, "_shake", 7.0, 0.06)
	tw.tween_property(self, "_shake", 0.0, 0.06)


func _process(delta: float) -> void:
	_time += delta
	_pulse = move_toward(_pulse, 1.0 if focused else 0.0, delta * 5.0)
	scale = Vector2.ONE * (1.0 + 0.1 * _pulse)

	var bob := sin(_time * 2.2) * 5.0
	_badge_label.position = Vector2(-40.0 + _shake, -190.0 + bob)
	_stars_label.position = Vector2(-90.0 + _shake, 40.0)
	queue_redraw()


func _make_label(font_size: int, label_size: Vector2) -> Label:
	var label := Label.new()
	label.size = label_size
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_constant_override("outline_size", 8)
	label.add_theme_color_override("font_outline_color", Color(0.1, 0.04, 0.2))
	add_child(label)
	return label


func _refresh_labels() -> void:
	_badge_label.text = str(level_number)
	_badge_label.modulate = Color.WHITE if unlocked else Color(0.7, 0.7, 0.75)
	_stars_label.text = ("★".repeat(stars) + "☆".repeat(3 - stars)) if unlocked else ""


func _ellipse(center: Vector2, rx: float, ry: float, n: int = 40) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in n:
		var a := TAU * i / n
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	return pts


func _ellipse_closed(center: Vector2, rx: float, ry: float) -> PackedVector2Array:
	var pts := _ellipse(center, rx, ry, 48)
	pts.append(pts[0])
	return pts


func _draw() -> void:
	draw_set_transform(Vector2(_shake, 0.0), 0.0, Vector2.ONE)

	var accent := Color(0.75, 0.45, 1.0)
	if not unlocked:
		accent = Color(0.35, 0.35, 0.45)
	elif stars > 0:
		accent = Color(1.0, 0.82, 0.35)

	# Sombra e brilho de foco
	draw_colored_polygon(_ellipse(Vector2(0, 18), 114, 38), Color(0, 0, 0, 0.35))
	if _pulse > 0.0:
		draw_colored_polygon(_ellipse(Vector2(0, 4), 125, 44), Color(accent, 0.22 * _pulse))

	# Plataforma
	draw_colored_polygon(_ellipse(Vector2(0, 14), 100, 32), Color(0.12, 0.1, 0.16))
	draw_colored_polygon(_ellipse(Vector2(0, 0), 100, 32),
		Color(0.27, 0.24, 0.32) if unlocked else Color(0.2, 0.2, 0.24))
	draw_polyline(_ellipse_closed(Vector2(0, 0), 100, 32), accent, 4.0, true)

	# Runas girando
	if unlocked:
		for i in 8:
			var a := _time * 0.8 + i * TAU / 8.0
			var p := Vector2(cos(a) * 80.0, sin(a) * 25.0)
			draw_circle(p, 3.5, Color(accent, 0.5 + 0.5 * sin(_time * 3.0 + i)))

	# Caldeirão
	var iron := Color(0.1, 0.1, 0.13) if unlocked else Color(0.14, 0.14, 0.17)
	var rim := Color(0.24, 0.24, 0.3)
	for lx in [-30.0, 30.0]:
		draw_colored_polygon(PackedVector2Array([Vector2(lx - 8, -10), Vector2(lx + 8, -10), Vector2(lx + signf(lx) * 12, 8)]), iron)
	draw_arc(Vector2(-50, -64), 10, 0.0, TAU, 14, rim, 4.0)
	draw_arc(Vector2(50, -64), 10, 0.0, TAU, 14, rim, 4.0)
	draw_circle(Vector2(0, -48), 48, iron)
	draw_arc(Vector2(0, -48), 40, deg_to_rad(200), deg_to_rad(265), 12, Color(1, 1, 1, 0.14), 4.0)
	draw_colored_polygon(_ellipse(Vector2(0, -86), 52, 14), rim)
	var liquid := Color(0.3, 0.95, 0.3).lightened(0.15 * sin(_time * 3.0)) if unlocked else Color(0.17, 0.2, 0.2)
	draw_colored_polygon(_ellipse(Vector2(0, -86), 43, 9), liquid)

	if unlocked:
		for k in 3:
			draw_circle(Vector2(0, -92), 42.0 + k * 18.0, Color(0.4, 1.0, 0.35, (0.05 + 0.08 * _pulse) * (1.0 - k * 0.3)))
		for i in 4:
			var t := fmod(_time * 0.9 + i * 0.27, 1.0)
			draw_circle(Vector2(-22.0 + i * 15.0, -86.0 - t * 38.0), 3.0 + 3.0 * (1.0 - t), Color(0.7, 1.0, 0.6, 0.9 * (1.0 - t)))
	else:
		# Cadeado
		var gold := Color(0.78, 0.7, 0.5)
		draw_arc(Vector2(0, -56), 13, PI, TAU, 16, gold, 6.0)
		draw_rect(Rect2(-20, -56, 40, 32), gold)
		draw_rect(Rect2(-20, -56, 40, 32), Color(0.3, 0.25, 0.15), false, 2.0)
		draw_circle(Vector2(0, -44), 4.5, Color(0.2, 0.15, 0.1))
		draw_rect(Rect2(-2, -44, 4, 10), Color(0.2, 0.15, 0.1))

	# Medalhão com o número (o Label fica por cima)
	var bob := sin(_time * 2.2) * 5.0
	var badge := Vector2(_shake * 0.0, -160.0 + bob)
	draw_circle(badge, 37, Color(0.07, 0.04, 0.12))
	draw_circle(badge, 32, accent.darkened(0.35))
	draw_arc(badge, 32, 0.0, TAU, 32, accent, 3.0)

	# Seta "você está aqui" quando o Snape está perto
	if _pulse > 0.0:
		var ay := -218.0 + sin(_time * 6.0) * 6.0
		draw_colored_polygon(PackedVector2Array([Vector2(-14, ay - 16), Vector2(14, ay - 16), Vector2(0, ay + 4)]),
			Color(1.0, 0.9, 0.5, _pulse))
