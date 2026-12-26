extends "res://tools/environment/prop.gd"
## Tepegöz'ün ölümü olan kılıç, mağaranın kayasına gömülü (OT-144). Merkez (0, 0) kayadaki yarığın ağzıdır.
## Duvar0–Duvar2: çözülen bağ sayısı; her bağda kılıç biraz daha çıkar, yarık genişler, harflerin üçte biri daha yanar.
## Duvar3: titreyen, çıkmak üzere olan kılıç. Bos: kılıcı alınmış yarık. Cikan: kayadan sıyrılmış, havada duran kılıç.

const STEEL: Array[Color] = [Color("12141c"), Color("4d5a6e"), Color("a3b4c4"), Color("f0f8fa")]
const SLAB: Array[Color] = [Color("0e0a0e"), Color("221a1d"), Color("352a2b"), Color("4f413d")]
const LIGHT: Array[Color] = [Color("2f5482"), Color("6296c2"), Color("9fe8ff"), Color("e8fbff")]
const HOLLOW: Array[Color] = [Color("050409"), Color("050409"), Color("0c0a14"), Color("0c0a14")]
const DORMANT: Array[Color] = [Color("12141c"), Color("2f5482"), Color("2f5482"), Color("6296c2")] ## Uyuyan taşın rengi
const BLADE := 58.0 ## Balçaktan uca
const SHOWN: Array[float] = [24.0, 31.0, 38.0, 45.0] ## Bağ çözüldükçe kayanın dışında kalan namlu


func _init() -> void:
	super()
	frame_size = Vector2i(112, 136)
	foot = Vector2(56, 88)
	rest = {wave = 0.0, step = 0, sword = true, free = false, airborne = true} # Kaya yarığın altına da iner
	glow_colors = [LIGHT[2], LIGHT[3]]


func animations() -> Dictionary:
	var result := {Bos = {fps = 1.0, loop = true, frames = [pose({sword = false, step = 3})]}}
	for step in 4:
		var frames := []
		for i in 6:
			frames.append(pose({step = step, wave = i / 6.0}))
		result["Duvar%d" % step] = {fps = 6.0 if step < 3 else 14.0, loop = true, frames = frames}
	var free := []
	for i in 6:
		free.append(pose({free = true, step = 3, wave = i / 6.0}))
	result.Cikan = {fps = 10.0, loop = true, frames = free}
	return result


func draw(canvas: Canvas, p: Dictionary) -> void:
	if p.free:
		_sword(canvas, Vector2(0, -BLADE), BLADE, p)
		return
	_slab(canvas, p)
	if p.sword:
		var shake := (1.0 if int(p.wave * 6.0) % 2 else -1.0) if p.step == 3 else 0.0
		_sword(canvas, Vector2(shake, -SHOWN[p.step]), SHOWN[p.step] + 2.0, p)
	_mouth(canvas, p)


## Duvardan çıkan yassı kaya; ortası kılıcın girdiği yarıkla çatlamış, çevresine eski harfler kazılmış.
func _slab(canvas: Canvas, p: Dictionary) -> void:
	canvas.merged([[Vector2(-22, 12), Vector2(20, 10), 19.0, 20.0], [Vector2(-30, 22), Vector2(28, 24), 15.0, 14.0],
			[Vector2(-10, 30), Vector2(12, 32), 13.0, 12.0], [Vector2(-14, -2), Vector2(12, -4), 10.0, 11.0]], SLAB, SLAB[0])
	for i in 26:
		var spot := Vector2((noise(i, 1.0) - 0.5) * 76.0, 2.0 + noise(i, 2.0) * 34.0)
		canvas.line(spot, spot + Vector2(3.0 + noise(i, 3.0) * 4.0, 1.0), SLAB[3 if i % 3 == 0 else 1], true)
	# Kazınmış harfler: yarığın iki yanında yay çizer
	for i in 10:
		var turn := lerpf(0.35, PI - 0.35, i / 9.0)
		var at := Vector2(cos(turn) * 30.0, 6.0 + sin(turn) * 24.0)
		var lit: bool = i < p.step * 3 + int(p.step == 3)
		var tone := LIGHT[2 if lit else 0] if lit else SLAB[0]
		canvas.line(at + Vector2(0, -2.5), at + Vector2(0, 2.5), tone, true)
		canvas.line(at + Vector2(0, -2.5 if i % 2 else 0.0), at + Vector2(2.4 if i % 3 else -2.4, 0.5 if i % 2 else 2.0), tone, true)
	# Çatlaklar: her bağda uzar, içinden ışık sızar
	var ways: Array[Vector2] = [Vector2(-0.95, 0.35), Vector2(0.9, 0.5), Vector2(-0.45, 1.0), Vector2(0.35, 1.0), Vector2(-1.0, -0.2), Vector2(1.0, -0.15)]
	for i in 2 + p.step + int(p.step == 3):
		var from := Vector2(0, 2)
		for j in 3 + p.step * 2:
			var to := from + ways[i].rotated((noise(i * 7 + j, 4.0) - 0.5) * 1.1) * 4.2
			canvas.line(from, to, SLAB[0], true)
			if p.step > 0 and j < 2 + p.step:
				canvas.line(from, to, LIGHT[1 if (j + int(p.wave * 6.0)) % 3 else 2], true)
			from = to


