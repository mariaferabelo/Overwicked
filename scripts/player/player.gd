extends CharacterBody2D
## Mago confeiteiro de poções: anda, carrega um item, dá dash (Shift) e acumula combos.

const SPEED := 270.0
const ACCEL := 2600.0
const FRICTION := 3000.0
const DASH_SPEED := 780.0
const DASH_TIME := 0.16
const DASH_COOLDOWN := 1.1
const BASE_ORDER_SCORE := 100
const MAX_PATIENCE_BONUS := 50
const COMBO_WINDOW := 16.0
const MAX_MULTIPLIER := 3.0

var held_item := ""
var coins := 0
var completed_orders := 0
var lost_orders := 0
var score := 0
var combo := 0
var best_combo := 0
var combo_timer := 0.0

@export var coin_label: Label

@onready var sprite: Sprite2D = $Sprite
@onready var held_root: Node2D = $HeldItem
@onready var held_icon: Sprite2D = $HeldItem/Icon

var _anim_t := 0.0
var _t := 0.0
var _dash_left := 0.0
var _dash_cd := 0.0
var _dash_dir := Vector2.DOWN
var _shift_prev := false
var _trail_cd := 0.0
var _dust: CPUParticles2D
var _pop_tween: Tween


func _ready() -> void:
	add_to_group("player")
	held_root.visible = false
	_dust = CPUParticles2D.new()
	_dust.texture = OWFx.glow_texture()
	_dust.position = Vector2(0, 0)
	_dust.amount = 8
	_dust.lifetime = 0.45
	_dust.local_coords = false
	_dust.direction = Vector2(0, -1)
	_dust.spread = 60.0
	_dust.gravity = Vector2.ZERO
	_dust.initial_velocity_min = 10.0
	_dust.initial_velocity_max = 30.0
	_dust.scale_amount_min = 0.15
	_dust.scale_amount_max = 0.32
	_dust.color = Color(0.9, 0.8, 0.7, 0.55)
	_dust.color_ramp = OWFx.fade_gradient()
	_dust.emitting = false
	add_child(_dust)
	_update_coin_label()


## Valores já com as melhorias da loja aplicadas.
func move_speed() -> float:
	return SPEED * ShopData.speed_mult()


func dash_cooldown() -> float:
	return DASH_COOLDOWN * ShopData.dash_cooldown_mult()


func combo_window() -> float:
	return COMBO_WINDOW + ShopData.combo_window_bonus()


func dash_ratio() -> float:
	return clampf(1.0 - _dash_cd / dash_cooldown(), 0.0, 1.0)


func _physics_process(delta: float) -> void:
	var dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	_dash_cd = maxf(_dash_cd - delta, 0.0)

	var shift := Input.is_physical_key_pressed(KEY_SHIFT)
	var shift_pressed := shift and not _shift_prev
	_shift_prev = shift

	if _dash_left > 0.0:
		_dash_left -= delta
		velocity = _dash_dir * DASH_SPEED
		_trail_cd -= delta
		if _trail_cd <= 0.0:
			_trail_cd = 0.035
			_spawn_trail()
	else:
		if dir != Vector2.ZERO:
			velocity = velocity.move_toward(dir * move_speed(), ACCEL * delta)
		else:
			velocity = velocity.move_toward(Vector2.ZERO, FRICTION * delta)
		if shift_pressed and _dash_cd <= 0.0:
			var d := dir if dir != Vector2.ZERO else _facing_vector()
			_start_dash(d)
	move_and_slide()
	_update_anim(delta, dir)


func _facing_vector() -> Vector2:
	if sprite.frame >= 8:
		return Vector2.LEFT if sprite.flip_h else Vector2.RIGHT
	if sprite.frame >= 4:
		return Vector2.UP
	return Vector2.DOWN


