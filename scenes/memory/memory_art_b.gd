class_name MemoryArtB
extends MemoryArt
## Cenas das memórias novas:  "frost" (Fase 4) · "vial" (Fase 5) · "tower" (Fase 6) · "montage" (final).

func _dispatch(art_name: String) -> void:
	match art_name:
		"frost": _frost()
		"vial": _vial()
		"tower": _tower()
		"montage": _montage()
		_: super(art_name)


# ================================================================== FASE 4: A ESPADA SOB O GELO
func _frost() -> void:
	var phase := str(frame.get("phase", "forest"))
	_vgrad(0, 150, Color("0a1830"), Color("2a4a72"), 14)
	for i in 60:
		R(_h(i * 1.7) * W, _h(i * 3.1) * 100.0, 1, 1, Color(0.9, 0.95, 1.0, 0.35 + 0.65 * absf(sin(t * (0.7 + _h(i) * 2.0) + i))))
	GL(92, 42, 90, Color(0.6, 0.75, 1.0, 0.32))
	CIR(92, 42, 13, Color("eef4ff"))
	CIR(88, 39, 11, Color("0f2040"))
	CIR(92, 42, 12, Color("dfeaff"))
	# montanhas e pinheiros nevados
	var mt: Array = [Vector2(0, 150)]
	for i in range(0, 61):
		mt.append(Vector2(i * 8.0, 112.0 + sin(i * 0.22) * 14.0 + sin(i * 0.5 + 2.0) * 5.0))
	mt.append(Vector2(W, 150))
	POLY(mt, Color("4a6a92"))
	for layer in 3:
		var cols: Array = [Color("143048"), Color("0e2438"), Color("081a2a")]
		var base: float = [142.0, 152.0, 166.0][layer]
		for i in 15:
			var tx := fposmod(i * 36.0 + layer * 19.0, W + 60.0) - 20.0
			var th := 40.0 + _h(i * 5.0 + layer * 11.0) * 28.0 + layer * 8.0
			var wdt := 13.0 + layer * 3.0
			POLY([Vector2(tx - wdt, base), Vector2(tx, base - th), Vector2(tx + wdt, base)], cols[layer])
			POLY([Vector2(tx - wdt * 0.7, base - th * 0.45), Vector2(tx, base - th), Vector2(tx + wdt * 0.7, base - th * 0.45)], Color(0.82, 0.9, 1.0, 0.5 - layer * 0.12))
	# chão de neve
	_vgrad(150, 215, Color("a8c4e0"), Color("5a7aa4"), 8)
	for i in 5:
		R(fposmod(t * (3.0 + i) + i * 100.0, W + 200.0) - 100.0, 146 + i * 11.0, 150, 5, Color(0.8, 0.9, 1.0, 0.1))
	# lago congelado
	var pc := Vector2(318.0, 178.0)
	POLY(_ell(pc, 124, 28), Color("e6f2ff"))
	POLY(_ell(pc, 118, 24), Color("5f8fb8"))
	POLY(_ell(pc + Vector2(0, -2), 104, 17), Color("86b4d8"))
	for i in 8:
		R(pc.x - 90 + i * 24.0 + sin(t * 0.5 + i) * 2.0, pc.y - 12 + (i % 3) * 7, 14 + (i % 3) * 8, 1, Color(0.9, 0.97, 1.0, 0.55))
	# espada sob o gelo
	var pond := phase in ["pond", "watch", "leave"]
	var glow := 0.45 + (0.55 * _ss(0.0, 4.0, t) if pond else 0.0)
	var rise := _ss(2.0, 6.0, t) if phase == "leave" else 0.0
	var sp := pc + Vector2(-6.0, 2.0 - rise * 60.0)
	var ang := -0.32 + rise * 0.28
	var dir := Vector2(cos(ang), sin(ang))
	var nrm := Vector2(-dir.y, dir.x)
	var blade := [sp - dir * 46.0, sp + dir * 44.0 + nrm * 0.0, sp + dir * 38.0 + nrm * 4.0, sp - dir * 42.0 + nrm * 5.0]
	var a_b := 0.55 + 0.4 * glow if rise <= 0.0 else 1.0
	POLY([sp - dir * 44.0 - nrm * 3.0, sp + dir * 46.0, sp - dir * 44.0 + nrm * 3.0], Color(0.8, 0.92, 1.0, a_b))
	POLY([sp - dir * 44.0 - nrm * 1.0, sp + dir * 40.0, sp - dir * 44.0 + nrm * 1.0], Color(1, 1, 1, a_b))
	var hilt := sp - dir * 47.0
	POLY([hilt - nrm * 7.0, hilt + nrm * 7.0, hilt + nrm * 7.0 - dir * 3.0, hilt - nrm * 7.0 - dir * 3.0], Color(0.85, 0.65, 0.2, a_b))
	CIR(hilt.x - dir.x * 8.0, hilt.y - dir.y * 8.0, 3.0, Color(0.9, 0.15, 0.2, a_b))
	GL(sp.x, sp.y, 58.0 * glow, Color(0.75, 0.9, 1.0, 0.8 * glow))
	if rise > 0.0:
		POLY([sp + Vector2(-6, 0), sp + Vector2(6, 0), sp + Vector2(30, -140), sp + Vector2(-30, -140)], Color(0.8, 0.92, 1.0, 0.1 * rise))
	# rachaduras no gelo
	if pond:
		var ck := _ss(0.5, 4.5, t)
		for i in 9:
			var a2 := -0.3 + i * 0.7 + 0.2
			var len := (20.0 + _h(i * 3.0) * 36.0) * ck
			var p0 := sp + Vector2(cos(a2) * 6.0, sin(a2) * 3.0)
			var p1 := p0 + Vector2(cos(a2) * len, sin(a2) * len * 0.35)
			draw_line(p0.floor(), p1.floor(), Color(1, 1, 1, 0.75 * ck), 1.0)
	# neve caindo
	for i in 80:
		var fx := fposmod(_h(i * 2.0) * W + sin(t * 0.7 + i) * 10.0 - t * 6.0, W)
		var fy := fposmod(t * (14.0 + _h(i + 5.0) * 16.0) + _h(i + 9.0) * H, H)
		R(fx, fy, 1 + (1 if i % 4 == 0 else 0), 1, Color(1, 1, 1, 0.6 + 0.4 * _h(i)))
	# corça
	if phase == "doe":
		var dx := lerpf(-30.0, 210.0, clampf(t / 8.0, 0.0, 1.0))
		doe_body(dx, 190.0, 0.95, 1.0, 0.0)
		for i in 10:
			var fxx := dx - 20.0 - i * 14.0
			R(fxx, 190, 3, 1, Color(0.8, 0.95, 1.0, 0.7 - i * 0.07))
	elif pond:
		var da := 1.0 if phase == "pond" else (0.6 if phase == "watch" else 0.0)
		if phase == "leave":
			da = 1.0 - _ss(0.0, 1.5, t)
		doe_body(196.0, 192.0, da, 0.0, 0.2)
	# Harry (silhueta pequena) à beira do lago
	if phase in ["pond", "watch", "leave"]:
		var hx := lerpf(470.0, 408.0, _ss(1.0, 6.0, t)) if phase == "pond" else 408.0
		var hw := 1.0 if phase != "leave" else 1.0
		_harry(hx, 196.0, hw, phase == "leave" and t > 3.0)
	# Snape escondido atrás de uma árvore grande
	if phase in ["watch", "leave"]:
		var sa := 1.0
		var sx := 112.0
		if phase == "leave":
			sa = 1.0 - _ss(2.0, 5.0, t)
			sx = 112.0 - _ss(1.0, 5.0, t) * 70.0
		snape(sx, 202.0, 100.0, Color(0.7, 0.8, 1.0, sa), sin(t * 1.5) * 0.5, phase == "leave")
		GL(sx, 150, 50.0 * sa, Color(0.7, 0.85, 1.0, 0.3 * sa))
		# tronco em primeiro plano (retorcido, com galhos e neve)
		R(34, 30, 46, 184, Color("1a1410"))
		R(34, 30, 9, 184, Color("0a0806"))
		R(72, 30, 6, 184, Color("3a2e24"))
		POLY([Vector2(24, 214), Vector2(36, 180), Vector2(78, 180), Vector2(92, 214)], Color("1a1410"))
		for i in 10:
			R(38 + _h(i) * 30.0, 40 + i * 17.0, 4, 9, Color("0a0806"))
		POLY([Vector2(78, 70), Vector2(120, 44), Vector2(124, 50), Vector2(80, 82)], Color("1a1410"))
		POLY([Vector2(36, 90), Vector2(0, 62), Vector2(0, 70), Vector2(36, 104)], Color("1a1410"))
		R(100, 46, 22, 3, Color(0.9, 0.95, 1.0, 0.9))
		R(2, 63, 18, 3, Color(0.9, 0.95, 1.0, 0.9))
		for i in 16:
			R(30 + _h(i * 3.0) * 56.0, 28 + _h(i * 7.0) * 12.0, 3, 2, Color(0.95, 0.98, 1.0, 0.85))


