extends "res://tools/sprites/rig.gd"
## Albastı'nın üç formunun ortak bedeni (OT-215): aynı kadın yüzü, aynı ıslak kara saç, aynı kundak bezleri ve patikler.
## Kambur (`albasti_kambur.gd`), dört ayak (`albasti_dort.gd`), saçtan yükselen (`albasti_sac.gd`) bundan türer.
## Çalınan can ışıkları çizilmez: yerleri `lights_of` ile verilir, oyunda CanIsiklari yakar (tools/sprites/albasti_isik.gd).
## Kareler koşut çizilir: draw() hiçbir üye değişkeni değiştirmemeli.

const INK := Color("050709")
const NAIL: Array[Color] = [Color("050709"), Color("2a2024"), Color("4a3a3c"), Color("6e5a58")]
const AL: Array[Color] = [Color("1a0609"), Color("3d0f14"), Color("6a1b1f"), Color("9c3633")]
const LINEN: Array[Color] = [Color("2a2826"), Color("5b564f"), Color("8c8578"), Color("bdb5a2")]
const SWADDLE: Array[Color] = [Color("3a332c"), Color("7d705e"), Color("b3a58b"), Color("d9cdb2")]
const STITCH := Color("8d3b36") ## Kundak bezinin kızıl ipi
const THROAT := Color("e0452c") ## Karanlıkta yanan boğaz

## Güzelken bozulmuş yüz: 0 kapalı, 1 aralık, 2 fazla geniş açılmış ağız
const FACES := [
	[
		"....FFFFFFFF.....", "..fFFFFFWWWWW....", ".fFFFFFWWWWWWW...", ".fFFFFWWWWWWWWW..", "ffFFFFFWWWWWWWW..", "ffFbbbFFWWWbbbW..",
		"ffbFFFbFWWbWWWb..", "ffFeeeeFWWeeeeW..", "ffeewiweFWewiwe..", "ffFewiieFWeiiwe..", "ffFFeeeFFWWeeFW..", "ffFpFFFFFWWWFpW..",
		".ffpFFFFfWWWFpW..", ".ffFFFFFfFWWWWW..", ".ffFFFFFffFWWWW..", ".fmFFFFFFFFFWWm..", ".ffmmLLLLLLLmmW..", "..fFmllllllmWW...",
		"..ffFFllllFFW....", "...ffFFFFFFW.....", "....ffFFFFW......", ".....fffFF.......",
	],
	[
		"....FFFFFFFF.....", "..fFFFFFWWWWW....", ".fFFFFFWWWWWWW...", ".fFFFFWWWWWWWWW..", "ffFFFbFFWWWbWWW..", "ffFbbFFFWWWWbbW..",
		"ffbFFFFFWWWWWWb..", "ffFeeeeFWWeeeeW..", "ffeewiweFWewiwe..", "ffeewiieFWeiiwe..", "ffFFeeeFFWWeeFW..", "ffFpFFFFFWWWFpW..",
		".ffpFFFFfWWWFpW..", ".ffFFFFFffWWWWW..", ".mfFFFFFFFFWWWm..", ".fmLLLLLLLLLLm...", ".ffmtmtmtmtmmW...", "..fmkkddddkkmW...",
		"..ffmkddddkmW....", "..ffmtmtmtmW.....", "...ffmLLLmFW.....", "....fFFFFFW......", "....ffFFFW.......", ".....fffF........",
	],
	[
		"....FFFFFFFF.....", "..fFFFFFWWWWW....", ".fFFFFFWWWWWWW...", ".fFFFFWWWWWWWWW..", "ffFFbbFFWWWbbWW..", "ffbbFFFFWWWWWbb..",
		"ffFeeeeFWWeeeeW..", "ffeewiweFWewiwe..", "ffewwiieFWeiiwe..", "ffFeeeeFFWWeeeW..", "ffFpFFFFFWWWFpW..", ".ffpFFFFffWWFpW..",
		".mfFFFFFFFFWWWm..", ".mmLLLLLLLLLLmm..", ".fmtmtmtmtmtmtm..", ".fmkkkkkkkkkkkm..", ".fmkkkkkkkkkkkm..", ".ffmkkkdddkkkm...",
		".ffmkkdDDDdkkm...", "..fmkkdDDDdkkm...", "..ffmkkdddkkm....", "..ffmtmtmtmtm....", "...ffmLLLLLm.....", "...ffFFFFFFW.....",
		"....ffFFFFW......", ".....fffFF.......",
	],
]

