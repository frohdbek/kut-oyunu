extends "res://tools/sprites/rig.gd"
## Çevre nesnelerinin tabanı. Karakterlerden soluk renkler kullanır ki oyuncu ve düşman öne çıksın.

const TIMBER: Array[Color] = [Color("150e13"), Color("2f1f1d"), Color("4b3427"), Color("6d4f36")]
const CHAR: Array[Color] = [Color("0b090f"), Color("17131a"), Color("272027"), Color("3d3237")]
const FELT: Array[Color] = [Color("1d1a24"), Color("37323d"), Color("544d55"), Color("7a7171")]
const STONE: Array[Color] = [Color("16161f"), Color("2c2d39"), Color("464857"), Color("6b6e7e")]
const METAL: Array[Color] = [Color("12121a"), Color("262733"), Color("41434f"), Color("6f7280")]
const RED: Array[Color] = [Color("1f0a12"), Color("41121b"), Color("6b1d25"), Color("93332f")]
const BRASS: Array[Color] = [Color("2c1c12"), Color("60431f"), Color("9a7130"), Color("d3a850")]
const ROPE: Array[Color] = [Color("2c2727"), Color("4e453d"), Color("776a56"), Color("a09274")]
const LICHEN: Array[Color] = [Color("16211f"), Color("263632"), Color("3c5346"), Color("5d7a60")]
const EMBER: Array[Color] = [Color("5e1512"), Color("b23a17"), Color("ee7a22"), Color("ffc95c")]


func _init() -> void:
	rest = {wave = 0.0}


## Tek kare veya dalganın bir tam turu.
func animations() -> Dictionary:
	return {Idle = {fps = 1.0, loop = true, frames = [pose({})]}}


func waves(count: int, fps: float) -> Dictionary:
	var frames := []
	for i in count:
		frames.append(pose({wave = i / float(count)}))
	return {Idle = {fps = fps, loop = true, frames = frames}}


func noise(x: float, salt: float) -> float:
	return fposmod(sin(x * 127.1 + salt * 311.7) * 43758.5453, 1.0)


## Alev: tabanı geniş, tepesi dalgalanan dil. Dıştan içe kor, turuncu, sarı.
func flame(canvas: Canvas, base: Vector2, size: Vector2, wave: float) -> void:
	for layer: Array in [[1.0, 0], [0.82, 1], [0.6, 2], [0.36, 3]]:
		var scale: float = layer[0]
		for tongue: Array in [[0.0, 1.0, 0.0], [-0.42, 0.62, 0.37], [0.44, 0.7, 0.71]]:
			var flicker := 0.86 + 0.14 * sin((wave + tongue[2]) * TAU)
			var height: float = size.y * tongue[1] * scale * flicker
			for y in int(height):
				var t := y / height
				var width: float = size.x * 0.5 * scale * (1.0 - t) * (0.62 + 0.38 * sin(minf(t * 4.0, PI)))
				var lean := sin((wave * 2.0 + tongue[2] - t * 0.9) * TAU) * t * size.x * 0.16
				var middle: float = base.x + tongue[0] * size.x * 0.5 * (1.0 - t * 0.4) + lean
				for x in range(roundi(middle - width), roundi(middle + width) + 1):
					canvas.dot(Vector2(x, base.y - y - 1), EMBER[layer[1]])


## Ahşap kazık veya direk: kabuk çizgili, ışık sağdan.
func beam(canvas: Canvas, from: Vector2, to: Vector2, radius: float, ramp: Array[Color]) -> void:
	canvas.capsule(from, to, radius, radius * 0.92, ramp)
	var side := (to - from).normalized().orthogonal()
	for i in 4:
		var start := from.lerp(to, noise(i, from.x) * 0.8)
		canvas.line(start + side * (noise(i, from.y + 3.0) - 0.5) * radius, start.lerp(to, 0.22) + side * (noise(i, from.y + 3.0) - 0.5) * radius, ramp[1], true)


func rope_tie(canvas: Canvas, center: Vector2, half_width: float, rows: int) -> void:
	for y in rows:
		for x in range(-ceili(half_width), ceili(half_width) + 1):
			canvas.dot(center + Vector2(x, y - rows * 0.5), ROPE[1 + posmod(x + y, 2) + int(y == 0)])
