class_name GameHUD
extends CanvasLayer
## HUD animado da fase. Os scripts do jogo falam com ele pelo grupo "hud":
##   on_order_delivered(id, reward, info) · on_order_lost(id) · toast(texto, cor)
##   set_coins(total) · set_time(left, total) · setup_level(level) · countdown_pulse(color)

@onready var interaction_label: Label = $InteractionLabel
@onready var order_panel: Panel = $OrderPanel
@onready var result_panel: Panel = $ResultPanel
@onready var result_title: Label = $ResultPanel/ResultTitle
@onready var result_stats: Label = $ResultPanel/ResultStats
@onready var result_stars: Label = $ResultPanel/StarsLabel
@onready var continue_button: Button = $ResultPanel/ContinueButton
@onready var countdown_overlay: ColorRect = $CountdownOverlay
@onready var pause_overlay: ColorRect = $PauseOverlay
@onready var pause_panel: Panel = $PauseOverlay/PausePanel

var _t := 0.0
var _coins := 0
var _coin_icon: OWIcon
var _coin_label: Label
var _timer_label: Label
var _timer_bar: ProgressBar
var _timer_fill: StyleBoxFlat
var _clock_icon: OWIcon
var _last_sec := -1

var _order_header: Label
var _order_name: Label
var _order_reward: Label
var _order_chips: HFlowContainer
var _patience_bar: ProgressBar
var _patience_fill: StyleBoxFlat
var _stamp: Label
var _order_tw: Tween
var _customer: Node

var _flash: ColorRect
var _result_dim: ColorRect
var _stats_box: VBoxContainer
var _stars_row: HBoxContainer
var _result_built := false
var _last_prompt := ""


func _ready() -> void:
	add_to_group("hud")
	for path in ["CoinLabel", "TimerLabel", "OrderPanel/OrderLabel"]:
		(get_node(path) as Label).visible = false

	_build_top_bar()
	_build_tickets()
	_build_bottom_bar()
	_setup_interaction_label()
	_setup_overlays()

	_flash = ColorRect.new()
	_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash.color = Color.WHITE
	_flash.modulate.a = 0.0
	_flash.z_index = 100
	add_child(_flash)


func _process(delta: float) -> void:
	_t += delta
	_update_prompt()
	_update_tickets()
	_update_bottom()


# ================================================================ barra superior

func _build_top_bar() -> void:
	var coin_pill := PanelContainer.new()
	coin_pill.add_theme_stylebox_override("panel", OWTheme.pill_box(OWTheme.GOLD))
	coin_pill.custom_minimum_size = Vector2(210, 64)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	coin_pill.add_child(row)
	_coin_icon = OWUI.icon(OWIcon.Kind.COIN, 40)
	_coin_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_coin_icon)
	_coin_label = OWUI.label("0", 38, OWTheme.GOLD)
	_coin_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_coin_label)
	var cap := OWUI.label("GALEÕES", 16, OWTheme.TEXT_DIM)
	cap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(cap)
	add_child(coin_pill)
	move_child(coin_pill, 0)
	coin_pill.position = Vector2(1190, 18)

	var timer_pill := PanelContainer.new()
	timer_pill.add_theme_stylebox_override("panel", OWTheme.pill_box(OWTheme.BORDER_LIGHT))
	timer_pill.custom_minimum_size = Vector2(300, 64)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 4)
	timer_pill.add_child(col)
	var trow := HBoxContainer.new()
	trow.add_theme_constant_override("separation", 12)
	trow.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(trow)
	_clock_icon = OWUI.icon(OWIcon.Kind.CLOCK, 38)
	trow.add_child(_clock_icon)
	_timer_label = OWUI.label("0:00", 38, OWTheme.TEXT)
	trow.add_child(_timer_label)
	_timer_bar = ProgressBar.new()
	_timer_bar.min_value = 0.0
	_timer_bar.max_value = 1.0
	_timer_bar.value = 1.0
	_timer_bar.show_percentage = false
	_timer_bar.custom_minimum_size = Vector2(0, 8)
	_timer_fill = OWTheme.bar_fill(OWTheme.GREEN)
	_timer_bar.add_theme_stylebox_override("fill", _timer_fill)
	col.add_child(_timer_bar)
	add_child(timer_pill)
	move_child(timer_pill, 0)
	timer_pill.position = Vector2(1430, 12)

	for p in [coin_pill, timer_pill]:
		OWFx.slide_in(p, Vector2(0, -90), 0.2, 0.6)


