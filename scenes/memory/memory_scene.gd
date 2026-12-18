extends CanvasLayer
## Cinemática das memórias (easter eggs). Arte em pixel art (MemoryArtB) ampliada 4x,
## câmera lenta, transições, pós-processamento (brilho/vinheta/granulação), trilha própria,
## efeitos sonoros sincronizados, texto com digitação e cartões de título / desbloqueio / final.
## Interface: play(data, first_time) e o sinal `finished`.

signal finished

const TITLE_FONT := preload("res://Assets/fonts/CinzelDecorative-Bold.ttf")
const ART_SCRIPT := preload("res://scenes/memory/memory_art_b.gd")
const POST_SHADER := preload("res://scenes/memory/memory_post.gdshader")

const GOLD := Color("ffd98a")
const PARCH := Color("f6ecd2")
const STAGE_POS := Vector2(0, 100)
const STAGE_SIZE := Vector2(1920, 860)

var _data: MemoryData
var _first := false
var _skip := false
var _advance := false
var _finish_typing := false
var _skippable := false

var _stage: SubViewportContainer
var _art: MemoryArt
var _post: ColorRect
var _post_mat: ShaderMaterial
var _bar_top: ColorRect
var _bar_bot: ColorRect
var _caption: Label
var _tag: Label
var _dots: Control
var _hint: Label
var _flash: ColorRect
var _fade: ColorRect
var _title_card: Control
var _end_card: Control
var _music: AudioStreamPlayer

var _frame_index := 0
var _frame_count := 0
var _shot_t := 0.0
var _shot_len := 6.0
var _zoom := Vector2(1.0, 1.06)
var _pan := [Vector2.ZERO, Vector2.ZERO]
var _sfx_queue: Array = []
var _prev_art := ""
var _grade := Vector3(1, 1, 1)
var _grade_target := Vector3(1, 1, 1)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 50
	var bg := ColorRect.new()
	bg.color = Color.BLACK
	bg.size = Vector2(1920, 1080)
	add_child(bg)

	_stage = SubViewportContainer.new()
	_stage.position = STAGE_POS
	_stage.size = STAGE_SIZE
	_stage.stretch = true
	_stage.stretch_shrink = 4
	_stage.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_stage.pivot_offset = STAGE_SIZE * 0.5
	add_child(_stage)
	var vp := SubViewport.new()
	vp.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	vp.handle_input_locally = false
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_stage.add_child(vp)
	_art = ART_SCRIPT.new()
	vp.add_child(_art)

	_post = ColorRect.new()
	_post.position = STAGE_POS
	_post.size = STAGE_SIZE
	_post.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_post_mat = ShaderMaterial.new()
	_post_mat.shader = POST_SHADER
	_post.material = _post_mat
	add_child(_post)

	_bar_top = _bar(Vector2(0, 0), Vector2(1920, 540))
	_bar_bot = _bar(Vector2(0, 540), Vector2(1920, 540))

	_tag = _label("", 22, GOLD, true)
	_tag.position = Vector2(60, 36)
	_tag.size = Vector2(1100, 40)
	_tag.modulate.a = 0.0
	add_child(_tag)
	_dots = Control.new()
	_dots.position = Vector2(1500, 30)
	_dots.size = Vector2(360, 40)
	_dots.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dots.draw.connect(_draw_dots)
	_dots.modulate.a = 0.0
	add_child(_dots)

	_caption = _label("", 36, PARCH, false)
	_caption.position = Vector2(160, 974)
	_caption.size = Vector2(1600, 96)
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_caption.add_theme_color_override("font_outline_color", Color(0.03, 0.01, 0.08))
	_caption.add_theme_constant_override("outline_size", 10)
	add_child(_caption)

	_hint = _label("", 18, Color(0.75, 0.7, 0.9, 0.8), false)
	_hint.position = Vector2(1100, 1046)
	_hint.size = Vector2(780, 26)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(_hint)

	_flash = ColorRect.new()
	_flash.color = Color(1, 1, 1)
	_flash.size = Vector2(1920, 1080)
	_flash.modulate.a = 0.0
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_flash)

	_title_card = Control.new()
	_title_card.size = Vector2(1920, 1080)
	_title_card.visible = false
	add_child(_title_card)
	_end_card = Control.new()
	_end_card.size = Vector2(1920, 1080)
	_end_card.visible = false
	add_child(_end_card)

	_fade = ColorRect.new()
	_fade.color = Color.BLACK
	_fade.size = Vector2(1920, 1080)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fade)

	_music = AudioStreamPlayer.new()
	_music.volume_db = -60.0
	add_child(_music)


