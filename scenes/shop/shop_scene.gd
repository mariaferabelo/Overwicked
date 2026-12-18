extends Node2D
## Empório da Coruja Dourada: a lojinha de Hogsmeade onde os galeões viram melhorias.
## Todo o cenário é arte pronta (Assets/shop) com luzes, neve e poeira animadas por cima;
## a interface (quadro de preços, balão de fala) é montada em código.

const MAP_SCENE := "res://scenes/level_select/level_select.tscn"
const VENDOR_NAME := "Madame Ortência"
const VENDOR_POS := Vector2(352.0, 432.0)
const BOARD_POS := Vector2(980.0, 36.0)
const BOARD_SIZE := Vector2(890.0, 1008.0)

const WOOD_DARK := Color(0.15, 0.09, 0.08, 0.97)
const WOOD_CARD := Color(0.24, 0.15, 0.12, 0.98)
const WOOD_CARD_HOVER := Color(0.31, 0.2, 0.15, 0.98)
const PARCHMENT := Color(0.96, 0.89, 0.73)
const INK := Color(0.26, 0.15, 0.1)
const WAX_RED := Color(0.62, 0.14, 0.18)

const TIPS := [
	"Dê uma olhada nas Botas de Sete Léguas. Ninguém nunca reclamou de correr mais!",
	"Dizem que a Bolsa de Veludo se paga em poucas fases, querido.",
	"Cliente paciente é cliente feliz. Um chazinho ajuda bastante!",
	"Só olhando? Fique à vontade. A neve lá fora não vai embora tão cedo.",
	"Cuidado com o fogão! As Luvas de Dragão perdoam um pequeno descuido.",
]

var _tab := ShopData.TAB_CHARACTER
var _cards: Dictionary = {}
var _tab_lists: Dictionary = {}
var _tab_buttons: Dictionary = {}
var _scroll: ScrollContainer
var _wallet_label: Label
var _wallet_pill: Control
var _shown_galleons := 0
var _bubble: Label
var _vendor: Sprite2D
var _say_tween: Tween
var _idle_timer: Timer
var _ui: Control
var _glows: Array = []
var _talk_left := 0.0
var _frame_t := 0.0
var _blink_t := 2.0
var _t := 0.0
var _leaving := false
var _suppress_say := false
var _last_hover := ""


func _ready() -> void:
	_build_world()
	_build_ui()
	_shown_galleons = LevelProgress.galleons
	_wallet_label.text = str(_shown_galleons)
	_refresh_all()
	_say(_greeting())
	_idle_timer = Timer.new()
	_idle_timer.wait_time = 14.0
	_idle_timer.one_shot = false
	_idle_timer.timeout.connect(_on_idle)
	add_child(_idle_timer)
	_idle_timer.start()
	_focus_first_button.call_deferred()


# ================================================================ cenário

func _build_world() -> void:
	var bg := Sprite2D.new()
	bg.texture = load("res://Assets/shop/shop_bg.png")
	bg.centered = false
	add_child(bg)

	_build_snow()

	_vendor = Sprite2D.new()
	_vendor.texture = load("res://Assets/shop/vendor.png")
	_vendor.hframes = 3
	_vendor.centered = false
	_vendor.position = VENDOR_POS
	add_child(_vendor)

	var counter := Sprite2D.new()
	counter.texture = load("res://Assets/shop/shop_counter.png")
	counter.centered = false
	add_child(counter)

	# luzes (somam brilho por cima da arte)
	var glow_root := Node2D.new()
	add_child(glow_root)
	_add_glow(glow_root, Vector2(480, 560), 760.0, Color(1.0, 0.72, 0.42), 0.13, 0.7)
	_add_glow(glow_root, Vector2(96, 112), 380.0, Color(1.0, 0.72, 0.3), 0.55, 1.3)
	_add_glow(glow_root, Vector2(912, 112), 380.0, Color(1.0, 0.72, 0.3), 0.55, 1.1)
	_add_glow(glow_root, Vector2(824, 618), 220.0, Color(1.0, 0.62, 0.25), 0.7, 7.0)
	_add_glow(glow_root, Vector2(176, 224), 230.0, Color(0.62, 0.74, 1.0), 0.4, 0.9)
	var potion_colors := [
		Color(1.0, 0.4, 0.62), Color(0.4, 0.62, 1.0), Color(1.0, 0.86, 0.3),
		Color(0.7, 0.4, 1.0), Color(0.4, 1.0, 0.55), Color(0.4, 0.9, 1.0),
	]
	for i in potion_colors.size():
		_add_glow(glow_root, Vector2((76.0 + 24.0 * float(i)) * 4.0, 256.0), 130.0, potion_colors[i], 0.4, 1.6 + 0.3 * float(i))

	_build_dust()


