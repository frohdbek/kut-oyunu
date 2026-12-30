extends "res://tools/sprites/rig.gd"
## Alp'in duruşları ve elindekiler (kılıç, kalkan, tulum, davul). Gövdesi, saçı ve zırhı: alp_govde.gd.

const FIRE: Array[Color] = [Color("5e1512"), Color("d4581c"), Color("f59a2e"), Color("ffe08a")]
const STOOP := 7.0 ## Bütün pozlara eklenen kamburluk, derece


## Pozun kambur hali: avına eğilmiş gövde. Dönen karelerde (takla, serilme) poz olduğu gibi kalır.
func stance(p: Dictionary) -> Dictionary:
	var stoop := STOOP * clampf(1.0 - p.lean / 24.0, 0.0, 1.0) # Zaten öne atılmış gövde daha eğilmez
	return p if p.has("spin") else pose({lean = p.lean + stoop, hip = p.hip + Vector2(0, 0.8)}, p)


func finish(canvas: Canvas, p: Dictionary) -> void:
	if p.has("dropped"):
		_blade(canvas, p.dropped, 88.0)


## Kumaşın ucunda dolaşan dalga; kumaş ne kadar savruluyorsa o kadar büyür.
func _hem_wave(p: Dictionary, along: float) -> float:
	return sin((p.get("flutter", 0.0) - along) * TAU) * (0.5 + absf(p.sway) * 0.3)


## Pençe izli demir kalkan
func _shield(canvas: Canvas, at: Vector2, width: float) -> void:
	canvas.ellipse(at, Vector2(width, 8.8), Palette.IRON)
	canvas.ellipse(at + Vector2(0.4, 0), Vector2(width - 1.1, 7.2), Palette.DUST)
	canvas.ellipse(at + Vector2(0.6, 0), Vector2(maxf(width * 0.4, 1.2), 2.4), Palette.IRON)
	for k in 3:
		canvas.line(at + Vector2(-1.5 + k * 1.4, -5.5), at + Vector2(-0.5 + k * 1.4, -1.5), Palette.OUTLINE, true)


## Kılıç hafif geriye eğridir; ağzı açık ve çentikli, sırtı koyu.
func _blade(canvas: Canvas, hand: Vector2, angle: float) -> void:
	var direction := blade_direction(angle)
	var side := direction.rotated(PI * 0.5)
	for i in range(0, 89):
		var t := i / 88.0
		var at := hand + direction * lerpf(2.0, 24.0, t) - side * (t * t * 3.2)
		canvas.dot(at, Palette.STEEL[1])
		if t < 0.93:
			canvas.dot(at + side * 0.9, Palette.STEEL[2 if t < 0.55 else 3])
	for i: float in [9.0, 14.0, 15.0, 19.0]:
		canvas.dot(hand + direction * i + side * 0.6, Palette.STEEL[0], true)
	canvas.line(hand - direction * 3.5, hand + direction * 1.0, Palette.WRAP[1])
	canvas.line(hand + direction * 2.0 - side * 2.4, hand + direction * 2.0 + side * 2.4, Palette.GOLD[2])
	canvas.dot(hand - direction * 4.0, Palette.GOLD[3])


func _flask(canvas: Canvas, hand: Vector2, angle: float) -> void:
	var direction := blade_direction(angle)
	canvas.capsule(hand + direction * 1.0, hand - direction * 3.5, 2.2, 3.4, Palette.BONE)
	canvas.line(hand + direction * 2.5, hand + direction * 5.0, Palette.LEATHER[3])


## Kam davulu: tek yüzlü, kasnağı yuvarlak; kenarında çıngıraklar.
func _drum(canvas: Canvas, at: Vector2) -> void:
	canvas.ellipse(at + Vector2(1, 0), Vector2(4.2, 8.0), Palette.LEATHER)
	canvas.ellipse(at + Vector2(1.6, 0), Vector2(3.0, 6.6), Palette.BONE)
	canvas.line(at + Vector2(1.6, -5), at + Vector2(1.6, 5), Palette.CRIMSON[2], true)
	canvas.line(at + Vector2(0, 0), at + Vector2(3, 0), Palette.CRIMSON[2], true)
	for y: float in [-6.0, 0.0, 6.0]:
		canvas.dot(at + Vector2(-2.6, y), Palette.GOLD[3], true)


## Davul tokmağı: kısa, ucu keçe sarılı.
func _stick(canvas: Canvas, hand: Vector2, angle: float, burning := false) -> void:
	var direction := blade_direction(angle)
	canvas.line(hand - direction * 2.0, hand + direction * 7.0, Palette.BARK[2])
	canvas.capsule(hand + direction * 7.0, hand + direction * 8.5, 1.5, 1.5, Palette.FUR)
	if burning: # Alazlamanın yağlı paçavrası
		for i in 5:
			var at := hand + direction * 8.0 + Vector2(0, -i * 1.7)
			canvas.ellipse(at, Vector2(2.6 - i * 0.45, 1.6), FIRE)


## Yürüyüş: topuk önce basar, ayak yere oturur, parmak ucundan itilir. Gövde ağır salınır, baş ve kılıç sabit kalır.
func _stroll(base: Dictionary, count: int, stride: float, lift: float, arm_swing: float) -> Array:
	var frames := []
	for i in count:
		var phase := float(i) / count
		var near := _stroll_foot(phase, stride, lift)
		var far := _stroll_foot(fposmod(phase + 0.5, 1.0), stride, lift)
		var swing := cos(phase * TAU)
		var sink := cos(phase * TAU * 2.0) # Ayaklar açıkken gövde iner
		frames.append(pose({
			near_foot = Vector2(near.x, near.y), near_toe = near.z, far_foot = Vector2(far.x, far.y), far_toe = far.z,
			hip = base.hip + Vector2(0, 0.7 * sink), lean = base.lean + sink * 1.2, head = -sink * 1.2,
			hand = base.hand + Vector2(-swing * arm_swing, -absf(swing) * 0.5), far_hand = base.far_hand + Vector2(swing * arm_swing, -absf(swing) * 0.5),
			blade = base.blade + swing * 3.0, sway = base.sway + sin(phase * TAU * 2.0) * 0.7,
		}, base))
	return frames


