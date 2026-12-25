extends "res://tools/environment/prop.gd"
## Bayterek'in yaratıklarının dekoru: Kara Tiyin'in yıldırım yemiş kovuğu, attığı kor kozalak, Abırga'nın dala dolanan
## boğumu ve gövdesinin dokusu.

const Tiyin := preload("res://tools/sprites/tiyin.gd")
const Abirga := preload("res://tools/sprites/abirga.gd")

const SIZES := { ## kare, ayak
	kovuk = [Vector2i(64, 64), Vector2(32, 58)], kozalak = [Vector2i(24, 24), Vector2(12, 12)],
	yumak = [Vector2i(96, 72), Vector2(46, 50)], deri = [Vector2i(16, 16), Vector2(0, 8)],
}

var kind := "kovuk":
	set(value):
		kind = value
		frame_size = SIZES[value][0]
		foot = SIZES[value][1]


func _init() -> void:
	super()
	zoom = 1.0
	rest = {wave = 0.0, airborne = true}
	kind = "kovuk"


func animations() -> Dictionary:
	return waves(4, 12.0) if kind == "kozalak" else super()


func draw(canvas: Canvas, p: Dictionary) -> void:
	match kind:
		"kovuk":
			_hollow(canvas)
		"kozalak":
			var embers: RefCounted = Tiyin.new()
			embers.cone(canvas, Vector2.ZERO, p.wave)
			for i in 4:
				canvas.dot(Vector2(-7 - i * 1.4, -3 + noise(i, floorf(p.wave * 4.0)) * 6.0), EMBER[3 - i % 2])
		"yumak":
			_coil(canvas)
		"deri":
			_skin(canvas)


## Yıldırımın yardığı ak kayın kütüğü; kovuğunun kıyısı kömür, içi kara.
func _hollow(canvas: Canvas) -> void:
	var bark: Array[Color] = Abirga.SKIN
	for root: float in [-1.0, 1.0]:
		canvas.capsule(Vector2(root * 8, -9), Vector2(root * 21, -1), 6.0, 2.4, bark)
	canvas.merged([[Vector2(0, -2), Vector2(0, -26), 16.0, 14.5]], bark, bark[0])
	for spike: Array in [[-11, -34, -14, -44], [-4, -36, -5, -42], [5, -36, 7, -50], [11, -33, 13, -40]]: # Kırık tepe
		canvas.capsule(Vector2(spike[0], spike[1]), Vector2(spike[2], spike[3]), 4.0, 0.7, CHAR if spike[0] > 0 else bark)
	for i in 11:
		var at := Vector2(-13 + noise(i, 2.0) * 24.0, -34 + noise(i, 7.0) * 30.0)
		canvas.line(at, at + Vector2(3.5, 0.5), bark[0], true)
	canvas.ellipse(Vector2(0.5, -21), Vector2(10.6, 12.4), CHAR)
	canvas.ellipse(Vector2(1, -20.5), Vector2(8.2, 10.0), [Color("060407"), Color("060407"), Color("0a070b"), Color("120c10")] as Array[Color])
	for i in 6: # Kıyıda sönmeyen köz
		var at := Vector2(0.5, -21) + Vector2.from_angle(i * 1.05 + 0.4) * Vector2(9.8, 11.6)
		canvas.dot(at, EMBER[1 + i % 3])
	canvas.line(Vector2(6, -33), Vector2(3, -46), EMBER[1], true)


## Dalın üstünden aşan boğumlar; foot dalın alt kıyısıdır.
func _coil(canvas: Canvas) -> void:
	for i in 4:
		var x := -26.0 + i * 15.0
		var parts := []
		for k in 9:
			var t := k / 8.0
			parts.append(Vector2(x + t * 13.0, -36.0 + t * 38.0 + sin(t * PI) * 3.0))
		var links := []
		for k in 8:
			links.append([parts[k], parts[k + 1], 7.4 - absf(k - 3.5) * 0.4, 7.4 - absf(k - 3.0) * 0.4])
		canvas.merged(links, Abirga.SKIN, Abirga.SKIN[0])
		for k in 4:
			var at: Vector2 = parts[1 + k * 2] + Vector2(-2 + noise(k, i) * 3.0, -3 + noise(i, k) * 5.0)
			canvas.line(at, at + Vector2(3, 0.6), Abirga.SKIN[0], true)
	canvas.capsule(Vector2(28, 0), Vector2(41, 10), 4.6, 1.0, Abirga.SKIN) # Kuyruk ucu


## Boyuna döşenen gövde dokusu: iki kıyısı kara, altı karın pulları.
func _skin(canvas: Canvas) -> void:
	for x in 16:
		for y in range(-8, 8):
			var t := (y + 8) / 15.0
			var ramp: Array[Color] = Abirga.UNDER if t > 0.68 else Abirga.SKIN
			var tone := 3 if t > 0.2 and t < 0.42 else 2 if t > 0.1 and t < 0.75 else 1
			if y in [-8, 7]:
				canvas.dot(Vector2(x, y), Color("0a0912"))
				continue
			if t > 0.68 and x % 4 == 0:
				tone = 0
			elif t < 0.66 and posmod(x + y * 2, 8) == 0:
				tone = maxi(tone - 1, 0)
			canvas.dot(Vector2(x, y), ramp[tone])
	for notch: Array in [[2, -4, 4], [9, -1, 5], [5, 1, 3]]:
		canvas.line(Vector2(notch[0], notch[1]), Vector2(notch[0] + notch[2], notch[1]), Abirga.SKIN[0])
