class_name OWFx
extends RefCounted
## Efeitos de animação reutilizáveis (tweens, partículas, popups).

const BLUR_SHADER := """
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float lod : hint_range(0.0, 5.0) = 2.5;
uniform vec4 tint : source_color = vec4(0.04, 0.02, 0.09, 0.5);
void fragment() {
    vec3 c = textureLod(screen_tex, SCREEN_UV, lod).rgb;
    COLOR = vec4(mix(c, tint.rgb, tint.a), 1.0);
}
"""

static var _glow: ImageTexture
static var _add_mat: CanvasItemMaterial


## Tween que continua rodando mesmo com o jogo pausado (UI).
static func tween(node: Node) -> Tween:
	var t := node.create_tween()
	t.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	return t


static func glow_texture() -> ImageTexture:
	if _glow == null:
		var s := 64
		var img := Image.create(s, s, false, Image.FORMAT_RGBA8)
		var c := (s - 1) * 0.5
		for y in s:
			for x in s:
				var d := Vector2(x - c, y - c).length() / c
				var a := clampf(1.0 - d, 0.0, 1.0)
				img.set_pixel(x, y, Color(1, 1, 1, a * a))
		_glow = ImageTexture.create_from_image(img)
	return _glow


static func additive_material() -> CanvasItemMaterial:
	if _add_mat == null:
		_add_mat = CanvasItemMaterial.new()
		_add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return _add_mat


static func fade_gradient() -> Gradient:
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 0))
	g.set_color(1, Color(1, 1, 1, 0))
	g.add_point(0.25, Color(1, 1, 1, 1))
	g.add_point(0.7, Color(1, 1, 1, 0.7))
	return g


static func blur_material(tint_alpha: float = 0.5) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = BLUR_SHADER
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("tint", Color(0.04, 0.02, 0.09, tint_alpha))
	return m


static func make_glow_sprite(pos: Vector2, size_px: float, color: Color) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = glow_texture()
	s.position = pos
	s.scale = Vector2.ONE * (size_px / 64.0)
	s.modulate = color
	s.material = additive_material()
	return s


static func vignette(strength: float = 0.65) -> TextureRect:
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 0), Color(0.02, 0.0, 0.06, strength)])
	g.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	gt.width = 256
	gt.height = 144
	var tr := TextureRect.new()
	tr.texture = gt
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	return tr


static func center_pivot(c: Control) -> void:
	c.pivot_offset = c.size * 0.5


static func pop_in(c: Control, delay: float = 0.0, from_scale: float = 0.8) -> void:
	center_pivot(c)
	c.scale = Vector2.ONE * from_scale
	c.modulate.a = 0.0
	var t := tween(c)
	t.set_parallel(true)
	t.tween_property(c, "scale", Vector2.ONE, 0.45).set_delay(delay).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(c, "modulate:a", 1.0, 0.25).set_delay(delay)


static func slide_in(c: Control, from_offset: Vector2, delay: float = 0.0, dur: float = 0.5) -> void:
	var target := c.position
	c.position = target + from_offset
	c.modulate.a = 0.0
	var t := tween(c)
	t.set_parallel(true)
	t.tween_property(c, "position", target, dur).set_delay(delay).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(c, "modulate:a", 1.0, dur * 0.5).set_delay(delay)


static func bump(c: Control, amount: float = 1.25, dur: float = 0.25) -> void:
	center_pivot(c)
	var t := tween(c)
	t.tween_property(c, "scale", Vector2.ONE * amount, dur * 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(c, "scale", Vector2.ONE, dur * 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


static func shake(c: Control, strength: float = 10.0) -> void:
	var base := c.position
	var t := tween(c)
	for i in 5:
		var k := strength * (1.0 - i / 5.0)
		t.tween_property(c, "position", base + Vector2(k if i % 2 == 0 else -k, 0), 0.05)
	t.tween_property(c, "position", base, 0.05)


static func count_to(label: Label, from_value: int, to_value: int, dur: float = 0.6, prefix: String = "", suffix: String = "") -> void:
	var step := func(v: float) -> void:
		if is_instance_valid(label):
			label.text = prefix + str(int(round(v))) + suffix
	var t := tween(label)
	t.tween_method(step, float(from_value), float(to_value), dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


static func burst(parent: Node, pos: Vector2, color: Color, amount: int = 14, speed: float = 220.0, size: float = 0.6) -> void:
	var p := CPUParticles2D.new()
	p.texture = glow_texture()
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = amount
	p.lifetime = 0.8
	p.spread = 180.0
	p.direction = Vector2.UP
	p.gravity = Vector2(0, 260)
	p.initial_velocity_min = speed * 0.5
	p.initial_velocity_max = speed
	p.scale_amount_min = size * 0.5
	p.scale_amount_max = size
	p.color = color
	p.color_ramp = fade_gradient()
	p.material = additive_material()
	p.process_mode = Node.PROCESS_MODE_ALWAYS
	parent.add_child(p)
	p.position = pos
	p.emitting = true
	parent.get_tree().create_timer(1.6, true, false, true).timeout.connect(p.queue_free)


static func world_popup(parent: Node, pos: Vector2, text: String, color: Color, font_size: int = 30) -> void:
	var l := Label.new()
	l.text = text
	l.z_index = 100
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_constant_override("outline_size", 8)
	parent.add_child(l)
	l.size = Vector2(200, 44)
	l.position = pos - Vector2(100, 22)
	l.pivot_offset = l.size * 0.5
	l.scale = Vector2(0.4, 0.4)
	var t := tween(l)
	t.set_parallel(true)
	t.tween_property(l, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(l, "position:y", l.position.y - 90.0, 1.1).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(l, "modulate:a", 0.0, 0.4).set_delay(0.8)
	t.chain().tween_callback(l.queue_free)

