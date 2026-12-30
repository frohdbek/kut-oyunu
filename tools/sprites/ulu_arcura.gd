extends "res://tools/sprites/rig.gd"
## Ulu Arçura: ormanın eski iyesi, "kök dede" (OT-216). İki büklüm yaşlı bir ağaç: sırtında toprağıyla, taşıyla, fidanıyla
## bir parça orman taşır; kolları kök demeti, yumrukları kökle sarılı kaya. Yüzü yandan görünür ve alp'e bakar; yosun sakallı,
## tek boynuzu kırık. Göğsündeki kor yarık beş ayrılmış renkle çizilir (CRACK), oyunda canı azaldıkça açılır (kor_yarik.gdshader).
## Toprağa gömülür (`sink`), alttan fırlar.

const WD: Array[Color] = [Color("0d0a0b"), Color("2b211c"), Color("4d3d30"), Color("806a4e")]
const WF: Array[Color] = [Color("0a0809"), Color("1c1614"), Color("322822"), Color("4d3f33")]
const WL: Array[Color] = [Color("14100e"), Color("3c3026"), Color("65513d"), Color("9c835f")]
const STN: Array[Color] = [Color("121418"), Color("33383d"), Color("585f62"), Color("8b9490")]
const SOIL: Array[Color] = [Color("0c0908"), Color("241a14"), Color("3b2b20"), Color("574130")]
const MSS: Array[Color] = [Color("0c1510"), Color("22381f"), Color("40602f"), Color("7f9a48")]
const CAP: Array[Color] = [Color("2e1b16"), Color("7a4a34"), Color("b98a5f"), Color("e6cfa0")]
const CRACK: Array[Color] = [Color("ffd071"), Color("ff9a3d"), Color("d2461d"), Color("8c2413"), Color("6d1711")] ## İçten dışa; gölgelendirici bu renkleri tanır
const ARM_A := 44.0
const ARM_B := 48.0
const LEG := 25.0


func _init() -> void:
	frame_size = Vector2i(272, 204)
	foot = Vector2(132, 194)
	# hip: bacakların kökü; chest: hip'ten omuza; lean: gövdenin eğimi; face: omuzdan başa; tilt: başın eğimi; brow: 1 çatık, -1 kalkık
	# hand, far_hand yere göre yumrukların yeri; claws: topraktan çıkan köklerin boyu
	rest = {
		hip = Vector2(-22, -48), chest = Vector2(16, -40), lean = 0.0, face = Vector2(33, 0), tilt = 0.0, jaw = 0.1, brow = 0.2, eye = 1.0,
		near_foot = Vector2(-28, 0), far_foot = Vector2(-4, 0), hand = Vector2(32, -12), far_hand = Vector2(58, -11),
		wave = 0.0, sway = 0.0, sink = 0.0, claws = 0.0,
	}


func draw(cv: Canvas, p: Dictionary) -> void:
	if p.sink < 128.0:
		_arm(cv, p, "far_hand", Vector2(16, 4), WF)
		_leg(cv, p, "far_foot", Vector2(8, 0), WF, 1.0)
		_hump(cv, p)
		_chest(cv, p)
		_leg(cv, p, "near_foot", Vector2(-2, 0), WD, 0.5)
		_growth(cv, p)
		_head(cv, p)
		_arm(cv, p, "hand", Vector2(-14, 3), WD)
	if p.claws > 0.0:
		_claws(cv, p.claws)


func finish(cv: Canvas, p: Dictionary) -> void:
	if p.sink > 0.0:
		cv.clip_below_ground()


func _down(p: Dictionary, at: Vector2) -> Vector2:
	return at + Vector2(0, p.sink)


## Gövdenin noktası, omuza göre; gövdeyle birlikte eğilir.
func _b(p: Dictionary, x: float, y: float) -> Vector2:
	return _down(p, p.hip + p.chest + Vector2(x, y).rotated(deg_to_rad(p.lean)))


## Başın noktası, başın ortasına göre.
func _h(p: Dictionary, x: float, y: float) -> Vector2:
	return _down(p, p.hip + p.chest + (p.face as Vector2).rotated(deg_to_rad(p.lean) * 0.6) + Vector2(x, y).rotated(deg_to_rad(p.tilt)))


## Yarığın ortası: oyunda ışığı buradan yayılır (ulu_arcura_yarik.gd).
func heart_at(p: Dictionary) -> Vector2:
	return _b(p, 9, 22)


func _shape(points: Array, put: Callable) -> PackedVector2Array:
	var out := PackedVector2Array()
	for at: Vector2 in points:
		out.append(put.call(at.x, at.y))
	return out


