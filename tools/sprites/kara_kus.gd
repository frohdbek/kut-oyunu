extends "res://tools/environment/prop.gd"
## Kara Kuş: Bayterek'in tepesindeki gök kuşu. Kartal başlı, sorguçlu, pençeleri altın; kanatları tek tek
## tüylerden kurulur. `spread` iki kanadı yana açar (fırtınanın başı), `storm` tüylere şimşek yürütür (ikinci form).

const NIGHT: Array[Color] = [Color("07060c"), Color("15121f"), Color("2a2440"), Color("4c4569")]
const NIGHT_FAR: Array[Color] = [Color("050409"), Color("0d0b15"), Color("1a1629"), Color("2d2742")]
const STORM: Array[Color] = [Color("060913"), Color("131b33"), Color("2a3a63"), Color("6383b4")]
const STORM_FAR: Array[Color] = [Color("04060e"), Color("0b1122"), Color("17223f"), Color("2f4470")]
const BOLT: Array[Color] = [Color("5fa8e8"), Color("d9f4ff")]
const STORM_EYE: Array[Color] = [Color("5fa8e8"), Color("5fa8e8"), Color("d9f4ff"), Color("d9f4ff")]
const CALM_EYE: Array[Color] = [Color("cf9836"), Color("ffd24a"), Color("ffd24a"), Color("ffd24a")]

var is_storm := false


func _init() -> void:
	super()
	frame_size = Vector2i(288, 216)
	foot = Vector2(144, 196)
	rest = {flap = 0.5, fold = 0.0, tilt = 0.0, lift = 46.0, dead = 0.0, spread = 0.0, gape = 0.0, spark = 0.0}


func draw(canvas: Canvas, p: Dictionary) -> void:
	var near: Array[Color] = STORM if is_storm else NIGHT
	var far: Array[Color] = STORM_FAR if is_storm else NIGHT_FAR
	var center := Vector2(0, -p.lift)
	var forward := Vector2.RIGHT.rotated(deg_to_rad(p.tilt))
	var up := forward.rotated(-PI * 0.5)
	# Uzak kanat: yana açılınca öne uzanır
	_wing(canvas, center + forward * 7.0 + up * 7.0, p, 1.0 if p.spread > 0.5 else -1.0, far, 0.94)
	# Kuyruk yelpazesi
	for i in 6:
		var dir := (-forward).rotated(deg_to_rad(-16.0 + i * 8.0))
		canvas.capsule(center - forward * 18.0, center - forward * 20.0 + dir * (34.0 - absf(i - 2.5) * 2.5), 3.2, 1.6, far if i % 2 else near)
	# Bacaklar ve altın pençeler; dalışta öne uzanır
	for side: float in [-1.0, 1.0]:
		var hip := center + forward * (side * 5.0) - up * 9.0
		var shin: Vector2 = Vector2(side * 1.5, 12) if p.fold < 0.5 else forward * 13.0 - up * 8.0
		canvas.capsule(hip, hip + shin * 0.5, 4.4, 2.4, near)
		canvas.capsule(hip + shin * 0.5, hip + shin, 1.4, 1.2, Palette.GOLD)
		for claw: float in [-4.0, 0.0, 4.5]:
			var toe := hip + shin + Vector2(claw, 3.5 - absf(claw) * 0.2)
			canvas.line(hip + shin, toe, Palette.GOLD[2])
			canvas.dot(toe + Vector2(0.5, 1), Palette.GOLD[0])
	# Gövde, göğüs, boyun ve baş
	var head: Vector2 = center + forward * 31.0 + up * 14.0
	canvas.merged([[center - forward * 17.0, center, 7.0, 12.5], [center, center + forward * 12.0 + up * 2.0, 12.5, 11.5],
			[center + forward * 13.0 + up * 4.0, head, 9.0, 6.4]], near, near[0])
	for row in 3:
		for i in 5 - row:
			var at := center + forward * (3.0 + i * 4.0 + row * 2.0) + up * (-4.0 + row * 4.5)
			canvas.line(at, at + Vector2(1.5, 2), near[3], true)
	for i in 5:
		var at := center + forward * (17.0 + i * 1.8) + up * (-5.0 + i * 3.0)
		canvas.capsule(at, at - up * 4.0 - forward * 2.0, 1.6, 0.7, Palette.GOLD)
	for i in 4: # Sorguç
		var root: Vector2 = head + up * 4.0 - forward * (1.0 + i * 2.0)
		canvas.capsule(root, root + (up * 0.75 - forward).rotated(deg_to_rad(i * -11.0)) * (11.0 - i * 1.5), 1.7, 0.5, near)
	canvas.ellipse(head, Vector2(7.6, 6.6), near)
	var jaw: Vector2 = forward.rotated(deg_to_rad(26.0 * p.gape))
	if p.gape > 0.1:
		canvas.capsule(head + forward * 4.0 - up * 2.5, head + forward * 4.0 - up * 2.5 + jaw * 9.0, 1.8, 0.6, Palette.GOLD)
	canvas.capsule(head + forward * 5.5 + up * 0.5, head + forward * 13.0, 3.0, 2.2, Palette.GOLD)
	canvas.capsule(head + forward * 13.0, head + forward * 14.5 - up * 5.5, 2.2, 0.6, Palette.GOLD)
	canvas.line(head + forward * 0.0 + up * 3.6, head + forward * 5.5 + up * 1.8, near[0])
	if p.dead < 0.5:
		canvas.ellipse(head + forward * 2.6 + up * 1.0, Vector2(1.6, 1.4), STORM_EYE if is_storm else CALM_EYE)
	_wing(canvas, center - forward * 1.0 + up * 8.0, p, -1.0, near, 1.0)
	canvas.outline()