func _bar(pos: Vector2, sz: Vector2) -> ColorRect:
	var b := ColorRect.new()
	b.color = Color.BLACK
	b.position = pos
	b.size = sz
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(b)
	return b


func _label(text: String, size: int, color: Color, title: bool) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if title:
		l.add_theme_font_override("font", TITLE_FONT)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


# ================================================================== roteiro
func play(data: MemoryData, first_time: bool) -> void:
	_data = data
	_first = first_time
	_skippable = not first_time
	_frame_count = data.frames.size()
	_hint.text = "ESPAÇO / clique: continuar" + ("     ESC: pular" if _skippable else "")
	_tag.text = "M E M Ó R I A   ·   " + data.title.to_upper()
	Sfx.duck_music()
	_start_music(data.music)
	Sfx.play("mem_open", 1.0, -2.0)
	_fade.modulate.a = 1.0

	await _title_sequence()
	_open_bars()
	for i in data.frames.size():
		if _skip:
			break
		_frame_index = i
		_dots.queue_redraw()
		await _show_frame(data.frames[i])

	_caption.text = ""
	if not _skip:
		if data.finale:
			await _finale_card()
		elif first_time:
			await _unlock_card()
	var out := create_tween()
	out.tween_property(_fade, "modulate:a", 1.0, 0.8)
	var mt := create_tween()
	mt.tween_property(_music, "volume_db", -60.0, 1.0)
	await out.finished
	_music.stop()
	Sfx.restore_music()
	finished.emit()


func _start_music(name: String) -> void:
	var path := "res://Assets/music/%s.ogg" % name
	if not ResourceLoader.exists(path):
		return
	var st := (load(path) as AudioStreamOggVorbis).duplicate() as AudioStreamOggVorbis
	st.loop = true
	_music.stream = st
	_music.volume_db = -60.0
	_music.play()
	create_tween().tween_property(_music, "volume_db", -9.0, 2.5)


func _open_bars() -> void:
	var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(_bar_top, "size:y", 100.0, 1.4)
	tw.tween_property(_bar_bot, "position:y", 960.0, 1.4)
	tw.tween_property(_bar_bot, "size:y", 120.0, 1.4)
	tw.tween_property(_tag, "modulate:a", 1.0, 1.2).set_delay(0.8)
	tw.tween_property(_dots, "modulate:a", 1.0, 1.2).set_delay(0.8)


func _draw_dots() -> void:
	for i in _frame_count:
		var c := Vector2(_dots.size.x - 16.0 - (_frame_count - 1 - i) * 26.0, 24.0)
		var on := i <= _frame_index
		_dots.draw_circle(c, 7.0 if i == _frame_index else 5.0, GOLD if on else Color(1, 1, 1, 0.25))


# ------------------------------------------------------------------ título
func _title_sequence() -> void:
	for c in _title_card.get_children():
		c.queue_free()
	_title_card.visible = true
	var small := _label("M E M Ó R I A", 30, GOLD, true)
	small.size = Vector2(1920, 44)
	small.position = Vector2(0, 340)
	small.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_card.add_child(small)
	var big := _label(_data.title, 84, Color("fff4d2"), true)
	big.size = Vector2(1920, 120)
	big.position = Vector2(0, 410)
	big.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	big.add_theme_color_override("font_outline_color", Color("5a3a10"))
	big.add_theme_constant_override("outline_size", 8)
	big.pivot_offset = Vector2(960, 60)
	_title_card.add_child(big)
	var sub := _label(_data.hint, 24, Color(0.8, 0.76, 0.95), false)
	sub.size = Vector2(1920, 36)
	sub.position = Vector2(0, 560)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_card.add_child(sub)
	for y in [392.0, 548.0]:
		var ln := ColorRect.new()
		ln.color = Color(GOLD, 0.7)
		ln.position = Vector2(960, y)
		ln.size = Vector2(0, 2)
		_title_card.add_child(ln)
		var tw := create_tween().set_parallel(true)
		tw.tween_property(ln, "position:x", 560.0, 1.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).set_delay(0.5)
		tw.tween_property(ln, "size:x", 800.0, 1.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).set_delay(0.5)
	small.modulate.a = 0.0
	big.modulate.a = 0.0
	sub.modulate.a = 0.0
	big.scale = Vector2(0.9, 0.9)
	var t1 := create_tween().set_parallel(true)
	t1.tween_property(_fade, "modulate:a", 1.0, 0.01)
	t1.tween_property(small, "modulate:a", 1.0, 1.0).set_delay(0.3)
	t1.tween_property(big, "modulate:a", 1.0, 1.2).set_delay(0.9)
	t1.tween_property(big, "scale", Vector2.ONE, 1.6).set_delay(0.9).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t1.tween_property(sub, "modulate:a", 1.0, 1.0).set_delay(1.8)
	await get_tree().create_timer(1.0, true, false, true).timeout
	Sfx.play("mem_chime", 1.0, -4.0)
	OWFx.burst(_title_card, Vector2(960, 470), Color(1.0, 0.85, 0.4), 36, 380.0, 0.7)
	await _wait_for(3.6)
	var t2 := create_tween()
	t2.tween_property(_title_card, "modulate:a", 0.0, 0.8)
	await t2.finished
	_title_card.visible = false
	_title_card.modulate.a = 1.0


