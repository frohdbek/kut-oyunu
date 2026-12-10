extends "res://tools/sprites/kuzgun.gd"
## Kara Kuş: Bayterek'in tepesindeki gök kuşu. Kuzgun'un iskeleti üç kat ayrıntıyla; kara tüyde kızıl altın
## parıltı, gözü altın. Yuvaya konar, kanatla savurur.

const NIGHT: Array[Color] = [Color("060509"), Color("120f18"), Color("241d2c"), Color("43364a")]


func _init() -> void:
	super()
	zoom = 3.0
	frame_size = Vector2i(208, 160)
	foot = Vector2(104, 150)


func draw(canvas: Canvas, p: Dictionary) -> void:
	super(canvas, p)
	# Göğüste altın tüy kenarı
	var center: Vector2 = Vector2(0, -p.lift)
	for i in 4:
		canvas.dot(center + Vector2(2 + i * 1.5, 2.5 - i * 0.4), Palette.GOLD[1 + i % 2], true)


func animations() -> Dictionary:
	var result := super()
	var landed := []
	for i in 4:
		landed.append(pose({flap = 0.15 + 0.1 * sin(i / 4.0 * TAU), lift = 8.0, tilt = 0.0}))
	result.Landed = {fps = 5.0, loop = true, frames = landed}
	result.Landed_move = {fps = 10.0, loop = true, frames = landed}
	result.wing_windup = {fps = 6.0, loop = false, frames = [pose({flap = 1.0, lift = 9.0, tilt = -15.0}), pose({flap = 1.0, lift = 10.0, tilt = -25.0})]}
	result.wing_active = {fps = 10.0, loop = false, frames = [pose({flap = 0.0, lift = 8.0, tilt = 15.0}), pose({flap = 0.0, lift = 8.0, tilt = 20.0})]}
	result.wing_recovery = {fps = 8.0, loop = false, frames = [pose({flap = 0.3, lift = 8.0, tilt = 5.0}), pose({flap = 0.2, lift = 8.0})]}
	return result
