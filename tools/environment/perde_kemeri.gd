extends "res://tools/environment/prop.gd"
## Ruh perdesinin kemeri: yerden kalkan kökler iki yandan kıvrılıp tepede koçboynuzu gibi düğümlenir. İçi boştur,
## geçidi `spirit_veil.gdshader` doldurur; açıklığın biçimi (`HALF`, `height`, `crown`, `NEAR`, `FAR`) orayla aynı olmalı.
## Kemer yola çapraz durur: sol ayağı önde, kalın ve aşağıdadır; sağ ayağı geride, ince, koyu ve yukarıdadır.
## Oyunda sol yarı alp'in önünde, sağ yarı arkasında çizilir (`SpiritVeil._build_arch`): alp arasından geçer.
## Soldan gelinen perdede aynalanır (`from_left`).

const BARK: Array[Color] = [Color("100b11"), Color("2a1c1c"), Color("48332a"), Color("73543c")]
const YOUNG: Array[Color] = [Color("150f13"), Color("38261f"), Color("5f4633"), Color("937250")]
const FAR_BARK: Array[Color] = [Color("0c090e"), Color("1b1316"), Color("2f2220"), Color("4a372c")]
const FAR_YOUNG: Array[Color] = [Color("0e0a0f"), Color("241a19"), Color("3e2e27"), Color("604a38")]
const HALF := 19.0 ## Açıklığın yarı eni
const NEAR := 4.0 ## Öndeki ayağın aşağı, geridekinin yukarı kayışı
const FAR := 5.0

var height := 56.0 ## Açıklığın boyu
var crown := 22.0 ## Tepedeki yuvarlağın boyu
var toes := 1.0 ## Köklerin yere yayılışı


func _init() -> void:
	super()
	_size()


func _size() -> void:
	frame_size = Vector2i(112, int(height) + 48)
	foot = Vector2(56, height + 42)


## Açıklığın kenarından `out` kadar dışarıda bir yer. t: 0 dipte, 1 tepede.
func _rim(side: float, t: float, out: float) -> Vector2:
	var straight := height - crown
	var bow := (HALF + crown) * 0.5 * PI * 0.5
	var lean := (NEAR if side < 0.0 else -FAR) * (1.0 - t)
	out *= 1.15 if side < 0.0 else 0.8
	var way := t * (straight + bow)
	if way < straight:
		return Vector2(side * (HALF + out), -way + lean)
	var angle := (way - straight) / bow * PI * 0.5
	return Vector2(side * cos(angle) * (HALF + out), -straight - sin(angle) * (crown + out) + lean)


## Kenar boyunca uzanan bir kök: dipte yere yayılır, `sway` kadar burularak çıkar.
func _root(side: float, out: float, thick: float, to: float, twist: float, salt: float, toe: float) -> Array:
	var parts := []
	thick *= 1.18 if side < 0.0 else 0.8
	toe *= 1.0 if side < 0.0 else 0.7
	var last := _rim(side, 0.0, out) + Vector2(side * toe * toes, 2)
	for i in 27:
		var t := i / 26.0 * to
		var spread := toe * toes * pow(maxf(1.0 - t * 5.5, 0.0), 2.0)
		var at := _rim(side, t, out + sin(t * 9.0 + salt) * twist) + Vector2(side * spread, 0)
		var size := thick * (1.0 + 0.35 * maxf(1.0 - t * 5.0, 0.0)) * (1.0 - 0.3 * t) * (0.94 + 0.16 * noise(i, salt))
		parts.append([last, at, size, size])
		last = at
	return parts


