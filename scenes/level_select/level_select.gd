extends Node2D
## Mapa de seleção de fases: o Snape anda pela trilha de Hogsmeade e entra na fase que quiser.

const MapArtScript := preload("res://scenes/level_select/map_art.gd")
const LevelStationScript := preload("res://scenes/level_select/level_station.gd")
const SNAPE_TEXTURE := preload("res://Assets/snape.png")

const MENU_SCENE := "res://scenes/menu.tscn"
const GAME_SCENE := "res://scenes/main.tscn"
const GALLERY_SCENE := "res://scenes/memory/memory_gallery.tscn"
const SHOP_SCENE := "res://scenes/shop/shop_scene.tscn"
const ShopStationScript := preload("res://scenes/level_select/shop_station.gd")
const SHOP_POS := Vector2(150, 880)

const HERO_SPEED := 340.0
const HERO_SCALE := 0.19
const ROAD_HALF_WIDTH := 85.0
const INTERACT_RADIUS := 115.0

# Pontos da trilha (o primeiro é a saída; as fases ficam nos pontos indicados por "road_index").
const ROAD_POINTS := [
	Vector2(150, 900), Vector2(430, 770), Vector2(700, 890), Vector2(960, 620),
	Vector2(1250, 520), Vector2(1540, 770), Vector2(1800, 900),
]

const LEVELS := [
	{"path": "res://resources/levels/level_01.tres", "title": "Aprendiz de Poções", "road_index": 1},
	{"path": "res://resources/levels/level_02.tres", "title": "Clientes com Pressa", "road_index": 2},
	{"path": "res://resources/levels/level_03.tres", "title": "Mestre das Poções", "road_index": 3},
	{"path": "res://resources/levels/level_04.tres", "title": "Cristais Gelados", "road_index": 4},
	{"path": "res://resources/levels/level_05.tres", "title": "Cogumelos Misteriosos", "road_index": 5},
	{"path": "res://resources/levels/level_06.tres", "title": "Fênix e Sorte", "road_index": 6},
]

var road_points := PackedVector2Array()
var stations: Array = []
var infos: Array = []

var shop_station: Node2D
var hero: Node2D
var hero_sprite: Sprite2D
var hero_shadow: Polygon2D
var hero_dust: CPUParticles2D

var _walk_phase := 0.0
var _hop := 0.0
var _time := 0.0
var _focus_index := -1
var _shown_index := 0
var _entering := false
var _shop_focus := false

var _fade: ColorRect
var _info_panel: PanelContainer
var _info_title: Label
var _info_detail: Label
var _info_prompt: Label


func _ready() -> void:
	_build_road()
	_build_world()
	_build_hud()
	_refresh_stations()

	_fade.modulate.a = 1.0
	create_tween().tween_property(_fade, "modulate:a", 0.0, 0.7)


# ---------------------------------------------------------------- construção

func _build_road() -> void:
	var curve := Curve2D.new()
	curve.bake_interval = 12.0
	var n := ROAD_POINTS.size()
	for i in n:
		var p: Vector2 = ROAD_POINTS[i]
		var prev: Vector2 = ROAD_POINTS[maxi(i - 1, 0)]
		var nxt: Vector2 = ROAD_POINTS[mini(i + 1, n - 1)]
		var tangent := (nxt - prev) / 6.0
		curve.add_point(p, -tangent, tangent)
	road_points = curve.get_baked_points()


func _make_glow_texture(size: int) -> ImageTexture:
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var c := (size - 1) * 0.5
	for y in size:
		for x in size:
			var d := Vector2(x - c, y - c).length() / c
			img.set_pixel(x, y, Color(1, 1, 1, clampf(1.0 - d, 0.0, 1.0) * clampf(1.0 - d, 0.0, 1.0)))
	return ImageTexture.create_from_image(img)


func _fade_gradient() -> Gradient:
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 0))
	g.set_color(1, Color(1, 1, 1, 0))
	g.add_point(0.5, Color(1, 1, 1, 1))
	return g


