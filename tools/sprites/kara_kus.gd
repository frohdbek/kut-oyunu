extends "res://tools/environment/prop.gd"
## Kara Kuş: Bayterek'in tepesindeki gök kuşu. Kartal başlı, uzun sorguçlu, göğsü altın gerdanlıklı, kuyruğunda üç uzun telek.
## Kanadı üç boyutlu bir iskelettir: omuz (e1, w1), dirsek (e2, w2) ve bilek (e3, w3) ayrı bükülür (e yükselme, w geriye
## süpürme, derece), sonra 3/4 açıdan ekrana düşer; iki kanat da görünür. Tüyler kat kat vane kütlesidir (`_layer`).
## roll: uzak kanat iner, yakındaki kalkar (yere savuruş iki yanı da süpürsün).
## Vuruş (`_flight`): kanat hızlı iner (`DOWN_SHARE`), yavaş kalkar; dirsek ve bilek geriden gelir, uçlar inerken açılır,
## kalkarken toplanır; gövde inişte yükselir, kuyruk, boyun ve ayak gecikir.
## Üç form aynı iskelettir: kara (dingin), fırtına (`is_storm`), tutulma (`is_eclipse`: sağ kanat güneş, sol kanat ay).

const NIGHT: Array[Color] = [Color("07060c"), Color("17132a"), Color("2f2850"), Color("6a5d96")]
const NIGHT_FAR: Array[Color] = [Color("06050b"), Color("14102a"), Color("29224a"), Color("51467c")]
const STORM: Array[Color] = [Color("060913"), Color("15203f"), Color("30477a"), Color("86a8da")]
const STORM_FAR: Array[Color] = [Color("04060e"), Color("0c1328"), Color("1b2a4f"), Color("3a5488")]
const VOID: Array[Color] = [Color("05040c"), Color("110d24"), Color("231b45"), Color("5b4a8c")]
const SUN_WING: Array[Color] = [Color("3a1208"), Color("a8481a"), Color("ee9a2e"), Color("ffe58a")]
const MOON_WING: Array[Color] = [Color("10182c"), Color("43587e"), Color("93aed0"), Color("eef6ff")]
const JADE: Array[Color] = [Color("0c2b33"), Color("1d6a70"), Color("3fb3ab"), Color("a8f0dc")]
const BOLT: Array[Color] = [Color("5fa8e8"), Color("d9f4ff")]
const STORM_EYE: Array[Color] = [Color("5fa8e8"), Color("5fa8e8"), Color("d9f4ff"), Color("d9f4ff")]
const CALM_EYE: Array[Color] = [Color("cf9836"), Color("ffd24a"), Color("ffd24a"), Color("ffd24a")]
const ECLIPSE_EYE: Array[Color] = [Color("ffffff"), Color("ffffff"), Color("ffffff"), Color("ffffff")]

const YAW := 0.5 ## Kamera kuşun önünden bu kadar yandan bakar, rad
const PITCH := 0.42 ## ve bu kadar yukarıdan
const BONES: Array[float] = [27.0, 34.0, 16.0] ## Üst kol, ön kol, el
const DOWN_SHARE := 0.36 ## Vuruşun inişe düşen payı
const BEAT := 16 ## Bir kanat vuruşunun karesi
const LEADS := 4 ## Uçuşun kaç ayrı anından harekete geçiş çizilir

var is_storm := false
var is_eclipse := false


func _init() -> void:
	super()
	frame_size = Vector2i(384, 300)
	foot = Vector2(192, 236)
	zoom = 1.2
	rest = {e1 = 20.0, e2 = 10.0, e3 = 4.0, w1 = 12.0, w2 = -6.0, w3 = 18.0, fan = 1.0, lag = 0.0, droop = 0.2, roll = 0.0,
		tilt = 0.0, lift = 52.0, neck = 0.0, tail = 0.0, tail_fan = 0.6, wave = 0.0,
		leg = Vector2(-1, 15), claws = 0.2, gape = 0.0, dead = 0.0, airborne = true}


func packs_tight() -> bool:
	return true


