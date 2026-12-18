extends Node

const MemorySceneRes := preload("res://scenes/memory/memory_scene.tscn")

@export var timer_label: Label
@export var result_panel: Panel
@export var result_stats: Label
@export var result_stars: Label
@export var result_level: Label
@export var continue_button: Button
@export var countdown_overlay: Control
@export var countdown_title: Label
@export var countdown_number: Label
@export var countdown_subtitle: Label
@export var pause_overlay: Control
@export var pause_button: Button
@export var player: CharacterBody2D
@export var customer: Node
@export var cauldron: Node
@export var level_data: LevelData

var time_left := 0.0
var total_time := 0.0
var game_over := false
var countdown_active := false
var transition_in_progress := false
var memory_active := false


func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("game_manager")
	var pending_path := LevelProgress.consume_level_path()
	if pending_path != "":
		var loaded_level = load(pending_path)
		if loaded_level is LevelData:
			level_data = loaded_level
	
	var ui := get_node("../UI")
	ui.get_node("PauseButton").pressed.connect(toggle_pause)
	ui.get_node("PauseOverlay/PausePanel/ResumeButton").pressed.connect(toggle_pause)
	ui.get_node("PauseOverlay/PausePanel/RestartButton").pressed.connect(_on_restart_button_pressed)
	ui.get_node("PauseOverlay/PausePanel/MenuButton").pressed.connect(_on_menu_button_pressed)
	continue_button.pressed.connect(_on_continue_button_pressed)

	if level_data == null:
		push_error("GameManager: nenhum LevelData foi configurado.")
		return

	total_time = level_data.duration + ShopData.extra_time()
	time_left = total_time

	ItemDB.burn_enabled = level_data.burn_enabled
	_apply_level_stations()

	if customer != null:
		customer.setup_level(level_data, player)

	_apply_level_recipes()
	get_tree().call_group("hud", "setup_level", level_data)

	update_timer()
	_start_countdown()


const ALL_STATIONS := ["CratePetalas", "CrateFolhas", "CrateSementes", "CrateCogumelos", "CrateCristais", "CratePenas",
	"Chopping", "Mortar", "Stove", "Planter", "Cauldron", "Bench", "Trash"]


func _apply_level_stations():
	# Cada fase lista as bancadas que existem nela (lista vazia = todas).
	if level_data.stations.is_empty():
		return
	var world := get_node_or_null("../World")
	if world == null:
		return
	for station_name in ALL_STATIONS:
		if level_data.stations.has(station_name):
			continue
		var node := world.get_node_or_null(station_name)
		if node != null:
			node.queue_free()


func _apply_level_recipes():
	if cauldron == null or level_data.recipes.is_empty():
		return

	var recipe: RecipeData = level_data.recipes[0]
	if cauldron.has_method("configure_recipes"):
		cauldron.configure_recipes(level_data.recipes)
	elif cauldron.has_method("configure_recipe"):
		cauldron.configure_recipe(recipe)

func _process(delta):
	if game_over or countdown_active or get_tree().paused:
		return
	if game_over or countdown_active:
		return

	time_left -= delta

	if time_left <= 0:
		time_left = 0
		end_level()
		return

	update_timer()


func update_timer():
	if timer_label == null:
		return

	var seconds := int(ceil(time_left))
	timer_label.text = "TEMPO: " + str(seconds)
	if level_data != null:
		get_tree().call_group("hud", "set_time", time_left, total_time)


func calculate_stars() -> int:
	if player.completed_orders >= level_data.three_star_orders:
		return 3
	if player.completed_orders >= level_data.two_star_orders:
		return 2
	if player.completed_orders >= level_data.one_star_orders:
		return 1
	return 0


func end_level():
	game_over = true

	var stars := calculate_stars()
	LevelProgress.register_result(level_data.level_number, stars)
	LevelProgress.add_galleons(player.coins)   # guarda os galeões da fase na carteira (usados na loja)

	get_tree().paused = true

	var is_last_level := level_data.next_level_path == ""
	var finale_just_unlocked := false
	if is_last_level and stars > 0:
		finale_just_unlocked = LevelProgress.unlock_finale()

	result_stats.text = (
		"Pedidos concluídos: " + str(player.completed_orders) + "\n"
		+ "Pedidos perdidos: " + str(player.lost_orders) + "\n"
		+ "Galeões guardados: " + str(player.coins) + "\n"
		+ "Melhor combo: " + str(player.best_combo) + "\n"
		+ "Pontuação: " + str(player.score)
		+ ("\nO desfecho da história foi liberado!" if finale_just_unlocked else "")
	)
	Sfx.play("win" if stars > 0 else "lose")

	if result_stars != null:
		result_stars.text = "★".repeat(stars) + "☆".repeat(3 - stars)

	if result_level != null:
		result_level.text = "FASE " + str(level_data.level_number)

	if continue_button != null:
		if level_data.next_level_path != "":
			continue_button.text = "PRÓXIMA FASE"
		elif _should_play_finale():
			continue_button.text = "VER O FINAL"
		else:
			continue_button.text = "JOGAR NOVAMENTE"

	result_panel.visible = true


func _on_continue_button_pressed():
	if transition_in_progress:
		return

	if _should_play_finale():
		transition_in_progress = true
		_play_finale()
		return

	transition_in_progress = true
	get_tree().paused = false

	if level_data.next_level_path != "":
		var next_path := level_data.next_level_path
		LevelProgress.set_next_level(next_path)
		call_deferred("_change_to_next_level")
	else:
		call_deferred("_restart_current_level")


