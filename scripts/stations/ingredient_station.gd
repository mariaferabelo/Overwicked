extends StaticBody2D
## Caixa de ingredientes: pegue o ingrediente ou devolva o que está carregando.

@export var ingredient_name := "Pétalas"
@export var sprite_texture: Texture2D

@onready var sprite: Sprite2D = $Sprite
@onready var shape_node: CollisionShape2D = $CollisionShape2D
@onready var tag: Sprite2D = $Tag


func _ready() -> void:
	StationUtil.fit(sprite, shape_node, sprite_texture, 0.92, 0.82, 2.0)
	tag.texture = ItemDB.icon(ingredient_name)
	tag.position = Vector2(0, 20)
	tag.scale = Vector2(0.55, 0.55)


func get_interaction_text(player) -> String:
	if player.held_item == "":
		return "E - PEGAR " + ingredient_name.to_upper()
	if player.held_item == ingredient_name:
		return "E - DEVOLVER " + ingredient_name.to_upper()
	return "MÃOS OCUPADAS"


func interact(player) -> void:
	if player.held_item == "":
		player.pick_up_item(ingredient_name)
		StationUtil.squash(sprite, 0.1)
		OWFx.burst(self, Vector2(0, -34), ItemDB.color_of(ingredient_name), 6, 120.0, 0.25)
	elif player.held_item == ingredient_name:
		player.drop_item()
		Sfx.play("drop")
		StationUtil.squash(sprite, 0.06)
	else:
		Sfx.play("deny")