func _wait_for(seconds: float) -> void:
	_advance = false
	var t := 0.0
	while t < seconds and not _advance and not _skip:
		await get_tree().process_frame
		t += get_process_delta_time()
	_advance = false


# ------------------------------------------------------------------ quadros
func _show_frame(f: Dictionary) -> void:
	var art_name := str(f.get("art", "shop"))
	var same: bool = f.get("same", false)
	var trans := str(f.get("trans", "fade"))
	if same:
		_art.set_frame(f, true)
	else:
		if _prev_art != "" and trans != "cut":
			if trans == "flash":
				Sfx.play("mem_shimmer", 1.0, -6.0)
				var tw := create_tween()
				tw.tween_property(_flash, "modulate:a", 1.0, 0.25)
				await tw.finished
			else:
				var tw2 := create_tween()
				tw2.tween_property(_fade, "modulate:a", 1.0, 0.45)
				await tw2.finished
		_art.set_frame(f)
		_caption.text = ""
	_prev_art = art_name

	# câmera e cor
	var z: Array = f.get("zoom", [1.0, 1.07])
	_zoom = Vector2(float(z[0]), float(z[1]))
	var pn: Array = f.get("pan", [Vector2.ZERO, Vector2.ZERO])
	_pan = [pn[0] as Vector2, pn[1] as Vector2]
	var grade: Color = f.get("grade", Color(1, 1, 1))
	_grade_target = Vector3(grade.r, grade.g, grade.b)
	var text := str(f.get("text", ""))
	_shot_len = float(text.length()) / 30.0 + float(f.get("hold", 3.2)) + 0.8
	_shot_t = 0.0
	_sfx_queue = (f.get("sfx", []) as Array).duplicate()

	# revela a cena
	var rv := create_tween().set_parallel(true)
	rv.tween_property(_fade, "modulate:a", 0.0, 0.9)
	if _flash.modulate.a > 0.0:
		rv.tween_property(_flash, "modulate:a", 0.0, 0.7)

	# texto com digitação
	await get_tree().create_timer(0.7, true, false, true).timeout
	_caption.text = text
	_caption.visible_characters = 0
	_finish_typing = false
	_advance = false
	var n := text.length()
	var i := 0
	while i < n and not _finish_typing and not _skip:
		i += 1
		_caption.visible_characters = i
		if i % 3 == 0 and text[i - 1] != " ":
			Sfx.play("mem_type", randf_range(0.9, 1.25), -13.0)
		await get_tree().create_timer(0.032, true, false, true).timeout
	_caption.visible_characters = -1

	# espera (com possibilidade de avançar)
	_advance = false
	var waited := 0.0
	var hold := float(f.get("hold", 3.2))
	while waited < hold and not _advance and not _skip:
		await get_tree().process_frame
		waited += get_process_delta_time()
	_advance = false


func _process(delta: float) -> void:
	if _art == null:
		return
	_shot_t += delta
	var k := clampf(_shot_t / maxf(_shot_len, 0.1), 0.0, 1.0)
	var e := k * k * (3.0 - 2.0 * k)
	var zoom := lerpf(_zoom.x, _zoom.y, e)
	_stage.scale = Vector2(zoom, zoom)
	var p: Vector2 = (_pan[0] as Vector2).lerp(_pan[1] as Vector2, e)
	_stage.position = STAGE_POS + p * (zoom - 1.0) * STAGE_SIZE * 0.5
	_grade = _grade.lerp(_grade_target, clampf(delta * 1.5, 0.0, 1.0))
	_post_mat.set_shader_parameter("tint", _grade)
	_post_mat.set_shader_parameter("time", Time.get_ticks_msec() / 1000.0)
	while not _sfx_queue.is_empty() and float((_sfx_queue[0] as Array)[0]) <= _shot_t:
		var s: Array = _sfx_queue.pop_front()
		Sfx.play(str(s[1]), 1.0, float(s[2]) if s.size() > 2 else 0.0)


