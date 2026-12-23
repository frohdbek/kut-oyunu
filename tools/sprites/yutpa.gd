extends "res://tools/environment/prop.gd"
## Yutpa: "diri diri yutan", timsaha benzer yeraltı canavarı. Koyu kestane derili, uzun boyunlu, koca ağızlı, dört
## kısa ayaklı, uzun çatal kuyruklu; böğründe kalın bir örgü (Ögel M1 s. 440–441, kam giysisindeki sureti).
## Er Yutpa'nın üst dudağı göğü, alt dudağı yeri kaplar (Ögel M2 s. 565–566): ağız açılınca gövdeden büyüktür.
## Gözleri bakır düğme gibi yanar. Yutunca karnı şişer, içindeki alp'in elleri derisinden belli olur.

const HIDE: Array[Color] = [Color("0d0708"), Color("2a1413"), Color("4f2820"), Color("865038")]
const FAR: Array[Color] = [Color("080405"), Color("180b0c"), Color("2c1514"), Color("46251f")]
const PLATE: Array[Color] = [Color("14090a"), Color("3a1c18"), Color("74442f"), Color("bb8353")]
const BELLY: Array[Color] = [Color("2c1a17"), Color("5d4033"), Color("94705a"), Color("c8a583")]
const MAW: Array[Color] = [Color("12020a"), Color("3f0614"), Color("8a1426"), Color("d0403c")]
const TOOTH: Array[Color] = [Color("5a4a3c"), Color("a08c6c"), Color("dccba2"), Color("fff6da")]
const COPPER: Array[Color] = [Color("ff9a2e"), Color("ffd98a")]


func _init() -> void:
	super()
	frame_size = Vector2i(264, 152)
	foot = Vector2(124, 144)
	glow_colors = COPPER.duplicate()
	rest = {gape = 0.0, lunge = 0.0, belly = 0.0, crouch = 0.0, step = 0.0, squirm = 0.0, dead = 0.0, tilt = 0.0, wave = 0.0}


func draw(canvas: Canvas, p: Dictionary) -> void:
	var lunge: float = p.lunge * 16.0
	var body := Vector2(-18.0 + lunge * 0.35, -25.0 + p.crouch * 8.0)
	var swell: float = p.belly * 15.0
	_tail(canvas, body + Vector2(-30, 0), p)
	for at: Vector2 in [Vector2(-20, 5), Vector2(24, 5)]:
		_leg(canvas, body + at + Vector2(7, -2), p.step + (0.0 if at.x < 0.0 else 0.5), FAR, lunge)
	# Gövde: sırtı kambur, karnı soluk
	canvas.merged([[body + Vector2(-32, 2), body + Vector2(-8, -2), 11.0, 16.0 + swell * 0.6], [body + Vector2(-8, -2), body + Vector2(20, -2), 16.0 + swell * 0.6, 14.0 + swell * 0.3],
			[body + Vector2(20, -2), body + Vector2(34, -5), 14.0, 10.0]], HIDE, HIDE[0])
	for i in 8: # Karın pulları
		var at := body + Vector2(-26.0 + i * 7.0, 10.0 + swell * 0.6 - absf(i - 3.5) * 0.9)
		canvas.ellipse(at, Vector2(4.2, 3.0), BELLY)
	if p.belly > 0.5: # İçerideki alp: iki el ve bir baş
		for hand: Vector2 in [Vector2(-9, -4), Vector2(9, -6)]:
			var palm := body + Vector2(-6, 0) + hand + Vector2(p.squirm * 5.0, -absf(p.squirm) * 4.0)
			canvas.ellipse(palm, Vector2(4.5, 4.5), PLATE)
			for finger in 4:
				canvas.line(palm, palm + Vector2.from_angle(deg_to_rad(-150.0 + finger * 35.0)) * 6.0, PLATE[3])
		canvas.ellipse(body + Vector2(-5.0 + p.squirm * 3.0, 4.0), Vector2(6, 5), PLATE)
	for i in 9: # Böğründeki örgü
		var at := body + Vector2(-27.0 + i * 7.0, 1.0 + sin(i * 0.8) * 1.2 - swell * 0.2)
		canvas.line(at + Vector2(-3, -2), at + Vector2(3, 2), PLATE[3], true)
		canvas.line(at + Vector2(-3, 2), at + Vector2(3, -2), PLATE[2], true)
	for i in 10: # Sırtın kemik levhaları
		var t := i / 9.0
		var at := body + Vector2(-37.0 + t * 70.0, -12.0 - sin(t * PI) * (6.0 + swell * 0.6))
		var tall := 7.0 + 6.0 * sin(t * PI) - (i % 2) * 2.5
		canvas.cloth(PackedVector2Array([at + Vector2(-5, 4), at + Vector2(-3.5, -tall), at + Vector2(5, 3)]), PLATE, 1)
	for i in 26: # Pullu deri
		var at := body + Vector2(-32.0 + noise(i, 1.0) * 60.0, -12.0 + noise(i, 2.0) * 12.0)
		canvas.line(at, at + Vector2(2, 1), HIDE[3 if i % 3 == 0 else 1], true)
	for at: Vector2 in [Vector2(-26, 6), Vector2(20, 6)]:
		_leg(canvas, body + at, p.step + (0.5 if at.x < 0.0 else 0.0), HIDE, lunge)
	_neck_and_head(canvas, body, lunge, p)
	canvas.outline()


