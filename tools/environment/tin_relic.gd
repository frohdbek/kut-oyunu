extends "res://tools/environment/prop.gd"
## Ata tılsımı: altın halkada gök taşı, ucunda kızıl püskül.


func _init() -> void:
	super()
	frame_size = Vector2i(24, 32)
	foot = Vector2(12, 14)
	rest = {wave = 0.0, airborne = true}


func draw(canvas: Canvas, _p: Dictionary) -> void:
	for x: float in [-2.0, 0.0, 2.0]:
		canvas.line(Vector2(x, 7), Vector2(x * 1.4, 14), Palette.CRIMSON[2 if x == 0.0 else 3])
	canvas.ellipse(Vector2.ZERO, Vector2(7.5, 7.5), Palette.GOLD)
	canvas.ellipse(Vector2.ZERO, Vector2(4.6, 4.6), Palette.SKY)
	canvas.dot(Vector2(1, -2), Color("eefaff"))
	canvas.line(Vector2(0, -10), Vector2(0, -8), Palette.GOLD[2])