## Kanat: kol, bilek ve tek tek el tüyleri. side -1 geriye, 1 öne açılır; fold toplanmış (dalış).
func _wing(canvas: Canvas, shoulder: Vector2, p: Dictionary, side: float, ramp: Array[Color], size: float) -> void:
	var rise: float = lerpf(-20.0, 72.0, p.flap)
	if p.spread > 0.5:
		rise = 28.0 + p.flap * 24.0
	var arm := Vector2(cos(deg_to_rad(rise)) * side, -sin(deg_to_rad(rise)))
	var back := Vector2(-1, 0.28).rotated(deg_to_rad(p.tilt))
	arm = arm.lerp(back, p.fold).normalized()
	var turn := -side # Tüyler kanadın arkasına açılır
	var elbow: Vector2 = shoulder + arm.rotated(deg_to_rad(14.0 * turn)) * 22.0 * size
	var wrist: Vector2 = elbow + arm.rotated(deg_to_rad(-16.0 * turn * (1.0 - p.fold))) * 24.0 * size
	var closed: float = 1.0 - p.fold * 0.75
	# El tüyleri: bilekten yelpaze
	for i in 8:
		var bend := lerpf(-6.0, 78.0, i / 7.0) * closed * -side
		if p.flap < 0.5 and p.spread < 0.5 and p.fold < 0.5:
			bend = -bend * 0.55
		var dir := arm.rotated(deg_to_rad(bend))
		var length: float = (46.0 - i * 2.6) * size
		canvas.capsule(wrist, wrist + dir * length, 3.2, 1.1, ramp)
		canvas.line(wrist + dir * length * 0.35, wrist + dir * length * 0.9, ramp[3 if i % 2 else 1], true)
	# Kol tüyleri
	for i in 6:
		var at := shoulder.lerp(wrist, 0.16 + i * 0.15)
		var bend := lerpf(96.0, 78.0, i / 5.0) * -side
		if p.flap < 0.5 and p.spread < 0.5 and p.fold < 0.5:
			bend = -bend * 0.55
		var dir := arm.rotated(deg_to_rad(bend * closed))
		canvas.capsule(at, at + dir * (25.0 + i * 1.5) * size, 3.4, 1.5, ramp)
	canvas.merged([[shoulder, elbow, 6.5, 5.2], [elbow, wrist, 5.2, 3.6]], ramp, ramp[0])
	for i in 7:
		var at := shoulder.lerp(wrist, 0.12 + i * 0.13)
		canvas.line(at + Vector2(-1, -1), at + Vector2(1, 2), ramp[3], true)
	canvas.capsule(wrist, wrist + arm * 4.0, 2.0, 0.8, Palette.GOLD)
	if is_storm:
		_bolt(canvas, shoulder, wrist + arm.rotated(deg_to_rad(18.0 * -side * closed)) * 38.0 * size, p.spark + (0.0 if side < 0.0 else 3.0))


## Kanadın içinden yürüyen şimşek damarı.
func _bolt(canvas: Canvas, from: Vector2, to: Vector2, salt: float) -> void:
	var at := from
	var normal := (to - from).normalized().orthogonal()
	for i in range(1, 8):
		var next := from.lerp(to, i / 7.0) + normal * (noise(i, salt) - 0.5) * 11.0
		canvas.line(at, next, BOLT[0], true)
		canvas.line(at + Vector2(0, 1), next + Vector2(0, 1), BOLT[1], true)
		at = next