func draw(canvas: Canvas, p: Dictionary) -> void:
	var coat: Array[Color] = VOID if is_eclipse else STORM if is_storm else NIGHT
	var far: Array[Color] = MOON_WING if is_eclipse else STORM_FAR if is_storm else NIGHT_FAR
	var near: Array[Color] = SUN_WING if is_eclipse else coat
	var shade: Array[Color] = VOID if is_eclipse else far
	var center := Vector2(0, -p.lift)
	var forward := Vector2.RIGHT.rotated(deg_to_rad(p.tilt))
	var up := forward.rotated(-PI * 0.5)
	var neck_way := forward.rotated(deg_to_rad(-34.0 + p.neck))
	var head: Vector2 = center + forward * 15.0 + up * 5.0 + neck_way * 25.0
	var gaze := Vector2.RIGHT.rotated(deg_to_rad(p.tilt * 0.55 + p.neck * 0.4))
	var gaze_up := gaze.rotated(-PI * 0.5)
	_tail(canvas, center, forward, up, p, coat, shade)
	_wing(canvas, center + forward * 9.0 + up * 8.0, p, -1.0, far)
	if is_eclipse and p.dead < 0.5:
		_halo(canvas, head - gaze * 2.0, p.wave * 6.0)
	_leg(canvas, center + forward * 5.0 - up * 8.0, p.leg + Vector2(7, -2), p, forward, shade)
	# Gövde: omuzda geniş, kuyruğa incelen damla
	canvas.merged([[center - forward * 24.0 - up * 1.0, center - forward * 4.0, 5.0, 12.5], [center - forward * 4.0, center + forward * 13.0 + up * 2.0, 13.0, 13.0],
			[center + forward * 13.0 + up * 4.0, head - neck_way * 9.0, 11.0, 7.6], [head - neck_way * 9.0, head, 7.6, 6.8]], coat, coat[0])
	for row in 5: # Göğsün pul pul tüyü
		for i in 7 - row:
			var at := center + forward * (-6.0 + i * 4.6 + row * 2.6) + up * (-8.5 + row * 4.0)
			canvas.line(at, at + Vector2(-1.8, 1.8), coat[3], true)
			canvas.line(at + Vector2(-1.8, 1.8), at + Vector2(-3.6, 0.8), coat[1], true)
	for i in 6: # Boyun yelesi: sivri telekler
		var root := center + forward * 11.0 + up * 12.0 + neck_way * i * 3.6
		canvas.capsule(root, root + (-neck_way * (11.0 - i) + neck_way.orthogonal() * -3.0).rotated(sin(p.wave * TAU - i * 0.7) * 0.09), 2.6, 0.5, coat)
	# Gerdanlık: ince altın hilal, ortasında yeşim
	for i in 7:
		var at := center + forward * (20.0 + i * 1.1) + up * (-6.5 + i * 2.9)
		canvas.line(at, at - up * 3.4 - forward * 1.4, Palette.GOLD[3 if i % 2 else 2])
		canvas.line(at - forward, at - up * 3.4 - forward * 2.4, Palette.GOLD[1])
	canvas.ellipse(center + forward * 23.0 - up * 0.5, Vector2(2.2, 2.7), SUN_WING if is_eclipse else JADE)
	_head(canvas, head, gaze, gaze_up, p, coat)
	_leg(canvas, center - forward * 1.0 - up * 9.0, p.leg, p, forward, coat)
	_wing(canvas, center + forward * 5.0 + up * 8.0, p, 1.0, near)
	canvas.outline()


## But, bilek ve üç pençe. leg: kalçaya göre ayağın yeri; claws: pençelerin açıklığı.
func _leg(canvas: Canvas, hip: Vector2, reach_to: Vector2, p: Dictionary, forward: Vector2, ramp: Array[Color]) -> void:
	var ankle := hip + reach_to
	var knee := joint(hip, ankle, 13.0, 10.0, 1.0)
	canvas.capsule(hip, knee, 6.4, 3.6, ramp)
	for i in 3: # Butun püskülü
		canvas.capsule(knee - Vector2(2.0 - i * 2.0, 1), knee + (knee - hip).normalized() * 4.0 + Vector2(-2.5 + i * 2.0, 2.0), 1.7, 0.5, ramp)
	canvas.capsule(knee, ankle, 1.9, 1.7, Palette.GOLD)
	var way := (ankle - knee).normalized().lerp(forward, 0.35 + p.claws * 0.3).normalized()
	for i in 3:
		var toe := ankle + way.rotated(deg_to_rad((i - 1) * lerpf(16.0, 44.0, p.claws))) * lerpf(4.5, 7.5, p.claws)
		canvas.capsule(ankle, toe, 1.5, 1.0, Palette.GOLD)
		var hook := (toe - ankle).normalized().rotated(deg_to_rad(38.0)) * 3.4
		canvas.line(toe, toe + hook, Palette.BONE[3])
	var spur := ankle - way * lerpf(2.5, 5.0, p.claws)
	canvas.line(ankle, spur + Vector2(0, 1.5), Palette.GOLD[2])


