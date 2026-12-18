extends Control
## Galeria de memórias: mostra as descobertas (dá para rever) e as que ainda são "???".

const MemorySceneRes := preload("res://scenes/memory/memory_scene.tscn")
const BACK_SCENE := "res://scenes/level_select/level_select.tscn"

var _playing := false
var _leaving := false
var _cards: Array[Control] = []


func _ready() -> void:
	_build_backdrop()

	var header := HBoxContainer.new()
	header.alignment = BoxContainer.ALIGNMENT_CENTER
	header.add_theme_constant_override("separation", 20)
	header.position = Vector2(0, 50)
	header.size = Vector2(1920, 100)
	header.add_child(OWUI.icon(OWIcon.Kind.SPARKLE, 46))
	var title := OWUI.label("MEMÓRIAS", 76, Color(0.85, 0.7, 1.0))
	title.add_theme_constant_override("outline_size", 14)
	header.add_child(title)
	header.add_child(OWUI.icon(OWIcon.Kind.SPARKLE, 46))
	add_child(header)
	OWFx.slide_in(header, Vector2(0, -80), 0.1, 0.7)

	var found := LevelProgress.discovered_memories.size()
	var total := LevelProgress.MEMORY_IDS.size()
	var counter := OWUI.label("%d de %d memórias descobertas" % [found, total], 32, OWTheme.TEXT_DIM)
	counter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	counter.position = Vector2(0, 150)
	counter.size = Vector2(1920, 50)
	add_child(counter)

	var bar := ProgressBar.new()
	bar.min_value = 0.0
	bar.max_value = float(total)
	bar.value = 0.0
	bar.show_percentage = false
	bar.position = Vector2(760, 205)
	bar.size = Vector2(400, 12)
	add_child(bar)
	OWFx.tween(bar).tween_property(bar, "value", float(found), 0.9).set_delay(0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	# 6 memórias + o desfecho ("Sempre"), em duas fileiras
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 34)
	rows.position = Vector2(60, 250)
	rows.size = Vector2(1800, 800)
	add_child(rows)
	var ids: Array = LevelProgress.MEMORY_IDS.duplicate()
	ids.append(LevelProgress.FINALE_ID)
	var per_row := 4
	for r in range(0, ids.size(), per_row):
		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 36)
		rows.add_child(row)
		for k in range(r, mini(r + per_row, ids.size())):
			var card := _make_card(ids[k])
			_cards.append(card)
			row.add_child(card)

	var back := Button.new()
	back.text = "◀ VOLTAR AO MAPA"
	back.position = Vector2(40, 30)
	back.size = Vector2(300, 60)
	back.add_theme_font_size_override("font_size", 28)
	back.pressed.connect(_go_back)
	add_child(back)
	OWFx.slide_in(back, Vector2(-120, 0), 0.3, 0.6)

	add_child(OWFx.vignette(0.6))

	var fade := ColorRect.new()
	fade.color = Color(0.04, 0.02, 0.09)
	fade.size = Vector2(1920, 1080)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fade)
	OWFx.tween(fade).tween_property(fade, "modulate:a", 0.0, 0.5)

	# Entrada escalonada dos cartões (depois do layout calcular os tamanhos).
	await get_tree().process_frame
	for i in _cards.size():
		OWFx.pop_in(_cards[i], 0.25 + i * 0.15, 0.75)


func _build_backdrop() -> void:
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(0.13, 0.07, 0.24), Color(0.04, 0.025, 0.09)])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.35)
	gt.fill_to = Vector2(1.0, 1.0)
	gt.width = 256
	gt.height = 144
	var bg := TextureRect.new()
	bg.texture = gt
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.size = Vector2(1920, 1080)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	var dust := CPUParticles2D.new()
	dust.texture = OWFx.glow_texture()
	dust.position = Vector2(960, 900)
	dust.amount = 60
	dust.lifetime = 9.0
	dust.preprocess = 9.0
	dust.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	dust.emission_rect_extents = Vector2(960, 200)
	dust.direction = Vector2(0, -1)
	dust.spread = 40.0
	dust.gravity = Vector2.ZERO
	dust.initial_velocity_min = 12.0
	dust.initial_velocity_max = 34.0
	dust.scale_amount_min = 0.08
	dust.scale_amount_max = 0.28
	dust.color = Color(0.8, 0.65, 1.0, 0.8)
	dust.color_ramp = OWFx.fade_gradient()
	dust.material = OWFx.additive_material()
	add_child(dust)


func _make_card(id: String) -> Control:
	var data := load("res://resources/memories/%s.tres" % id) as MemoryData
	var is_finale := id == LevelProgress.FINALE_ID
	var unlocked := LevelProgress.finale_unlocked if is_finale else LevelProgress.has_memory(id)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(420, 380)
	var accent := (Color(1.0, 0.85, 0.4) if is_finale else OWTheme.GOLD) if unlocked else Color(0.3, 0.28, 0.4)
	panel.add_theme_stylebox_override("panel", OWTheme.panel_box(accent))

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 10)
	panel.add_child(vb)

	var icon_box := CenterContainer.new()
	var icon := OWUI.icon(OWIcon.Kind.STAR if unlocked else OWIcon.Kind.LOCK, 96, true)
	icon_box.add_child(icon)
	vb.add_child(icon_box)

	var name_label := OWUI.label(data.title if (unlocked and data != null) else "???", 30, OWTheme.TEXT)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(name_label)

	var hint := OWUI.label(data.hint if data != null else "", 20, OWTheme.TEXT_DIM)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(hint)

	if unlocked and data != null:
		var replay := Button.new()
		replay.text = "REVER"
		replay.custom_minimum_size = Vector2(0, 54)
		replay.add_theme_font_size_override("font_size", 26)
		replay.pressed.connect(_replay.bind(data))
		vb.add_child(replay)

		# Estrela flutuando suavemente + cartão que "levanta" no hover.
		var float_tw := OWFx.tween(icon)
		float_tw.set_loops()
		float_tw.tween_property(icon, "position:y", -6.0, 1.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		float_tw.tween_property(icon, "position:y", 6.0, 1.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		panel.mouse_entered.connect(_lift.bind(panel, true))
		panel.mouse_exited.connect(_lift.bind(panel, false))

	return panel


func _lift(panel: Control, up: bool) -> void:
	panel.pivot_offset = panel.size * 0.5
	var t := OWFx.tween(panel)
	t.tween_property(panel, "scale", Vector2.ONE * (1.04 if up else 1.0), 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _replay(data: MemoryData) -> void:
	if _playing:
		return
	_playing = true
	var scene := MemorySceneRes.instantiate()
	add_child(scene)
	scene.play(data, false)
	await scene.finished
	scene.queue_free()
	_playing = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not _playing:
		_go_back()
		get_viewport().set_input_as_handled()


func _go_back() -> void:
	if _leaving or _playing:
		return
	_leaving = true
	UIManager.change_scene(BACK_SCENE)