func set_coins(total: int) -> void:
	if total == _coins:
		return
	var from_value := _coins
	_coins = total
	if _coin_label == null:
		return
	OWFx.count_to(_coin_label, from_value, total, 0.45)
	OWFx.bump(_coin_label, 1.3)
	# "giro" da moeda
	OWFx.center_pivot(_coin_icon)
	var t := OWFx.tween(_coin_icon)
	t.tween_property(_coin_icon, "scale:x", -1.0, 0.18)
	t.tween_property(_coin_icon, "scale:x", 1.0, 0.18)


func set_time(left: float, total: float) -> void:
	if _timer_label == null:
		return
	_timer_bar.value = clampf(left / maxf(total, 1.0), 0.0, 1.0)
	_clock_icon.spin = (total - left) * TAU / 10.0
	var sec := int(ceil(left))
	if sec == _last_sec:
		return
	var first := _last_sec == -1
	_last_sec = sec
	_timer_label.text = "%d:%02d" % [floori(sec / 60.0), sec % 60]
	var color := OWTheme.TEXT
	var bar_color := OWTheme.GREEN
	if sec <= 10:
		color = OWTheme.RED
		bar_color = OWTheme.RED
	elif sec <= 30:
		color = OWTheme.ORANGE
		bar_color = OWTheme.ORANGE
	_timer_label.add_theme_color_override("font_color", color)
	_timer_fill.bg_color = bar_color
	if not first and sec <=10:
		OWFx.bump(_timer_label, 1.45, 0.3)
		_flash_screen(Color(1.0, 0.2, 0.25), 0.12)


# ================================================================ fila de pedidos (um cartão por cliente)

var _tickets: Dictionary = {}
var _ticket_row: HBoxContainer
var _player: Node
var _held_icon: TextureRect
var _held_name: Label
var _held_last := "?"
var _combo_value: Label
var _combo_bar: ProgressBar
var _combo_note: Label
var _combo_last := -1
var _dash_bar: ProgressBar
var _dash_fill: StyleBoxFlat
var _dash_note: Label
var _toast_tw: Tween


func _build_tickets() -> void:
	order_panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	order_panel.position = Vector2(14, 10)
	order_panel.size = Vector2(1130, 164)
	_ticket_row = HBoxContainer.new()
	_ticket_row.add_theme_constant_override("separation", 12)
	_ticket_row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ticket_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	order_panel.add_child(_ticket_row)
	var empty := OWUI.label("Aguardando clientes...", 28, OWTheme.TEXT_DIM)
	empty.name = "EmptyHint"
	empty.position = Vector2(20, 60)
	order_panel.add_child(empty)


func _make_ticket(c: Node) -> void:
	var id: int = c.get_instance_id()
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(300, 150)
	panel.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var special: bool = c.special
	panel.add_theme_stylebox_override("panel", OWTheme.panel_box(OWTheme.GOLD if special else OWTheme.BORDER_LIGHT))
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	panel.add_child(vb)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	vb.add_child(row)
	row.add_child(OWUI.item_icon(c.order_name, 76))
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 2)
	row.add_child(info)
	var head := "★ ESPECIAL" if special else "PEDIDO"
	info.add_child(OWUI.label(head, 16, OWTheme.GOLD if special else OWTheme.TEXT_DIM))
	var name_label := OWUI.label(c.order_name, 22, OWTheme.TEXT)
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(name_label)
	var reward := HBoxContainer.new()
	reward.add_theme_constant_override("separation", 6)
	reward.add_child(OWUI.icon(OWIcon.Kind.COIN, 22))
	reward.add_child(OWUI.label(str(c.reward), 24, OWTheme.GOLD))
	info.add_child(reward)
	var bar := ProgressBar.new()
	bar.min_value = 0.0
	bar.max_value = 1.0
	bar.value = 1.0
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 14)
	var fill := OWTheme.bar_fill(OWTheme.GREEN)
	bar.add_theme_stylebox_override("fill", fill)
	vb.add_child(bar)
	_ticket_row.add_child(panel)
	_tickets[id] = {"panel": panel, "bar": bar, "fill": fill}
	Sfx.play("pop", 1.2, -6.0)
	await get_tree().process_frame
	if is_instance_valid(panel):
		OWFx.pop_in(panel, 0.0, 0.7)


