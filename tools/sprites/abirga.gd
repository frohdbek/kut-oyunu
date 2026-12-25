extends "res://tools/environment/prop.gd"
## Abırga: hayat ağacının yılanı. Derisi kayın kabuğu gibi ak, kara çentikli; dala dolanınca seçilmez.
## Yalnızca baş ve boyun çizilir (sağa bakar, ayak noktası ensesidir); gövdeyi sahne çizer (`abirga_deri` dokusu).

const SKIN: Array[Color] = [Color("2a2a30"), Color("6f6c68"), Color("aeaaa0"), Color("e6e1d2")]
const UNDER: Array[Color] = [Color("3a2c26"), Color("7f6650"), Color("bfa27c"), Color("e9d6ae")]
const MOUTH: Array[Color] = [Color("2c0a12"), Color("68141f"), Color("a82a2f"), Color("d9574a")]
const EYE: Array[Color] = [Color("8fd13c"), Color("d8ff72"), Color("d8ff72"), Color("ffffff")]


func _init() -> void:
	super()
	frame_size = Vector2i(72, 64)
	foot = Vector2(22, 32)
	zoom = 1.0
	glow_colors = [EYE[1], EYE[0]]
	rest = {gape = 0.0, lid = 0.0, tongue = 0.0, wave = 0.0, dead = 0.0, airborne = true}


func fills_between() -> bool:
	return true


func draw(canvas: Canvas, p: Dictionary) -> void:
	var up := deg_to_rad(-26.0 * p.gape)
	var down := deg_to_rad(34.0 * p.gape)
	var hinge := Vector2(8, 2)
	if p.tongue > 0.1:
		var tip := hinge + Vector2(20 + 11 * p.tongue, 1 + sin(p.wave * TAU) * 2.0)
		canvas.line(hinge + Vector2(8, 1), tip, MOUTH[2])
		canvas.line(tip, tip + Vector2(4, -2), MOUTH[2])
		canvas.line(tip, tip + Vector2(4, 2), MOUTH[2])
	var jaw := func(x: float, y: float) -> Vector2: return hinge + Vector2(x, y).rotated(down)
	var top := func(x: float, y: float) -> Vector2: return hinge + Vector2(x, y).rotated(up)
	if p.gape > 0.15:
		canvas.merged([[hinge, hinge + Vector2(13, 0), 5.0, 6.0 * p.gape + 1.0]], MOUTH, MOUTH[0])
	canvas.merged([[jaw.call(-4, 3), jaw.call(9, 4), 4.8, 3.8], [jaw.call(9, 4), jaw.call(20, 3), 3.8, 2.2]], UNDER, UNDER[0])
	canvas.merged([[Vector2(-10, 0), Vector2(2, 0), 7.6, 8.4], [Vector2(2, 0), top.call(4, -4), 8.6, 7.4], [top.call(4, -4), top.call(20, -1), 7.0, 4.2]], SKIN, SKIN[0])
	for i in 7: # Kayın çentikleri
		var at: Vector2 = Vector2(-9 + i * 3.4, -5 + noise(i, 3.0) * 8.0) if i < 4 else top.call(-1 + (i - 4) * 5.0, -7 + noise(i, 5.0) * 5.0)
		canvas.line(at, at + Vector2(3, 0.4), SKIN[0], true)
	for i in 3: # Ense tarağı: kuru dal gibi dikenler
		var root := Vector2(-6 + i * 5.0, -6.5)
		canvas.capsule(root, root + Vector2(-5.0, -5.0 - i * 0.8 - p.gape * 2.0), 2.0, 0.5, SKIN)
	if p.gape > 0.3:
		for tooth: Array in [[18, 1, 8.0], [13, 2, 4.0]]:
			var root: Vector2 = top.call(tooth[0], tooth[1])
			canvas.capsule(root, root + Vector2(-1.4, tooth[2]).rotated(up * 0.5), 1.4, 0.4, Palette.BONE)
		canvas.capsule(jaw.call(17, 2), jaw.call(16, -4), 1.2, 0.4, Palette.BONE)
	canvas.dot(top.call(22, -2), SKIN[0])
	var eye: Vector2 = top.call(7, -5)
	canvas.capsule(top.call(1, -8.4), top.call(11, -7.4), 1.9, 1.1, SKIN) # Kaş kemiği
	if p.lid > 0.5 or p.dead > 0.5:
		canvas.line(eye + Vector2(-2, 0), eye + Vector2(2, 0.6), SKIN[0], true)
	else:
		canvas.ellipse(eye, Vector2(2.4, 1.9), EYE)
		canvas.line(eye + Vector2(0, -1), eye + Vector2(0, 1), SKIN[0])


func animations() -> Dictionary:
	var watch := []
	for i in 6:
		watch.append(pose({wave = i / 3.0, tongue = 1.0 if i in [2, 3] else 0.0}))
	return {
		Idle = {fps = 2.0, loop = true, frames = [pose({lid = 1.0})]},
		Chase = {fps = 7.0, loop = true, frames = watch},
		bite_windup = {fps = 10.0, loop = false, frames = [pose({}), pose({gape = 0.3}), pose({gape = 0.75}), pose({gape = 0.8, wave = 0.5})]},
		bite_active = {fps = 16.0, loop = false, frames = [pose({gape = 1.0}), pose({gape = 0.9}), pose({gape = 0.1})]},
		bite_recovery = {fps = 6.0, loop = false, frames = [pose({gape = 0.1})] + watch},
		Hurt = {fps = 10.0, loop = false, frames = [pose({gape = 0.7}), pose({gape = 0.2})]},
		Stunned = {fps = 4.0, loop = true, frames = [pose({gape = 0.35, lid = 1.0}), pose({gape = 0.5, lid = 1.0, tongue = 0.6})]},
		Dead = {fps = 8.0, loop = false, frames = [pose({gape = 1.0, dead = 1.0}), pose({gape = 0.5, dead = 1.0})]},
	}
