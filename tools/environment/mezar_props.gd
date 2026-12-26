extends "res://tools/environment/prop.gd"
## Mezar Yolu'nun dibi (OT-139): Albastı'nın kendisi değil, ardında bıraktıkları. `kind` türü seçer.
## Tavandan sarkanların (`HANGS`) ayak noktası tepededir.

const HAIR: Array[Color] = [Color("0b0a12"), Color("1d1a28"), Color("322d40"), Color("4d465c")]
const BACK_HAIR: Array[Color] = [Color("0b0a12"), Color("0b0a12"), Color("1d1a28"), Color("1d1a28")]
const BLOOD: Array[Color] = [Color("1d060c"), Color("4a0d16"), Color("7d1720"), Color("b0302e")]
const BONE: Array[Color] = [Color("3a3436"), Color("6f6660"), Color("a79c88"), Color("d9cfb4")]
const LIFE: Array[Color] = [Color("7d1a16"), Color("d2492a"), Color("ffa84a"), Color("ffeeb8")]
const HANGS := ["besik", "demirli_esik", "asili_patik", "asili_tarak", "asili_bilezik"]
const SIZES := {
	besik = [Vector2i(56, 100), Vector2(28, 2)],
	sac_perde = [Vector2i(56, 100), Vector2(28, 98)],
	can_kandili = [Vector2i(32, 48), Vector2(16, 46)],
	can_isik = [Vector2i(28, 32), Vector2(14, 18)],
	tirnak_izi = [Vector2i(56, 48), Vector2(28, 24)],
	demirli_esik = [Vector2i(104, 64), Vector2(52, 2)],
	demir_kapak = [Vector2i(72, 24), Vector2(36, 6)],
	sac_taragi = [Vector2i(104, 56), Vector2(40, 54)],
	esya_yigini = [Vector2i(72, 34), Vector2(36, 32)],
	asili_patik = [Vector2i(24, 64), Vector2(12, 2)],
	asili_tarak = [Vector2i(24, 64), Vector2(12, 2)],
	asili_bilezik = [Vector2i(24, 64), Vector2(12, 2)],
}

var kind := "besik":
	set(value):
		kind = value
		frame_size = SIZES[value][0]
		foot = SIZES[value][1]
		rest = {wave = 0.0, airborne = value in HANGS or value in ["can_isik", "tirnak_izi"]}
		if value == "can_isik":
			glow_colors = [LIFE[2], LIFE[3]]


func animations() -> Dictionary:
	match kind:
		"sac_taragi": return {Idle = {fps = 1.0, loop = true, frames = [pose({})]}, Pulled = {fps = 1.0, loop = true, frames = [pose({wave = 1.0})]}}
		"sac_perde": return waves(6, 5.0)
		"can_isik": return waves(8, 9.0)
	return {Idle = {fps = 1.0, loop = true, frames = [pose({})]}}


func draw(canvas: Canvas, p: Dictionary) -> void:
	call("_" + kind, canvas, p.wave)


## Dört iple asılı ağaç beşik; içinde al kundak bezi, yanında nazar boncuğu. Tabanı üstüne basılacak kadar düzdür.
func _besik(canvas: Canvas, _w: float) -> void:
	for x: float in [-19.0, 19.0]:
		canvas.line(Vector2(x * 0.55, -2), Vector2(x, 70), ROPE[1])
		canvas.line(Vector2(x * 0.55 + 1, -2), Vector2(x + 1, 70), ROPE[2])
		rope_tie(canvas, Vector2(x, 71), 2.0, 4)
	canvas.cloth(PackedVector2Array([Vector2(-24, 74), Vector2(24, 74), Vector2(19, 90), Vector2(-19, 90)]), TIMBER, 4)
	canvas.capsule(Vector2(-25, 74), Vector2(25, 74), 2.0, 2.0, TIMBER)
	canvas.capsule(Vector2(-19, 90), Vector2(19, 90), 1.6, 1.6, TIMBER)
	canvas.cloth(PackedVector2Array([Vector2(-13, 73), Vector2(4, 73), Vector2(9, 80), Vector2(6, 92), Vector2(1, 84), Vector2(-9, 81)]), RED, 3)
	for i in 3: # Kenara oyulmuş koçboynuzu
		canvas.dot(Vector2(-15 + i * 13, 85), TIMBER[3])
		canvas.dot(Vector2(-13 + i * 13, 84), TIMBER[3])
	canvas.line(Vector2(15, 76), Vector2(15, 82), ROPE[3])
	canvas.ellipse(Vector2(15, 84), Vector2(2, 2), Palette.SKY)
	canvas.outline()