func _leg(cv: Canvas, p: Dictionary, key: String, offset: Vector2, ramp: Array[Color], salt: float) -> void:
	var start := _down(p, p.hip + offset)
	var ankle := _down(p, p[key] + Vector2(0, -5))
	var bend := joint(start, ankle, LEG, LEG, -0.8)
	roots(cv, [start, bend, ankle], 4, 3.8, 3.9, 3.0, ramp, salt)
	for spread: float in [-17.0, -8.0, 7.0, 16.0]:
		tube(cv, [ankle + Vector2(0, 0), ankle + Vector2(spread * 0.6, 1.5), ankle + Vector2(spread, 4)], 2.6, 0.7, ramp)


## Sırtındaki tümsek: toprak, gömülü taşlar, kuru fidanlar.
func _hump(cv: Canvas, p: Dictionary) -> void:
	var put := func(x: float, y: float) -> Vector2: return _b(p, x, y)
	for f: Array in [[-24, -18, -30, -36], [-10, -24, -8, -44], [-38, -8, -50, -22]]:
		var swing := Vector2(sin((p.wave + f[0] * 0.03) * TAU) * 0.8 - p.sway * 0.8, 0)
		var tip: Vector2 = put.call(f[2], f[3]) + swing
		tube(cv, [put.call(f[0], f[1]), put.call((f[0] + f[2]) * 0.5 + 2, (f[1] + f[3]) * 0.5), tip], 1.8, 0.6, WL)
		for k in 3:
			var at: Vector2 = tip + Vector2(-3 + k * 3, 4 + k * 3) * 0.8
			cv.line(at, at + Vector2(5 if k % 2 else -5, -4), WL[2])
	cv.cloth(_shape([Vector2(14, -8), Vector2(4, -20), Vector2(-12, -26), Vector2(-30, -20), Vector2(-44, -6), Vector2(-50, 12), Vector2(-44, 28), Vector2(-30, 38), Vector2(-14, 34), Vector2(6, 10)], put), SOIL)
	for i in 26: # toprağın taneleri
		cv.dot(put.call(-46.0 + fposmod(i * 17.3, 54.0), -18.0 + fposmod(i * 11.9, 48.0)), SOIL[3 if i % 3 else 1], true)
	for s: Array in [[-38, 6, 7], [-24, -8, 6], [-26, 18, 8], [-8, -14, 5]]:
		var c: Vector2 = put.call(s[0], s[1])
		var q: float = s[2]
		cv.cloth(PackedVector2Array([c + Vector2(-q, 0), c + Vector2(-q * 0.4, -q * 0.8), c + Vector2(q * 0.6, -q * 0.7), c + Vector2(q, q * 0.2), c + Vector2(q * 0.2, q * 0.8), c + Vector2(-q * 0.7, q * 0.6)]), [STN[0], STN[2], STN[2], STN[1]] as Array[Color])
		cv.line(c + Vector2(-q * 0.35, -q * 0.6), c + Vector2(q * 0.5, -q * 0.55), STN[3], true)


## Göğüs: kabuklu gövde, ortasında kor yarık; kökler kaburga gibi iki yandan tutar.
func _chest(cv: Canvas, p: Dictionary) -> void:
	var put := func(x: float, y: float) -> Vector2: return _b(p, x, y)
	var hip := _down(p, p.hip)
	var trunk := [Vector2(24, -10), Vector2(6, -14), Vector2(-12, -4), Vector2(-20, 14), Vector2(-22, 34)]
	var shape := _shape(trunk, put)
	shape.append(hip + Vector2(-10, 6))
	shape.append(hip + Vector2(4, 9))
	shape.append(hip + Vector2(16, 3))
	shape.append(put.call(20, 34))
	shape.append(put.call(28, 14))
	cv.cloth(shape, WD, 2)
	_bark(cv, shape, WD, 4.4)
	for r: Array in [[-44, 26, -28, 38, -10, 44], [-48, 10, -34, 28, -14, 34], [10, -10, -6, -4, -20, 12]]:
		tube(cv, [put.call(r[0], r[1]), put.call(r[2], r[3]), put.call(r[4], r[5])], 2.7, 1.7, WD)
	_crack(cv, [put.call(16, -4), put.call(8, 6), put.call(14, 17), put.call(4, 28), put.call(8, 40)], 7.5)
	for i in 3: # yarığı tutan kökler, iki kıyıdan
		tube(cv, [put.call(-10 - i, 4 + i * 11), put.call(-3 - i, 5 + i * 11), put.call(2 - i * 0.5, 9 + i * 11)], 2.2, 0.8, WL)
		tube(cv, [put.call(26 - i, 6 + i * 11), put.call(21 - i, 7 + i * 11), put.call(18 - i * 2, 11 + i * 11)], 2.0, 0.8, WL)