func _remove_ticket(id: int) -> void:
	var t: Dictionary = _tickets[id]
	_tickets.erase(id)
	var panel: Control = t["panel"]
	if not is_instance_valid(panel):
		return
	panel.pivot_offset = panel.size * 0.5
	var tw := OWFx.tween(panel)
	tw.set_parallel(true)
	tw.tween_property(panel, "scale", Vector2(0.6, 0.6), 0.25)
	tw.tween_property(panel, "modulate:a", 0.0, 0.25)
	tw.chain().tween_callback(panel.queue_free)


func _update_tickets() -> void:
	if _ticket_row == null:
		return
	var seen: Dictionary = {}
	for c in get_tree().get_nodes_in_group("customer"):
		if not is_instance_valid(c) or not c.waiting:
			continue
		var id: int = c.get_instance_id()
		seen[id] = true
		if not _tickets.has(id):
			_make_ticket(c)
		var t: Dictionary = _tickets[id]
		var panel: Control = t["panel"]
		var bar: ProgressBar = t["bar"]
		var fill: StyleBoxFlat = t["fill"]
		var ratio := clampf(c.patience_left / c.patience_duration, 0.0, 1.0)
		bar.value = ratio
		fill.bg_color = OWTheme.patience_color(ratio)
		if ratio < 0.25 and is_instance_valid(panel):
			var k := 0.5 + 0.5 * sin(_t * 14.0)
			panel.modulate = Color(1.0, 0.7 + 0.3 * (1.0 - k), 0.7 + 0.3 * (1.0 - k))
		elif is_instance_valid(panel):
			panel.modulate = Color.WHITE
	for id in _tickets.keys():
		if not seen.has(id):
			_remove_ticket(id)
	var hint := order_panel.get_node_or_null("EmptyHint")
	if hint != null:
		hint.visible = _tickets.is_empty()


func _ticket_center(id: int) -> Vector2:
	if _tickets.has(id):
		var p: Control = _tickets[id]["panel"]
		if is_instance_valid(p):
			return p.global_position + p.size * 0.5
	return Vector2(400, 90)


func on_order_delivered(id: int, reward: int, info: Dictionary) -> void:
	var at := _ticket_center(id)
	_show_stamp(at, "ENTREGUE!", OWTheme.GREEN)
	_flash_screen(OWTheme.GREEN, 0.14)
	var coin_pos := _coin_icon.global_position + _coin_icon.size * 0.5
	OWFx.burst(self, coin_pos, OWTheme.GOLD, 20, 260.0, 0.5)
	OWFx.world_popup(self, coin_pos + Vector2(0, 70), "+%d" % reward, OWTheme.GOLD, 36)
	if int(info.get("combo", 1)) >= 2 and _combo_value != null:
		OWFx.bump(_combo_value, 1.6, 0.4)


func on_order_lost(id: int) -> void:
	_show_stamp(_ticket_center(id), "PERDIDO!", OWTheme.RED)
	_flash_screen(OWTheme.RED, 0.28)
	OWFx.shake(order_panel, 14.0)