## Yeri kaplayan saç: tavandan yere iner, tutamlar ağır ağır kıpırdar.
func _sac_perde(canvas: Canvas, w: float) -> void:
	for row: Array in [[9, 0, 0.9], [8, 1, 1.0], [6, 2, 0.8]]:
		for i: int in row[0]:
			var x: float = -22.0 + i * 44.0 / (row[0] - 1) + (noise(i, row[1] + 3.0) - 0.5) * 5.0
			var parts := []
			var last := Vector2(x, -100)
			var length: float = 92.0 + noise(i, row[1] + 8.0) * 8.0
			for step in 12:
				var t := (step + 1) / 12.0
				var at := Vector2(x + sin(t * 7.0 + i * 1.9 + row[1] - w * TAU) * 3.2 * t * row[2], -100 + length * t)
				parts.append([last, at, 2.6 - t * 1.4, 2.5 - t * 1.6])
				last = at
			canvas.merged(parts, HAIR if row[1] > 0 else BACK_HAIR, HAIR[0])
	for i in 9: # Yerde toplanan uçlar
		canvas.line(Vector2(-25 + i * 6, -1), Vector2(-20 + i * 6 + sin(w * TAU + i) * 2.0, -3), HAIR[1 + i % 3])


## Yassı taş üstünde üç ayaklı tunç çanak; içi boş ve isli.
func _can_kandili(canvas: Canvas, _w: float) -> void:
	canvas.cloth(PackedVector2Array([Vector2(-12, -5), Vector2(12, -6), Vector2(14, 0), Vector2(-14, 0)]), STONE, 1)
	for x: float in [-7.0, 0.0, 7.0]:
		canvas.capsule(Vector2(x, -5), Vector2(x * 0.45, -21), 1.2, 1.2, METAL)
	canvas.cloth(PackedVector2Array([Vector2(-11, -29), Vector2(11, -29), Vector2(6, -21), Vector2(-6, -21)]), BRASS, 1)
	canvas.capsule(Vector2(-12, -29), Vector2(12, -29), 1.5, 1.5, BRASS)
	canvas.line(Vector2(-8, -30), Vector2(8, -30), CHAR[1])
	canvas.line(Vector2(9, -27), Vector2(12, -16), RED[2])
	canvas.line(Vector2(10, -27), Vector2(13, -18), RED[3])
	canvas.outline()


## Çalınmış bir can: avuç içi kadar, yürek gibi atan ışık damlası.
func _can_isik(canvas: Canvas, w: float) -> void:
	var beat := pow(maxf(sin(w * TAU), 0.0), 2.0)
	for i in 5: # Ardında kalan iplikler
		var a := TAU * i / 5.0 + w * TAU / 5.0
		canvas.line(Vector2.from_angle(a) * 7.0, Vector2.from_angle(a + 0.4) * (9.0 + beat * 2.0), LIFE[1])
	canvas.merged([[Vector2(-2, -1), Vector2(-1, 5), 4.4 + beat, 2.4], [Vector2(3, -2), Vector2(1, 5), 3.4 + beat, 2.0]], LIFE, LIFE[0])
	canvas.ellipse(Vector2(-1, 0), Vector2(2.6 + beat, 3.0 + beat), [LIFE[2], LIFE[3], LIFE[3], WHITE_HOT] as Array[Color])
	canvas.line(Vector2(1, -5), Vector2(2, -10 - beat * 2.0), LIFE[2])
	canvas.dot(Vector2(2, -12 - beat * 2.0), LIFE[3])


