extends Control
## Menu principal animado: luzes que tremeluzem, bolhas no caldeirão, brilhos no logo,
## poeira mágica, botões com brilho ao passar o mouse e livro de receitas.

const RecipeBookScript := preload("res://scenes/ui/recipe_book.gd")
const LEVEL_SELECT := "res://scenes/level_select/level_select.tscn"

@onready var btn_play: Button = $Button_jogar
@onready var btn_quit: Button = $Button_sair
@onready var btn_recipes: Button = $Button_receitas

var _time := 0.0
var _flickers: Array[Dictionary] = []
var _sparkles: Array[Dictionary] = []
var _hint_ring: Panel
var _book: Control
var _leaving := false


func _ready() -> void:
	_style_ghost(btn_play, Color(0.45, 0.6, 1.0), 14)
	_style_ghost(btn_quit, Color(1.0, 0.6, 0.4), 14)
	_style_ghost(btn_recipes, Color(1.0, 0.85, 0.5), 10)

	btn_play.focus_neighbor_right = btn_play.get_path_to(btn_quit)
	btn_play.focus_neighbor_left = btn_play.get_path_to(btn_recipes)
	btn_quit.focus_neighbor_left = btn_quit.get_path_to(btn_play)
	btn_quit.focus_neighbor_right = btn_quit.get_path_to(btn_recipes)
	btn_recipes.focus_neighbor_right = btn_recipes.get_path_to(btn_play)
	btn_recipes.focus_neighbor_left = btn_recipes.get_path_to(btn_quit)

	for b in [btn_play, btn_quit, btn_recipes]:
		var button: Button = b
		button.mouse_entered.connect(_on_hover.bind(button))

	_build_lights()
	_build_particles()
	_build_sparkles()
	_build_hint_ring()
	_build_progress_chip()
	add_child(OWFx.vignette(0.7))
	_build_intro_fade()


# ------------------------------------------------------------ estilo dos botões

func _style_ghost(b: Button, accent: Color, radius: int) -> void:
	var hover := StyleBoxFlat.new()
	hover.bg_color = Color(accent.r, accent.g, accent.b, 0.16)
	hover.set_corner_radius_all(radius)
	hover.set_border_width_all(4)
	hover.border_color = Color(1, 1, 1, 0.9)
	hover.shadow_color = Color(accent.r, accent.g, accent.b, 0.75)
	hover.shadow_size = 28
	hover.anti_aliasing = true
	var pressed := hover.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(accent.r, accent.g, accent.b, 0.34)
	var empty := StyleBoxEmpty.new()
	b.add_theme_stylebox_override("normal", empty)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("hover_pressed", pressed)
	b.add_theme_stylebox_override("focus", hover)
	b.add_theme_stylebox_override("disabled", empty)
	b.focus_mode = Control.FOCUS_ALL
	b.set_meta("no_scale", true)


func _on_hover(b: Button) -> void:
	var center := b.position + b.size * 0.5
	OWFx.burst(self, center, Color(1, 0.95, 0.7), 10, 160.0, 0.35)


# ------------------------------------------------------------ camadas animadas

func _build_lights() -> void:
	# [posição, tamanho, cor, intensidade de tremulação]
	var defs := [
		[Vector2(376, 410), 230.0, Color(1.0, 0.65, 0.25, 0.8), 0.35],
		[Vector2(1876, 600), 280.0, Color(1.0, 0.6, 0.2, 0.7), 0.3],
		[Vector2(945, 730), 560.0, Color(0.4, 1.0, 0.35, 0.5), 0.15],
		[Vector2(945, 1010), 700.0, Color(1.0, 0.5, 0.2, 0.35), 0.2],
		[Vector2(190, 330), 520.0, Color(0.4, 0.55, 1.0, 0.16), 0.1],
	]
	for d in defs:
		var sprite := OWFx.make_glow_sprite(d[0], d[1], d[2])
		add_child(sprite)
		var base_alpha: float = (d[2] as Color).a
		_flickers.append({"node": sprite, "alpha": base_alpha, "amp": d[3], "seed": randf() * 100.0})


func _build_particles() -> void:
	var glow := OWFx.glow_texture()

	# Bolhas do caldeirão
	var bubbles := CPUParticles2D.new()
	bubbles.texture = glow
	bubbles.position = Vector2(945, 735)
	bubbles.amount = 22
	bubbles.lifetime = 2.4
	bubbles.preprocess = 2.4
	bubbles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	bubbles.emission_rect_extents = Vector2(120, 6)
	bubbles.direction = Vector2(0, -1)
	bubbles.spread = 18.0
	bubbles.gravity = Vector2(0, 18)
	bubbles.initial_velocity_min = 40.0
	bubbles.initial_velocity_max = 95.0
	bubbles.scale_amount_min = 0.12
	bubbles.scale_amount_max = 0.45
	bubbles.color = Color(0.55, 1.0, 0.45, 0.95)
	bubbles.color_ramp = OWFx.fade_gradient()
	bubbles.material = OWFx.additive_material()
	add_child(bubbles)

	# Poeira mágica pela sala
	var dust := CPUParticles2D.new()
	dust.texture = glow
	dust.position = Vector2(960, 800)
	dust.amount = 55
	dust.lifetime = 8.0
	dust.preprocess = 8.0
	dust.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	dust.emission_rect_extents = Vector2(960, 300)
	dust.direction = Vector2(0, -1)
	dust.spread = 60.0
	dust.gravity = Vector2.ZERO
	dust.initial_velocity_min = 8.0
	dust.initial_velocity_max = 26.0
	dust.scale_amount_min = 0.08
	dust.scale_amount_max = 0.26
	dust.color = Color(0.8, 0.65, 1.0, 0.8)
	dust.color_ramp = OWFx.fade_gradient()
	dust.material = OWFx.additive_material()
	add_child(dust)


