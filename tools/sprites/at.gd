extends "res://tools/sprites/rig.gd"
## Boz At: bozkır atı. Kısa ve kalın boyunlu, iri başlı, koyu ayaklı, sağrısı benekli. Eyeri kızıl keçe üstündedir.
## chest ve rump gövdenin uçları, neck göğse göre ensenin yeri. Ayaklar: ön/arka + yakın/uzak;
## her ayağın "_fold" değeri bileğin kırılmasıdır (0 basar, 1 toynak geriye kıvrılır).
## Binen alp ayrıca çizilir (alp_govde.gd, "Ride" satırları); eyerin üstü SADDLE yüksekliğindedir.
## Walk, Trot ve Gallop sekizer karedir ve alp'in "Ride_move" satırıyla aynı karede ilerler.

const SADDLE := -32.0 ## Eyerin üstü, ayak çizgisine göre; alp'in oturuşu buna göre çizilir
const STEPS := 8
const ARM := 8.0
const CANNON := 8.0
const THIGH_BONE := 8.5
const GASKIN := 8.0
const HIND_CANNON := 8.0
const PASTERN := 3.2

var coat: Array[Color] = [Color("24222f"), Color("565566"), Color("8a8894"), Color("bdbbc0")]
var far_coat: Array[Color] = [Color("1a1924"), Color("2c2b39"), Color("444354"), Color("5a5968")]
var points: Array[Color] = [Color("14131c"), Color("26242f"), Color("3d3a47"), Color("5c5864")] ## Koyu ayaklar
var mane := Palette.HAIR
var has_tack := true


func _init() -> void:
	rest = {
		chest = Vector2(11, -23.5), rump = Vector2(-11, -24), neck = Vector2(10, -14), head_angle = 38.0, ear = 0.0,
		front_near = Vector2(8, 0), front_far = Vector2(14, 0), back_near = Vector2(-17, 0), back_far = Vector2(-9, 0),
		front_near_fold = 0.0, front_far_fold = 0.0, back_near_fold = 0.0, back_far_fold = 0.0,
		tail = 112.0, tail_bend = 10.0, mane_flow = 0.0,
	}


func draw(canvas: Canvas, p: Dictionary) -> void:
	_front_leg(canvas, p, "front_far", Vector2(2, 1), far_coat)
	_back_leg(canvas, p, "back_far", Vector2(2, 1), far_coat)
	_tail(canvas, p)
	_body(canvas, p)
	_back_leg(canvas, p, "back_near", Vector2(-0.5, 0.5), coat)
	_front_leg(canvas, p, "front_near", Vector2(-1, 1), coat)
	if has_tack:
		_saddle(canvas, p)
	_neck(canvas, p)
	_head(canvas, p)


## Fıçı göğüs, çekik karın, yuvarlak sağrı.
func _body(canvas: Canvas, p: Dictionary) -> void:
	var chest: Vector2 = p.chest
	var rump: Vector2 = p.rump
	var middle := rump.lerp(chest, 0.5)
	canvas.merged([
		[rump, middle + Vector2(0, 0.5), 7.0, 6.0], [middle + Vector2(0, 0.5), chest, 6.0, 7.2],
		[rump + Vector2(-1.5, 1.5), rump + Vector2(1, 2), 6.0, 6.0],
	], coat, coat[0])
	# Sağrının alaca benekleri ve kaburga gölgesi
	for spot: Vector2 in [Vector2(-3, -3), Vector2(1, -4), Vector2(-1, -1), Vector2(3, -1), Vector2(-5, 0), Vector2(2, 2)]:
		canvas.dot(rump + spot, coat[3], true)
	for i in 2:
		var at := rump.lerp(chest, 0.34 + i * 0.1) + Vector2(0, 2.0)
		canvas.line(at, at + Vector2(-1.0, 2.5), coat[1], true)


