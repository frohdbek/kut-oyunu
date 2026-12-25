extends "res://tools/environment/prop.gd"
## Kara ulak: Aldaçı'nın parmağının gösterdiği yere yolladığı ölü yüzü; ardında kara örtü parçaları sürünür [SERBEST].

const Aldaci := preload("res://tools/sprites/aldaci.gd")
const SMOKE: Array[Color] = [Color("0b1410"), Color("1d3527"), Color("3c6b45"), Color("7fb56a")]


func _init() -> void:
	super()
	zoom = 1.35
	frame_size = Vector2i(58, 32)
	foot = Vector2(40, 16)
	is_lit = false


func draw(canvas: Canvas, p: Dictionary) -> void:
	for i in 4:
		var y := -4.5 + i * 3.0
		var wave := sin((p.wave - i * 0.21) * TAU)
		canvas.merged([[Vector2(-1, y * 0.7), Vector2(-9, y + wave * 1.6), 3.0, 1.9], [Vector2(-9, y + wave * 1.6), Vector2(-17 - (i % 2) * 5, y * 1.2 - wave * 2.4), 1.9, 0.3]], SMOKE, SMOKE[0])
	canvas.ellipse(Vector2(0, 0), Vector2(6.8, 6.3), SMOKE)
	canvas.merged([[Vector2(1.5, -1.6), Vector2(4.0, 2.6), 3.9, 2.7]], Aldaci.MASK, Aldaci.MASK[0])
	for x: float in [1.0, 4.0]:
		canvas.line(Vector2(x, -2.4), Vector2(x, -0.6), Aldaci.CLOTH[0])
		canvas.dot(Vector2(x, -1.0), Aldaci.LIVID)
	canvas.line(Vector2(3.6, 2.0), Vector2(4.0, 4.2 + sin(p.wave * TAU) * 0.8), Aldaci.CLOTH[0])


func animations() -> Dictionary:
	return waves(4, 9.0)
