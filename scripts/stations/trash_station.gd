extends StaticBody2D
## Lixeira: descarte itens errados ou queimados.

@export var sprite_texture: Texture2D

@onready var sprite: Sprite2D = $Sprite
@onready var shape_node: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	StationUtil.fit(sprite, shape_node, sprite_texture, 0.85, 0.8, 4.0)


func get_interaction_text(player) -> String:
	if player.held_item != "":
		return "E - JOGAR FORA " + str(player.held_item).to_upper()
	return "LIXEIRA"


func interact(player) -> void:
	if player.held_item == "":
		return
	OWFx.burst(self, Vector2(0, -30), Color(0.6, 1.0, 0.6), 10, 150.0, 0.3)
	player.drop_item()
	Sfx.play("trash")
	StationUtil.squash(sprite, 0.1)