func _build_world() -> void:
	var sky = MapArtScript.new()
	sky.animated = true
	add_child(sky)

	var scenery = MapArtScript.new()
	scenery.setup(road_points, ROAD_HALF_WIDTH)
	add_child(scenery)

	# Vagalumes
	var glow := _make_glow_texture(32)
	var fireflies := CPUParticles2D.new()
	fireflies.texture = glow
	fireflies.position = Vector2(960, 760)
	fireflies.amount = 45
	fireflies.lifetime = 6.0
	fireflies.preprocess = 6.0
	fireflies.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	fireflies.emission_rect_extents = Vector2(960, 320)
	fireflies.direction = Vector2(0, -1)
	fireflies.spread = 180.0
	fireflies.gravity = Vector2.ZERO
	fireflies.initial_velocity_min = 8.0
	fireflies.initial_velocity_max = 28.0
	fireflies.scale_amount_min = 0.35
	fireflies.scale_amount_max = 0.8
	fireflies.color = Color(1.0, 0.95, 0.5)
	fireflies.color_ramp = _fade_gradient()
	add_child(fireflies)

	# Mundo com ordenação por Y (o Snape passa na frente/atrás das paradas)
	var world := Node2D.new()
	world.y_sort_enabled = true
	add_child(world)

	for i in LEVELS.size():
		var station = LevelStationScript.new()
		station.level_number = i + 1
		station.position = ROAD_POINTS[LEVELS[i]["road_index"]]
		world.add_child(station)
		stations.append(station)

	shop_station = ShopStationScript.new()
	shop_station.position = SHOP_POS
	world.add_child(shop_station)

	hero = Node2D.new()
	hero.position = ROAD_POINTS[0]
	if LevelProgress.spawn_at_shop:
		LevelProgress.spawn_at_shop = false
	elif LevelProgress.last_level_played > 0:
		var idx := clampi(LevelProgress.last_level_played, 1, LEVELS.size()) - 1
		hero.position = stations[idx].position + Vector2(0, 52)
	world.add_child(hero)

	hero_shadow = Polygon2D.new()
	var shadow_pts := PackedVector2Array()
	for i in 20:
		var a := TAU * i / 20.0
		shadow_pts.append(Vector2(cos(a) * 34.0, sin(a) * 10.0))
	hero_shadow.polygon = shadow_pts
	hero_shadow.color = Color(0, 0, 0, 0.4)
	hero.add_child(hero_shadow)

	hero_dust = CPUParticles2D.new()
	hero_dust.texture = glow
	hero_dust.position = Vector2(0, -4)
	hero_dust.amount = 18
	hero_dust.lifetime = 0.6
	hero_dust.local_coords = false
	hero_dust.emitting = false
	hero_dust.direction = Vector2(0, -1)
	hero_dust.spread = 70.0
	hero_dust.gravity = Vector2.ZERO
	hero_dust.initial_velocity_min = 20.0
	hero_dust.initial_velocity_max = 50.0
	hero_dust.scale_amount_min = 0.3
	hero_dust.scale_amount_max = 0.6
	hero_dust.color = Color(0.8, 0.6, 1.0)
	hero_dust.color_ramp = _fade_gradient()
	hero.add_child(hero_dust)

	hero_sprite = Sprite2D.new()
	hero_sprite.texture = SNAPE_TEXTURE
	hero_sprite.scale = Vector2.ONE * HERO_SCALE
	hero.add_child(hero_sprite)
	_update_hero_sprite(0.0)