func _stroll_foot(phase: float, stride: float, lift: float) -> Vector3:
	if phase < 0.5: # Yerde: hız sabittir, ayak kaymaz
		var ground := phase / 0.5
		return Vector3(lerpf(stride, -stride, ground), 0.0, lerpf(-16.0, 0.0, minf(ground / 0.2, 1.0)) + 34.0 * smoothstep(0.55, 1.0, ground))
	var air := (phase - 0.5) / 0.5
	return Vector3(lerpf(-stride, stride, smoothstep(0.0, 1.0, air)), -sin(air * PI) * lift, lerpf(38.0, -16.0, smoothstep(0.1, 0.9, air)))


func animations() -> Dictionary:
	var stand := rest
	var ready := pose({hip = Vector2(0, -18.5), lean = 8.0, near_foot = Vector2(-8, 0), far_foot = Vector2(7, 0)})
	return {
		Idle = {fps = 5.0, loop = true, frames = _idle(stand)},
		Run = {fps = 14.8, loop = true, frames = _stroll(
				pose({hip = Vector2(0, -20.2), lean = 7.0, hand = Vector2(-1, 11), far_hand = Vector2(3, 10), blade = 122.0, sway = 1.6}), 8, 13.5, 5.0, 3.2)},
		Sprint = {fps = 18.0, loop = true, frames = gait(
				pose({hip = Vector2(0, -18.5), lean = 24.0, head = -6.0, hand = Vector2(-5, 9), far_hand = Vector2(2, 9), blade = 250.0, sway = 4.5}),
				8, 12.5, 9.0, 0.36, 1.2, 6.0)},
		Jump = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(0, -20.5), lean = 6.0, near_foot = Vector2(-7, -1), near_toe = 45.0, far_foot = Vector2(6, -7), hand = Vector2(-4, 10), far_hand = Vector2(7, 4), blade = 140.0, sway = -1.0}),
			pose({hip = Vector2(0, -21.5), lean = 8.0, near_foot = Vector2(-6, -4), near_toe = 40.0, far_foot = Vector2(6, -9), hand = Vector2(-5, 9), far_hand = Vector2(8, 3), blade = 145.0, sway = -0.5}),
		]},
		Fall = {fps = 8.0, loop = true, frames = [
			pose({hip = Vector2(0, -21.0), lean = 4.0, near_foot = Vector2(-6, -6), near_toe = 25.0, far_foot = Vector2(6, -3), far_toe = 10.0, hand = Vector2(-9, 3), far_hand = Vector2(9, 1), blade = -62.0, sway = 2.5}),
			pose({hip = Vector2(0, -21.0), lean = 4.0, near_foot = Vector2(-6, -7), near_toe = 25.0, far_foot = Vector2(6, -3), far_toe = 10.0, hand = Vector2(-9, 2), far_hand = Vector2(9, 0), blade = -56.0, sway = 3.5}),
		]},
		Roll = {fps = 18.0, loop = false, frames = _roll()},
		light_1_windup = {fps = 10.0, loop = false, frames = _windup_1(ready)},
		light_1_active = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(2, -18), lean = 14.0, far_foot = Vector2(12, 0), hand = Vector2(12, -2), far_hand = Vector2(-1, 8), blade = 70.0, sway = 3.0}, ready),
			pose({hip = Vector2(3, -17.5), lean = 18.0, far_foot = Vector2(13, 0), hand = Vector2(12, 6), far_hand = Vector2(-3, 7), blade = 112.0, sway = 3.5}, ready),
		]},
		light_1_recovery = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(3, -17.5), lean = 18.0, far_foot = Vector2(13, 0), hand = Vector2(8, 10), far_hand = Vector2(-2, 8), blade = 138.0, sway = 1.5}, ready),
			pose({hip = Vector2(2, -18), lean = 13.0, far_foot = Vector2(11, 0), hand = Vector2(6, 11), far_hand = Vector2(1, 10), blade = 138.0}, ready),
			pose({hip = Vector2(1, -19), lean = 8.0, far_foot = Vector2(7, 0), hand = Vector2(5, 11), far_hand = Vector2(3, 11), blade = 128.0}, ready),
		]},
		light_2_windup = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(1, -18), lean = 14.0, far_foot = Vector2(10, 0), hand = Vector2(2, 12), blade = 170.0, far_hand = Vector2(4, 9)}, ready),
			pose({hip = Vector2(0, -17.5), lean = 10.0, far_foot = Vector2(9, 0), hand = Vector2(-6, 11), blade = 215.0, far_hand = Vector2(7, 7)}, ready),
			pose({hip = Vector2(-1, -17.5), lean = 8.0, far_foot = Vector2(9, 0), hand = Vector2(-9, 9), blade = 235.0, far_hand = Vector2(8, 6)}, ready),
		]},
		light_2_active = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(3, -18), lean = 14.0, far_foot = Vector2(13, 0), hand = Vector2(11, 6), blade = 110.0, far_hand = Vector2(-2, 8), sway = 3.0}, ready),
			pose({hip = Vector2(4, -18.5), lean = 10.0, far_foot = Vector2(14, 0), hand = Vector2(11, -6), blade = 45.0, far_hand = Vector2(-5, 7), sway = 3.5}, ready),
		]},
		light_2_recovery = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(4, -18.5), lean = 6.0, far_foot = Vector2(14, 0), hand = Vector2(6, -10), blade = 5.0, far_hand = Vector2(-4, 8), sway = 1.5}, ready),
			pose({hip = Vector2(3, -18.5), lean = 6.0, far_foot = Vector2(11, 0), hand = Vector2(9, 1), blade = 55.0, far_hand = Vector2(0, 10)}, ready),
			pose({hip = Vector2(1, -19), lean = 6.0, far_foot = Vector2(7, 0), hand = Vector2(6, 9), blade = 105.0, far_hand = Vector2(3, 11)}, ready),
		]},
		light_3_windup = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(1, -18), lean = 4.0, far_foot = Vector2(10, 0), hand = Vector2(2, -8), blade = -10.0, far_hand = Vector2(8, 4)}, ready),
			pose({hip = Vector2(-2, -16.5), lean = -10.0, hand = Vector2(-9, -5), blade = -80.0, far_hand = Vector2(10, 1), sway = -2.0}, ready),
			pose({hip = Vector2(-4, -15.5), lean = -14.0, hand = Vector2(-11, 0), blade = -105.0, far_hand = Vector2(11, 0), sway = -3.0}, ready),
		]},
		light_3_active = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(3, -16), lean = 20.0, far_foot = Vector2(15, 0), near_foot = Vector2(-12, 0), hand = Vector2(13, -3), blade = 60.0, far_hand = Vector2(-6, 6), sway = 5.0}, ready),
			pose({hip = Vector2(4, -14.5), lean = 26.0, head = -10.0, far_foot = Vector2(16, 0), near_foot = Vector2(-12, 0), hand = Vector2(13, 4), blade = 98.0, far_hand = Vector2(-9, 5), sway = 6.0}, ready),
		]},
		light_3_recovery = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(5, -14), lean = 30.0, head = -10.0, far_foot = Vector2(18, 0), near_foot = Vector2(-11, 0), hand = Vector2(7, 11), blade = 150.0, far_hand = Vector2(-6, 8), sway = 3.0}, ready),
			pose({hip = Vector2(6, -15), lean = 26.0, head = -8.0, far_foot = Vector2(16, 0), hand = Vector2(4, 12), blade = 160.0, far_hand = Vector2(-2, 10)}, ready),
			pose({hip = Vector2(2, -18), lean = 12.0, far_foot = Vector2(9, 0), hand = Vector2(5, 11), blade = 132.0, far_hand = Vector2(3, 11)}, ready),
		]},
		air_windup = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(0, -22), lean = -4.0, near_foot = Vector2(-6, -7), far_foot = Vector2(7, -9), near_toe = 30.0, hand = Vector2(-3, -10), blade = -35.0, far_hand = Vector2(8, 4), sway = 2.0}),
			pose({hip = Vector2(0, -22), lean = -10.0, near_foot = Vector2(-7, -7), far_foot = Vector2(7, -10), near_toe = 30.0, hand = Vector2(-6, -10), blade = -65.0, far_hand = Vector2(9, 2), sway = 3.0}),
		]},
		air_active = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(1, -22), lean = 20.0, near_foot = Vector2(-9, -8), far_foot = Vector2(5, -9), near_toe = 40.0, hand = Vector2(13, 0), blade = 75.0, far_hand = Vector2(-3, 7), sway = 4.0}),
			pose({hip = Vector2(1, -22), lean = 28.0, near_foot = Vector2(-10, -9), far_foot = Vector2(4, -8), near_toe = 40.0, hand = Vector2(10, 9), blade = 130.0, far_hand = Vector2(-5, 6), sway = 5.0}),
		]},
		air_recovery = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(0, -21), lean = 22.0, near_foot = Vector2(-8, -6), far_foot = Vector2(5, -5), near_toe = 30.0, hand = Vector2(4, 12), blade = 165.0, far_hand = Vector2(0, 9), sway = 3.0}),
			pose({hip = Vector2(0, -20), lean = 10.0, near_foot = Vector2(-6, -3), far_foot = Vector2(6, -2), hand = Vector2(3, 12), blade = 145.0, far_hand = Vector2(4, 9), sway = 2.0}),
		]},
		dash_windup = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(1, -17), lean = 26.0, head = -10.0, near_foot = Vector2(-11, 0), far_foot = Vector2(9, 0), hand = Vector2(-9, 8), blade = 245.0, far_hand = Vector2(8, 6), sway = 4.0}),
			pose({hip = Vector2(2, -15.5), lean = 30.0, head = -14.0, near_foot = Vector2(-13, 0), far_foot = Vector2(11, 0), hand = Vector2(-11, 6), blade = 262.0, far_hand = Vector2(9, 5), sway = 5.0}),
		]},
		dash_active = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(5, -14), lean = 30.0, head = -14.0, near_foot = Vector2(-13, 0), far_foot = Vector2(17, 0), hand = Vector2(12, 6), blade = 100.0, far_hand = Vector2(-8, 4), sway = 6.0}),
			pose({hip = Vector2(6, -14.5), lean = 24.0, head = -10.0, near_foot = Vector2(-13, 0), far_foot = Vector2(18, 0), hand = Vector2(12, -4), blade = 48.0, far_hand = Vector2(-9, 4), sway = 6.0}),
		]},
		dash_recovery = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(6, -14.5), lean = 12.0, near_foot = Vector2(-11, 0), far_foot = Vector2(17, 0), hand = Vector2(7, -9), blade = 10.0, far_hand = Vector2(-6, 7), sway = 3.0}),
			pose({hip = Vector2(5, -15.5), lean = 10.0, near_foot = Vector2(-9, 0), far_foot = Vector2(14, 0), hand = Vector2(10, 2), blade = 70.0, far_hand = Vector2(-2, 9)}),
			pose({hip = Vector2(1, -18.5), lean = 8.0, near_foot = Vector2(-7, 0), far_foot = Vector2(8, 0), hand = Vector2(6, 10), blade = 115.0, far_hand = Vector2(3, 11)}),
		]},
		roll_cut_windup = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(0, -12.5), lean = 30.0, near_foot = Vector2(-9, 0), far_foot = Vector2(8, 0), hand = Vector2(-5, 10), blade = 225.0, far_hand = Vector2(7, 7), sway = 2.0}),
		]},
		roll_cut_active = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(3, -14), lean = 20.0, near_foot = Vector2(-10, 0), far_foot = Vector2(12, 0), hand = Vector2(12, 5), blade = 100.0, far_hand = Vector2(-4, 7), sway = 3.0}),
			pose({hip = Vector2(3, -17), lean = 6.0, near_foot = Vector2(-9, 0), far_foot = Vector2(12, 0), hand = Vector2(10, -8), blade = 30.0, far_hand = Vector2(-6, 6), sway = 4.0}),
		]},
		roll_cut_recovery = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(3, -17.5), lean = 4.0, near_foot = Vector2(-8, 0), far_foot = Vector2(11, 0), hand = Vector2(7, -7), blade = 25.0, far_hand = Vector2(-3, 8), sway = 1.5}),
			pose({hip = Vector2(1, -18.5), lean = 6.0, near_foot = Vector2(-7, 0), far_foot = Vector2(8, 0), hand = Vector2(8, 6), blade = 85.0, far_hand = Vector2(2, 10)}),
		]},
		execute_windup = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(0, -18), lean = 4.0, hand = Vector2(2, 4), blade = 60.0, far_hand = Vector2(8, 4)}, ready),
			pose({hip = Vector2(-3, -16), lean = -6.0, hand = Vector2(-8, 2), blade = 82.0, far_hand = Vector2(11, 2), sway = -2.0}, ready),
			pose({hip = Vector2(-5, -15), lean = -8.0, hand = Vector2(-12, 1), blade = 88.0, far_hand = Vector2(12, 1), sway = -3.0}, ready),
		]},
		execute_active = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(4, -14.5), lean = 20.0, head = -8.0, near_foot = Vector2(-13, 0), far_foot = Vector2(15, 0), hand = Vector2(12, 1), blade = 92.0, far_hand = Vector2(-9, 4), sway = 6.0}, ready),
		]},
		execute_recovery = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(4, -14.5), lean = 20.0, head = -8.0, near_foot = Vector2(-13, 0), far_foot = Vector2(15, 0), hand = Vector2(12, 1), blade = 92.0, far_hand = Vector2(-9, 4), sway = 2.0}, ready),
			pose({hip = Vector2(5, -15.5), lean = 10.0, far_foot = Vector2(15, 0), hand = Vector2(2, 5), blade = 88.0, far_hand = Vector2(8, 6)}, ready),
			pose({hip = Vector2(2, -18), lean = 6.0, far_foot = Vector2(9, 0), hand = Vector2(10, 9), blade = 160.0, far_hand = Vector2(3, 11), sway = 2.0}, ready),
		]},
		heavy_windup = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(-1, -18), lean = 2.0, hand = Vector2(6, 2), blade = 60.0, far_hand = Vector2(7, 4)}, ready),
			pose({hip = Vector2(-2, -17.5), lean = -4.0, hand = Vector2(2, -9), blade = 0.0, far_hand = Vector2(5, -5)}, ready),
			pose({hip = Vector2(-3, -17), lean = -9.0, hand = Vector2(-4, -12), blade = -50.0, far_hand = Vector2(2, -9)}, ready),
			pose({hip = Vector2(-4, -16.5), lean = -12.0, hand = Vector2(-6, -11), blade = -75.0, far_hand = Vector2(0, -9)}, ready),
		]},
		heavy_active = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(4, -17), lean = 18.0, far_foot = Vector2(15, 0), hand = Vector2(13, -4), blade = 62.0, far_hand = Vector2(8, 2), sway = 4.0}, ready),
			pose({hip = Vector2(6, -14.5), lean = 32.0, head = -10.0, far_foot = Vector2(17, 0), hand = Vector2(10, 9), blade = 118.0, far_hand = Vector2(5, 10), sway = 5.0}, ready),
		]},
		heavy_recovery = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(6, -14), lean = 34.0, head = -8.0, far_foot = Vector2(17, 0), hand = Vector2(8, 11), blade = 124.0, far_hand = Vector2(4, 11), sway = 2.0}, ready),
			pose({hip = Vector2(6, -14), lean = 33.0, head = -10.0, far_foot = Vector2(17, 0), hand = Vector2(8, 11), blade = 124.0, far_hand = Vector2(4, 11)}, ready),
			pose({hip = Vector2(4, -16), lean = 22.0, head = -6.0, far_foot = Vector2(13, 0), hand = Vector2(6, 11), blade = 130.0, far_hand = Vector2(3, 11)}, ready),
			pose({hip = Vector2(1, -18.5), lean = 10.0, far_foot = Vector2(8, 0), hand = Vector2(5, 11), blade = 125.0, far_hand = Vector2(3, 11)}, ready),
		]},
		Block = {fps = 4.0, loop = true, frames = _block_frames()},
		Block_move = {fps = 8.0, loop = true, frames = _block_walk()},
		Heal = {fps = 7.3, loop = false, frames = _heal()},
		Cast = {fps = 10.0, loop = false, frames = _cast()},
		Cast_davul = {fps = 12.0, loop = false, frames = _cast_drum()},
		Cast_alazlama = {fps = 12.0, loop = false, frames = _cast_fire()},
		Cast_aba_toz = {fps = 10.0, loop = false, frames = _cast_bear()},
		Cast_kut_cekme = {fps = 10.0, loop = false, frames = _cast_draw()},
		Cast_yel_solugu = {fps = 10.0, loop = false, frames = _cast_breath()},
		Cast_bori_cagrisi = {fps = 10.0, loop = false, frames = _cast_howl()},
		Spirit = {fps = 10.0, loop = false, frames = _kneel()},
		Hurt = {fps = 14.0, loop = false, frames = _jolted()},
		Hurt_back = {fps = 14.0, loop = false, frames = _jolted_forward()},
		Hurt_heavy = {fps = 17.0, loop = false, frames = _skidding()},
		Hurt_launch = {fps = 24.0, loop = false, frames = _launched()},
		Rise = {fps = 15.0, loop = false, frames = _rising()},
		Dead = {fps = 9.0, loop = false, frames = _dead()},
		Ride = {fps = 4.0, loop = true, frames = _ride_idle()},
		Ride_move = {fps = 14.0, loop = true, frames = _ride_gallop()},
		ride_windup = {fps = 10.0, loop = false, frames = [
			pose({lean = 2.0, hand = Vector2(-1, -3), blade = -35.0, far_hand = Vector2(9, 5)}, _seat()),
			pose({lean = -4.0, hand = Vector2(-6, -6), blade = -78.0, far_hand = Vector2(9, 4)}, _seat()),
		]},
		ride_active = {fps = 10.0, loop = false, frames = [
			pose({lean = 18.0, hand = Vector2(13, 0), blade = 95.0, far_hand = Vector2(8, 6), sway = 3.0}, _seat()),
			pose({lean = 24.0, head = -8.0, hand = Vector2(10, 11), blade = 150.0, far_hand = Vector2(8, 6), sway = 4.0}, _seat()),
		]},
		ride_recovery = {fps = 10.0, loop = false, frames = [
			pose({lean = 16.0, hand = Vector2(7, 10), blade = 140.0, far_hand = Vector2(8, 6)}, _seat()),
			_seat(),
		]},
	}


