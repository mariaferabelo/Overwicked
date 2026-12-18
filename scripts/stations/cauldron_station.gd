extends StaticBody2D
## Caldeirão: junte os ingredientes certos para preparar poções. Pode queimar se esquecido
## (nas fases com queima) e dá para tirar o último ingrediente de volta com as mãos vazias.

@export var recipe_name := "Poção do Amor"
@export var required_ingredients: Array[String] = ["Pétalas picadas", "Folhas cozidas"]
@export var output_item := "Poção do Amor"
@export var mixing_time := 5.0
@export var sprite_texture: Texture2D
@export var burn_time := 12.0

var available_recipes: Array[RecipeData] = []
var active_recipe: RecipeData = null
var ingredients_in_cauldron: Array[String] = []
var processing := false
var finished := false
var burnt := false
var progress := 0.0
var idle_after := 0.0

@onready var sprite: Sprite2D = $Sprite
@onready var shape_node: CollisionShape2D = $CollisionShape2D
@onready var progress_bar: ProgressBar = $ProgressBar
@onready var item_sprite: Sprite2D = $ItemSprite

var _bar_fill: StyleBoxFlat
var _liquid: Polygon2D
var _bubbles: CPUParticles2D
var _glow: Sprite2D
var _t := 0.0
var _bubble_cd := 0.0
var _warn_cd := 0.0


func _ready() -> void:
	StationUtil.fit(sprite, shape_node, sprite_texture, 0.85, 0.72, 10.0)
	_bar_fill = StationUtil.bar_setup(progress_bar, Vector2(0, 88))
	item_sprite.visible = false
	item_sprite.z_index = 4

	_glow = OWFx.make_glow_sprite(Vector2(0, 46), 230.0, Color(1.0, 0.6, 0.2, 0.45))
	_glow.z_index = -1
	add_child(_glow)

	_liquid = Polygon2D.new()
	var pts := PackedVector2Array()
	for i in 24:
		var a := TAU * i / 24.0
		pts.append(Vector2(-2 + cos(a) * 47.0, -30 + sin(a) * 8.0))
	_liquid.polygon = pts
	_liquid.visible = false
	_liquid.z_index = 1
	add_child(_liquid)

	_bubbles = CPUParticles2D.new()
	_bubbles.texture = OWFx.glow_texture()
	_bubbles.position = Vector2(-2, -30)
	_bubbles.amount = 12
	_bubbles.lifetime = 1.3
	_bubbles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_bubbles.emission_rect_extents = Vector2(34, 3)
	_bubbles.direction = Vector2(0, -1)
	_bubbles.spread = 20.0
	_bubbles.gravity = Vector2(0, 20)
	_bubbles.initial_velocity_min = 25.0
	_bubbles.initial_velocity_max = 65.0
	_bubbles.scale_amount_min = 0.15
	_bubbles.scale_amount_max = 0.4
	_bubbles.color = Color(0.5, 1.0, 0.5, 0.9)
	_bubbles.color_ramp = OWFx.fade_gradient()
	_bubbles.material = OWFx.additive_material()
	_bubbles.emitting = false
	_bubbles.z_index = 2
	add_child(_bubbles)


func configure_recipes(recipes: Array[RecipeData]) -> void:
	available_recipes = recipes.duplicate()
	active_recipe = null
	if not available_recipes.is_empty():
		var first_recipe: RecipeData = available_recipes[0]
		recipe_name = first_recipe.recipe_name
		required_ingredients = first_recipe.required_ingredients.duplicate()
		output_item = first_recipe.output_item
		mixing_time = max(first_recipe.mixing_time * ShopData.mix_time_mult(), 0.1)


func configure_recipe(recipe: RecipeData) -> void:
	available_recipes.clear()
	available_recipes.append(recipe)
	_apply_recipe(recipe)


func _apply_recipe(recipe: RecipeData) -> void:
	active_recipe = recipe
	recipe_name = recipe.recipe_name
	required_ingredients = recipe.required_ingredients.duplicate()
	output_item = recipe.output_item
	mixing_time = max(recipe.mixing_time * ShopData.mix_time_mult(), 0.1)


func _burn_enabled() -> bool:
	return ItemDB.burn_enabled and burn_time > 0.0


func _mix_color() -> Color:
	if ingredients_in_cauldron.is_empty():
		return Color(0.3, 0.85, 0.35)
	var c := Color(0, 0, 0, 0)
	for ing in ingredients_in_cauldron:
		c += ItemDB.color_of(ing)
	c = c / float(ingredients_in_cauldron.size())
	return Color(c.r, c.g, c.b, 1.0)


func _process(delta: float) -> void:
	_t += delta
	_glow.modulate.a = 0.4 + 0.1 * sin(_t * 7.0) + 0.05 * sin(_t * 13.0)

	if processing:
		progress += delta
		progress_bar.visible = true
		progress_bar.value = min(progress / mixing_time, 1.0)
		_bar_fill.bg_color = OWTheme.GOLD
		var target := ItemDB.color_of(output_item)
		_liquid.color = _mix_color().lerp(target, progress / mixing_time) * (0.9 + 0.1 * sin(_t * 9.0))
		_liquid.visible = true
		_bubbles.color = _liquid.color.lightened(0.3)
		_bubbles.amount = 22
		_bubbles.emitting = true
		_bubble_cd -= delta
		if _bubble_cd <= 0.0:
			_bubble_cd = 0.7
			Sfx.play_varied("bubble", 0.2)
		if progress >= mixing_time:
			_finish()
	elif finished and not burnt:
		item_sprite.position = Vector2(0, -92.0 + 4.0 * sin(_t * 4.0))
		if _burn_enabled():
			idle_after += delta
			var ratio := idle_after / (burn_time * ShopData.burn_time_mult())
			progress_bar.visible = true
			progress_bar.value = 1.0 - ratio
			_bar_fill.bg_color = OWTheme.ORANGE.lerp(OWTheme.RED, ratio)
			if ratio > 0.55:
				_warn_cd -= delta
				var blink := 0.5 + 0.5 * sin(_t * 16.0)
				sprite.modulate = Color(1.0, 1.0 - 0.45 * blink, 1.0 - 0.45 * blink)
				if _warn_cd <= 0.0:
					_warn_cd = 0.8
					Sfx.play("warn")
			if ratio >= 1.0:
				_burn()


