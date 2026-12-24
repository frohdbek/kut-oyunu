extends "res://tools/environment/prop.gd"
## Kökün dibinin ve son sahnelerinin çizimleri; `kind` hangisi olduğunu seçer (build_sprites.gd, _variants).
## dugum: kökü çürüten kara düğüm. dev_kok: tavandan inen Bayterek kökü. bos_taht: kök ve taştan taht.
## genc_kayin: kesilenin yerinde büyüyen. filiz: kütükten çıkan sürgün. cocuk: göçen obadan, sırtında boyun damgası.

const Balbal := preload("res://tools/environment/balbal.gd")
const ROT: Array[Color] = [Color("0a070b"), Color("1c1217"), Color("33211f"), Color("51382e")]
const ROOT: Array[Color] = [Color("15100f"), Color("33261f"), Color("594536"), Color("86694f")]
const BIRCH: Array[Color] = [Color("3a363c"), Color("8a8688"), Color("c4bfba"), Color("f0ebdf")]
const LEAF: Array[Color] = [Color("1d3a2a"), Color("356043"), Color("5d9458"), Color("a5cc74")]
const COAT: Array[Color] = [Color("2a1a18"), Color("5a3a2c"), Color("8a6044"), Color("b98a60")]
const SIZES := { ## kare, ayak
	dugum = [Vector2i(112, 72), Vector2(56, 66)], dev_kok = [Vector2i(256, 232), Vector2(128, 228)],
	bos_taht = [Vector2i(112, 112), Vector2(56, 108)], genc_kayin = [Vector2i(112, 132), Vector2(56, 128)],
	filiz = [Vector2i(40, 40), Vector2(20, 36)], cocuk = [Vector2i(48, 48), Vector2(24, 44)],
}

var kind := "dugum":
	set(value):
		kind = value
		frame_size = SIZES[value][0]
		foot = SIZES[value][1]


func _init() -> void:
	super()
	rest = {wave = 0.0, turn = 0}
	kind = "dugum"


func animations() -> Dictionary:
	match kind:
		"dugum":
			return waves(8, 6.0)
		"genc_kayin", "filiz":
			return waves(8, 5.0)
		"cocuk":
			var still := {fps = 2.0, loop = true, frames = [pose({}), pose({wave = 0.5})]}
			return {Idle = still, Turn = {fps = 5.0, loop = false, frames = [pose({}), pose({turn = 1}), pose({turn = 2})]}}
	return super()


func draw(canvas: Canvas, p: Dictionary) -> void:
	match kind:
		"dugum":
			_dugum(canvas, p.wave)
		"dev_kok":
			_dev_kok(canvas)
		"bos_taht":
			_bos_taht(canvas)
		"genc_kayin":
			_genc_kayin(canvas, p.wave)
		"filiz":
			_filiz(canvas, p.wave)
		"cocuk":
			_cocuk(canvas, p.wave, p.turn)


## Birbirine dolanmış çürük kökler; aralarından kor sızar.
func _dugum(canvas: Canvas, wave: float) -> void:
	canvas.ellipse(Vector2(0, -20), Vector2(30, 21), ROT)
	for i in 9: # Yere uzanan kollar
		var side := -1.0 if i % 2 == 0 else 1.0
		var from := Vector2(side * (8 + i * 1.8), -10 - (i * 7) % 18)
		var mid := from + Vector2(side * (10 + i * 1.3), 2)
		canvas.merged([[from, mid, 4.0, 3.0], [mid, Vector2(mid.x + side * 9, -1), 3.0, 1.2]], ROT, ROT[0])
	for i in 7: # Düğümün halkaları
		var turn := i * TAU / 7.0
		var center := Vector2(cos(turn) * 14.0, -22 + sin(turn) * 8.0)
		var last := center + Vector2(9, 0)
		for step in range(1, 9):
			var at := center + Vector2(cos(step * TAU / 8.0) * 9.0, sin(step * TAU / 8.0 + i) * 7.0)
			canvas.capsule(last, at, 2.6, 2.6, ROT)
			last = at
	var heat := 0.5 + 0.5 * sin(wave * TAU)
	for i in 26: # Aralardaki kor
		var turn := i * 2.4
		var at := Vector2(cos(turn) * (4.0 + i * 0.75), -22 + sin(turn) * (3.0 + i * 0.42))
		var tone := 2 if heat > 0.6 and i % 3 != 0 else 1 if heat > 0.25 or i % 2 == 0 else 0
		canvas.line(at, at + Vector2(noise(i, 1.0) * 4.0 - 2.0, 2.0), Palette.EMBER[tone], true)
	canvas.outline()


