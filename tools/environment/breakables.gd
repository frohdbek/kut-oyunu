extends "res://tools/environment/prop.gd"
## Kırılabilir küçük nesneler; `kind` hangisi olduğunu seçer (build_sprites.gd, _variants).

const CLAY: Array[Color] = [Color("24130f"), Color("54301f"), Color("83512f"), Color("b07a48")]
const BLACK_CLAY: Array[Color] = [Color("0b080d"), Color("1d161d"), Color("332731"), Color("55434c")]
const TWIG: Array[Color] = [Color("2b2620"), Color("5a4f40"), Color("8d7f66"), Color("c3b391")]
const CAP: Array[Color] = [Color("2a1014"), Color("5d2321"), Color("94402e"), Color("c97a4c")]

var kind := "comlek"


func _init() -> void:
	super()
	frame_size = Vector2i(48, 40)
	foot = Vector2(24, 37)


func draw(canvas: Canvas, _p: Dictionary) -> void:
	call("_" + kind, canvas)


## Deri kayışlı, kapağı çatlamış çadır sandığı; yüzünde koçboynuzu.
func _sandik(canvas: Canvas) -> void:
	for y in range(-15, 0):
		for x in range(-13, 14):
			var tone := 3 if y == -15 else 1 if x < -8 or y > -3 else 2
			canvas.dot(Vector2(x, y), TIMBER[0 if x in [-13, 13] or y in [-1, -10] else tone])
	canvas.capsule(Vector2(-12, -17), Vector2(12, -17), 3.0, 3.0, TIMBER)
	canvas.line(Vector2(-4, -19), Vector2(1, -14), TIMBER[0])
	canvas.line(Vector2(1, -14), Vector2(-1, -11), TIMBER[0])
	for x: float in [-9.0, 9.0]:
		canvas.line(Vector2(x, -20), Vector2(x, -1), LICHEN[0])
		canvas.line(Vector2(x + 1, -20), Vector2(x + 1, -1), Palette.LEATHER[2])
	for side: float in [-1.0, 1.0]:
		canvas.line(Vector2(0, -4), Vector2(side * 4, -7), RED[3])
		canvas.dot(Vector2(side * 4, -8), RED[3])
		canvas.dot(Vector2(side * 3, -9), RED[3])
	canvas.ellipse(Vector2(0, -11), Vector2(2, 2), BRASS)


func _pot(canvas: Canvas, at: Vector2, size: Vector2, ramp: Array[Color], band: Color) -> void:
	canvas.ellipse(at + Vector2(0, -size.y * 0.48), Vector2(size.x * 0.5, size.y * 0.5), ramp)
	canvas.capsule(at + Vector2(-size.x * 0.2, -size.y), at + Vector2(size.x * 0.2, -size.y), 1.6, 1.6, ramp)
	canvas.capsule(at + Vector2(-size.x * 0.22, -1), at + Vector2(size.x * 0.22, -1), 1.4, 1.4, ramp)
	for x in range(-int(size.x * 0.4), int(size.x * 0.4) + 1):
		canvas.dot(at + Vector2(x, -roundf(size.y * 0.62) + (1 if posmod(x, 4) < 2 else 0)), band, true)


## İki çömlek, biri devrik; omuzlarında dalga çizgisi.
func _comlek(canvas: Canvas) -> void:
	_pot(canvas, Vector2(-7, 0), Vector2(15, 17), CLAY, ROPE[3])
	_pot(canvas, Vector2(7, 0), Vector2(11, 12), CLAY, ROPE[2])
	canvas.line(Vector2(-10, -13), Vector2(-7, -8), CLAY[0])


func _kara_comlek(canvas: Canvas) -> void:
	_pot(canvas, Vector2(-8, 0), Vector2(13, 14), BLACK_CLAY, EMBER[1])
	_pot(canvas, Vector2(6, 0), Vector2(16, 18), BLACK_CLAY, EMBER[2])
	for i in 4:
		canvas.dot(Vector2(3 + i * 2, -18 - noise(i, 2.0) * 2.0), EMBER[2 + i % 2])


