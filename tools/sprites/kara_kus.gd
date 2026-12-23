extends "res://tools/environment/prop.gd"
## Kara Kuş: Bayterek'in tepesindeki gök kuşu. Kartal başlı, uzun sorguçlu, göğsü altın gerdanlıklı, kuyruğunda üç
## uzun telek; kanatları üç sıra tüyden kurulur, kol kemiği altın kaplamalıdır. `spread` iki kanadı yana açar.
## Üç form aynı iskelettir: kara (dingin), fırtına (`is_storm`, tüyde şimşek), tutulma (`is_eclipse`: sağ kanat
## güneş, sol kanat ay, başın ardında hale).

const NIGHT: Array[Color] = [Color("07060c"), Color("17132a"), Color("2f2850"), Color("6a5d96")]
const NIGHT_FAR: Array[Color] = [Color("050409"), Color("0e0b19"), Color("1d1834"), Color("3a3160")]
const STORM: Array[Color] = [Color("060913"), Color("15203f"), Color("30477a"), Color("86a8da")]
const STORM_FAR: Array[Color] = [Color("04060e"), Color("0c1328"), Color("1b2a4f"), Color("3a5488")]
const VOID: Array[Color] = [Color("05040c"), Color("110d24"), Color("231b45"), Color("5b4a8c")]
const SUN_WING: Array[Color] = [Color("3a1208"), Color("a8481a"), Color("ee9a2e"), Color("ffe58a")]
const MOON_WING: Array[Color] = [Color("10182c"), Color("43587e"), Color("93aed0"), Color("eef6ff")]
const JADE: Array[Color] = [Color("0c2b33"), Color("1d6a70"), Color("3fb3ab"), Color("a8f0dc")]
const TIP := Color("b9aee0")
const BOLT: Array[Color] = [Color("5fa8e8"), Color("d9f4ff")]
const STORM_EYE: Array[Color] = [Color("5fa8e8"), Color("5fa8e8"), Color("d9f4ff"), Color("d9f4ff")]
const CALM_EYE: Array[Color] = [Color("cf9836"), Color("ffd24a"), Color("ffd24a"), Color("ffd24a")]
const ECLIPSE_EYE: Array[Color] = [Color("ffffff"), Color("ffffff"), Color("ffffff"), Color("ffffff")]

var is_storm := false
var is_eclipse := false


func _init() -> void:
	super()
	frame_size = Vector2i(368, 264)
	foot = Vector2(184, 240)
	zoom = 1.2
	rest = {flap = 0.5, fold = 0.0, tilt = 0.0, lift = 46.0, dead = 0.0, spread = 0.0, gape = 0.0, spark = 0.0}


func draw(canvas: Canvas, p: Dictionary) -> void:
	var coat: Array[Color] = VOID if is_eclipse else STORM if is_storm else NIGHT
	var far: Array[Color] = MOON_WING if is_eclipse else STORM_FAR if is_storm else NIGHT_FAR
	var near: Array[Color] = SUN_WING if is_eclipse else coat
	var shade: Array[Color] = VOID if is_eclipse else far
	var center := Vector2(0, -p.lift)
	var forward := Vector2.RIGHT.rotated(deg_to_rad(p.tilt))
	var up := forward.rotated(-PI * 0.5)
	var head: Vector2 = center + forward * 36.0 + up * 19.0
	if is_eclipse and p.dead < 0.5:
		_halo(canvas, head - forward * 2.0, p.spark)
	# Uzak kanat: yana açılınca öne uzanır
	_wing(canvas, center + forward * 8.0 + up * 8.0, p, 1.0 if p.spread > 0.5 else -1.0, far, 0.94)
	_tail(canvas, center, forward, up, p, coat, shade)
	# Bacaklar: tüylü but, altın pençeler; dalışta öne uzanır
	for side: float in [-1.0, 1.0]:
		var hip := center + forward * (side * 6.0 - 2.0) - up * 10.0
		var shin: Vector2 = Vector2(side * 2.0, 15) if p.fold < 0.5 else forward * 17.0 - up * 9.0
		canvas.capsule(hip, hip + shin * 0.55, 6.2, 3.0, shade if side < 0.0 else coat)
		for i in 3: # But tüyünün püskülü
			canvas.capsule(hip + shin * 0.45, hip + shin * 0.6 + Vector2(-3.0 + i * 3.0, 3.0), 1.6, 0.5, shade if side < 0.0 else coat)
		canvas.capsule(hip + shin * 0.55, hip + shin, 1.8, 1.6, Palette.GOLD)
		for claw: float in [-6.0, -1.0, 5.0]:
			var toe := hip + shin + Vector2(claw, 4.0 - absf(claw) * 0.2)
			canvas.capsule(hip + shin, toe, 1.3, 0.9, Palette.GOLD)
			canvas.line(toe, toe + Vector2(signf(claw) * 1.5, 3.0), Palette.BONE[3])
	# Gövde, göğüs, boyun
	canvas.merged([[center - forward * 19.0, center, 7.5, 14.0], [center, center + forward * 14.0 + up * 3.0, 14.0, 13.0],
			[center + forward * 15.0 + up * 5.0, head - forward * 3.0, 11.0, 7.0]], coat, coat[0])
	for row in 4: # Göğsün pul pul tüyü
		for i in 6 - row:
			var at := center + forward * (0.0 + i * 4.2 + row * 2.4) + up * (-7.0 + row * 4.6)
			canvas.line(at, at + Vector2(1.6, 2.2), coat[3], true)
			canvas.line(at + Vector2(1.6, 2.2), at + Vector2(3.4, 0.6), coat[1], true)
	for i in 6: # Boyun yelesi: sivri telekler
		var root := center + forward * (13.0 + i * 3.2) + up * (15.0 + i * 1.4)
		canvas.capsule(root, root - forward * (9.0 - i * 0.6) + up * (2.0 + sin(p.spark * 1.1 + i) * 1.0), 2.6, 0.5, coat)
	# Gerdanlık: altın hilaller, ortasında yeşim
	for i in 7:
		var at := center + forward * (19.5 + i * 1.5) + up * (-8.5 + i * 3.4)
		canvas.capsule(at, at - up * 5.5 - forward * 1.5, 2.0, 0.8, Palette.GOLD)
	canvas.ellipse(center + forward * 23.5 - up * 1.0, Vector2(2.8, 3.2), SUN_WING if is_eclipse else JADE)
	_head(canvas, head, forward, up, p, coat)
	_wing(canvas, center - forward * 1.0 + up * 9.0, p, -1.0, near, 1.0)
	canvas.outline()