# --- Yaralanma ------------------------------------------------------------
# Darbeyi önce göğüs alır; baş bir kare, saç ve kumaş (`sway`, eksisi öne savrulur) iki kare gecikir, sonra geri döner.

## Hafif: ayak yerinde kalır, omuz geri çekilir, baş ardından gelir.
func _jolted() -> Array:
	var struck := pose({hip = Vector2(-2, -18.5), lean = -26.0, head = 26.0, near_foot = Vector2(-7, 0), far_foot = Vector2(6, 0), hand = Vector2(7, 7), far_hand = Vector2(10, 3), blade = 96.0, sway = 1.0, whip = -5.0})
	return [
		struck,
		pose({hip = Vector2(-3, -17.5), lean = -34.0, head = -10.0, hand = Vector2(3, 9), far_hand = Vector2(8, 6), blade = 112.0, sway = -3.0}, struck),
		pose({hip = Vector2(-3, -17), lean = -20.0, head = -30.0, hand = Vector2(1, 11), far_hand = Vector2(5, 9), blade = 128.0, sway = -4.5}, struck),
		pose({hip = Vector2(-1, -18), lean = 8.0, head = 8.0, hand = Vector2(3, 12), far_hand = Vector2(3, 11), blade = 134.0, sway = 2.0}, struck),
		pose({hip = Vector2(0, -19), lean = 5.0, head = 3.0, hand = Vector2(5, 11), blade = 124.0, sway = 0.8}, struck),
	]