# ------------------------------------------------------------------ cartões finais
func _unlock_card() -> void:
	_caption.text = ""
	var card := _end_card
	for c in card.get_children():
		c.queue_free()
	card.visible = true
	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.01, 0.08, 0.86)
	dim.size = Vector2(1920, 1080)
	card.add_child(dim)
	var l1 := _label("MEMÓRIA DESBLOQUEADA", 56, GOLD, true)
	l1.size = Vector2(1920, 80)
	l1.position = Vector2(0, 360)
	l1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l1.add_theme_color_override("font_outline_color", Color("3a2408"))
	l1.add_theme_constant_override("outline_size", 8)
	card.add_child(l1)
	var l2 := _label(_data.title, 40, Color("fff4d2"), true)
	l2.size = Vector2(1920, 60)
	l2.position = Vector2(0, 450)
	l2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card.add_child(l2)
	var found := LevelProgress.discovered_memories.size()
	var total := LevelProgress.MEMORY_IDS.size()
	var l3 := _label("%d de %d memórias reunidas" % [found, total], 26, Color(0.82, 0.78, 0.96), false)
	l3.size = Vector2(1920, 40)
	l3.position = Vector2(0, 530)
	l3.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card.add_child(l3)
	var hint := _label("Você pode rever esta lembrança na Galeria de Memórias.", 20, Color(0.7, 0.66, 0.85), false)
	hint.size = Vector2(1920, 30)
	hint.position = Vector2(0, 580)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card.add_child(hint)
	card.modulate.a = 0.0
	create_tween().tween_property(card, "modulate:a", 1.0, 0.8)
	Sfx.play("mem_card")
	OWFx.burst(card, Vector2(960, 405), Color(1.0, 0.85, 0.4), 44, 460.0, 0.7)
	await _wait_for(5.0)
	card.visible = false


func _finale_card() -> void:
	_caption.text = ""
	var card := _end_card
	for c in card.get_children():
		c.queue_free()
	card.visible = true
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.01, 0.06, 0.92)
	dim.size = Vector2(1920, 1080)
	card.add_child(dim)
	var over := _label("O V E R W I C K E D", 34, Color(0.8, 0.7, 1.0), true)
	over.size = Vector2(1920, 50)
	over.position = Vector2(0, 250)
	over.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card.add_child(over)
	var fim := _label("FIM", 190, Color("fff4d2"), true)
	fim.size = Vector2(1920, 240)
	fim.position = Vector2(0, 310)
	fim.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fim.add_theme_color_override("font_outline_color", Color("6a4510"))
	fim.add_theme_constant_override("outline_size", 14)
	fim.pivot_offset = Vector2(960, 120)
	card.add_child(fim)
	var l2 := _label("Obrigado por acompanhar a história do Professor Snape.", 30, PARCH, false)
	l2.size = Vector2(1920, 44)
	l2.position = Vector2(0, 590)
	l2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card.add_child(l2)
	var found := LevelProgress.discovered_memories.size()
	var total := LevelProgress.MEMORY_IDS.size()
	var l3 := _label("Memórias reunidas: %d de %d" % [found, total], 24, GOLD, false)
	l3.size = Vector2(1920, 36)
	l3.position = Vector2(0, 650)
	l3.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card.add_child(l3)
	var l4 := _label("Algumas lembranças doem. Outras curam. Todas viram poções.", 22, Color(0.78, 0.74, 0.92), false)
	l4.size = Vector2(1920, 34)
	l4.position = Vector2(0, 730)
	l4.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card.add_child(l4)
	card.modulate.a = 0.0
	create_tween().tween_property(card, "modulate:a", 1.0, 1.6)
	fim.scale = Vector2(0.85, 0.85)
	create_tween().tween_property(fim, "scale", Vector2.ONE, 2.4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	Sfx.play("mem_card")
	await get_tree().create_timer(1.0, true, false, true).timeout
	OWFx.burst(card, Vector2(960, 430), Color(1.0, 0.85, 0.4), 60, 520.0, 0.8)
	Sfx.play("mem_sparkle")
	await _wait_for(9.0)
	card.visible = false


# ------------------------------------------------------------------ entrada
func _unhandled_input(event: InputEvent) -> void:
	var accept: bool = event.is_action_pressed("interact") or event.is_action_pressed("ui_accept") \
		or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT) \
		or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE)
	if accept:
		_finish_typing = true
		_advance = true
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_cancel") and _skippable:
		_skip = true
		_finish_typing = true
		_advance = true
		get_viewport().set_input_as_handled()
