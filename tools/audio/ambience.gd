extends RefCounted
## Döngülü ortam sesleri. Sessizliğe yakın: rüzgâr, ateş, uzak sesler.

const Synth := preload("res://tools/audio/synth.gd")
const PEAKS := {bozkir = -20.0, kurgan = -20.0, orman = -20.0, ates = -20.0, yazi_gece = -20.0, yazi_sabah = -20.0, gun_batimi = -20.0, dag = -20.0, magara = -19.0, perde_ugultu = -12.0}


func build(id: String) -> Synth:
	var synth: Synth = call(id)
	synth.finish(PEAKS[id])
	return synth


## Gece bozkırı: dalga dalga rüzgâr, cırcır böcekleri, uzakta bir uluma.
func bozkir() -> Synth:
	var s := Synth.new(32.0, true, 11)
	_wind(s, 260.0, 190.0, 0.9, 1.0)
	_wind(s, 900.0, 500.0, 4.0, 0.35)
	for at: float in [3.1, 4.0, 4.9, 15.2, 16.1, 25.6, 26.5, 27.4]:
		for i in 3:
			s.tone(at + i * 0.05, 0.04, 3900.0, 3850.0, 0.012, 0.01, 0.02)
	s.voice(20.0, 3.2, [240.0, 400.0, 420.0, 415.0, 300.0], [[[480.0, 760.0, 560.0], 4.0, 1.0]],
			0.05, 0.6, 1.5, 0.004, 0.05)
	s.reverb(0.5, 2.5)
	return s


## Kurgan: yerin altından gelen uğultu, damlayan su.
func kurgan() -> Synth:
	var s := Synth.new(28.0, true, 12)
	_wind(s, 110.0, 40.0, 1.5, 1.0)
	# [döngüdeki tam dalga sayısı, genlik]: tam sayı olduğu için ek yerinde dalga kopmaz.
	for partial: Array in [[1456, 0.05], [1463, 0.05], [2184, 0.02]]:
		var layer := PackedFloat32Array()
		layer.resize(s.samples.size())
		for i in layer.size():
			layer[i] = sin(TAU * fposmod(float(partial[0]) * i / layer.size(), 1.0)) * float(partial[1])
		s.mix(layer, 0.0)
	for at: float in [2.3, 7.9, 8.4, 13.6, 19.2, 24.7]:
		var pitch := s.rng.randf_range(900.0, 1500.0)
		s.tone(at, 0.12, pitch * 0.8, pitch * 1.5, 0.07, 0.002, 0.03)
	s.reverb(0.8, 3.0)
	return s


## Kara Orman: ağaçların arasında boğuk rüzgâr, baykuş, gıcırdayan dallar.
func orman() -> Synth:
	var s := Synth.new(34.0, true, 14)
	_wind(s, 180.0, 90.0, 0.9, 1.0)
	_wind(s, 520.0, 240.0, 2.0, 0.25)
	for at: float in [6.0, 21.5]:
		for note: Array in [[0.0, 0.22], [0.42, 0.18], [0.66, 0.5]]:
			s.voice(at + note[0], note[1], [365.0, 385.0, 350.0], [[[380.0], 7.0, 1.0]], 0.07, 0.06, 0.1, 0.004, 0.05)
	for at: float in [2.6, 13.8, 17.1, 29.3]:
		var t := 0.0
		while t < 0.7:
			s.noise(at + t, 0.03, 300.0 + 260.0 * sin(t * 4.4), 300.0, 7.0, 0.045, 0.001, 0.009)
			t += s.rng.randf_range(0.02, 0.05)
	s.reverb(0.7, 2.6)
	return s


func ates() -> Synth:
	var s := Synth.new(7.0, true, 13)
	_wind(s, 380.0, 120.0, 0.7, 0.5)
	for i in 90:
		var force := pow(s.rng.randf(), 3.0)
		s.noise(s.rng.randf() * 7.0, 0.03, s.rng.randf_range(1200.0, 4200.0), 1500.0, 1.5,
				0.25 + force, 0.001, 0.005)
	return s


## Esintisi döngü boyunca tam sayıda dalgalanan gürültü. Süzgeç bir saniye önceden çalışmaya başlar,
## böylece ek yerinde de oturmuş olur.
func _wind(s: Synth, center: float, swing: float, q: float, level: float) -> void:
	var size := s.samples.size()
	var source := PackedFloat32Array()
	source.resize(size)
	for i in size:
		source[i] = s.rng.randf_range(-1.0, 1.0)
	var shift := s.rng.randf() * TAU
	var low := 0.0
	var band := 0.0
	var k := 1.0 / q
	var g := 0.0
	var gust := 0.0
	var layer := PackedFloat32Array()
	layer.resize(size)
	for i in range(-Synth.RATE, size):
		if i % 32 == 0:
			var angle := TAU * i / size
			gust = 0.5 + 0.25 * sin(angle * 2.0 + shift) + 0.15 * sin(angle * 5.0) + 0.1 * sin(angle * 9.0 + shift)
			g = tan(PI * (center + swing * (gust - 0.5) * 1.6) / Synth.RATE)
		var high := (source[posmod(i, size)] - low - (g + k) * band) / (1.0 + g * (g + k))
		var v := g * high + band
		band = v + g * high
		low += 2.0 * g * v
		if i >= 0:
			layer[i] = v * k * level * (0.25 + gust)
	s.mix(layer, 0.0)