## Kızıl keçe eyer örtüsü, kaşlı deri eyer, göğüs kayışı ve üzengi.
func _saddle(canvas: Canvas, p: Dictionary) -> void:
	var along: Vector2 = (p.chest - p.rump).normalized()
	var down := along.orthogonal()
	if down.y < 0.0:
		down = -down
	var top: Vector2 = p.rump.lerp(p.chest, 0.52) - down * 6.2
	var local := func(x: float, y: float) -> Vector2: return top + along * x + down * y
	canvas.cloth(PackedVector2Array([local.call(-7.5, 0), local.call(6.5, 0), local.call(7, 7), local.call(-8, 7.5)]), Palette.CRIMSON)
	canvas.line(local.call(-8, 7), local.call(7, 6.5), Palette.GOLD[2], true)
	for i in 4:
		canvas.dot(local.call(-5.5 + i * 3.5, 5), Palette.GOLD[3], true)
	canvas.capsule(local.call(-4.5, -0.2), local.call(4, -0.2), 1.7, 1.6, Palette.LEATHER)
	canvas.capsule(local.call(5, -0.5), local.call(5.6, -2.8), 1.1, 0.9, Palette.LEATHER) # Ön kaş
	canvas.capsule(local.call(-5.5, -0.5), local.call(-6.2, -1.8), 1.1, 0.9, Palette.LEATHER)
	canvas.line(local.call(7, 3), p.chest + Vector2(6, 1), Palette.LEATHER[2], true)
	canvas.line(local.call(0, 1), local.call(0.5, 11), Palette.LEATHER[1])
	canvas.line(local.call(-1.2, 11.5), local.call(2, 11.5), Palette.STEEL[2])


func _neck(canvas: Canvas, p: Dictionary) -> void:
	var chest: Vector2 = p.chest
	var poll: Vector2 = chest + p.neck
	var bend := chest.lerp(poll, 0.5) + Vector2(-0.8, -1.2) # Boyun hafifçe kemerli
	canvas.merged([[chest + Vector2(-1, -1.5), bend, 6.6, 4.7], [bend, poll, 4.7, 3.4]], coat, coat[1])
	var along := (poll - chest).normalized()
	var crest := along.orthogonal()
	if crest.dot(Vector2(-1, -1)) < 0.0:
		crest = -crest
	# Yele: enseden omza kalın tutamlar; hızlandıkça geriye uçar
	for i in 8:
		var t := i / 7.0
		var root := poll.lerp(chest + Vector2(-2, -2), t) + crest * lerpf(2.6, 5.0, sin(t * PI * 0.6))
		var wave := sin(t * 6.0 + p.mane_flow * 2.0) * 0.8
		var flow := Vector2(-1.0 - p.mane_flow * 1.7, 3.4 - p.mane_flow * 1.1 + wave)
		canvas.capsule(root, root + flow, 1.5, 0.7, mane)


## Baş: kafa, çene, burun; ensenin yönüne göre döner. Açı büyüdükçe burun yere iner.
func _head(canvas: Canvas, p: Dictionary) -> void:
	var poll: Vector2 = p.chest + p.neck
	var turn := deg_to_rad(p.head_angle)
	var local := func(x: float, y: float) -> Vector2: return poll + Vector2(x, y).rotated(turn)
	canvas.cloth(PackedVector2Array([local.call(0.5, -2), local.call(-1.2 - p.ear, -6.5), local.call(-2.5, -1.5)]), far_coat)
	canvas.merged([
		[local.call(0, 0), local.call(4, 0.8), 3.5, 3.7], [local.call(4, 0.4), local.call(11, 0.6), 3.0, 2.1],
	], coat, coat[0])
	canvas.cloth(PackedVector2Array([local.call(2.6, -2), local.call(1.4 - p.ear, -7), local.call(-0.4, -2)]), coat)
	canvas.capsule(local.call(10.4, 0.6), local.call(11.6, 0.9), 2.1, 1.8, points) # Koyu burun
	canvas.dot(local.call(12, -0.4), Palette.OUTLINE, true)
	canvas.line(local.call(9.5, 2.2), local.call(12, 2.2), Palette.OUTLINE, true)
	canvas.dot(local.call(4.4, -0.9), Palette.OUTLINE, true)
	canvas.dot(local.call(5.2, -1.6), coat[3], true)
	canvas.line(local.call(6, -1.6), local.call(9, -1.0), coat[3], true)
	canvas.capsule(local.call(0.5, -2.8), local.call(3.5, -2.2), 1.2, 0.7, mane) # Perçem
	if has_tack:
		canvas.line(local.call(1.5, -2), local.call(2.5, 3.5), Palette.LEATHER[2], true)
		canvas.line(local.call(8, -2), local.call(8, 3), Palette.LEATHER[2], true)
		canvas.line(local.call(2.5, 1.5), local.call(8, 1.5), Palette.CRIMSON[2], true)
		canvas.dot(local.call(8, 1.5), Palette.GOLD[3], true)


