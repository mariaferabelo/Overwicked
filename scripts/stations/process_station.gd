extends StaticBody2D
## Bancada de processamento genérica: tábua (chop), fogão (cook), pilão (grind) e canteiro (grow).
## O pilão é ativo: aperte [E] várias vezes. O fogão pode queimar se você esquecer a comida.

const TITLES := {"chop": "TÁBUA DE PICAR", "cook": "FOGÃO", "grind": "PILÃO", "grow": "CANTEIRO"}
const WORKING := {"chop": "PICANDO...", "cook": "COZINHANDO...", "grind": "MOENDO", "grow": "CRESCENDO..."}
const PUT_ON := {"chop": "NA TÁBUA", "cook": "NO FOGÃO", "grind": "NO PILÃO", "grow": "NO CANTEIRO"}

@export_enum("chop", "cook", "grind", "grow") var kind: String = "chop"
@export var sprite_texture: Texture2D
@export var item_offset := Vector2(0, -30)
@export var bar_offset := Vector2(0, 62)
@export var burn_time := 9.0
@export var press_count := 8

@onready var sprite: Sprite2D = $Sprite
@onready var shape_node: CollisionShape2D = $CollisionShape2D
@onready var item_sprite: Sprite2D = $ItemSprite
@onready var plant_sprite: Sprite2D = $PlantSprite
@onready var progress_bar: ProgressBar = $ProgressBar

var held_input := ""
var output := ""
var processing := false
var finished := false
var burnt := false
var progress := 0.0
var duration := 3.0
var idle_after := 0.0

var _bar_fill: StyleBoxFlat
var _steam: CPUParticles2D
var _smoke: CPUParticles2D
var _fx_cd := 0.0
var _warn_cd := 0.0
var _t := 0.0


func _ready() -> void:
	StationUtil.fit(sprite, shape_node, sprite_texture, 0.92, 0.8, 4.0)
	_bar_fill = StationUtil.bar_setup(progress_bar, bar_offset)
	item_sprite.position = item_offset
	item_sprite.visible = false
	item_sprite.z_index = 4
	plant_sprite.visible = false
	plant_sprite.position = item_offset
	if kind == "cook" or kind == "grind":
		_steam = StationUtil.make_steam(self, item_offset + Vector2(0, -10))
	_smoke = StationUtil.make_steam(self, item_offset + Vector2(0, -10), Color(0.25, 0.22, 0.28, 0.8))


func _burn_enabled() -> bool:
	return kind == "cook" and ItemDB.burn_enabled and burn_time > 0.0


func _process(delta: float) -> void:
	_t += delta
	if processing:
		if kind != "grind":
			progress += delta / duration
			_work_fx(delta)
		_update_bar()
		_update_item_visual()
		if progress >= 1.0:
			_finish()
	elif finished and not burnt:
		_update_item_visual()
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


func _update_bar() -> void:
	progress_bar.visible = true
	progress_bar.value = clampf(progress, 0.0, 1.0)
	_bar_fill.bg_color = OWTheme.GOLD if kind != "grow" else OWTheme.GREEN


func _update_item_visual() -> void:
	if kind == "grow":
		plant_sprite.visible = true
		if finished:
			plant_sprite.texture = load("res://Assets/stations/plant_ready.png") as Texture2D
			plant_sprite.scale = Vector2.ONE * (1.0 + 0.05 * sin(_t * 4.0))
		elif progress < 0.3:
			plant_sprite.texture = load("res://Assets/stations/plant_seed.png") as Texture2D
			plant_sprite.scale = Vector2.ONE
		else:
			plant_sprite.texture = load("res://Assets/stations/plant_sprout.png") as Texture2D
			plant_sprite.scale = Vector2.ONE * (0.8 + 0.5 * progress)
		return
	item_sprite.visible = true
	if finished:
		item_sprite.position = item_offset + Vector2(0, -6.0 + 3.0 * sin(_t * 4.0))
		item_sprite.scale = Vector2.ONE * 0.85
		item_sprite.rotation = 0.0
	elif processing:
		item_sprite.position = item_offset + Vector2(randf_range(-1.5, 1.5), randf_range(-1.0, 1.0)) * (2.0 if kind == "chop" else 0.8)
		item_sprite.scale = Vector2.ONE * 0.8