## Kuyruk: yelpaze ve ardından süzülen üç uzun telek, uçlarında göz benekleri.
func _tail(canvas: Canvas, center: Vector2, forward: Vector2, up: Vector2, p: Dictionary, coat: Array[Color], shade: Array[Color]) -> void:
	for i in 3:
		var root := center - forward * 20.0 + up * (2.0 - i * 2.0)
		var at := root
		var dir := (-forward).rotated(deg_to_rad(-20.0 + i * 15.0))
		for step in 6:
			var next: Vector2 = at + dir.rotated(sin(p.spark * 1.05 + step * 0.8 + i) * 0.13 - step * 0.05) * (11.0 - i * 0.8)
			canvas.capsule(at, next, 1.5, 1.2, shade)
			for barb: float in [-1.0, 1.0]:
				canvas.line(at.lerp(next, 0.5), at.lerp(next, 0.1) + dir.orthogonal() * barb * 3.4, coat[2])
			at = next
		var eye: Array[Color] = (SUN_WING if i % 2 == 0 else MOON_WING) if is_eclipse else Palette.GOLD
		canvas.ellipse(at, Vector2(4.4, 3.6), coat)
		canvas.ellipse(at, Vector2(2.8, 2.2), eye)
		canvas.ellipse(at, Vector2(1.2, 1.0), STORM_EYE if is_storm else JADE)
	for i in 8:
		var dir := (-forward).rotated(deg_to_rad(-24.0 + i * 7.0))
		var from := center - forward * 18.0
		var length := 42.0 - absf(i - 3.5) * 2.4
		canvas.capsule(from, from + dir * length, 3.4, 2.0, shade if i % 2 else coat)
		canvas.line(from + dir * length * 0.4, from + dir * length * 0.92, coat[3], true)
		canvas.line(from + dir * length * 0.72 + dir.orthogonal() * 2.0, from + dir * length * 0.72 - dir.orthogonal() * 2.0, Palette.GOLD[2], true)