## Uzun kara küp; ağzı kemik kapaklı.
func _kara_kup(canvas: Canvas) -> void:
	canvas.merged([[Vector2(0, -4), Vector2(0, -14), 4.5, 8.5], [Vector2(0, -14), Vector2(0, -22), 8.5, 5.0]], BLACK_CLAY, BLACK_CLAY[0])
	canvas.capsule(Vector2(-5, -27), Vector2(5, -27), 2.0, 2.0, Palette.BONE)
	for i in 3:
		canvas.line(Vector2(-7, -17 + i * 3), Vector2(7, -17 + i * 3), EMBER[1 if i % 2 else 0], true)
	canvas.line(Vector2(3, -22), Vector2(1, -16), EMBER[3], true)
	canvas.line(Vector2(1, -16), Vector2(4, -11), EMBER[2], true)


## Yan yatmış çürük kütük; içi oyuk, üstü yosunlu.
func _kutuk(canvas: Canvas) -> void:
	canvas.capsule(Vector2(-15, -7), Vector2(13, -7), 7.0, 6.4, Palette.BARK)
	canvas.ellipse(Vector2(15, -7), Vector2(4.4, 6.4), TWIG)
	canvas.ellipse(Vector2(15.6, -7), Vector2(2.8, 4.4), [Palette.BARK[0], Palette.OUTLINE, Palette.OUTLINE, Palette.BARK[0]])
	for i in 9:
		var x := -18.0 + i * 3.4
		canvas.line(Vector2(x, -11 + noise(i, 1.0) * 8.0), Vector2(x + 4, -11 + noise(i, 1.0) * 8.0), Palette.BARK[0], true)
	for i in 26:
		var x := -19.0 + noise(i, 4.0) * 26.0
		canvas.dot(Vector2(x, -13.0 + noise(i, 5.0) * 2.4), LICHEN[2 + i % 2], true)
	canvas.capsule(Vector2(-6, -12), Vector2(-9, -19), 1.6, 0.8, Palette.BARK)


func _mushroom(canvas: Canvas, at: Vector2, height: float, cap: float) -> void:
	canvas.capsule(at, at + Vector2(0, -height), 1.8, 1.3, Palette.BONE)
	canvas.ellipse(at + Vector2(0, -height - 1), Vector2(cap, cap * 0.62), CAP)
	canvas.dot(at + Vector2(-cap * 0.4, -height - cap * 0.4), Palette.BONE[3], true)
	canvas.dot(at + Vector2(cap * 0.3, -height - cap * 0.2), Palette.BONE[2], true)


func _mantar(canvas: Canvas) -> void:
	_mushroom(canvas, Vector2(-11, 0), 7, 5)
	_mushroom(canvas, Vector2(9, 0), 9, 6)
	_mushroom(canvas, Vector2(-1, 0), 15, 8.5)
	_mushroom(canvas, Vector2(15, 0), 4, 3.5)
	_mushroom(canvas, Vector2(-17, 0), 3, 3)


func _kemik(canvas: Canvas) -> void:
	for b: Array in [[-16, -2, -2, -6], [-8, -1, 8, -5], [2, -2, 17, -3], [-12, -7, 2, -11], [0, -6, 13, -11]]:
		canvas.capsule(Vector2(b[0], b[1]), Vector2(b[2], b[3]), 1.4, 1.4, Palette.BONE)
		canvas.ellipse(Vector2(b[0], b[1]), Vector2(2.2, 1.9), Palette.BONE)
		canvas.ellipse(Vector2(b[2], b[3]), Vector2(2.2, 1.9), Palette.BONE)
	canvas.ellipse(Vector2(-2, -14), Vector2(5.2, 4.6), Palette.BONE)
	canvas.ellipse(Vector2(1, -11), Vector2(3.4, 2.2), Palette.BONE)
	for x: float in [-2.0, 1.5]:
		canvas.ellipse(Vector2(x, -14), Vector2(0.9, 1.0), [Palette.OUTLINE, Palette.OUTLINE, Palette.OUTLINE, Palette.OUTLINE])