## Yarığın ağzı: namluyu örten kırık dudak.
func _mouth(canvas: Canvas, p: Dictionary) -> void:
	var wide: float = 6.0 + p.step * 1.2
	if not p.sword:
		canvas.capsule(Vector2(0, 0), Vector2(1, 16), 4.2, 1.2, HOLLOW)
	for side: float in [-1.0, 1.0]:
		canvas.capsule(Vector2(side * wide, -1.0), Vector2(side * (wide + 4.0), 2.0), 3.0, 2.4, SLAB)
		canvas.capsule(Vector2(side * (wide - 2.0), 2.5), Vector2(side * (wide + 2.0), 5.0), 2.4, 2.0, SLAB)
	if p.sword:
		canvas.capsule(Vector2(-3.0, 3.5), Vector2(3.5, 4.0), 2.6, 2.4, SLAB)


## guard: balçağın yeri. Kabza yukarıda, namlu aşağıda.
func _sword(canvas: Canvas, guard: Vector2, length: float, p: Dictionary) -> void:
	var at := func(x: float, y: float) -> Vector2: return guard + Vector2(x, y)
	var tip: float = 9.0 if p.free else 0.0
	canvas.merged([[at.call(0, 2), at.call(0, length - tip), 4.6, 3.9]] + ([[at.call(0, length - tip), at.call(0.5, length), 3.6, 0.5]] if p.free else []), STEEL, STEEL[0])
	canvas.line(at.call(-3, 4), at.call(-3, length - tip), STEEL[3])
	canvas.line(at.call(0, 3), at.call(0, length - tip), STEEL[1])
	canvas.line(at.call(1, 3), at.call(1, length - tip), STEEL[1])
	var letters := int(length / 6.0)
	for i in letters:
		var y := 6.0 + i * 6.0
		var lit: bool = i < letters * p.step / 3
		var tone := LIGHT[3] if lit else STEEL[0]
		canvas.line(at.call(0, y), at.call(0, y + 3), tone)
		canvas.dot(at.call(1.4 if i % 2 else -1.4, y + (1 if i % 3 else 2)), tone)
	# Balçak: koçboynuzu; kabza: deri örgü; başında kurt dişi
	canvas.capsule(at.call(-10, 0), at.call(10, 0), 2.6, 2.6, BRASS)
	for side: float in [-1.0, 1.0]:
		canvas.capsule(at.call(side * 10, 0), at.call(side * 13, 4), 2.2, 1.6, BRASS)
		canvas.capsule(at.call(side * 13, 4), at.call(side * 10.5, 6), 1.6, 0.9, BRASS)
	canvas.ellipse(at.call(0, 0), Vector2(3.0, 3.0), LIGHT if p.step > 0 else DORMANT)
	canvas.capsule(at.call(0, -4), at.call(0, -14), 2.6, 2.2, Palette.LEATHER)
	for i in 4:
		canvas.line(at.call(-2, -5 - i * 3), at.call(2, -4 - i * 3), BRASS[3])
	canvas.ellipse(at.call(0, -17), Vector2(3.6, 3.4), BRASS)
	canvas.capsule(at.call(0, -19), at.call(1.5, -23), 1.6, 0.6, Palette.BONE)


func draw_light(canvas: Canvas, p: Dictionary) -> void:
	if not p.sword or p.step == 0:
		return
	var top := -BLADE if p.free else -SHOWN[p.step]
	for i in 3 + p.step * 3: # Namludan yükselen ışık taneleri
		var rise := fposmod(p.wave + noise(i, 5.0), 1.0)
		var x := (noise(i, 6.0) - 0.5) * 22.0
		canvas.dot(Vector2(x, lerpf(0.0, top - 10.0, rise)), LIGHT[3 if rise < 0.4 else 2] if rise < 0.8 else LIGHT[1])