func _build_hud() -> void:
	var hud := CanvasLayer.new()
	hud.layer = 5
	add_child(hud)

	var title := Label.new()
	title.text = "ESCOLHA SUA FASE"
	title.position = Vector2(0, 22)
	title.size = Vector2(1920, 90)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 64)
	title.add_theme_constant_override("outline_size", 14)
	title.add_theme_color_override("font_outline_color", Color(0.15, 0.05, 0.3))
	title.add_theme_color_override("font_color", Color(0.85, 0.7, 1.0))
	hud.add_child(title)
	OWFx.slide_in(title, Vector2(0, -90), 0.15, 0.7)

	var back := Button.new()
	back.text = "◀ MENU"
	back.position = Vector2(40, 30)
	back.size = Vector2(190, 60)
	back.focus_mode = Control.FOCUS_NONE
	back.add_theme_font_size_override("font_size", 30)
	back.pressed.connect(_go_back)
	hud.add_child(back)
	OWFx.slide_in(back, Vector2(-120, 0), 0.3, 0.6)

	var memories := Button.new()
	memories.text = "MEMÓRIAS  %d/%d" % [LevelProgress.discovered_memories.size(), LevelProgress.MEMORY_IDS.size()]
	memories.position = Vector2(1530, 30)
	memories.size = Vector2(350, 60)
	memories.focus_mode = Control.FOCUS_NONE
	memories.add_theme_font_size_override("font_size", 28)
	memories.pressed.connect(_go_gallery)
	hud.add_child(memories)
	OWFx.slide_in(memories, Vector2(120, 0), 0.3, 0.6)

	var shop_button := Button.new()
	shop_button.text = "LOJA DE HOGSMEADE"
	shop_button.position = Vector2(1530, 104)
	shop_button.size = Vector2(350, 58)
	shop_button.focus_mode = Control.FOCUS_NONE
	shop_button.add_theme_font_size_override("font_size", 26)
	shop_button.pressed.connect(_enter_shop)
	hud.add_child(shop_button)
	OWFx.slide_in(shop_button, Vector2(120, 0), 0.4, 0.6)

	var wallet := PanelContainer.new()
	wallet.add_theme_stylebox_override("panel", OWTheme.pill_box(OWTheme.GOLD))
	wallet.position = Vector2(40, 104)
	var wrow := HBoxContainer.new()
	wrow.add_theme_constant_override("separation", 10)
	wrow.add_child(OWUI.icon(OWIcon.Kind.COIN, 30))
	wrow.add_child(OWUI.label(str(LevelProgress.galleons), 30, OWTheme.GOLD))
	wrow.add_child(OWUI.label("galeões", 18, OWTheme.TEXT_DIM))
	wallet.add_child(wrow)
	hud.add_child(wallet)
	OWFx.slide_in(wallet, Vector2(-120, 0), 0.4, 0.6)

	var hint := Label.new()
	hint.text = "Setas / WASD: andar     E / Enter: entrar na fase ou na loja     Esc: voltar ao menu"
	hint.add_theme_stylebox_override("normal", OWTheme.pill_box(OWTheme.BORDER))
	hint.position = Vector2(300, 950)
	hint.size = Vector2(1320, 56)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 24)
	hint.add_theme_constant_override("outline_size", 8)
	hint.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.1))
	hud.add_child(hint)
	OWFx.slide_in(hint, Vector2(0, 80), 0.5, 0.6)

	_info_panel = PanelContainer.new()
	_info_panel.add_theme_stylebox_override("panel", OWTheme.panel_box(OWTheme.BORDER_LIGHT))
	_info_panel.custom_minimum_size = Vector2(900, 0)
	_info_panel.position = Vector2(510, 130)
	_info_panel.modulate.a = 0.0

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	_info_panel.add_child(vb)

	_info_title = Label.new()
	_info_title.add_theme_font_size_override("font_size", 40)
	_info_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(_info_title)

	_info_detail = Label.new()
	_info_detail.add_theme_font_size_override("font_size", 26)
	_info_detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_info_detail.add_theme_color_override("font_color", Color(0.8, 0.78, 0.9))
	vb.add_child(_info_detail)

	_info_prompt = Label.new()
	_info_prompt.add_theme_font_size_override("font_size", 30)
	_info_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(_info_prompt)

	hud.add_child(_info_panel)

	var fade_layer := CanvasLayer.new()
	fade_layer.layer = 20
	add_child(fade_layer)
	_fade = ColorRect.new()
	_fade.color = Color(0.04, 0.02, 0.09)
	_fade.size = Vector2(1920, 1080)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade_layer.add_child(_fade)