## Tavandan inen dev kök: aşağı indikçe çürür, uçları düğüme girer.
func _dev_kok(canvas: Canvas) -> void:
	for strand in 11:
		var salt := strand * 3.7
		var top := Vector2((strand - 5) * 17.0, -232)
		var end := Vector2((strand - 5) * 4.6, -26 - noise(strand, 2.0) * 12.0)
		var width := 11.0 - absf(strand - 5) * 0.9
		var last := top
		var parts := []
		for i in range(1, 15):
			var t := i / 14.0
			var at := top.lerp(end, t) + Vector2(sin(t * 5.0 + salt) * 13.0 * sin(t * PI), 0)
			parts.append([last, at, lerpf(width, 3.0, t - 1.0 / 14.0), lerpf(width, 3.0, t)])
			last = at
		var ramp: Array[Color] = []
		for tone in 4:
			ramp.append(ROOT[tone].lerp(ROT[tone], 0.3 + 0.35 * noise(strand, 5.0)))
		canvas.merged(parts, ramp, ramp[0])
	for i in 40: # İnce kılcallar
		var at := Vector2((noise(i, 4.0) - 0.5) * 170.0 * (0.4 + noise(i, 6.0) * 0.6), -230 + noise(i, 8.0) * 150.0)
		canvas.line(at, at + Vector2((noise(i, 9.0) - 0.5) * 16.0, 14 + noise(i, 11.0) * 18.0), ROOT[1 + i % 2])


## Boş taht: kimsenin yapmadığı, taşın ve kökün kendiliğinden biçim aldığı oturak.
func _bos_taht(canvas: Canvas) -> void:
	canvas.cloth(PackedVector2Array([Vector2(-38, 0), Vector2(38, 0), Vector2(33, -10), Vector2(-34, -10)]), STONE)
	canvas.cloth(PackedVector2Array([Vector2(-23, -10), Vector2(24, -10), Vector2(20, -80), Vector2(6, -92), Vector2(-9, -86), Vector2(-21, -72)]), STONE)
	canvas.cloth(PackedVector2Array([Vector2(-15, -32), Vector2(16, -32), Vector2(13, -72), Vector2(2, -80), Vector2(-13, -68)]), CHAR)
	canvas.cloth(PackedVector2Array([Vector2(-27, -31), Vector2(28, -31), Vector2(30, -10), Vector2(-30, -10)]), STONE)
	for side: float in [-1.0, 1.0]:
		canvas.capsule(Vector2(side * 27, -12), Vector2(side * 27, -40), 4.4, 4.0, STONE)
		for strand in 3: # Arkalığı saran kökler
			var last := Vector2(side * (34 - strand * 5), 0)
			var parts := []
			for i in range(1, 8):
				var t := i / 7.0
				var at := Vector2(side * lerpf(34 - strand * 5, 5 + strand * 9, t) + sin(t * 7.0 + strand) * 3.0, -t * (102 - strand * 13))
				parts.append([last, at, 3.0 - t * 1.4, 2.8 - t * 1.6])
				last = at
			canvas.merged(parts, ROOT, ROOT[0])
	canvas.outline()


