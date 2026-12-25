extends "res://tools/environment/prop.gd"
## Aldaçı: Erlik'in elçisi; yaklaştığı yerde kamın davulu kirlenir (İnan s. 94–95). Görünüşü [SERBEST]: iki adam
## boyunda, bir kol eninde kara bir örtü; tepesi öne kıvrılan sivri kukuleta, içinde uzun kemik yüz. Ayağı yoktur, yere
## değmeden süzülür. Yenleri yere sarkar; içinden bir kolun boyunu aşan ince eller çıkar. Örtüsünü açınca içinde
## götürdüğü ölülerin yüzleri görünür.

const CLOTH: Array[Color] = [Color("06060d"), Color("14131f"), Color("282636"), Color("4c4a60")]
const FAR: Array[Color] = [Color("05050a"), Color("0e0d17"), Color("1b1926"), Color("32303f")]
const INNER: Array[Color] = [Color("14060c"), Color("2c0d16"), Color("4c1822"), Color("702a2f")]
const MASK: Array[Color] = [Color("4a4240"), Color("9a8d7c"), Color("d6c9ab"), Color("f6ecd2")]
const LIVID := Color("b9f08a")
const REACH := 29.0


func _init() -> void:
	super()
	frame_size = Vector2i(136, 112)
	foot = Vector2(68, 104)
	rest = {
		base = Vector2(0, -7), hip = Vector2(-1, -29), neck = Vector2(1, -58), hood = Vector2(9, -73), face = 8.0,
		hand = Vector2(5, 33), far_hand = Vector2(9, 32), point = 0.0, spread = 0.0, wave = 0.0, trail = 0.0, glow = 0.5, airborne = true,
	}
	glow_colors = [LIVID]


func fills_between() -> bool:
	return true


func draw(canvas: Canvas, p: Dictionary) -> void:
	var neck: Vector2 = p.neck
	if p.spread > 0.05:
		_lining(canvas, p)
	_sleeve(canvas, neck + Vector2(3, 4), p.far_hand, FAR, 0.0, p)
	_shroud(canvas, p)
	if p.spread > 0.05:
		_dead_faces(canvas, p)
	_hood(canvas, p)
	_sleeve(canvas, neck + Vector2(-2, 5), p.hand, CLOTH, p.point, p)


## Dar örtü: omuzdan aşağı incelip yere değmeden saçak saçak dağılır.
func _shroud(canvas: Canvas, p: Dictionary) -> void:
	var neck: Vector2 = p.neck
	var hip: Vector2 = p.hip
	var base: Vector2 = p.base
	var open: float = p.spread
	var width := 6.5 - open * 2.5
	var left := [neck + Vector2(-5.5, 0), neck + Vector2(-7.0, 7), hip + Vector2(-width - 1.0, 0)]
	var right := [hip + Vector2(width, 0), neck + Vector2(6.0, 9), neck + Vector2(5.0, 0)]
	var hem := []
	for i in 7: # Saçaklar arkaya savrulur, dalgalanır
		var t := i / 6.0
		var ripple := sin((p.wave + t * 0.6) * TAU) * 1.6
		var length: float = 7.0 if i % 2 == 0 else -1.0
		hem.append(base + Vector2(lerpf(-9.0, 6.0, t) + ripple - p.trail * (1.0 + (1.0 - t)) * 5.0, length - 3.0 + (i % 3) * 1.5))
	canvas.cloth(PackedVector2Array(left + hem + right), CLOTH, 3)
	# Göğsünde uçuk kemik dizisi: ince gövdenin tek açık çizgisi
	for i in 6:
		var t := i / 6.0
		canvas.dot(neck.lerp(hip, 0.16 + t * 0.7) + Vector2(3.0 - t * 1.5, 0), MASK[2 if i % 2 else 1], true)