## Kor yarık en açık hâliyle çizilir; içten dışa beş renk ayrı kalır.
func _crack(cv: Canvas, points: Array, w: float) -> void:
	var chain := curve(points, 6)
	var last := chain.size() - 1
	for i in [4, 9, 13, 18]: # kılcal çatlaklar
		var way := Vector2(w * (1.5 if i % 2 else -1.5), -4 + i % 3 * 3)
		cv.line(chain[i], chain[i] + way, CRACK[4], true)
	for layer in [4, 3, 2, 1, 0]:
		var wide: float = w * [0.14, 0.34, 0.56, 0.78, 1.0][layer]
		for i in last * 6 + 1:
			var t := i / float(last * 6)
			var k := mini(int(t * last), last - 1)
			var at := chain[k].lerp(chain[k + 1], t * last - k)
			var side := (chain[k + 1] - chain[k]).normalized().orthogonal()
			var q := wide * pow(sin(clampf(t * 0.94 + 0.03, 0.0, 1.0) * PI), 0.7) * (0.78 + 0.3 * sin(t * 21.0))
			for step in range(-int(ceilf(q * 2.0)), int(ceilf(q * 2.0)) + 1):
				if absf(step) <= q * 2.0:
					cv.dot(at + side * step * 0.5, CRACK[layer], true)


func _growth(cv: Canvas, p: Dictionary) -> void:
	for m: Array in [[-12, -25, 11, 8], [-32, -17, 9, 12], [-46, 2, 7, 14], [4, -16, 7, 7]]:
		moss(cv, _b(p, m[0], m[1]), m[2], m[3], int(m[0]), p)
	for s: Array in [[-48, 18, 8], [-44, 28, 6], [-40, -8, 6]]:
		shroom(cv, _b(p, s[0], s[1]), s[2])
	shroom(cv, _b(p, -18, -26), 6, 1.0)


## Yandan görünen yaşlı ağaç yüzü: çıkık kaş, budak burun, alt çene ayrı parça.
func _head(cv: Canvas, p: Dictionary) -> void:
	var put := func(x: float, y: float) -> Vector2: return _h(p, x, y)
	roots(cv, [_b(p, 0, 0), _b(p, 14, 2).lerp(put.call(-14, 4), 0.5), put.call(-10, 4)], 4, 5.0, 4.6, 4.6, WD, 0.8) # boyun
	_horns(cv, put)
	var drop: float = p.jaw
	var hinge := Vector2(-9, 8)
	var chin := func(x: float, y: float) -> Vector2: # çene menteşeden açılır
		var at := hinge + (Vector2(x, y) - hinge).rotated(drop * 0.62)
		return put.call(at.x, at.y)
	# Ağzın içi: karanlık, dibinde kor
	if drop > 0.05:
		cv.cloth(PackedVector2Array([put.call(-8, 6), put.call(17, 8), chin.call(17, 12), chin.call(-6, 13)]), [WD[0], Color("16080a"), Color("2a0d0c"), Color("16080a")] as Array[Color])
		if drop > 0.35:
			cv.ellipse(put.call(-1, 10 + drop * 4.0), Vector2(5.0, 3.4) * drop, [Color("3a0f0b"), Color("7a2412"), Color("b0441a"), Color("e07a2a")] as Array[Color])
	var beard := func(x: float) -> Vector2: return chin.call(x, 17)
	_beard(cv, p, beard, 0)
	cv.cloth(PackedVector2Array([chin.call(-12, 9), chin.call(0, 12.5), chin.call(16, 11), chin.call(18, 15), chin.call(13, 21), chin.call(1, 22), chin.call(-9, 18)]), WD, 1)
	for i in 4: # alt çenenin kıymık dişleri
		cv.line(chin.call(2 + i * 4, 12), chin.call(2.6 + i * 4, 9.4 - i % 2), WL[3])
	_beard(cv, p, beard, 1)
	var skull := _shape([Vector2(-20, 4), Vector2(-19, -12), Vector2(-11, -21), Vector2(3, -22), Vector2(13, -17), Vector2(18, -9), Vector2(16, -3), Vector2(20, 1),
			Vector2(19, 7), Vector2(17, 10), Vector2(6, 10.5), Vector2(-6, 9), Vector2(-14, 12)], put)
	cv.cloth(skull, WD, 2)
	_bark(cv, skull, WD, 4.4)
	for i in 5: # üst dişler
		cv.line(put.call(2 + i * 3.4, 9), put.call(2.4 + i * 3.4, 11.6 + (i % 2) * 1.6), WL[3])
	# Göz oyuğu ve kor göz; öbür gözün yalnız ışığı burnun ardından görünür
	cv.ellipse(put.call(8, -4), Vector2(6.0, 4.6), [WD[0], WD[0], WD[0], WD[1]] as Array[Color])
	cv.ellipse(put.call(9.2, -3.4), Vector2(2.7, 1.9 * maxf(p.eye, 0.15)), [Color("a3541a"), Color("ffb02e"), Color("ffb02e"), Color("fff0a0")] as Array[Color])
	cv.dot(put.call(10, -3.6), Color("fff0a0"), true)
	cv.line(put.call(17, -5), put.call(18, -4), Color("ffb02e").darkened(0.7 * (1.0 - p.eye)), true)
	# Yanak kırışıkları
	for i in 3:
		cv.line(put.call(-2 - i * 4, 1 + i), put.call(-1 - i * 4 - drop, 8), WD[0], true)
		cv.line(put.call(-1 - i * 4, 1 + i), put.call(0 - i * 4 - drop, 7), WD[3], true)
	tube(cv, [put.call(2, 1), put.call(-1, 5), put.call(1, 9)], 1.5, 0.8, WL)
	# Budak burun
	tube(cv, [put.call(15, -6), put.call(19, 0), put.call(23, 4)], 2.2, 3.5, WL)
	cv.dot(put.call(22, 7), WD[0], true)
	cv.dot(put.call(20, 7), WD[0], true)
	# Kaş: çatılınca burna iner, acıda kalkar
	var brow: float = p.brow
	tube(cv, [put.call(-4, -9 - brow * 1.5), put.call(6, -12 + brow * 1.5), put.call(17, -9 + brow * 3.5)], 2.8, 2.0, WL)
	for i in 4:
		cv.line(put.call(-2 + i * 5, -10.5 + brow * (i - 1)), put.call(-5 + i * 5, -14.5 + brow * (i - 1)), MSS[2 if i % 2 else 3], true)
	moss(cv, put.call(-8, -20), 8, 6, 5, p)