var faces := FACES
var face_anchor := Vector2(8, 11)
var hair: Array[Color] = [Color("050709"), Color("0c1115"), Color("172026"), Color("4d666d")]
var hair_far: Array[Color] = [Color("040507"), Color("080c0f"), Color("10171b"), Color("2c3d43")]
var skin: Array[Color] = [Color("39343c"), Color("8a8389"), Color("b3adab"), Color("dcd6cc")]
var skin_far: Array[Color] = [Color("221f28"), Color("4f4a55"), Color("746e78"), Color("958e95")]
var nail := NAIL
var shroud := LINEN
var iris := Color("7c1a20")
var throat := Color("7d2028")
var glints: Dictionary[String, String] = {}
var has_things := true ## Bezler ve patikler

var hip0 := Vector2.ZERO ## Duruş pozunda kalça ve omuz: çizim bu ikisine göre yazılmıştır (_b)
var chest0 := Vector2.ZERO


func _init() -> void:
	frame_size = Vector2i(330, 236)
	foot = Vector2(165, 186)


func shoulder(p: Dictionary) -> Vector2:
	return p.hip + p.chest


## Duruşta (x, y) olan gövde noktasının bu pozdaki yeri: kalça–omuz ekseniyle döner ve uzar.
func _b(p: Dictionary, x: float, y: float) -> Vector2:
	var was := chest0 - hip0
	var now: Vector2 = p.chest
	var from := Vector2(x, y) - hip0
	var along := from.dot(was) / was.length_squared()
	var across := from.dot(was.normalized().orthogonal())
	return p.hip + now * along + now.normalized().orthogonal() * across


func face_at(p: Dictionary) -> Vector2:
	return shoulder(p) + p.face


## Yüzün ortasına göre (x, y); başla döner.
func _h(p: Dictionary, x: float, y: float) -> Vector2:
	return face_at(p) + Vector2(x, y).rotated(deg_to_rad(p.tilt))


func curve(points: Array, per := 6) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in points.size() - 1:
		var a: Vector2 = points[maxi(i - 1, 0)]
		var d: Vector2 = points[mini(i + 2, points.size() - 1)]
		for k in per:
			out.append((points[i] as Vector2).cubic_interpolate(points[i + 1], a, d, k / float(per)))
	out.append(points[-1])
	return out


## Islak tutam; `shine` parıltının başladığı yer, eksi ise yoktur.
func tube(canvas: Canvas, points: Array, from: float, to: float, ramp: Array[Color], shine := -1) -> PackedVector2Array:
	var chain := curve(points)
	canvas.merged(chain_capsules(chain, from, to), ramp, ramp[0])
	if shine >= 0:
		for j in range(1, chain.size() - 2):
			var step := posmod(j + shine, 6)
			if step < 3:
				var up := Vector2(0.4, -1.0) * lerpf(from, to, j / float(chain.size())) * 0.35
				canvas.line(chain[j] + up, chain[j + 1] + up, ramp[3] if step == 1 else ramp[3].darkened(0.35), true)
	return chain


## Kökten yere inen tutamın noktaları: kendi kendine kıpırdar, havadayken `flow` yönüne akar.
func hang(p: Dictionary, root: Vector2, end: Vector2, bulge: float, salt: float, length := 100.0, stir := 2.6) -> Array:
	var points := []
	for k in 6:
		var t := k / 5.0
		var at := Vector2(lerpf(root.x, end.x, t * t * 0.6 + t * 0.4), lerpf(root.y, end.y, t))
		at.x += bulge * sin(t * PI) + sin((p.wave - t * 0.8) * TAU + salt) * stir * t - p.sway * 2.2 * sin(t * PI * 0.8)
		if p.air > 0.0:
			at = at.lerp(_stream(p, root, length, t, salt), p.air)
		elif at.y > -1.6:
			at.y = -1.6
		points.append(at)
	return points