func _add_glow(parent: Node, pos: Vector2, px: float, color: Color, alpha: float, speed: float) -> void:
	var s := OWFx.make_glow_sprite(pos, px, Color(color.r, color.g, color.b, alpha))
	parent.add_child(s)
	_glows.append([s, alpha, speed, randf() * TAU])


func _build_snow() -> void:
	var snow := CPUParticles2D.new()
	snow.texture = OWFx.glow_texture()
	snow.position = Vector2(136, 208)
	snow.amount = 26
	snow.lifetime = 3.6
	snow.preprocess = 3.0
	snow.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	snow.emission_rect_extents = Vector2(76, 2)
	snow.direction = Vector2(0.25, 1.0)
	snow.spread = 12.0
	snow.gravity = Vector2.ZERO
	snow.initial_velocity_min = 26.0
	snow.initial_velocity_max = 44.0
	snow.scale_amount_min = 0.07
	snow.scale_amount_max = 0.14
	snow.color = Color(1, 1, 1, 0.95)
	snow.color_ramp = OWFx.fade_gradient()
	add_child(snow)
	snow.emitting = true


func _build_dust() -> void:
	var dust := CPUParticles2D.new()
	dust.texture = OWFx.glow_texture()
	dust.position = Vector2(480, 560)
	dust.amount = 34
	dust.lifetime = 8.0
	dust.preprocess = 8.0
	dust.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	dust.emission_rect_extents = Vector2(440, 260)
	dust.direction = Vector2(0.2, -1.0)
	dust.spread = 30.0
	dust.gravity = Vector2.ZERO
	dust.initial_velocity_min = 5.0
	dust.initial_velocity_max = 14.0
	dust.scale_amount_min = 0.03
	dust.scale_amount_max = 0.07
	dust.color = Color(1.0, 0.86, 0.55, 0.7)
	dust.color_ramp = OWFx.fade_gradient()
	dust.material = OWFx.additive_material()
	add_child(dust)
	dust.emitting = true


func _process(delta: float) -> void:
	_t += delta
	if _vendor != null:
		_vendor.position.y = VENDOR_POS.y + sin(_t * 1.6) * 3.0
		if _talk_left > 0.0:
			_talk_left -= delta
			_frame_t -= delta
			if _frame_t <= 0.0:
				_frame_t = 0.11
				_vendor.frame = 0 if _vendor.frame == 2 else 2
			if _talk_left <= 0.0:
				_vendor.frame = 0
		else:
			_blink_t -= delta
			if _blink_t <= 0.0:
				if _vendor.frame == 1:
					_vendor.frame = 0
					_blink_t = randf_range(2.0, 4.5)
				else:
					_vendor.frame = 1
					_blink_t = 0.12
	for g in _glows:
		var s: Sprite2D = g[0]
		var base: float = g[1]
		var speed: float = g[2]
		var phase: float = g[3]
		s.modulate.a = base * (0.78 + 0.22 * sin(_t * speed + phase))


# ================================================================ interface

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	_ui = Control.new()
	_ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_ui)

	# título sobre a placa pendurada
	var title := Label.new()
	title.text = "Empório da Coruja Dourada"
	title.position = Vector2(288, 112)
	title.size = Vector2(512, 80)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 32)
	title.add_theme_color_override("font_color", Color(1.0, 0.9, 0.55))
	title.add_theme_color_override("font_outline_color", Color(0.12, 0.06, 0.08))
	title.add_theme_constant_override("outline_size", 8)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(title)

	_build_dialogue()
	_build_board()

	var vig := OWFx.vignette(0.55)
	_ui.add_child(vig)
	_ui.move_child(vig, 0)

	var fx_holder := Control.new()
	fx_holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	fx_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx_holder.name = "Fx"
	_ui.add_child(fx_holder)


