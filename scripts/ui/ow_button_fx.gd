class_name OWButtonFx
extends Node
## Anexado automaticamente a todo Button pelo UIManager: escala no hover/foco e "aperto" ao clicar.
## Para desligar a escala em um botão: button.set_meta("no_scale", true)

var _b: Button
var _tw: Tween
var _hover := false
var _focus := false
var _down := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_b = get_parent() as Button
	if _b == null:
		return
	_b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_b.mouse_entered.connect(func() -> void:
		if not _b.disabled:
			Sfx.play("hover", 1.0, -8.0)
		_set_state(true, _focus, _down))
	_b.mouse_exited.connect(func() -> void: _set_state(false, _focus, false))
	_b.focus_entered.connect(func() -> void: _set_state(_hover, true, _down))
	_b.focus_exited.connect(func() -> void: _set_state(_hover, false, _down))
	_b.button_down.connect(func() -> void:
		if not _b.disabled:
			Sfx.play("click")
		_set_state(_hover, _focus, true))
	_b.button_up.connect(func() -> void: _set_state(_hover, _focus, false))
	_b.resized.connect(_update_pivot)
	_update_pivot()


func _update_pivot() -> void:
	if _b != null:
		_b.pivot_offset = _b.size * 0.5


func _set_state(hover: bool, focus: bool, down: bool) -> void:
	_hover = hover
	_focus = focus
	_down = down
	if _b == null or _b.has_meta("no_scale") or _b.disabled:
		return
	var target := 1.0
	if _down:
		target = 0.94
	elif _hover or _focus:
		target = 1.07
	if _tw != null and _tw.is_valid():
		_tw.kill()
	_tw = OWFx.tween(_b)
	_tw.tween_property(_b, "scale", Vector2.ONE * target, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
