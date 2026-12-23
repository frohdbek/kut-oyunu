extends "res://tools/environment/prop.gd"
## Üzüt: ölünün serseri ruhu. Mezar keçesine sarılı, kurumuş bir beden; yüzü çukur gözlü kurukafa, çenesi bağlı.
## Belden aşağısı yırtık kefen ve dumandır. Göğüs kafesinin içinde sönmeye yüz tutmuş soluk yeşil kor: yarım kalmış kutu.
## Albastı'nın klonlarından bilerek ayrıdır: saçı, kaftanı yoktur.

const SHROUD: Array[Color] = [Color("14181a"), Color("343d3b"), Color("67736a"), Color("a7b39c")]
const DEEP: Array[Color] = [Color("0a0d0f"), Color("1a2022"), Color("2d3735"), Color("48544e")]
const BONE: Array[Color] = [Color("3a3a2e"), Color("7d7a5e"), Color("bdb78f"), Color("ece7c4")]
const GLOW: Array[Color] = [Color("7dffb0"), Color("d8ffe2")]


func _init() -> void:
	super()
	frame_size = Vector2i(144, 112)
	foot = Vector2(72, 108)
	is_lit = false
	glow_colors = GLOW.duplicate()
	rest = {hunch = 14.0, wave = 0.0, near = Vector2(17, 10), far = Vector2(21, 3), jaw = 0.0, lift = 0.0, fade = 0.0, drop = 0.0}


func draw(canvas: Canvas, p: Dictionary) -> void:
	var waist := Vector2(-2, -34.0 + p.drop)
	var chest := waist + Vector2(0, -21).rotated(deg_to_rad(p.hunch))
	var neck := chest + Vector2(3, -6).rotated(deg_to_rad(p.hunch))
	var head := neck + Vector2(8, -6)
	_smoke(canvas, waist, p)
	_arm(canvas, chest + Vector2(5, -2), p.far, DEEP, p)
	# Sırtın kamburundan sarkan kefen
	canvas.cloth(PackedVector2Array([neck + Vector2(-2, -4), chest + Vector2(-12, 0), waist + Vector2(-13, 6), waist + Vector2(-18.0 + sin(p.wave * TAU) * 3.0, 20), waist + Vector2(-4, 10), chest + Vector2(2, 4)]), SHROUD, 2)
	canvas.merged([[waist, chest, 6.5, 10.0], [chest, neck, 10.0, 5.0]], SHROUD, SHROUD[0])
	# Açık göğüs kafesi, içinde kor
	var heart := chest + Vector2(4, 3)
	canvas.ellipse(heart, Vector2(6.5, 8.0), [DEEP[0], DEEP[0], DEEP[0], DEEP[1]] as Array[Color])
	var beat: float = 3.4 + sin(p.wave * TAU) * 0.7
	if p.fade < 0.5:
		canvas.ellipse(heart + Vector2(0, 1), Vector2(beat, beat + 0.6), [GLOW[0], GLOW[0], GLOW[1], GLOW[1]] as Array[Color])
	for i in 4:
		canvas.line(heart + Vector2(-6, -7 + i * 5), heart + Vector2(6, -5 + i * 5), BONE[2])
	for i in 5: # Sargılar
		var at := waist.lerp(chest, i * 0.11) + Vector2(-7, 2)
		canvas.line(at, at + Vector2(13, -3), SHROUD[3 if i % 2 == 0 else 1])
	_head(canvas, head, p)
	_arm(canvas, chest + Vector2(-2, -1), p.near, SHROUD, p)
	canvas.outline()


## Başlık gibi çekilmiş kefenin içinde kurukafa.
func _head(canvas: Canvas, at: Vector2, p: Dictionary) -> void:
	canvas.merged([[at + Vector2(-5, 8), at + Vector2(-4, -4), 8.0, 9.0], [at + Vector2(-4, -4), at + Vector2(-12, -11), 8.0, 2.0]], SHROUD, SHROUD[0])
	canvas.ellipse(at + Vector2(2, 0), Vector2(7.5, 9.0), [DEEP[0], DEEP[0], DEEP[1], DEEP[1]] as Array[Color])
	canvas.ellipse(at + Vector2(3, -2), Vector2(6.0, 6.2), BONE)
	canvas.capsule(at + Vector2(2, 4.5 + p.jaw * 5.0), at + Vector2(5.5, 5.5 + p.jaw * 5.0), 2.4, 1.6, BONE)
	if p.jaw > 0.3: # Açık ağız
		canvas.ellipse(at + Vector2(4.5, 3.5 + p.jaw * 2.0), Vector2(2.6, 1.0 + p.jaw * 2.2), [DEEP[0], DEEP[0], DEEP[0], DEEP[0]] as Array[Color])
	canvas.line(at + Vector2(0, 2), at + Vector2(3, 5), BONE[0], true) # Çökük yanak
	for i in 4: # Dişler
		canvas.line(at + Vector2(3 + i * 2, 2), at + Vector2(3 + i * 2, 4), BONE[0] if i % 2 else BONE[3])
	for eye: Vector2 in [Vector2(2, -2), Vector2(7, -2)]:
		canvas.ellipse(at + eye, Vector2(2.2, 2.6), [DEEP[0], DEEP[0], DEEP[0], DEEP[0]] as Array[Color])
		if p.fade < 0.5:
			canvas.ellipse(at + eye, Vector2(1.1, 1.1), [GLOW[0], GLOW[0], GLOW[1], GLOW[1]] as Array[Color])
			canvas.dot(at + eye + Vector2(0, 1), GLOW[0])
	canvas.dot(at + Vector2(5, 1), DEEP[0])
	canvas.line(at + Vector2(-2, 7.0 + p.jaw * 3.0), at + Vector2(9, 6.0 + p.jaw * 4.0), SHROUD[3]) # Çene bağı
	canvas.line(at + Vector2(-3, 7), at + Vector2(-1, -8), SHROUD[3])