func _build_dialogue() -> void:
	var box := PanelContainer.new()
	box.position = Vector2(56, 892)
	box.custom_minimum_size = Vector2(880, 150)
	box.size = Vector2(880, 150)
	var sb := OWTheme.box(PARCHMENT, Color(0.42, 0.26, 0.15), 18, 5, 22.0)
	sb.shadow_color = Color(0, 0, 0, 0.5)
	sb.shadow_size = 14
	sb.shadow_offset = Vector2(0, 6)
	box.add_theme_stylebox_override("panel", sb)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(box)

	_bubble = Label.new()
	_bubble.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_bubble.custom_minimum_size = Vector2(830, 90)
	_bubble.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bubble.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_bubble.add_theme_font_size_override("font_size", 27)
	_bubble.add_theme_color_override("font_color", INK)
	_bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(_bubble)

	var tag := PanelContainer.new()
	tag.position = Vector2(84, 858)
	var tsb := OWTheme.box(WAX_RED, Color(1.0, 0.83, 0.35), 10, 3, 0.0)
	tsb.content_margin_left = 18.0
	tsb.content_margin_right = 18.0
	tsb.content_margin_top = 4.0
	tsb.content_margin_bottom = 6.0
	tag.add_theme_stylebox_override("panel", tsb)
	tag.add_child(OWUI.label(VENDOR_NAME, 24, Color(1.0, 0.94, 0.8)))
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(tag)
	OWFx.slide_in(box, Vector2(0, 60), 0.15, 0.5)


func _build_board() -> void:
	var board := PanelContainer.new()
	board.position = BOARD_POS
	board.custom_minimum_size = BOARD_SIZE
	board.size = BOARD_SIZE
	var sb := OWTheme.box(WOOD_DARK, OWTheme.GOLD_DARK, 22, 5, 26.0)
	sb.shadow_color = Color(0, 0, 0, 0.55)
	sb.shadow_size = 22
	sb.shadow_offset = Vector2(0, 8)
	board.add_theme_stylebox_override("panel", sb)
	_ui.add_child(board)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	board.add_child(col)

	# --- cabeçalho: voltar + carteira
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	col.add_child(head)
	var back := Button.new()
	back.text = "◀  SAIR"
	back.custom_minimum_size = Vector2(190, 58)
	back.add_theme_font_size_override("font_size", 26)
	back.focus_mode = Control.FOCUS_NONE
	back.pressed.connect(_leave)
	head.add_child(back)
	head.add_child(OWUI.spacer())

	_wallet_pill = PanelContainer.new()
	_wallet_pill.add_theme_stylebox_override("panel", OWTheme.pill_box(OWTheme.GOLD))
	var wrow := HBoxContainer.new()
	wrow.add_theme_constant_override("separation", 10)
	wrow.alignment = BoxContainer.ALIGNMENT_CENTER
	wrow.add_child(OWUI.icon(OWIcon.Kind.COIN, 34))
	_wallet_label = OWUI.label("0", 34, OWTheme.GOLD)
	wrow.add_child(_wallet_label)
	wrow.add_child(OWUI.label("galeões", 20, OWTheme.TEXT_DIM))
	_wallet_pill.add_child(wrow)
	head.add_child(_wallet_pill)

	# --- abas
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 12)
	col.add_child(tabs)
	var tab_defs := [[ShopData.TAB_CHARACTER, "PERSONAGEM"], [ShopData.TAB_SKILL, "HABILIDADES"]]
	for td in tab_defs:
		var tab_id: String = td[0]
		var b := Button.new()
		b.text = td[1]
		b.custom_minimum_size = Vector2(0, 54)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 24)
		b.focus_mode = Control.FOCUS_NONE
		b.set_meta("no_scale", true)
		b.pressed.connect(_set_tab.bind(tab_id))
		tabs.add_child(b)
		_tab_buttons[tab_id] = b

	# --- lista de cartas (uma por aba)
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	col.add_child(_scroll)
	var holder := VBoxContainer.new()
	holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(holder)
	for td in tab_defs:
		var tab_id: String = td[0]
		var list := VBoxContainer.new()
		list.add_theme_constant_override("separation", 12)
		list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		holder.add_child(list)
		_tab_lists[tab_id] = list
		for it in ShopData.items_for_tab(tab_id):
			var d: Dictionary = it
			list.add_child(_make_card(d))
	_apply_tab_visuals()

	# --- dicas de teclado
	var hint := HBoxContainer.new()
	hint.add_theme_constant_override("separation", 10)
	hint.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(hint)
	var keys := [["↑ ↓", "escolher"], ["ENTER", "comprar"], ["A / D", "trocar aba"], ["ESC", "sair"]]
	for k in keys:
		hint.add_child(OWUI.keycap(k[0], 18))
		hint.add_child(OWUI.label(k[1], 18, OWTheme.TEXT_DIM))
		hint.add_child(Control.new())

	OWFx.slide_in(board, Vector2(160, 0), 0.2, 0.55)