## Yere yayılan tutam: suyun içindeki yosun gibi ağır ağır kıvrılır.
func spread(p: Dictionary, root: Vector2, reach_x: float, rise: float, salt: float) -> Array:
	var points := []
	for k in 6:
		var t := k / 5.0
		var stir := sin((p.wave - t) * TAU + salt)
		var at := Vector2(root.x + reach_x * t + stir * 4.0 * t - p.sway * 2.0 * t, lerpf(minf(root.y, -3.0), -2.6, minf(t * 2.0, 1.0)))
		at.y -= maxf(stir, 0.0) * 3.4 * sin(t * PI) + rise * t * t * (1.0 + 0.35 * sin(p.wave * TAU + salt))
		if p.air > 0.0:
			at = at.lerp(_stream(p, root, absf(reach_x), t, salt), p.air)
		points.append(at)
	return points


func _stream(p: Dictionary, root: Vector2, length: float, t: float, salt: float) -> Vector2:
	var flow: Vector2 = p.flow
	var fan := flow.orthogonal() * sin(salt * 2.3) * 0.32
	return root + (flow + fan) * length * t + flow.orthogonal().normalized() * sin((p.wave - t * 0.9) * TAU + salt) * 7.0 * t


## Saçtan pençe: kökten yükselir, ucu parmak parmak ayrılır. `whip` ucu, `coil` büküldüğü yer, `whip_w` kalınlığı.
func whip(canvas: Canvas, p: Dictionary, root: Vector2, ramp: Array[Color], fingers := 5, thick := 4.4) -> void:
	if p.whip_w <= 0.02:
		return
	for i in fingers:
		for_whip(canvas, p, root, i, fingers, thick, ramp)


func for_whip(canvas: Canvas, p: Dictionary, root: Vector2, i: int, fingers: int, thick: float, ramp: Array[Color]) -> void:
	tube(canvas, whip_points(p, root, i, fingers), maxf(thick * p.whip_w, 1.0), 0.6, ramp if i % 2 else hair_far, i * 2)


func whip_points(p: Dictionary, root: Vector2, i: int, fingers: int) -> Array:
	var way: Vector2 = (p.whip - p.coil).normalized()
	var side := way.orthogonal() * (i - (fingers - 1) * 0.5)
	var stir := side.normalized() * sin(p.wave * TAU + i * 1.3) * 1.6 if side.length() > 0.1 else Vector2.ZERO
	var from := root + Vector2((i - fingers * 0.5) * 2.0, 0)
	var bend: Vector2 = p.coil + side * 1.6
	return [from, from.lerp(bend, 0.55) + (bend - from).orthogonal() * 0.12, bend, bend.lerp(p.whip, 0.6) + side * 3.4 + stir, p.whip + side * p.spread + way * (4.0 - absf(i - (fingers - 1) * 0.5) * 3.0) + stir * 2.0]


func face(canvas: Canvas, p: Dictionary) -> void:
	var rows: Array = faces[0 if p.jaw < 0.34 else 1 if p.jaw < 0.7 else 2]
	canvas.stamp(rows, {
		f = skin[1], F = skin[2], W = skin[3], b = Color("3b2b30"), e = Color("574450"), w = Color("d8cfc8"), i = iris, p = Color("9d8f98"),
		l = Color("5a2832"), L = Color("8a4048"), m = Color("4a1a22"), t = Color("d9cfb8"), k = Color("12050a"), d = throat.darkened(0.35), D = throat,
	}, face_at(p), face_anchor, p.tilt)


## Yüzün yarısını örten perde ve öne düşen tek tutam; başın tepesinden iner.
func head_hair(canvas: Canvas, p: Dictionary, nape: Vector2, ends: Vector2, step: float) -> void:
	var crown := _h(p, -3.0, -12.0)
	tube(canvas, [_h(p, 2, -13), crown, _h(p, -13, -10), nape.lerp(_h(p, -13, -10), 0.4), nape], 4.4, 5.2, hair, 1)
	var at := face_at(p)
	var lean := deg_to_rad(p.tilt * 0.35)
	for i in 5: # Perde kulağın önünden iner: yüzün alp'e bakan yarısı açık kalır
		var root := at + Vector2(-1.0 - i * 3.0, -13.0 + i * 0.5).rotated(lean)
		var ear := at + Vector2(-9.5 - i * 3.2, 3.0).rotated(lean)
		var points := [root]
		points.append_array(hang(p, ear, ends + Vector2(i * -step, 0), -2.0 - i, i * 0.8, 74.0 - i * 6.0))
		tube(canvas, points, 3.5, 1.5, hair, i * 3)
	var lock := _h(p, 3, -13)
	tube(canvas, [lock, _h(p, 11, -7), _h(p, 13, 6) + Vector2(-p.sway, 0), _h(p, 11, 20) + Vector2(sin(p.wave * TAU) * 1.6 - p.sway * 2.0, 0),
			_h(p, 14, 32) + Vector2(sin(p.wave * TAU + 0.8) * 3.0 - p.sway * 3.0, 0)], 2.0, 0.5, hair, 2)


