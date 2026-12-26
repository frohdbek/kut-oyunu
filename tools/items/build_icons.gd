extends SceneTree
## Heybedeki eşya simgelerini çizer: assets/ui/icons/<ad>.png, 24×24.
## Çalıştırma: godot --headless --path . -s res://tools/items/build_icons.gd, ardından --import.
## Yalnızca bazıları için sona adlarını ekle: ... -- kilic balta

const Palette := preload("res://tools/sprites/palette.gd")
const Canvas := preload("res://tools/sprites/pixel_canvas.gd")
const Axe := preload("res://tools/sprites/axe.gd")
const Spear := preload("res://tools/sprites/spear.gd")
const Alp := preload("res://tools/sprites/alp_govde.gd") ## Kumaş renkleri giyilenle aynıdır
const Club := preload("res://tools/sprites/club.gd")
const Bow := preload("res://tools/sprites/bow.gd")
const Mace := preload("res://tools/sprites/mace.gd")
const OUTPUT := "res://assets/ui/icons/"
const SIZE := Vector2i(24, 24)
const CENTER := Vector2(12, 12) ## Çizim koordinatlarının sıfırı simgenin ortasıdır

var _icons := {
	kilic = _kilic,
	balta = _balta,
	kimiz = _kimiz,
	ata_tilsimi = _ata_tilsimi,
	peri_yuzugu = _peri_yuzugu,
	kaftan = _kaftan,
	kuyak = _kuyak,
	mizrak = _mizrak,
	comak = _comak,
	yay = _yay,
	abasi = _abasi,
	golge_zirhi = _golge_zirhi,
	kutas = _kutas,
	muska = _muska,
	yele_bagi = _yele_bagi,
	kirik_tamga = _kirik_tamga,
	balbal_tasi = _balbal_tasi,
	balbal_tasi_tam = _balbal_tasi_tam,
	kazan_kulpu = _kazan_kulpu,
	kara_polad = _kara_polad,
	kartal_tuyu = _kartal_tuyu,
	yada_tasi = _yada_tasi,
	demir_asa = _demir_asa,
	yarmak = _yarmak,
	calinan_can = _calinan_can,
	arbag = _arbag,
	kam_cingiragi = _kam_cingiragi,
	kara_tilki_borku = _kara_tilki_borku,
	kurut = _kurut,
	balli_talkan = _balli_talkan,
	ok = _ok,
	kak_et = _kak_et,
	ardic = _ardic,
	merhem = _merhem,
	kece_kulu = _kece_kulu,
	bakir_ayna = _bakir_ayna,
	dokuz_dugum = _dokuz_dugum,
	kizil_serit = _kizil_serit,
	davul = _davul,
	alazlama = _alazlama,
	aba_toz = _aba_toz,
	kut_cekme = _kut_cekme,
	yel_solugu = _yel_solugu,
	geyik_tokmak = _geyik_tokmak,
	gurz = _gurz,
	kam_elbisesi = _kam_elbisesi,
	bori_cagrisi = _bori_cagrisi,
}


func _initialize() -> void:
	quit.call_deferred()
	var wanted := OS.get_cmdline_user_args()
	for id: String in _icons:
		if wanted.is_empty() or id in wanted:
			var canvas := Canvas.new(SIZE, CENTER)
			(_icons[id] as Callable).call(canvas)
			canvas.outline()
			canvas.image.save_png(OUTPUT + id + ".png")
			print("%s: simge yazıldı" % id)


## Alp'in kılıcı, çapraz: hafif geriye eğri ağız, altın balçak.
func _kilic(canvas: Canvas) -> void:
	var direction := Vector2(1, -1).normalized()
	var side := direction.rotated(PI * 0.5)
	var hand := Vector2(-6, 6)
	for i in range(0, 61):
		var t := i / 60.0
		var at := hand + direction * lerpf(2.0, 21.0, t) - side * (t * t * 2.6)
		canvas.dot(at, Palette.STEEL[1])
		if t < 0.93:
			canvas.dot(at + side * 0.9, Palette.STEEL[2 if t < 0.55 else 3])
	canvas.line(hand - direction * 4.5, hand + direction * 1.0, Palette.LEATHER[2])
	canvas.line(hand + direction * 2.0 - side * 3.0, hand + direction * 2.0 + side * 3.0, Palette.GOLD[2])
	canvas.dot(hand - direction * 5.0, Palette.GOLD[3])


func _balta(canvas: Canvas) -> void:
	Axe.draw(canvas, Vector2(-5, 8), Vector2(0.55, -1).normalized())


## Kımız tulumu: deri tulum, ağzı bağlı, kayışlı.
func _kimiz(canvas: Canvas) -> void:
	canvas.ellipse(Vector2(0, 3), Vector2(7, 7.5), Palette.LEATHER)
	canvas.ellipse(Vector2(-1.5, 1), Vector2(3, 3.5), [Palette.LEATHER[2], Palette.LEATHER[2], Palette.LEATHER[3], Palette.LEATHER[3]])
	canvas.capsule(Vector2(0, -4), Vector2(0, -8), 2.2, 1.8, Palette.LEATHER)
	canvas.line(Vector2(-2.5, -5), Vector2(2.5, -5), Palette.GOLD[2])
	canvas.line(Vector2(-6, -2), Vector2(-8, -9), Palette.LEATHER[3])
	canvas.dot(Vector2(0, -10), Palette.BONE[3])