## Öne kıvrılan uzun kukuleta, içinden sarkan kemik yüz.
func _hood(canvas: Canvas, p: Dictionary) -> void:
	var neck: Vector2 = p.neck
	var tip: Vector2 = p.hood
	var crown := neck.lerp(tip, 0.62) + Vector2(-5.5, -5.0)
	canvas.merged([[neck + Vector2(0, 1), crown, 6.0, 5.0], [crown, tip, 4.6, 1.8], [tip, tip + Vector2(3.0, 6.0), 2.0, 0.5]], CLOTH, CLOTH[0])
	var at := neck.lerp(tip, 0.42) + Vector2(3.0, 0.5)
	var down := Vector2.DOWN.rotated(deg_to_rad(-p.face))
	var across := down.rotated(-PI * 0.5)
	canvas.merged([[at - down * 2.0, at + down * 8.0, 3.3, 1.5]], MASK, MASK[0])
	for x: float in [-1.0, 1.7]:
		canvas.line(at + across * x - down * 1.5, at + across * x + down * 1.6, CLOTH[0])
		canvas.dot(at + across * x, LIVID if p.glow > 0.7 else Color("6f9a56"))
	canvas.line(at + across * 0.4 + down * 4.4, at + across * 0.4 + down * (7.0 + p.glow * 1.5), CLOTH[0])


## Yere sarkan yen; `point` arttıkça kol açılır, tek parmak uzar.
func _sleeve(canvas: Canvas, root: Vector2, target: Vector2, ramp: Array[Color], point: float, p: Dictionary) -> void:
	var hand := reach(root, root + target, REACH + 6.0)
	var way := (hand - root).normalized()
	var elbow := joint(root, hand, 15.0, 21.0, -1.0)
	var fore := (hand - elbow).normalized()
	var cuff := elbow + fore * 11.0
	var drop := Vector2(-1.5 - p.trail * 2.0 + sin(p.wave * TAU) * 1.2, 11.0 + point * 5.0 + p.spread * 9.0)
	canvas.merged([[root, elbow, 3.4, 2.6]], ramp, ramp[0])
	canvas.cloth(PackedVector2Array([elbow + fore.orthogonal() * 2.8, cuff + fore.orthogonal() * 2.6, cuff - fore.orthogonal() * 2.0,
			cuff + drop * 0.7, elbow + drop + Vector2(-1, 0), elbow + drop * 0.6 + Vector2(-3, 0), elbow - fore * 3.0 - fore.orthogonal() * 2.0]), ramp, 1)
	canvas.capsule(cuff, hand, 1.2, 0.9, MASK)
	for i in 3:
		var bend := lerpf(0.5, 1.5, point) if i > 0 else 0.0
		var finger := fore.rotated((i - 1) * 0.35 * (1.0 - point) + bend * 0.5)
		canvas.line(hand, hand + finger * (7.0 + point * 3.0 if i == 0 else 5.5 - point * 2.5), MASK[2 if ramp == CLOTH else 1])


## Açılan örtünün içi: iki kolun arasında kızıl, geniş bir zar.
func _lining(canvas: Canvas, p: Dictionary) -> void:
	var neck: Vector2 = p.neck
	var near := neck + Vector2(-2, 5) + (p.hand as Vector2).limit_length(REACH)
	var far := neck + Vector2(3, 4) + (p.far_hand as Vector2).limit_length(REACH)
	var low: Vector2 = p.base
	var points := PackedVector2Array([neck + Vector2(0, 0), far, far + Vector2(3, 12)])
	for i in 9:
		var t := i / 8.0
		var ripple := sin((p.wave + t * 1.7) * TAU) * 2.0
		points.append(Vector2(lerpf(maxf(far.x, low.x) + 1.0, minf(near.x, low.x) - 1.0, t), low.y - 6.0 + (7.0 if i % 2 == 0 else 0.0) + ripple - absf(t - 0.5) * 16.0))
	points.append_array([near + Vector2(-3, 12), near])
	canvas.cloth(points, INNER, 4)


