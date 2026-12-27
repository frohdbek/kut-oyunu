extends "res://tools/environment/prop.gd"
## Tamu'nun dibi (OT-166): kara denizin Abra'sı ve alacak terazisi. `kind` türü seçer.
## Abra: Erlik'in denizinde yaşayan, dört ayaklı, çatal kuyruklu, timsaha benzer canavar (Ögel M1, s. 440-441).

const HIDE: Array[Color] = [Color("070b10"), Color("14222a"), Color("27414a"), Color("4c7070")]
const PLATE: Array[Color] = [Color("0c1115"), Color("2a3638"), Color("5b6a62"), Color("9aa48c")]
const BELLY: Array[Color] = [Color("2a2622"), Color("5a5044"), Color("8a7c66"), Color("b8a888")]
const TOOTH: Array[Color] = [Color("5a4a3c"), Color("a08c6c"), Color("dccba2"), Color("fff6da")]
const MAW: Array[Color] = [Color("12020a"), Color("3f0614"), Color("8a1426"), Color("d0403c")]
const IRON: Array[Color] = [Color("0d0d14"), Color("23232e"), Color("41414f"), Color("74748a")]
const WOOD: Array[Color] = [Color("1c1512"), Color("453226"), Color("77593e"), Color("a98359")]
const EYE := Color("ffb347")
const SIZES := {
	abra = [Vector2i(320, 104), Vector2(150, 40)],
	terazi_kefe = [Vector2i(76, 28), Vector2(38, 8)],
	terazi_kol = [Vector2i(260, 40), Vector2(130, 20)],
	terazi_direk = [Vector2i(64, 72), Vector2(32, 40)],
	terazi_yuk = [Vector2i(72, 52), Vector2(36, 48)],
	terazi_kilic = [Vector2i(72, 72), Vector2(36, 68)],
	kefe_tasi = [Vector2i(32, 44), Vector2(16, 4)],
	asili_suret = [Vector2i(40, 60), Vector2(20, 6)],
	suret_yigini = [Vector2i(72, 40), Vector2(36, 37)],
}

var kind := "abra":
	set(value):
		kind = value
		frame_size = SIZES[value][0]
		foot = SIZES[value][1]
		rest = {wave = 0.0, look = 0.0, airborne = true}


func draw(canvas: Canvas, p: Dictionary) -> void:
	call("_" + kind, canvas, p)


func animations() -> Dictionary:
	if kind == "abra":
		var swim := []
		for i in 8:
			swim.append(pose({wave = i / 8.0}))
		return {
			Idle = {fps = 6.0, loop = true, frames = swim},
			Look = {fps = 6.0, loop = false, frames = [pose({look = 0.35}), pose({look = 0.75, wave = 0.12}), pose({look = 1.0, wave = 0.25})]},
		}
	return super()