## Ata tılsımı: altın halkada gök taşı, kızıl püskül.
func _ata_tilsimi(canvas: Canvas) -> void:
	for x: float in [-2.0, 0.0, 2.0]:
		canvas.line(Vector2(x, 5), Vector2(x * 1.4, 10), Palette.CRIMSON[2 if x == 0.0 else 3])
	canvas.ellipse(Vector2(0, -2), Vector2(6.5, 6.5), Palette.GOLD)
	canvas.ellipse(Vector2(0, -2), Vector2(4, 4), Palette.SKY)
	canvas.dot(Vector2(1, -4), Color("eefaff"))


## Peri anasının yüzüğü: kalın altın halka, üstünde soluk gök taşı.
func _peri_yuzugu(canvas: Canvas) -> void:
	# Halka: iki elips arası, ışık sol üstten.
	for y in range(-4, 11):
		for x in range(-8, 9):
			var outer := Vector2(x / 7.5, (y - 3) / 6.0).length()
			var inner := Vector2(x / 4.2, (y - 3.5) / 3.2).length()
			if outer <= 1.0 and inner > 1.0:
				var tone := 3 if x + y < -2 else 2 if x + y < 4 else 1
				canvas.dot(Vector2(x, y), Palette.GOLD[tone])
	canvas.ellipse(Vector2(0, -4), Vector2(3.6, 3.2), Palette.PALE)
	canvas.dot(Vector2(-1, -5), Color("ffffff"))


## Önden yırtık kaftan: devrik deri yaka, açık göğüste sargı, parçalanmış etek.
func _kaftan(canvas: Canvas) -> void:
	_coat(canvas, Alp.TORN)
	canvas.cloth(PackedVector2Array([Vector2(-3, -9), Vector2(3, -9), Vector2(1, 1), Vector2(-1, 1)]), Palette.WRAP)
	for y: float in [-5.0, -3.0, -1.0]:
		canvas.line(Vector2(-2, y), Vector2(2, y - 1.0), Palette.WRAP[1], true)
	for side: float in [-1.0, 1.0]:
		canvas.cloth(PackedVector2Array([Vector2(side * 2, -10), Vector2(side * 6.5, -8), Vector2(side * 3, -2)]), Palette.LEATHER)
	for i in 5: # Yırtıklar
		canvas.line(Vector2(-7 + i * 3.5, 11), Vector2(-7 + i * 3.5, 7 + i % 2 * 2), Color.TRANSPARENT)
	canvas.line(Vector2(0, 2), Vector2(0, 10), Alp.TORN[0], true)
	_belt(canvas)


## Demir kuyak: kaftanın üstünde sıra sıra pullar, omuzluklar.
func _kuyak(canvas: Canvas) -> void:
	_coat(canvas, Palette.CRIMSON)
	var plates := PackedVector2Array([Vector2(-6, -7), Vector2(6, -7), Vector2(7, 6), Vector2(-7, 6)])
	canvas.cloth(plates, Palette.IRON)
	for row in 7:
		var y := -5.0 + row * 2.0
		canvas.line(Vector2(-7, y), Vector2(7, y), Palette.IRON[0], true)
		var x := -6.0 + (0.0 if row % 2 == 0 else 1.5)
		while x < 7.0:
			canvas.dot(Vector2(x, y - 1.0), Palette.IRON[3], true)
			x += 3.0
	for side: float in [-1.0, 1.0]:
		canvas.capsule(Vector2(side * 7.5, -6), Vector2(side * 8.5, -2), 2.6, 2.2, Palette.IRON)
	_belt(canvas)


func _coat(canvas: Canvas, ramp: Array[Color]) -> void:
	var coat := PackedVector2Array([
		Vector2(-6, -9), Vector2(6, -9), Vector2(8, -2), Vector2(7, 2),
		Vector2(9, 10), Vector2(-9, 10), Vector2(-7, 2), Vector2(-8, -2),
	])
	canvas.cloth(coat, ramp, 2)


func _belt(canvas: Canvas) -> void:
	canvas.line(Vector2(-7, 2), Vector2(7, 2), Palette.LEATHER[2], true)
	canvas.line(Vector2(-7, 3), Vector2(7, 3), Palette.LEATHER[1], true)
	canvas.dot(Vector2(1, 2), Palette.GOLD[3], true)
	canvas.dot(Vector2(1, 3), Palette.GOLD[2], true)


func _yay(canvas: Canvas) -> void:
	Bow.draw(canvas, Vector2(3, -1), Vector2(1, 0.4).normalized(), 2.0)


func _gurz(canvas: Canvas) -> void:
	Mace.draw(canvas, Vector2(-7, 8), Vector2(1, -1.1).normalized())


