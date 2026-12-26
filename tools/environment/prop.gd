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
const WHITE_HOT := Color("fff2c4")


func _init() -> void:
	rest = {wave = 0.0}


func fills_between() -> bool:
	return false


## Kareler dört yandan kırpılıp sıkı mı dizilsin (build_sprites.gd `_build_tight`)? Bütün karakterler böyledir; bunları
## character.gdshader boyar ve karenin tam yerini bilir (SpriteVisual). Nesnelerin gölgelendiricisi bütün kareye bakar.
func packs_tight() -> bool:
	return fills_between()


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


## Alev: yükselen gürültünün yırttığı damla biçimi. Dıştan içe kor, turuncu, sarı, akkor. wave 0–1 bir tam döngüdür.
func flame(canvas: Canvas, base: Vector2, size: Vector2, wave: float) -> void:
	for y in int(size.y * 1.35):
		var t := y / size.y
		var lean := sin((wave - t * 0.7) * TAU) * t * size.x * 0.13
		var half := size.x * 0.58 * (0.72 + 0.5 * sin(minf(t * 3.4, PI)) * (1.0 - t * 0.5)) * clampf(1.45 - t, 0.0, 1.0)
		for x in range(-ceili(size.x), ceili(size.x) + 1):
			var across := absf(x - lean) / maxf(half, 0.5)
			var tear := _rising(x / 3.6, y / 5.5, wave, 5, 1.0) * 0.65 + _rising(x / 1.9, y / 3.0, wave, 11, 5.0) * 0.35
			var heat := 1.12 - across * 0.8 - t * 0.72 + (tear - 0.5) * (0.55 + t * 1.5)
			if heat > 0.2:
				canvas.dot(base + Vector2(x, -y - 1), WHITE_HOT if heat > 1.02 and t < 0.5 else EMBER[3 if heat > 0.76 else 2 if heat > 0.5 else 1 if heat > 0.31 else 0])


## Aşağıdan yukarı akan yumuşak gürültü; bir döngüde turns hücre ilerleyip başa döner.
func _rising(x: float, y: float, wave: float, turns: int, salt: float) -> float:
	var row := y - wave * turns
	var cell := Vector2(floorf(x), floorf(row))
	var blend := Vector2(smoothstep(0.0, 1.0, x - cell.x), smoothstep(0.0, 1.0, row - cell.y))
	var corner := func(dx: int, dy: int) -> float: return noise(cell.x + dx + posmod(int(cell.y) + dy, turns) * 13.0, salt)
	return lerpf(lerpf(corner.call(0, 0), corner.call(1, 0), blend.x), lerpf(corner.call(0, 1), corner.call(1, 1), blend.x), blend.y)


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
