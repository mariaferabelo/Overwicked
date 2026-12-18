class_name StationUtil
extends RefCounted
## Funções comuns às bancadas.


static func fit(sprite: Sprite2D, shape_node: CollisionShape2D, tex: Texture2D, kx: float = 0.9, ky: float = 0.78, y_shift: float = 0.0) -> void:
	if tex == null:
		return
	sprite.texture = tex
	var rs := RectangleShape2D.new()
	rs.size = tex.get_size() * Vector2(kx, ky)
	shape_node.shape = rs
	shape_node.position = Vector2(0, y_shift)


static func squash(sprite: Node2D, amount: float = 0.12) -> void:
	sprite.scale = Vector2.ONE
	var t := OWFx.tween(sprite)
	t.tween_property(sprite, "scale", Vector2(1.0 + amount, 1.0 - amount), 0.06)
	t.tween_property(sprite, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


static func make_steam(parent: Node2D, pos: Vector2, color: Color = Color(1, 1, 1, 0.55)) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.texture = OWFx.glow_texture()
	p.position = pos
	p.amount = 10
	p.lifetime = 1.1
	p.direction = Vector2(0, -1)
	p.spread = 22.0
	p.gravity = Vector2(0, -20)
	p.initial_velocity_min = 25.0
	p.initial_velocity_max = 55.0
	p.scale_amount_min = 0.25
	p.scale_amount_max = 0.6
	p.color = color
	p.color_ramp = OWFx.fade_gradient()
	p.emitting = false
	p.z_index = 5
	parent.add_child(p)
	return p


static func bar_setup(bar: ProgressBar, pos: Vector2) -> StyleBoxFlat:
	bar.size = Vector2(96, 14)
	bar.position = pos - Vector2(48, 7)
	bar.min_value = 0.0
	bar.max_value = 1.0
	bar.value = 0.0
	bar.show_percentage = false
	bar.visible = false
	bar.z_index = 6
	var fill := OWTheme.bar_fill(OWTheme.GOLD)
	bar.add_theme_stylebox_override("fill", fill)
	return fill