## Kuyruk: kat kat yelpaze ve ardından süzülen üç uzun telek; her boğumu öncekinin hareketine gecikir.
func _tail(canvas: Canvas, center: Vector2, forward: Vector2, up: Vector2, p: Dictionary, coat: Array[Color], shade: Array[Color]) -> void:
	var back := (-forward).rotated(deg_to_rad(-p.tail))
	for i in 3:
		var at := center - forward * 21.0 + up * (1.0 - i * 1.6)
		var dir := back.rotated(deg_to_rad(-13.0 + i * 12.0 - 5.0))
		for step in 7:
			dir = dir.rotated(sin(p.wave * TAU - step * 0.75 - i * 0.6) * 0.085 - 0.035 - deg_to_rad(p.tail * 0.09))
			var next := at + dir * (10.5 - i * 0.7)
			canvas.capsule(at, next, 1.6, 1.3, shade)
			for barb: float in [-1.0, 1.0]:
				canvas.line(at.lerp(next, 0.7), at.lerp(next, 0.1) + dir.orthogonal() * barb * 3.0, coat[2])
			at = next
		var eye: Array[Color] = (SUN_WING if i % 2 == 0 else MOON_WING) if is_eclipse else Palette.GOLD
		canvas.ellipse(at, Vector2(4.2, 3.5), coat)
		canvas.ellipse(at, Vector2(2.7, 2.1), eye)
		canvas.ellipse(at, Vector2(1.2, 1.0), STORM_EYE if is_storm else JADE)
	for row in 2:
		var feathers := []
		var count := 7 - row
		for i in count:
			var side := i / float(count - 1) - 0.5
			var way: Vector2 = back.rotated(side * deg_to_rad(lerpf(16.0, 74.0, p.tail_fan)))
			var length: float = (44.0 - absf(side) * 9.0) if row == 0 else 23.0
			var root: Vector2 = center - forward * 17.0 - way.orthogonal() * side * -7.0
			feathers.append([root, root + way * length * 0.55, root + way.rotated(-0.05) * length, 4.4])
		_layer(canvas, feathers, coat if row else shade, 0.1 if row else -0.1, 1.0 if row else 0.7)


func _head(canvas: Canvas, head: Vector2, forward: Vector2, up: Vector2, p: Dictionary, coat: Array[Color]) -> void:
	for i in 5: # Sorguç: geriye savrulan uzun telekler
		var root: Vector2 = head + up * (5.0 - i * 0.7) - forward * (0.0 + i * 1.8)
		var tip: Vector2 = root + (up * (0.8 - i * 0.17) - forward).normalized().rotated(sin(p.wave * TAU - 0.8 - i * 0.5) * 0.12) * (23.0 - i * 2.2)
		canvas.capsule(root, tip, 2.0, 0.6, coat)
		canvas.dot(tip, Palette.GOLD[3])
	canvas.ellipse(head, Vector2(8.6, 7.4), coat)
	var jaw: Vector2 = forward.rotated(deg_to_rad(30.0 * p.gape))
	if p.gape > 0.1:
		canvas.capsule(head + forward * 5.0 - up * 3.0, head + forward * 5.0 - up * 3.0 + jaw * 10.0, 2.0, 0.7, Palette.GOLD)
		canvas.line(head + forward * 7.0 - up * 2.0, head + forward * 11.0 - up * 2.0, Palette.CRIMSON[2])
	canvas.merged([[head + forward * 6.0 + up * 0.8, head + forward * 13.5 + up * 0.6, 3.8, 3.0], [head + forward * 13.5 + up * 0.6, head + forward * 17.0 - up * 2.4, 3.0, 1.8],
			[head + forward * 17.0 - up * 2.4, head + forward * 16.4 - up * 7.0, 1.8, 0.5]], Palette.GOLD, Palette.GOLD[0])
	canvas.line(head + forward * 7.5 - up * 1.4, head + forward * 13.5 - up * 1.6, Palette.GOLD[0], true)
	canvas.capsule(head - forward * 1.0 + up * 4.4, head + forward * 7.6 + up * 2.6, 1.6, 1.0, coat)
	if p.dead < 0.5:
		var eye: Array[Color] = ECLIPSE_EYE if is_eclipse else STORM_EYE if is_storm else CALM_EYE
		canvas.ellipse(head + forward * 3.4 + up * 0.9, Vector2(2.2, 1.5), eye)
		canvas.line(head + forward * 1.0 + up * 0.5, head - forward * 4.0 + up * 1.4, eye[2], true)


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