## Kam elbisesi: deri manyak, bakır çıngıraklar, etekte renkli şeritler.
func _kam_elbisesi(canvas: Canvas) -> void:
	_coat(canvas, Alp.HIDE)
	for i in 7:
		var ramp: Array[Color] = [Palette.CRIMSON, Palette.SKY, Palette.LEATHER][i % 3]
		canvas.line(Vector2(-8 + i * 2.7, 6), Vector2(-8 + i * 2.7, 11), ramp[2])
	for at: Vector2 in [Vector2(-3, -5), Vector2(3, -5), Vector2(0, -1)]:
		canvas.ellipse(at, Vector2(1.6, 1.6), Palette.BRASS)
	_belt(canvas)


## Böri Çağrısı: gök yeleli kurdun uluyan başı.
func _bori_cagrisi(canvas: Canvas) -> void:
	canvas.cloth(PackedVector2Array([Vector2(-9, 10), Vector2(-7, 0), Vector2(-2, -5), Vector2(4, -10), Vector2(7, -9), Vector2(4, -4), Vector2(5, 1), Vector2(1, 10)]), Palette.SKY, 2)
	canvas.line(Vector2(5, -4), Vector2(9, -7), Palette.SKY[2])
	canvas.cloth(PackedVector2Array([Vector2(-3, -4), Vector2(-7, -9), Vector2(0, -7)]), Palette.SKY)
	canvas.dot(Vector2(1, -5), Palette.GOLD[3])
	for i in 5:
		canvas.line(Vector2(-7 + i, 0 + i * 2), Vector2(-10 + i, 2 + i * 2), Palette.SKY[3])


func _comak(canvas: Canvas) -> void:
	Club.draw(canvas, Vector2(-7, 8), Vector2(1, -1.3).normalized())


func _mizrak(canvas: Canvas) -> void:
	Spear.draw(canvas, Vector2(-9, 9), Vector2(1, -1).normalized())


## Keçe aba: kalın boz keçe, yün yaka, kenarları kemik rengi dikişli.
func _abasi(canvas: Canvas) -> void:
	_coat(canvas, Alp.FELT)
	canvas.line(Vector2(0, -6), Vector2(0, 10), Alp.FELT[0], true)
	for y in range(-6, 10, 3):
		canvas.dot(Vector2(-1, y), Palette.BONE[1], true)
		canvas.dot(Vector2(1, y + 1), Palette.BONE[1], true)
	_belt(canvas)
	canvas.capsule(Vector2(-5, -8), Vector2(5, -8), 2.4, 2.4, Alp.LINEN)


## Gölge zırhı: gece moru kaftan, göğsünde demir pullar.
func _golge_zirhi(canvas: Canvas) -> void:
	_coat(canvas, Alp.DUSK)
	var plates := PackedVector2Array([Vector2(-6, -7), Vector2(6, -7), Vector2(6, 1), Vector2(-6, 1)])
	canvas.cloth(plates, Palette.IRON)
	for row in 4:
		var y := -5.0 + row * 2.0
		canvas.line(Vector2(-6, y), Vector2(6, y), Palette.IRON[0], true)
	for spike: Vector2 in [Vector2(-10, -9), Vector2(-7, -11)]: # Dikenli tek omuzluk
		canvas.capsule(Vector2(-7.5, -6), spike, 1.6, 0.6, Palette.STEEL)
	canvas.capsule(Vector2(-7.5, -6), Vector2(-8.5, -2), 2.8, 2.3, Palette.IRON)
	_belt(canvas)


## Kutas: altın düğümden sarkan yak kılı, belinde kızıl bağ.
func _kutas(canvas: Canvas) -> void:
	canvas.line(Vector2(0, -11), Vector2(0, -8), Palette.LEATHER[2])
	for i in 9:
		var x := -4.0 + i
		var sway := (i - 4) * 0.35
		canvas.capsule(Vector2(x * 0.6, -3), Vector2(x + sway, 10 - absf(i - 4) * 0.6), 0.9, 0.7, Palette.FUR)
	for i in 4:
		canvas.line(Vector2(-3 + i * 2, -2), Vector2(-3.5 + i * 2.4, 8), Palette.FUR[3], true)
	canvas.capsule(Vector2(-2.5, -3), Vector2(2.5, -3), 1.6, 1.6, Palette.CRIMSON)
	canvas.ellipse(Vector2(0, -7), Vector2(2.6, 2.4), Palette.GOLD)
	canvas.dot(Vector2(-1, -8), Palette.GOLD[3], true)