## Kurumuş, gereğinden uzun kol; ucunda dört uzun parmak, bileğinden sargı sarkar.
func _arm(canvas: Canvas, from: Vector2, reach: Vector2, ramp: Array[Color], p: Dictionary) -> void:
	var hand := from + reach
	var elbow := from.lerp(hand, 0.5) + Vector2(-5, 5)
	var bone: Array[Color] = BONE if ramp == SHROUD else DEEP
	canvas.merged([[from, elbow, 4.4, 2.6]], ramp, ramp[0])
	canvas.merged([[elbow, hand, 2.0, 1.6]], bone, bone[0])
	var aim := (hand - elbow).normalized()
	for i in 4:
		var dir := aim.rotated(deg_to_rad(-34.0 + i * 24.0))
		canvas.line(hand, hand + dir * 5.0, bone[2])
		canvas.line(hand + dir * 5.0, hand + dir.rotated(0.6) * 9.0, bone[3])
	var strip := elbow.lerp(hand, 0.4)
	for i in 3:
		canvas.line(strip + Vector2(i, 0), strip + Vector2(i - 3.0 + sin(p.wave * TAU + i) * 2.0, 9.0 + i * 2.0), ramp[2])


## Kefenin yırtık uçları dumana karışır.
func _smoke(canvas: Canvas, waist: Vector2, p: Dictionary) -> void:
	for i in 7:
		var at := waist + Vector2(-7.0 + i * 2.2, 1)
		var long: float = 22.0 + 10.0 * noise(i, 3.0)
		var last := at
		for step in 5:
			var t := (step + 1) / 5.0
			var next := at + Vector2(-t * t * 15.0 + sin(p.wave * TAU + t * 4.0 + i * 0.9) * 3.4 * t, long * t)
			canvas.capsule(last, next, 3.8 * (1.0 - t * 0.7), 3.8 * (1.0 - t * 0.92), SHROUD if i % 2 == 0 else DEEP)
			last = next
	for i in 5:
		var t := fposmod(p.wave + i * 0.21, 1.0)
		canvas.dot(waist + Vector2(-8.0 - t * 9.0 + i * 3.0, 18.0 + t * 13.0), SHROUD[2])


func _cycle(count: int, changes: Dictionary) -> Array:
	var frames := []
	for i in count:
		var frame := changes.duplicate()
		frame.wave = i / float(count)
		frames.append(pose(frame))
	return frames


func fills_between() -> bool:
	return true


func animations() -> Dictionary:
	var reach := {near = Vector2(21, 2), far = Vector2(25, -4), hunch = 24.0, jaw = 0.4}
	return {
		Idle = {fps = 6.0, loop = true, frames = _cycle(6, {near = Vector2(8, 22), far = Vector2(13, 20), hunch = 18.0})},
		Chase = {fps = 7.0, loop = true, frames = _cycle(6, reach)},
		Chase_move = {fps = 8.0, loop = true, frames = _cycle(6, reach)},
		klon_claw_windup = {fps = 8.0, loop = false, frames = [pose({near = Vector2(2, -16), far = Vector2(16, 4), hunch = 6.0, jaw = 0.5}), pose({near = Vector2(-10, -20), far = Vector2(14, 6), hunch = -2.0, jaw = 1.0, wave = 0.2})]},
		klon_claw_active = {fps = 12.0, loop = false, frames = [pose({near = Vector2(26, -4), far = Vector2(10, 12), hunch = 26.0, jaw = 1.0}), pose({near = Vector2(22, 14), far = Vector2(8, 14), hunch = 32.0, jaw = 0.8, wave = 0.2})]},
		klon_claw_recovery = {fps = 7.0, loop = false, frames = [pose({near = Vector2(16, 18), hunch = 28.0, jaw = 0.4}), pose({hunch = 20.0, wave = 0.3})]},
		Hurt = {fps = 10.0, loop = false, frames = [pose({hunch = -14.0, jaw = 1.0, near = Vector2(8, -12), far = Vector2(14, -14)}), pose({hunch = -4.0, jaw = 0.6})]},
		Stunned = {fps = 5.0, loop = true, frames = _cycle(4, {hunch = 40.0, drop = 8.0, near = Vector2(6, 22), far = Vector2(12, 20), jaw = 0.7})},
		Dead = {fps = 14.0, loop = false, frames = [pose({hunch = -14.0, jaw = 1.0, near = Vector2(8, -12), far = Vector2(14, -14)}), pose({hunch = 10.0, jaw = 1.0, drop = 4.0, wave = 0.3}), pose({hunch = 34.0, drop = 10.0, fade = 1.0, wave = 0.6, near = Vector2(6, 22), far = Vector2(12, 20)}), pose({hunch = 50.0, drop = 16.0, fade = 1.0, wave = 0.9, near = Vector2(6, 16), far = Vector2(12, 14)})]},
	}