## Kurgan Yazısı, yıldızlı gece: uzun soluklu açık rüzgâr, otların hışırtısı, seyrek cırcır, uzakta kişneyen yılkı.
func yazi_gece() -> Synth:
	var s := Synth.new(36.0, true, 21)
	_wind(s, 220.0, 170.0, 0.8, 1.0)
	_wind(s, 1400.0, 700.0, 3.0, 0.3)
	for at: float in [2.2, 2.9, 11.4, 12.0, 22.8, 23.5, 31.0]:
		for i in 4:
			s.tone(at + i * 0.06, 0.035, 4300.0, 4250.0, 0.01, 0.008, 0.02)
	# Uzak kişneme: titreşen, inen ses
	s.voice(17.0, 1.4, [700.0, 900.0, 820.0, 600.0, 420.0], [[[900.0, 1500.0, 2600.0], 6.0, 1.0]], 0.03, 0.2, 0.6, 0.02, 0.3)
	s.reverb(0.6, 3.0)
	return s


## Ak Yazı, sabah: ılık esinti, tarla kuşlarının cıvıltısı, sisin içinde uzak bir turna sesi.
func yazi_sabah() -> Synth:
	var s := Synth.new(34.0, true, 22)
	_wind(s, 300.0, 160.0, 0.9, 0.85)
	for at: float in [1.5, 6.8, 7.3, 15.9, 21.2, 27.6, 28.0]:
		for i in s.rng.randi_range(3, 6):
			var pitch := s.rng.randf_range(3200.0, 5200.0)
			s.tone(at + i * 0.09, 0.06, pitch, pitch * 1.25, 0.014, 0.004, 0.04)
	for at: float in [10.5, 11.1]:
		s.voice(at, 0.45, [520.0, 600.0, 560.0], [[[700.0, 1300.0], 5.0, 1.0]], 0.035, 0.05, 0.15, 0.01, 0.1)
	s.reverb(0.7, 3.2)
	return s


## Gün batımı bozkırı: ılık yel, otların hışırtısı, son toygarlar, uzakta yılkının kişnemesi ve obanın köpeği.
func gun_batimi() -> Synth:
	var s := Synth.new(36.0, true, 41)
	_wind(s, 280.0, 150.0, 0.8, 0.9)
	_wind(s, 2100.0, 900.0, 2.4, 0.22)
	for at: float in [2.4, 9.1, 9.7, 19.6, 26.2]:
		for i in s.rng.randi_range(3, 5):
			var pitch := s.rng.randf_range(2900.0, 4300.0)
			s.tone(at + i * 0.1, 0.07, pitch, pitch * 1.18, 0.011, 0.005, 0.05)
	s.voice(14.0, 1.3, [720.0, 910.0, 830.0, 610.0, 430.0], [[[900.0, 1500.0, 2600.0], 6.0, 1.0]], 0.032, 0.2, 0.6, 0.02, 0.3)
	for at: float in [30.4, 30.75, 31.5]:
		s.voice(at, 0.16, [430.0, 520.0, 380.0], [[[800.0, 1200.0], 4.0, 1.0]], 0.022, 0.01, 0.09, 0.03, 0.3)
	s.reverb(0.6, 3.0)
	return s


## Dağ eteği, şafak: kayalarda kesilen rüzgâr, sahipsiz kalmış koyunların çanı, bir karga.
func dag() -> Synth:
	var s := Synth.new(34.0, true, 31)
	_wind(s, 340.0, 260.0, 1.6, 1.0)
	_wind(s, 1100.0, 600.0, 5.0, 0.2)
	for at: float in [4.2, 4.9, 12.6, 13.1, 14.0, 25.3, 26.4]:
		for partial: float in [1.0, 2.71, 4.3]:
			s.tone(at, 0.5, 620.0 * partial, 616.0 * partial, 0.022 / partial, 0.002, 0.16)
	for at: float in [8.6, 9.2, 21.0]:
		s.voice(at, 0.34, [520.0, 470.0, 400.0], [[[900.0, 1600.0], 4.0, 1.0]], 0.035, 0.03, 0.12, 0.05, 0.5)
	s.reverb(0.6, 3.0)
	return s


## Tepegöz'ün mağarası: dağın içinde uyuyan devin ağır soluğu, damlayan su, uzakta kayan taş.
func magara() -> Synth:
	var s := Synth.new(30.0, true, 32)
	_wind(s, 90.0, 30.0, 1.2, 0.7)
	# Beş ağır soluk: alış gürültülü, veriş hırıltılı
	for i in 5:
		var at := i * 6.0 + 0.4
		s.noise(at, 2.2, 240.0, 420.0, 2.0, 0.16, 1.2, 0.5)
		s.voice(at + 2.6, 2.4, [52.0, 49.0, 44.0], [[[170.0, 420.0, 900.0], 4.0, 1.0]], 0.14, 0.5, 1.2, 0.03, 0.5)
	for at: float in [1.9, 5.3, 11.2, 11.9, 17.4, 23.8, 28.1]:
		var pitch := s.rng.randf_range(800.0, 1300.0)
		s.tone(at, 0.12, pitch * 0.8, pitch * 1.6, 0.06, 0.002, 0.03)
	for at: float in [9.1, 20.6]:
		for i in 7:
			s.noise(at + i * 0.11 + s.rng.randf() * 0.06, 0.05, 900.0 - i * 60.0, 400.0, 2.0, 0.07, 0.001, 0.02)
	s.reverb(0.85, 3.4)
	return s


## Ruh perdesinin sürekli uğultusu: cam gibi üst tınılar, altta hömey demi. Döngüdür.
func perde_ugultu() -> Synth:
	var s := Synth.new(4.0, true, 431)
	for part: Array in [[146.75, 0.5, 0.25], [220.25, 0.36, 0.5], [440.5, 0.2, 0.75], [587.25, 0.12, 1.25]]:
		s.tone(0.0, 4.0, part[0], part[0], part[1], 0.0001, 100000.0, [[1.0, 1.0], [2.0, 0.25], [3.0, 0.1]])
	return s
