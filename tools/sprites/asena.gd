extends "res://tools/sprites/kurt.gd"
## Asena: gök tüylü bozkurt. Kutsal ağacın yanında oturur, ışıktan belirir ve ışığa karışır.

const RUFF: Array[Color] = [Palette.SKY[1], Color("8fbcdc"), Palette.SKY[3], Color("f2fcff")]


func _init() -> void:
	super()
	fur_ramp = Palette.SKY
	far_ramp = [Palette.SKY[0], Palette.SKY[0], Palette.SKY[1], Palette.SKY[2]]
	eye_colors = [Palette.GOLD[3], Color("fffbe6")]


## Yere yayılıp öne kıvrılan dolgun kuyruk
func _tail(canvas: Canvas, p: Dictionary) -> void:
	var swing: float = (p.tail - 168.0) * 0.12
	var points := [p.rump + Vector2(-3, 3), Vector2(-16, -4), Vector2(-23, -6 - swing), Vector2(-27, -12 - swing * 2.0)]
	canvas.merged([[points[0], points[1], 2.4, 3.6], [points[1], points[2], 3.6, 3.8], [points[2], points[3], 3.8, 0.8]], fur_ramp, fur_ramp[0])
	canvas.merged([[points[2] + Vector2(-1.5, -2.5), points[3], 2.4, 0.8]], RUFF, RUFF[0])
	for i in 4:
		canvas.line(points[1] + Vector2(-i * 2.5, -1 + i % 2), points[1] + Vector2(-3 - i * 2.5, -i % 2), fur_ramp[1], true)


## Göğüsten aşağı dökülen açık renk yele
func _body(canvas: Canvas, p: Dictionary) -> void:
	super(canvas, p)
	var throat: Vector2 = p.chest + p.head + Vector2(0.5, 4)
	var locks := []
	for i in 5:
		var t := i / 4.0
		var from := throat.lerp(p.chest + Vector2(1, -1), t) + Vector2(1.5 - t * 2.0, 0)
		locks.append([from, from + Vector2(3.4 - t * 2.4, 5.5 + (i % 2) * 2.0), 2.6, 0.6])
	canvas.merged(locks, RUFF, RUFF[0])


func animations() -> Dictionary:
	var sitting := pose({
		chest = Vector2(5, -18.5), rump = Vector2(-7, -8), head = Vector2(6, -10), head_angle = -4.0,
		front_near = Vector2(6, 0), front_far = Vector2(10, 0), back_near = Vector2(-2, 0), back_far = Vector2(2, 0),
		tail = 168.0, bristle = 2.4,
	})
	var howling := pose({chest = Vector2(4, -19.5), head = Vector2(5, -11), head_angle = -58.0, jaw = 18.0, bristle = 3.4}, sitting)
	var seated := _breathing(sitting)
	return {
		Sit = {fps = 5.0, loop = true, frames = seated},
		Appear = {fps = 9.0, loop = false, frames = _materialize(sitting, [0.95, 0.8, 0.62, 0.42, 0.22, 0.08])},
		Vanish = {fps = 9.0, loop = false, frames = _materialize(sitting, [0.1, 0.28, 0.48, 0.68, 0.85, 0.96])},
		Howl = {fps = 7.0, loop = false, frames = [
			blend(sitting, howling, 0.4), blend(sitting, howling, 0.8), howling, pose({jaw = 26.0}, howling),
			pose({jaw = 24.0, head_angle = -61.0}, howling), pose({jaw = 26.0}, howling), pose({jaw = 22.0, head_angle = -60.0}, howling),
			pose({jaw = 16.0}, howling), blend(howling, sitting, 0.5), sitting,
		]},
	}


func _breathing(base: Dictionary) -> Array:
	var frames := []
	for i in 8:
		var breath := (1.0 - cos(i / 8.0 * TAU)) * 0.45
		frames.append(pose({
			chest = base.chest + Vector2(0, -breath), head = base.head + Vector2(0, -breath * 0.4),
			tail = base.tail + sin(i / 8.0 * TAU) * 9.0, bristle = base.bristle + breath,
		}, base))
	return frames


func _materialize(base: Dictionary, amounts: Array) -> Array:
	return amounts.map(func(amount: float) -> Dictionary: return pose({dissolve = amount}, base))
