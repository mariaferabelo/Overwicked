class_name MemoryArt
extends Node2D
## Arte das memórias em PIXEL ART: um viewport de 480x215 ampliado 4x (filtro "nearest").
## Cada cena é uma função do tempo `t` (segundos desde o início do quadro) e dos parâmetros do quadro.
##   art: "shop" | "garden" | "book" | "doe"   (as cenas novas estão em MemoryArtB)
##   t0:  tempo inicial do quadro (para continuar uma ação já em andamento)
## Se o quadro tiver "image", a imagem é usada no lugar (1920x860).

const W := 480.0
const H := 215.0
const CS := 2.0          # escala dos personagens (pixels dobrados, para ficarem maiores que o cenário)
const SNAPE_TEX := preload("res://Assets/snape.png")

var frame: Dictionary = {}
var t := 0.0
var _image: Texture2D
var _glows: Array = []
var _glow_layer: Node2D


class _GlowLayer extends Node2D:
	func _ready() -> void:
		var m := CanvasItemMaterial.new()
		m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		material = m

	func _draw() -> void:
		var p := get_parent()
		for g in p._glows:
			var pos: Vector2 = g[0]
			var r: float = g[1]
			var c: Color = g[2]
			for i in 7:
				var f := float(i + 1) / 7.0
				draw_circle(pos.floor(), r * f, Color(c.r, c.g, c.b, c.a * 0.16 * (1.0 - f * 0.55)))


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_glow_layer = _GlowLayer.new()
	add_child(_glow_layer)


func set_frame(f: Dictionary, keep_time := false) -> void:
	frame = f
	if not keep_time:
		t = float(f.get("t0", 0.0))
	_image = null
	var path := str(f.get("image", ""))
	if path != "" and ResourceLoader.exists(path):
		_image = load(path)


func _process(delta: float) -> void:
	t += delta
	queue_redraw()


# ------------------------------------------------------------------ helpers
func R(x: float, y: float, w: float, h: float, c: Color) -> void:
	draw_rect(Rect2(floorf(x), floorf(y), roundf(w), roundf(h)), c)


func CIR(x: float, y: float, r: float, c: Color) -> void:
	draw_circle(Vector2(floorf(x), floorf(y)), r, c)


func POLY(pts: Array, c: Color) -> void:
	var pv := PackedVector2Array()
	for p in pts:
		pv.append((p as Vector2).floor())
	if pv.size() >= 3 and not Geometry2D.triangulate_polygon(pv).is_empty():
		draw_colored_polygon(pv, c)


func GL(x: float, y: float, r: float, c: Color) -> void:
	_glows.append([Vector2(x, y), r, c])


func _h(n: float) -> float:
	return fposmod(sin(n * 127.1 + 311.7) * 43758.5453, 1.0)


func _ss(a: float, b: float, x: float) -> float:
	return smoothstep(a, b, x)


func _vgrad(y0: float, y1: float, top: Color, bottom: Color, bands := 12) -> void:
	var h := (y1 - y0) / bands
	for i in bands:
		var f := float(i) / maxf(bands - 1, 1)
		R(0, y0 + i * h, W, h + 1.0, top.lerp(bottom, f))


func _ell(c: Vector2, rx: float, ry: float) -> Array:
	var out: Array = []
	for i in 18:
		var a := TAU * i / 18.0
		out.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	return out


func _shadow(c: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 14:
		var a := TAU * i / 14.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts, col)


func _draw() -> void:
	_glows.clear()
	if _image != null:
		draw_texture_rect(_image, Rect2(0, 0, W, H), false)
	else:
		_dispatch(str(frame.get("art", "shop")))
	if _glow_layer != null:
		_glow_layer.queue_redraw()


## As subclasses acrescentam cenas aqui.
func _dispatch(art_name: String) -> void:
	match art_name:
		"garden": _garden()
		"book": _book()
		"doe": _doe()
		_: _shop()


## Desenha o Snape (sprite do jogo) com o pé em (x, y) e altura `h` em pixels da cena.
func snape(x: float, y: float, h: float, tint := Color.WHITE, bob := 0.0, flip := false) -> void:
	var w := h * float(SNAPE_TEX.get_width()) / float(SNAPE_TEX.get_height())
	_shadow(Vector2(x, y), w * 0.45, 3.0, Color(0, 0, 0, 0.45))
	var r := Rect2(floorf(x - w * 0.5), floorf(y - h + bob), floorf(w), floorf(h))
	if flip:
		r = Rect2(r.position.x + r.size.x, r.position.y, -r.size.x, r.size.y)
	draw_texture_rect(SNAPE_TEX, r, false, tint)