func _start_dash(d: Vector2) -> void:
	_dash_left = DASH_TIME
	_dash_cd = dash_cooldown()
	_dash_dir = d.normalized()
	Sfx.play("dash")
	OWFx.burst(get_parent(), position + Vector2(0, -20), Color(1.0, 0.85, 0.35) if ShopData.has_gold_trail() else Color(0.8, 0.7, 1.0), 10, 160.0, 0.35)


func _spawn_trail() -> void:
	var ghost := Sprite2D.new()
	ghost.texture = sprite.texture
	ghost.hframes = sprite.hframes
	ghost.vframes = sprite.vframes
	ghost.frame = sprite.frame
	ghost.flip_h = sprite.flip_h
	ghost.scale = sprite.scale
	ghost.modulate = Color(1.0, 0.82, 0.3, 0.6) if ShopData.has_gold_trail() else Color(0.65, 0.55, 1.0, 0.5)
	ghost.z_index = -1
	get_parent().add_child(ghost)
	ghost.global_position = sprite.global_position
	var t := OWFx.tween(ghost)
	t.tween_property(ghost, "modulate:a", 0.0, 0.25)
	t.tween_callback(ghost.queue_free)


func _update_anim(delta: float, dir: Vector2) -> void:
	var moving := velocity.length() > 25.0
	var row := 0
	if moving:
		var v := velocity
		if absf(v.x) > absf(v.y):
			row = 2
			sprite.flip_h = v.x < 0.0
		elif v.y < 0.0:
			row = 1
		else:
			row = 0
		_anim_t += delta * (11.0 if _dash_left <= 0.0 else 18.0)
	else:
		_anim_t = 0.0
		row = int(sprite.frame / 4)
	sprite.frame = row * 4 + (int(_anim_t) % 4)
	_dust.emitting = moving


func _process(delta: float) -> void:
	_t += delta
	if combo_timer > 0.0:
		combo_timer -= delta
		if combo_timer <= 0.0:
			combo = 0
	if held_root.visible:
		held_root.position.y = -92.0 + 3.0 * sin(_t * 5.0)


func pick_up_item(item_name: String) -> void:
	if held_item != "":
		return
	held_item = item_name
	held_icon.texture = ItemDB.icon(item_name)
	held_root.visible = true
	held_root.scale = Vector2(0.3, 0.3)
	if _pop_tween != null and _pop_tween.is_valid():
		_pop_tween.kill()
	_pop_tween = OWFx.tween(held_root)
	_pop_tween.tween_property(held_root, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Sfx.play("pickup")


func get_item_icon(_item_name: String) -> String:
	return ""


func drop_item() -> void:
	held_item = ""
	held_root.visible = false


func add_coins(amount: int) -> void:
	coins += amount
	_update_coin_label()


func register_completed_order(amount: int, patience_ratio: float) -> Dictionary:
	completed_orders += 1
	add_coins(amount)
	if combo_timer > 0.0:
		combo += 1
	else:
		combo = 1
	best_combo = maxi(best_combo, combo)
	combo_timer = combo_window()
	var mult := minf(1.0 + 0.25 * float(combo - 1), MAX_MULTIPLIER)
	var bonus := int(round(clampf(patience_ratio, 0.0, 1.0) * MAX_PATIENCE_BONUS))
	var gained := int(round(float(BASE_ORDER_SCORE + bonus) * mult))
	score += gained
	OWFx.world_popup(get_parent(), position + Vector2(0, -120), "+%d pts" % gained, OWTheme.GREEN, 26)
	if combo >= 2:
		Sfx.play("combo")
		OWFx.world_popup(get_parent(), position + Vector2(0, -160), "COMBO x%d" % combo, OWTheme.ORANGE, 30)
	return {"gained": gained, "combo": combo, "mult": mult}


func register_lost_order() -> void:
	lost_orders += 1
	combo = 0
	combo_timer = 0.0


func _update_coin_label() -> void:
	get_tree().call_group("hud", "set_coins", coins)
	if coin_label != null:
		coin_label.text = "Galeões: " + str(coins)