## Kanat. side 1 bakana yakın, -1 uzak. Önce el telekleri, üstüne kol telekleri, üstüne iki sıra örtü, en üstte kol.
func _wing(canvas: Canvas, root: Vector2, p: Dictionary, side: float, ramp: Array[Color]) -> void:
	var tilt := deg_to_rad(p.tilt)
	var joints: Array[Vector3] = [Vector3.ZERO]
	var ways: Array[Vector3] = []
	for i in 3:
		var way := _aim(p["e%d" % (i + 1)] + p.roll * (0.3 if side > 0.0 else -1.0), p["w%d" % (i + 1)], side)
		ways.append(way)
		joints.append(joints[i] + way * BONES[i])
	var chord := Vector3(-1.0, -p.droop, 0.0).normalized() # Tüylerin geriye baktığı yön
	var flat := func(at: Vector3) -> Vector2: return root + _project(at, tilt)
	# Bakan, kanadın sırtını mı içini mi görüyor?
	var span_2d: Vector2 = _project(joints[2], tilt)
	var chord_2d: Vector2 = _project(chord, tilt)
	var is_under := span_2d.cross(chord_2d) * side > 0.0
	var tone := -0.4 if is_under else 0.0
	var fingers := []
	for i in 9: # El telekleri: dıştaki kanadın ucunu sürdürür, içteki geriye bakar
		var t := i / 8.0
		var from: Vector3 = joints[3].lerp(joints[2], t * 0.95)
		var way: Vector3 = ways[2].slerp(chord, clampf((t * 0.92 + 0.02) * p.fan + (1.0 - p.fan) * (0.72 + t * 0.26), 0.0, 1.0))
		fingers.append(_feather(flat, from, way, 68.0 - absf(t - 0.25) * 23.0, p.lag * (1.2 - t * 0.5), 3.7))
	_layer(canvas, fingers, ramp, tone, 0.75)
	var arm := []
	for i in 13: # Kol telekleri ve gövdeye yakın kısalar
		var t := i / 12.0
		var from: Vector3 = joints[2].lerp(joints[1], t * 1.7) if t < 0.588 else joints[1].lerp(joints[0], (t - 0.588) * 2.3)
		var way: Vector3 = (chord + ways[1] * lerpf(0.34, -0.1, t) * p.fan).normalized()
		arm.append(_feather(flat, from, way, lerpf(50.0, 34.0, t), p.lag * lerpf(0.7, 0.25, t), 4.6))
	_layer(canvas, arm, ramp, tone + 0.1, 0.9)
	for row in 2: # Örtü tüyleri: iki pul sırası
		var scales := []
		var count := 15 + row
		for i in count:
			var t := i / float(count - 1)
			var from: Vector3 = joints[3].lerp(joints[2], t * 5.0) if t < 0.2 else joints[2].lerp(joints[1], (t - 0.2) * 2.5) if t < 0.6 else joints[1].lerp(joints[0], (t - 0.6) * 2.5)
			var way := (chord + ways[1 if t > 0.2 else 2] * lerpf(0.5, 0.0, t)).normalized()
			scales.append(_feather(flat, from, way, (25.0 if row == 0 else 14.5) * lerpf(0.85, 1.0, sin(t * PI)), p.lag * 0.2, 3.7))
		_layer(canvas, scales, ramp, tone + 0.2 + row * 0.15, 1.3)
	var points: Array[Vector2] = []
	for at in joints:
		points.append(flat.call(at))
	canvas.merged([[points[0], points[1], 6.4, 4.4], [points[1], points[2], 4.4, 3.2], [points[2], points[3], 3.2, 1.8]], ramp, ramp[0])
	_filigree(canvas, points, chord_2d.normalized(), is_under)
	if is_eclipse:
		_disc(canvas, flat.call(joints[1].lerp(joints[2], 0.55) + chord * 25.0), side < 0.0, p)
	if is_storm:
		_bolt(canvas, points[0], fingers[2][2], p.wave * 8.0 + (0.0 if side > 0.0 else 3.0))


## Kanadın ön kenarına oturan ince altın tel, dirsekte ve bilekte küçük yeşim.
func _filigree(canvas: Canvas, points: Array[Vector2], back: Vector2, is_under: bool) -> void:
	for i in 3:
		var normal := (points[i + 1] - points[i]).normalized().orthogonal()
		if normal.dot(back) > 0.0:
			normal = -normal
		var edge: float = [3.6, 2.6, 1.4][i]
		canvas.line(points[i].lerp(points[i + 1], 0.35 if i == 0 else 0.0) + normal * edge, points[i + 1] + normal * edge * 0.75, Palette.GOLD[2 if is_under else 3], true)
	if is_under:
		return
	for at: Vector2 in [points[1], points[2]]:
		canvas.ellipse(at, Vector2(2.3, 2.3), Palette.GOLD)
		canvas.ellipse(at, Vector2(1.1, 1.1), JADE)