# ------------------------------------------------------------------ LOJA (caldeirão)
func _shop() -> void:
	var tint: Color = frame.get("tint", Color(0.4, 1.0, 0.4))
	var dawn: float = float(frame.get("dawn", 0.0))
	var wall := Color("2a2040").lerp(Color("5a4668"), dawn * 0.6)
	R(0, 0, W, H, Color("140e20").lerp(Color("3a2a40"), dawn * 0.6))
	for row in 15:
		var off := (row % 2) * 16.0
		for bx in 17:
			var sh := _h(row * 31.0 + bx) * 0.07
			var c := wall.lightened(sh) if row < 11 else wall.darkened(0.2)
			R(bx * 32.0 - 16.0 + off + 1, row * 13.0 + 1, 30, 11, c)
			R(bx * 32.0 - 16.0 + off + 1, row * 13.0 + 1, 30, 1, c.lightened(0.12))
	# janela com luar (ou amanhecer)
	R(34, 18, 56, 74, Color("3a3050"))
	_vgrad(22, 88, Color("1a2450").lerp(Color("ff9a5a"), dawn), Color("3a4a8a").lerp(Color("ffe0a0"), dawn), 8)
	if dawn < 0.5:
		CIR(66, 44, 9, Color("f4f0d0"))
		CIR(63, 41, 8, Color("1a2450"))
	else:
		CIR(62, 82 - (dawn - 0.5) * 50.0, 10, Color("fff0b0"))
	R(60, 22, 3, 66, Color("2a2438"))
	R(38, 52, 48, 3, Color("2a2438"))
	GL(62, 56, 70, Color(0.45, 0.55, 1.0, 0.35).lerp(Color(1.0, 0.7, 0.4, 0.5), dawn))
	if frame.get("rain", false):
		for i in 24:
			var rx := 38.0 + _h(i * 2.0) * 48.0
			var ry := fposmod(t * 90.0 + _h(i * 5.0) * 66.0, 66.0)
			R(rx, 22 + ry, 1, 4, Color(0.7, 0.8, 1.0, 0.6))
	# prateleiras
	for sy in [74.0, 112.0]:
		R(130, sy, 220, 5, Color("5a3a22"))
		R(130, sy + 5, 220, 2, Color("1a0e08"))
		for i in 13:
			var bx2 := 138.0 + i * 16.0
			var hue := _h(i * 7.0 + sy)
			var bc := Color.from_hsv(hue, 0.55, 0.85)
			if int(hue * 5) % 2 == 0:
				R(bx2, sy - 12, 8, 12, bc.darkened(0.2))
				R(bx2 + 2, sy - 16, 4, 4, bc.darkened(0.3))
				R(bx2 + 1, sy - 11, 2, 9, bc.lightened(0.4))
			else:
				R(bx2, sy - 14, 9, 14, Color("5a3a22").lightened(_h(i) * 0.3))
				R(bx2 + 1, sy - 12, 7, 2, Color("d9a441"))
		GL(240, sy - 6, 40, Color(1.0, 0.7, 0.4, 0.08))
	if int(frame.get("jars", 0)) > 0 or frame.get("jars_row", false):
		var lit := int(frame.get("jars", 0))
		if frame.get("jars_anim", false):
			lit = mini(int(t / 0.9), 6)
		_memory_jars(lit)
	R(0, 188, W, 27, Color("2a1c14"))
	for i in 8:
		R(0, 188 + i * 4, W, 1, Color("1a100a"))
	R(0, 186, W, 3, Color("4a3020"))
	if frame.get("door", false):
		_shop_door()
	# caldeirão
	var cx := 240.0
	var cy := 158.0
	GL(cx, 168, 90, Color(tint.r, tint.g, tint.b, 0.28))
	for i in 3:
		var fl := 1.0 + 0.2 * sin(t * 9.0 + i * 2.0)
		POLY([Vector2(cx - 24 + i * 24, 196), Vector2(cx - 18 + i * 24, 196 - 14 * fl), Vector2(cx - 12 + i * 24, 196)], Color("ff8a2a"))
		POLY([Vector2(cx - 20 + i * 24, 196), Vector2(cx - 18 + i * 24, 196 - 8 * fl), Vector2(cx - 15 + i * 24, 196)], Color("ffd45a"))
	GL(cx, 192, 40, Color(1.0, 0.5, 0.15, 0.5))
	CIR(cx, cy, 36, Color("0e0a14"))
	CIR(cx - 4, cy - 3, 32, Color("1c1626"))
	R(cx - 40, cy - 8, 6, 3, Color("0e0a14"))
	R(cx + 34, cy - 8, 6, 3, Color("0e0a14"))
	POLY([Vector2(cx - 24, cy - 24), Vector2(cx - 30, cy - 10), Vector2(cx - 26, cy + 8)], Color(1, 1, 1, 0.06))
	var rim_y := cy - 27.0
	R(cx - 38, rim_y - 3, 76, 7, Color("2e2840"))
	R(cx - 36, rim_y - 4, 72, 2, Color("4a4262"))
	R(cx - 32, rim_y - 2, 64, 4, tint.darkened(0.15))
	R(cx - 32, rim_y - 2, 64, 1, tint.lightened(0.4))
	for i in 6:
		var ph := fposmod(t * 0.7 + i * 0.17, 1.0)
		var bx3 := cx - 26.0 + _h(i + 3.0) * 52.0
		draw_arc(Vector2(floorf(bx3), floorf(rim_y - 1.0 - ph * 3.0)), 1.0 + ph * 3.0, 0, TAU, 8, Color(tint.lightened(0.5), 1.0 - ph), 1.0)
	for i in 16:
		var ph2 := fposmod(t * 0.28 + i * 0.0625, 1.0)
		var sx := cx + sin(t * 0.9 + i * 1.7) * (6.0 + ph2 * 14.0) + (_h(i) - 0.5) * 18.0
		CIR(sx, rim_y - ph2 * 112.0, 4.0 + ph2 * 13.0, Color(tint.lerp(Color.WHITE, 0.55), 0.20 * (1.0 - ph2)))
	if frame.get("silver", false) or tint.b > 0.9:
		for i in 26:
			var fx := fposmod(_h(i) * W + sin(t + i) * 8.0, W)
			var fy := fposmod(t * (10.0 + _h(i + 5.0) * 14.0) + _h(i + 9.0) * H, H)
			R(fx, fy, 1, 1, Color(0.85, 0.95, 1.0, 0.5 + 0.5 * sin(t * 3.0 + i)))
	if float(frame.get("ghost", 0.0)) > 0.0:
		var gx := lerpf(130.0, 400.0, _ss(0.0, 1.0, clampf((t - 0.5) / 5.0, 0.0, 1.0)))
		doe_body(gx, 190.0, _ss(0.0, 1.5, t) * float(frame.get("ghost", 0.0)), 1.0, 0.0)
	if frame.get("snape", true):
		var sx2: float = float(frame.get("snape_x", 344.0))
		snape(sx2, 192.0, 84.0, Color(0.9, 0.9, 1.0) if tint.b > 0.9 else Color(1, 0.95, 1.0), sin(t * 1.8) * 0.6, frame.get("snape_flip", false))
		GL(sx2, 130, 46, Color(tint.r, tint.g, tint.b, 0.18))
	if tint.r > 0.9 and tint.g < 0.7:
		for i in 14:
			var ph3 := fposmod(t * 0.12 + i * 0.071, 1.0)
			var px := fposmod(ph3 * 560.0 - 40.0 + sin(t + i) * 14.0, W + 40.0)
			var py := 20.0 + _h(i + 2.0) * 160.0 + sin(t * 1.3 + i * 2.0) * 10.0
			R(px, py, 3, 2, Color("ff8ab8"))
			R(px + 1, py - 1, 2, 1, Color("ffc0d8"))
	if frame.has("sign"):
		_shop_sign(str(frame.get("sign", "")))
	if dawn > 0.0:
		for i in 14:
			var ph4 := fposmod(t * 0.1 + i * 0.07, 1.0)
			R(fposmod(_h(i * 3.0) * W + t * 5.0, W), 40.0 + ph4 * 140.0, 1, 1, Color(1, 0.9, 0.6, 0.7 * dawn * (1.0 - ph4)))


