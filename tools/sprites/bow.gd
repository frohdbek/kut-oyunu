extends RefCounted
## Teke boynuzundan yay: tutamak sargılı, kollar kemik rengi, ak kiriş. Alp'in elinde ve yere bırakılmışken çizilir.

const Palette := preload("res://tools/sprites/palette.gd")
const Canvas := preload("res://tools/sprites/pixel_canvas.gd")
const REACH := 11.0 ## Tutamaktan kol ucuna


## direction: okun gideceği yön; yay ona dik durur, kollar geriye kıvrılır. pull: kirişin çekilme payı.
## held verilirse kiriş o ele çekilir ve üstüne ok takılır.
## cracked: üst kol çatlamış, iple sarılıp tutturulmuştur (Kırık Yay).
static func draw(canvas: Canvas, hand: Vector2, direction: Vector2, pull := 3.0, held := Vector2.INF, cracked := false) -> void:
	var side := direction.rotated(PI * 0.5)
	var tips: Array[Vector2] = []
	for sign: float in [-1.0, 1.0]:
		var last := hand
		var bent := cracked and sign < 0.0
		for i in range(1, 12):
			var t := i / 11.0
			var at := hand + side * sign * t * REACH - direction * (t * t * 4.0) + direction * (pow(t, 6.0) * 2.0)
			if bent and t > 0.45: # Çatlaktan öteye geri sarkar
				at -= direction * (t - 0.45) * 13.0
			canvas.line(last, at, Palette.BONE[1] if t > 0.3 else Palette.LEATHER[2])
			if bent and i in [4, 5, 6]: # Kızıl iple sarılı yarık, üstünde kıymık
				canvas.line(at - direction * 1.4, at + direction * 1.4, Palette.CRIMSON[3 if i == 5 else 2])
			if bent and i == 6:
				canvas.line(at + direction, at + direction * 4.0 + side * sign * 3.0, Palette.BONE[3])
				canvas.line(at + direction, at + direction * 3.0 - side * sign, Palette.BONE[3])
			last = at
		tips.append(last)
		canvas.dot(last, Palette.BONE[3])
	var nock := hand - direction * (2.0 + pull) if held == Vector2.INF else held
	canvas.line(tips[0], nock, Palette.BONE[2])
	canvas.line(tips[1], nock, Palette.BONE[2])
	if held != Vector2.INF:
		var tip := hand + direction * 7.0
		canvas.line(nock, tip, Palette.LEATHER[3])
		canvas.line(tip - direction * 2.0, tip, Palette.STEEL[3])
		canvas.line(nock, nock + direction * 2.0, Palette.CRIMSON[2])
	canvas.dot(hand, Palette.GOLD[2])
