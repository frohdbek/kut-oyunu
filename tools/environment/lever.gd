extends "res://tools/environment/prop.gd"
## Kol: taşa gömülü kalın kazık, ucunda demir halkalı tutamak. Idle yukarıda, Pulled aşağıda.


func _init() -> void:
	super()
	frame_size = Vector2i(32, 40)
	foot = Vector2(16, 36)
	rest = {wave = 0.0, pulled = 0.0}


func animations() -> Dictionary:
	return {
		Idle = {fps = 1.0, loop = true, frames = [pose({pulled = 0.0})]},
		Pulled = {fps = 1.0, loop = true, frames = [pose({pulled = 1.0})]},
	}


func draw(canvas: Canvas, p: Dictionary) -> void:
	# Taş yuva
	canvas.ellipse(Vector2(0, -3), Vector2(8, 4), STONE)
	canvas.line(Vector2(-6, -4), Vector2(6, -4), STONE[0], true)
	# Kol: yukarıda sola yatık, çekilince sağa düşer
	var angle := lerpf(-0.55, 0.9, p.pulled)
	var tip := Vector2(0, -5) + Vector2(sin(angle), -cos(angle)) * 20.0
	canvas.capsule(Vector2(0, -5), tip, 2.0, 1.6, TIMBER)
	canvas.ellipse(tip, Vector2(2.6, 2.6), METAL)
	canvas.dot(tip + Vector2(-1, -1), METAL[3])
	# Bağlı ip: kapıya giden
	canvas.line(Vector2(0, -5), Vector2(-12, -4), ROPE[2], true)
	canvas.outline()
