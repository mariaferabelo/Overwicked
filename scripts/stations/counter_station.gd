extends StaticBody2D
## Bancada de apoio: guarda um item para você pegar depois.

@export var sprite_texture: Texture2D

@onready var sprite: Sprite2D = $Sprite
@onready var shape_node: CollisionShape2D = $CollisionShape2D
@onready var item_sprite: Sprite2D = $ItemSprite

var stored := ""
var _t := 0.0


func _ready() -> void:
	StationUtil.fit(sprite, shape_node, sprite_texture, 0.92, 0.8, 4.0)
	item_sprite.position = Vector2(0, -30)
	item_sprite.visible = false
	item_sprite.z_index = 4


func _process(delta: float) -> void:
	_t += delta
	if stored != "":
		item_sprite.position.y = -32.0 + 2.5 * sin(_t * 3.0)


func get_interaction_text(player) -> String:
	if stored != "":
		if player.held_item == "":
			return "E - PEGAR " + stored.to_upper()
		return "BANCADA OCUPADA"
	if player.held_item != "":
		return "E - GUARDAR " + str(player.held_item).to_upper()
	return "BANCADA DE APOIO - guarde um item aqui"


func interact(player) -> void:
	if stored != "":
		if player.held_item == "":
			player.pick_up_item(stored)
			stored = ""
			item_sprite.visible = false
			StationUtil.squash(sprite, 0.05)
		else:
			Sfx.play("deny")
	elif player.held_item != "":
		stored = player.held_item
		player.drop_item()
		item_sprite.texture = ItemDB.icon(stored)
		item_sprite.visible = true
		Sfx.play("drop")
		StationUtil.squash(sprite, 0.05)