func _harry(x: float, y: float, s: float, lifting: bool) -> void:
	draw_set_transform(Vector2(floorf(x), floorf(y)), 0.0, Vector2(1.6 * s, 1.6 * s))
	_shadow(Vector2(0, 1), 8, 2, Color(0, 0, 0, 0.4))
	R(-5, -15, 10, 15, Color("0a0c16"))
	R(-6, -13, 12, 4, Color("1a1c2a"))
	R(-4, -22, 8, 8, Color("1c1814"))
	R(-5, -24, 10, 4, Color("0a0806"))
	R(-3, -19, 1, 1, Color(0.8, 0.9, 1.0))
	R(1, -19, 1, 1, Color(0.8, 0.9, 1.0))
	if lifting:
		R(5, -26, 2, 12, Color("0a0c16"))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# ================================================================== FASE 5: O FRASCO DE MEMÓRIAS
func _vial() -> void:
	var phase := str(frame.get("phase", "study"))
	R(0, 0, W, H, Color("14102a"))
	for row in 14:
		var off := (row % 2) * 18.0
		for bx in 14:
			var sh := _h(row * 17.0 + bx) * 0.06
			R(bx * 36.0 - 18.0 + off + 1, row * 14.0 + 1, 34, 12, Color("221c3a").lightened(sh))
	# estantes com livros
	for sx in [14.0, 376.0]:
		for sy in [24.0, 64.0, 104.0]:
			R(sx, sy + 30, 90, 4, Color("4a2e1a"))
			for k in 9:
				var hh := 20.0 + _h(k * 3.0 + sx + sy) * 8.0
				var bc: Color = [Color("6a2a4a"), Color("2a4a6a"), Color("6a5a2a"), Color("3a6a4a"), Color("5a3a7a")][int(_h(k + sy) * 5.0) % 5]
				R(sx + 4 + k * 9.5, sy + 30 - hh, 8, hh, bc)
				R(sx + 4 + k * 9.5, sy + 30 - hh + 3, 8, 1, Color("c9a04a"))
	# velas
	for cxp in [150.0, 330.0]:
		R(cxp - 2, 70, 5, 16, Color("e8dcb0"))
		var fl := 1.0 + 0.1 * sin(t * 11.0 + cxp)
		POLY([Vector2(cxp - 3, 68), Vector2(cxp + 0.5, 68 - 9 * fl), Vector2(cxp + 4, 68)], Color("ffb02a"))
		GL(cxp, 66, 52.0 * fl, Color(1.0, 0.7, 0.35, 0.4))
	R(0, 186, W, 29, Color("2a1c28"))
	# mesa
	R(0, 176, W, 40, Color("3a2416"))
	R(0, 176, W, 4, Color("6a4528"))
	R(0, 210, W, 5, Color("20140c"))
	# penseira (bacia de pedra com runas)
	var bp := Vector2(352.0, 168.0)
	R(bp.x - 14, bp.y - 4, 28, 14, Color("5a5668"))
	R(bp.x - 20, bp.y + 10, 40, 6, Color("4a4658"))
	POLY(_ell(bp + Vector2(0, -6), 40, 12), Color("6a6678"))
	POLY(_ell(bp + Vector2(0, -6), 34, 9), Color("2a2a40"))
	var swirl := 0.5 + (0.5 if phase in ["fill", "pensieve"] else 0.0)
	POLY(_ell(bp + Vector2(0, -7), 32, 8), Color(0.7, 0.82, 1.0, 0.5 + 0.3 * swirl))
	for k in 5:
		var rr := 6.0 + k * 5.0
		draw_arc(bp + Vector2(0, -7), rr, t * 0.8 + k, t * 0.8 + k + 2.2, 10, Color(1, 1, 1, 0.5), 1.0)
	for k in 8:
		var an := TAU * k / 8.0
		R(bp.x + cos(an) * 38.0, bp.y - 6.0 + sin(an) * 11.0, 2, 1, Color(0.7, 0.9, 1.0, 0.5 + 0.5 * sin(t * 2.0 + k)))
	GL(bp.x, bp.y - 8, 70.0 * swirl, Color(0.65, 0.8, 1.0, 0.5 * swirl))
	# Snape
	var sx2 := 112.0
	var sh := 108.0
	var swr := sh * float(SNAPE_TEX.get_width()) / float(SNAPE_TEX.get_height())
	snape(sx2, 198.0, sh, Color(1.0, 0.92, 0.9), sin(t * 1.6) * 0.5)
	var head := Vector2(sx2 - 0.05 * swr, 198.0 - 0.88 * sh)
	var hand := Vector2(sx2 + 0.053 * swr, 198.0 - 0.762 * sh)
	GL(sx2, 130, 52, Color(1.0, 0.7, 0.4, 0.2))
	# varinha na têmpora e fio de memória
	var vpos := Vector2(232.0, 152.0)
	var drawk := 0.0
	var fillk := 0.0
	if phase == "draw":
		drawk = _ss(0.5, 5.5, t)
		fillk = drawk * 0.55
	elif phase == "fill" or phase == "pensieve":
		drawk = 1.0
		fillk = 0.55 + 0.45 * _ss(0.0, 3.0, t) if phase == "fill" else 1.0
	if phase != "study":
		draw_line(hand.floor(), (head + Vector2(5, 3)).floor(), Color("2a1a10"), 1.0)
		GL(head.x + 5, head.y + 3, 14, Color(0.8, 0.9, 1.0, 0.7))
		# fio prateado: curva da têmpora até o frasco
		var n := 46
		var shown := int(n * drawk)
		for i in shown:
			var f := float(i) / n
			var p := head.lerp(vpos + Vector2(0, -22), f)
			p.y -= sin(f * PI) * 38.0
			p.x += sin(f * 9.0 + t * 3.0) * 3.0 * (1.0 - f)
			R(p.x, p.y, 2, 2, Color(0.85, 0.95, 1.0, 0.9))
			if i % 4 == 0:
				GL(p.x, p.y, 7, Color(0.7, 0.85, 1.0, 0.5))
	# frasco (na mesa ou virado sobre a penseira)
	var vp2 := vpos
	var tilt := 0.0
	if phase == "pensieve":
		var mv := _ss(0.0, 3.0, t)
		vp2 = vpos.lerp(bp + Vector2(-8, -34), mv)
		tilt = mv * 1.1
	draw_set_transform(vp2.floor(), tilt, Vector2.ONE)
	R(-6, -22, 12, 22, Color(0.8, 0.9, 1.0, 0.3))
	var lvl := (1.0 - fillk) * 18.0 if phase != "pensieve" else (1.0 - (1.0 - _ss(0.5, 3.0, t))) * 0.0
	if phase != "pensieve" or t < 2.5:
		R(-5, -3 - (fillk * 17.0 if phase != "pensieve" else (1.0 - _ss(0.8, 2.6, t)) * 17.0), 10, (fillk * 17.0 if phase != "pensieve" else (1.0 - _ss(0.8, 2.6, t)) * 17.0), Color(0.8, 0.92, 1.0, 0.9))
	R(-4, -27, 8, 5, Color("8a5a34"))
	R(-3, -22, 6, 3, Color(0.8, 0.9, 1.0, 0.3))
	draw_rect(Rect2(-6, -22, 12, 22), Color("1a1026"), false, 1.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	GL(vp2.x, vp2.y - 10, 22.0 * (0.4 + fillk), Color(0.75, 0.88, 1.0, 0.7 * (0.3 + fillk)))
	if phase == "pensieve":
		# fio escorrendo para a bacia e lembranças subindo
		var pour := _ss(1.4, 2.4, t) * (1.0 - _ss(3.0, 3.6, t))
		if pour > 0.0:
			for i in 14:
				var f2 := float(i) / 14.0
				R(vp2.x + 6.0 + f2 * 4.0, vp2.y - 6.0 + f2 * (bp.y - vp2.y + 2.0), 1, 3, Color(0.85, 0.95, 1.0, pour))
		var show := _ss(3.0, 5.0, t)
		for i in 4:
			var ix := bp.x - 36.0 + i * 24.0
			var iy := bp.y - 32.0 - fposmod(t * 6.0 + i * 20.0, 26.0) - show * 8.0
			var ia := show * (0.5 + 0.5 * sin(t * 2.0 + i))
			GL(ix, iy, 16, Color(0.7, 0.85, 1.0, 0.5 * ia))
			match i:
				0:
					R(ix - 2, iy - 2, 4, 4, Color(1.0, 0.7, 0.85, ia))
					R(ix - 1, iy + 2, 1, 5, Color(0.6, 0.9, 0.7, ia))
				1:
					R(ix - 5, iy - 3, 10, 7, Color(0.95, 0.88, 0.7, ia))
					R(ix, iy - 3, 1, 7, Color(0.4, 0.3, 0.2, ia))
				2:
					R(ix - 4, iy - 1, 9, 4, Color(0.85, 0.95, 1.0, ia))
					R(ix + 4, iy - 5, 2, 5, Color(0.85, 0.95, 1.0, ia))
				3:
					R(ix, iy - 7, 2, 12, Color(0.9, 0.95, 1.0, ia))
					R(ix - 3, iy + 4, 8, 2, Color(0.95, 0.75, 0.3, ia))
	for i in 20:
		var ph := fposmod(t * 0.12 + i * 0.05, 1.0)
		R(_h(i * 3.0) * W, 190.0 - ph * 150.0, 1, 1, Color(1, 0.9, 0.7, 0.4 * (1.0 - ph)))


# ================================================================== FASE 6: UMA PENA DE FÊNIX
func _tower() -> void:
	var phase := str(frame.get("phase", "calm"))
	var dawn := _ss(0.0, 8.0, t) * 0.5 if phase == "promise" else 0.0
	_vgrad(0, 160, Color("070b22").lerp(Color("3a2a5a"), dawn), Color("2a3a6a").lerp(Color("ff9a5a"), dawn), 14)
	for i in 80:
		R(_h(i * 1.7) * W, _h(i * 3.1) * 120.0, 1, 1, Color(0.9, 0.93, 1.0, (0.3 + 0.7 * absf(sin(t * (0.8 + _h(i) * 2.0) + i))) * (1.0 - dawn)))
	var moon := Vector2(330.0, 56.0)
	GL(moon.x, moon.y, 100, Color(0.7, 0.8, 1.0, 0.3))
	CIR(moon.x, moon.y, 22, Color("f4f0dc"))
	CIR(moon.x - 6, moon.y - 4, 3, Color("d8d4c0"))
	CIR(moon.x + 7, moon.y + 6, 4, Color("d8d4c0"))
	for i in 4:
		R(fposmod(i * 150.0 + t * 4.0, 640.0) - 80.0, 30.0 + i * 22.0, 80, 5, Color(0.25, 0.3, 0.5, 0.5))
	# castelo ao longe
	var cs := Color("0c1030").lerp(Color("2a2040"), dawn)
	R(250, 140, 230, 40, cs)
	for tw in [Vector2(262, 100), Vector2(300, 86), Vector2(344, 110), Vector2(392, 78), Vector2(430, 104), Vector2(458, 92)]:
		R(tw.x, tw.y, 16, 150 - tw.y, cs)
		POLY([Vector2(tw.x - 2, tw.y), Vector2(tw.x + 8, tw.y - 18), Vector2(tw.x + 18, tw.y)], cs)
		for k in 3:
			if _h(tw.x + k) > 0.35:
				R(tw.x + 6, tw.y + 10 + k * 14, 3, 4, Color("ffd45a"))
	# piso da torre e ameias
	R(0, 168, W, 47, Color("3a3650"))
	for i in 24:
		R(i * 22.0, 168 + (i % 3) * 14, 20, 2, Color("2a2640"))
	R(0, 160, W, 10, Color("5a5670"))
	for i in 12:
		R(i * 44.0 + 6.0, 148, 28, 14, Color("5a5670"))
		R(i * 44.0 + 6.0, 148, 28, 2, Color("7a7690"))
	GL(240, 210, 200, Color(0.4, 0.5, 0.9, 0.1))
	# fênix
	var show_phoenix := phase in ["phoenix", "feather", "promise"]
	var ppos := Vector2(-40, 60)
	var pa := 1.0
	if phase == "phoenix":
		var k := clampf(t / 7.0, 0.0, 1.0)
		ppos = Vector2(lerpf(-40.0, 250.0, _ss(0.0, 1.0, k)), lerpf(150.0, 62.0, sin(k * PI * 0.5)) - sin(k * PI) * 30.0)
	elif phase == "feather":
		ppos = Vector2(250.0 + sin(t * 0.8) * 10.0, 58.0 + sin(t * 1.3) * 4.0)
	elif phase == "promise":
		ppos = Vector2(240.0 + cos(t * 0.7) * 120.0, 52.0 + sin(t * 0.7) * 14.0)
	if show_phoenix:
		_phoenix(ppos, t, pa)
	# Snape
	var sx := 128.0
	var sway := sin(t * 1.5) * 0.6
	var hold_k := 0.0
	if phase == "feather":
		hold_k = _ss(3.0, 6.0, t)
	elif phase == "promise":
		hold_k = 1.0
	snape(sx, 196.0, 104.0, Color(0.8, 0.85, 1.0).lerp(Color(1.0, 0.9, 0.8), dawn), sway)
	GL(sx, 140, 50, Color(0.5, 0.6, 1.0, 0.2))
	# pena dourada
	if phase == "feather" or phase == "promise":
		var fp: Vector2
		if phase == "feather":
			var f := clampf(t / 6.0, 0.0, 1.0)
			var from := ppos + Vector2(0, 8)
			var to := Vector2(sx + 18.0, 196.0 - 104.0 * 0.62)
			fp = from.lerp(to, _ss(0.0, 1.0, f))
			fp.x += sin(f * 11.0) * 14.0 * (1.0 - f)
		else:
			fp = Vector2(sx + 8.0, 196.0 - 104.0 * 0.66)
		_feather(fp, t, 1.0)
	# poeira dourada (sorte)
	if phase == "feather" or phase == "promise":
		var gk := _ss(2.0, 6.0, t) if phase == "feather" else 1.0
		for i in 40:
			var a := t * (0.5 + _h(i) * 0.6) + i
			var rad := 20.0 + _h(i * 3.0) * 50.0
			R(sx + cos(a) * rad * 0.6, 150.0 + sin(a) * rad * 0.7 - fposmod(t * 8.0 + i * 7.0, 40.0), 1, 1, Color(1.0, 0.85, 0.35, 0.8 * gk * (0.4 + 0.6 * _h(i + 3.0))))
	for i in 18:
		R(fposmod(_h(i * 2.0) * W - t * 40.0, W), 100.0 + _h(i * 5.0) * 60.0, 6, 1, Color(1, 1, 1, 0.08))


func _phoenix(p: Vector2, tt: float, a: float) -> void:
	var flap := sin(tt * 5.0)
	var S := 1.8
	GL(p.x, p.y, 80, Color(1.0, 0.55, 0.15, 0.7 * a))
	GL(p.x, p.y, 40, Color(1.0, 0.85, 0.4, 0.8 * a))
	draw_set_transform(p.floor(), 0.0, Vector2(S, S))
	# cauda (penas longas ondulantes)
	for k in 5:
		var off := (k - 2) * 4.0
		for s2 in 18:
			var f := float(s2) / 17.0
			var q := Vector2(-6.0 - f * 40.0, 5.0 + off * f + sin(tt * 3.0 - f * 4.0 + k) * 5.0 * f)
			R(q.x, q.y, 2, 2, Color(1.0, 0.75 - f * 0.45, 0.2, (1.0 - f) * a))
	# asas em leque (7 penas por asa)
	for side in [-1.0, 1.0]:
		var root := Vector2(side * 1.0, -1.0)
		for k in 7:
			var base_ang := 1.25 - k * 0.22 + flap * (0.7 - k * 0.05)
			var length := 30.0 - k * 2.2
			var tip := root + Vector2(side * cos(base_ang), -sin(base_ang)) * length
			var perp := Vector2(-(tip - root).y, (tip - root).x).normalized() * 2.2
			var cols: Array = [Color("ffe27a"), Color("ffc03a"), Color("ff9a2a"), Color("ff7a22"), Color("e8541e"), Color("d9381e"), Color("b02a1a")]
			POLY([root + perp, tip, root - perp], cols[k])
	# corpo
	POLY(_ell(Vector2.ZERO, 8, 5), Color("ff7a1e"))
	POLY(_ell(Vector2(1, -1), 5, 3), Color("ffd45a"))
	var hd := Vector2(8, -5)
	CIR(hd.x, hd.y, 3.5, Color("ff9a2a"))
	POLY([hd + Vector2(2, -1), hd + Vector2(7, 1), hd + Vector2(2, 2)], Color("ffd23d"))
	R(hd.x + 1, hd.y - 1, 1, 1, Color("1a0a0a"))
	for k in 3:
		R(hd.x - 2 - k * 2, hd.y - 5 - k, 2, 3 + k, Color("ffcf4a"))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for i in 16:
		var ph := fposmod(tt * 1.4 + i * 0.0625, 1.0)
		R(p.x - 14.0 - ph * 60.0 + sin(i) * 5.0, p.y + ph * 30.0 + sin(i * 2.0) * 5.0, 1, 1, Color(1.0, 0.7, 0.2, (1.0 - ph) * a))


func _feather(p: Vector2, tt: float, a: float) -> void:
	var rot := sin(tt * 2.0) * 0.4 - 0.5
	draw_set_transform(p.floor(), rot, Vector2.ONE)
	GL(0, 0, 18, Color(1.0, 0.8, 0.3, 0.8 * a))
	POLY([Vector2(0, 0), Vector2(4, -8), Vector2(2, -20), Vector2(-1, -9)], Color(1.0, 0.9, 0.4, a))
	POLY([Vector2(0, 0), Vector2(-5, -7), Vector2(-3, -17), Vector2(-1, -8)], Color(1.0, 0.65, 0.2, a))
	R(0, -2, 1, 8, Color("ffe9a0"))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# ================================================================== FINAL: AS SEIS LEMBRANÇAS
func _montage() -> void:
	_vgrad(0, 215, Color("0e0a1e"), Color("2a1a3a"), 14)
	for i in 50:
		R(_h(i * 1.7) * W, _h(i * 3.1) * H, 1, 1, Color(1, 0.95, 0.8, 0.3 + 0.5 * absf(sin(t + i))))
	for i in 6:
		var col := i % 3
		var row := i / 3
		var fx := 24.0 + col * 148.0
		var fy := 14.0 + row * 98.0
		var k := _ss(0.4 + i * 1.0, 1.4 + i * 1.0, t)
		if k <= 0.0:
			continue
		var oy := (1.0 - k) * 14.0
		var cx := fx + 66.0
		var cy := fy + 40.0 + oy
		var accent: Color = [Color("ff6aa8"), Color("e8b84a"), Color("9ad0ff"), Color("7fe3ff"), Color("b86aff"), Color("ffd23d")][i]
		GL(cx, cy, 64.0 * k, Color(accent.r, accent.g, accent.b, 0.35 * k))
		# moldura
		R(fx - 3, fy - 3 + oy, 138, 86, Color(0.9, 0.75, 0.35, k))
		R(fx, fy + oy, 132, 80, Color(0.06, 0.04, 0.12, k))
		R(fx, fy + oy, 132, 80, Color(accent.r, accent.g, accent.b, 0.1 * k))
		_vignette(i, Vector2(cx, cy), k)


func _vignette(i: int, c: Vector2, k: float) -> void:
	var tt := t - (0.9 + i)
	match i:
		0:
			R(c.x, c.y - 4, 1, 26, Color(0.3, 0.7, 0.4, k))
			for p in 6:
				var an := TAU * p / 6.0 + tt * 0.4
				R(c.x + cos(an) * 10.0 - 2, c.y - 8 + sin(an) * 8.0, 5, 3, Color(1.0, 0.45, 0.65, k))
			R(c.x - 2, c.y - 10, 4, 4, Color("ffd45a"))
		1:
			R(c.x - 28, c.y - 18, 27, 36, Color(0.92, 0.85, 0.66, k))
			R(c.x + 1, c.y - 18, 27, 36, Color(0.95, 0.88, 0.7, k))
			R(c.x - 1, c.y - 18, 2, 36, Color(0.4, 0.28, 0.14, k))
			for l in 7:
				R(c.x + 4, c.y - 14 + l * 5, 18, 1, Color(0.2, 0.24, 0.6, k * clampf(tt * 0.8 - l * 0.3, 0, 1)))
				R(c.x - 24, c.y - 14 + l * 5, 20, 1, Color(0.4, 0.34, 0.3, k))
		2:
			doe_body(c.x, c.y + 20.0, k, 0.0, 0.0, 1.0)
		3:
			POLY(_ell(c + Vector2(0, 10), 50, 14), Color(0.55, 0.78, 0.95, k))
			R(c.x - 28, c.y + 8, 56, 2, Color(1, 1, 1, k))
			R(c.x - 34, c.y + 6, 6, 6, Color(0.9, 0.15, 0.2, k))
		4:
			R(c.x - 7, c.y - 14, 14, 28, Color(0.8, 0.9, 1.0, 0.35 * k))
			R(c.x - 6, c.y - 2 - sin(tt) * 2.0, 12, 16, Color(0.85, 0.95, 1.0, 0.9 * k))
			R(c.x - 5, c.y - 20, 10, 6, Color(0.55, 0.35, 0.2, k))
			for w in 10:
				var f := fposmod(tt * 0.6 + w * 0.1, 1.0)
				R(c.x + sin(f * 7.0 + w) * 14.0, c.y - 20 - f * 18.0, 1, 1, Color(0.85, 0.95, 1.0, (1.0 - f) * k))
		5:
			draw_set_transform(c.floor(), -0.5 + sin(tt * 1.5) * 0.2, Vector2(2.0, 2.0))
			POLY([Vector2(0, 8), Vector2(5, -2), Vector2(2, -14), Vector2(-2, -3)], Color(1.0, 0.88, 0.35, k))
			POLY([Vector2(0, 8), Vector2(-6, -1), Vector2(-3, -11), Vector2(-1, -2)], Color(1.0, 0.62, 0.2, k))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