func _head(canvas: Canvas, head: Vector2, forward: Vector2, up: Vector2, p: Dictionary, coat: Array[Color]) -> void:
	for i in 5: # Sorguç: geriye savrulan uzun telekler
		var root: Vector2 = head + up * (5.0 - i * 0.6) - forward * (0.0 + i * 1.8)
		var tip: Vector2 = root + (up * (0.95 - i * 0.16) - forward).rotated(sin(p.spark * 1.05 + i * 0.6) * 0.08) * (19.0 - i * 1.6)
		canvas.capsule(root, tip, 2.0, 0.6, coat)
		canvas.dot(tip, Palette.GOLD[3])
		canvas.dot(tip + forward, Palette.GOLD[2])
	canvas.ellipse(head, Vector2(8.8, 7.6), coat)
	var jaw: Vector2 = forward.rotated(deg_to_rad(30.0 * p.gape))
	if p.gape > 0.1:
		canvas.capsule(head + forward * 5.0 - up * 3.0, head + forward * 5.0 - up * 3.0 + jaw * 10.0, 2.0, 0.7, Palette.GOLD)
		canvas.line(head + forward * 7.0 - up * 2.0, head + forward * 11.0 - up * 2.0, Palette.CRIMSON[2])
	canvas.capsule(head + forward * 6.5 + up * 0.8, head + forward * 15.5 + up * 0.3, 3.8, 2.8, Palette.GOLD)
	canvas.capsule(head + forward * 15.5 + up * 0.3, head + forward * 17.0 - up * 7.0, 2.7, 0.6, Palette.GOLD)
	canvas.line(head + forward * 8.0 - up * 1.4, head + forward * 14.0 - up * 1.4, Palette.GOLD[0], true)
	canvas.capsule(head - forward * 1.0 + up * 4.6, head + forward * 8.0 + up * 2.4, 1.6, 1.0, coat)
	if p.dead < 0.5:
		var eye: Array[Color] = ECLIPSE_EYE if is_eclipse else STORM_EYE if is_storm else CALM_EYE
		canvas.ellipse(head + forward * 3.4 + up * 1.0, Vector2(2.2, 1.5), eye)
		canvas.line(head + forward * 1.0 + up * 0.6, head - forward * 4.0 + up * 1.6, eye[2], true)


## Tutulmanın halkası: başın ardında kara güneş ve tacı.
func _halo(canvas: Canvas, at: Vector2, spark: float) -> void:
	for i in 24:
		var dir := Vector2.from_angle(i / 24.0 * TAU)
		var long := 5.0 + 5.0 * noise(i, floorf(spark) + 2.0) + (4.0 if i % 6 == 0 else 0.0)
		canvas.line(at + dir * 19.0, at + dir * (19.0 + long), SUN_WING[3] if dir.x > 0.0 else MOON_WING[3])
	for i in 96:
		var dir := Vector2.from_angle(i / 96.0 * TAU)
		for ring: float in [17.0, 18.0, 19.0]:
			canvas.dot(at + dir * ring, (SUN_WING if dir.x > 0.0 else MOON_WING)[3 if ring > 17.5 else 2])


