extends "res://tools/environment/prop.gd"
## Ruh mührü: dört koçboynuzu ve ortalarında düğüm.


func _init() -> void:
	super()
	frame_size = Vector2i(32, 32)
	foot = Vector2(16, 16)
	rest = {wave = 0.0, airborne = true}


func draw(canvas: Canvas, _p: Dictionary) -> void:
	for side: float in [-1.0, 1.0]:
		for flip: float in [-1.0, 1.0]:
			for i in 40:
				var t := i / 39.0
				var curl := Vector2.from_angle(t * 5.0 - PI * 0.75) * (5.0 - t * 3.6)
				canvas.dot((Vector2(6.0, 5.0) + curl) * Vector2(side, flip), Palette.SKY[2 if t > 0.6 else 3])
	for x in range(-2, 3):
		for y in range(-2, 3):
			if absi(x) + absi(y) <= 2:
				canvas.dot(Vector2(x, y), Color("eefaff") if absi(x) + absi(y) < 2 else Palette.SKY[2])
