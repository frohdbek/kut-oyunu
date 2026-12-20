extends "res://tools/environment/prop.gd"
## Kam yeteneklerinin çizimleri: alazlama alevi, ayı tözü, yel hortumu. Hepsi kendi ışır, ışık almaz.

const BEAR: Array[Color] = [Color("1a100c"), Color("3a2418"), Color("62402a"), Color("946846")]
const PAW: Array[Color] = [Color("120b09"), Color("2a1912"), Color("47301f"), Color("6d4c34")]
const AIR: Array[Color] = [Color("5d7f94"), Color("8fb2c4"), Color("c4dde6"), Color("f4fcff")]

const SIZES := { ## kare, ayak
	alaz_alev = [Vector2i(28, 44), Vector2(14, 43)], ayi_tozu = [Vector2i(112, 96), Vector2(50, 92)],
	kam_hortumu = [Vector2i(72, 88), Vector2(36, 86)],
}

var kind := "alaz_alev":
	set(value):
		kind = value
		frame_size = SIZES[value][0]
		foot = SIZES[value][1]


func _init() -> void:
	super()
	is_lit = false
	kind = "alaz_alev"


func animations() -> Dictionary:
	if kind != "ayi_tozu":
		return waves(8, 14.0 if kind == "alaz_alev" else 16.0)
	var calm := []
	for i in 6:
		calm.append(pose({wave = i / 6.0, reach = 0.0, jaw = 0.25}))
	return {
		Idle = {fps = 6.0, loop = true, frames = calm},
		Claw = {fps = 14.0, loop = false, frames = [
			pose({wave = 0.0, reach = -0.6, jaw = 0.6}), pose({wave = 0.0, reach = 0.5, jaw = 1.0}),
			pose({wave = 0.0, reach = 1.0, jaw = 1.0}), pose({wave = 0.0, reach = 0.8, jaw = 0.8}),
			pose({wave = 0.0, reach = 0.3, jaw = 0.4}),
		]},
	}


func draw(canvas: Canvas, p: Dictionary) -> void:
	match kind:
		"alaz_alev":
			flame(canvas, Vector2(0, 0), Vector2(10, 29), p.wave)
		"ayi_tozu":
			_bear(canvas, p)
		"kam_hortumu":
			_twister(canvas, p.wave)


## Alp'in ardında dikilen ayı: belden aşağısı dumana karışır. Sağa bakar; pençe öne savrulur.
func _bear(canvas: Canvas, p: Dictionary) -> void:
	var breath := sin(p.wave * TAU) * 0.8
	var hip := Vector2(-8, -26)
	var chest := Vector2(-4 + p.reach * 3.0, -50 + breath)
	var head := chest + Vector2(13, -17)
	canvas.merged([[chest + Vector2(6, 2), chest + Vector2(17, 13), 6.5, 5.0], [chest + Vector2(17, 13), chest + Vector2(22, 22), 5.0, 4.5]], PAW, PAW[0])
	canvas.merged([[hip, chest, 14.0, 17.0], [chest, head + Vector2(-3, 1), 14.0, 9.0], [hip, hip + Vector2(-2, 10), 13.0, 8.0]], BEAR, BEAR[0])
	for i in 34: # Post
		var at := hip.lerp(chest, noise(i, 2.0)) + Vector2(lerpf(-14.0, 11.0, noise(i, 3.0)), lerpf(-12.0, 12.0, noise(i, 4.0)))
		canvas.line(at, at + Vector2(-1.5, 4), BEAR[1 if i % 3 else 3], true)
	for ear: Vector2 in [Vector2(-6, -8), Vector2(2, -9)]:
		canvas.ellipse(head + ear, Vector2(3.4, 3.6), BEAR)
		canvas.ellipse(head + ear + Vector2(0.4, 0.8), Vector2(1.6, 1.8), PAW)
	canvas.ellipse(head, Vector2(10.0, 8.8), BEAR)
	canvas.merged([[head + Vector2(6, 2), head + Vector2(15, 3), 5.0, 3.4]], BEAR, BEAR[0])
	canvas.capsule(head + Vector2(5, 6 + p.jaw * 3.0), head + Vector2(12, 7.5 + p.jaw * 4.5), 2.6, 1.8, PAW)
	if p.jaw > 0.4:
		canvas.line(head + Vector2(7, 6), head + Vector2(13, 6.5), RED[2])
		for x: float in [8.0, 11.0, 14.0]:
			canvas.line(head + Vector2(x, 5), head + Vector2(x, 7), Palette.BONE[3])
	canvas.ellipse(head + Vector2(17, 1), Vector2(2.0, 1.6), PAW)
	canvas.dot(head + Vector2(6, -2), EMBER[3])
	canvas.dot(head + Vector2(7, -2), EMBER[3])
	canvas.dot(head + Vector2(6, -1), EMBER[2])
	# Yakın pençe: kalkar, öne iner
	var shoulder := chest + Vector2(-4, -4)
	var paw := shoulder + Vector2(6, 24).lerp(Vector2(34, 10), maxf(p.reach, 0.0)) + Vector2(-8, -30) * maxf(-p.reach, 0.0)
	var elbow := shoulder.lerp(paw, 0.5) + Vector2(-4, 3)
	canvas.merged([[shoulder, elbow, 9.0, 7.0], [elbow, paw, 7.0, 6.0]], BEAR, BEAR[0])
	for i in 4:
		var root := paw + Vector2(3.5, -4.0 + i * 2.6)
		canvas.line(root, root + Vector2(5.0, 2.0), Palette.BONE[3])
	canvas.outline()
	# Duman: gövde aşağı doğru seyrelir
	for x in range(-40, 50):
		for y in range(-30, 1):
			var t := (y + 30.0) / 30.0
			if noise(floorf(x / 2.0) + floorf(y / 2.0) * 57.0, 9.0) < t * 1.25:
				canvas.dot(Vector2(x, y), Color.TRANSPARENT)


## Yere yakın yürüyen ince hortum: halkalar dönerken yana kayar.
func _twister(canvas: Canvas, wave: float) -> void:
	for i in 26:
		var t := i / 25.0
		var y := -2.0 - t * 76.0
		var half := lerpf(5.0, 27.0, pow(t, 1.25))
		var sway := sin((wave + t * 1.2) * TAU) * lerpf(1.0, 5.0, t)
		var turn := (wave * (2.0 if i % 2 else 1.0) + noise(i, 5.0)) * TAU
		for k in int(half * 3.2):
			var angle := turn + k / (half * 3.2) * TAU * 0.62
			var at := Vector2(sway + cos(angle) * half, y + sin(angle) * half * 0.22)
			var near := sin(angle) > 0.0
			var tone := clampi(int(k / (half * 3.2) * 4.0), 0, 3)
			canvas.dot(at, AIR[tone if near else maxi(tone - 2, 0)])
