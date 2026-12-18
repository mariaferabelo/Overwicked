extends Node
## Autoload "UIManager": transições de cena com cortina e efeitos automáticos em todos os botões.

var _layer: CanvasLayer
var _fade: ColorRect
var _busy := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_layer = CanvasLayer.new()
	_layer.layer = 100
	add_child(_layer)
	_fade = ColorRect.new()
	_fade.color = Color(0.04, 0.02, 0.09)
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.modulate.a = 0.0
	_layer.add_child(_fade)
	get_tree().node_added.connect(_on_node_added)


func _on_node_added(node: Node) -> void:
	if node is Button:
		_attach_fx.call_deferred(node)


func _attach_fx(b: Button) -> void:
	if not is_instance_valid(b) or b.has_meta("ow_fx_attached"):
		return
	b.set_meta("ow_fx_attached", true)
	var fx := OWButtonFx.new()
	fx.name = "OWButtonFx"
	b.add_child(fx)


func change_scene(path: String) -> void:
	if _busy:
		return
	_busy = true
	_fade.mouse_filter = Control.MOUSE_FILTER_STOP
	await _fade_to(1.0, 0.35)
	var err := get_tree().change_scene_to_file(path)
	if err != OK:
		push_error("UIManager: falha ao carregar " + path)
	await _reveal()


func reload_scene() -> void:
	if _busy:
		return
	_busy = true
	_fade.mouse_filter = Control.MOUSE_FILTER_STOP
	await _fade_to(1.0, 0.35)
	get_tree().reload_current_scene()
	await _reveal()


func _reveal() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	await _fade_to(0.0, 0.5)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_busy = false


func _fade_to(alpha: float, dur: float) -> void:
	var t := OWFx.tween(self)
	t.tween_property(_fade, "modulate:a", alpha, dur)
	await t.finished