## O desfecho toca automaticamente na primeira vez em que a última fase é vencida.
func _should_play_finale() -> bool:
	return level_data.next_level_path == "" and calculate_stars() > 0 and not LevelProgress.finale_seen


func _play_finale() -> void:
	var data := load("res://resources/memories/%s.tres" % LevelProgress.FINALE_ID) as MemoryData
	if data == null:
		push_warning("Desfecho não encontrado.")
		transition_in_progress = false
		return
	result_panel.visible = false
	var scene := MemorySceneRes.instantiate()
	get_parent().add_child(scene)
	scene.play(data, true)
	await scene.finished
	scene.queue_free()
	LevelProgress.mark_finale_seen()
	get_tree().paused = false
	UIManager.change_scene("res://scenes/level_select/level_select.tscn")


func _change_to_next_level():
	UIManager.change_scene("res://scenes/main.tscn")


func _restart_current_level():
	# A cena principal é reutilizada por todas as fases. Sem guardar o recurso atual,
	# um replay de uma fase carregada dinamicamente voltaria indevidamente para a Fase 1.
	if level_data != null and level_data.resource_path != "":
		LevelProgress.set_next_level(level_data.resource_path)

	UIManager.reload_scene()


func _start_countdown():
	countdown_active = true
	_set_gameplay_enabled(false)

	if countdown_overlay != null:
		countdown_overlay.visible = true

	if countdown_title != null:
		countdown_title.text = "PREPARE-SE"

	if countdown_subtitle != null:
		countdown_subtitle.text = _get_recipe_countdown_text()

	for value in [3, 2, 1]:
		await _show_countdown_number(str(value))

	if countdown_title != null:
		countdown_title.text = "A LOJA ABRIU!"

	if countdown_subtitle != null:
		countdown_subtitle.text = "Atenda os clientes e prepare as poções!"

	await _show_countdown_number("VAI!", 0.4)

	if countdown_overlay != null:
		var fade := create_tween()
		fade.tween_property(countdown_overlay, "modulate:a", 0.0, 0.3)
		await fade.finished
		countdown_overlay.visible = false
		countdown_overlay.modulate.a = 1.0

	countdown_active = false
	_set_gameplay_enabled(true)


func _get_recipe_countdown_text() -> String:
	if level_data == null or level_data.recipes.is_empty():
		return "A loja vai abrir..."

	var recipe_names: Array[String] = []
	for recipe in level_data.recipes:
		if recipe != null:
			recipe_names.append(recipe.recipe_name)

	if recipe_names.is_empty():
		return "A loja vai abrir..."

	var text := "Receitas da fase: " + " • ".join(recipe_names)
	if level_data.tip != "":
		text += "\n" + level_data.tip
	return text


func _show_countdown_number(value: String, hold: float = 0.62):
	if countdown_number == null:
		await get_tree().create_timer(1.0).timeout
		return

	var tint := OWTheme.GOLD
	match value:
		"3": tint = OWTheme.ORANGE
		"2": tint = OWTheme.YELLOW
		"1": tint = OWTheme.GREEN
	countdown_number.add_theme_color_override("font_color", tint)
	get_tree().call_group("hud", "countdown_pulse", tint)
	Sfx.play("go" if value == "VAI!" else "count")

	countdown_number.text = value
	countdown_number.scale = Vector2(0.65, 0.65)
	countdown_number.modulate.a = 0.2

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(countdown_number, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(countdown_number, "modulate:a", 1.0, 0.18)
	await tween.finished
	await get_tree().create_timer(hold).timeout


func _set_gameplay_enabled(enabled: bool):
	if player != null:
		player.set_physics_process(enabled)
		player.set_process_input(enabled)
		var interaction_area := player.get_node_or_null("InteractionArea")
		if interaction_area != null:
			interaction_area.set_process(enabled)

	if customer != null and customer.has_method("set_active"):
		customer.set_active(enabled)


func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		toggle_pause()
		get_viewport().set_input_as_handled()


func toggle_pause():
	if game_over or countdown_active or transition_in_progress or memory_active:
		return

	var should_pause := not get_tree().paused
	get_tree().paused = should_pause

	if pause_overlay != null:
		pause_overlay.visible = should_pause

	if pause_button != null:
		pause_button.text = "VOLTAR" if should_pause else "PAUSE"


## Reinicia a fase atual a partir do menu de pausa (os galeões desta tentativa não são guardados).
func _on_restart_button_pressed():
	if transition_in_progress or game_over:
		return

	transition_in_progress = true
	get_tree().paused = false
	call_deferred("_restart_current_level")


func _on_menu_button_pressed():
	get_tree().paused = false
	UIManager.change_scene("res://scenes/level_select/level_select.tscn")


## Chamado pelo cliente ao entregar um pedido especial. Pausa o jogo, toca a memória e retoma.
func play_memory(id: String) -> void:
	if memory_active or game_over:
		return

	var data := load("res://resources/memories/%s.tres" % id) as MemoryData
	if data == null:
		push_warning("Memória não encontrada: " + id)
		return

	memory_active = true
	var first_time := LevelProgress.discover_memory(id)

	get_tree().paused = true
	var scene := MemorySceneRes.instantiate()
	get_parent().add_child(scene)
	scene.play(data, first_time)
	await scene.finished
	scene.queue_free()

	get_tree().paused = false
	memory_active = false