## Muska: keçeye sarılı bitig, boyna asılan ip; üstünde Göktürk harfleri gibi çentikler.
func _muska(canvas: Canvas) -> void:
	canvas.line(Vector2(-5, -3), Vector2(-2, -10), Palette.LEATHER[2])
	canvas.line(Vector2(5, -3), Vector2(2, -10), Palette.LEATHER[2])
	canvas.line(Vector2(-2, -10), Vector2(2, -10), Palette.LEATHER[2])
	var bundle := PackedVector2Array([Vector2(-7, -3), Vector2(7, -3), Vector2(6, 9), Vector2(-6, 9)])
	canvas.cloth(bundle, Palette.RAG, 1)
	canvas.line(Vector2(-7, -1), Vector2(7, -1), Palette.CRIMSON[2], true)
	for mark: Array in [[Vector2(-3, 2), Vector2(-3, 7)], [Vector2(-3, 4), Vector2(-1, 2)], [Vector2(1, 2), Vector2(1, 7)],
			[Vector2(1, 4), Vector2(3, 6)], [Vector2(4, 2), Vector2(4, 5)]]:
		canvas.line(mark[0], mark[1], Palette.BONE[2], true)


## Yele Bağı: örülmüş at kılı, ortasında kızıl bez düğümü; iki ucu serbest sarkar.
func _yele_bagi(canvas: Canvas) -> void:
	for strand in 3:
		var shift := (strand - 1) * 1.6
		for i in 7:
			var t := i / 6.0
			var from := Vector2(-8 + t * 16, -6 + sin(t * PI) * 5 + shift)
			var to := Vector2(-8 + (t + 1.0 / 6.0) * 16, -6 + sin((t + 1.0 / 6.0) * PI) * 5 + shift)
			if i < 6:
				canvas.capsule(from, to, 0.9, 0.9, Palette.HAIR if (i + strand) % 2 else Palette.ASH)
	for side: float in [-1.0, 1.0]:
		for i in 3:
			canvas.line(Vector2(side * 8, -5 + i), Vector2(side * (8.5 + i), 6 + i), Palette.ASH[1 + i % 2])
	canvas.cloth(PackedVector2Array([Vector2(-3, -1), Vector2(3, -1), Vector2(4, 4), Vector2(0, 2), Vector2(-4, 4)]), Palette.CRIMSON, 1)
	canvas.ellipse(Vector2(0, -0.5), Vector2(1.6, 1.4), Palette.CRIMSON)


## Damga demiri: kırık sapın ucunda koçboynuzu biçimli boy damgası.
func _kirik_tamga(canvas: Canvas) -> void:
	canvas.capsule(Vector2(-9, 9), Vector2(-1, 1), 1.3, 1.1, Palette.LEATHER)
	canvas.line(Vector2(-10, 8), Vector2(-8, 10), Palette.LEATHER[0])
	for stroke: Array in preload("res://tools/environment/balbal.gd").tamga_lines(): # Balbaldaki ve yazıttaki damganın biçimi
		var from: Vector2 = Vector2(3.5, -3.5) + (stroke[0] * 1.15).rotated(PI / 4)
		canvas.capsule(from, Vector2(3.5, -3.5) + (stroke[1] * 1.15).rotated(PI / 4), 0.9, 0.9, Palette.IRON)


## Ok demeti: kirişle bağlı üç ok, telekleri aşağıda.
func _ok(canvas: Canvas) -> void:
	for i in 3:
		var tail := Vector2(-7 + i * 2.5, 9 - i * 0.6)
		var tip := Vector2(0 + i * 4.0, -8 + i * 2.2)
		canvas.capsule(tail, tip, 0.9, 0.8, Palette.LEATHER)
		var along := (tip - tail).normalized()
		canvas.capsule(tip, tip + along * 3.5, 1.9, 0.4, Palette.IRON)
		for side: float in [-1.0, 1.0]:
			canvas.capsule(tail + along * 5.0, tail + along * 0.5 + along.orthogonal() * side * 2.4, 0.7, 1.0, Palette.CRIMSON if i == 1 else Palette.BONE)
	canvas.line(Vector2(-4, 1), Vector2(4, 4), Palette.GOLD[2])


## Kurut: kurutulmuş yoğurt topakları, bez üstünde.
func _kurut(canvas: Canvas) -> void:
	canvas.cloth(PackedVector2Array([Vector2(-10, 4), Vector2(10, 4), Vector2(8, 9), Vector2(-8, 9)]), Palette.RAG, 1)
	for at: Vector2 in [Vector2(-5, 2), Vector2(1, 3), Vector2(6, 1), Vector2(-2, -3), Vector2(4, -4)]:
		canvas.ellipse(at, Vector2(3.2, 2.8), Palette.BONE)


## Ballı talkan: tahta çanakta kavrulmuş un topakları, üstünden akan bal.
func _balli_talkan(canvas: Canvas) -> void:
	for at: Vector2 in [Vector2(-5, 0), Vector2(5, 0), Vector2(0, -1), Vector2(-2, -5), Vector2(3, -5)]:
		canvas.ellipse(at, Vector2(3.8, 3.2), Palette.LEATHER)
	canvas.merged([[Vector2(-4, -7), Vector2(4, -7), 1.8, 1.8], [Vector2(-3, -6), Vector2(-4, 0), 1.2, 0.9], [Vector2(3, -6), Vector2(4, 1), 1.2, 1.0]], Palette.GOLD, Palette.GOLD[0])
	canvas.cloth(PackedVector2Array([Vector2(-10, 2), Vector2(10, 2), Vector2(6, 9), Vector2(-6, 9)]), Palette.RAG, 1)