## Seis frascos na prateleira: cada um guarda uma memória (flor, livro, corça, espada, frasco, pena).
func _memory_jars(lit: int) -> void:
	var cols: Array = [Color("ff6aa8"), Color("c9a04a"), Color("9ad0ff"), Color("7fe3ff"), Color("b86aff"), Color("ffd23d")]
	for i in 6:
		var x := 158.0 + i * 30.0
		var y := 74.0
		var on: bool = i < lit
		var c: Color = cols[i]
		var k := 1.0
		if i == lit - 1:
			k = 0.6 + 0.4 * absf(sin(t * 3.0))
		R(x - 8, y - 22, 16, 22, Color(0.8, 0.9, 1.0, 0.25))
		R(x - 6, y - 14, 12, 14, Color(c.r, c.g, c.b, 0.85 if on else 0.18))
		R(x - 9, y - 26, 18, 4, Color("8a5a34"))
		draw_rect(Rect2(x - 8, y - 22, 16, 22), Color("1a1026"), false, 1.0)
		if on:
			GL(x, y - 12, 26.0 * k, Color(c.r, c.g, c.b, 0.55 * k))
			match i:
				0: R(x - 2, y - 11, 4, 4, Color("ffc0d8"))
				1: R(x - 3, y - 10, 6, 5, Color("fff0c8"))
				2: POLY([Vector2(x - 3, y - 4), Vector2(x + 3, y - 4), Vector2(x, y - 12)], Color("ffffff"))
				3: R(x - 1, y - 12, 2, 8, Color("ffffff"))
				4: CIR(x, y - 8, 2.0, Color("ffffff"))
				5: POLY([Vector2(x - 2, y - 3), Vector2(x + 3, y - 12), Vector2(x + 1, y - 5)], Color("fff0a0"))


func _shop_door() -> void:
	var open: float = _ss(0.5, 3.0, t) if frame.get("door_open", false) else 0.0
	var x := 396.0
	R(x - 4, 96, 62, 94, Color("3a2414"))
	R(x, 100, 54, 90, Color("120a14").lerp(Color("ffcf7a"), open))
	if open > 0.0:
		GL(x + 27, 150, 90.0 * open, Color(1.0, 0.8, 0.45, 0.8 * open))
		POLY([Vector2(x, 190), Vector2(x + 54, 190), Vector2(x - 120, 214), Vector2(x - 150, 214)], Color(1.0, 0.85, 0.5, 0.12 * open))
	var dw := 54.0 * (1.0 - open * 0.85)
	R(x, 100, dw, 90, Color("6a4528"))
	R(x + 3, 104, maxf(dw - 6, 0), 40, Color("5a3a22"))
	R(x + dw - 8, 146, 3, 3, Color("f2b83d"))


func _shop_sign(txt: String) -> void:
	var flip := 0.0
	if frame.get("sign_flip", false):
		flip = _ss(2.0, 3.0, t)
	var label := "ABERTO" if (txt == "ABERTO" or flip > 0.5) else txt
	var sx := 330.0
	var sy := 60.0
	var sq := absf(cos(flip * PI)) if frame.get("sign_flip", false) else 1.0
	var w := 60.0 * maxf(sq, 0.15)
	R(sx + 30 - w * 0.5, sy, w, 22, Color("e8dcb0") if label == "ABERTO" else Color("7a2a2a"))
	draw_rect(Rect2(floorf(sx + 30 - w * 0.5), sy, w, 22), Color("1a1026"), false, 1.0)
	draw_line(Vector2(sx + 30, sy - 10), Vector2(sx + 30, sy), Color("c9a04a"), 1.0)
	if sq > 0.6:
		var col := Color("2a6a2a") if label == "ABERTO" else Color("ffd8d8")
		draw_string(ThemeDB.fallback_font, Vector2(sx + 6, sy + 15), label, HORIZONTAL_ALIGNMENT_CENTER, 48, 10, col)
	if label == "ABERTO":
		GL(sx + 30, sy + 10, 28, Color(1.0, 0.9, 0.5, 0.35))