func _build_sparkles() -> void:
	var defs := [
		[Vector2(745, 145), 46.0], [Vector2(648, 355), 54.0], [Vector2(1310, 348), 54.0],
		[Vector2(1133, 145), 34.0], [Vector2(1293, 132), 36.0], [Vector2(945, 70), 30.0],
	]
	for d in defs:
		var px: float = d[1]
		var icon := OWUI.icon(OWIcon.Kind.SPARKLE, px)
		icon.tint = Color(0.9, 0.85, 1.0, 0.9)
		icon.position = (d[0] as Vector2) - Vector2(px, px) * 0.5
		icon.size = Vector2(px, px)
		icon.pivot_offset = icon.size * 0.5
		icon.material = OWFx.additive_material()
		add_child(icon)
		_sparkles.append({"node": icon, "phase": randf() * TAU, "speed": randf_range(1.6, 2.8)})


func _build_hint_ring() -> void:
	# Anel pulsante ao redor do botão JOGAR: chama a atenção sem poluir.
	_hint_ring = Panel.new()
	_hint_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var s := StyleBoxFlat.new()
	s.draw_center = false
	s.set_border_width_all(3)
	s.border_color = Color(0.6, 0.75, 1.0)
	s.set_corner_radius_all(16)
	s.shadow_color = Color(0.45, 0.6, 1.0, 0.6)
	s.shadow_size = 18
	s.anti_aliasing = true
	_hint_ring.add_theme_stylebox_override("panel", s)
	_hint_ring.position = btn_play.position - Vector2(6, 6)
	_hint_ring.size = btn_play.size + Vector2(12, 12)
	add_child(_hint_ring)


func _build_progress_chip() -> void:
	var total_stars := 0
	for i in LevelProgress.LEVEL_COUNT:
		total_stars += LevelProgress.get_stars(i + 1)

	var chip := PanelContainer.new()
	chip.add_theme_stylebox_override("panel", OWTheme.pill_box())
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	chip.add_child(row)
	row.add_child(OWUI.icon(OWIcon.Kind.STAR, 30))
	row.add_child(OWUI.label("%d/%d" % [total_stars, LevelProgress.LEVEL_COUNT * 3], 26, OWTheme.GOLD))
	row.add_child(Control.new())
	row.add_child(OWUI.icon(OWIcon.Kind.SPARKLE, 26))
	row.add_child(OWUI.label("Memórias %d/%d" % [LevelProgress.discovered_memories.size(), LevelProgress.MEMORY_IDS.size()], 24, OWTheme.TEXT_DIM))
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(chip)
	chip.position = Vector2(960 - 190, 985)
	chip.size = Vector2(380, 52)
	OWFx.slide_in(chip, Vector2(0, 60), 1.0, 0.6)


func _build_intro_fade() -> void:
	var fade := ColorRect.new()
	fade.color = Color(0.03, 0.015, 0.07)
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fade)
	var t := OWFx.tween(fade)
	t.tween_property(fade, "modulate:a", 0.0, 1.1).set_trans(Tween.TRANS_SINE)
	t.tween_callback(fade.queue_free)
	# Explosão de brilhos no logo ao abrir.
	get_tree().create_timer(0.7).timeout.connect(func() -> void:
		OWFx.burst(self, Vector2(960, 230), Color(0.75, 0.6, 1.0), 26, 320.0, 0.6))


# ------------------------------------------------------------ loop

func _process(delta: float) -> void:
	_time += delta
	for f in _flickers:
		var node: Sprite2D = f["node"]
		var n := sin(_time * 7.0 + f["seed"]) * 0.5 + sin(_time * 12.3 + f["seed"] * 1.7) * 0.5
		var a: float = f["alpha"]
		var amp: float = f["amp"]
		node.modulate.a = a * (1.0 + n * amp)
	for s in _sparkles:
		var icon: Control = s["node"]
		var k := 0.5 + 0.5 * sin(_time * float(s["speed"]) + float(s["phase"]))
		icon.scale = Vector2.ONE * (0.35 + 0.85 * k)
		icon.rotation = k * 0.6
		icon.modulate.a = 0.25 + 0.75 * k
	if _hint_ring != null:
		_hint_ring.modulate.a = 0.15 + 0.45 * (0.5 + 0.5 * sin(_time * 2.6))
		_hint_ring.visible = not (btn_play.is_hovered() or btn_play.has_focus())


func _unhandled_input(event: InputEvent) -> void:
	if _book != null:
		return
	if get_viewport().gui_get_focus_owner() == null:
		if event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_left") \
				or event.is_action_pressed("ui_right") or event.is_action_pressed("ui_down") \
				or event.is_action_pressed("ui_up"):
			btn_play.grab_focus()
			get_viewport().set_input_as_handled()


# ------------------------------------------------------------ ações

func _on_button_jogar_pressed() -> void:
	if _leaving:
		return
	_leaving = true
	OWFx.burst(self, btn_play.position + btn_play.size * 0.5, Color(0.6, 0.8, 1.0), 30, 420.0, 0.7)
	UIManager.change_scene(LEVEL_SELECT)


func _on_button_sair_pressed() -> void:
	get_tree().quit()


func _on_button_receitas_pressed() -> void:
	if _book != null or _leaving:
		return
	_book = RecipeBookScript.new()
	add_child(_book)
	_book.closed.connect(func() -> void:
		_book = null
		btn_recipes.grab_focus())
