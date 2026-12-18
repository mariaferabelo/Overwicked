extends StaticBody2D
## Cliente: chega, mostra o pedido num balão, perde a paciência e vai embora.

signal delivered(customer)
signal finished(customer)

enum State { ARRIVING, WAITING, LEAVING }

var state := State.ARRIVING
var order: Dictionary = {}
var order_name := ""
var reward := 0
var special := false
var patience_duration := 30.0
var patience_left := 30.0
var active := true
var player: Node = null
var slot_pos := Vector2.ZERO
var skin_index := 0

var waiting: bool:
	get:
		return state == State.WAITING

@onready var sprite: Sprite2D = $Sprite
@onready var bubble: Node2D = $Bubble
@onready var icon: Sprite2D = $Bubble/Icon
@onready var patience_bar: ProgressBar = $PatienceBar

var _fill: StyleBoxFlat
var _t := 0.0
var _angry := false
var _hop_tween: Tween


func setup(order_data: Dictionary, patience: float, player_ref: Node, skin: int, slot_position: Vector2) -> void:
	order = order_data
	order_name = str(order_data.get("name", ""))
	reward = int(round(float(order_data.get("reward", 10)) * ShopData.reward_mult()))
	special = bool(order_data.get("special", false))
	patience_duration = maxf(patience, 5.0)
	patience_left = patience_duration
	player = player_ref
	skin_index = skin
	slot_pos = slot_position


func _ready() -> void:
	add_to_group("customer")
	sprite.texture = load("res://Assets/chars/customer_%d.png" % (skin_index % 5)) as Texture2D
	sprite.frame = 0
	icon.texture = ItemDB.icon(order_name)
	patience_bar.size = Vector2(76, 10)
	patience_bar.position = Vector2(-38, -184)
	patience_bar.min_value = 0.0
	patience_bar.max_value = 1.0
	patience_bar.value = 1.0
	patience_bar.show_percentage = false
	_fill = OWTheme.bar_fill(OWTheme.GREEN)
	patience_bar.add_theme_stylebox_override("fill", _fill)
	bubble.visible = false
	patience_bar.visible = false
	if special:
		var star := OWUI.icon(OWIcon.Kind.STAR, 26)
		star.position = Vector2(26, -22)
		bubble.add_child(star)

	position = slot_pos + Vector2(150, 0)
	modulate.a = 0.0
	var t := OWFx.tween(self)
	t.set_parallel(true)
	t.tween_property(self, "position", slot_pos, 0.8).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "modulate:a", 1.0, 0.4)
	t.chain().tween_callback(_on_arrived)
	Sfx.play("arrive", 1.0, -4.0)
	_walk_bob(0.8)


func _walk_bob(dur: float) -> void:
	var t := OWFx.tween(sprite)
	var steps := int(dur / 0.16)
	for i in steps:
		t.tween_property(sprite, "position:y", -50.0, 0.08)
		t.tween_property(sprite, "position:y", -45.0, 0.08)


func _on_arrived() -> void:
	state = State.WAITING
	bubble.visible = true
	patience_bar.visible = true
	bubble.scale = Vector2.ZERO
	var t := OWFx.tween(bubble)
	t.tween_property(bubble, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Sfx.play("pop")


func _process(delta: float) -> void:
	_t += delta
	if state != State.WAITING:
		return
	bubble.position.y = -128.0 + 3.0 * sin(_t * 3.0)
	if active:
		patience_left -= delta
	var ratio := clampf(patience_left / patience_duration, 0.0, 1.0)
	patience_bar.value = ratio
	_fill.bg_color = OWTheme.patience_color(ratio)
	var now_angry := ratio < 0.35
	if now_angry != _angry:
		_angry = now_angry
		sprite.frame = 1 if _angry else 0
	if ratio < 0.2:
		sprite.position.x = sin(_t * 40.0) * 1.5
	if patience_left <= 0.0:
		_lose()


func get_interaction_text(player_ref) -> String:
	if state != State.WAITING:
		return "..."
	if player_ref.held_item == order_name:
		return "E - ENTREGAR " + order_name.to_upper()
	if player_ref.held_item != "":
		return "NÃO É ISSO QUE ELE PEDIU"
	return "CLIENTE QUER: " + order_name.to_upper()


func interact(player_ref) -> void:
	if state != State.WAITING:
		return
	if player_ref.held_item != order_name:
		Sfx.play("deny")
		var t := OWFx.tween(bubble)
		t.tween_property(bubble, "rotation", 0.2, 0.05)
		t.tween_property(bubble, "rotation", -0.2, 0.08)
		t.tween_property(bubble, "rotation", 0.0, 0.05)
		return

	player_ref.drop_item()
	state = State.LEAVING
	var ratio := clampf(patience_left / patience_duration, 0.0, 1.0)
	var info: Dictionary = player_ref.register_completed_order(reward, ratio)
	get_tree().call_group("hud", "on_order_delivered", get_instance_id(), reward, info)
	Sfx.play("deliver")
	sprite.frame = 0
	sprite.position.x = 0.0
	patience_bar.visible = false
	OWFx.burst(self, Vector2(0, -90), OWTheme.GOLD, 22, 260.0, 0.5)
	var hop := OWFx.tween(sprite)
	hop.tween_property(sprite, "position:y", -75.0, 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	hop.tween_property(sprite, "position:y", -45.0, 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	var bt := OWFx.tween(bubble)
	bt.tween_property(bubble, "scale", Vector2(1.3, 1.3), 0.12)
	bt.tween_property(bubble, "scale", Vector2.ZERO, 0.2)
	delivered.emit(self)

	var egg: String = str(order.get("easter_egg", ""))
	if egg != "":
		var gm := get_tree().get_first_node_in_group("game_manager")
		if gm != null and gm.has_method("play_memory"):
			gm.call_deferred("play_memory", egg)
	await get_tree().create_timer(0.8, false).timeout
	_leave()


func _lose() -> void:
	state = State.LEAVING
	if player != null and player.has_method("register_lost_order"):
		player.register_lost_order()
	get_tree().call_group("hud", "on_order_lost", get_instance_id())
	Sfx.play("fail")
	sprite.frame = 1
	sprite.position.x = 0.0
	patience_bar.visible = false
	bubble.visible = false
	OWFx.burst(self, Vector2(0, -80), OWTheme.RED, 14, 200.0, 0.4)
	await get_tree().create_timer(0.5, false).timeout
	_leave()


func _leave() -> void:
	state = State.LEAVING
	var t := OWFx.tween(self)
	t.set_parallel(true)
	t.tween_property(self, "position", slot_pos + Vector2(160, 0), 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property(self, "modulate:a", 0.0, 0.7)
	_walk_bob(0.8)
	t.chain().tween_callback(func() -> void:
		finished.emit(self)
		queue_free())