## Sırtı (0, 0) hizasında düzdür: alp üstünde durur. Başı sağda, kuyruğu solda.
func _abra(canvas: Canvas, p: Dictionary) -> void:
	var beat: float = p.wave * TAU
	for prong: float in [-1.0, 1.0]: # Çatal kuyruk
		var last := Vector2(-66, 14)
		for i in range(1, 9):
			var t := i / 8.0
			var next := Vector2(-66 - t * 74.0, 14 - t * 6.0 + sin(beat - t * 4.0) * 6.0 * t + prong * maxf(t - 0.45, 0.0) * 26.0)
			canvas.capsule(last, next, 13.0 - t * 9.5, 12.0 - t * 10.0, HIDE)
			if prong < 0.0 and i < 7:
				canvas.cloth(PackedVector2Array([next + Vector2(-3, -7 + t * 5), next + Vector2(-5, -15 + t * 8), next + Vector2(4, -8 + t * 5)]), PLATE)
			last = next
	for leg in 2: # Kürek gibi çeken ayaklar
		var hip := Vector2(-44 + leg * 86, 26)
		var stroke := sin(beat + leg * PI)
		var knee := hip + Vector2(-8 + stroke * 9, 13)
		canvas.capsule(hip, knee, 9, 6, HIDE)
		canvas.capsule(knee, knee + Vector2(-9 + stroke * 9, 9), 6, 4, HIDE)
		for toe in 3:
			canvas.capsule(knee + Vector2(-9 + stroke * 9, 9), knee + Vector2(-17 + stroke * 9 + toe * 6, 15), 2.4, 1, TOOTH)
	canvas.merged([[Vector2(-70, 15), Vector2(-30, 17), 12, 17], [Vector2(-30, 17), Vector2(40, 17), 17, 17], [Vector2(40, 17), Vector2(74, 14), 17, 12]], HIDE, HIDE[0])
	for i in 13: # Karnı
		canvas.ellipse(Vector2(-54 + i * 9, 30 - absf(i - 6) * 0.7), Vector2(5.6, 3.4), BELLY)
	for i in 90: # Pullar
		var at := Vector2(-66 + noise(i, 1.0) * 134.0, 6 + noise(i, 2.0) * 20.0)
		canvas.line(at, at + Vector2(2, 1), HIDE[3 if i % 4 == 0 else 1], true)
	for i in 9: # Sırtın yassı levhaları: üstüne basılır
		var x := -60.0 + i * 15.0
		canvas.cloth(PackedVector2Array([Vector2(x - 8, 5), Vector2(x - 6, 0), Vector2(x + 6, 0), Vector2(x + 8, 5), Vector2(x + 3, 9), Vector2(x - 3, 9)]), PLATE)
		canvas.line(Vector2(x - 5, 0), Vector2(x + 5, 0), PLATE[3], true)
		if i % 3 == 1:
			canvas.line(Vector2(x - 4, 2), Vector2(x - 1, 5), LICHEN[3], true)
			canvas.line(Vector2(x - 2, 1), Vector2(x + 2, 1), LICHEN[2], true)
	# Eski binicilerden kalanlar: saplı mızrak, bağlı bezler
	canvas.capsule(Vector2(-57, 5), Vector2(-74, -29), 1.3, 1.1, WOOD)
	canvas.line(Vector2(-69, -18), Vector2(-77, -13), RED[3])
	canvas.line(Vector2(-69, -17), Vector2(-76, -9), RED[2])
	canvas.line(Vector2(-72, -24), Vector2(-79, -21), RED[3])
	_abra_head(canvas, p)
	canvas.outline()


func _abra_head(canvas: Canvas, p: Dictionary) -> void:
	var beat: float = p.wave * TAU
	var lift: float = sin(beat) * 1.5 - p.look * 13.0
	var neck := Vector2(76, 13)
	var skull := Vector2(97 - p.look * 9.0, 9 + lift)
	var muzzle := skull + Vector2(44 - p.look * 21.0, 4)
	canvas.capsule(neck, skull, 13, 12, HIDE)
	canvas.capsule(skull + Vector2(4, 8), muzzle + Vector2(-3, 8), 6, 3.6, HIDE) # Alt çene
	canvas.capsule(skull + Vector2(8, 5), muzzle + Vector2(-2, 4), 3, 2, MAW)
	canvas.merged([[skull, skull + Vector2(14, 0), 11, 8], [skull + Vector2(14, 0), muzzle, 8, 5]], HIDE, HIDE[0])
	for i in 8:
		var x := lerpf(skull.x + 14, muzzle.x + 2, i / 7.0)
		canvas.line(Vector2(x, muzzle.y + 3), Vector2(x, muzzle.y + 6 + i % 2), TOOTH[3])
		if i % 2:
			canvas.line(Vector2(x + 2, muzzle.y + 7), Vector2(x + 2, muzzle.y + 4), TOOTH[2])
	canvas.ellipse(muzzle + Vector2(1, -4), Vector2(3.4, 2.4), PLATE)
	for i in 4: # Ense levhaları
		var at := skull + Vector2(-16 + i * 7, -8 - i * 0.8)
		canvas.cloth(PackedVector2Array([at + Vector2(-4, 4), at + Vector2(-6, -6), at + Vector2(4, 2)]), PLATE)
	canvas.ellipse(skull + Vector2(9, -6), Vector2(6, 5), PLATE)
	canvas.ellipse(skull + Vector2(11, -6), Vector2(3.6, 3.0), [EMBER[0], EMBER[1], EMBER[2], EMBER[3]])
	for y in range(-2, 3):
		canvas.dot(skull + Vector2(11 - p.look * 2.0, -6 + y), Color("180606"))
	canvas.dot(skull + Vector2(13, -8), WHITE_HOT)