## Uzun, dikenli, ucu çatal kuyruk; gövdenin ardında kıvrılır.
func _tail(canvas: Canvas, root: Vector2, p: Dictionary) -> void:
	var at := root
	var angle := PI + 0.25
	var chain := PackedVector2Array([at])
	for i in 7:
		angle += 0.16 + sin(p.wave * TAU + i * 0.7) * 0.07 - (0.3 if i < 2 else 0.0)
		at += Vector2.from_angle(angle) * 8.5
		at.y = minf(at.y, -3.0)
		chain.append(at)
	var parts := []
	for i in 7:
		parts.append([chain[i], chain[i + 1], 9.5 - i * 1.1, 8.4 - i * 1.1])
	for side: float in [-0.55, 0.5]:
		var fork := at + Vector2.from_angle(angle + side) * 15.0
		parts.append([at, fork, 2.4, 0.6])
	canvas.merged(parts, HIDE, HIDE[0])
	for i in range(1, 7):
		var up := (chain[i] - chain[i - 1]).orthogonal().normalized()
		if up.y > 0.0:
			up = -up
		var base := chain[i] + up * (7.5 - i * 1.0)
		canvas.cloth(PackedVector2Array([base + Vector2(-3, 2), base + up * 6.0 + Vector2(-2, 0), base + Vector2(3, 2)]), PLATE, 1)


func _leg(canvas: Canvas, hip: Vector2, phase: float, ramp: Array[Color], lunge: float) -> void:
	var swing := sin(phase * TAU)
	var paw := Vector2(hip.x + 5.0 + swing * 7.0 + lunge * 0.2, -2.5 - maxf(cos(phase * TAU), 0.0) * 4.0 * absf(signf(fmod(phase, 1.0))))
	var knee := hip.lerp(paw, 0.5) + Vector2(-5, -1)
	canvas.merged([[hip, knee, 8.0, 5.5], [knee, paw, 5.5, 4.0]], ramp, ramp[0])
	for claw in 3:
		canvas.capsule(paw + Vector2(claw * 3.0, 0.5), paw + Vector2(5.0 + claw * 3.2, 2.0), 1.6, 0.6, TOOTH if ramp == HIDE else FAR)


