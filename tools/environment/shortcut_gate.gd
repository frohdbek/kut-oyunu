extends "res://tools/environment/prop.gd"
## Demir kuşaklı kısayol kapısı, ortasında koçboynuzu tokmak.

const EMBLEM := [
	".##.....##.",
	"#..#...#..#",
	"#.##...##.#",
	".#..#.#..#.",
	"....#.#....",
	".....#.....",
	"....###....",
]


func _init() -> void:
	super()
	frame_size = Vector2i(24, 72)
	foot = Vector2(12, 69)


func draw(canvas: Canvas, _p: Dictionary) -> void:
	for i in 4:
		var x := -6.0 + i * 4.0
		canvas.cloth(PackedVector2Array([Vector2(x - 2, 0), Vector2(x - 2, -63 + (i % 2)), Vector2(x, -65 + (i % 2)), Vector2(x + 2, -63 + (i % 2)), Vector2(x + 2, 0)]), TIMBER)
		for j in 5:
			var y := -8.0 - j * 11.0 - noise(i, j) * 5.0
			canvas.line(Vector2(x, y), Vector2(x, y - 4), TIMBER[1], true)
	for y: float in [-54.0, -10.0]:
		canvas.merged([[Vector2(-8, y), Vector2(8, y), 2.0, 2.0]], METAL, METAL[0])
		for x: float in [-6.0, -2.0, 2.0, 6.0]:
			canvas.dot(Vector2(x, y), BRASS[3])
	canvas.ellipse(Vector2(0, -32), Vector2(7.5, 7.5), METAL)
	for y in EMBLEM.size():
		for x in str(EMBLEM[y]).length():
			if str(EMBLEM[y])[x] == "#":
				canvas.dot(Vector2(x - 5, y - 35), BRASS[2 if y > 2 else 3])