# ------------------------------------------------------------------ JARDIM
func _garden() -> void:
	var boy_a: float = 1.0
	if frame.get("boy_enter", false):
		boy_a = _ss(0.3, 1.6, t)
	_vgrad(0, 132, Color("5a4a9a"), Color("ffb48a"), 16)
	GL(352, 112, 110, Color(1.0, 0.75, 0.4, 0.5))
	CIR(352, 112, 17, Color("fff0b8"))
	CIR(352, 112, 14, Color("ffffe0"))
	for i in 4:
		var x := fposmod(i * 140.0 + t * 3.0, 620.0) - 70.0
		var y := 20.0 + i * 17.0
		R(x, y, 56, 5, Color(1.0, 0.8, 0.75, 0.55))
		R(x + 10, y - 4, 34, 4, Color(1.0, 0.85, 0.8, 0.5))
		R(x + 6, y + 5, 40, 2, Color(0.8, 0.5, 0.6, 0.4))
	var far: Array = [Vector2(0, 150)]
	for i in range(0, 61):
		far.append(Vector2(i * 8.0, 124.0 + sin(i * 0.31) * 8.0 + sin(i * 0.11 + 1.0) * 8.0))
	far.append(Vector2(W, 150))
	POLY(far, Color("8a6aa8"))
	var mid: Array = [Vector2(0, 170)]
	for i in range(0, 61):
		mid.append(Vector2(i * 8.0, 138.0 + sin(i * 0.23 + 2.0) * 7.0 + sin(i * 0.07) * 6.0))
	mid.append(Vector2(W, 170))
	POLY(mid, Color("4a7a7a"))
	for hx in [250.0, 292.0, 410.0]:
		R(hx, 126, 12, 8, Color("5a4a78"))
		POLY([Vector2(hx - 2, 126), Vector2(hx + 6, 118), Vector2(hx + 14, 126)], Color("3a2a58"))
		R(hx + 4, 129, 3, 3, Color("ffd45a"))
	_vgrad(138, 215, Color("5a9a52"), Color("2a5a3a"), 10)
	GL(352, 150, 120, Color(1.0, 0.8, 0.45, 0.14))
	for i in 90:
		var gx := _h(i * 1.3) * W
		var gy := 146.0 + _h(i * 2.1) * 66.0
		var swg := sin(t * 1.6 + gx * 0.05) * 1.0
		R(gx + swg, gy - 3, 1, 3, Color("7ac266"))
		R(gx - 1 + swg, gy - 2, 1, 2, Color("5aa24e"))
		if i % 6 == 0:
			var fcs: Array = [Color("ffd45a"), Color("ff8ab8"), Color("ffffff"), Color("c9a0ff")]
			var fc: Color = fcs[i % 4]
			R(gx, gy - 5, 2, 2, fc)
			R(gx, gy - 3, 1, 3, Color("3a7a3a"))
	var sway := sin(t * 0.7) * 0.8
	R(66, 66, 20, 96, Color("5a3a24"))
	R(66, 66, 6, 96, Color("3a2416"))
	R(80, 70, 3, 92, Color("7a5234"))
	POLY([Vector2(62, 162), Vector2(70, 150), Vector2(82, 150), Vector2(92, 162)], Color("5a3a24"))
	R(84, 78, 28, 5, Color("5a3a24"))
	R(88, 76, 22, 3, Color("7a5234"))
	var canopy: Array = [Vector2(40, 52), Vector2(70, 34), Vector2(104, 44), Vector2(120, 62), Vector2(24, 66), Vector2(54, 66), Vector2(90, 62), Vector2(72, 54)]
	for i in canopy.size():
		var p: Vector2 = canopy[i]
		CIR(p.x + sway * (0.5 + i * 0.1), p.y, 24.0, Color("264a32"))
	for i in canopy.size():
		var p2: Vector2 = canopy[i]
		CIR(p2.x + 3 + sway, p2.y - 3, 19.0, Color("3a7040"))
	for i in canopy.size():
		var p3: Vector2 = canopy[i]
		CIR(p3.x + 8 + sway, p3.y - 7, 10.0, Color("6aa85a"))
	for i in 26:
		var lx := 20.0 + _h(i * 3.0) * 110.0
		var ly := 28.0 + _h(i * 5.0) * 46.0
		R(lx + sway, ly, 2, 2, Color("a8e078") if i % 2 == 0 else Color("2a5a34"))
	for i in 4:
		var rx := 108.0 + i * 24.0
		POLY([Vector2(rx, 40), Vector2(rx + 10, 40), Vector2(rx + 54 + i * 8, 170), Vector2(rx + 18, 170)], Color(1.0, 0.9, 0.6, 0.06 + 0.03 * sin(t * 0.8 + i)))
	var ang := sin(t * 1.15) * 0.16
	var anchor := Vector2(40, 82)
	var seat := anchor + Vector2(sin(ang), cos(ang)) * 62.0
	draw_line(anchor + Vector2(-6, 0), seat + Vector2(-6, 0), Color("c9a04a"), 1.0)
	draw_line(anchor + Vector2(6, 0), seat + Vector2(6, 0), Color("c9a04a"), 1.0)
	R(seat.x - 8, seat.y, 16, 3, Color("7a4a2a"))
	R(seat.x - 8, seat.y, 16, 1, Color("a8703c"))
	if frame.get("boy", false):
		_boy(104.0, 176.0, boy_a, frame.get("lily", false) and t > 3.0)
	if frame.get("lily", false):
		var walk_t := clampf((t - 0.3) / 2.8, 0.0, 1.0)
		var gx2 := lerpf(340.0, 168.0, _ss(0.0, 1.0, walk_t))
		_girl(gx2, 186.0, walk_t < 1.0, t, frame.get("flower", false))
		if not frame.get("flower", false):
			GL(gx2, 150, 30, Color(1.0, 0.8, 0.5, 0.2 * _ss(0.6, 1.0, walk_t)))
	for i in 22:
		var ph := fposmod(t * 0.09 + i * 0.0455, 1.0)
		var px := W - ph * (W + 60.0) + 20.0
		var py := 30.0 + _h(i + 11.0) * 140.0 + sin(t * 1.2 + i) * 12.0 + ph * 20.0
		R(px, py, 3, 2, Color("ffb0c8"))
		R(px + 1, py - 1, 1, 1, Color("ffe0ea"))
	var dusk := _ss(0.0, 6.0, t) * 0.8
	for i in 18:
		var fx := _h(i * 4.0) * W + sin(t * 0.6 + i) * 20.0
		var fy := 110.0 + _h(i * 6.0) * 90.0 + cos(t * 0.8 + i * 1.3) * 10.0
		var fa := (0.5 + 0.5 * sin(t * 2.0 + i * 1.7)) * dusk
		R(fx, fy, 1, 1, Color(1.0, 0.95, 0.5, fa))
		GL(fx, fy, 6, Color(1.0, 0.9, 0.4, fa * 0.5))


