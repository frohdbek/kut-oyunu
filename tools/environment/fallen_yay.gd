extends "res://tools/environment/prop.gd"
## Kurganın ölüsünün göğsünde duran yay; yanında boş sadak.

const Bow := preload("res://tools/sprites/bow.gd")


var kind := "" ## "kirik": Gözcü Sırtı'nın Kırık Yay'ı


func _init() -> void:
	super()
	frame_size = Vector2i(48, 40)
	foot = Vector2(24, 36)


func draw(canvas: Canvas, p: Dictionary) -> void:
	canvas.ellipse(Vector2(0, 0), Vector2(12, 3), STONE)
	Bow.draw(canvas, Vector2(-1, -10), Vector2(0.35, 1).normalized(), 0.0, Vector2.INF, kind == "kirik")
	canvas.capsule(Vector2(8, -2), Vector2(12, -11), 2.0, 2.4, Palette.LEATHER)
	canvas.dot(Vector2(12, -12 - int(p.wave * 2.0) % 2), Palette.CRIMSON[2])


func animations() -> Dictionary:
	return waves(6, 4.0)