func _aim(rise: float, sweep: float, side: float) -> Vector3:
	var e := deg_to_rad(rise)
	var w := deg_to_rad(sweep)
	return Vector3(-sin(w) * cos(e), sin(e), cos(w) * cos(e) * side)


## Gövdeye göre nokta (x ileri, y yukarı, z bakana doğru) → ekran.
func _project(at: Vector3, tilt: float) -> Vector2:
	var level := Vector2(at.x, -at.y).rotated(tilt)
	return Vector2(level.x * cos(YAW) - at.z * sin(YAW), level.y * cos(PITCH) + at.z * cos(YAW) * sin(PITCH))


## Tüy: kök, orta, uç ve yarı en. lag uçları kanadın gidişinin tersine büker.
func _feather(flat: Callable, from: Vector3, way: Vector3, length: float, lag: float, half: float) -> Array:
	var middle := from + way * length * 0.55
	var tip := middle + (way + Vector3(-0.08, lag, 0.0)).normalized() * length * 0.45
	return [flat.call(from), flat.call(middle), flat.call(tip), half]


## Bir sıra tüyü tek kütle olarak boyar: aralarında kara çizgi yoktur; kökler gölgede, uçların kıyısı ışıklıdır. İlk tüy en alttadır.
func _layer(canvas: Canvas, feathers: Array, ramp: Array[Color], tone: float, rim: float) -> void:
	var mask: Dictionary[Vector2i, Color] = {}
	for feather: Array in feathers:
		var total: float = feather[0].distance_to(feather[1]) + feather[1].distance_to(feather[2])
		var walked := 0.0
		for part in 2:
			var a := canvas._place(feather[part])
			var b := canvas._place(feather[part + 1])
			var axis := b - a
			var length := axis.length()
			if length < 0.5:
				continue
			var half: float = feather[3] * canvas.zoom
			for pixel in canvas._pixels_between(a.min(b) - Vector2.ONE * (half + 1.0), a.max(b) + Vector2.ONE * (half + 1.0)):
				var offset := Vector2(pixel) + Vector2(0.5, 0.5) - a
				var along := offset.dot(axis) / length
				if along < (-1.0 if part == 0 else -0.6) or along > length + 0.8:
					continue
				var u := (walked + along / canvas.zoom) / maxf(total, 1.0)
				var wide := half * (0.75 + 0.25 * smoothstep(0.0, 0.4, u)) * sqrt(clampf((1.02 - u) * 4.2, 0.0, 1.0))
				var across := offset.dot(axis.orthogonal()) / length
				if absf(across) > wide:
					continue
				var v := across / maxf(wide, 0.5)
				var value := 1.75 + tone - 0.75 * (1.0 - smoothstep(0.1, 0.55, u)) + v * 0.35
				if v < -0.62: # Üstüne binen komşunun gölgesi
					value -= 0.55
				elif absf(v - 0.12) < 0.14 and u > 0.35 and u < 0.93:
					value += 0.35 * rim
				if u > 0.9 and v > -0.62:
					value += 0.55 * rim
				value = roundf(clampf(value, 0.6, 3.0) * 2.0) * 0.5
				mask[pixel] = ramp[int(value)].lerp(ramp[mini(int(value) + 1, 3)], value - floorf(value))
			walked += length / canvas.zoom
	canvas.paint(mask, ramp[0])


## Kanadın içindeki gök: sağda güneş, solda hilal.
func _disc(canvas: Canvas, at: Vector2, is_moon: bool, p: Dictionary) -> void:
	var ramp: Array[Color] = MOON_WING if is_moon else SUN_WING
	canvas.ellipse(at, Vector2(9.0, 9.0), VOID)
	if is_moon:
		canvas.ellipse(at, Vector2(7.5, 7.5), [ramp[3], ramp[3], ramp[3], ramp[3]] as Array[Color])
		canvas.ellipse(at + Vector2(3.2, -1.6), Vector2(6.0, 6.0), VOID)
		return
	for i in 12:
		var dir := Vector2.from_angle(i / 12.0 * TAU + p.wave * TAU / 6.0)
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