func _boy(ox: float, oy: float, a: float, look_up: bool) -> void:
	var x := 0.0
	var y := 0.0
	draw_set_transform(Vector2(floorf(ox), floorf(oy)), 0.0, Vector2(CS, CS))
	var breathe := sin(t * 1.6) * 0.5
	_shadow(Vector2(x + 2, y + 1), 13, 2.5, Color(0, 0, 0, 0.35 * a))
	var coat := Color(0.165, 0.14, 0.22, a)
	var dark := Color(0.08, 0.06, 0.11, a)
	var skin := Color(0.91, 0.77, 0.63, a)
	R(x - 7, y - 5, 17, 4, dark)
	R(x + 8, y - 6, 4, 5, dark)
	R(x - 6, y - 15 + breathe, 12, 11, coat)
	R(x - 6, y - 15 + breathe, 12, 2, Color(0.35, 0.3, 0.45, a))
	R(x - 1, y - 14 + breathe, 1, 9, Color(0.15, 0.12, 0.2, a))
	R(x - 3, y - 9, 12, 3, coat)
	R(x + 7, y - 9, 3, 3, skin)
	var hy := y - 25.0 + breathe + (-1.0 if look_up else 0.0)
	R(x - 5, hy, 10, 9, skin)
	R(x - 6, hy - 2, 12, 5, dark)
	R(x - 6, hy + 2, 2, 7, dark)
	R(x + 4, hy + 2, 2, 7, dark)
	R(x - 4, hy + 3, 8, 1, dark)
	var ex := 1.0 if look_up else 0.0
	R(x - 3 + ex, hy + 5, 1, 1, Color(0.1, 0.07, 0.12, a))
	R(x + 1 + ex, hy + 5, 1, 1, Color(0.1, 0.07, 0.12, a))
	R(x - 1, hy + 7, 2, 1, Color(0.7, 0.45, 0.4, a))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _girl(ox: float, oy: float, walking: bool, tt: float, flower: bool) -> void:
	var x := 0.0
	var yy := -absf(sin(tt * 9.0)) * 1.5 if walking else sin(tt * 1.6) * 0.4
	draw_set_transform(Vector2(floorf(ox), floorf(oy)), 0.0, Vector2(CS, CS))
	_shadow(Vector2(x, 1), 10, 2.5, Color(0, 0, 0, 0.35))
	var hair := Color("c4502a")
	var flow := sin(tt * 2.2) * 1.0
	R(x - 6 + flow * 0.3, yy - 30, 12, 20, hair)
	var step := sin(tt * 9.0) * 2.0 if walking else 0.0
	R(x - 3 + step, yy - 6, 2, 6, Color("f2d0b0"))
	R(x + 1 - step, yy - 6, 2, 6, Color("f2d0b0"))
	R(x - 4 + step, yy - 1, 4, 2, Color("3a2418"))
	R(x + 1 - step, yy - 1, 4, 2, Color("3a2418"))
	POLY([Vector2(x - 5, yy - 18), Vector2(x + 5, yy - 18), Vector2(x + 8, yy - 5), Vector2(x - 8, yy - 5)], Color("2f8a4a"))
	R(x - 5, yy - 18, 10, 3, Color("4aaa62"))
	R(x - 1, yy - 12, 2, 7, Color("22703a"))
	R(x - 7, yy - 17, 2, 8, Color("f2d0b0"))
	if flower:
		R(x + 5, yy - 17, 8, 2, Color("f2d0b0"))
		R(x + 12, yy - 18, 2, 2, Color("f2d0b0"))
	else:
		R(x + 5, yy - 17, 2, 8, Color("f2d0b0"))
	R(x - 4, yy - 28, 8, 8, Color("f8dcc0"))
	R(x - 5, yy - 30, 10, 4, hair)
	R(x - 5, yy - 27, 2, 7, hair)
	R(x + 3, yy - 27, 2, 7, hair)
	R(x - 3, yy - 25, 1, 1, Color("2a6a3a"))
	R(x + 1, yy - 25, 1, 1, Color("2a6a3a"))
	R(x - 2, yy - 22, 4, 1, Color("d86a6a"))
	R(x - 1, yy - 23, 2, 1, Color("d86a6a"))
	R(x - 5, yy - 28, 3, 1, Color("e8782e"))
	if flower:
		_flower_bloom(Vector2(13, yy - 19), tt, Vector2(ox, oy))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	GL(ox, oy - 48, 22, Color(1.0, 0.6, 0.3, 0.16))


func _flower_bloom(p: Vector2, tt: float, origin: Vector2) -> void:
	var open := _ss(0.8, 3.0, tt)
	var rise := _ss(3.6, 7.0, tt)
	var cp := p + Vector2(0.5, -1.0 - 5.0 * open - rise * 8.0)
	R(p.x, p.y - 5.0 * open, 1, 5.0 * open, Color("3a9a4a"))
	GL(origin.x + cp.x * CS, origin.y + cp.y * CS, 14.0 + open * 14.0, Color(1.0, 0.6, 0.8, 0.45 * open))
	for i in 6:
		var a := TAU * i / 6.0 + tt * 0.5 * rise
		var d := (1.0 + 4.0 * open) * (1.0 + rise * 1.6)
		var pp := cp + Vector2(cos(a), sin(a) * 0.8) * d
		R(pp.x, pp.y, 3, 2, Color("ff7aa8"))
		R(pp.x + 1, pp.y, 1, 1, Color("ffc0d8"))
	R(cp.x - 1, cp.y - 1, 2, 2, Color("ffd45a"))
	for i in 14:
		var ph := fposmod(tt * 0.35 + i * 0.0714, 1.0)
		R(cp.x + sin(i * 2.1 + tt) * 10.0, cp.y - ph * 26.0, 1, 1, Color(1.0, 0.9, 0.7, (1.0 - ph) * open))