## Kefe: dövme demir tabak, kenarında çentikler.
func _terazi_kefe(canvas: Canvas, _p: Dictionary) -> void:
	canvas.cloth(PackedVector2Array([Vector2(-32, 1), Vector2(32, 1), Vector2(25, 9), Vector2(13, 13), Vector2(-13, 13), Vector2(-25, 9)]), IRON)
	canvas.capsule(Vector2(-32, 1), Vector2(32, 1), 1.8, 1.8, BRASS)
	for i in 14:
		canvas.line(Vector2(-27 + i * 4, 4), Vector2(-27 + i * 4, 6 + i % 2), BRASS[2 if i % 5 else 3], true)
	for side: float in [-1.0, 1.0]:
		canvas.ellipse(Vector2(side * 32, -1), Vector2(2.6, 2.6), BRASS)
	canvas.outline()


## Terazinin kolu: iki ucu kurt değil, koçbaşı; ortası kalın.
func _terazi_kol(canvas: Canvas, _p: Dictionary) -> void:
	canvas.merged([[Vector2(-112, 0), Vector2(0, -2), 3.4, 7.5], [Vector2(0, -2), Vector2(112, 0), 7.5, 3.4]], IRON, IRON[0])
	for i in 26: # Kolda sayılan borçlar
		var x := -100.0 + i * 8.0
		canvas.line(Vector2(x, -2), Vector2(x, 2), BRASS[3 if i % 5 == 0 else 1], true)
	for side: float in [-1.0, 1.0]:
		canvas.ellipse(Vector2(side * 114, 0), Vector2(6, 5), BRASS)
		for i in 12: # Boynuz
			var turn := i / 11.0 * 5.0
			canvas.ellipse(Vector2(side * (116 + cos(turn) * (8 - i * 0.4)), -7 - sin(turn) * (7 - i * 0.4)), Vector2(1.8, 1.8), TOOTH)
	canvas.ellipse(Vector2(0, -2), Vector2(9, 9), BRASS)
	canvas.outline()


## Kolun asıldığı baş: demirden bir yüz, ağzında halka.
func _terazi_direk(canvas: Canvas, _p: Dictionary) -> void:
	canvas.capsule(Vector2(0, -38), Vector2(0, -20), 5, 8, IRON)
	canvas.ellipse(Vector2(0, -8), Vector2(17, 18), IRON)
	for side: float in [-1.0, 1.0]:
		canvas.capsule(Vector2(side * 12, -20), Vector2(side * 24, -31), 4, 1.4, TOOTH)
		canvas.cloth(PackedVector2Array([Vector2(side * 3, -11), Vector2(side * 12, -15), Vector2(side * 11, -8), Vector2(side * 4, -7)]), CHAR)
		canvas.dot(Vector2(side * 8, -10), EYE)
		canvas.dot(Vector2(side * 7, -10), EMBER[2])
	canvas.capsule(Vector2(0, -8), Vector2(0, -1), 1.8, 3.4, IRON)
	canvas.cloth(PackedVector2Array([Vector2(-9, 3), Vector2(9, 3), Vector2(6, 9), Vector2(-6, 9)]), CHAR)
	for i in 5:
		canvas.line(Vector2(-7 + i * 3.5, 3), Vector2(-7 + i * 3.5, 6), TOOTH[2])
	canvas.capsule(Vector2(-10, 13), Vector2(-3, 28), 3, 1, IRON) # Çatal sakal
	canvas.capsule(Vector2(10, 13), Vector2(3, 28), 3, 1, IRON)
	canvas.outline()


## Karşı kefenin yükü: boyun damgalı taşları.
func _terazi_yuk(canvas: Canvas, _p: Dictionary) -> void:
	for stone: Array in [[-20, 9, 26, 0.1], [18, 10, 30, -0.08], [-5, 11, 38, 0.02], [8, 8, 20, 0.12]]:
		var x: float = stone[0]
		var w: float = stone[1]
		var h: float = stone[2]
		canvas.cloth(PackedVector2Array([Vector2(x - w, 0), Vector2(x - w * 0.8 + h * stone[3], -h * 0.8), Vector2(x + h * stone[3], -h), Vector2(x + w * 0.8 + h * stone[3], -h * 0.75), Vector2(x + w, 0)]), STONE, 1)
		for i in 9:
			var turn := i / 8.0 * PI
			canvas.dot(Vector2(x + h * stone[3] * 0.6 + cos(turn) * 4, -h * 0.55 - sin(turn) * 3), RED[3], true)
		canvas.line(Vector2(x + h * stone[3] * 0.6, -h * 0.55), Vector2(x + h * stone[3] * 0.5, -h * 0.3), RED[3], true)
	canvas.outline()