## Uzun kol: dirseği ters kırıktır, kemik derinin altından iter. grip: elin yönü (0 yukarı, 90 ileri, 180 aşağı).
func limb(canvas: Canvas, p: Dictionary, start: Vector2, hand_at: Vector2, upper: float, lower: float, bend: float, grip: float, ramp: Array[Color], thick := 3.7, claw := 14.0) -> void:
	var hand := reach(start, hand_at, upper + lower)
	var elbow := joint(start, hand, upper, lower, bend)
	var side := (hand - elbow).normalized().orthogonal() * signf(bend + 0.01)
	canvas.merged([
		[start, start.lerp(elbow, 0.35), thick, thick * 0.86], [start.lerp(elbow, 0.35), start.lerp(elbow, 0.75), thick * 0.86, thick * 0.54],
		[start.lerp(elbow, 0.75), elbow, thick * 0.54, thick * 0.7], [elbow, elbow.lerp(hand, 0.28) + side * 1.2, thick * 0.7, thick * 0.72],
		[elbow.lerp(hand, 0.28) + side * 1.2, elbow.lerp(hand, 0.7), thick * 0.72, thick * 0.42], [elbow.lerp(hand, 0.7), hand, thick * 0.42, thick * 0.48],
	], ramp, ramp[0])
	canvas.line(elbow.lerp(hand, 0.1), elbow.lerp(hand, 0.85), ramp[1], true)
	var out := (elbow - (start + hand) * 0.5).normalized()
	canvas.merged([[elbow, elbow + out * 5.0, thick * 0.5, 0.5]], ramp, ramp[2])
	var way := blade_direction(grip)
	canvas.merged([[hand, hand + way * 5.0, thick * 0.6, thick * 0.75]], ramp, ramp[0])
	for i in 4:
		var finger := way.rotated((i - 1.5) * (0.4 + p.splay * 0.12))
		var root := hand + way * 4.0 + finger.orthogonal() * (i - 1.5) * 0.4
		var mid := root + finger * claw * 0.55 + way.orthogonal() * -1.4
		var tip := root + finger * claw * 1.15
		if p.air <= 0.0:
			mid.y = minf(mid.y, -1.2)
			tip.y = minf(tip.y, -0.6)
		canvas.capsule(root, mid, 1.3, 1.1, ramp)
		canvas.capsule(mid, tip, 1.1, 0.4, nail)


## Geriye dönük ayak: topuk önde, parmaklar arkadadır.
func leg(canvas: Canvas, p: Dictionary, start: Vector2, heel: Vector2, thigh: float, shin: float, ramp: Array[Color], thick := 4.4) -> void:
	var end := reach(start, heel + Vector2(0, -4), thigh + shin)
	var knee_at := joint(start, end, thigh, shin, 1.0)
	canvas.merged([[start, knee_at, thick, thick * 0.7], [knee_at, end, thick * 0.66, thick * 0.42]], ramp, ramp[0])
	var sole := end + Vector2(0, 4)
	var turn: float = p.air * 0.9
	canvas.merged([[sole + Vector2(1.5, -2.6), sole + Vector2(-8, -1.8).rotated(-turn), 2.4, 1.7]], ramp, ramp[0])
	for i in 3:
		canvas.capsule(sole + Vector2(-8, -2.4 + i * 0.7).rotated(-turn), sole + Vector2(-13.5 + i * 1.6, -1.0).rotated(-turn), 1.1, 0.7, ramp)


func bootie(canvas: Canvas, at: Vector2, color: Array[Color], turn := 0.0) -> void:
	if not has_things:
		return
	var put := func(x: float, y: float) -> Vector2: return at + Vector2(x, y).rotated(turn)
	canvas.merged([[put.call(0, -3), put.call(0, 0.5), 2.2, 2.2], [put.call(0, 1), put.call(4, 1.6), 2.2, 1.8]], color, color[0])
	canvas.line(put.call(-2, -3.4), put.call(2, -3.4), SWADDLE[3], true)
	canvas.dot(put.call(3, 1), SWADDLE[3], true)


