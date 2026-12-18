class_name OWTheme
extends RefCounted
## Paleta e estilos compartilhados. O tema global dos controles fica em res://Assets/ui/ow_theme.tres.

const BG_DEEP := Color(0.039, 0.024, 0.078)
const PANEL := Color(0.082, 0.047, 0.15, 0.96)
const PANEL_SOFT := Color(0.15, 0.09, 0.26, 0.96)
const BORDER := Color(0.49, 0.30, 0.80)
const BORDER_LIGHT := Color(0.725, 0.549, 1.0)
const GOLD := Color(1.0, 0.827, 0.353)
const GOLD_DARK := Color(0.722, 0.522, 0.11)
const TEXT := Color(0.949, 0.918, 1.0)
const TEXT_DIM := Color(0.706, 0.651, 0.816)
const GREEN := Color(0.42, 0.88, 0.54)
const YELLOW := Color(1.0, 0.86, 0.3)
const ORANGE := Color(1.0, 0.63, 0.29)
const RED := Color(1.0, 0.42, 0.48)
const OUTLINE := Color(0.05, 0.02, 0.12, 0.95)


static func box(bg: Color, border: Color, radius: int = 14, border_w: int = 3, margin: float = 12.0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.set_corner_radius_all(radius)
	s.set_border_width_all(border_w)
	s.border_color = border
	s.set_content_margin_all(margin)
	s.anti_aliasing = true
	return s


static func panel_box(accent: Color = BORDER) -> StyleBoxFlat:
	var s := box(PANEL, accent, 18, 3, 14.0)
	s.shadow_color = Color(0, 0, 0, 0.45)
	s.shadow_size = 14
	s.shadow_offset = Vector2(0, 6)
	return s


static func chip_box(bg: Color) -> StyleBoxFlat:
	var s := box(bg, Color(1, 1, 1, 0.18), 10, 1, 0.0)
	s.content_margin_left = 10.0
	s.content_margin_right = 10.0
	s.content_margin_top = 3.0
	s.content_margin_bottom = 3.0
	return s


static func pill_box(accent: Color = BORDER_LIGHT) -> StyleBoxFlat:
	var s := box(Color(0.06, 0.03, 0.12, 0.92), accent, 22, 3, 0.0)
	s.content_margin_left = 16.0
	s.content_margin_right = 20.0
	s.content_margin_top = 8.0
	s.content_margin_bottom = 8.0
	s.shadow_color = Color(0, 0, 0, 0.4)
	s.shadow_size = 8
	s.shadow_offset = Vector2(0, 3)
	return s


static func bar_fill(color: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.set_corner_radius_all(6)
	s.anti_aliasing = true
	return s


static func patience_color(ratio: float) -> Color:
	var r := clampf(ratio, 0.0, 1.0)
	if r >= 0.5:
		return YELLOW.lerp(GREEN, (r - 0.5) * 2.0)
	return RED.lerp(YELLOW, r * 2.0)