## Kanat: altın kaplı kol, kısa örtü tüyleri, kol telekleri ve tek tek açılan uzun el telekleri.
## side -1 geriye, 1 öne açılır; fold toplanmış (dalış).
func _wing(canvas: Canvas, shoulder: Vector2, p: Dictionary, side: float, ramp: Array[Color], size: float) -> void:
	var rise: float = lerpf(-20.0, 72.0, p.flap)
	if p.spread > 0.5:
		rise = 28.0 + p.flap * 24.0
	var arm := Vector2(cos(deg_to_rad(rise)) * side, -sin(deg_to_rad(rise)))
	var back := Vector2(-1, 0.28).rotated(deg_to_rad(p.tilt))
	arm = arm.lerp(back, p.fold).normalized()
	var turn := -side # Tüyler kanadın arkasına açılır
	var elbow: Vector2 = shoulder + arm.rotated(deg_to_rad(14.0 * turn)) * 27.0 * size
	var wrist: Vector2 = elbow + arm.rotated(deg_to_rad(-16.0 * turn * (1.0 - p.fold))) * 29.0 * size
	var closed: float = 1.0 - p.fold * 0.75
	var is_down: bool = p.flap < 0.5 and p.spread < 0.5 and p.fold < 0.5
	# El telekleri: bilekten yelpaze, uçları ayrık
	for i in 10:
		var bend := lerpf(-8.0, 84.0, i / 9.0) * closed * -side
		if is_down:
			bend = -bend * 0.55
		var dir := arm.rotated(deg_to_rad(bend))
		var length: float = (64.0 - i * 3.0) * size
		var mid := wrist + dir * length * 0.62
		canvas.capsule(wrist, mid, 3.6, 3.2, ramp)
		canvas.capsule(mid, wrist + dir.rotated(deg_to_rad(4.0 * -side)) * length, 3.0, 0.9, ramp)
		canvas.line(wrist + dir * length * 0.3, wrist + dir * length * 0.9, ramp[3 if i % 2 else 1], true)
		for band: float in [0.66, 0.78]: # Telekteki kuşaklar
			var at := wrist + dir * length * band
			canvas.line(at + dir.orthogonal() * 2.4, at - dir.orthogonal() * 2.4, ramp[0] if band < 0.7 else (ramp[3] if is_eclipse or is_storm else TIP), true)
	# Kol telekleri
	for i in 9:
		var at := shoulder.lerp(wrist, 0.08 + i * 0.105)
		var bend := lerpf(100.0, 80.0, i / 8.0) * -side
		if is_down:
			bend = -bend * 0.55
		var dir := arm.rotated(deg_to_rad(bend * closed))
		var length: float = (36.0 + i * 1.6) * size
		canvas.capsule(at, at + dir * length, 3.6, 1.7, ramp)
		canvas.line(at + dir * length * 0.5, at + dir * length * 0.92, ramp[3 if i % 2 else 1], true)
	# Örtü tüyleri: iki kısa sıra
	for row in 2:
		for i in 10:
			var at := shoulder.lerp(wrist, 0.04 + i * 0.1)
			var bend := lerpf(96.0, 70.0, i / 9.0) * -side
			if is_down:
				bend = -bend * 0.55
			var dir := arm.rotated(deg_to_rad(bend * closed))
			canvas.capsule(at, at + dir * (19.0 - row * 8.0) * size, 3.2, 1.8, ramp)
			canvas.dot(at + dir * (19.0 - row * 8.0) * size, ramp[3])
	canvas.merged([[shoulder, elbow, 7.0, 5.6], [elbow, wrist, 5.6, 4.0]], ramp, ramp[0])
	# Kolun altın kaplaması
	for part: Array in [[shoulder.lerp(elbow, 0.35), elbow, 2.6, 2.2], [elbow.lerp(wrist, 0.15), wrist, 2.2, 1.6]]:
		canvas.capsule(part[0], part[1], part[2], part[3], Palette.GOLD)
	canvas.ellipse(elbow, Vector2(4.0, 4.0), Palette.GOLD)
	canvas.ellipse(elbow, Vector2(1.9, 1.9), JADE)
	canvas.capsule(wrist, wrist + arm * 7.0, 2.6, 0.7, Palette.BONE)
	if is_eclipse:
		_disc(canvas, shoulder.lerp(wrist, 0.62) + arm.rotated(deg_to_rad((62.0 if not is_down else -34.0) * -side * closed)) * 23.0 * size, side > 0.0 or ramp == MOON_WING, p)
	if is_storm:
		_bolt(canvas, shoulder, wrist + arm.rotated(deg_to_rad(18.0 * -side * closed)) * 52.0 * size, p.spark + (0.0 if side < 0.0 else 3.0))


## Kanadın içindeki gök: sağda güneş, solda hilal.
func _disc(canvas: Canvas, at: Vector2, is_moon: bool, p: Dictionary) -> void:
	var ramp: Array[Color] = MOON_WING if is_moon else SUN_WING
	canvas.ellipse(at, Vector2(9.0, 9.0), VOID)
	if is_moon:
		canvas.ellipse(at, Vector2(7.5, 7.5), [ramp[3], ramp[3], ramp[3], ramp[3]] as Array[Color])
		canvas.ellipse(at + Vector2(3.2, -1.6), Vector2(6.0, 6.0), VOID)
		return
	for i in 12:
		var dir := Vector2.from_angle(i / 12.0 * TAU + p.spark * 0.13)
		canvas.line(at + dir * 8.0, at + dir * (12.0 + i % 2 * 3.0), ramp[3])
	canvas.ellipse(at, Vector2(7.0, 7.0), [ramp[2], ramp[3], ramp[3], Color.WHITE] as Array[Color])


## Kanadın içinden yürüyen şimşek damarı.
func _bolt(canvas: Canvas, from: Vector2, to: Vector2, salt: float) -> void:
	var at := from
	var normal := (to - from).normalized().orthogonal()
	for i in range(1, 10):
		var next := from.lerp(to, i / 9.0) + normal * (noise(i, salt) - 0.5) * 13.0
		canvas.line(at, next, BOLT[0], true)
		canvas.line(at + Vector2(0, 1), next + Vector2(0, 1), BOLT[1], true)
		if i % 3 == 0: # Yan kol
			canvas.line(next, next + normal * (noise(i, salt + 4.0) - 0.5) * 34.0, BOLT[0], true)
		at = next


func _beat(count: int, extra: Dictionary) -> Array:
	var frames := []
	for i in count:
		var turn := i / float(count) * TAU
		var values := {flap = 0.5 + 0.5 * sin(turn), lift = 52.0 - cos(turn) * 3.0, spark = float(i)}
		values.merge(extra, true)
		frames.append(pose(values))
	return frames


func fills_between() -> bool:
	return true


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
		Blaze = {fps = 9.0, loop = true, frames = _beat(4, {spread = 1.0, lift = 50.0, tilt = -6.0, gape = 1.0})},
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
