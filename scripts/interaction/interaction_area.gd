extends Area2D

@onready var interaction_label: Label = get_node("../../../UI/InteractionLabel")

var nearby_stations: Array[Node2D] = []
var current_station: Node2D = null
var highlighted_station: Node2D = null


func _process(_delta):
	_update_current_station()

	if current_station == null:
		interaction_label.visible = false
		return

	interaction_label.visible = true
	if current_station.has_method("get_interaction_text"):
		interaction_label.text = current_station.call("get_interaction_text", get_parent())

	if Input.is_action_just_pressed("interact") and current_station.has_method("interact"):
		current_station.call("interact", get_parent())


func _on_body_entered(body):
	if body is Node2D and body.is_in_group("interactable") and not nearby_stations.has(body):
		nearby_stations.append(body)
		_update_current_station()


func _on_body_exited(body):
	if body is Node2D:
		nearby_stations.erase(body)
		if body == highlighted_station:
			_set_highlight(body, false)
		_update_current_station()


func _update_current_station():
	for index in range(nearby_stations.size() - 1, -1, -1):
		if not is_instance_valid(nearby_stations[index]):
			nearby_stations.remove_at(index)

	var nearest: Node2D = null
	var nearest_distance := INF

	for station in nearby_stations:
		var distance := global_position.distance_squared_to(station.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = station

	if nearest == current_station:
		return

	if current_station != null:
		_set_highlight(current_station, false)

	current_station = nearest

	if current_station != null:
		_set_highlight(current_station, true)


func _set_highlight(station: Node2D, active: bool):
	if station == null:
		return

	if active:
		highlighted_station = station
		station.modulate = Color(1.12, 1.12, 1.0, 1.0)
	elif highlighted_station == station:
		station.modulate = Color.WHITE
		highlighted_station = null