## Kak et: ipe dizilmiş kurutulmuş et şeritleri.
func _kak_et(canvas: Canvas) -> void:
	canvas.line(Vector2(-10, -8), Vector2(10, -6), Palette.LEATHER[3])
	for i in 4:
		var x := -7.0 + i * 5.0
		canvas.capsule(Vector2(x, -7 + i * 0.5), Vector2(x + 1.0, 7 - (i % 2) * 2.0), 1.8, 1.4, Palette.CRIMSON)
		canvas.dot(Vector2(x - 0.5, -2 + i), Palette.BONE[1])


## Ardıç tütsüsü: bağlanmış ardıç dalı, ucunda köz ve duman.
func _ardic(canvas: Canvas) -> void:
	canvas.capsule(Vector2(-7, 8), Vector2(3, -2), 1.6, 1.2, Palette.MOSS)
	for i in 5:
		var t := i / 4.0
		canvas.line(Vector2(-7, 8).lerp(Vector2(3, -2), t), Vector2(-7, 8).lerp(Vector2(3, -2), t) + Vector2(-3, -2), Palette.MOSS[2])
	canvas.line(Vector2(-3, 5), Vector2(-1, 3), Palette.CRIMSON[2])
	canvas.dot(Vector2(4, -3), Palette.EMBER[3])
	canvas.dot(Vector2(5, -4), Palette.EMBER[2])
	for i in 4:
		canvas.dot(Vector2(6 + sin(i * 1.7) * 1.5, -6 - i * 2), Palette.ASH[3 - i % 2])


## Dağ çiçeği merhemi: ağzı bezle bağlı küçük çömlek, üstünde çiçek.
func _merhem(canvas: Canvas) -> void:
	canvas.ellipse(Vector2(0, 4), Vector2(7, 6), Palette.BARK)
	canvas.ellipse(Vector2(0, -2), Vector2(5, 2), Palette.RAG)
	canvas.line(Vector2(-5, -1), Vector2(5, -1), Palette.CRIMSON[2])
	for angle in 5:
		canvas.dot(Vector2(0, -7) + Vector2.from_angle(angle * TAU / 5.0) * 2.0, Palette.PALE[3])
	canvas.dot(Vector2(0, -7), Palette.GOLD[3])


## Keçe külü: yanık keçe parçası, üstünde gri kül.
func _kece_kulu(canvas: Canvas) -> void:
	canvas.cloth(PackedVector2Array([Vector2(-9, -3), Vector2(8, -6), Vector2(9, 6), Vector2(-7, 8)]), Palette.FUR, 1)
	canvas.ellipse(Vector2(0, 1), Vector2(5, 3.5), Palette.ASH)
	canvas.dot(Vector2(2, 0), Palette.EMBER[2])


## Bakır ayna: yuvarlak, parlak yüz, arkasında kulplu ip.
func _bakir_ayna(canvas: Canvas) -> void:
	canvas.line(Vector2(0, -10), Vector2(-3, -7), Palette.RAG[2])
	canvas.line(Vector2(0, -10), Vector2(3, -7), Palette.RAG[2])
	canvas.ellipse(Vector2(0, 1), Vector2(8, 8), Palette.BRASS)
	canvas.ellipse(Vector2(0, 1), Vector2(5.5, 5.5), [Palette.BRASS[2], Palette.BRASS[3], Palette.AMBER[1], Palette.AMBER[2]])
	canvas.dot(Vector2(-2, -2), Color("fff4d8"))
	canvas.dot(Vector2(-1, -3), Palette.GOLD[3])


## Kam börkü: sivri keçe külah, alnında dokuz düğümlü şerit, tepesinde baykuş tüyü.
func _dokuz_dugum(canvas: Canvas) -> void:
	canvas.cloth(PackedVector2Array([Vector2(-8, 7), Vector2(8, 7), Vector2(2, -8), Vector2(-1, -9)]), Palette.NAVY, 1)
	canvas.line(Vector2(-8, 4), Vector2(8, 4), Palette.CRIMSON[2])
	for i in 9:
		canvas.dot(Vector2(-8 + i * 2, 4), Palette.BONE[2 if i % 2 else 3])
	canvas.line(Vector2(0, -9), Vector2(4, -11), Palette.BONE[3])
	canvas.line(Vector2(0, -9), Vector2(3, -12), Palette.ASH[2])


## Kızıl şerit: dalgalı, uçları püsküllü kırmızı kurdele.
func _kizil_serit(canvas: Canvas) -> void:
	for i in 12:
		var t := i / 11.0
		var at := Vector2(-9 + t * 18, sin(t * TAU) * 4.0)
		canvas.capsule(at, at + Vector2(1.6, 0.4), 1.6, 1.6, Palette.CRIMSON)
	for side: float in [-1.0, 1.0]:
		for i in 3:
			canvas.line(Vector2(side * 9, 0), Vector2(side * (9 + i), 4 + i), Palette.CRIMSON[3 - i % 2])