func _show_stamp(at: Vector2, text: String, color: Color) -> void:
	var l := Label.new()
	l.text = text
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 46)
	l.add_theme_color_override("font_color", color)
	l.add_theme_constant_override("outline_size", 12)
	l.z_index = 20
	add_child(l)
	l.size = Vector2(300, 70)
	l.position = at - l.size * 0.5
	l.pivot_offset = l.size * 0.5
	l.rotation = deg_to_rad(-8.0)
	l.scale = Vector2(2.2, 2.2)
	l.modulate.a = 0.0
	var t := OWFx.tween(l)
	t.set_parallel(true)
	t.tween_property(l, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(l, "modulate:a", 1.0, 0.08)
	t.chain().tween_property(l, "modulate:a", 0.0, 0.4).set_delay(0.7)
	t.chain().tween_callback(l.queue_free)


func toast(text: String, color: Color = OWTheme.TEXT) -> void:
	var existing := get_node_or_null("Toast")
	if existing != null:
		existing.queue_free()
	var pill := PanelContainer.new()
	pill.name = "Toast"
	pill.add_theme_stylebox_override("panel", OWTheme.pill_box(color))
	pill.add_child(OWUI.label(text, 26, color))
	pill.z_index = 15
	add_child(pill)
	pill.position = Vector2(580.0 - 260.0, 200.0)
	pill.size = Vector2(520, 50)
	var t := OWFx.tween(pill)
	t.tween_property(pill, "position:y", 214.0, 0.25).from(170.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(2.4)
	t.tween_property(pill, "modulate:a", 0.0, 0.4)
	t.tween_callback(pill.queue_free)


func _flash_screen(color: Color, strength: float = 0.15) -> void:
	if _flash == null or not is_instance_valid(_flash):
		return

	_flash.color = color
	_flash.modulate.a = 0.0
	_flash.visible = true

	var tw: Tween = OWFx.tween(_flash)
	tw.tween_property(_flash, "modulate:a", strength, 0.05)
	tw.tween_property(_flash, "modulate:a", 0.0, 0.20)


# ================================================================ painel inferior: item, combo, dash

func _build_bottom_bar() -> void:
	var y := 868.0
	# item carregado
	var held := PanelContainer.new()
	held.custom_minimum_size = Vector2(330, 150)
	var hrow := HBoxContainer.new()
	hrow.add_theme_constant_override("separation", 14)
	held.add_child(hrow)
	_held_icon = OWUI.item_icon("", 96)
	hrow.add_child(_held_icon)
	var hv := VBoxContainer.new()
	hv.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hrow.add_child(hv)
	hv.add_child(OWUI.label("SEGURANDO", 16, OWTheme.TEXT_DIM))
	_held_name = OWUI.label("Nada", 24, OWTheme.TEXT)
	_held_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_held_name.custom_minimum_size = Vector2(170, 0)
	hv.add_child(_held_name)
	add_child(held)
	held.position = Vector2(40, y)

	# combo
	var combo := PanelContainer.new()
	combo.custom_minimum_size = Vector2(300, 150)
	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 4)
	combo.add_child(cv)
	cv.add_child(OWUI.label("COMBO", 16, OWTheme.TEXT_DIM))
	_combo_value = OWUI.label("x1", 52, OWTheme.ORANGE)
	cv.add_child(_combo_value)
	_combo_bar = ProgressBar.new()
	_combo_bar.min_value = 0.0
	_combo_bar.max_value = 1.0
	_combo_bar.show_percentage = false
	_combo_bar.custom_minimum_size = Vector2(0, 10)
	_combo_bar.add_theme_stylebox_override("fill", OWTheme.bar_fill(OWTheme.ORANGE))
	cv.add_child(_combo_bar)
	_combo_note = OWUI.label("Entregue rápido para multiplicar", 15, OWTheme.TEXT_DIM)
	cv.add_child(_combo_note)
	add_child(combo)
	combo.position = Vector2(390, y)

	# dash
	var dash := PanelContainer.new()
	dash.custom_minimum_size = Vector2(340, 150)
	var dv := VBoxContainer.new()
	dv.add_theme_constant_override("separation", 8)
	dash.add_child(dv)
	var drow := HBoxContainer.new()
	drow.add_theme_constant_override("separation", 10)
	drow.add_child(OWUI.label("DASH", 22, OWTheme.TEXT))
	drow.add_child(OWUI.keycap("SHIFT", 16))
	dv.add_child(drow)
	_dash_bar = ProgressBar.new()
	_dash_bar.min_value = 0.0
	_dash_bar.max_value = 1.0
	_dash_bar.show_percentage = false
	_dash_bar.custom_minimum_size = Vector2(0, 16)
	_dash_fill = OWTheme.bar_fill(OWTheme.GREEN)
	_dash_bar.add_theme_stylebox_override("fill", _dash_fill)
	dv.add_child(_dash_bar)
	_dash_note = OWUI.label("Pronto!", 20, OWTheme.GREEN)
	dv.add_child(_dash_note)
	dv.add_child(OWUI.label("[M] música   [Esc] pausa", 15, OWTheme.TEXT_DIM))
	add_child(dash)
	dash.position = Vector2(710, y)

	for i in 3:
		var c: Control = [held, combo, dash][i]
		OWFx.slide_in(c, Vector2(0, 120), 0.3 + i * 0.1, 0.55)


func _update_bottom() -> void:
	if _held_icon == null:
		return
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player")
		if _player == null:
			return
	var held: String = _player.held_item
	if held != _held_last:
		_held_last = held
		_held_icon.texture = ItemDB.icon(held)
		_held_name.text = held if held != "" else "Nada"
		_held_name.add_theme_color_override("font_color", OWTheme.TEXT if held != "" else OWTheme.TEXT_DIM)
		_held_icon.modulate = Color.WHITE if held != "" else Color(1, 1, 1, 0.0)
		if held != "":
			OWFx.bump(_held_icon, 1.3, 0.3)
	var combo: int = _player.combo
	if combo != _combo_last:
		_combo_last = combo
		var mult := minf(1.0 + 0.25 * float(maxi(combo - 1, 0)), 3.0)
		_combo_value.text = "x%s" % ("%.2f" % mult).rstrip("0").rstrip(".") if combo > 0 else "x1"
		_combo_note.text = "%d entregas seguidas!" % combo if combo >= 2 else "Entregue rápido para multiplicar"
	_combo_bar.value = clampf(_player.combo_timer / _player.combo_window(), 0.0, 1.0) if combo > 0 else 0.0
	var ratio: float = _player.dash_ratio()
	_dash_bar.value = ratio
	var is_ready := ratio >= 1.0
	_dash_fill.bg_color = OWTheme.GREEN if is_ready else OWTheme.BORDER_LIGHT
	_dash_note.text = "Pronto!" if is_ready else "Recarregando..."
	_dash_note.add_theme_color_override("font_color", OWTheme.GREEN if is_ready else OWTheme.TEXT_DIM)


# ================================================================ dica de interação

func _setup_interaction_label() -> void:
	interaction_label.add_theme_stylebox_override("normal", OWTheme.pill_box(OWTheme.GOLD))
	interaction_label.visibility_changed.connect(func() -> void:
		if interaction_label.visible:
			_last_prompt = ""
			_update_prompt()
			interaction_label.scale = Vector2(0.7, 0.7)
			var t := OWFx.tween(interaction_label)
			t.tween_property(interaction_label, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT))


func _update_prompt() -> void:
	if not interaction_label.visible or interaction_label.text == _last_prompt:
		return
	_last_prompt = interaction_label.text
	interaction_label.reset_size()
	interaction_label.pivot_offset = interaction_label.size * 0.5
	interaction_label.position = Vector2(580.0 - interaction_label.size.x * 0.5, 765.0)


# ================================================================ painel lateral

func setup_level(level: LevelData) -> void:
	if level == null:
		return
	var side := VBoxContainer.new()
	side.add_theme_constant_override("separation", 18)
	side.custom_minimum_size = Vector2(690, 0)
	add_child(side)
	move_child(side, 0)
	side.position = Vector2(1190, 120)

	var recipes := PanelContainer.new()
	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 10)
	recipes.add_child(rv)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	head.add_child(OWUI.icon(OWIcon.Kind.SPARKLE, 26))
	head.add_child(OWUI.label("RECEITAS DA FASE %d" % level.level_number, 26, OWTheme.GOLD))
	rv.add_child(head)
	for r in level.recipes:
		var recipe: RecipeData = r
		if recipe == null:
			continue
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", OWTheme.box(OWTheme.PANEL_SOFT, OWTheme.BORDER, 12, 2, 12.0))
		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 6)
		card.add_child(cv)
		var top := HBoxContainer.new()
		top.add_theme_constant_override("separation", 10)
		top.add_child(OWUI.item_icon(recipe.output_item, 44))
		top.add_child(OWUI.label(recipe.recipe_name, 26, OWTheme.TEXT))
		top.add_child(OWUI.spacer())
		top.add_child(OWUI.icon(OWIcon.Kind.COIN, 24))
		top.add_child(OWUI.label(str(recipe.reward), 26, OWTheme.GOLD))
		cv.add_child(top)
		var chips := HFlowContainer.new()
		chips.add_theme_constant_override("h_separation", 8)
		for i in recipe.required_ingredients.size():
			if i > 0:
				chips.add_child(OWUI.label("+", 22, OWTheme.GOLD))
			chips.add_child(OWUI.item_chip(recipe.required_ingredients[i], 17))
		cv.add_child(chips)
		rv.add_child(card)
	side.add_child(recipes)

	var help := PanelContainer.new()
	var hv := VBoxContainer.new()
	hv.add_theme_constant_override("separation", 10)
	help.add_child(hv)
	hv.add_child(OWUI.label("COMO JOGAR", 22, OWTheme.TEXT_DIM))
	var rows := [["SETAS", "Mover o professor"], ["E", "Interagir (pegar, picar, entregar)"], ["SHIFT", "Dash rápido"], ["ESC", "Pausar o jogo"]]
	for rw in rows:
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 14)
		hb.add_child(OWUI.keycap(rw[0]))
		hb.add_child(OWUI.label(rw[1], 20, OWTheme.TEXT))
		hv.add_child(hb)
	side.add_child(help)
	OWFx.slide_in(side, Vector2(120, 0), 0.5, 0.6)


