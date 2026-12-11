extends "res://tools/environment/prop.gd"
## Yutpa: "diri diri yutan" yeraltı canavarı (Ögel M1 s. 441); Er Yutpa'nın üst dudağı göğü, alt dudağı yeri kaplar
## (Ögel M2 s. 565–566). Kısa bacaklı, yere yatık bir gövde; önü baştan başa ağız. Yutunca karnı şişer,
## içindeki alp'in çırpınışı derisinden belli olur.

const HIDE: Array[Color] = [Color("120a0e"), Color("2c1820"), Color("4e2c34"), Color("744650")]
const MAW: Array[Color] = [Color("1a0408"), Color("4a0c14"), Color("8a1c24"), Color("c8443c")]
const TOOTH: Array[Color] = [Color("4a4240"), Color("8c7f6e"), Color("c9bb9d"), Color("f1e6ca")]


func _init() -> void:
	super()
	frame_size = Vector2i(160, 112)
	foot = Vector2(80, 108)
	rest = {gape = 0.0, lunge = 0.0, belly = 0.0, crouch = 0.0, step = 0.0, squirm = 0.0, dead = 0.0, tilt = 0.0}


func draw(canvas: Canvas, p: Dictionary) -> void:
	var lunge: float = p.lunge * 14.0
	var body := Vector2(-10.0 + lunge * 0.4, -22.0 + p.crouch * 6.0)
	var tilt: float = deg_to_rad(p.tilt)
	# Arka bacaklar
	for side: float in [-1.0, 1.0]:
		var hip := body + Vector2(-16.0 + side * 4.0, 8.0)
		var paw := Vector2(hip.x - 2.0 + sin(p.step * TAU + side) * 5.0, 0.0)
		canvas.capsule(hip, paw, 5.0, 3.0, HIDE)
	# Gövde: şişince büyür
	var swell: float = p.belly * 8.0
	canvas.ellipse(body + Vector2(-4, 2), Vector2(30.0 + swell, 18.0 + swell * 0.7), HIDE)
	if p.belly > 0.5:
		# İçerideki alp'in çırpınışı
		var bump := body + Vector2(-6.0 + p.squirm * 8.0, -4.0 - absf(p.squirm) * 5.0)
		canvas.ellipse(bump, Vector2(6, 5), HIDE)
		canvas.dot(bump + Vector2(0, -3), HIDE[3])
	# Sırt dikenleri
	for i in 5:
		var at := body + Vector2(-26.0 + i * 9.0, -16.0 - swell * 0.7 + (i % 2) * 2.0)
		canvas.line(at, at + Vector2(-2, -6), HIDE[3])
	# Ön bacak
	var shoulder := body + Vector2(16.0, 8.0)
	canvas.capsule(shoulder, Vector2(shoulder.x + 4.0 + sin(p.step * TAU) * 5.0 + lunge * 0.5, 0.0), 5.5, 3.5, HIDE)
	# Ağız: üst ve alt dudak, menteşe gövdenin önünde
	var hinge := body + Vector2(22.0 + lunge, -2.0)
	var open: float = deg_to_rad(8.0 + p.gape * 62.0)
	var upper_dir := Vector2.RIGHT.rotated(-open * 0.6 + tilt)
	var lower_dir := Vector2.RIGHT.rotated(open * 0.4 + tilt)
	var reach: float = 30.0 + p.gape * 6.0
	if p.gape > 0.15:
		canvas.cloth(PackedVector2Array([hinge, hinge + upper_dir * reach, hinge + lower_dir * reach]), MAW, 1)
		for i in 4:
			var t := 0.35 + i * 0.18
			canvas.line(hinge + upper_dir * reach * t, hinge + upper_dir * reach * t + upper_dir.rotated(PI * 0.5) * 4.0, TOOTH[3])
			canvas.line(hinge + lower_dir * reach * t, hinge + lower_dir * reach * t - lower_dir.rotated(PI * 0.5) * 4.0, TOOTH[2])
	canvas.capsule(hinge, hinge + upper_dir * reach, 7.0, 4.0, HIDE)
	canvas.capsule(hinge, hinge + lower_dir * reach * 0.92, 5.0, 3.5, HIDE)
	# Göz: üst dudağın gerisinde küçük, kızıl
	canvas.dot(hinge + upper_dir * 8.0 + Vector2(0, -6), Palette.EYE[0] if p.dead < 0.5 else HIDE[1])
	canvas.dot(hinge + upper_dir * 8.0 + Vector2(1, -6), Palette.EYE[1] if p.dead < 0.5 else HIDE[1])
	canvas.outline()


func animations() -> Dictionary:
	var breath := []
	for i in 4:
		breath.append(pose({gape = 0.1 + 0.08 * sin(i / 4.0 * TAU), crouch = 0.2}))
	var walk := []
	for i in 6:
		walk.append(pose({step = i / 6.0, gape = 0.15, crouch = 0.1 + 0.1 * sin(i / 6.0 * TAU)}))
	var full := []
	for i in 4:
		full.append(pose({belly = 1.0, squirm = sin(i / 4.0 * TAU), gape = 0.05, crouch = 0.3}))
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