## Kam davulu: yuvarlak kasnak, derisinde kızıl çizgiler, kenarda çıngıraklar, yanında tokmak.
func _davul(canvas: Canvas) -> void:
	canvas.ellipse(Vector2(-1, 0), Vector2(9, 9.5), Palette.LEATHER)
	canvas.ellipse(Vector2(-1, 0), Vector2(7.5, 8), Palette.BONE)
	canvas.line(Vector2(-1, -7), Vector2(-1, 7), Palette.CRIMSON[2])
	canvas.line(Vector2(-8, 0), Vector2(6, 0), Palette.CRIMSON[2])
	canvas.ellipse(Vector2(-4, -4), Vector2(1.4, 1.4), Palette.CRIMSON)
	canvas.ellipse(Vector2(2, 3), Vector2(1.4, 1.4), Palette.CRIMSON)
	for angle in 6:
		canvas.dot(Vector2(-1, 0) + Vector2.from_angle(angle * TAU / 6.0 + 0.3) * 9.5, Palette.GOLD[3])
	canvas.line(Vector2(6, 10), Vector2(11, 3), Palette.BARK[3])
	canvas.ellipse(Vector2(11, 3), Vector2(1.6, 1.6), Palette.FUR)


## Alazlama: yanan paçavralı sopa, alev dilleri.
func _alazlama(canvas: Canvas) -> void:
	canvas.line(Vector2(-6, 10), Vector2(1, -1), Palette.BARK[3])
	canvas.ellipse(Vector2(2, -2), Vector2(3, 2.4), Palette.RAG)
	for i in 5:
		var x := -1.0 + i * 1.6
		canvas.capsule(Vector2(x, -3), Vector2(x + sin(i * 2.1) * 2.0, -9 - (i % 3) * 2.0), 1.4, 0.5, Palette.EMBER)
	canvas.dot(Vector2(3, -6), Color("ffe9a0"))


## Aba töz: keçeden ayı tözü, iki boncuk göz.
func _aba_toz(canvas: Canvas) -> void:
	canvas.ellipse(Vector2(0, 3), Vector2(7, 7), Palette.FUR)
	canvas.ellipse(Vector2(0, -5), Vector2(5, 4.5), Palette.FUR)
	canvas.ellipse(Vector2(-4, -8), Vector2(1.8, 1.8), Palette.FUR)
	canvas.ellipse(Vector2(4, -8), Vector2(1.8, 1.8), Palette.FUR)
	canvas.dot(Vector2(-2, -5), Palette.BONE[3])
	canvas.dot(Vector2(2, -5), Palette.BONE[3])
	canvas.line(Vector2(-5, 2), Vector2(5, 2), Palette.CRIMSON[2])


## Kut çekme: açık avuca akan gök rengi kıvılcım.
func _kut_cekme(canvas: Canvas) -> void:
	canvas.capsule(Vector2(-8, 8), Vector2(6, 6), 2.6, 2.6, Palette.SKIN)
	for i in 4:
		canvas.line(Vector2(-4 + i * 3, 5), Vector2(-3 + i * 3, 1), Palette.SKIN[2])
	for i in 5:
		canvas.dot(Vector2(-1 + sin(i * 1.3) * 3.0, -2 - i * 2), Palette.SKY[2 + i % 2])
	canvas.ellipse(Vector2(1, -10), Vector2(2.2, 2.2), Palette.SKY)


## Yel soluğu: üç kıvrımlı rüzgâr çizgisi.
func _yel_solugu(canvas: Canvas) -> void:
	for row in 3:
		var y := -6.0 + row * 6.0
		for i in 14:
			var t := i / 13.0
			canvas.dot(Vector2(-9 + t * 18 - row * 1.5, y + sin(t * PI * 1.5 + row) * 1.8), Palette.PALE[1 + (i + row) % 3])


## Geyik boynuzu tokmak: çatallı boynuz sap, ucu deri sarılı.
func _geyik_tokmak(canvas: Canvas) -> void:
	canvas.capsule(Vector2(-8, 9), Vector2(5, -5), 1.6, 1.3, Palette.BONE)
	canvas.capsule(Vector2(-2, 2), Vector2(-6, -4), 1.1, 0.8, Palette.BONE)
	canvas.capsule(Vector2(2, -2), Vector2(0, -9), 1.1, 0.8, Palette.BONE)
	canvas.ellipse(Vector2(6, -6), Vector2(3, 2.6), Palette.LEATHER)
	canvas.line(Vector2(-8, 9), Vector2(-5, 6), Palette.CRIMSON[2])


## Kırık yazıt: ikiye bölünmüş taş, üstünde Göktürk harfi çentikleri. Oba'daki parça soldadır.
func _balbal_tasi(canvas: Canvas) -> void:
	_stone_half(canvas, -1.0)


func _balbal_tasi_tam(canvas: Canvas) -> void:
	_stone_half(canvas, -1.0)
	_stone_half(canvas, 1.0)