func _front_leg(canvas: Canvas, p: Dictionary, key: String, offset: Vector2, ramp: Array[Color]) -> void:
	var start: Vector2 = p.chest + offset
	var fold: float = p[key + "_fold"]
	var hoof: Vector2 = p[key] + Vector2(0, -1.5)
	var fetlock := reach(start, hoof + Vector2(0.6, -1).rotated(fold * 2.2) * -PASTERN * Vector2(1, -1), ARM + CANNON)
	var knee := joint(start, fetlock, ARM, CANNON, -1.0)
	_leg(canvas, [start, knee, fetlock], [3.9, 1.9, 1.35], ramp)
	_hoof(canvas, fetlock, fold, ramp == far_coat)


func _back_leg(canvas: Canvas, p: Dictionary, key: String, offset: Vector2, ramp: Array[Color]) -> void:
	var start: Vector2 = p.rump + offset
	var fold: float = p[key + "_fold"]
	var hoof: Vector2 = p[key] + Vector2(0, -1.5)
	var fetlock := hoof + Vector2(-0.6, -1).rotated(fold * 1.6) * PASTERN
	var hock := reach(start, fetlock + Vector2(-2.0 - fold * 3.5, -HIND_CANNON + fold * 2.5), THIGH_BONE + GASKIN)
	fetlock = hock + (fetlock - hock).limit_length(HIND_CANNON)
	var stifle := joint(start, hock, THIGH_BONE, GASKIN, 1.0)
	_leg(canvas, [start, stifle, hock, fetlock], [5.6, 3.6, 1.8, 1.3], ramp)
	_hoof(canvas, fetlock, fold, ramp == far_coat)


## Uzuv parçaları tek yüzey; son parça (incik) koyu.
func _leg(canvas: Canvas, at: Array, radii: Array, ramp: Array[Color]) -> void:
	var parts := []
	for i in at.size() - 2:
		parts.append([at[i], at[i + 1], radii[i], radii[i + 1]])
	var shin := at.size() - 1
	var dark: Array[Color] = points if ramp != far_coat else ([points[0], points[0], points[1], points[2]] as Array[Color])
	canvas.merged([[at[shin - 1], at[shin], radii[shin - 1] - 0.2, radii[shin]]], dark, dark[0])
	canvas.merged(parts, ramp, ramp[1] if ramp != far_coat else ramp[0])


func _hoof(canvas: Canvas, fetlock: Vector2, fold: float, is_far: bool) -> void:
	var toe := fetlock + Vector2(0.6, 1).rotated(fold * 2.0) * PASTERN
	var horn: Array[Color] = [Palette.LEATHER[0], Palette.LEATHER[0], Palette.LEATHER[1], Palette.LEATHER[2 if is_far else 3]]
	canvas.capsule(fetlock, fetlock.lerp(toe, 0.6), 1.3, 1.3, points)
	canvas.capsule(toe + Vector2(-0.5, 0), toe + Vector2(0.7, 0.2).rotated(fold * 1.6), 1.6, 1.5, horn)


## Kuyruk dört boğumlu zincirdir: kökten uca bend kadar kıvrılarak dalgalanır.
func _tail(canvas: Canvas, p: Dictionary) -> void:
	var at: Vector2 = p.rump + Vector2(-6.5, -3.5)
	var angle: float = p.tail
	var radii := [1.6, 2.4, 2.9, 2.3, 0.7]
	var parts := []
	for i in 4:
		var next := at + Vector2.RIGHT.rotated(deg_to_rad(angle)) * 5.2
		parts.append([at, next, radii[i], radii[i + 1]])
		at = next
		angle += -p.tail_bend
	canvas.merged(parts, mane, mane[0])
	canvas.line(parts[1][0], parts[3][0], mane[2], true)


func stepped() -> Array[String]:
	return ["Jump"] # Kareyi dikey hız seçer (Horse._show)