## Arkadan hafif: göğüs öne fırlar, baş geride kalır.
func _jolted_forward() -> Array:
	var struck := pose({hip = Vector2(2, -18.5), lean = 16.0, head = -22.0, near_foot = Vector2(-6, 0), far_foot = Vector2(8, 0), hand = Vector2(-5, 9), far_hand = Vector2(-2, 9), blade = 150.0, sway = 2.0, whip = -5.0})
	return [
		struck,
		pose({hip = Vector2(3, -17.5), lean = 28.0, head = 2.0, hand = Vector2(2, 11), far_hand = Vector2(8, 7), blade = 130.0, sway = 5.0}, struck),
		pose({hip = Vector2(3, -17), lean = 26.0, head = 20.0, hand = Vector2(6, 11), far_hand = Vector2(8, 8), blade = 122.0, sway = 1.0}, struck),
		pose({hip = Vector2(1, -18.5), lean = 12.0, head = 6.0, hand = Vector2(5, 11), far_hand = Vector2(5, 10), blade = 124.0, sway = -1.5}, struck),
	]


## Ağır: gövde kırılır, iki ayak yerde sürüklenir, öne kapanıp durur.
func _skidding() -> Array:
	var folded := pose({hip = Vector2(-6, -18), lean = 36.0, head = 26.0, near_foot = Vector2(-5, 0), far_foot = Vector2(7, 0), far_toe = -10.0, hand = Vector2(10, 3), far_hand = Vector2(12, 1), blade = 80.0, sway = -2.0, whip = -6.0})
	return [
		folded,
		pose({hip = Vector2(-7, -16.5), lean = -36.0, head = -6.0, near_foot = Vector2(-12, 0), far_foot = Vector2(9, 0), far_toe = -26.0, hand = Vector2(8, -1), far_hand = Vector2(12, -3), blade = 62.0, sway = -5.0}, folded),
		pose({hip = Vector2(-6, -14.5), lean = -26.0, head = -30.0, near_foot = Vector2(-14, 0), near_toe = 20.0, far_foot = Vector2(10, 0), far_toe = -22.0, hand = Vector2(4, 8), far_hand = Vector2(11, 3), blade = 100.0, sway = -6.0}, folded),
		pose({hip = Vector2(-4, -12.0), lean = 38.0, head = 12.0, near_foot = Vector2(-14, 0), near_toe = 30.0, far_foot = Vector2(9, 0), hand = Vector2(4, 11), far_hand = Vector2(9, 9), blade = 124.0, sway = 1.0}, folded),
		pose({hip = Vector2(-3, -12.5), lean = 42.0, head = 16.0, near_foot = Vector2(-13, 0), near_toe = 24.0, far_foot = Vector2(8, 0), hand = Vector2(4, 12), far_hand = Vector2(8, 10), blade = 128.0, sway = 3.5}, folded),
		pose({hip = Vector2(-1, -16.5), lean = 16.0, head = 4.0, near_foot = Vector2(-9, 0), far_foot = Vector2(7, 0), hand = Vector2(4, 12), far_hand = Vector2(5, 11), blade = 126.0, sway = 1.0}, folded),
	]