func _beat(count: int, extra: Dictionary) -> Array:
	var frames := []
	for i in count:
		var turn := i / float(count) * TAU
		var values := {flap = 0.5 + 0.5 * sin(turn), lift = 52.0 - cos(turn) * 3.0, spark = float(i)}
		values.merge(extra, true)
		frames.append(pose(values))
	return frames


func animations() -> Dictionary:
	var landed := []
	for i in 4:
		landed.append(pose({flap = 0.34 + 0.05 * sin(i / 4.0 * TAU), fold = 0.8, lift = 24.0 + sin(i / 4.0 * TAU), spark = float(i)}))
	var unfurl := []
	for i in 4:
		unfurl.append(pose({spread = 1.0, flap = 0.5 + 0.5 * sin(i / 4.0 * TAU), lift = 48.0, tilt = -18.0, gape = 1.0, spark = float(i)}))
	return {
		Idle = {fps = 8.0, loop = true, frames = _beat(6, {})},
		Chase = {fps = 12.0, loop = true, frames = _beat(6, {})},
		Landed = {fps = 5.0, loop = true, frames = landed},
		Landed_move = {fps = 10.0, loop = true, frames = landed},
		Unfurl = {fps = 7.0, loop = true, frames = unfurl},
		gust = {fps = 16.0, loop = true, frames = _beat(6, {tilt = -14.0, gape = 1.0})},
		Soar = {fps = 10.0, loop = true, frames = [pose({flap = 0.1, tilt = -48.0, lift = 58.0}), pose({flap = 1.0, tilt = -48.0, lift = 58.0, spark = 1.0})]},
		dive_windup = {fps = 6.0, loop = false, frames = [pose({flap = 0.9, lift = 50.0, tilt = -10.0}), pose({flap = 1.0, lift = 54.0, tilt = -20.0, gape = 1.0, spark = 1.0})]},
		dive_active = {fps = 8.0, loop = false, frames = [pose({fold = 1.0, tilt = 35.0, lift = 40.0}), pose({fold = 1.0, tilt = 40.0, lift = 40.0, spark = 2.0})]},
		dive_recovery = {fps = 8.0, loop = false, frames = [pose({flap = 0.1, tilt = 10.0}), pose({flap = 1.0}), pose({flap = 0.5})]},
		feather_windup = {fps = 6.0, loop = false, frames = [pose({spread = 1.0, flap = 0.6, lift = 50.0, tilt = -8.0}), pose({spread = 1.0, flap = 1.0, lift = 54.0, tilt = -14.0, spark = 1.0})]},
		feather_active = {fps = 10.0, loop = false, frames = [pose({flap = 0.15, lift = 50.0, tilt = 12.0, gape = 1.0}), pose({flap = 0.0, lift = 48.0, tilt = 16.0, gape = 1.0})]},
		feather_recovery = {fps = 8.0, loop = false, frames = [pose({flap = 0.2, tilt = 6.0}), pose({flap = 0.6})]},
		wing_windup = {fps = 6.0, loop = false, frames = [pose({flap = 0.9, lift = 34.0, tilt = -15.0}), pose({flap = 1.0, lift = 36.0, tilt = -25.0})]},
		wing_active = {fps = 10.0, loop = false, frames = [pose({flap = 0.2, lift = 46.0, tilt = 12.0, gape = 1.0}), pose({flap = 0.1, lift = 46.0, tilt = 16.0, gape = 1.0})]},
		wing_recovery = {fps = 8.0, loop = false, frames = [pose({flap = 0.3, lift = 40.0, tilt = 5.0}), pose({flap = 0.4, lift = 42.0})]},
		Hurt = {fps = 10.0, loop = false, frames = [pose({flap = 0.9, tilt = -25.0, lift = 38.0, gape = 1.0}), pose({flap = 0.6, tilt = -10.0, lift = 32.0})]},
		Stunned = {fps = 4.0, loop = true, frames = [pose({flap = 0.42, fold = 0.45, lift = 22.0, tilt = 8.0}), pose({flap = 0.5, fold = 0.4, lift = 23.0, tilt = 5.0, spark = 1.0})]},
		Dead = {fps = 8.0, loop = false, frames = [pose({flap = 0.8, tilt = -30.0, lift = 40.0, gape = 1.0, dead = 1.0}), pose({flap = 0.6, lift = 30.0, tilt = 14.0, fold = 0.3, dead = 1.0}), pose({flap = 0.5, fold = 0.6, lift = 22.0, tilt = 12.0, dead = 1.0})]},
	}
