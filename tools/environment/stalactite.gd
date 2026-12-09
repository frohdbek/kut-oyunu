extends "res://tools/environment/prop.gd"
## Tavandan sarkan sivri taş. Çizimde ayak noktası ucun hizasıdır; sahnede tepesi tavana oturur.

const ROCK: Array[Color] = [Color("17141a"), Color("2f2a2f"), Color("4b4448"), Color("756b69")]


func _init() -> void:
	super()
	frame_size = Vector2i(22, 46)
	foot = Vector2(11, 44)


func draw(canvas: Canvas, _p: Dictionary) -> void:
	var top := -42.0
	canvas.cloth(PackedVector2Array([Vector2(-8, top), Vector2(-5, top + 14), Vector2(-1, top + 30), Vector2(0, -1), Vector2(2, top + 28), Vector2(6, top + 12), Vector2(8, top)]), ROCK, 2)
	canvas.cloth(PackedVector2Array([Vector2(-8, top), Vector2(-5, top + 12), Vector2(-3, top)]), [ROCK[2], ROCK[3], ROCK[3], ROCK[3]])
	for i in 5:
		canvas.line(Vector2(-4 + i * 2, top + 2), Vector2(-2 + i, top + 12 + i * 3), ROCK[1 if i % 2 else 0], true)
	canvas.dot(Vector2(0, -2), Palette.BONE[2], true) # Ucundaki damla