func _stone_half(canvas: Canvas, side: float) -> void:
	for y in range(-9, 10):
		var crack: int = [0, 1, 1, -1, 0, 1][posmod(floori(y / 2.0), 6)]
		var edge := 9 - maxi(absi(y) - 6, 0) * 2
		for x in range(-edge, edge + 1):
			var gap := (x - crack) * side
			if gap >= (0.0 if side > 0.0 else 1.0):
				canvas.dot(Vector2(x, y), Palette.ASH[3 if gap <= 1.0 else 2 if side > 0.0 else 1])
	for i in 4:
		var y := -6.0 + i * 3.6
		canvas.line(Vector2(side * 5, y), Vector2(side * 5, y + 1), Palette.ASH[0])
		canvas.dot(Vector2(side * 5 - 1, y + (i % 2)), Palette.ASH[0])


## Kazan kulpu: kopmuş demir halka, ucunda kazanın kırık dudağı.
func _kazan_kulpu(canvas: Canvas) -> void:
	var points: Array[Vector2] = []
	for i in 11:
		var angle := lerpf(PI * 1.05, PI * 1.95, i / 10.0)
		points.append(Vector2(cos(angle) * 8.0, sin(angle) * 7.0 + 3.0))
	for i in points.size() - 1:
		canvas.capsule(points[i], points[i + 1], 1.4, 1.4, Palette.IRON)
	canvas.capsule(Vector2(-9, 4), Vector2(-4, 8), 2.0, 1.6, Palette.BRASS)
	canvas.capsule(Vector2(4, 8), Vector2(9, 4), 2.0, 1.6, Palette.BRASS)
	canvas.dot(Vector2(0, -4), Palette.EMBER[2])


## Kara polad: koyu çelik külçe, ağzında közün yansıması.
func _yarmak(canvas: Canvas) -> void:
	var copper: Array[Color] = [Color("4a2412"), Color("85481f"), Color("bd7638"), Color("eebc78")]
	for coin: Array in [[Vector2(4, 5), 6.0], [Vector2(-5, 3), 6.5], [Vector2(1, -3), 7.5]]:
		canvas.ellipse(coin[0], Vector2(coin[1], coin[1] * 0.94), copper)
		canvas.ellipse(coin[0], Vector2(coin[1] - 1.6, coin[1] * 0.94 - 1.6), [copper[1], copper[1], copper[2], copper[2]] as Array[Color])
		for x in 3:
			canvas.line(coin[0] + Vector2(x - 1, -1), coin[0] + Vector2(x - 1, 1), Palette.OUTLINE)
	for side: float in [-1.0, 1.0]: # Koçboynuzu tamga
		canvas.line(Vector2(1 + side * 3, -7), Vector2(1 + side * 4, -4), copper[0])
		canvas.line(Vector2(1 + side * 3, 1), Vector2(1 + side * 4, -1), copper[0])


func _kara_polad(canvas: Canvas) -> void:
	canvas.cloth(PackedVector2Array([Vector2(-9, 5), Vector2(-6, -3), Vector2(8, -5), Vector2(10, 3)]), Palette.IRON, 2)
	canvas.line(Vector2(-6, -3), Vector2(8, -5), Palette.STEEL[3])
	canvas.dot(Vector2(3, -4), Palette.EMBER[3])
	canvas.dot(Vector2(-3, 1), Palette.STEEL[2])


## Kartal tüyü: uzun, kahverengi, ucu ak; dibinde kara düğüm.
func _kartal_tuyu(canvas: Canvas) -> void:
	canvas.line(Vector2(-8, 9), Vector2(8, -9), Palette.BONE[2])
	for i in 9:
		var at := Vector2(-6, 7).lerp(Vector2(7, -8), i / 8.0)
		canvas.line(at, at + Vector2(-3, -2), Palette.LEATHER[2 if i < 6 else 3])
		canvas.line(at, at + Vector2(2, 3), Palette.LEATHER[1 if i < 6 else 3])
	canvas.dot(Vector2(-7, 8), Palette.OUTLINE)
	canvas.dot(Vector2(-6, 8), Palette.OUTLINE)


## Çalınan Can: iki dilimli, ortası kor; ak parmaklar altından kavramış.
func _calinan_can(canvas: Canvas) -> void:
	canvas.line(Vector2(0, -5), Vector2(1, -10), Palette.BONE[2])
	canvas.line(Vector2(1, -5), Vector2(2, -10), Palette.BONE[1])
	canvas.merged([[Vector2(-3, -4), Vector2(-5, 3), 2.6, 4.2]], Palette.CRIMSON, Palette.CRIMSON[0])
	canvas.merged([[Vector2(4, -4), Vector2(5, 2), 2.4, 3.6]], Palette.CRIMSON, Palette.CRIMSON[0])
	canvas.line(Vector2(0, -4), Vector2(0, 4), Palette.EMBER[3])
	canvas.dot(Vector2(0, -1), Palette.GOLD[3])
	canvas.line(Vector2(-1, 0), Vector2(-6, 2), Palette.EMBER[2])
	canvas.line(Vector2(1, 0), Vector2(6, -1), Palette.EMBER[2])
	for x: float in [-6.0, -2.0, 2.0, 6.0]:
		canvas.line(Vector2(x * 0.4, 9), Vector2(x, 5), Palette.PALE[2])
		canvas.line(Vector2(x, 5), Vector2(x, 2), Palette.PALE[3])