## Saça dolanmış kundak bezi: tutamın noktasından sarkar.
func band(canvas: Canvas, p: Dictionary, at: Vector2, length: float, salt: float, thick := 2.1) -> void:
	if not has_things:
		return
	var points := []
	for k in 5:
		var t := k / 4.0
		var down: Vector2 = Vector2(0, 1).lerp(p.flow, p.air)
		points.append(at + down * length * t + Vector2((sin(t * 7.0 + salt) * 4.0 + sin((p.wave - t) * TAU + salt) * 1.8 - p.sway * 2.0) * minf(t * 2.0, 1.0), 0))
	if p.air <= 0.0:
		for k in 5:
			points[k].y = minf(points[k].y, -2.4)
	var chain := tube(canvas, points, thick, thick * 0.6, SWADDLE)
	for j in range(2, chain.size() - 1, 4):
		canvas.line(chain[j] + Vector2(-1.5, -1.5), chain[j] + Vector2(1.5, 1.5), STITCH, true)


## Çakılmanın yerden kaldırdığı saç dikenleri; büyüdükçe dışa yayılıp söner.
func shock(canvas: Canvas, amount: float) -> void:
	if amount <= 0.0:
		return
	for i in 6:
		var height := (13.0 + fposmod(i * 7.7, 11.0)) * (1.55 - amount * 0.55)
		if height < 3.0:
			continue
		for side: float in [-1.0, 1.0]:
			var x := side * (12.0 + i * 7.5 * (0.6 + amount * 0.4))
			tube(canvas, [Vector2(x, -1), Vector2(x + side * height * 0.1, -height * 0.6), Vector2(x + side * height * 0.6, -height)], 2.8, 0.5, hair if i % 2 else hair_far, i)


## Kemikleri sayılan sırt: omurganın boğumları.
func spine(canvas: Canvas, points: Array, ramp: Array[Color], size := 2.4) -> void:
	for at: Vector2 in points:
		canvas.ellipse(at, Vector2(size, size * 0.85), ramp)


## Saldırı hazırlığının sonunda parlayan yer: animasyon → "hand", "far_hand" ya da "whip"; yoksa göz.
func glint_of(p: Dictionary, animation: String) -> Vector2:
	match glints.get(animation, ""):
		"hand": return p.hand + blade_direction(p.grip) * 10.0
		"far_hand": return p.far_hand + blade_direction(p.far_grip) * 10.0
		"whip": return p.whip
	return face_at(p)


## Bu pozda can ışıklarının yerleri; ilk sönen sondadır.
func lights_of(_p: Dictionary) -> PackedVector2Array:
	return PackedVector2Array()


func _once(frames: Array, fps := 8.0) -> Dictionary:
	for i in frames.size():
		frames[i] = pose({wave = frames[i].wave + i * 0.07}, frames[i])
	return {fps = fps, loop = false, frames = frames}


## İki poz arasını count kareye böler; ilk kare yoldadır, son kare hedefin kendisidir.
func _tween(from: Dictionary, to: Dictionary, count: int, curve_in := 0.6) -> Array:
	var frames := []
	for i in count:
		frames.append(blend(from, to, ease((i + 1.0) / count, curve_in)))
	return frames


## Pozu yerinde tutup saçı bir tam dalga boyunca oynatır; gövde solur.
func waving(base: Dictionary, count: int, breath: float) -> Array:
	var frames := []
	for i in count:
		var phase := i / float(count)
		var rise := sin(phase * TAU) * breath
		frames.append(pose({
			wave = base.wave + phase, hip = base.hip + Vector2(0, rise * 0.4), chest = base.chest + Vector2(0, rise * 0.8),
			face = base.face + Vector2(sin(phase * TAU + 1.0) * breath * 0.5, 0), tilt = base.tilt + sin(phase * TAU + 0.6) * breath * 1.6,
		}, base))
	return frames


func _shiver(base: Dictionary, count: int, force := 1.0) -> Array:
	var frames := []
	for i in count:
		var side := 1.0 if i % 2 == 0 else -1.0
		frames.append(pose({wave = base.wave + i * 0.08, tilt = base.tilt + side * 4.0 * force, face = base.face + Vector2(side * force, 0),
				chest = base.chest + Vector2(-side * 0.6 * force, 0)}, base))
	return frames