## Yosun sakal: çeneyle birlikte iner, sallanır.
func _beard(cv: Canvas, p: Dictionary, root: Callable, layer: int) -> void:
	for i in 13:
		if i % 2 != layer:
			continue
		var top: Vector2 = root.call(-8.0 + i * 2.0)
		var n := 13 + int(fposmod(i * 7.3, 14.0)) - layer * 3
		for y in n:
			var at := top + Vector2(sin(y * 0.25 + i + p.wave * TAU) * 1.2 - p.sway * y * 0.14, y)
			cv.dot(at, MSS[1 + (i + y / 3) % 3])
			cv.dot(at + Vector2(1, 0), MSS[1 + (i + y / 2) % 2])


func _horns(cv: Canvas, put: Callable) -> void:
	# Sağlam boynuz: çatallı kuru dal
	tube(cv, [put.call(-9, -16), put.call(-17, -26), put.call(-17, -38), put.call(-10, -48)], 3.4, 0.7, WL)
	tube(cv, [put.call(-18, -29), put.call(-25, -34), put.call(-27, -41)], 2.0, 0.6, WL)
	tube(cv, [put.call(-16, -40), put.call(-22, -47)], 1.5, 0.5, WL)
	# Kırık boynuz: kısa, ucu kıymıklı
	tube(cv, [put.call(6, -17), put.call(12, -22), put.call(13, -27)], 3.6, 3.0, WL)
	cv.cloth(_shape([Vector2(10, -26), Vector2(11, -32), Vector2(13, -28.5), Vector2(14.5, -33), Vector2(16.4, -26.5)], put), [WD[0], CAP[2], CAP[3], CAP[2]] as Array[Color])


## Kol: birbirine dolanan kökler, ucunda kökle sarılı kaya.
func _arm(cv: Canvas, p: Dictionary, key: String, offset: Vector2, ramp: Array[Color]) -> void:
	var start := _b(p, offset.x, offset.y)
	var hand := reach(start, _down(p, p[key]), ARM_A + ARM_B)
	var elbow := joint(start, hand, ARM_A, ARM_B, -1.0 if hand.y > start.y else 1.0) # Dirsek hep geride: yüzü örtmez
	var near := key == "hand"
	roots(cv, [start, start.lerp(elbow, 0.55) + (elbow - start).orthogonal().normalized() * 2.0, elbow, hand], 5 if near else 4, 4.4 if near else 3.8, 3.4 if near else 3.0, 3.9 if near else 3.5, ramp, 0.3)
	if near: # omuzdan sarkan yosun
		moss(cv, start + Vector2(-1, -4), 9, 9, 3, p)
	fist(cv, hand, 15.0 if near else 12.5, not near)


