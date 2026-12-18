class_name OWUI
extends RefCounted
## Construtores rápidos de pedaços de interface (rótulos, chips, teclas, ícones).


static func label(text: String, size: int = 24, color: Color = OWTheme.TEXT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func icon(kind: int, px: float, filled: bool = true) -> OWIcon:
	var i := OWIcon.new()
	i.kind = kind
	i.filled = filled
	i.custom_minimum_size = Vector2(px, px)
	return i


static func chip(text: String, size: int = 18, bg: Color = Color(0.32, 0.18, 0.54, 0.95), fg: Color = OWTheme.TEXT) -> PanelContainer:
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", OWTheme.chip_box(bg))
	p.add_child(label(text, size, fg))
	return p


static func keycap(text: String, size: int = 20) -> PanelContainer:
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var s := OWTheme.box(Color(0.22, 0.14, 0.38), Color(0.7, 0.55, 1.0), 8, 2, 0.0)
	s.border_width_bottom = 5
	s.content_margin_left = 12.0
	s.content_margin_right = 12.0
	s.content_margin_top = 3.0
	s.content_margin_bottom = 5.0
	p.add_theme_stylebox_override("panel", s)
	p.add_child(label(text, size, OWTheme.TEXT))
	return p


static func spacer() -> Control:
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return c


static func item_icon(item: String, px: float) -> TextureRect:
	var r := TextureRect.new()
	r.texture = ItemDB.icon(item)
	r.custom_minimum_size = Vector2(px, px)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


static func item_chip(item: String, size: int = 18, bg: Color = Color(0.32, 0.18, 0.54, 0.95)) -> PanelContainer:
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := OWTheme.chip_box(bg)
	sb.content_margin_left = 6.0
	p.add_theme_stylebox_override("panel", sb)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	row.add_child(item_icon(item, float(size) + 10.0))
	row.add_child(label(item, size, OWTheme.TEXT))
	p.add_child(row)
	return p