func _make_card(d: Dictionary) -> PanelContainer:
	var id: String = d["id"]
	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_PASS
	var normal := OWTheme.box(WOOD_CARD, OWTheme.GOLD_DARK, 16, 2, 12.0)
	var hover := OWTheme.box(WOOD_CARD_HOVER, OWTheme.GOLD, 16, 3, 12.0)
	panel.add_theme_stylebox_override("panel", normal)
	panel.mouse_entered.connect(func() -> void:
		panel.add_theme_stylebox_override("panel", hover)
		_on_item_hover(id))
	panel.mouse_exited.connect(func() -> void:
		panel.add_theme_stylebox_override("panel", normal))

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	panel.add_child(row)

	# moldura do ícone
	var frame := PanelContainer.new()
	frame.custom_minimum_size = Vector2(88, 88)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_theme_stylebox_override("panel", OWTheme.box(Color(0.1, 0.06, 0.1), OWTheme.GOLD_DARK, 14, 2, 8.0))
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(ShopIcon.make(str(d["icon"]), 62.0))
	frame.add_child(center)
	row.add_child(frame)

	# texto
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 3)
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(info)
	var name_row := HBoxContainer.new()
	name_row.add_theme_constant_override("separation", 10)
	name_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info.add_child(name_row)
	name_row.add_child(OWUI.label(str(d["name"]), 26, OWTheme.TEXT))
	var lvl_label := OWUI.label("", 17, Color(1.0, 0.93, 0.7))
	var lvl_chip := PanelContainer.new()
	lvl_chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lvl_chip.add_theme_stylebox_override("panel", OWTheme.chip_box(Color(0.42, 0.24, 0.12, 0.95)))
	lvl_chip.add_child(lvl_label)
	name_row.add_child(lvl_chip)
	var desc := OWUI.label(str(d["desc"]), 18, OWTheme.TEXT_DIM)
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.custom_minimum_size = Vector2(300, 0)
	info.add_child(desc)
	var next_label := OWUI.label("", 20, OWTheme.GREEN)
	info.add_child(next_label)

	# preço + comprar
	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 8)
	right.custom_minimum_size = Vector2(236, 0)
	right.alignment = BoxContainer.ALIGNMENT_CENTER
	right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(right)
	var pips := HBoxContainer.new()
	pips.add_theme_constant_override("separation", 6)
	pips.alignment = BoxContainer.ALIGNMENT_END
	pips.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right.add_child(pips)
	var pip_nodes: Array[Panel] = []
	for i in ShopData.max_level(id):
		var pip := Panel.new()
		pip.custom_minimum_size = Vector2(16, 16)
		pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pips.add_child(pip)
		pip_nodes.append(pip)
	var buy_row := HBoxContainer.new()
	buy_row.add_theme_constant_override("separation", 10)
	buy_row.alignment = BoxContainer.ALIGNMENT_END
	buy_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right.add_child(buy_row)
	var price_chip := PanelContainer.new()
	price_chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	price_chip.add_theme_stylebox_override("panel", OWTheme.chip_box(Color(0.1, 0.06, 0.1, 0.95)))
	var price_row := HBoxContainer.new()
	price_row.add_theme_constant_override("separation", 5)
	price_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	price_row.add_child(OWUI.icon(OWIcon.Kind.COIN, 22))
	var price_label := OWUI.label("0", 24, OWTheme.GOLD)
	price_row.add_child(price_label)
	price_chip.add_child(price_row)
	buy_row.add_child(price_chip)
	var button := Button.new()
	button.text = "COMPRAR"
	button.custom_minimum_size = Vector2(140, 52)
	button.add_theme_font_size_override("font_size", 22)
	button.pressed.connect(_on_buy.bind(id))
	button.focus_entered.connect(func() -> void: _on_item_hover(id))
	buy_row.add_child(button)

	_cards[id] = {
		"panel": panel, "level": lvl_label, "next": next_label, "pips": pip_nodes,
		"price_chip": price_chip, "price": price_label, "button": button,
	}
	return panel


