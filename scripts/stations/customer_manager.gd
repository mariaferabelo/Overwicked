extends Node2D
## Gerencia a fila de clientes: vários ao mesmo tempo, conforme a fase.

const CustomerScene := preload("res://scenes/stations/customer.tscn")

var pool: Array[Dictionary] = []
var player: Node = null
var patience := 30.0
var max_customers := 1
var spawn_interval := 8.0
var active := false

var _slot_positions: Array[Vector2] = []
var _slots: Array = []
var _spawn_cd := 1.0
var _skin_cursor := 0


func _ready() -> void:
	y_sort_enabled = true


func setup_level(level: LevelData, player_ref: Node) -> void:
	player = player_ref
	pool.clear()
	for o in level.orders:
		pool.append(o.duplicate(true))
	patience = level.customer_patience * ShopData.patience_mult()
	max_customers = clampi(level.max_customers, 1, 3)
	spawn_interval = level.spawn_interval
	_skin_cursor = randi() % 5

	var ys: Array = [310.0]
	if max_customers == 2:
		ys = [225.0, 395.0]
	elif max_customers == 3:
		ys = [140.0, 310.0, 480.0]
	_slot_positions.clear()
	_slots.clear()
	for y in ys:
		_slot_positions.append(Vector2(1030.0, float(y)))
		_slots.append(null)

	var spot_tex := load("res://Assets/stations/spot.png") as Texture2D
	for p in _slot_positions:
		var s := Sprite2D.new()
		s.texture = spot_tex
		s.position = p + Vector2(0, 8)
		s.scale = Vector2(1.1, 1.1)
		s.z_index = -5
		add_child(s)
	_spawn_cd = 1.0


func set_active(value: bool) -> void:
	active = value
	for c in _slots:
		if is_instance_valid(c):
			c.active = value


func _process(delta: float) -> void:
	if not active or pool.is_empty() or _slots.is_empty():
		return
	var count := _count()
	if count >= max_customers:
		return
	if count == 0:
		_spawn_cd = minf(_spawn_cd, 1.0)
	_spawn_cd -= delta
	if _spawn_cd <= 0.0:
		_spawn_customer()
		_spawn_cd = spawn_interval


func _count() -> int:
	var n := 0
	for c in _slots:
		if is_instance_valid(c):
			n += 1
	return n


func _spawn_customer() -> void:
	var free_slots: Array[int] = []
	for i in _slots.size():
		if not is_instance_valid(_slots[i]):
			free_slots.append(i)
	if free_slots.is_empty():
		return
	var slot: int = free_slots[randi() % free_slots.size()]

	var on_screen: Array[String] = []
	for c in _slots:
		if is_instance_valid(c):
			on_screen.append(c.order_name)
	var candidates: Array[Dictionary] = []
	for o in pool:
		var is_special: bool = str(o.get("easter_egg", "")) != ""
		if is_special and on_screen.has(str(o.get("name", ""))):
			continue
		candidates.append(o)
	if candidates.is_empty():
		candidates = pool
	var order: Dictionary = candidates[randi() % candidates.size()]

	var c := CustomerScene.instantiate()
	_skin_cursor += 1
	c.setup(order, patience, player, _skin_cursor, _slot_positions[slot])
	c.active = active
	c.delivered.connect(_on_delivered)
	c.finished.connect(_on_finished)
	add_child(c)
	_slots[slot] = c


func _on_delivered(c: Node) -> void:
	if str(c.order.get("easter_egg", "")) != "":
		pool.erase(c.order)


func _on_finished(c: Node) -> void:
	for i in _slots.size():
		if _slots[i] == c:
			_slots[i] = null
