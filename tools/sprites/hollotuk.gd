extends "res://tools/environment/prop.gd"
## Hollotuk: hortumun içindeki ruh. Dönen toz ve yaprak hunisi; ortasında belli belirsiz bir iye yüzü.
## Ruh gözüyle iye açık seçik görünür (sahnede ayrı boyanır).

const DUST: Array[Color] = [Color("2a2a33"), Color("4c4c58"), Color("7c7b84"), Color("b2afb0")]
const LEAF: Array[Color] = [Color("3a3a1c"), Color("6b6a2c"), Color("9c9442")]
const CORE: Array[Color] = [Color("1e3550"), Color("4a78a8"), Color("8cc0e8"), Color("e0f4ff")]


func _init() -> void:
	super()
	frame_size = Vector2i(56, 72)
	foot = Vector2(28, 68)
	rest = {wave = 0.0, power = 1.0}


func draw(canvas: Canvas, p: Dictionary) -> void:
	var power: float = p.power
	var height := 56.0 * power
	# Huni: alttan dar, üstten geniş halkalar; her halka dönüşle kayar
	for i in 14:
		var t := i / 13.0
		var y := -t * height
		var width := lerpf(3.0, 16.0, t * t) * (0.6 + power * 0.4)
		var spin: float = p.wave * TAU + t * 5.0
		var sway := sin(spin * 0.5 + t * 2.0) * 3.0 * t
		var tone := DUST[1 + (i + int(p.wave * 8.0)) % 3]
		var left := Vector2(-width + sway, y)
		var right := Vector2(width + sway, y)
		canvas.line(left + Vector2(0, sin(spin) * 1.5), right + Vector2(0, -sin(spin) * 1.5), tone)
		canvas.line(left + Vector2(0, sin(spin) * 1.5 + 1.0), right + Vector2(0, -sin(spin) * 1.5 + 1.0), DUST[0])
	# Savrulan yapraklar ve çakıl
	for i in 6:
		var t := fposmod(i / 6.0 + p.wave, 1.0)
		var angle: float = t * TAU * 2.0 + i
		var at := Vector2(cos(angle) * lerpf(5.0, 17.0, t), -t * height)
		canvas.dot(at, LEAF[i % 3] if i % 2 == 0 else DUST[3])
	# Ortadaki iye: iki göz ve soluk bir yüz
	if power > 0.3:
		var core := Vector2(sin(p.wave * TAU) * 1.0, -height * 0.45)
		canvas.ellipse(core, Vector2(3.0, 4.0), CORE)
		canvas.dot(core + Vector2(-1, -1), CORE[3])
		canvas.dot(core + Vector2(1, -1), CORE[3])
	# Ayaktaki toz
	canvas.ellipse(Vector2(0, -1), Vector2(9.0 * power + 3.0, 2.0), DUST)


func fills_between() -> bool:
	return true


func animations() -> Dictionary:
	var spin := []
	for i in 6:
		spin.append(pose({wave = i / 6.0}))
	var slow := []
	for i in 4:
		slow.append(pose({wave = i / 4.0, power = 0.55}))
	var gone := []
	for i in 4:
		gone.append(pose({wave = i / 4.0, power = lerpf(0.5, 0.05, i / 3.0)}))
	return {
		Idle = {fps = 14.0, loop = true, frames = spin},
		Chase = {fps = 18.0, loop = true, frames = spin},
		Hurt = {fps = 14.0, loop = true, frames = spin},
		gust_windup = {fps = 14.0, loop = false, frames = spin.slice(0, 2)},
		gust_active = {fps = 14.0, loop = false, frames = spin.slice(2, 4)},
		gust_recovery = {fps = 14.0, loop = false, frames = spin.slice(4, 6)},
		Stunned = {fps = 8.0, loop = true, frames = slow},
		Dead = {fps = 8.0, loop = false, frames = gone},
	}