# ------------------------------------------------------------------ LIVRO (Snape jovem, visto de cima)
func _book() -> void:
	var is_open: bool = frame.get("open", true)
	var full: bool = frame.get("full", false)
	var inscription: bool = frame.get("inscription", false)
	var open_k := _ss(0.2, 1.4, t) if is_open else 0.0
	R(0, 0, W, H, Color("160e10"))
	for i in 12:
		var y := i * 18.0
		R(0, y, W, 17, Color("2a1a14").lerp(Color("1a100c"), _h(i) * 0.6))
		R(0, y + 17, W, 1, Color("0c0608"))
		for k in 3:
			R(_h(i * 3.0 + k) * W, y + 4 + k * 4, 20 + _h(k + i) * 40, 1, Color("34221a"))
	var flick := 1.0 + 0.08 * sin(t * 13.0) + 0.05 * sin(t * 29.0)
	GL(240, 110, 190.0 * flick, Color(1.0, 0.7, 0.35, 0.2))
	GL(420, 62, 60.0 * flick, Color(1.0, 0.7, 0.3, 0.5))
	R(414, 66, 11, 40, Color("e8dcb0"))
	R(414, 66, 3, 40, Color("fff4d0"))
	R(412, 104, 15, 4, Color("8a6a2a"))
	R(418, 56, 1, 11, Color("1a1010"))
	var fh := 12.0 * flick
	POLY([Vector2(416, 58), Vector2(419.5, 58 - fh), Vector2(423, 58)], Color("ffb02a"))
	POLY([Vector2(417.5, 58), Vector2(419.5, 58 - fh * 0.55), Vector2(421.5, 58)], Color("fff0a0"))
	R(84, 150, 18, 14, Color("1a1a30"))
	R(86, 148, 14, 3, Color("3a3a5a"))
	R(90, 146, 6, 3, Color("0a0a18"))
	GL(93, 148, 12, Color(0.4, 0.4, 1.0, 0.2))
	var cx := 240.0
	var cy := 118.0
	var zoom := 1.0 if not full else 1.12
	var pen := Vector2(-999, -999)
	if not is_open:
		var bw := 98.0
		var bh := 128.0
		R(cx - bw * 0.5 + 4, cy - bh * 0.5 + 6, bw, bh, Color(0, 0, 0, 0.5))
		R(cx - bw * 0.5, cy - bh * 0.5, bw, bh, Color("4a2a1c"))
		R(cx - bw * 0.5, cy - bh * 0.5, 7, bh, Color("2e1810"))
		R(cx - bw * 0.5 + 10, cy - bh * 0.5 + 8, bw - 20, bh - 16, Color("5a3524"))
		draw_rect(Rect2(floorf(cx - bw * 0.5 + 10), floorf(cy - bh * 0.5 + 8), bw - 20, bh - 16), Color("c9a04a"), false, 1.0)
		R(cx - 16, cy - 30, 36, 3, Color("c9a04a"))
		R(cx - 10, cy - 22, 24, 2, Color("a8823a"))
		R(cx - 22, cy + 4, 46, 2, Color("a8823a"))
		R(cx - 14, cy + 12, 30, 2, Color("a8823a"))
		CIR(cx + 2, cy + 34, 6, Color("a8823a"))
		CIR(cx + 2, cy + 34, 3, Color("5a3524"))
		R(cx + bw * 0.5 - 6, cy - bh * 0.5 + 3, 4, bh - 6, Color("e8dcb0"))
	else:
		var pw := lerpf(10.0, 118.0, open_k) * zoom
		var ph2 := 134.0 * zoom
		var top := cy - ph2 * 0.5
		R(cx - pw - 6, top + 7, pw * 2 + 14, ph2, Color(0, 0, 0, 0.5))
		R(cx - pw - 4, top - 3, pw * 2 + 8, ph2 + 6, Color("3a2216"))
		var page := Color("ead9ac")
		R(cx - pw, top, pw - 1, ph2, page)
		R(cx + 1, top, pw - 1, ph2, page.lightened(0.05))
		for i in 6:
			R(cx - pw + 1, top + ph2 - 2 - i, pw - 3, 1, Color(0.6, 0.5, 0.35, 0.25))
		R(cx - 1, top, 2, ph2, Color("8a6a3a"))
		for i in 10:
			R(cx - 1 - i, top, 1, ph2, Color(0.4, 0.3, 0.15, 0.04 * (10 - i)))
			R(cx + 1 + i, top, 1, ph2, Color(0.4, 0.3, 0.15, 0.04 * (10 - i)))
		if open_k >= 0.8:
			var wk := _ss(1.0, 1.4, t)
			for side in [-1.0, 1.0]:
				var x0 := cx + (-pw + 10.0 if side < 0 else 12.0)
				for i in 15:
					var ly := top + 12.0 * zoom + i * 8.0 * zoom
					var lw := (pw - 24.0) * (0.65 + 0.35 * _h(i * 3.0 + side * 7.0))
					if ly < top + ph2 - 8.0:
						R(x0, ly, lw, 2, Color(0.35, 0.3, 0.25, 0.8 * wk))
			var write := clampf((t - 1.5) / 4.5, 0.0, 1.0)
			var segs := 9
			for i in segs:
				var f0 := float(i) / segs
				var local := clampf((write - f0) * segs, 0.0, 1.0)
				if local <= 0.0:
					continue
				var base := Vector2(cx + 14.0 * zoom + (i % 2) * 6.0, top + (20.0 + i * 12.0) * zoom)
				var col := Color("2a3a8a") if i % 3 != 1 else Color("7a2a3a")
				pen = _scribble(base, (pw - 36.0) * (0.55 + 0.35 * _h(i + 40.0)), float(i) + 3.0, local, col)
			if inscription:
				var ik := _ss(0.4, 4.5, t)
				var sx := cx - pw + 18.0
				var sy := top + 22.0 * zoom
				_signature(Vector2(sx, sy), ik, zoom)
				GL(sx + 40.0, sy + 8.0, 50.0, Color(1.0, 0.8, 0.3, 0.2 * ik))
				pen = Vector2(sx + 90.0 * zoom * ik, sy + 2.0)
			for i in 14:
				var ph3 := fposmod(t * 0.12 + i * 0.0714, 1.0)
				R(cx - 70 + _h(i * 2.0) * 140.0 + sin(t * 0.8 + i) * 5.0, 190.0 - ph3 * 150.0, 1, 1, Color(1, 0.9, 0.7, 0.7 * (1.0 - ph3)))
	if frame.get("teen", true):
		_teen_snape(pen, is_open)