## Gömülüyken topraktan çıkan kök parmaklar (fırlamadan önceki uyarı ve fırlayış).
func _claws(cv: Canvas, size: float) -> void:
	for i in 9:
		var side := (i - 4.0) / 4.0
		var height := size * (1.0 - absf(side) * 0.55) * (0.8 + fposmod(i * 0.37, 0.4))
		var root := Vector2(side * 38.0, 2)
		var tip := root + Vector2(side * 12.0 - 3.0, -height)
		tube(cv, [root, root.lerp(tip, 0.5) + Vector2(4 if i % 2 else -4, 0), tip], 4.6, 0.8, WD if i % 2 else WF)
	for i in 7: # kabaran toprak
		cv.ellipse(Vector2(-36 + i * 12, -1), Vector2(8, 3.0 + size * 0.05), SOIL)



func curve(points: Array, per := 7) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in points.size() - 1:
		var a: Vector2 = points[maxi(i - 1, 0)]
		var b: Vector2 = points[i]
		var c: Vector2 = points[i + 1]
		var d: Vector2 = points[mini(i + 2, points.size() - 1)]
		for k in per:
			out.append(b.cubic_interpolate(c, a, d, k / float(per)))
	out.append(points[-1])
	return out

func tube(cv, points: Array, r0: float, r1: float, ramp: Array[Color], shine := -1) -> PackedVector2Array:
	var chain := curve(points)
	cv.merged(chain_capsules(chain, r0, r1), ramp, ramp[0])
	if shine >= 0:
		for j in range(1, chain.size() - 2):
			if posmod(j + shine, 6) < 3:
				var w := lerpf(r0, r1, j / float(chain.size())) * 0.35
				cv.line(chain[j] + Vector2(w * 0.4, -w), chain[j + 1] + Vector2(w * 0.4, -w), ramp[3] if posmod(j + shine, 6) == 1 else ramp[3].darkened(0.35), true)
	return chain

func knot_hole(cv, at: Vector2, size: Vector2, ramp: Array[Color]) -> void:
	cv.ellipse(at, size, ramp)
	cv.ellipse(at, size * 0.62, [ramp[0], ramp[0], ramp[1], ramp[1]] as Array[Color])
	cv.dot(at, ramp[0], true)

func shroom(cv, at: Vector2, s: float, side := -1.0) -> void:
	var x := side * s
	cv.cloth(PackedVector2Array([at + Vector2(-side * 2.0, 1.5), at + Vector2(x * 0.1, -s * 0.5), at + Vector2(x * 0.7, -s * 0.55), at + Vector2(x * 1.25, -s * 0.1), at + Vector2(x * 1.3, s * 0.18), at + Vector2(x * 0.6, s * 0.3)]), [CAP[0], CAP[1], CAP[1], CAP[1]] as Array[Color])
	cv.line(at + Vector2(x * 0.15, -s * 0.4), at + Vector2(x * 0.75, -s * 0.44), CAP[2], true)
	cv.line(at + Vector2(x * 1.25, s * 0.14), at + Vector2(0, s * 0.3), CAP[3], true)

func moss(cv, at: Vector2, r: float, drip := 5.0, salt := 0, p := {}) -> void:
	cv.ellipse(at, Vector2(r, r * 0.45), MSS)
	for i in int(r * 1.7):
		var x := -r + i * 1.2
		var n := int(drip * (0.4 + 0.6 * fposmod(sin(i * 12.9 + salt) * 43.7, 1.0)))
		for y in n:
			cv.dot(at + Vector2(x - float(p.get("sway", 0.0)) * y * 0.12, r * 0.2 + y), MSS[1 + (i + y) % 3 if y < n - 1 else 1], true)

## Kök demeti: birbirine dolanan üç dört kök
func roots(cv, points: Array, count: int, width: float, r0: float, r1: float, ramp: Array[Color], salt := 0.0) -> void:
	var chain := curve(points, 6)
	var last := chain.size() - 1
	for s in count:
		var path := []
		for k in range(0, last + 1, 2):
			var side := (chain[mini(k + 1, last)] - chain[maxi(k - 1, 0)]).normalized().orthogonal()
			path.append(chain[k] + side * width * sin(k * 0.42 + s * TAU / count + salt))
		var tone := ramp.duplicate()
		if s == 0:
			tone.assign([ramp[0], ramp[0].lerp(ramp[1], 0.6), ramp[1], ramp[2]])
		var c := tube(cv, path, r0, r1, tone)
		for j in range(1, c.size() - 1, 3):
			cv.line(c[j], c[j + 1], tone[1], true)