# ---------------------------------------------------------------- dados das fases

func _refresh_stations() -> void:
	infos.clear()
	for i in LEVELS.size():
		var number := i + 1
		var unlocked := LevelProgress.is_unlocked(number)
		var earned := LevelProgress.get_stars(number)
		stations[i].refresh(unlocked, earned)

		var level := load(LEVELS[i]["path"]) as LevelData
		var recipe_names: Array[String] = []
		var duration := 0
		if level != null:
			duration = int(level.duration)
			for r in level.recipes:
				if r != null:
					recipe_names.append(r.recipe_name)

		var stars_text := ("   " + "★".repeat(earned) + "☆".repeat(3 - earned)) if unlocked else ""
		infos.append({
			"unlocked": unlocked,
			"title": "FASE %d — %s%s" % [number, LEVELS[i]["title"], stars_text],
			"detail": "Tempo: %d s   •   Receitas: %s" % [duration, ", ".join(recipe_names)],
			"prompt": "Pressione  [E]  ou  [Enter]  para jogar" if unlocked
				else "Bloqueada — conquiste ao menos 1 estrela na Fase %d" % maxi(number - 1, 1),
		})


# ---------------------------------------------------------------- loop

func _process(delta: float) -> void:
	_time += delta
	if _entering:
		_update_hero_sprite(delta)
		return

	var dir := _read_direction()
	_move_hero(dir, delta)
	_update_hero_animation(dir, delta)
	_update_focus()
	_update_panel(delta)


func _read_direction() -> Vector2:
	var dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var wasd := Vector2(
		float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)),
		float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W)))
	if wasd != Vector2.ZERO:
		dir = wasd.normalized()
	return dir


func _on_road(p: Vector2) -> bool:
	var limit := (ROAD_HALF_WIDTH - 12.0) * (ROAD_HALF_WIDTH - 12.0)
	for rp in road_points:
		if p.distance_squared_to(rp) <= limit:
			return true
	return false


func _move_hero(dir: Vector2, delta: float) -> void:
	if dir == Vector2.ZERO:
		return
	var step := dir * HERO_SPEED * delta
	var pos := hero.position
	# Tenta o passo inteiro; se bater na borda da trilha, desliza em um eixo só.
	if _on_road(pos + step):
		hero.position = pos + step
	elif _on_road(pos + Vector2(step.x, 0.0)):
		hero.position = pos + Vector2(step.x, 0.0)
	elif _on_road(pos + Vector2(0.0, step.y)):
		hero.position = pos + Vector2(0.0, step.y)


func _update_hero_animation(dir: Vector2, delta: float) -> void:
	var moving := dir != Vector2.ZERO
	hero_dust.emitting = moving
	if moving:
		_walk_phase += delta * 13.0
		if absf(dir.x) > 0.1:
			hero_sprite.flip_h = dir.x < 0.0
	_update_hero_sprite(delta, moving)


func _update_hero_sprite(delta: float, moving: bool = false) -> void:
	var sprite_h := SNAPE_TEXTURE.get_height() * HERO_SCALE
	var bob := 0.0
	if moving:
		bob = absf(sin(_walk_phase)) * 10.0
		hero_sprite.rotation = sin(_walk_phase) * 0.07
	else:
		hero_sprite.rotation = lerpf(hero_sprite.rotation, 0.0, clampf(delta * 10.0, 0.0, 1.0))
	var breathe := 1.0 + sin(_time * 2.0) * 0.012
	hero_sprite.scale = Vector2(HERO_SCALE, HERO_SCALE * breathe)
	hero_sprite.position = Vector2(0.0, -sprite_h * 0.5 - bob - _hop)
	var s := 1.0 - (bob + _hop) * 0.012
	hero_shadow.scale = Vector2(s, s)