## Devrik, dibi kurumuş küçük kazan.
func _kazan(canvas: Canvas) -> void:
	canvas.ellipse(Vector2(-1, -9), Vector2(12, 9), METAL)
	canvas.capsule(Vector2(-12, -15), Vector2(10, -15), 2.2, 2.2, METAL)
	canvas.ellipse(Vector2(-1, -16), Vector2(9, 1.6), [LICHEN[0], LICHEN[1], LICHEN[1], LICHEN[2]])
	for side: float in [-1.0, 1.0]:
		canvas.line(Vector2(-1 + side * 13, -15), Vector2(-1 + side * 14, -10), BRASS[2])
	canvas.line(Vector2(3, -12), Vector2(6, -5), METAL[0])
	canvas.line(Vector2(6, -5), Vector2(4, -2), METAL[0])
	for x: float in [-8.0, 6.0]:
		canvas.capsule(Vector2(x, -2), Vector2(x, 0), 1.4, 1.2, METAL)


func _dal(canvas: Canvas) -> void:
	for b: Array in [[-17, -1, 12, -7, 2.0], [-10, -3, 16, -2, 1.7], [-14, -6, 4, -13, 1.5], [0, -5, 13, -15, 1.4], [-4, -9, -11, -17, 1.1], [6, -10, 4, -18, 1.0]]:
		canvas.capsule(Vector2(b[0], b[1]), Vector2(b[2], b[3]), b[4], 0.6, TWIG)
	for i in 12:
		var at := Vector2(-14 + noise(i, 3.0) * 28.0, -2 - noise(i, 6.0) * 14.0)
		canvas.dot(at, TIMBER[2 + i % 2])
		canvas.dot(at + Vector2(1, 0), TIMBER[3])


## Yel uyası: sık dal yığını, içinde iki kabuk.
func _yuva(canvas: Canvas) -> void:
	canvas.ellipse(Vector2(0, -6), Vector2(15, 6.5), [TWIG[0], TWIG[0], TWIG[1], TWIG[1]])
	for i in 46:
		var turn := noise(i, 1.0) * PI
		var at := Vector2(cos(turn) * 14.0, -5.0 - noise(i, 2.0) * 7.0 + absf(cos(turn)) * -2.0)
		canvas.line(at, at + Vector2(3.0 + noise(i, 3.0) * 5.0, (noise(i, 4.0) - 0.5) * 5.0), TWIG[1 + i % 3])
	for x: float in [-4.0, 3.0]:
		canvas.ellipse(Vector2(x, -12), Vector2(3.0, 3.6), Palette.PALE)
	canvas.line(Vector2(-6, -12), Vector2(-2, -13), Palette.PALE[0])
	for x: float in [-9.0, 8.0]:
		canvas.line(Vector2(x, -11), Vector2(x + 3, -17), Palette.ASH[1])


## Yayık: üç çatal sırığa asılı tulum; yan yatmış, ağzı çözük.
func _yayik(canvas: Canvas) -> void:
	for x: float in [-13.0, 13.0]:
		canvas.capsule(Vector2(x * 1.25, 0), Vector2(x * 0.25, -29), 1.3, 1.1, TIMBER)
	canvas.capsule(Vector2(4, 0), Vector2(1, -30), 1.2, 1.0, TIMBER)
	canvas.line(Vector2(0, -27), Vector2(-9, -17), ROPE[3])
	canvas.line(Vector2(1, -27), Vector2(9, -18), ROPE[2])
	canvas.merged([[Vector2(-10, -13), Vector2(3, -11), 4.0, 6.5], [Vector2(3, -11), Vector2(12, -16), 6.0, 2.2]], Palette.LEATHER, Palette.LEATHER[0])
	canvas.line(Vector2(11, -18), Vector2(13, -14), ROPE[3])
	for i in 5:
		canvas.dot(Vector2(-8 + i * 4, -9 + (i % 2)), Palette.LEATHER[0], true)
	canvas.dot(Vector2(-12, -7), Palette.PALE[3])
	canvas.dot(Vector2(-12, -4), Palette.PALE[2])