## Taşa geçmiş beş tırnak: iri bir elin sürttüğü yer.
func _tirnak_izi(canvas: Canvas, _w: float) -> void:
	for i in 5:
		var from := Vector2(-19.0 + i * 9.0, -18.0 + absf(i - 2) * 3.0)
		var length := 32.0 - absf(i - 2.0) * 5.0
		for y in int(length):
			var t := y / length
			var x := from.x + t * 9.0 + sin(t * 4.0 + i) * 1.4
			var half := roundi(1.6 * sin(t * PI))
			for k in range(-half, half + 1):
				canvas.dot(Vector2(x + k, from.y + y), CHAR[0] if k < half else BLOOD[2 if noise(y, i) > 0.45 else 1])
			if half > 0 and noise(y, i + 4.0) > 0.5:
				canvas.dot(Vector2(x + half + 1, from.y + y), STONE[3])


## Kapının üstüne gerilmiş zincir: çekiç, kıskaç, nal, makas ve al bezler. Demirin olduğu yere giremez.
func _demirli_esik(canvas: Canvas, _w: float) -> void:
	var at := func(t: float) -> Vector2: return Vector2(-50 + t * 100, 4 + sin(t * PI) * 13)
	for i in 34: # Zincir
		canvas.ellipse(at.call(i / 33.0), Vector2(1.9, 1.2 if i % 2 else 1.7), METAL)
	for i in 7: # Al bezler
		var top: Vector2 = at.call(0.07 + i * 0.143)
		var drop := 15.0 + noise(i, 2.0) * 14.0
		canvas.cloth(PackedVector2Array([top + Vector2(-2, 0), top + Vector2(3, 0), top + Vector2(4, drop), top + Vector2(0, drop - 3)]), RED, 1)
	var hammer: Vector2 = at.call(0.5)
	canvas.capsule(hammer, hammer + Vector2(0, 25), 1.4, 1.4, TIMBER)
	canvas.cloth(PackedVector2Array([hammer + Vector2(-10, 25), hammer + Vector2(9, 24), hammer + Vector2(10, 34), hammer + Vector2(-10, 34)]), METAL, 1)
	var tongs: Vector2 = at.call(0.27)
	for x: float in [-1.0, 1.0]:
		canvas.capsule(tongs + Vector2(x * 3, 0), tongs + Vector2(-x * 3, 19), 1.1, 1.1, METAL)
		canvas.capsule(tongs + Vector2(-x * 3, 19), tongs + Vector2(-x, 27), 1.1, 0.9, METAL)
	var shoe: Vector2 = at.call(0.74) + Vector2(0, 11)
	for i in 14:
		canvas.ellipse(shoe + Vector2.from_angle(-PI * 1.25 + PI * 1.5 * i / 13.0) * Vector2(7, 8), Vector2(1.8, 1.8), METAL)
	canvas.outline()


## Kuyunun ağzındaki dövme demir kapak: perçinli kuşaklar, ortada halka.
func _demir_kapak(canvas: Canvas, _w: float) -> void:
	canvas.cloth(PackedVector2Array([Vector2(-32, 0), Vector2(32, 0), Vector2(31, 9), Vector2(-31, 9)]), METAL, 2)
	for x: float in [-27.0, -13.0, 13.0, 27.0]:
		canvas.cloth(PackedVector2Array([Vector2(x - 3, 0), Vector2(x + 3, 0), Vector2(x + 3, 10), Vector2(x - 3, 10)]), METAL, 1)
		for y: float in [3.0, 7.0]:
			canvas.dot(Vector2(x, y), METAL[3])
	for i in 12:
		canvas.ellipse(Vector2(0, 9) + Vector2.from_angle(TAU * i / 12.0) * Vector2(5, 4), Vector2(1.2, 1.2), METAL)
	canvas.outline()