func fist(cv, at: Vector2, s: float, far := false) -> void:
	var st := STN.duplicate()
	if far:
		st.assign([STN[0], STN[0].lerp(STN[1], 0.6), STN[1], STN[2]])
	cv.ellipse(at, Vector2(s, s * 0.86), SOIL)
	for b: Array in [[-0.55, -0.3, 0.44], [0.3, -0.5, 0.5], [0.66, 0.16, 0.42], [-0.2, 0.3, 0.52], [-0.78, 0.3, 0.3]]:
		var c := at + Vector2(b[0], b[1]) * s
		var q: float = b[2] * s
		cv.cloth(PackedVector2Array([c + Vector2(-q, 0.1 * q), c + Vector2(-0.5 * q, -0.8 * q), c + Vector2(0.4 * q, -0.9 * q), c + Vector2(q, -0.1 * q), c + Vector2(0.6 * q, 0.8 * q), c + Vector2(-0.6 * q, 0.75 * q)]), [st[0], st[2], st[2], st[1]] as Array[Color])
		cv.line(c + Vector2(-0.45 * q, -0.7 * q), c + Vector2(0.4 * q, -0.75 * q), st[3], true)
	for i in 3:
		tube(cv, [at + Vector2(-s * 0.5 + i * s * 0.4, -s * 0.95), at + Vector2(-s * 0.95 + i * s * 0.75, -s * 0.2), at + Vector2(-s * 0.6 + i * s * 0.7, s * 0.6)], 1.5, 0.5, WF if far else WD)

## Kabuk çizgileri gövdeyle birlikte kayar.
func _bark(cv: Canvas, poly: PackedVector2Array, ramp: Array[Color], step: float) -> void:
	var lo := poly[0]
	var hi := poly[0]
	for at in poly:
		lo = lo.min(at)
		hi = hi.max(at)
	var n := 0
	var x := lo.x
	while x < hi.x:
		n += 1
		for row in int(hi.y - lo.y):
			var at := Vector2(x + sin(row * 0.16 + n * 1.7) * 1.8, lo.y + row)
			if Geometry2D.is_point_in_polygon(at, poly) and Geometry2D.is_point_in_polygon(at + Vector2(1.5, 0), poly):
				if fposmod(row * 0.09 + n * 0.37, 1.0) < 0.8:
					cv.dot(at, ramp[0] if n % 2 else ramp[1], true)
				if fposmod(row * 0.07 + n * 0.61, 1.0) < 0.42:
					cv.dot(at + Vector2(1, 0), ramp[3], true)
		x += step