func _dead_faces(canvas: Canvas, p: Dictionary) -> void:
	if p.spread < 0.5:
		return
	for spot: Array in [[Vector2(15, -40), 2.6], [Vector2(-15, -42), 2.8], [Vector2(19, -26), 2.2], [Vector2(-18, -27), 2.4], [Vector2(9, -20), 2.0], [Vector2(-9, -19), 2.0]]:
		var at: Vector2 = spot[0] + Vector2(p.neck.x, sin((p.wave + spot[0].x * 0.1) * TAU) * 1.2)
		canvas.ellipse(at, Vector2(spot[1], spot[1] * 1.45), MASK)
		canvas.dot(at + Vector2(-1.0, -1.0), CLOTH[0])
		canvas.dot(at + Vector2(1.2, -1.0), CLOTH[0])
		canvas.line(at + Vector2(0, 1.2), at + Vector2(0, 2.4), CLOTH[0])


func hovering(base: Dictionary, count: int, sway := 1.0) -> Array:
	var frames := []
	for i in count:
		var t := i / float(count)
		var rise := Vector2(0, sin(t * TAU) * 1.6)
		frames.append(pose({
			wave = t, base = base.base + rise * 0.4 + Vector2(cos(t * TAU) * sway, 0), hip = base.hip + rise * 0.8, neck = base.neck + rise,
			hood = base.hood + rise * 1.2 + Vector2(sin(t * TAU - 0.8) * 0.8, 0), glow = 0.6 + 0.3 * sin(t * TAU),
			hand = base.hand + Vector2(sin(t * TAU - 1.0) * 1.2, 0), far_hand = base.far_hand + Vector2(sin(t * TAU - 1.4) * 1.2, 0),
		}, base))
	return frames