func _finish() -> void:
	processing = false
	finished = true
	progress = mixing_time
	idle_after = 0.0
	progress_bar.visible = false
	_bubbles.amount = 10
	item_sprite.texture = ItemDB.icon(output_item)
	item_sprite.visible = true
	item_sprite.scale = Vector2.ONE * 1.1
	_liquid.color = ItemDB.color_of(output_item)
	Sfx.play("ready")
	OWFx.burst(self, Vector2(0, -60), ItemDB.color_of(output_item), 26, 280.0, 0.5)
	StationUtil.squash(sprite, 0.08)


func _burn() -> void:
	burnt = true
	sprite.modulate = Color.WHITE
	progress_bar.visible = false
	item_sprite.texture = ItemDB.icon("Resíduo")
	_liquid.color = Color(0.12, 0.1, 0.14)
	_bubbles.emitting = false
	Sfx.play("burn")
	OWFx.burst(self, Vector2(0, -50), Color(0.3, 0.28, 0.34), 18, 220.0, 0.6)
	get_tree().call_group("hud", "toast", "A poção queimou! Jogue o resíduo na lixeira.", OWTheme.RED)


func get_interaction_text(player) -> String:
	if processing:
		return "PREPARANDO %s  %d%%" % [output_item.to_upper(), int(progress / mixing_time * 100.0)]
	if finished:
		if player.held_item != "":
			return "MÃOS OCUPADAS"
		if burnt:
			return "E - PEGAR RESÍDUO QUEIMADO"
		return "E - PEGAR " + output_item.to_upper()
	if player.held_item == "":
		if ingredients_in_cauldron.is_empty():
			return "CALDEIRÃO VAZIO - adicione ingredientes"
		return "E - TIRAR " + ingredients_in_cauldron[-1].to_upper() + "  (%d no caldeirão)" % ingredients_in_cauldron.size()
	if ingredients_in_cauldron.has(player.held_item):
		return "INGREDIENTE JÁ ADICIONADO"
	if _can_accept_ingredient(player.held_item):
		return "E - COLOCAR " + str(player.held_item).to_upper()
	return "INGREDIENTE INCOMPATÍVEL"


func interact(player) -> void:
	if processing:
		return
	if finished:
		if player.held_item == "":
			player.pick_up_item("Resíduo" if burnt else output_item)
			_reset_cauldron()
		else:
			Sfx.play("deny")
		return
	var held: String = player.held_item
	if held == "":
		if not ingredients_in_cauldron.is_empty():
			var back: String = ingredients_in_cauldron.pop_back()
			player.pick_up_item(back)
			_refresh_liquid()
		return
	if _can_accept_ingredient(held):
		ingredients_in_cauldron.append(held)
		player.drop_item()
		Sfx.play("pop")
		OWFx.burst(self, Vector2(0, -34), ItemDB.color_of(held), 10, 160.0, 0.35)
		StationUtil.squash(sprite, 0.06)
		_refresh_liquid()
		_try_start_recipe()
	else:
		Sfx.play("deny")


func _refresh_liquid() -> void:
	_liquid.visible = not ingredients_in_cauldron.is_empty()
	_liquid.color = _mix_color()
	_bubbles.color = _mix_color().lightened(0.3)
	_bubbles.amount = 8
	_bubbles.emitting = not ingredients_in_cauldron.is_empty()


func _can_accept_ingredient(ingredient: String) -> bool:
	if ingredient == "" or ingredients_in_cauldron.has(ingredient):
		return false
	if available_recipes.is_empty():
		return required_ingredients.has(ingredient)
	var candidate: Array = ingredients_in_cauldron.duplicate()
	candidate.append(ingredient)
	for recipe in available_recipes:
		if _is_possible_partial_recipe(candidate, recipe.required_ingredients):
			return true
	return false


func _is_possible_partial_recipe(current: Array, required: Array[String]) -> bool:
	if current.size() > required.size():
		return false
	for ingredient in current:
		if not required.has(ingredient):
			return false
	return true


func _try_start_recipe() -> void:
	if available_recipes.is_empty():
		if _ingredients_match(required_ingredients):
			active_recipe = null
			processing = true
			progress = 0.0
		return
	for recipe in available_recipes:
		if _ingredients_match(recipe.required_ingredients):
			_apply_recipe(recipe)
			processing = true
			progress = 0.0
			return


func _ingredients_match(required: Array[String]) -> bool:
	if required.size() != ingredients_in_cauldron.size():
		return false
	for ingredient in required:
		if not ingredients_in_cauldron.has(ingredient):
			return false
	return true


func _reset_cauldron() -> void:
	active_recipe = null
	ingredients_in_cauldron.clear()
	processing = false
	finished = false
	burnt = false
	progress = 0.0
	idle_after = 0.0
	sprite.modulate = Color.WHITE
	progress_bar.visible = false
	item_sprite.visible = false
	_liquid.visible = false
	_bubbles.emitting = false