## Göç arabasının kopmuş tekerleği; iki parmağı kırık, toprağa yaslanmış.
func _tekerlek(canvas: Canvas) -> void:
	var middle := Vector2(0, -15)
	for i in 28:
		var a := TAU * i / 28.0
		var b := TAU * (i + 1) / 28.0
		if i in [3, 4]:
			continue
		canvas.capsule(middle + Vector2.from_angle(a) * Vector2(12.5, 14.5), middle + Vector2.from_angle(b) * Vector2(12.5, 14.5), 1.9, 1.9, TIMBER)
	for i in 8:
		var turn := TAU * i / 8.0 + 0.2
		var far: float = 0.5 if i in [1, 6] else 0.92
		canvas.capsule(middle, middle + Vector2.from_angle(turn) * Vector2(12, 14) * far, 1.3, 1.0, TIMBER)
	canvas.ellipse(middle, Vector2(3.4, 3.6), METAL)
	canvas.dot(middle, Palette.OUTLINE)
	canvas.capsule(Vector2(10, -1), Vector2(20, -2), 1.2, 0.8, TIMBER)


## Boş beşik: kayın yaylı, üstünde göz boncuğu; örtüsü yarı yanık.
func _besik(canvas: Canvas) -> void:
	for x: float in [-10.0, 10.0]:
		canvas.capsule(Vector2(x - 5, -1), Vector2(x + 5, -1), 1.3, 1.3, TIMBER)
		canvas.capsule(Vector2(x, -2), Vector2(x, -16), 1.4, 1.4, TIMBER)
	canvas.cloth(PackedVector2Array([Vector2(-14, -13), Vector2(14, -13), Vector2(11, -4), Vector2(-11, -4)]), TIMBER, 2)
	canvas.cloth(PackedVector2Array([Vector2(-12, -15), Vector2(5, -14), Vector2(8, -8), Vector2(4, -3), Vector2(-3, -6), Vector2(-9, -2)]), RED, 3)
	for i in 13: # Üstteki yay
		var a := PI + PI * i / 12.0
		canvas.capsule(Vector2(-4, -13) + Vector2.from_angle(a) * Vector2(9, 13), Vector2(-4, -13) + Vector2.from_angle(a + PI / 12.0) * Vector2(9, 13), 1.0, 1.0, TIMBER) if i < 12 else null
	canvas.line(Vector2(-4, -25), Vector2(-4, -20), ROPE[3])
	canvas.ellipse(Vector2(-4, -18), Vector2(2.0, 2.0), Palette.SKY)
	canvas.dot(Vector2(-4, -18), Palette.OUTLINE)


## Ölüye bırakılmış aş: ayaklı kap, yanında devrik kadeh ve kuru ekmek.
func _as_kabi(canvas: Canvas) -> void:
	canvas.merged([[Vector2(-4, -1), Vector2(-4, -6), 5.0, 1.8]], METAL, METAL[0])
	canvas.cloth(PackedVector2Array([Vector2(-14, -13), Vector2(6, -13), Vector2(2, -6), Vector2(-10, -6)]), METAL, 1)
	canvas.capsule(Vector2(-14, -13), Vector2(6, -13), 1.4, 1.4, BRASS)
	for i in 5:
		canvas.ellipse(Vector2(-11.0 + i * 3.6, -15.0 - (i % 2) * 1.6), Vector2(2.4, 2.0), CAP if i % 2 else TWIG)
	canvas.merged([[Vector2(11, -3), Vector2(17, -4), 3.2, 2.0]], BRASS, BRASS[0])
	canvas.line(Vector2(9, -1), Vector2(6, 0), RED[2])


## Ağaçtan düşmüş kovan kütüğü: iki ucu kapaklı oyuk gövde, deliğinden bal sızar.
func _kovan(canvas: Canvas) -> void:
	canvas.merged([[Vector2(-1, -4), Vector2(1, -23), 9.5, 8.0]], Palette.BARK, Palette.BARK[0])
	canvas.ellipse(Vector2(1, -29), Vector2(9, 2.6), TWIG)
	for y: float in [-8.0, -21.0]:
		canvas.line(Vector2(-9, y), Vector2(9, y - 1), ROPE[2], true)
	canvas.ellipse(Vector2(1, -15), Vector2(2.4, 2.8), [Palette.OUTLINE, Palette.OUTLINE, Palette.OUTLINE, Palette.BARK[0]])
	for i in 3:
		canvas.line(Vector2(i, -12), Vector2(i, -7 + i * 2), Palette.GOLD[2 + i % 2], true)
	for at: Vector2 in [Vector2(-13, -20), Vector2(13, -12), Vector2(11, -26)]:
		canvas.dot(at, Palette.GOLD[3])
		canvas.dot(at + Vector2(1, 0), Palette.OUTLINE)