func _neck_and_head(canvas: Canvas, body: Vector2, lunge: float, p: Dictionary) -> void:
	var tilt: float = deg_to_rad(p.tilt)
	var rear: float = clampf(p.gape - 0.4, 0.0, 0.6) # Ağzını açarken boynu geri kıvrılır
	var base := body + Vector2(30, -5)
	var skull := base + Vector2(17.0 + lunge - rear * 10.0, -13.0 - rear * 14.0 + p.crouch * 2.0 + absf(p.lunge) * 9.0)
	var bend := base.lerp(skull, 0.5) + Vector2(-2, -5)
	canvas.merged([[base, bend, 12.0, 10.0], [bend, skull, 10.0, 10.5]], HIDE, HIDE[0])
	for i in 4: # Gırtlağın boğumları
		var at := base.lerp(skull, 0.1 + i * 0.25) + Vector2(3, 7)
		canvas.line(at, at + Vector2(5, -3), BELLY[2], true)
	for i in 4:
		var at := base.lerp(skull, i * 0.28) + Vector2(-5, -10)
		canvas.cloth(PackedVector2Array([at + Vector2(-3, 4), at + Vector2(-4, -6), at + Vector2(5, 3)]), PLATE, 1)
	var open: float = deg_to_rad(3.0 + p.gape * 74.0)
	var upper := Vector2.RIGHT.rotated(-open * 0.62 + tilt + 0.06)
	var lower := Vector2.RIGHT.rotated(open * 0.38 + tilt + 0.06)
	var long: float = 46.0 + p.gape * 8.0
	var hinge := skull + Vector2(3, 3)
	var roof := hinge - upper.orthogonal() * -3.0 if upper.orthogonal().y < 0.0 else hinge - upper.orthogonal() * 3.0
	var chin := hinge + Vector2(0, 4)
	if p.gape > 0.12: # Ağzın içi: boğaz, dil
		canvas.cloth(PackedVector2Array([hinge - upper * 4.0, roof + upper * long * 0.95, hinge.lerp(roof + upper * long, 0.4).lerp(chin + lower * long, 0.4), chin + lower * long * 0.92]), MAW, 1)
		canvas.ellipse(hinge + (upper + lower) * 5.0, Vector2(6.0, 4.0 + p.gape * 8.0), [MAW[0], MAW[0], MAW[0], MAW[1]] as Array[Color])
		var tongue := chin + lower * 14.0 - Vector2(0, 2)
		canvas.merged([[tongue, tongue + lower * 14.0 - Vector2(0, 2.0 * p.gape), 3.4, 2.6], [tongue + lower * 14.0 - Vector2(0, 2.0 * p.gape), tongue + lower * 25.0 - Vector2(0, 7.0 * p.gape), 2.6, 0.8]], MAW, MAW[1])
	# Alt çene
	canvas.merged([[chin - lower * 3.0, chin + lower * long * 0.55, 7.5, 4.6], [chin + lower * long * 0.55, chin + lower * long * 0.94, 4.6, 4.2]], HIDE, HIDE[0])
	canvas.line(chin + lower * 4.0 + Vector2(0, 5), chin + lower * long * 0.9 + Vector2(0, 3), BELLY[2], true)
	# Üst çene: burnu kalkık, kaşı çıkık
	canvas.merged([[roof - upper * 6.0, roof + upper * 14.0, 10.0, 7.0], [roof + upper * 14.0, roof + upper * long * 0.82, 7.0, 4.4], [roof + upper * long * 0.82, roof + upper * long, 5.6, 4.4]], HIDE, HIDE[0])
	var top := upper.orthogonal() if upper.orthogonal().y < 0.0 else -upper.orthogonal()
	for i in 5: # Burun sırtı
		var at := roof + upper * (15.0 + i * 6.0) + top * (6.0 - i * 0.5)
		canvas.ellipse(at, Vector2(2.4, 1.8), PLATE)
	canvas.ellipse(roof + upper * (long - 2.0) + top * 4.5, Vector2(3.4, 2.6), PLATE)
	canvas.dot(roof + upper * (long - 1.0) + top * 5.0, HIDE[0])
	# Dişler: iç içe geçen kazıklar, köpek dişleri uzun
	for i in 9:
		var t := 0.22 + i * 0.09
		var fang := 5.0 + (4.5 if i in [3, 7] else 0.0) + (i % 2) * 1.2
		var from := roof + upper * long * t - top * (4.6 - t * 1.2)
		canvas.cloth(PackedVector2Array([from - upper * 1.8, from + upper * 1.8, from - top * fang]), TOOTH, 1)
		from = chin + lower * long * (t - 0.03) + top * (4.4 - t)
		canvas.cloth(PackedVector2Array([from - lower * 1.6, from + lower * 1.6, from + top * (fang - 1.0)]), TOOTH, 1)
	# Kaş ve bakır göz
	var brow := roof + upper * 3.0 + top * 7.0
	canvas.ellipse(brow, Vector2(6.0, 4.8), PLATE)
	if p.dead < 0.5:
		canvas.ellipse(brow + upper * 2.0 - top * 0.5, Vector2(3.0, 2.4), [COPPER[0], COPPER[0], COPPER[1], COPPER[1]] as Array[Color])
		canvas.line(brow + upper * 2.0 + top * 1.5, brow + upper * 2.0 - top * 2.0, HIDE[0])
	canvas.capsule(brow - upper * 5.0 + top * 2.0, brow + upper * 5.5 + top * 2.6, 2.0, 1.2, HIDE)
	canvas.capsule(brow - upper * 4.0 + top * 2.0, brow - upper * 13.0 + top * 8.0, 2.4, 0.6, PLATE) # Geriye yatık boynuz
	if p.gape > 0.5 and p.dead < 0.5: # Salya
		for i in 3:
			var t := 0.4 + i * 0.2
			canvas.line(roof + upper * long * t - top * 8.0, roof + upper * long * t - top * 8.0 + Vector2(0, 6.0 + i * 3.0), BELLY[3], true)