func _genc_kayin(canvas: Canvas, wave: float) -> void:
	var sway := sin(wave * TAU)
	for side: float in [-1.0, 1.0]:
		canvas.capsule(Vector2(side * 2, -2), Vector2(side * 9, 0), 2.0, 1.0, BIRCH)
	var trunk: Array[Vector2] = [Vector2(0, 0), Vector2(1, -28), Vector2(-1, -56), Vector2(1 + sway * 0.6, -92)]
	for i in 3:
		canvas.capsule(trunk[i], trunk[i + 1], 4.4 - i * 1.1, 3.4 - i * 1.0, BIRCH)
	for mark: Array in [[-3, -9], [0, -17], [-2, -27], [1, -36], [-3, -45], [-1, -57], [0, -68]]:
		canvas.line(Vector2(mark[0], mark[1]), Vector2(mark[0] + 2.6, mark[1] - 0.6), BIRCH[0], true)
	var ends: Array[Vector2] = []
	for i in 9:
		var side := -1.0 if i % 2 == 0 else 1.0
		var from := Vector2(0, -40 - i * 6.2)
		var end := from + Vector2(side * (30 - i * 2.0) + sway, -15 - i * 0.6)
		canvas.capsule(from, end, 1.5, 0.7, BIRCH)
		ends.append(end)
	ends.append(Vector2(1 + sway, -104))
	for i in ends.size(): # Yaprak öbekleri, sarkık uçlu
		for j in 26:
			var turn := j * 2.4 + i
			var reach := sqrt(j / 26.0)
			var at: Vector2 = ends[i] + Vector2(cos(turn) * 15.0 * reach + sway * 0.8, sin(turn) * 10.0 * reach + noise(j, i) * 5.0)
			var tone := clampi(1 + int(noise(j, i + 3.0) * 2.0) + int(sin(turn) < -0.2), 1, 3)
			canvas.ellipse(at, Vector2(1.9, 1.4), [LEAF[0], LEAF[tone - 1], LEAF[tone], LEAF[tone]])
	# Çocuğun bağladığı tek bez
	canvas.cloth(PackedVector2Array([Vector2(4, -33), Vector2(6, -34), Vector2(9 + sway, -25), Vector2(6 + sway, -24)]), RED)


func _filiz(canvas: Canvas, wave: float) -> void:
	var sway := sin(wave * TAU)
	canvas.capsule(Vector2.ZERO, Vector2(1 + sway, -18), 1.2, 0.7, LEAF)
	for i in 6:
		var side := -1.0 if i % 2 == 0 else 1.0
		var at := Vector2(sway * i / 6.0, -5 - i * 2.8)
		canvas.capsule(at, at + Vector2(side * 6, -4), 1.6, 0.8, LEAF)


## Çocuk sırtı dönük durur: kaftanının sırtında boyun koçboynuzu damgası. Turn başını çevirir.
func _cocuk(canvas: Canvas, wave: float, turn: int) -> void:
	var breath := 0.5 if wave > 0.25 else 0.0
	for side: float in [-1.0, 1.0]:
		canvas.capsule(Vector2(side * 3, -7), Vector2(side * 3.4, -1), 2.2, 2.0, Palette.LEATHER)
	canvas.cloth(PackedVector2Array([Vector2(-10, -5), Vector2(10, -5), Vector2(7.5, -24 - breath), Vector2(-7.5, -24 - breath)]), COAT)
	for side: float in [-1.0, 1.0]:
		canvas.capsule(Vector2(side * 7.5, -21 - breath), Vector2(side * 10, -11), 2.4, 1.9, COAT)
		canvas.dot(Vector2(side * 10, -9), Palette.SKIN[2])
	canvas.line(Vector2(-9, -9), Vector2(9, -9), RED[2], true)
	# Boyun damgası
	for stroke: Array in Balbal.tamga_lines():
		canvas.line(Vector2(0, -16 - breath) + stroke[0] * 0.95, Vector2(0, -16 - breath) + stroke[1] * 0.95, Palette.BONE[3], true)
	var head := Vector2(turn * 0.8, -30 - breath)
	canvas.ellipse(head, Vector2(6, 6), Palette.HAIR if turn == 0 else Palette.SKIN)
	if turn > 0: # Yüz yana döner
		canvas.ellipse(head + Vector2(-3.5 + (2 - turn), -1.5), Vector2(4.6, 5.4), Palette.HAIR)
		canvas.capsule(head + Vector2(-4, -4), head + Vector2(3.5, -4.5), 2.0, 1.6, Palette.HAIR)
		canvas.dot(head + Vector2(3 if turn == 1 else 2.5, -0.5), Palette.OUTLINE)
		canvas.dot(head + Vector2(3 if turn == 1 else 2.5, 0.5), Palette.OUTLINE)
	else:
		canvas.capsule(head + Vector2(0, 3), head + Vector2(0, 8), 1.4, 1.0, Palette.HAIR) # Örgü
	canvas.capsule(head + Vector2(-5, -4.5), head + Vector2(5, -4.5), 1.7, 1.7, Palette.FUR)
	canvas.ellipse(head + Vector2(0, -7), Vector2(4.6, 3.0), RED)
	canvas.outline()