## Hanın kılıcı, kefenin ortasında dikili.
func _terazi_kilic(canvas: Canvas, _p: Dictionary) -> void:
	canvas.ellipse(Vector2(0, -3), Vector2(20, 5), STONE)
	canvas.capsule(Vector2(0, -4), Vector2(2, -46), 2.2, 2.6, METAL)
	canvas.line(Vector2(1, -8), Vector2(3, -44), METAL[3], true)
	canvas.capsule(Vector2(-7, -46), Vector2(11, -47), 1.8, 1.8, BRASS)
	canvas.capsule(Vector2(2, -48), Vector2(3, -58), 1.8, 1.6, RED)
	canvas.ellipse(Vector2(3, -61), Vector2(3, 3), BRASS)
	for i in 3:
		canvas.line(Vector2(4, -52), Vector2(9 + i * 2, -42 + i), RED[3 - i % 2])
	canvas.outline()


## Kefenin altına zincirle asılmış, damgalı taş.
func _kefe_tasi(canvas: Canvas, _p: Dictionary) -> void:
	for i in 5:
		canvas.line(Vector2(-1 + i % 2, i * 3), Vector2(1 - i % 2, i * 3 + 2), IRON[3 if i % 2 else 2])
	canvas.cloth(PackedVector2Array([Vector2(-5, 14), Vector2(5, 13), Vector2(11, 22), Vector2(9, 34), Vector2(-8, 36), Vector2(-11, 24)]), STONE, 1)
	for i in 9:
		var turn := i / 8.0 * PI
		canvas.dot(Vector2(cos(turn) * 4, 24 - sin(turn) * 3), RED[3], true)
	canvas.line(Vector2(0, 24), Vector2(0, 30), RED[3], true)
	canvas.outline()


## Zincire asılı kalmış büyük suret: keçeye sarılı, yüzü oyulmuş, saçı gerçek örgü.
func _asili_suret(canvas: Canvas, _p: Dictionary) -> void:
	for i in 3:
		canvas.line(Vector2(-1 + i % 2, i * 3 - 5), Vector2(1 - i % 2, i * 3 - 3), IRON[3 if i % 2 else 2])
	for side: float in [-1.0, 1.0]:
		canvas.capsule(Vector2(side * 4, 34), Vector2(side * 5, 47), 3.4, 2.4, WOOD)
		canvas.capsule(Vector2(side * 7, 21), Vector2(side * 11, 33), 2.6, 1.8, WOOD)
	canvas.cloth(PackedVector2Array([Vector2(-8, 18), Vector2(8, 18), Vector2(10, 38), Vector2(3, 41), Vector2(-9, 39)]), BELLY, 1)
	for i in 3:
		canvas.line(Vector2(-8, 24 + i * 5), Vector2(9, 22 + i * 5), RED[3 if i == 1 else 2], true)
	canvas.ellipse(Vector2(0, 11), Vector2(7, 8), WOOD)
	canvas.line(Vector2(-4, 10), Vector2(-2, 11), WOOD[0], true)
	canvas.line(Vector2(2, 11), Vector2(4, 10), WOOD[0], true)
	canvas.line(Vector2(-2, 15), Vector2(2, 15), WOOD[0], true)
	for side: float in [-1.0, 1.0]:
		canvas.capsule(Vector2(side * 7, 8), Vector2(side * 9, 25), 1.9, 1.2, HIDE)
	canvas.outline()


## Hanın yolladığı suretler: her can için bir tahta adamcık.
func _suret_yigini(canvas: Canvas, _p: Dictionary) -> void:
	for i in 15:
		var x := -27.0 + noise(i, 1.0) * 54.0
		var y := -2.0 - noise(i, 2.0) * 16.0 * (1.0 - absf(x) / 32.0)
		var lean := (noise(i, 3.0) - 0.5) * 2.6
		var top := Vector2(x + sin(lean) * 11.0, y - absf(cos(lean)) * 11.0)
		canvas.capsule(Vector2(x, y), top, 3.0, 2.2, WOOD)
		canvas.ellipse(top + Vector2(sin(lean) * 3.0, -2), Vector2(3, 3), WOOD)
		canvas.dot(top + Vector2(-1, -2), WOOD[0])
		canvas.dot(top + Vector2(1, -2), WOOD[0])
		canvas.line(Vector2(x - 2, y - 4), Vector2(x + 2, y - 5), RED[3 if i % 3 else 2], true)
	canvas.outline()
