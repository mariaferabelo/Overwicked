class_name RecipeBook
extends Control
## Livro de receitas: lista as poções de todas as fases (as das fases bloqueadas aparecem como "???").

signal closed

const LEVEL_PATHS := [
	"res://resources/levels/level_01.tres",
	"res://resources/levels/level_02.tres",
	"res://resources/levels/level_03.tres",
	"res://resources/levels/level_04.tres",
	"res://resources/levels/level_05.tres",
	"res://resources/levels/level_06.tres",
]

var _panel: PanelContainer
var _closing := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.material = OWFx.blur_material(0.55)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	dim.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed:
			close())

	_panel = PanelContainer.new()
	_panel.add_theme_stylebox_override("panel", OWTheme.panel_box(OWTheme.GOLD))
	_panel.position = Vector2(360, 110)
	_panel.size = Vector2(1200, 860)
	add_child(_panel)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 14)
	_panel.add_child(root)

	var head := HBoxContainer.new()
	head.alignment = BoxContainer.ALIGNMENT_CENTER
	head.add_theme_constant_override("separation", 14)
	head.add_child(OWUI.icon(OWIcon.Kind.SPARKLE, 34))
	head.add_child(OWUI.label("LIVRO DE RECEITAS", 46, OWTheme.GOLD))
	head.add_child(OWUI.icon(OWIcon.Kind.SPARKLE, 34))
	root.add_child(head)

	var sub := OWUI.label("Todas as poções que o professor sabe preparar", 22, OWTheme.TEXT_DIM)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(sub)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 12)
	scroll.add_child(list)

	var seen: Dictionary = {}
	var delay := 0.1
	for path in LEVEL_PATHS:
		var level := load(path) as LevelData
		if level == null:
			continue
		var unlocked := LevelProgress.is_unlocked(level.level_number)
		for r in level.recipes:
			var recipe: RecipeData = r
			if recipe == null or seen.has(recipe.recipe_name):
				continue
			seen[recipe.recipe_name] = true
			var card := _make_card(recipe, level.level_number, unlocked)
			list.add_child(card)
			card.modulate.a = 0.0
			var t := OWFx.tween(card)
			t.tween_property(card, "modulate:a", 1.0, 0.35).set_delay(0.3 + delay)
			delay += 0.08

	var close_btn := Button.new()
	close_btn.text = "FECHAR  (Esc)"
	close_btn.custom_minimum_size = Vector2(300, 64)
	close_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close_btn.pressed.connect(close)
	root.add_child(close_btn)

	dim.modulate.a = 0.0
	OWFx.tween(dim).tween_property(dim, "modulate:a", 1.0, 0.25)
	OWFx.pop_in(_panel, 0.05, 0.85)
	close_btn.grab_focus()


func _make_card(recipe: RecipeData, level_number: int, unlocked: bool) -> Control:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", OWTheme.box(OWTheme.PANEL_SOFT, OWTheme.BORDER if unlocked else Color(0.25, 0.22, 0.32), 14, 2, 16.0))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	card.add_child(row)

	var left := VBoxContainer.new()
	left.custom_minimum_size = Vector2(300, 0)
	var icon := OWUI.item_icon(recipe.output_item, 64)
	if not unlocked:
		icon.modulate = Color(0.1, 0.1, 0.12, 0.9)
	row.add_child(icon)
	row.move_child(icon, 0)
	row.add_child(left)
	left.add_child(OWUI.label(recipe.recipe_name if unlocked else "???", 30, OWTheme.GOLD if unlocked else OWTheme.TEXT_DIM))
	left.add_child(OWUI.label("Fase %d" % level_number, 20, OWTheme.TEXT_DIM))

	var mid := HFlowContainer.new()
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mid.add_theme_constant_override("h_separation", 8)
	mid.add_theme_constant_override("v_separation", 8)
	row.add_child(mid)

	if unlocked:
		for i in recipe.required_ingredients.size():
			if i > 0:
				mid.add_child(OWUI.label("+", 26, OWTheme.GOLD))
			mid.add_child(OWUI.item_chip(recipe.required_ingredients[i], 18))
	else:
		mid.add_child(OWUI.icon(OWIcon.Kind.LOCK, 34))
		mid.add_child(OWUI.label("Conquiste a Fase %d para descobrir" % maxi(level_number - 1, 1), 20, OWTheme.TEXT_DIM))

	var reward := HBoxContainer.new()
	reward.add_theme_constant_override("separation", 8)
	reward.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	reward.add_child(OWUI.icon(OWIcon.Kind.COIN, 30))
	reward.add_child(OWUI.label(str(recipe.reward) if unlocked else "?", 30, OWTheme.GOLD))
	row.add_child(reward)
	return card


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()


func close() -> void:
	if _closing:
		return
	_closing = true
	var t := OWFx.tween(self)
	t.set_parallel(true)
	t.tween_property(self, "modulate:a", 0.0, 0.2)
	t.tween_property(_panel, "scale", Vector2(0.9, 0.9), 0.2)
	await t.finished
	closed.emit()
	queue_free()