func animations() -> Dictionary:
	var graze := pose({chest = Vector2(11, -22), neck = Vector2(13, 5), head_angle = 72.0, front_near = Vector2(8, 0), front_far = Vector2(16, 0)})
	return {
		Idle = {fps = 5.0, loop = true, frames = _standing(rest, 1.0)},
		Graze = {fps = 4.0, loop = true, frames = _standing(graze, 2.0)},
		Walk = {fps = 12.0, loop = true, frames = _gait(pose({tail_bend = 4.0}), {
			back_near = 0.0, front_near = 0.25, back_far = 0.5, front_far = 0.75}, 8.0, 3.5, 0.62, 0.4, 0.5)},
		Trot = {fps = 13.0, loop = true, frames = _gait(pose({neck = Vector2(10, -15), head_angle = 32.0, tail = 120.0}), {
			back_near = 0.0, front_far = 0.0, back_far = 0.5, front_near = 0.5}, 11.0, 6.0, 0.42, 1.2, 1.2)},
		Gallop = {fps = 14.0, loop = true, frames = _gallop()},
		Halt = {fps = 10.0, loop = false, frames = [
			pose({chest = Vector2(10, -24.5), rump = Vector2(-11, -21), neck = Vector2(7, -16), head_angle = 26.0, ear = 1.0, front_near = Vector2(17, 0), front_far = Vector2(20, 0),
				back_near = Vector2(-7, 0), back_far = Vector2(-3, 0), tail = 130.0, mane_flow = -0.6}),
			pose({chest = Vector2(10, -24), rump = Vector2(-12, -19.5), neck = Vector2(6, -16), head_angle = 34.0, ear = 1.5, front_near = Vector2(18, 0), front_far = Vector2(21, 0),
				back_near = Vector2(-5, 0), back_far = Vector2(-1, 0), tail = 115.0, mane_flow = -0.3}),
		]},
		Jump = {fps = 10.0, loop = false, frames = _jump()},
		Rear = {fps = 9.0, loop = false, frames = _rear()},
	}


## Duruş ve otlama: soluk, kuyruk savurma, kulak oynatma; baş arada bir iner kalkar.
func _standing(base: Dictionary, chew: float) -> Array:
	var frames := []
	for i in STEPS:
		var phase := i / float(STEPS) * TAU
		var breath := sin(phase) * 0.45
		frames.append(pose({
			chest = base.chest + Vector2(0, breath), rump = base.rump + Vector2(0, breath * 0.5),
			neck = base.neck + Vector2(sin(phase) * 0.5, sin(phase * chew) * 0.9), head_angle = base.head_angle + sin(phase * chew + 0.6) * 3.0,
			tail = base.tail + sin(phase) * 7.0, tail_bend = base.tail_bend + cos(phase) * 10.0,
			ear = 2.2 if i in [5, 6] else 0.0, back_near_fold = 0.25, 
		}, base))
	return frames


## Adımın bir anı: basarken geriye kayar, kalkınca kıvrılıp öne uzanır. [yer, kıvrılma]
func _hoof_at(phase: float, stride: float, lift: float, stance: float) -> Array:
	if phase < stance:
		return [Vector2(lerpf(stride, -stride, phase / stance), 0.0), 0.0]
	var air := (phase - stance) / (1.0 - stance)
	var x := lerpf(-stride, stride, smoothstep(0.0, 1.0, air))
	return [Vector2(x, -sin(air * PI) * lift), sin(minf(air * 1.35, 1.0) * PI)]


func _set_feet(base: Dictionary, phase: float, beats: Dictionary, stride: float, lift: float, stance: float) -> Dictionary:
	var feet := {}
	for leg: String in beats:
		var step := _hoof_at(fposmod(phase - beats[leg], 1.0), stride, lift, stance)
		feet[leg] = Vector2(base.chest.x - 1.0 if leg.begins_with("front") else base.rump.x - 2.0, 0) + step[0]
		feet[leg + "_fold"] = step[1]
	return feet


## Yürüyüş ve tırıs.
func _gait(base: Dictionary, beats: Dictionary, stride: float, lift: float, stance: float, bob: float, flow: float) -> Array:
	var frames := []
	for i in STEPS:
		var phase := i / float(STEPS)
		var beat := sin(phase * TAU * 2.0)
		frames.append(pose(_set_feet(base, phase, beats, stride, lift, stance).merged({
			chest = base.chest + Vector2(0, beat * bob), rump = base.rump + Vector2(0, beat * bob * 0.7),
			neck = base.neck + Vector2(beat * 0.6, -beat * 0.9), head_angle = base.head_angle + beat * 3.0,
			tail = base.tail + sin(phase * TAU) * 6.0, tail_bend = base.tail_bend + cos(phase * TAU) * 6.0, mane_flow = flow + beat * 0.2,
		}), base))
	return frames