## En ağır: karnından katlanıp yerden kopar, sırtüstü çarpar, bacakları savrulur, dizinin üstüne yuvarlanır.
func _launched() -> Array:
	var flying := pose({
		hip = Vector2(-4, -22), lean = 30.0, head = 24.0, near_foot = Vector2(8, -12), far_foot = Vector2(12, -15), near_toe = 20.0, far_toe = 10.0,
		hand = Vector2(12, 4), far_hand = Vector2(13, 1), blade = 70.0, airborne = true, no_shield = true, sway = -3.0, whip = -6.0,
	})
	var down := pose({
		hip = Vector2(-3, -4.5), lean = -98.0, head = -14.0, near_foot = Vector2(13, -9), far_foot = Vector2(15, -14), near_toe = -20.0, far_toe = -20.0,
		hand = Vector2(-7, -5), far_hand = Vector2(8, -8), blade = 262.0, grounded = true, no_shield = true, sway = -6.0, whip = -6.0,
	})
	var frames := [
		flying,
		pose({hip = Vector2(-5, -23), lean = -22.0, head = 10.0, near_foot = Vector2(12, -18), far_foot = Vector2(15, -22), hand = Vector2(11, -6), far_hand = Vector2(12, -8), blade = 40.0, sway = -6.0}, flying),
		pose({hip = Vector2(-5, -18), lean = -66.0, head = 4.0, near_foot = Vector2(13, -21), far_foot = Vector2(15, -26), hand = Vector2(8, -10), far_hand = Vector2(10, -11), blade = 20.0, sway = -6.0}, flying),
		down,
		pose({near_foot = Vector2(8, -19), far_foot = Vector2(11, -22), head = 8.0, hand = Vector2(-9, -2), far_hand = Vector2(2, -11)}, down), # Çarpmanın sekmesi: bacaklar havaya
		pose({hip = Vector2(-4, -5.0), lean = -70.0, head = 26.0, near_foot = Vector2(10, -4), far_foot = Vector2(13, -1), hand = Vector2(-8, 4), far_hand = Vector2(8, 2), blade = 200.0, sway = 1.0}, down),
		pose({hip = Vector2(-4, -6.5), lean = -18.0, head = 22.0, near_foot = Vector2(5, 0), far_foot = Vector2(11, 0), near_toe = 0.0, far_toe = 0.0, hand = Vector2(-6, 10), far_hand = Vector2(8, 5), blade = 142.0, sway = 2.0}, down),
		_crouched(),
	]
	var room := [0, 0, 2, 8, 11, 8, 6, 0] # Yatan bedenin saçı ve silahı karenin arka kenarına sığsın
	for i in frames.size():
		for part: String in ["hip", "near_foot", "far_foot"]:
			frames[i][part] += Vector2(room[i], 0)
	return frames