# ================================================================ estado das cartas

func _refresh_all() -> void:
	for id in _cards:
		_refresh_card(str(id))


func _refresh_card(id: String) -> void:
	var c: Dictionary = _cards[id]
	var lv := ShopData.level(id)
	var mx := ShopData.max_level(id)
	var maxed := lv >= mx

	var lvl_label: Label = c["level"]
	if mx == 1:
		lvl_label.text = "ADQUIRIDO" if lv > 0 else "ITEM ÚNICO"
	else:
		lvl_label.text = "NV %d/%d" % [lv, mx]

	var filled := OWTheme.box(OWTheme.GOLD, Color(0.4, 0.26, 0.05), 8, 2, 0.0)
	var empty := OWTheme.box(Color(0.1, 0.06, 0.1), OWTheme.GOLD_DARK, 8, 2, 0.0)
	var pips: Array = c["pips"]
	for i in pips.size():
		var pip: Panel = pips[i]
		pip.add_theme_stylebox_override("panel", filled if i < lv else empty)

	var next_label: Label = c["next"]
	var price_chip: Control = c["price_chip"]
	var price_label: Label = c["price"]
	var button: Button = c["button"]
	if maxed:
		next_label.text = "Máximo: " + ShopData.effect_text(id, mx)
		next_label.add_theme_color_override("font_color", OWTheme.GOLD)
		price_chip.visible = false
		button.text = "MÁXIMO"
		button.disabled = true
	else:
		var cost := ShopData.next_cost(id)
		next_label.text = "Próximo: " + ShopData.effect_text(id, lv + 1)
		next_label.add_theme_color_override("font_color", OWTheme.GREEN)
		price_chip.visible = true
		price_label.text = str(cost)
		var can_pay := LevelProgress.galleons >= cost
		price_label.add_theme_color_override("font_color", OWTheme.GOLD if can_pay else OWTheme.RED)
		button.text = "COMPRAR"
		button.disabled = false


func _apply_tab_visuals() -> void:
	for tab_id in _tab_lists:
		var list: Control = _tab_lists[tab_id]
		list.visible = tab_id == _tab
		var b: Button = _tab_buttons[tab_id]
		var active: bool = tab_id == _tab
		var sb := OWTheme.box(OWTheme.GOLD if active else Color(0.22, 0.13, 0.11), OWTheme.GOLD_DARK, 12, 3, 8.0)
		for state in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(state, sb)
		var fc := Color(0.2, 0.1, 0.04) if active else OWTheme.TEXT_DIM
		for cname in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			b.add_theme_color_override(cname, fc)


func _set_tab(tab_id: String, play_sound: bool = false) -> void:
	if tab_id == _tab or _leaving:
		return
	_tab = tab_id
	_apply_tab_visuals()
	_scroll.scroll_vertical = 0
	if play_sound:
		Sfx.play("pop")
	_focus_first_button()
	_last_hover = ""
	if _tab == ShopData.TAB_CHARACTER:
		_say("Para o próprio professor: botas, capas, luvas... Tudo de primeira!")
	else:
		_say("Habilidades! Caldeirão, facas, pilão e até como cobrar melhor dos clientes.")