## Uçuşun bir anı; phase 0 kanat tepede. İniş kısa, kalkış uzundur.
func _flight(phase: float, extra := {}) -> Dictionary:
	var high: float = extra.get("high", 58.0)
	var low: float = extra.get("low", -34.0)
	var swing := func(delay: float) -> float: return 0.5 + 0.5 * cos(_warp(phase - delay))
	var push := sin(_warp(phase - 0.03)) # İnişte +, kalkışta -
	var rising := maxf(-push, 0.0)
	var falling := maxf(push, 0.0)
	var values := {
		e1 = lerpf(low, high, swing.call(0.0)),
		e2 = lerpf(low * 1.05, high * 0.92, swing.call(0.07)) - rising * 20.0,
		e3 = lerpf(low * 1.1, high, swing.call(0.13)) - rising * 34.0,
		w1 = 12.0 + rising * 16.0 - falling * 8.0, w2 = -4.0 - rising * 14.0, w3 = 14.0 + rising * 46.0 - falling * 8.0,
		fan = 1.0 - rising * 0.72, lag = push * 0.62, droop = 0.2 - push * 0.16,
		lift = 52.0 - 5.0 * cos(_warp(phase - 0.05)), tilt = -4.0 + 3.0 * cos(_warp(phase - 0.1)),
		neck = -5.0 * cos(_warp(phase - 0.16)), tail = 9.0 * cos(_warp(phase - 0.22)), tail_fan = 0.45 + falling * 0.35,
		leg = Vector2(-1.0 - 3.0 * cos(_warp(phase - 0.25)), 15.0 - 2.5 * cos(_warp(phase - 0.2))), wave = fposmod(phase, 1.0)}
	for key: String in extra:
		if key not in ["high", "low"]:
			values[key] = values[key] + extra[key] if values.has(key) and values[key] is float else extra[key]
	return pose(values)


## Zamanı büker: 0–DOWN_SHARE arası kanat iner (0–π), kalanında kalkar (π–2π).
func _warp(phase: float) -> float:
	var t := fposmod(phase, 1.0)
	return t / DOWN_SHARE * PI if t < DOWN_SHARE else PI + (t - DOWN_SHARE) / (1.0 - DOWN_SHARE) * PI


func _beat(extra := {}, count := BEAT) -> Array:
	var frames := []
	for i in count:
		frames.append(_flight(i / float(count), extra))
	return frames


## Anahtar pozlar arasında yumuşak geçişle `count` kare. keys: [zaman 0–1, poz].
func _tween(keys: Array, count: int, flutter := 0.0) -> Array:
	var frames := []
	for i in count:
		var t := i / float(maxi(count - 1, 1))
		var k := 0
		while k < keys.size() - 2 and t > keys[k + 1][0]:
			k += 1
		var share := smoothstep(keys[k][0], keys[k + 1][0], t)
		var made := blend(keys[k][1], keys[k + 1][1], share)
		if flutter > 0.0:
			made.wave = fposmod(i * flutter, 1.0)
		frames.append(made)
	return frames


## Kareler elle yazılır, araya kare konmaz (stepped); yine de sayfaya sıkı dizilir.
func fills_between() -> bool:
	return true


func stepped() -> Array[String]:
	var names: Array[String] = []
	names.assign(animations().keys())
	return names