## Savrulmadan sonra: tek diz yerde, eli dizinde.
func _crouched() -> Dictionary:
	return pose({hip = Vector2(-3, -10.5), lean = 28.0, head = 14.0, near_foot = Vector2(-9, -1), near_toe = 45.0, far_foot = Vector2(7, 0), hand = Vector2(3, 12), far_hand = Vector2(8, 7), blade = 118.0, no_shield = true, grounded = true, sway = 2.5, whip = -6.0})


## Dizden doğrulma; alp o arada yürürse kesilir (kontrol çoktan geri gelmiştir).
func _rising() -> Array:
	var knee := _crouched()
	return [
		knee, pose({hip = Vector2(-3, -11.0), lean = 32.0, head = 20.0, sway = 0.5}, knee),
		pose({hip = Vector2(-2, -13.5), lean = 26.0, head = 8.0, near_foot = Vector2(-10, 0), near_toe = 30.0, hand = Vector2(4, 12), sway = -1.5}, knee),
		pose({hip = Vector2(-1, -17.0), lean = 14.0, head = -2.0, near_foot = Vector2(-7, 0), near_toe = 0.0, far_foot = Vector2(6, 0), hand = Vector2(5, 11), far_hand = Vector2(5, 10), sway = 1.5}, knee),
		pose({hip = Vector2(0, -19.0), lean = 6.0, head = 0.0, near_foot = Vector2(-5, 0), near_toe = 0.0, far_foot = Vector2(5, 0), far_hand = Vector2(4, 11), blade = 120.0, sway = 0.6}, knee),
	]


## Eyerde oturuş: kalça atın sırtında (at.gd SADDLE), ayak üzengide, sol el dizginde.
func _seat() -> Dictionary:
	return pose({
		hip = Vector2(-1, -34.0), lean = 8.0, head = 0.0, near_foot = Vector2(3, -19), far_foot = Vector2(4, -19),
		near_toe = 10.0, far_toe = 10.0, hand = Vector2(7, 8), far_hand = Vector2(9, 6), blade = 120.0, airborne = true,
	})


func _ride_idle() -> Array:
	var seat := _seat()
	var frames := []
	for breath: float in [0.0, 0.5, 1.0, 0.5]:
		frames.append(pose({hip = seat.hip + Vector2(0, breath * 0.5), lean = seat.lean + breath}, seat))
	return frames


## Dörtnalda alp atın adımıyla iner kalkar; kare sayısı atın "Gallop" satırıyla aynıdır.
func _ride_gallop() -> Array:
	var seat := pose({lean = 16.0, head = -4.0, hand = Vector2(9, 6), far_hand = Vector2(10, 5)}, _seat())
	var frames := []
	for i in 8:
		var phase := i / 8.0
		frames.append(pose({
			hip = seat.hip + Vector2(sin(phase * TAU) * 0.6, -absf(sin(phase * TAU)) * 1.5),
			lean = seat.lean + cos(phase * TAU) * 3.0, sway = 2.0 + sin(phase * TAU) * 1.5,
		}, seat))
	return frames


func _idle(stand: Dictionary) -> Array:
	var frames := []
	for breath: float in [0.0, 0.5, 1.0, 0.5]:
		frames.append(pose({
			hip = stand.hip + Vector2(0, breath * 0.6), lean = stand.lean + breath * 1.5,
			hand = stand.hand + Vector2(0, -breath * 0.5), far_hand = stand.far_hand + Vector2(0, -breath * 0.5),
			blade = stand.blade + breath * 2.0, sway = breath * 0.8,
		}, stand))
	return frames