## Yere saplı, alp boyunda kemik tarak; dişlerine saç dolanmış. Çekilince yana yatar, saçsız kalır.
func _sac_taragi(canvas: Canvas, w: float) -> void:
	var lean := w * 1.15
	var at := func(x: float, y: float) -> Vector2: return Vector2(x, y).rotated(lean) + Vector2(w * -8.0, w * -4.0)
	canvas.ellipse(Vector2(0, 1), Vector2(15, 3), FELT)
	for i in 7: # Dişler yere saplı
		var x := -10.5 + i * 3.5
		canvas.capsule(at.call(x, -27), at.call(x * 0.94, -2.0 - noise(i, 5.0) * 5.0), 1.3, 0.8, BONE)
	canvas.cloth(PackedVector2Array([at.call(-14, -28), at.call(14, -28), at.call(13, -40), at.call(5, -46), at.call(-5, -46), at.call(-13, -40)]), BONE, 2)
	for side: float in [-1.0, 1.0]: # Koçboynuzu oyma
		for i in 7:
			canvas.dot(at.call(side * (3.0 + sin(i * 0.8) * 4.0), -42.0 + i * 1.6), BONE[0])
	canvas.dot(at.call(0, -36), RED[2])
	canvas.dot(at.call(0, -35), RED[1])
	if w < 0.5:
		for i in 9:
			canvas.capsule(Vector2(-11 + i * 2.7, -21 - i % 3 * 3), Vector2(-9 + i * 2.7, -6 + i % 2 * 3), 1.6, 1.0, HAIR)
	canvas.outline()


## Çaldığı canlardan kalanlar: kundak, küçük çizmeler, tarak, boncuk dizisi, tahta at.
func _esya_yigini(canvas: Canvas, _w: float) -> void:
	canvas.cloth(PackedVector2Array([Vector2(-31, 0), Vector2(-25, -9), Vector2(-8, -14), Vector2(12, -12), Vector2(28, -6), Vector2(33, 0)]), FELT, 5)
	canvas.cloth(PackedVector2Array([Vector2(-20, -8), Vector2(-9, -19), Vector2(1, -16), Vector2(3, -7), Vector2(-8, -3)]), RED, 3)
	_boot(canvas, Vector2(13, -8), 1.0)
	_boot(canvas, Vector2(21, -4), 1.0)
	canvas.merged([[Vector2(-2, -20), Vector2(9, -19), 2.6, 2.2], [Vector2(9, -19), Vector2(12, -26), 1.8, 1.8]], TIMBER, TIMBER[0]) # Tahta at
	for x: float in [-2.0, 8.0]:
		canvas.line(Vector2(x, -18), Vector2(x, -13), TIMBER[2])
	_comb(canvas, Vector2(-26, -7))
	for i in 9:
		canvas.dot(Vector2(-4 + i * 2, -4 + roundi(sin(i * 0.8) * 2.0)), BRASS[3] if i % 3 else Palette.SKY[2])
	canvas.outline()


func _boot(canvas: Canvas, at: Vector2, side: float) -> void:
	canvas.merged([[at + Vector2(0, -6), at, 2.8, 2.6], [at, at + Vector2(5 * side, 1), 2.4, 1.6]], RED, RED[0])
	canvas.line(at + Vector2(-2, -7), at + Vector2(2, -7), BRASS[3])


func _comb(canvas: Canvas, at: Vector2) -> void:
	canvas.capsule(at + Vector2(-4, -4), at + Vector2(4, -4), 1.6, 1.6, BONE)
	for i in 5:
		canvas.line(at + Vector2(-4 + i * 2, -3), at + Vector2(-4 + i * 2, 2), BONE[2])


func _strand(canvas: Canvas, length: float) -> void:
	for x in 3:
		for y in int(length):
			canvas.dot(Vector2(x - 1 + roundi(sin(y * 0.16 + x) * 1.2), y - 1), HAIR[1 + x % 3])


func _asili_patik(canvas: Canvas, _w: float) -> void:
	_strand(canvas, 40.0)
	_boot(canvas, Vector2(-3, 48), 1.0)
	_boot(canvas, Vector2(2, 52), 1.0)
	canvas.outline()


func _asili_tarak(canvas: Canvas, _w: float) -> void:
	_strand(canvas, 34.0)
	_comb(canvas, Vector2(0, 40))
	canvas.outline()


func _asili_bilezik(canvas: Canvas, _w: float) -> void:
	_strand(canvas, 46.0)
	for i in 16:
		canvas.ellipse(Vector2(0, 51) + Vector2.from_angle(TAU * i / 16.0) * Vector2(5, 5.5), Vector2(1.1, 1.1), BRASS)
	canvas.outline()