func draw(canvas: Canvas, _p: Dictionary) -> void:
	# Tavana, gövdeye tırmanan ince kökler; kayanın ardında kaybolur
	for i in 6:
		var side := -1.0 if i % 2 == 0 else 1.0
		var bark := BARK if side < 0.0 else FAR_BARK
		var from := _rim(side, 0.99 - 0.13 * (i / 2), 6.0)
		var parts := []
		for k in 7:
			var to := from + Vector2(side * (1.2 + i * 0.5) + sin(k * 1.3 + i) * 1.6, -5.0)
			parts.append([from, to, 3.0 - k * 0.32, 2.7 - k * 0.32])
			from = to
		canvas.merged(parts, bark, bark[0])
	for side: float in [1.0, -1.0]: # Öndeki ayak en son
		var bark := BARK if side < 0.0 else FAR_BARK
		var young := YOUNG if side < 0.0 else FAR_YOUNG
		var salt := 1.0 if side < 0.0 else 3.4
		canvas.merged(_root(side, 9.5, 4.2, 0.97, 1.6, salt + 2.0, 13.0), bark, bark[0]) # Dıştaki, geride
		canvas.merged(_root(side, 5.5, 5.4, 1.0, 1.2, salt, 5.0), bark, bark[0])
		_bark_lines(canvas, side, salt, bark)
		canvas.merged(_root(side, 2.2, 2.3, 0.93, 1.5, salt + 4.0, 2.0), young, bark[0]) # Açıklığın ağzına sarılan
		# Budak ve kopuk dal
		var knot := _rim(side, 0.42 if side < 0.0 else 0.58, 7.0)
		canvas.ellipse(knot, Vector2(3.6, 4.6) * (1.0 if side < 0.0 else 0.8), young)
		canvas.ellipse(knot + Vector2(0, 0.5), Vector2(1.6, 2.4), [BARK[0], BARK[0], BARK[0], BARK[1]] as Array[Color])
		var stub := _rim(side, 0.72 if side < 0.0 else 0.3, 11.0)
		canvas.merged([[stub, stub + Vector2(side * 5, -5), 2.6, 1.5]], bark, bark[0])
		for i in 9: # Yosun
			var at := _rim(side, 0.05 + noise(i, salt) * 0.5, 4.0 + noise(i, salt + 1.0) * 9.0)
			canvas.dot(at, LICHEN[2 if side < 0.0 else 1], true)
			canvas.dot(at + Vector2(1, 0), LICHEN[3 if i % 3 == 0 and side < 0.0 else 1], true)
	_horns(canvas)


## Kabuğun boyuna çatlakları.
func _bark_lines(canvas: Canvas, side: float, salt: float, bark: Array[Color]) -> void:
	for i in 11:
		var t := 0.04 + noise(i, salt + 7.0) * 0.86
		var out := 3.0 + noise(i, salt + 8.0) * 8.0
		var last := _rim(side, t, out)
		for k in 3:
			var to := _rim(side, t + 0.028 * (k + 1), out + noise(i + k, salt) * 1.4 - 0.7)
			canvas.line(last, to, bark[0] if i % 3 else bark[3], true)
			last = to


## Tepedeki düğüm: iki kökün ucu dışa kıvrılır.
func _horns(canvas: Canvas) -> void:
	var top := Vector2(0, -height - 5.0)
	for side: float in [-1.0, 1.0]:
		var parts := []
		var last := top + Vector2(0, 3)
		for i in 16:
			var turn := i / 15.0 * TAU * 0.98
			var wide := 7.0 * (1.0 - i / 15.0 * 0.72)
			var at := top + Vector2(side * (8.0 - cos(turn) * wide), -1.5 - sin(turn) * wide)
			parts.append([last, at, 3.2 - i * 0.13, 3.1 - i * 0.13])
			last = at
		canvas.merged(parts, YOUNG, BARK[0])
	canvas.ellipse(top + Vector2(0, 2), Vector2(4.4, 5.4), YOUNG)
	canvas.line(top + Vector2(0, -1), top + Vector2(0, 5), BARK[0], true)
	canvas.line(top + Vector2(-2, 1), top + Vector2(-2, 4), BARK[1], true)
