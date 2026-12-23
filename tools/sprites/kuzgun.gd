extends "res://tools/environment/prop.gd"
## Kuzgun: Bayterek'in çürüyen dallarının kara kuşu. Kanat çırparak süzülür, kanatlarını toplayıp dalar,
## başa konup gagalar. Gözü kızıl. Gövde ayağın üstünde, ortada çizilir.

const BLACK: Array[Color] = [Color("07070c"), Color("121220"), Color("23233a"), Color("3d4060")]
const FAR: Array[Color] = [Color("07070c"), Color("07070c"), Color("121220"), Color("23233a")]
const BEAK: Array[Color] = [Color("1b1a20"), Color("3c3a44"), Color("6c6a74"), Color("9a98a2")]


func _init() -> void:
	super()
	frame_size = Vector2i(64, 48)
	foot = Vector2(32, 44)
	rest = {wave = 0.0, flap = 0.0, fold = 0.0, tilt = 0.0, peck = 0.0, lift = 16.0, dead = 0.0}


func draw(canvas: Canvas, p: Dictionary) -> void:
	var center: Vector2 = Vector2(0, -p.lift)
	var tilt: float = deg_to_rad(p.tilt)
	var forward := Vector2.RIGHT.rotated(tilt)
	var up := forward.rotated(-PI * 0.5)
	# Uzak kanat
	_wing(canvas, center + up * 1.0 - forward * 1.0, p, -1.0, FAR)
	# Kuyruk: kama biçimi
	canvas.cloth(PackedVector2Array([center - forward * 5.0 + up * 1.5, center - forward * 14.0 + up * 3.0,
			center - forward * 14.0 - up * 2.0, center - forward * 5.0 - up * 1.5]), BLACK, 1)
	# Gövde ve baş
	canvas.ellipse(center, Vector2(7.5, 4.2), BLACK)
	var head: Vector2 = center + forward * 8.0 + up * (2.0 - p.peck * 3.0)
	canvas.ellipse(head, Vector2(3.4, 3.0), BLACK)
	var beak_dir: Vector2 = forward.rotated(deg_to_rad(p.peck * 50.0))
	canvas.capsule(head + beak_dir * 2.5, head + beak_dir * 7.5, 1.3, 0.4, BEAK)
	canvas.dot(head + forward * 1.0 + up * 1.0, Palette.EMBER[2] if p.dead < 0.5 else BLACK[1])
	# Ayaklar
	if p.fold < 0.5:
		canvas.line(center + Vector2(-1, 3), center + Vector2(-2, 7), BEAK[1])
		canvas.line(center + Vector2(2, 3), center + Vector2(2, 7), BEAK[1])
	# Yakın kanat
	_wing(canvas, center + up * 1.5, p, 1.0, BLACK)
	canvas.outline()


## Kanat: omuzdan açılır; flap 0 aşağıda, 1 yukarıda; fold toplanmış (dalış).
func _wing(canvas: Canvas, shoulder: Vector2, p: Dictionary, side: float, ramp: Array[Color]) -> void:
	var theta: float = deg_to_rad(lerpf(-35.0, 75.0, p.flap) + (8.0 if side < 0.0 else 0.0))
	var span: float = 15.0
	var open := shoulder + Vector2(-cos(theta) * 0.55, -sin(theta)) * span
	var folded := shoulder + Vector2(-span * 0.8, 1.0)
	var tip: Vector2 = open.lerp(folded, p.fold)
	var mid := shoulder.lerp(tip, 0.55) + Vector2(-3, 2)
	canvas.cloth(PackedVector2Array([shoulder + Vector2(3, 0), tip, mid + Vector2(-2, 3), shoulder + Vector2(-5, 2)]), ramp, 1)
	for i in 3:
		var at := tip.lerp(mid, i * 0.3)
		canvas.line(at, at + Vector2(-2, 2), ramp[0])


func fills_between() -> bool:
	return true


func animations() -> Dictionary:
	var flaps := []
	for i in 4:
		flaps.append(pose({flap = 0.5 + 0.5 * sin(i / 4.0 * TAU), lift = 16.0 + sin(i / 4.0 * TAU) * 1.5}))
	var pecks := []
	for i in 4:
		pecks.append(pose({peck = [0.0, 1.0, 0.2, 1.0][i], flap = 0.3, lift = 8.0, tilt = 10.0}))
	return {
		Idle = {fps = 8.0, loop = true, frames = flaps},
		Chase = {fps = 12.0, loop = true, frames = flaps},
		dive_windup = {fps = 6.0, loop = false, frames = [pose({flap = 1.0, lift = 18.0, tilt = -10.0}), pose({flap = 1.0, lift = 19.0, tilt = -20.0})]},
		dive_active = {fps = 8.0, loop = false, frames = [pose({fold = 1.0, tilt = 35.0}), pose({fold = 1.0, tilt = 40.0})]},
		dive_recovery = {fps = 8.0, loop = false, frames = [pose({flap = 0.0, tilt = 10.0}), pose({flap = 1.0}), pose({flap = 0.5})]},
		feather_windup = {fps = 6.0, loop = false, frames = [pose({flap = 0.8, lift = 18.0, tilt = -25.0}), pose({flap = 1.0, lift = 20.0, tilt = -40.0})]},
		feather_active = {fps = 8.0, loop = false, frames = [pose({flap = 0.0, lift = 17.0, tilt = 10.0})]},
		feather_recovery = {fps = 8.0, loop = false, frames = [pose({flap = 0.3, tilt = 5.0}), pose({flap = 0.6})]},
		Perch = {fps = 8.0, loop = true, frames = pecks},
		Hurt = {fps = 10.0, loop = false, frames = [pose({flap = 0.9, tilt = -25.0}), pose({flap = 0.2, tilt = -10.0})]},
		Stunned = {fps = 4.0, loop = true, frames = [pose({flap = 0.1, lift = 5.0, tilt = 15.0}), pose({flap = 0.4, lift = 5.0, tilt = 10.0})]},
		Dead = {fps = 8.0, loop = false, frames = [pose({flap = 0.8, tilt = -30.0, dead = 1.0}), pose({flap = 0.3, lift = 8.0, tilt = 60.0, dead = 1.0}), pose({flap = 0.0, lift = 4.0, tilt = 90.0, dead = 1.0})]},
	}