func animations() -> Dictionary:
	var glide := pose({trail = 1.4, neck = Vector2(4, -57), hood = Vector2(13, -71), hip = Vector2(1, -29), hand = Vector2(-3, 33), far_hand = Vector2(1, 32)})
	var pointing := pose({neck = Vector2(3, -58), hood = Vector2(12, -72), hand = Vector2(35, -2), point = 1.0, face = 14.0, glow = 1.0})
	var bent := pose({neck = Vector2(-2, -50), hood = Vector2(8, -61), hip = Vector2(-3, -26), hand = Vector2(10, 14), far_hand = Vector2(14, 12), face = 2.0, glow = 1.0})
	var open := pose({neck = Vector2(0, -62), hood = Vector2(4, -80), hip = Vector2(0, -31), hand = Vector2(-31, -13), far_hand = Vector2(31, -14), spread = 1.0, face = 18.0, glow = 1.0})
	var heap := pose({base = Vector2(-1, 1), hip = Vector2(-4, -11), neck = Vector2(4, -29), hood = Vector2(15, -34), hand = Vector2(10, 20), far_hand = Vector2(16, 19), face = -16.0, glow = 0.1})
	return {
		Idle = {fps = 5.0, loop = true, frames = hovering(rest, 6)},
		Chase = {fps = 6.0, loop = true, frames = hovering(rest, 6)},
		Chase_move = {fps = 7.0, loop = true, frames = hovering(glide, 6, 2.0)},
		# Yeni ağır ağır kalkar, tek parmak alp'i gösterir: uzak hamlenin tanınan duruşu
		point_windup = {fps = 6.0, loop = false, frames = [
			pose({hand = Vector2(15, 26), point = 0.2, wave = 0.2, glow = 0.8}),
			pose({hand = Vector2(27, 14), point = 0.6, wave = 0.4, glow = 0.9, neck = Vector2(2, -58)}, pointing),
			pose({hand = Vector2(33, 1), wave = 0.6}, pointing),
			pose({wave = 0.8, hand = Vector2(34, -4)}, pointing),
			pose({wave = 1.0, hand = Vector2(34, -4)}, pointing),
		]},
		point_active = {fps = 8.0, loop = false, frames = [
			pose({wave = 0.2, hand = Vector2(36, -2), neck = Vector2(6, -57), hood = Vector2(17, -68)}, pointing),
		]},
		point_recovery = {fps = 6.0, loop = false, frames = [
			pose({wave = 0.4, hand = Vector2(33, 6)}, pointing), pose({wave = 0.6, hand = Vector2(24, 20), point = 0.3}, pointing), pose({wave = 0.8, hand = Vector2(10, 31)}),
		]},
		# Kendi içine kapanır, sonra örtüsünü iki yana birden açar
		shroud_windup = {fps = 7.0, loop = false, frames = [
			pose({wave = 0.2, neck = Vector2(0, -55), hood = Vector2(9, -68), hand = Vector2(9, 24), far_hand = Vector2(13, 22), glow = 0.9}),
			pose({wave = 0.4}, bent), pose({wave = 0.6, neck = Vector2(-4, -47), hood = Vector2(6, -57), hip = Vector2(-5, -24)}, bent),
			pose({wave = 0.8, neck = Vector2(-5, -46), hood = Vector2(5, -56), hip = Vector2(-5, -24)}, bent),
			pose({wave = 1.0, neck = Vector2(-4, -46), hood = Vector2(6, -56), hip = Vector2(-5, -24)}, bent),
		]},
		shroud_active = {fps = 10.0, loop = false, frames = [
			pose({wave = 0.1}, open), pose({wave = 0.4, hand = Vector2(-32, -9), far_hand = Vector2(32, -10)}, open), pose({wave = 0.7, hand = Vector2(-32, -7), far_hand = Vector2(32, -8)}, open),
		]},
		shroud_recovery = {fps = 6.0, loop = false, frames = [
			pose({wave = 0.9, hand = Vector2(-30, 2), far_hand = Vector2(30, 1), spread = 0.8}, open),
			pose({wave = 0.2, hand = Vector2(-16, 24), far_hand = Vector2(20, 24), spread = 0.4, neck = Vector2(0, -58), hood = Vector2(8, -72)}, open), pose({wave = 0.4}),
		]},
		Hurt = {fps = 9.0, loop = false, frames = [
			pose({neck = Vector2(-8, -55), hood = Vector2(-9, -71), hip = Vector2(-2, -28), hand = Vector2(16, 18), far_hand = Vector2(22, 12), face = 40.0, trail = -0.8, glow = 1.0, wave = 0.2}),
			pose({neck = Vector2(-4, -57), hood = Vector2(1, -73), hand = Vector2(10, 28), far_hand = Vector2(15, 26), face = 22.0, wave = 0.5}),
		]},
		Stunned = {fps = 4.0, loop = true, frames = [heap, pose({neck = Vector2(3, -31), hood = Vector2(14, -37), wave = 0.5, face = -8.0}, heap)]},
		Fallen = {fps = 12.0, loop = false, frames = [
			pose({neck = Vector2(-14, -46), hood = Vector2(-24, -56), hip = Vector2(-4, -22), face = 60.0, hand = Vector2(20, 6), far_hand = Vector2(24, 0), wave = 0.3}), heap]},
		Fallen_up = {fps = 8.0, loop = false, frames = [heap, pose({neck = Vector2(2, -44), hood = Vector2(11, -56), hip = Vector2(-2, -20), base = Vector2(0, -3)}, heap), rest]},
		# İçi boşalan örtü olduğu yere çöker
		Dead = {fps = 8.0, loop = false, frames = [
			pose({neck = Vector2(-6, -58), hood = Vector2(-9, -76), face = 46.0, hand = Vector2(18, -10), far_hand = Vector2(24, -14), glow = 1.0, wave = 0.2}),
			pose({neck = Vector2(-1, -44), hood = Vector2(6, -56), hip = Vector2(-2, -21), base = Vector2(0, -3), hand = Vector2(12, 26), far_hand = Vector2(18, 24), glow = 0.6, wave = 0.4}),
			heap,
			pose({neck = Vector2(6, -14), hood = Vector2(17, -14), hip = Vector2(-5, -6), hand = Vector2(12, 9), far_hand = Vector2(18, 9), face = -60.0, glow = 0.0}, heap),
		]},
	}