func animations() -> Dictionary:
	var ready := pose({})
	# Uyku: çömelmiş, başı göğsünde, gözü kapalı; bir kök tümseğine benzer
	var asleep := pose({hip = Vector2(-18, -28), chest = Vector2(14, -34), lean = 12.0, face = Vector2(28, 12), tilt = 28.0, jaw = 0.0, brow = 0.6, eye = 0.1, hand = Vector2(28, -11), far_hand = Vector2(46, -10)})
	var roar := pose({hip = Vector2(-22, -50), chest = Vector2(8, -46), lean = -14.0, face = Vector2(32, -8), tilt = -20.0, jaw = 1.0, brow = 1.0, eye = 1.4, hand = Vector2(20, -34), far_hand = Vector2(74, -42), sway = -3.0})
	# Yumruk: iki kaya birden tepeye kalkar, yere iner
	var lifted := pose({hip = Vector2(-24, -51), chest = Vector2(2, -46), lean = -22.0, face = Vector2(31, -6), tilt = -16.0, jaw = 0.7, brow = 1.0, eye = 1.3, hand = Vector2(-20, -164), far_hand = Vector2(16, -160), sway = -3.0})
	var heave := pose({hip = Vector2(-24, -47), chest = Vector2(8, -42), lean = -12.0, face = Vector2(33, -3), tilt = -10.0, jaw = 0.4, brow = 1.0, eye = 1.2, hand = Vector2(-104, -78), far_hand = Vector2(-70, -92), sway = -3.0}) # Kollar arkadan dolanır, yüzün önünden geçmez
	var toppled := pose({hip = Vector2(-16, -40), chest = Vector2(16, -40), lean = 0.0, face = Vector2(33, 2), tilt = 2.0, jaw = 0.8, eye = 1.0, hand = Vector2(66, -52), far_hand = Vector2(84, -48), sway = 3.0})
	var smashed := pose({hip = Vector2(-10, -42), chest = Vector2(28, -28), lean = 26.0, face = Vector2(31, 4), tilt = 16.0, jaw = 0.9, brow = 1.0, eye = 1.2, hand = Vector2(64, -13), far_hand = Vector2(82, -12), far_foot = Vector2(10, 0), sway = 4.0})
	# Süpürme: yakın kol geriye açılır, yerden biçer
	var wound := pose({hip = Vector2(-26, -47), chest = Vector2(10, -42), lean = -10.0, face = Vector2(33, -2), tilt = -8.0, jaw = 0.4, brow = 1.0, eye = 1.2, hand = Vector2(-86, -34), far_hand = Vector2(50, -11), sway = -3.0})
	var swept := pose({hip = Vector2(-12, -44), chest = Vector2(24, -34), lean = 16.0, face = Vector2(33, 2), tilt = 8.0, jaw = 0.9, brow = 1.0, eye = 1.2, hand = Vector2(84, -20), far_hand = Vector2(42, -11), sway = 5.0})
	# Kök: yumruklarını toprağa saplar, kökleri kollarından yürür
	var plunged := pose({hip = Vector2(-16, -38), chest = Vector2(24, -30), lean = 24.0, face = Vector2(31, 6), tilt = 18.0, jaw = 0.5, brow = 1.0, eye = 1.4, hand = Vector2(38, 4), far_hand = Vector2(60, 4)})
	# Açıklık: dizlerinin üstünde, göğsünü tutamaz
	var down := pose({hip = Vector2(-20, -26), chest = Vector2(20, -34), lean = 6.0, face = Vector2(33, 8), tilt = 20.0, jaw = 0.6, brow = -0.8, eye = 0.6, near_foot = Vector2(-34, 0), far_foot = Vector2(-10, 0), hand = Vector2(30, -12), far_hand = Vector2(56, -11)})
	var burst := pose({hip = Vector2(-14, -56), chest = Vector2(8, -46), lean = -16.0, face = Vector2(31, -8), tilt = -24.0, jaw = 1.0, brow = 1.0, eye = 1.5, hand = Vector2(-32, -158), far_hand = Vector2(58, -146), sway = -4.0, claws = 34.0})
	var struck := pose({hip = Vector2(-28, -46), chest = Vector2(8, -42), lean = -14.0, face = Vector2(31, -4), tilt = -22.0, jaw = 0.8, brow = -1.0, eye = 0.5, hand = Vector2(22, -20), far_hand = Vector2(50, -22), sway = -4.0})
	# Yelbegen'in gelişi (YelbegenArena): karanlıktakini sezer; dişler geçince çırpınır
	var dread := pose({hip = Vector2(-26, -44), chest = Vector2(8, -42), lean = -8.0, face = Vector2(32, -8), tilt = -24.0, jaw = 0.5, brow = -1.0, eye = 1.7, hand = Vector2(14, -12), far_hand = Vector2(44, -28), sway = -3.0})
	var caught := pose({hip = Vector2(-16, -52), chest = Vector2(4, -46), lean = -10.0, face = Vector2(31, -8), tilt = -30.0, jaw = 1.0, brow = -1.0, eye = 1.8, near_foot = Vector2(-30, -4), far_foot = Vector2(2, -8), hand = Vector2(36, -40), far_hand = Vector2(70, -60)})
	var slump := pose({hip = Vector2(-20, -18), chest = Vector2(26, -24), lean = 24.0, face = Vector2(30, 14), tilt = 34.0, jaw = 0.4, brow = -1.0, eye = 0.0, near_foot = Vector2(-38, 0), far_foot = Vector2(-10, 0), hand = Vector2(34, -11), far_hand = Vector2(62, -10)})
	return {
		Idle = {fps = 4.0, loop = true, frames = _breathe(asleep, 6, 0.8)},
		Rise = _once(_tween(asleep, ready, 4) + _tween(ready, roar, 3) + [roar, pose({wave = 0.3, jaw = 0.85, tilt = -16.0}, roar), pose({wave = 0.5}, roar)], 7.0),
		Chase = {fps = 6.0, loop = true, frames = _breathe(ready, 8, 1.4)},
		Chase_move = {fps = 8.0, loop = true, frames = _lumber(ready)},
		fists_windup = _once(_tween(ready, heave, 3) + _tween(heave, lifted, 3) + [pose({hip = lifted.hip + Vector2(-2, -1), jaw = 0.9}, lifted)]),
		fists_active = _once([pose({claws = 12.0}, smashed)]),
		fists_recovery = _once([smashed, pose({jaw = 0.3, brow = 0.4}, smashed)] + _tween(smashed, ready, 5)),
		sweep_windup = _once(_tween(ready, wound, 5)),
		sweep_active = _once([pose({hand = Vector2(10, -16), lean = 6.0, chest = Vector2(18, -38)}, swept), swept]),
		sweep_recovery = _once([pose({hand = Vector2(88, -36)}, swept)] + _tween(swept, ready, 4)),
		roots_windup = _once(_tween(ready, pose({hip = Vector2(-22, -51), hand = Vector2(30, -40), far_hand = Vector2(58, -44), jaw = 0.4, brow = 1.0, tilt = -8.0}), 3) + _tween(ready, plunged, 3)),
		roots_active = _once([pose({jaw = 1.0}, plunged)]),
		roots_recovery = _once([plunged] + _tween(plunged, ready, 4)),
		Burrow = _once([plunged, pose({sink = 14.0, jaw = 0.8}, plunged), pose({sink = 34.0}, plunged), pose({sink = 62.0}, plunged), pose({sink = 92.0}, plunged), pose({sink = 118.0, claws = 10.0}, plunged)], 9.0),
		erupt_windup = _once([pose({sink = 140.0, claws = 7.0}), pose({sink = 140.0, claws = 13.0}), pose({sink = 140.0, claws = 10.0}), pose({sink = 140.0, claws = 18.0})]),
		erupt_active = _once([pose({sink = 34.0, claws = 46.0}, burst), burst]),
		erupt_recovery = _once([burst, pose({claws = 16.0}, burst)] + _tween(pose({claws = 6.0}, burst), toppled, 2) + _tween(toppled, down, 2) + _breathe(down, 5, 1.2) + _tween(down, ready, 3)),
		Hurt = _once([struck, pose({jaw = 0.5, wave = 0.2}, blend(struck, ready, 0.4)), blend(struck, ready, 0.75)], 9.0),
		Dread = _once(_tween(down, dread, 4) + [pose({wave = 0.3, jaw = 0.45}, dread), pose({wave = 0.5, eye = 1.8}, dread)], 9.0),
		Caught = {fps = 11.0, loop = true, frames = _writhe(caught)},
		Stunned = {fps = 6.0, loop = true, frames = _breathe(down, 8, 1.2)},
		Dead = _once(_tween(struck, down, 3) + [pose({jaw = 1.0, brow = -1.0}, down)] + _tween(down, slump, 5), 9.0),
	}