## O jovem Snape debruçado sobre o livro, visto de cima: cortina de cabelo preto, mão com a pena.
func _teen_snape(pen: Vector2, is_open: bool) -> void:
	var sway := sin(t * 0.9) * 0.8
	var rest := Vector2(300.0, 70.0)
	var hand := pen + Vector2(2, -1) if pen.x > 0.0 else rest
	R(176, -10, 128, 34, Color("14101c"))
	R(176, 20, 128, 3, Color("0c0a12"))
	R(204, 14, 72, 4, Color("2a2438"))
	R(236, 14, 8, 10, Color("d8d0c0"))
	# braço e mão
	var sh := Vector2(278.0, 22.0)
	draw_line(sh, hand + Vector2(8, -6), Color("14101c"), 9.0)
	draw_line(hand + Vector2(8, -6), hand, Color("1c1626"), 6.0)
	CIR(hand.x, hand.y, 3.0, Color("d8b898"))
	if is_open and pen.x > 0.0:
		for i in 18:
			var f := i / 17.0
			R(hand.x + 2 + f * 14.0, hand.y - 2 - f * 22.0, 1, 1, Color("e8e0c8"))
		POLY([hand + Vector2(6, -8), hand + Vector2(20, -28), hand + Vector2(14, -12)], Color("fffaf0"))
		GL(hand.x, hand.y, 7, Color(0.5, 0.6, 1.0, 0.4))
	# cabeça (cabelo escuro, cortina para frente)
	var hy := 4.0 + sin(t * 1.4) * 0.6
	for i in 4:
		CIR(240.0 + sway * 0.3, hy + 8.0 + i * 0.5, 19.0 - i * 2.0, Color(0.06 + i * 0.012, 0.05 + i * 0.01, 0.09 + i * 0.012))
	R(224, hy + 2, 3, 22, Color("0c0912"))
	R(252, hy + 2, 3, 22, Color("0c0912"))
	R(231, hy - 6, 14, 2, Color(0.28, 0.24, 0.36, 0.7))
	var nose := Vector2(240.0, hy + 24.0)
	POLY([nose + Vector2(-2, 0), nose + Vector2(2, 0), nose + Vector2(0, 5)], Color("c8a888"))


func _scribble(start: Vector2, length: float, seed_v: float, frac: float, col: Color) -> Vector2:
	var steps := int(length / 2.0)
	var last := start
	for i in range(0, int(steps * frac) + 1):
		var x := start.x + i * 2.0
		var y := start.y + sin(i * 0.9 + seed_v) * 1.2 + _h(i + seed_v * 5.0) * 2.0
		last = Vector2(x, y)
		R(x, y, 2, 1, col)
		if _h(i * 1.7 + seed_v) > 0.82:
			R(x, y - 2, 1, 2, col)
	return last


func _signature(p: Vector2, k: float, zoom: float) -> void:
	var n := 60
	var gold := Color("e8b84a")
	for i in int(n * k):
		var f := float(i) / n
		var x := p.x + f * 90.0 * zoom
		var y := p.y + sin(f * 14.0) * 5.0 * zoom * (1.0 - f * 0.4) - f * 3.0
		R(x, y, 2, 2, gold)
		if i % 9 == 0:
			R(x, y - 4 * zoom, 1, 4 * zoom, gold)
	if k > 0.9:
		for i in 24:
			R(p.x + 10 + i * 3.0 * zoom, p.y + 14.0 * zoom + sin(i * 0.4) * 1.0, 2, 1, gold)
		R(p.x + 96.0 * zoom, p.y - 2, 3, 3, Color("fff0a0"))


# ------------------------------------------------------------------ CORÇA (Patronus)
func _forest_sky() -> void:
	_vgrad(0, 150, Color("060a1e"), Color("1c2c52"), 14)
	for i in 70:
		R(_h(i * 1.7) * W, _h(i * 3.1) * 110.0, 1, 1, Color(0.85, 0.9, 1.0, 0.4 + 0.6 * absf(sin(t * (0.8 + _h(i) * 2.0) + i))))
	CIR(396, 36, 12, Color("e8ecff"))
	CIR(392, 33, 11, Color("060a1e"))
	GL(396, 40, 80, Color(0.5, 0.6, 1.0, 0.3))
	for layer in 3:
		var cols: Array = [Color("14223a"), Color("0e1830"), Color("080e1e")]
		var col: Color = cols[layer]
		var bases: Array = [138.0, 150.0, 166.0]
		var base: float = bases[layer]
		for i in 16:
			var tx := fposmod(i * 34.0 + layer * 17.0, W + 60.0) - 20.0
			var th := 44.0 + _h(i * 5.0 + layer * 11.0) * 30.0 + layer * 8.0
			POLY([Vector2(tx - 14 - layer * 3, base), Vector2(tx, base - th), Vector2(tx + 14 + layer * 3, base)], col)
			POLY([Vector2(tx - 10 - layer * 3, base - th * 0.4), Vector2(tx, base - th * 0.9), Vector2(tx + 10 + layer * 3, base - th * 0.4)], col)
	_vgrad(150, 215, Color("14223a"), Color("060c18"), 8)
	for i in 6:
		R(fposmod(t * (4.0 + i * 1.5) + i * 90.0, W + 200.0) - 100.0, 146 + i * 9.0, 160 + i * 20.0, 6, Color(0.5, 0.65, 0.9, 0.07))
	for i in 40:
		var gx := _h(i * 1.9) * W
		R(gx + sin(t * 1.4 + gx) * 0.8, 156.0 + _h(i * 4.1) * 56.0 - 3, 1, 3, Color("1e3a4a"))


func _doe() -> void:
	var mode := str(frame.get("mode", "appear"))
	_forest_sky()
	var sx := 104.0
	var tip := Vector2(sx + 14.0, 176.0 - 56.0)
	var with_snape: bool = frame.get("snape", false)
	if with_snape:
		var glow_k := 0.35 + 0.65 * (_ss(0.0, 2.0, t) if mode != "leave" else 1.0)
		snape(sx, 182.0, 92.0, Color(0.8, 0.88, 1.0), sin(t * 1.6) * 0.5)
		GL(sx, 130, 60.0 * glow_k, Color(0.6, 0.8, 1.0, 0.35 * glow_k))
		# varinha erguida
		draw_line(tip + Vector2(-6, 14), tip, Color("2a1a10"), 1.0)
		if mode == "glow":
			GL(tip.x, tip.y, 10.0 + 6.0 * sin(t * 6.0), Color(0.8, 0.95, 1.0, 0.9))
	match mode:
		"glow": _doe_glow(tip if with_snape else Vector2(40, 120))
		"leave": _doe_figure(false, with_snape)
		_: _doe_figure(true, with_snape)


