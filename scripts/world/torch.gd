extends Node2D
## Tocha decorativa com brilho tremulando e faíscas.

var _glow: Sprite2D
var _t := 0.0
var _seed := 0.0


func _ready() -> void:
	_seed = randf() * 50.0
	z_index = -2
	var s := Sprite2D.new()
	s.texture = load("res://Assets/stations/torch.png") as Texture2D
	add_child(s)
	_glow = OWFx.make_glow_sprite(Vector2(0, -34), 240.0, Color(1.0, 0.65, 0.25, 0.5))
	add_child(_glow)
	var p := CPUParticles2D.new()
	p.texture = OWFx.glow_texture()
	p.position = Vector2(0, -30)
	p.amount = 8
	p.lifetime = 0.9
	p.direction = Vector2(0, -1)
	p.spread = 25.0
	p.gravity = Vector2(0, -30)
	p.initial_velocity_min = 15.0
	p.initial_velocity_max = 40.0
	p.scale_amount_min = 0.12
	p.scale_amount_max = 0.3
	p.color = Color(1.0, 0.7, 0.25)
	p.color_ramp = OWFx.fade_gradient()
	p.material = OWFx.additive_material()
	add_child(p)


func _process(delta: float) -> void:
	_t += delta
	_glow.modulate.a = 0.5 * (1.0 + 0.25 * sin(_t * 9.0 + _seed) + 0.15 * sin(_t * 17.0 + _seed))