## Hareketlerin dönüm pozları.
func _keys() -> Dictionary:
	return {
		top = _flight(0.0),
		coil = pose({e1 = 66.0, e2 = 58.0, e3 = 62.0, w1 = 20.0, w2 = 4.0, w3 = 24.0, lag = -0.15, tilt = -24.0, lift = 60.0, neck = 14.0, tail = -14.0, tail_fan = 1.0, leg = Vector2(2, 17), claws = 0.6, gape = 0.6}),
		tip = pose({e1 = 58.0, e2 = 30.0, e3 = 14.0, w1 = 40.0, w2 = 14.0, w3 = 58.0, fan = 0.4, lag = 0.3, tilt = 8.0, lift = 58.0, neck = 10.0, tail = 6.0, tail_fan = 0.4, leg = Vector2(8, 15), claws = 0.7, gape = 1.0}),
		stoop = pose({e1 = 10.0, e2 = -4.0, e3 = -10.0, w1 = 66.0, w2 = 48.0, w3 = 86.0, fan = 0.0, lag = 0.12, droop = 0.05, tilt = 30.0, lift = 43.0, neck = -12.0, tail = 4.0, tail_fan = 0.08, leg = Vector2(20, 8), claws = 1.0, gape = 1.0}),
		flare = pose({e1 = 40.0, e2 = 46.0, e3 = 56.0, w1 = -16.0, w2 = -8.0, w3 = 4.0, lag = -0.55, droop = 0.55, tilt = -34.0, lift = 50.0, neck = 22.0, tail = -26.0, tail_fan = 1.0, leg = Vector2(11, 17), claws = 1.0, gape = 0.4}),
		wing_high = pose({e1 = 62.0, e2 = 60.0, e3 = 70.0, w1 = 26.0, w2 = 10.0, w3 = 26.0, lag = -0.2, tilt = -26.0, lift = 46.0, neck = 16.0, tail = -16.0, tail_fan = 1.0, leg = Vector2(5, 17), claws = 0.8, gape = 0.5}),
		wing_low = pose({e1 = 0.0, e2 = -4.0, e3 = 4.0, w1 = -8.0, w2 = -14.0, w3 = -20.0, roll = 38.0, lag = 0.7, droop = 0.35, tilt = 12.0, lift = 46.0, neck = -8.0, tail = 12.0, tail_fan = 1.0, leg = Vector2(4, 16), claws = 0.8, gape = 1.0}),
		wide = pose({e1 = 44.0, e2 = 46.0, e3 = 52.0, w1 = 0.0, w2 = 0.0, w3 = 6.0, lag = -0.1, droop = 0.45, tilt = -14.0, lift = 55.0, neck = 10.0, tail = -8.0, tail_fan = 1.0, leg = Vector2(2, 16), claws = 0.5}),
		fling = pose({e1 = 4.0, e2 = -6.0, e3 = -14.0, w1 = -34.0, w2 = -40.0, w3 = -30.0, lag = 0.75, droop = 0.3, tilt = 16.0, lift = 52.0, neck = -10.0, tail = 12.0, tail_fan = 0.7, claws = 0.5, gape = 1.0}),
		perch = pose({airborne = false, e1 = 4.0, e2 = -6.0, e3 = -8.0, w1 = 74.0, w2 = -52.0, w3 = 84.0, fan = 0.0, droop = 0.16, tilt = -16.0, lift = 28.0, neck = 0.0, tail = 8.0, tail_fan = 0.12, leg = Vector2(3, 16.0), claws = 0.7}),
		kneel = pose({airborne = false, e1 = 14.0, e2 = -20.0, e3 = -22.0, w1 = 44.0, w2 = 4.0, w3 = 62.0, fan = 0.45, droop = 0.2, tilt = 6.0, lift = 21.0, neck = 24.0, tail = -4.0, tail_fan = 0.5, leg = Vector2(6, 9.0), claws = 0.8, gape = 0.3}),
		struck = pose({e1 = 50.0, e2 = 20.0, e3 = 70.0, w1 = 30.0, w2 = -20.0, w3 = 30.0, lag = 0.5, tilt = -30.0, lift = 40.0, neck = -20.0, tail = -20.0, tail_fan = 1.0, leg = Vector2(9, 14), claws = 1.0, gape = 1.0}),
	}


## Yerde soluklanma: gövde ve omuzlar hafifçe kabarır.
func _breath(base: Dictionary, count: int, depth: float) -> Array:
	var frames := []
	for i in count:
		var t := i / float(count)
		var chest := sin(t * TAU) * depth
		frames.append(pose({lift = base.lift + chest * 0.5, leg = base.leg + Vector2(0, chest * 0.5), neck = base.neck - sin(t * TAU - 0.6) * depth * 1.6,
				e1 = base.e1 + chest * 1.4, tail = base.tail + sin(t * TAU - 1.2) * depth * 1.2, wave = t}, base))
	return frames


## Saldırıya uçuşun başka bir anından girişin iki karesi: "<ad>_lead<an>". Asıl hazırlık kanat tepedeyken başlar.
func _leads(id: String, windup: Array, from: Dictionary, result: Dictionary) -> void:
	for key: String in from:
		var frames := []
		for i in 2:
			frames.append(blend(from[key], windup[i], (i + 1) / 3.0))
		result["%s_lead%s" % [id, key]] = {fps = 12.0, loop = false, frames = frames}