## Kazığa geçirilmiş koyun kafası: devin sürü sayısı.
func _kafa_kazik(canvas: Canvas) -> void:
	for x: float in [-10.0, 8.0]:
		var top := -21.0 if x < 0.0 else -14.0
		canvas.capsule(Vector2(x, 0), Vector2(x + 1, top), 1.6, 1.3, TIMBER)
		var at := Vector2(x + 1, top - 3)
		canvas.merged([[at + Vector2(-1, 0), at + Vector2(6, 4), 4.0, 2.0]], Palette.BONE, Palette.BONE[0])
		canvas.dot(at + Vector2(1, 0), Palette.OUTLINE)
		canvas.dot(at + Vector2(2, 0), Palette.OUTLINE)
		for i in 7: # Kıvrık boynuz
			var a := -2.4 - i * 0.6
			canvas.capsule(at + Vector2(-3, -1) + Vector2.from_angle(a) * 4.0, at + Vector2(-3, -1) + Vector2.from_angle(a - 0.6) * 4.0, 1.4 - i * 0.12, 1.3 - i * 0.12, TWIG)
	canvas.line(Vector2(-9, -12), Vector2(8, -9), ROPE[2])


## Ak kayın kabuğundan dikilmiş kova; içinde kutlu su yerine kuru yaprak.
func _kabuk_kova(canvas: Canvas) -> void:
	canvas.cloth(PackedVector2Array([Vector2(-10, -18), Vector2(10, -18), Vector2(8, 0), Vector2(-8, 0)]), Palette.BONE, 0)
	for i in 9:
		var at := Vector2(-8.0 + noise(i, 2.0) * 14.0, -3.0 - noise(i, 5.0) * 13.0)
		canvas.line(at, at + Vector2(2.0 + noise(i, 6.0) * 2.0, 0), Palette.OUTLINE, true)
	canvas.capsule(Vector2(-10, -18), Vector2(10, -18), 1.5, 1.5, TIMBER)
	canvas.line(Vector2(5, -17), Vector2(4, -1), RED[2], true)
	for i in 10:
		var a := PI + PI * i / 10.0
		canvas.dot(Vector2(0, -19) + Vector2.from_angle(a) * Vector2(9, 10), TIMBER[3])
	for i in 6:
		canvas.ellipse(Vector2(-7.0 + i * 2.8, -20 - (i % 2)), Vector2(1.8, 1.2), Palette.GOLD)


## Demirhane curufu: soğumuş kara köpük, çatlaklarında kor.
func _curuf(canvas: Canvas) -> void:
	for lump: Array in [[-9, -5, 8, 5.5], [6, -6, 9, 6.5], [-1, -12, 7, 5], [14, -3, 4.5, 3.5]]:
		canvas.ellipse(Vector2(lump[0], lump[1]), Vector2(lump[2], lump[3]), BLACK_CLAY)
	for i in 14:
		canvas.dot(Vector2(-14.0 + noise(i, 1.0) * 28.0, -2.0 - noise(i, 2.0) * 13.0), Palette.OUTLINE, true)
	for crack: Array in [[-12, -6, -6, -4], [-6, -4, -3, -9], [2, -4, 8, -8], [8, -8, 11, -5], [-2, -13, 2, -11]]:
		canvas.line(Vector2(crack[0], crack[1]), Vector2(crack[2], crack[3]), EMBER[2], true)
		canvas.dot(Vector2(crack[2], crack[3]), EMBER[3], true)


## Yel çalısı: kuruyup yuvarlanmış, içine bez parçası takılmış.
func _yel_calisi(canvas: Canvas) -> void:
	for i in 40:
		var a := noise(i, 1.0) * TAU
		var b := a + 1.2 + noise(i, 2.0) * 1.6
		var r := 7.0 + noise(i, 3.0) * 6.0
		canvas.line(Vector2(0, -12) + Vector2.from_angle(a) * r, Vector2(0, -12) + Vector2.from_angle(b) * r, TWIG[1 + i % 3])
	canvas.line(Vector2(5, -14), Vector2(10, -10), RED[3])
	canvas.line(Vector2(5, -13), Vector2(9, -8), RED[2])