func fills_between() -> bool:
	return true


func animations() -> Dictionary:
	var breath := []
	for i in 4:
		breath.append(pose({gape = 0.1 + 0.08 * sin(i / 4.0 * TAU), crouch = 0.2, wave = i / 4.0}))
	var walk := []
	for i in 6:
		walk.append(pose({step = i / 6.0, gape = 0.15, crouch = 0.1 + 0.1 * sin(i / 6.0 * TAU), wave = i / 6.0}))
	var full := []
	for i in 4:
		full.append(pose({belly = 1.0, squirm = sin(i / 4.0 * TAU), gape = 0.05, crouch = 0.3, wave = i / 4.0}))
	return {
		Idle = {fps = 4.0, loop = true, frames = breath},
		Chase = {fps = 4.0, loop = true, frames = breath},
		Chase_move = {fps = 7.0, loop = true, frames = walk},
		# Isırık: ağzı açar, kapatır
		yutpa_bite_windup = {fps = 7.0, loop = false, frames = [pose({gape = 0.4, crouch = 0.4}), pose({gape = 0.8, crouch = 0.6, tilt = -6.0})]},
		yutpa_bite_active = {fps = 10.0, loop = false, frames = [pose({gape = 0.5, lunge = 0.6}), pose({gape = 0.0, lunge = 0.8})]},
		yutpa_bite_recovery = {fps = 6.0, loop = false, frames = [pose({gape = 0.0, lunge = 0.5}), pose({gape = 0.1, lunge = 0.2})]},
		# Yutma: ağzı sonuna dek açar, öne atılır
		yutpa_swallow_windup = {fps = 5.0, loop = false, frames = [
			pose({gape = 0.6, crouch = 0.6}), pose({gape = 1.0, crouch = 0.9, tilt = -4.0}), pose({gape = 1.0, crouch = 1.0, tilt = -8.0}),
		]},
		yutpa_swallow_active = {fps = 9.0, loop = false, frames = [pose({gape = 1.0, lunge = 1.0}), pose({gape = 0.7, lunge = 1.2})]},
		yutpa_swallow_recovery = {fps = 5.0, loop = false, frames = [pose({gape = 0.0, lunge = 0.8}), pose({gape = 0.0, lunge = 0.3})]},
		Full = {fps = 6.0, loop = true, frames = full},
		Hurt = {fps = 10.0, loop = false, frames = [pose({gape = 0.6, tilt = -10.0, crouch = 0.3}), pose({gape = 0.2})]},
		Stunned = {fps = 4.0, loop = true, frames = [pose({gape = 0.9, crouch = 1.0, tilt = 10.0}), pose({gape = 0.7, crouch = 1.0, tilt = 6.0})]},
		Dead = {fps = 7.0, loop = false, frames = [
			pose({gape = 1.0, tilt = -12.0}), pose({gape = 0.8, crouch = 1.0, dead = 1.0}), pose({gape = 0.6, crouch = 1.4, dead = 1.0}),
		]},
	}