func _work_fx(delta: float) -> void:
	_fx_cd -= delta
	match kind:
		"chop":
			if _fx_cd <= 0.0:
				_fx_cd = 0.45
				Sfx.play_varied("chop")
				OWFx.burst(self, item_offset, ItemDB.color_of(held_input), 5, 110.0, 0.22)
				StationUtil.squash(sprite, 0.04)
		"cook":
			if _steam != null:
				_steam.emitting = true
			if _fx_cd <= 0.0:
				_fx_cd = 1.2
				Sfx.play("sizzle", 1.0, -6.0)
		"grow":
			if _fx_cd <= 0.0:
				_fx_cd = 1.0
				OWFx.burst(self, item_offset + Vector2(0, -8), Color(0.6, 1.0, 0.6), 3, 60.0, 0.2)


func _start(item: String) -> void:
	held_input = item
	output = ItemDB.result_of(kind, item)
	duration = maxf(ItemDB.time_of(kind, item) * ShopData.process_time_mult(), 0.1)
	processing = true
	finished = false
	burnt = false
	progress = 0.0
	idle_after = 0.0
	_fx_cd = 0.0
	if kind != "grow":
		item_sprite.texture = ItemDB.icon(item)
	match kind:
		"cook":
			Sfx.play("sizzle")
		"grow":
			Sfx.play("plant")
		_:
			Sfx.play("pop")
	StationUtil.squash(sprite)
	_update_bar()
	_update_item_visual()


func _press() -> void:
	progress += 1.0 / float(maxi(press_count - ShopData.grind_presses_less(), 2))
	Sfx.play_varied("grind", 0.18)
	StationUtil.squash(sprite, 0.07)
	OWFx.burst(self, item_offset + Vector2(0, 10), Color(0.75, 0.92, 1.0), 4, 120.0, 0.22)
	if _steam != null:
		_steam.emitting = false
	_update_bar()
	_update_item_visual()
	if progress >= 1.0:
		_finish()


func _finish() -> void:
	processing = false
	finished = true
	progress = 1.0
	idle_after = 0.0
	if _steam != null:
		_steam.emitting = false
	progress_bar.visible = false
	if kind != "grow":
		item_sprite.texture = ItemDB.icon(output)
	Sfx.play("ready", 1.0, -4.0)
	OWFx.burst(self, item_offset, ItemDB.color_of(output), 14, 200.0, 0.4)
	StationUtil.squash(sprite, 0.1)
	_update_item_visual()


func _burn() -> void:
	burnt = true
	finished = true
	sprite.modulate = Color.WHITE
	progress_bar.visible = false
	item_sprite.texture = ItemDB.icon("Resíduo")
	Sfx.play("burn")
	_smoke.emitting = true
	OWFx.burst(self, item_offset, Color(0.3, 0.28, 0.34), 14, 180.0, 0.5)
	get_tree().call_group("hud", "toast", "Queimou! Jogue o resíduo na lixeira.", OWTheme.RED)


func _reset() -> void:
	held_input = ""
	output = ""
	processing = false
	finished = false
	burnt = false
	progress = 0.0
	idle_after = 0.0
	sprite.modulate = Color.WHITE
	progress_bar.visible = false
	item_sprite.visible = false
	plant_sprite.visible = false
	if _smoke != null:
		_smoke.emitting = false
	if _steam != null:
		_steam.emitting = false


func get_interaction_text(player) -> String:
	if processing:
		if kind == "grind":
			return "E - MOER!  (aperte várias vezes)  %d%%" % int(progress * 100.0)
		return "%s  %d%%" % [WORKING[kind], int(progress * 100.0)]
	if finished:
		if player.held_item != "":
			return "MÃOS OCUPADAS"
		if burnt:
			return "E - PEGAR RESÍDUO QUEIMADO"
		return "E - PEGAR " + output.to_upper()
	var held: String = player.held_item
	if held == "":
		return "%s - traga: %s" % [TITLES[kind], ", ".join(ItemDB.inputs_of(kind))]
	if ItemDB.can_process(kind, held):
		return "E - COLOCAR %s %s" % [held.to_upper(), PUT_ON[kind]]
	return "ISSO NÃO SERVE AQUI"


func interact(player) -> void:
	if processing:
		if kind == "grind":
			_press()
		return
	if finished:
		if player.held_item != "":
			Sfx.play("deny")
			return
		player.pick_up_item("Resíduo" if burnt else output)
		_reset()
		return
	var held: String = player.held_item
	if held == "":
		return
	if ItemDB.can_process(kind, held):
		player.drop_item()
		_start(held)
	else:
		Sfx.play("deny")
		StationUtil.squash(sprite, 0.05)