func _windup_1(ready: Dictionary) -> Array:
	return [
		pose({lean = 4.0, hand = Vector2(3, 4), far_hand = Vector2(6, 8), blade = 40.0}, ready),
		pose({hip = Vector2(-1, -18), lean = 0.0, hand = Vector2(-3, -7), far_hand = Vector2(8, 6), blade = -25.0}, ready),
		pose({hip = Vector2(-2, -18), lean = -4.0, hand = Vector2(-6, -8), far_hand = Vector2(9, 5), blade = -60.0}, ready),
	]


func _roll() -> Array:
	var tuck := pose({
		hip = Vector2(-2, -9.5), lean = 62.0, head = 34.0, near_foot = Vector2(3, -2), far_foot = Vector2(5, -3),
		hand = Vector2(-2, 9), far_hand = Vector2(3, 9), no_blade = true, no_shield = true, pivot = Vector2(2, -11), grounded = true,
	})
	var frames := [pose({hip = Vector2(0, -14), lean = 40.0, head = 10.0, near_foot = Vector2(-7, 0), far_foot = Vector2(6, 0), hand = Vector2(4, 11), far_hand = Vector2(7, 10), no_blade = true, no_shield = true, sway = 2.0})]
	for i in 6:
		frames.append(pose({spin = 30.0 + i * 60.0}, tuck))
	frames.append(pose({hip = Vector2(0, -14), lean = 30.0, near_foot = Vector2(-6, 0), far_foot = Vector2(7, 0), hand = Vector2(4, 11), far_hand = Vector2(5, 10), blade = 130.0, sway = 1.0}))
	return frames


func _guard() -> Dictionary:
	return pose({
		hip = Vector2(-1, -17.5), lean = 8.0, head = 2.0, near_foot = Vector2(-8, 0), far_foot = Vector2(6, 0),
		hand = Vector2(-6, 9), far_hand = Vector2(10, 5), blade = 222.0, guard = true, shield_width = 4.6,
	})


func _block_frames() -> Array:
	var guard := _guard()
	return [guard, pose({hip = guard.hip + Vector2(0, 0.6), far_hand = guard.far_hand + Vector2(0, 0.5)}, guard)]


func _block_walk() -> Array:
	var frames := gait(_guard(), 6, 6.0, 3.0, 0.55, 0.5, 0.0)
	return frames


func _heal() -> Array:
	var down := pose({flask = true, hand = Vector2(3, 10), blade = 20.0})
	var drink := pose({flask = true, lean = -6.0, head = -22.0, hand = Vector2(10, -3), blade = -115.0})
	return [
		down, blend(down, drink, 0.5), blend(down, drink, 0.85), drink,
		pose({hip = Vector2(0, -19), hand = Vector2(10, -4)}, drink), drink,
		blend(down, drink, 0.5), down,
	]


## Kam davulu: davul kalkar, tokmak iki kez iner. Büyü dördüncü karede (0.4 sn) çıkar.
func _cast() -> Array:
	var base := {drum = true, stick = true, no_blade = true, no_shield = true, far_hand = Vector2(9, -5), head = -10.0}
	var lifted := pose(base.merged({lean = -4.0, hand = Vector2(-3, -9), blade = -80.0}))
	var struck := pose(base.merged({lean = 6.0, hand = Vector2(6, -3), blade = 20.0, sway = 1.0}))
	var low := pose(base.merged({far_hand = Vector2(6, 2), hand = Vector2(2, 6), blade = 60.0, head = 0.0}))
	return [low, blend(low, lifted, 0.5), lifted, struck, struck, lifted, struck, blend(struck, low, 0.5), low]


## Davul: tokmak geriye kalkar, dördüncü karede deriye iner. Tuş basılıysa ikinci kareden yeniden oynar.
func _cast_drum() -> Array:
	var base := {drum = true, stick = true, no_blade = true, no_shield = true, far_hand = Vector2(10, -6), head = -8.0}
	var lifted := pose(base.merged({lean = -8.0, hand = Vector2(-9, -8), blade = -70.0, far_foot = Vector2(8, 0)}, true))
	var struck := pose(base.merged({hip = Vector2(2, -17.5), lean = 10.0, hand = Vector2(8, -3), blade = 62.0, far_foot = Vector2(11, 0), near_foot = Vector2(-9, 0), sway = 2.0}, true))
	var low := pose(base.merged({far_hand = Vector2(7, 1), hand = Vector2(0, 7), blade = 60.0, head = 0.0}, true))
	return [low, lifted, lifted, struck, struck, blend(struck, lifted, 0.4), low]


## Alazlama: tokmağı yere sürtüp tutuşturur, ateşi çevresinde dolandırır, başının üstüne kaldırır.
func _cast_fire() -> Array:
	var base := {stick = true, fire = true, no_blade = true, no_shield = true, hip = Vector2(0, -14.0), near_foot = Vector2(-10, 0), far_foot = Vector2(11, 0)}
	var scrape := pose(base.merged({lean = 30.0, hand = Vector2(-7, 12), blade = 205.0, far_hand = Vector2(8, 6), fire = false}, true))
	var drag := pose(base.merged({lean = 32.0, hand = Vector2(4, 13), blade = 150.0, far_hand = Vector2(-4, 7), sway = 2.0}, true))
	var sweep := pose(base.merged({hip = Vector2(2, -15.5), lean = 18.0, hand = Vector2(13, 5), blade = 100.0, far_hand = Vector2(-8, 4), sway = 4.0}, true))
	var around := pose(base.merged({hip = Vector2(0, -17.0), lean = -4.0, hand = Vector2(-11, 1), blade = 265.0, far_hand = Vector2(9, 3), sway = -4.0}, true))
	var raised := pose(base.merged({hip = Vector2(0, -19.0), lean = -6.0, head = -14.0, hand = Vector2(2, -13), blade = 5.0, far_hand = Vector2(7, 6), near_foot = Vector2(-7, 0), far_foot = Vector2(7, 0), sway = 2.0}, true))
	return [scrape, drag, sweep, around, sweep, raised, raised, raised, blend(raised, pose({stick = true, no_blade = true, no_shield = true}), 0.5), pose({stick = true, no_blade = true, no_shield = true})]