func _update_focus() -> void:
	var best := -1
	var best_dist := INF
	for i in stations.size():
		var d: float = hero.position.distance_to(stations[i].position)
		if d <= INTERACT_RADIUS and d < best_dist:
			best_dist = d
			best = i
	var shop_dist := hero.position.distance_to(SHOP_POS + Vector2(0, 20))
	_shop_focus = shop_dist <= INTERACT_RADIUS and shop_dist < best_dist
	if _shop_focus:
		best = -1
	shop_station.focused = _shop_focus
	_focus_index = best
	for i in stations.size():
		stations[i].focused = (i == best)
	if best >= 0:
		_shown_index = best


func _update_panel(delta: float) -> void:
	var info: Dictionary = _shop_info() if _shop_focus else infos[_shown_index]
	_info_title.text = info["title"]
	_info_detail.text = info["detail"]
	_info_prompt.text = info["prompt"]
	var unlocked: bool = info["unlocked"]
	_info_title.add_theme_color_override("font_color", Color(1.0, 0.9, 0.6) if unlocked else Color(0.7, 0.7, 0.78))
	_info_prompt.add_theme_color_override("font_color", Color(0.6, 1.0, 0.6) if unlocked else Color(1.0, 0.55, 0.55))
	var target := 1.0 if (_focus_index >= 0 or _shop_focus) else 0.0
	_info_panel.modulate.a = move_toward(_info_panel.modulate.a, target, delta * 6.0)


# ---------------------------------------------------------------- entrada / transição

func _unhandled_input(event: InputEvent) -> void:
	if _entering:
		return
	if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		_try_enter_level()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_cancel"):
		_go_back()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F1:
		# Atalho de teste: libera/bloqueia todas as fases.
		LevelProgress.debug_unlock_all = not LevelProgress.debug_unlock_all
		_refresh_stations()


func _shop_info() -> Dictionary:
	return {
		"unlocked": true,
		"title": "EMPÓRIO DA CORUJA DOURADA",
		"detail": "Melhore o professor e suas habilidades   •   Bolsa: %d galeões" % LevelProgress.galleons,
		"prompt": "Pressione  [E]  ou  [Enter]  para entrar na loja",
	}


func _try_enter_level() -> void:
	if _shop_focus:
		_enter_shop()
		return
	if _focus_index < 0:
		return
	if not infos[_focus_index]["unlocked"]:
		stations[_focus_index].shake()
		return
	_enter_level(_focus_index)


func _enter_level(index: int) -> void:
	_entering = true
	hero_dust.emitting = false
	LevelProgress.set_next_level(LEVELS[index]["path"])
	LevelProgress.last_level_played = index + 1

	var tw := create_tween()
	tw.tween_property(self, "_hop", 70.0, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "_hop", 0.0, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(_fade, "modulate:a", 1.0, 0.45)
	await tw.finished
	get_tree().change_scene_to_file(GAME_SCENE)


func _enter_shop() -> void:
	if _entering:
		return
	_entering = true
	hero_dust.emitting = false
	LevelProgress.spawn_at_shop = true

	var tw := create_tween()
	tw.tween_property(self, "_hop", 70.0, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "_hop", 0.0, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(_fade, "modulate:a", 1.0, 0.45)
	await tw.finished
	get_tree().change_scene_to_file(SHOP_SCENE)


func _go_back() -> void:
	if _entering:
		return
	_entering = true
	var tw := create_tween()
	tw.tween_property(_fade, "modulate:a", 1.0, 0.3)
	await tw.finished
	get_tree().change_scene_to_file(MENU_SCENE)


func _go_gallery() -> void:
	if _entering:
		return
	_entering = true
	var tw := create_tween()
	tw.tween_property(_fade, "modulate:a", 1.0, 0.3)
	await tw.finished
	get_tree().change_scene_to_file(GALLERY_SCENE)