func _doe_glow(from: Vector2) -> void:
	var k := _ss(0.0, 4.0, t)
	var x := lerpf(from.x, 232.0, k)
	var y := lerpf(from.y, 112.0, k) + sin(t * 2.4) * 6.0
	for i in 24:
		var d := float(i) / 24.0
		CIR(x - d * 70.0, y + sin(t * 2.4 - d * 6.0) * 6.0 + d * 8.0, 3.0 * (1.0 - d), Color(0.85, 0.95, 1.0, 0.5 * (1.0 - d)))
	CIR(x, y, 5, Color("ffffff"))
	CIR(x, y, 3, Color("e0f4ff"))
	GL(x, y, 70.0 + 10.0 * sin(t * 3.0), Color(0.6, 0.8, 1.0, 0.9))
	GL(x, 168, 90, Color(0.6, 0.8, 1.0, 0.25 * k))
	for i in 18:
		var ph := fposmod(t * 0.4 + i * 0.055, 1.0)
		R(x + sin(i * 3.7 + t) * 40.0, y + 30.0 - ph * 60.0, 1, 1, Color(0.9, 0.97, 1.0, (1.0 - ph) * k))


func _doe_figure(appearing: bool, with_snape: bool) -> void:
	var a := 1.0
	var X := 262.0 if with_snape else 232.0
	var Y := 176.0
	var head_turn := 0.0
	var walk := 0.0
	if appearing:
		a = _ss(0.0, 3.0, t)
	else:
		a = 1.0 - _ss(2.4, 4.8, t)
		var go := _ss(1.4, 5.0, t)
		X += go * 90.0
		walk = go
		head_turn = _ss(0.0, 1.0, t) * (1.0 - _ss(1.3, 1.9, t))
	GL(X, 130, 130.0 * a, Color(0.55, 0.75, 1.0, 0.5))
	GL(X, 190, 110.0 * a, Color(0.55, 0.75, 1.0, 0.18))
	if appearing:
		for i in 7:
			var ang := -PI / 2 + (i - 3) * 0.28 + sin(t * 0.8 + i) * 0.05
			var p1 := Vector2(X, 120) + Vector2(cos(ang), sin(ang)) * 10.0
			var p2 := Vector2(X, 120) + Vector2(cos(ang), sin(ang)) * 140.0
			var p3 := Vector2(X, 120) + Vector2(cos(ang + 0.05), sin(ang + 0.05)) * 140.0
			POLY([p1, p2, p3], Color(0.7, 0.85, 1.0, 0.08 * a))
	doe_body(X, Y, a, walk, head_turn)
	for i in 46:
		var ph := fposmod(t * 0.45 + i * 0.0217, 1.0)
		var pa := (1.0 - ph) * a * (1.0 if appearing else 0.6 + _ss(2.0, 4.0, t) * 0.8)
		R(X - 40.0 + _h(i * 2.3) * 96.0 + sin(t + i) * 4.0, Y - 10.0 - ph * 120.0, 1, 1, Color(0.9, 0.97, 1.0, pa))
	if appearing and t < 3.5:
		for i in 28:
			var f2 := float(i) / 28.0
			var ang3 := f2 * 9.0 - t * 2.4
			var rad := (1.0 - f2) * 54.0 * (1.0 - _ss(2.0, 3.5, t))
			R(X + cos(ang3) * rad, Y - 56.0 + sin(ang3) * rad * 0.7, 2, 2, Color(0.95, 1.0, 1.0, f2 * 0.9))


## Corça de prata (silhueta luminosa) com os pés em (X, Y); `a` = opacidade; escala 2x.
func doe_body(X: float, Y: float, a: float, walk: float, head_turn: float, sc := CS) -> void:
	var sil := Color(0.86, 0.94, 1.0)
	draw_set_transform(Vector2(floorf(X), floorf(Y)), 0.0, Vector2(sc, sc))
	var x := 0.0
	var y := 0.0
	var bob := sin(t * 1.6) * 0.8
	var step := sin(t * 5.0) * 3.0 * walk
	var body_c := Color(sil.r, sil.g, sil.b, a)
	var shade := Color(0.6, 0.78, 1.0, a)
	var leg_xs: Array = [-12.0, -7.0, 8.0, 13.0]
	for li in leg_xs.size():
		var lx: float = leg_xs[li]
		var sgn := 1.0 if li % 2 == 0 else -1.0
		R(x + lx + step * sgn, y - 20 + bob, 2, 20, shade)
		R(x + lx + step * sgn, y - 2, 3, 2, body_c)
	POLY(_ell(Vector2(x, y - 26.0 + bob), 17.0, 8.0), body_c)
	POLY(_ell(Vector2(x + 2, y - 23.0 + bob), 14.0, 4.0), shade)
	var hx := x + 16.0 + head_turn * 4.0
	var hy := y - 48.0 + bob - head_turn * 2.0
	POLY([Vector2(x + 9, y - 29 + bob), Vector2(x + 14, y - 32 + bob), Vector2(hx + 2, hy + 3), Vector2(hx - 1, hy + 1)], body_c)
	# cabeça de cervo: focinho longo, duas orelhas bem separadas
	POLY([Vector2(hx - 3, hy - 1), Vector2(hx + 6, hy - 2), Vector2(hx + 17, hy + 5), Vector2(hx + 16, hy + 8), Vector2(hx + 4, hy + 7), Vector2(hx - 2, hy + 4)], body_c)
	R(hx + 6, hy + 1, 1, 1, Color(0.1, 0.2, 0.4, a))
	POLY([Vector2(hx - 2, hy - 1), Vector2(hx - 11, hy - 5), Vector2(hx - 2, hy - 4)], shade)
	POLY([Vector2(hx + 3, hy - 2), Vector2(hx + 9, hy - 10), Vector2(hx + 7, hy - 1)], body_c)
	R(hx + 16, hy + 5, 2, 2, Color(0.3, 0.4, 0.6, a))
	POLY([Vector2(x - 16, y - 30 + bob), Vector2(x - 22, y - 34 + bob), Vector2(x - 17, y - 24 + bob)], body_c)
	for i in 30:
		var ang2 := float(i) / 30.0 * TAU
		R(x + cos(ang2) * 20.0 + sin(t * 2.0 + i) * 3.0, y - 30.0 + sin(ang2) * 14.0 + bob, 1, 1, Color(0.9, 0.97, 1.0, 0.5 * a))
	_shadow(Vector2(x, y + 1), 22, 3, Color(0.5, 0.7, 1.0, 0.25 * a))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	GL(X, Y - 28.0 * sc, 35.0 * sc * a, Color(0.7, 0.85, 1.0, 0.6))