## Aba Töz: davulu iki eliyle göğsüne basar, başını eğer, sonra omuzlarını gerip doğrulur.
func _cast_bear() -> Array:
	var base := {drum = true, no_blade = true, no_shield = true}
	var offered := pose(base.merged({lean = 0.0, far_hand = Vector2(11, -1), hand = Vector2(9, 1), head = -6.0}, true))
	var pressed := pose(base.merged({hip = Vector2(-1, -16.5), lean = 16.0, head = 16.0, far_hand = Vector2(4, 4), hand = Vector2(6, 5), near_foot = Vector2(-8, 0), far_foot = Vector2(8, 0)}, true))
	var broad := pose(base.merged({hip = Vector2(0, -18.5), lean = -8.0, head = -12.0, far_hand = Vector2(9, 6), hand = Vector2(-9, 8), near_foot = Vector2(-10, 0), far_foot = Vector2(10, 0), sway = 2.0}, true))
	return [offered, blend(offered, pressed, 0.6), pressed, pressed, broad, broad, broad, blend(broad, rest, 0.6)]


## Kut Çekme: boş elini uzatır, yumruğunu kapayıp kendine çeker; son kare tuş bırakılana kadar kalır.
func _cast_draw() -> Array:
	var base := {no_blade = true, no_shield = true, near_foot = Vector2(-10, 0), far_foot = Vector2(9, 0)}
	var gather := pose(base.merged({lean = 4.0, hand = Vector2(-6, 5), far_hand = Vector2(5, 7)}, true))
	var reached := pose(base.merged({hip = Vector2(2, -17.5), lean = 18.0, hand = Vector2(6, 9), far_hand = Vector2(14, -3), head = -6.0, sway = 3.0}, true))
	var held := pose(base.merged({hip = Vector2(-3, -16.0), lean = -10.0, hand = Vector2(-8, 8), far_hand = Vector2(12, -2), head = -4.0, sway = -2.0}, true))
	return [gather, reached, reached, held, blend(held, reached, 0.12), held]


## Yel Soluğu: göğsünü şişirip geri yaslanır, sonra öne eğilip üfler.
func _cast_breath() -> Array:
	var base := {no_blade = true, no_shield = true}
	var fill := pose(base.merged({hip = Vector2(-1, -19.5), lean = -14.0, head = -20.0, hand = Vector2(-8, 6), far_hand = Vector2(-3, 8), sway = -3.0}, true))
	var blow := pose(base.merged({hip = Vector2(2, -16.0), lean = 28.0, head = -22.0, hand = Vector2(8, -4), far_hand = Vector2(10, -2), near_foot = Vector2(-11, 0), far_foot = Vector2(11, 0), sway = 5.0}, true))
	return [blend(rest, fill, 0.5), fill, fill, blend(fill, blow, 0.5), blow, blow, blow, blend(blow, pose(base), 0.5), pose(base)]


## Böri Çağrısı: dizini kırıp başını göğe kaldırır, uzun uzun ulur.
func _cast_howl() -> Array:
	var base := {no_blade = true, no_shield = true, near_foot = Vector2(-9, 0), far_foot = Vector2(8, 0)}
	var crouched := pose(base.merged({hip = Vector2(0, -15.0), lean = 24.0, head = 14.0, hand = Vector2(2, 12), far_hand = Vector2(6, 11)}, true))
	var howl := pose(base.merged({hip = Vector2(0, -18.0), lean = -16.0, head = -46.0, hand = Vector2(-10, 8), far_hand = Vector2(-4, 10), sway = -3.0}, true))
	var sway := pose(base.merged({hip = Vector2(0, -18.0), lean = -18.0, head = -50.0, hand = Vector2(-11, 7), far_hand = Vector2(-5, 9), sway = -4.0}, true))
	return [crouched, crouched, blend(crouched, howl, 0.6), howl, sway, howl, sway, howl, sway, blend(howl, pose(base), 0.6), pose(base)]


## Ruh çıkınca beden kılıcına dayanıp diz çöker.
func _kneel() -> Array:
	var knees := pose({
		hip = Vector2(-2, -11.5), lean = 10.0, head = 26.0, near_foot = Vector2(-11, -1), near_toe = 60.0,
		far_foot = Vector2(5, 0), hand = Vector2(9, 3), far_hand = Vector2(8, 5), no_shield = true, blade = 178.0,
	})
	return [pose({hip = Vector2(-1, -16), lean = -8.0, head = -20.0, far_hand = Vector2(8, 6)}), blend(rest, knees, 0.6), knees]


func _dead() -> Array:
	var knees := pose({
		hip = Vector2(-2, -11.5), lean = 6.0, head = 20.0, near_foot = Vector2(-11, -1), near_toe = 60.0,
		far_foot = Vector2(-8, -1), far_toe = 60.0, hand = Vector2(3, 12), far_hand = Vector2(4, 12), no_blade = true, no_shield = true, dropped = Vector2(8, -1), grounded = true,
	})
	return [
		pose({hip = Vector2(-2, -18), lean = -14.0, head = -14.0, hand = Vector2(7, 8), far_hand = Vector2(8, 5), blade = 100.0, sway = -2.0}),
		pose({hip = Vector2(-1, -15), lean = 4.0, head = 10.0, near_foot = Vector2(-8, 0), far_foot = Vector2(4, 0), hand = Vector2(5, 12), blade = 140.0}),
		knees,
		pose({lean = 34.0, head = 24.0}, knees),
		pose({lean = 64.0, hip = Vector2(-4, -8.5), head = 22.0, hand = Vector2(6, 6), far_hand = Vector2(8, 5)}, knees),
		pose({lean = 84.0, hip = Vector2(-6, -5.0), head = 48.0, near_foot = Vector2(-22, -1), far_foot = Vector2(-20, 0), near_toe = 80.0, far_toe = 80.0, hand = Vector2(9, 3), far_hand = Vector2(10, 2)}, knees),
	]
