extends "res://tools/environment/prop.gd"
## Düşen kayanın çatlattığı zemin: ince yarıklar, kenarda kalkmış toprak ve kırıntı. Zemin çizgisi LINE yukarıdadır.

const LINE := 20.0
const SOIL: Array[Color] = [Color("120f19"), Color("2c2531"), Color("3d333c"), Color("574a4b")]
const CRACKS := [ # Çarpma yerinden dışa ve aşağı
	[Vector2(-21, 0), Vector2(-25, 5), Vector2(-24, 9), Vector2(-29, 15)], [Vector2(-25, 5), Vector2(-34, 7), Vector2(-38, 11)],
	[Vector2(-36, 0), Vector2(-40, 3), Vector2(-49, 5)], [Vector2(20, 0), Vector2(24, 6), Vector2(22, 10), Vector2(27, 16)],
	[Vector2(24, 6), Vector2(33, 6), Vector2(36, 11)], [Vector2(35, 0), Vector2(41, 3), Vector2(51, 4)],
	[Vector2(-7, 2), Vector2(-9, 8), Vector2(-6, 13)], [Vector2(8, 2), Vector2(7, 7), Vector2(11, 12)],
]


func _init() -> void:
	super()
	frame_size = Vector2i(128, 40)
	foot = Vector2(64, 38)


func draw(canvas: Canvas, _p: Dictionary) -> void:
	# Kayanın iki yanına yığılan toprak
	for side: float in [-1.0, 1.0]:
		canvas.cloth(PackedVector2Array([Vector2(side * 15, 2 - LINE), Vector2(side * 18, -6 - LINE), Vector2(side * 23, -4 - LINE), Vector2(side * 27, -1 - LINE), Vector2(side * 34, 2 - LINE)]), SOIL)


## Çevre çizgisinden sonra çizilir; yarıklar ince kalır.
func draw_light(canvas: Canvas, _p: Dictionary) -> void:
	for crack: Array in CRACKS:
		for i in crack.size() - 1:
			var from: Vector2 = crack[i] - Vector2(0, LINE)
			var to: Vector2 = crack[i + 1] - Vector2(0, LINE)
			canvas.line(from + Vector2(1, 0), to + Vector2(1, 0), Color(SOIL[3], 0.55))
			canvas.line(from, to, SOIL[0])
	for i in 18:
		var side := -1.0 if i % 2 == 0 else 1.0
		var at := Vector2(side * (20.0 + noise(i, 2.0) * 32.0), -LINE - 1.0)
		canvas.dot(at, STONE[2])
		if i % 3 == 0:
			canvas.dot(at + Vector2(1, 0), STONE[1])
			canvas.dot(at + Vector2(0, -1), STONE[3])