## Dörtnal: arka ayaklar iter, gövde uzanır, ön ayaklar karşılar, sonra dört ayak karnın altında toplanıp havada kalır.
## Gövdenin iniş kalkışı alp'in "Ride_move" satırındaki kalçayla aynıdır.
func _gallop() -> Array:
	var base := pose({neck = Vector2(13, -11.5), head_angle = 27.0, ear = 1.6, tail = 168.0, tail_bend = 6.0})
	var beats := {back_far = 0.0, back_near = 0.1, front_far = 0.36, front_near = 0.46}
	var frames := []
	for i in STEPS:
		var phase := i / float(STEPS)
		var feet := _set_feet(base, phase, beats, 15.0, 9.0, 0.26)
		var lift := -absf(sin(phase * TAU)) * 1.5
		var pitch := sin((phase - 0.05) * TAU) * 1.9 # Arka basarken göğüs kalkar, ön basarken sağrı
		var gather := cos((phase - 0.3) * TAU) # 1 uzanmış, -1 toplanmış
		if phase > 0.7: # Havada: dört ayak karnın altında
			for leg: String in ["front_near", "front_far", "back_near", "back_far"]:
				feet[leg] += Vector2(-4.0 if leg.begins_with("front") else 4.0, -2.0)
		frames.append(pose(feet.merged({
			chest = base.chest + Vector2(gather * 1.3, lift - pitch), rump = base.rump + Vector2(-gather * 1.3, lift + pitch),
			neck = base.neck + Vector2(gather * 1.2, pitch * 1.1), head_angle = base.head_angle - pitch * 3.0,
			tail = base.tail + sin(phase * TAU - 1.0) * 9.0, tail_bend = base.tail_bend + cos(phase * TAU) * 9.0,
			mane_flow = 1.6 + sin(phase * TAU) * 0.5,
		}), base))
	return frames


## Sıçrayış: 0 kalkış, 1 tepe, 2 iniş. Kareyi atın dikey hızı seçer (horse.gd).
func _jump() -> Array:
	return [
		pose({chest = Vector2(11, -29), rump = Vector2(-11, -23), neck = Vector2(11, -13), head_angle = 12.0, ear = 1.0, front_near = Vector2(17, -15), front_far = Vector2(21, -18),
			front_near_fold = 0.9, front_far_fold = 0.8, back_near = Vector2(-21, -1), back_far = Vector2(-17, 0), tail = 150.0, mane_flow = 1.2}),
		pose({chest = Vector2(12, -27), rump = Vector2(-11, -26), neck = Vector2(13, -11), head_angle = 26.0, front_near = Vector2(18, -12), front_far = Vector2(21, -14),
			front_near_fold = 0.9, front_far_fold = 0.7, back_near = Vector2(-24, -9), back_far = Vector2(-21, -11), back_near_fold = 0.8, back_far_fold = 0.9, tail = 172.0, mane_flow = 1.8}),
		pose({chest = Vector2(11, -23.5), rump = Vector2(-11, -28), neck = Vector2(12, -13), head_angle = 22.0, front_near = Vector2(18, 0), front_far = Vector2(22, -3),
			back_near = Vector2(-17, -12), back_far = Vector2(-13, -10), back_near_fold = 1.0, back_far_fold = 1.0, tail = 195.0, mane_flow = 2.0}),
	]


func _rear() -> Array:
	var crouch := pose({chest = Vector2(10, -23), rump = Vector2(-11, -21.5), neck = Vector2(8, -14), head_angle = 30.0, ear = 2.0, back_near = Vector2(-11, 0), back_far = Vector2(-7, 0)})
	var up := pose({chest = Vector2(2, -38), rump = Vector2(-10, -22), neck = Vector2(6, -15), head_angle = -8.0, ear = 2.0, front_near = Vector2(12, -30), front_far = Vector2(15, -34),
		front_near_fold = 1.0, front_far_fold = 0.8, back_near = Vector2(-9, 0), back_far = Vector2(-5, 0), tail = 120.0, tail_bend = -12.0, mane_flow = 1.4})
	var paw := pose({front_near = Vector2(15, -35), front_far = Vector2(12, -29), head_angle = -16.0, neck = Vector2(5, -15.5), mane_flow = 0.8, tail_bend = 4.0}, up)
	return [crouch, blend(crouch, up, 0.55), up, paw, up, paw, blend(crouch, up, 0.5), crouch, rest]