## Demir Asa: ucu çatallı, halkalı uzun demir.
func _demir_asa(canvas: Canvas) -> void:
	var from := Vector2(-8, 10)
	var to := Vector2(6, -7)
	canvas.capsule(from, to, 1.5, 1.3, Palette.IRON)
	canvas.line(from + Vector2(0, -1), to + Vector2(-1, 0), Palette.STEEL[2])
	canvas.line(to, to + Vector2(0, -4), Palette.STEEL[1])
	canvas.line(to, to + Vector2(4, -1), Palette.STEEL[1])
	canvas.dot(to + Vector2(0, -4), Palette.STEEL[3])
	canvas.dot(to + Vector2(4, -1), Palette.STEEL[3])
	for t: float in [0.45, 0.62, 0.78]:
		var at := from.lerp(to, t)
		canvas.ellipse(at + Vector2(2, 2), Vector2(1.8, 1.8), Palette.GOLD)
		canvas.dot(at + Vector2(2, 2), Palette.OUTLINE)
	canvas.line(from + Vector2(2, -4), from + Vector2(5, 0), Palette.CRIMSON[2])
	canvas.line(from + Vector2(2, -4), from + Vector2(3, 1), Palette.SKY[2])


## Arbağ: deri kesede sedef otu, ağzında yılan gibi dolanan ip.
func _arbag(canvas: Canvas) -> void:
	canvas.ellipse(Vector2(0, 4), Vector2(6.5, 6), Palette.LEATHER)
	canvas.capsule(Vector2(-3, -2), Vector2(3, -2), 2.2, 2.2, Palette.LEATHER)
	for i in 4:
		var root := Vector2(-3 + i * 2, -4)
		var tip := root + Vector2(-2 + i * 1.4, -5 + (i % 2))
		canvas.line(root, tip, Palette.FOREST[3])
		canvas.dot(tip, Palette.GOLD[3])
		canvas.dot(tip + Vector2(1, 1), Palette.FOREST[2])
	for i in 16:
		var t := i / 15.0
		canvas.dot(Vector2(lerpf(-6.0, 6.0, t), 3.0 + sin(t * TAU) * 2.4), Palette.CRIMSON[3 if i % 3 else 2])
		canvas.dot(Vector2(lerpf(-6.0, 6.0, t), 4.0 + sin(t * TAU) * 2.4), Palette.CRIMSON[1])
	canvas.dot(Vector2(6, 2), Palette.GOLD[3])


## Kam çıngırağı: deri kayışta üç bakır koni, içlerinde dil.
func _kam_cingiragi(canvas: Canvas) -> void:
	canvas.capsule(Vector2(-8, -7), Vector2(8, -7), 1.8, 1.8, Palette.LEATHER)
	for i in 3:
		var x := -6.0 + i * 6.0
		var low := 5.0 + (3.0 if i == 1 else 0.0)
		canvas.line(Vector2(x, -6), Vector2(x, -2), Palette.LEATHER[2])
		canvas.cloth(PackedVector2Array([Vector2(x - 1, -3), Vector2(x + 1, -3), Vector2(x + 3, low), Vector2(x - 3, low)]), Palette.GOLD)
		canvas.dot(Vector2(x, low + 2), Palette.GOLD[3])
		canvas.dot(Vector2(x, low + 1), Palette.GOLD[1])


## Kara tilki börkü: sivri kara kürk, altta ağarmış kıvrım, yanından sarkan ucu ak kuyruk.
func _kara_tilki_borku(canvas: Canvas) -> void:
	canvas.cloth(PackedVector2Array([Vector2(-8, 3), Vector2(-5, -5), Vector2(1, -10), Vector2(5, -4), Vector2(7, 3)]), Palette.WOLF, 2)
	canvas.line(Vector2(0, -8), Vector2(0, 1), Palette.CRIMSON[2])
	canvas.capsule(Vector2(6, 4), Vector2(8, 9), 2.6, 1.6, Palette.HAIR)
	canvas.dot(Vector2(8, 10), Palette.BONE[3])
	canvas.dot(Vector2(8, 11), Palette.BONE[2])
	canvas.capsule(Vector2(-7, 4), Vector2(7, 4), 3.0, 3.0, Palette.HAIR)
	for i in 7:
		canvas.dot(Vector2(-8 + i * 2.6, 2 + i % 2), Palette.ASH[2])
	canvas.dot(Vector2(1, -10), Palette.GOLD[3])


## Yada taşı: yumurta biçimli boz taş, içinde mavi damar.
func _yada_tasi(canvas: Canvas) -> void:
	canvas.ellipse(Vector2(0, 1), Vector2(7, 8), Palette.ASH)
	canvas.line(Vector2(-3, -4), Vector2(2, 4), Color("5e8fb8"))
	canvas.line(Vector2(-1, -4), Vector2(3, 1), Color("8ab8dc"))
	canvas.dot(Vector2(-3, -3), Palette.BONE[3])