func _focus_first_button() -> void:
	var items := ShopData.items_for_tab(_tab)
	if items.is_empty():
		return
	var d: Dictionary = items[0]
	var c: Dictionary = _cards[str(d["id"])]
	var button: Button = c["button"]
	_suppress_say = true
	button.grab_focus()
	_suppress_say = false


# ================================================================ compra e conversa

func _on_buy(id: String) -> void:
	if _leaving:
		return
	var c: Dictionary = _cards[id]
	var panel: Control = c["panel"]
	var before := LevelProgress.galleons
	var cost := ShopData.next_cost(id)
	var result := ShopData.buy(id)
	match result:
		"ok":
			Sfx.play("deliver")
			Sfx.play("star", 1.0, -4.0)
			var fx: Control = _ui.get_node("Fx")
			OWFx.burst(fx, panel.global_position + Vector2(panel.size.x - 150.0, panel.size.y * 0.5), OWTheme.GOLD, 18, 260.0, 0.7)
			OWFx.bump(panel, 1.04, 0.3)
			_update_wallet(before)
			_refresh_all()
			var line := _pick(["Negócio fechado! Esse vai render muito.", "Ah, um cliente de bom gosto!", "Excelente escolha, Professor! Que seja bem usado.", "Prontinho! Pode confiar, é da melhor qualidade."])
			if ShopData.is_maxed(id):
				line += " E olhe só: nível máximo! Nem eu tenho coisa melhor."
			_say(line)
		"poor":
			Sfx.play("deny")
			OWFx.shake(panel, 8.0)
			OWFx.shake(_wallet_pill, 6.0)
			_say("Hmm... faltam %d galeões. Venda mais algumas poções e volte, querido!" % (cost - before))
		_:
			Sfx.play("deny")
			_say("Esse você já tem no máximo, querido. Melhor que isso só no Beco Diagonal!")
	_last_hover = ""


func _update_wallet(previous: int) -> void:
	var now := LevelProgress.galleons
	OWFx.count_to(_wallet_label, previous, now, 0.5)
	_shown_galleons = now
	OWFx.bump(_wallet_pill, 1.12, 0.3)


func _on_item_hover(id: String) -> void:
	if _suppress_say or _leaving or id == _last_hover:
		return
	_last_hover = id
	var d := ShopData.get_def(id)
	if d.is_empty():
		return
	var line := str(d["say"])
	if ShopData.is_maxed(id):
		line += " (Esse você já tem no máximo!)"
	_say(line)


func _pick(options: Array) -> String:
	return str(options[randi() % options.size()])


func _greeting() -> String:
	if LevelProgress.galleons < 60:
		return "Boa noite, Professor! Hmm... a bolsa está levinha hoje. Faça algumas poções e volte, sim?"
	return "Boa noite, Professor! Cuidado com a neve na soleira. O que vai levar hoje?"


func _say(text: String) -> void:
	_bubble.text = text
	_bubble.visible_ratio = 0.0
	if _say_tween != null and _say_tween.is_valid():
		_say_tween.kill()
	var dur := clampf(float(text.length()) * 0.017, 0.35, 2.6)
	_say_tween = OWFx.tween(_bubble)
	_say_tween.tween_property(_bubble, "visible_ratio", 1.0, dur)
	_talk_left = dur
	if _idle_timer != null:
		_idle_timer.start()


func _on_idle() -> void:
	_last_hover = ""
	_say(_pick(TIPS))


# ================================================================ entrada / saída

func _unhandled_input(event: InputEvent) -> void:
	if _leaving:
		return
	if event.is_action_pressed("ui_cancel"):
		_leave()
		get_viewport().set_input_as_handled()
		return
	var key := event as InputEventKey
	if key != null and key.pressed and not key.echo:
		if key.keycode == KEY_A:
			_set_tab(ShopData.TAB_CHARACTER, true)
		elif key.keycode == KEY_D:
			_set_tab(ShopData.TAB_SKILL, true)


func _leave() -> void:
	if _leaving:
		return
	_leaving = true
	_say("Volte sempre, Professor! E não deixe o caldeirão queimar!")
	await get_tree().create_timer(0.9).timeout
	UIManager.change_scene(MAP_SCENE)