func _once(frames: Array, fps := 8.0) -> Dictionary:
	return {fps = fps, loop = false, frames = frames}


func _tween(from: Dictionary, to: Dictionary, count: int) -> Array:
	var frames := []
	for i in count:
		frames.append(pose({wave = i * 0.1}, blend(from, to, ease((i + 1.0) / count, 0.6))))
	return frames


func _breathe(base: Dictionary, count: int, depth: float) -> Array:
	var frames := []
	for i in count:
		var phase := i / float(count)
		var swell := sin(phase * TAU)
		frames.append(pose({wave = phase, hip = base.hip + Vector2(0, swell * depth), lean = base.lean + swell * depth, tilt = base.tilt - swell * depth * 1.4,
				jaw = maxf(base.jaw + 0.06 * swell, 0.0)}, base))
	return frames


## Ağızların arasında: kollar boşluğu ve toprağı yoklar, bacaklar teper, baş geriye atılır.
func _writhe(base: Dictionary) -> Array:
	var frames := []
	for i in 8:
		var turn := i / 8.0 * TAU
		frames.append(pose({
			wave = i / 8.0, hand = base.hand + Vector2(cos(turn) * 18.0, sin(turn) * 26.0), far_hand = base.far_hand + Vector2(cos(turn + 2.4) * 14.0, sin(turn + 2.4) * 24.0),
			near_foot = base.near_foot + Vector2(sin(turn) * 8.0, -absf(cos(turn)) * 8.0), far_foot = base.far_foot + Vector2(-sin(turn) * 8.0, -absf(sin(turn)) * 9.0),
			tilt = base.tilt + sin(turn * 2.0) * 7.0, lean = base.lean + sin(turn) * 5.0, sway = cos(turn) * 4.0, jaw = 0.85 + 0.15 * sin(turn * 2.0),
		}, base))
	return frames


## Yumruklarına dayanarak yürür: kollar ve bacaklar çapraz.
func _lumber(base: Dictionary) -> Array:
	var frames := []
	for i in 10:
		var phase := i / 10.0
		var near := _foot(phase, 12.0, 6.0, 0.6)
		var far := _foot(fposmod(phase + 0.5, 1.0), 12.0, 6.0, 0.6)
		var hand := _foot(fposmod(phase + 0.45, 1.0), 14.0, 11.0, 0.6)
		var other := _foot(fposmod(phase + 0.95, 1.0), 14.0, 11.0, 0.6)
		frames.append(pose({
			wave = phase, near_foot = base.near_foot + Vector2(near.x, near.y), far_foot = base.far_foot + Vector2(far.x, far.y),
			hand = base.hand + Vector2(hand.x, hand.y), far_hand = base.far_hand + Vector2(other.x, other.y),
			hip = base.hip + Vector2(0, 2.2 * cos(phase * TAU * 2.0)), sway = sin(phase * TAU) * 1.5, lean = base.lean + sin(phase * TAU) * 2.5,
			tilt = base.tilt + cos(phase * TAU) * 3.0,
		}, base))
	return frames


func fall_angle() -> float:
	return -60.0