# ================================================================ contagem / pausa / resultado

func _setup_overlays() -> void:
	countdown_overlay.material = OWFx.blur_material(0.45)
	pause_overlay.material = OWFx.blur_material(0.5)

	var hint := OWUI.label("Pressione Esc para voltar", 20, OWTheme.TEXT_DIM)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.position = Vector2(0, 425)
	hint.size = Vector2(500, 30)
	pause_panel.add_child(hint)

	_result_dim = ColorRect.new()
	_result_dim.visible = false
	_result_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_result_dim.process_mode = Node.PROCESS_MODE_ALWAYS
	_result_dim.material = OWFx.blur_material(0.55)
	add_child(_result_dim)
	move_child(_result_dim, result_panel.get_index())

	pause_overlay.visibility_changed.connect(_on_pause_visibility)
	result_panel.visibility_changed.connect(_on_result_visibility)
	result_panel.pivot_offset = result_panel.size * 0.5


func countdown_pulse(color: Color) -> void:
	var ring := Panel.new()
	ring.process_mode = Node.PROCESS_MODE_ALWAYS
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var s := StyleBoxFlat.new()
	s.draw_center = false
	s.set_border_width_all(8)
	s.border_color = color
	s.set_corner_radius_all(160)
	s.anti_aliasing = true
	ring.add_theme_stylebox_override("panel", s)
	ring.size = Vector2(260, 260)
	ring.position = Vector2(960, 480) - ring.size * 0.5
	ring.pivot_offset = ring.size * 0.5
	ring.scale = Vector2(0.6, 0.6)
	countdown_overlay.add_child(ring)
	var t := OWFx.tween(ring)
	t.set_parallel(true)
	t.tween_property(ring, "scale", Vector2(2.1, 2.1), 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(ring, "modulate:a", 0.0, 0.7)
	t.chain().tween_callback(ring.queue_free)
	OWFx.burst(countdown_overlay, Vector2(960, 480), color, 16, 300.0, 0.5)


func _on_pause_visibility() -> void:
	if not pause_overlay.visible:
		return
	pause_overlay.modulate.a = 0.0
	OWFx.tween(pause_overlay).tween_property(pause_overlay, "modulate:a", 1.0, 0.2)
	OWFx.pop_in(pause_panel, 0.0, 0.85)


func _on_result_visibility() -> void:
	_result_dim.visible = result_panel.visible
	if not result_panel.visible:
		_result_built = false
		return
	if _result_built:
		return
	_result_built = true
	_build_result()


func _build_result() -> void:
	var stars := result_stars.text.count("★")
	result_stats.visible = false
	result_stars.visible = false

	_result_dim.modulate.a = 0.0
	OWFx.tween(_result_dim).tween_property(_result_dim, "modulate:a", 1.0, 0.3)
	OWFx.pop_in(result_panel, 0.0, 0.7)

	# Título
	if stars == 0:
		result_title.text = "NÃO FOI DESTA VEZ..."
		result_title.add_theme_color_override("font_color", OWTheme.RED)
	else:
		result_title.text = "FASE CONCLUÍDA!"
		result_title.add_theme_color_override("font_color", OWTheme.GOLD)
	result_title.pivot_offset = result_title.size * 0.5
	result_title.scale = Vector2(2.2, 2.2)
	var tt := OWFx.tween(result_title)
	tt.tween_property(result_title, "scale", Vector2.ONE, 0.4).set_delay(0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	# Estatísticas
	if _stats_box != null and is_instance_valid(_stats_box):
		_stats_box.queue_free()
	_stats_box = VBoxContainer.new()
	_stats_box.add_theme_constant_override("separation", 8)
	_stats_box.position = Vector2(100, 155)
	_stats_box.size = Vector2(500, 245)
	result_panel.add_child(_stats_box)

	var delay := 0.6
	for line in result_stats.text.split("\n"):
		var parts := line.split(": ")
		if parts.size() < 2:
			continue
		var row := HBoxContainer.new()
		row.add_child(OWUI.label(parts[0], 24, OWTheme.TEXT_DIM))
		row.add_child(OWUI.spacer())
		var value := OWUI.label("0" if parts[1].is_valid_int() else parts[1], 29, OWTheme.GOLD)
		row.add_child(value)
		_stats_box.add_child(row)
		row.modulate.a = 0.0
		OWFx.tween(row).tween_property(row, "modulate:a", 1.0, 0.3).set_delay(delay)
		if parts[1].is_valid_int():
			var target := int(parts[1])
			get_tree().create_timer(delay, true, false, true).timeout.connect(func() -> void:
				if is_instance_valid(value):
					OWFx.count_to(value, 0, target, 0.7))
		delay += 0.25

	# Estrelas
	if _stars_row != null and is_instance_valid(_stars_row):
		_stars_row.queue_free()
	_stars_row = HBoxContainer.new()
	_stars_row.add_theme_constant_override("separation", 18)
	_stars_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_stars_row.position = Vector2(160, 415)
	_stars_row.size = Vector2(380, 100)
	result_panel.add_child(_stars_row)
	var star_delay := delay + 0.3
	for i in 3:
		var star := OWUI.icon(OWIcon.Kind.STAR, 92, i < stars)
		_stars_row.add_child(star)
		star.pivot_offset = Vector2(46, 46)
		star.scale = Vector2.ZERO
		star.rotation = -0.8
		var st := OWFx.tween(star)
		st.set_parallel(true)
		st.tween_property(star, "scale", Vector2.ONE, 0.5).set_delay(star_delay).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		st.tween_property(star, "rotation", 0.0, 0.5).set_delay(star_delay)
		if i < stars:
			get_tree().create_timer(star_delay + 0.25, true, false, true).timeout.connect(func() -> void:
				Sfx.play("star", 1.0 + float(i) * 0.12)
				if is_instance_valid(star) and is_instance_valid(_stars_row):
					OWFx.burst(result_panel, _stars_row.position + star.position + Vector2(46, 46), OWTheme.GOLD, 18, 260.0, 0.5))
		star_delay += 0.4

	if stars > 0:
		get_tree().create_timer(delay + 0.3, true, false, true).timeout.connect(_confetti)

	# Botão
	continue_button.disabled = true
	continue_button.modulate.a = 0.0
	get_tree().create_timer(star_delay + 0.2, true, false, true).timeout.connect(func() -> void:
		if is_instance_valid(continue_button):
			continue_button.disabled = false
			OWFx.pop_in(continue_button, 0.0, 0.7)
			continue_button.grab_focus())


func _confetti() -> void:
	var p := CPUParticles2D.new()
	p.process_mode = Node.PROCESS_MODE_ALWAYS
	p.one_shot = true
	p.explosiveness = 0.9
	p.amount = 90
	p.lifetime = 3.0
	p.position = Vector2(960, -20)
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(700, 10)
	p.direction = Vector2(0, 1)
	p.spread = 25.0
	p.gravity = Vector2(0, 520)
	p.initial_velocity_min = 150.0
	p.initial_velocity_max = 420.0
	p.angular_velocity_min = -360.0
	p.angular_velocity_max = 360.0
	p.scale_amount_min = 6.0
	p.scale_amount_max = 12.0
	var g := Gradient.new()
	g.colors = PackedColorArray([OWTheme.GOLD, Color(0.75, 0.55, 1.0), OWTheme.GREEN, Color(1.0, 0.5, 0.7)])
	g.offsets = PackedFloat32Array([0.0, 0.33, 0.66, 1.0])
	p.color_initial_ramp = g
	add_child(p)
	p.emitting = true
	get_tree().create_timer(4.0, true, false, true).timeout.connect(p.queue_free)