func animations() -> Dictionary:
	var k := _keys()
	var dive: Array = _tween([[0.0, k.top], [0.6, k.coil], [0.8, k.coil], [1.0, k.tip]], 9, 0.07)
	var wing: Array = _tween([[0.0, k.top], [0.65, k.wing_high], [1.0, k.wing_high]], 6, 0.07)
	var feather: Array = _tween([[0.0, k.top], [0.55, k.wide], [1.0, k.wide]], 7, 0.07)
	var result := {
		Idle = {fps = 1.0, loop = true, frames = [k.perch]},
		Landed = {fps = 7.0, loop = true, frames = _breath(k.perch, 8, 1.0)},
		Chase = {fps = 24.0, loop = true, frames = _beat()},
		gust = {fps = 24.0, loop = true, frames = _beat({tilt = -14.0, gape = 1.0, high = 62.0, claws = 0.4}, 12)},
		Blaze = {fps = 14.0, loop = true, frames = _beat({tilt = -8.0, gape = 1.0, high = 54.0, low = 24.0, tail_fan = 0.3}, 12)},
		Soar = {fps = 20.0, loop = true, frames = _beat({tilt = -42.0, high = 50.0, claws = -0.1}, 8)},
		Unfurl = {fps = 9.0, loop = true, frames = _breath(pose({tilt = -20.0, gape = 1.0, lift = 52.0, e1 = 38.0, e2 = 46.0, e3 = 58.0, claws = 0.8}, k.wide), 8, 2.4)},
		dive_windup = {fps = 10.0, loop = false, frames = dive},
		dive_active = {fps = 12.0, loop = false, frames = _tween([[0.0, blend(k.tip, k.stoop, 0.6)], [0.14, k.stoop], [1.0, k.stoop]], 7, 0.23)},
		dive_recovery = {fps = 12.0, loop = false, frames = [blend(k.stoop, k.flare, 0.35)]},
		wing_windup = {fps = 10.0, loop = false, frames = wing},
		wing_active = {fps = 16.0, loop = false, frames = [blend(k.wing_high, k.wing_low, 0.45), blend(k.wing_high, k.wing_low, 0.85), k.wing_low]},
		wing_recovery = {fps = 10.0, loop = false, frames = _tween([[0.0, k.wing_low], [0.35, _flight(0.42)], [1.0, _flight(1.0)]], 7)},
		feather_windup = {fps = 10.0, loop = false, frames = feather},
		feather_active = {fps = 20.0, loop = false, frames = [blend(k.wide, k.fling, 0.55), k.fling]},
		feather_recovery = {fps = 10.0, loop = false, frames = _tween([[0.0, k.fling], [0.35, _flight(0.45)], [1.0, _flight(1.0)]], 7)},
		Brake = {fps = 18.0, loop = false, frames = _tween([[0.0, blend(k.stoop, k.flare, 0.35)], [0.3, k.flare], [0.55, k.flare], [1.0, _flight(0.94)]], 8, 0.08)},
		Settle = {fps = 16.0, loop = false, frames = _tween([[0.0, blend(k.top, k.flare, 0.5)], [0.3, k.flare], [0.6, pose({lift = 32.0, leg = Vector2(7, 17)}, k.flare)], [1.0, k.kneel]], 8, 0.08)},
		Settle_dive = {fps = 16.0, loop = false, frames = _tween([[0.0, blend(k.stoop, k.flare, 0.4)], [0.3, k.flare], [0.6, pose({lift = 32.0, leg = Vector2(7, 17)}, k.flare)], [1.0, k.kneel]], 8, 0.08)},
		TakeOff_ground = {fps = 18.0, loop = false, frames = _tween([[0.0, k.kneel], [0.25, pose({lift = 23.0, leg = Vector2(4, 11), airborne = false}, k.kneel)], [0.7, pose({lift = 40.0, tilt = -22.0, leg = Vector2(1, 18)}, k.wing_high)], [1.0, _flight(0.0)]], 7, 0.08)},
		TakeOff = {fps = 18.0, loop = false, frames = _tween([[0.0, k.perch], [0.25, pose({lift = 23.0, leg = Vector2(4, 11)}, k.perch)], [0.7, pose({lift = 40.0, tilt = -22.0, leg = Vector2(1, 18)}, k.wing_high)], [1.0, _flight(0.0)]], 7, 0.08)},
		Hurt = {fps = 14.0, loop = false, frames = _tween([[0.0, k.struck], [1.0, pose({lift = 34.0, e1 = 30.0}, k.kneel)]], 4)},
		Stunned = {fps = 7.0, loop = true, frames = _breath(k.kneel, 12, 3.4)},
		Dead = {fps = 10.0, loop = false, frames = _tween([[0.0, pose({dead = 1.0}, k.struck)], [0.35, pose({dead = 1.0, lift = 34.0}, k.flare)], [1.0, pose({dead = 1.0, lift = 14.0, neck = 46.0, tilt = 10.0, e1 = 4.0, e2 = -10.0, e3 = -6.0, leg = Vector2(9, 5), tail_fan = 0.7}, k.kneel)]], 9)},
	}
	var moments := {}
	for i in range(1, LEADS):
		moments[str(i)] = _flight(i / float(LEADS))
	_leads("dive", dive, moments, result)
	_leads("feather", feather, moments, result)
	_leads("wing", wing, moments.merged({"_dive": k.stoop, "_ground": k.kneel}), result)
	return result
