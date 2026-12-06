extends "res://tools/environment/prop.gd"
## Kırık ağaç kütüğü. Arçura da pusudayken bunun aynısıdır; paint() ikisinde ortak kullanılır.


func _init() -> void:
	super()
	frame_size = Vector2i(64, 44)
	foot = Vector2(32, 41)


func draw(canvas: Canvas, _p: Dictionary) -> void:
	paint(canvas, 0.0, 0.0)


## lift: gövdenin topraktan kalkması, px. eyes: 0 kapalı, 1 açık.
static func paint(canvas: Canvas, lift: float, eyes: float) -> void:
	var up := Vector2(0, -lift)
	canvas.merged([
		[Vector2(0, -4) + up, Vector2(1, -21) + up, 10.5, 8.6],
		[Vector2(-6, -4), Vector2(-17, 0), 4.0, 1.4], [Vector2(6, -4), Vector2(18, 0), 4.2, 1.4],
		[Vector2(-2, -3), Vector2(-7, 1), 4.0, 2.0], [Vector2(3, -3), Vector2(9, 1), 4.0, 2.0],
	], Palette.BARK, Palette.BARK[0])
	# Kırık tepe
	for splinter: Array in [[-8, 6], [-5, 10], [-2, 5], [2, 8], [5, 13], [8, 7]]:
		var x: float = splinter[0]
		canvas.cloth(PackedVector2Array([Vector2(x - 2.4, -22) + up, Vector2(x + 0.4, -23 - splinter[1]) + up, Vector2(x + 2.6, -22) + up]), Palette.BARK)
	for i in 6:
		var x := -8.0 + i * 3.2
		canvas.line(Vector2(x, -3) + up, Vector2(x * 0.85 + 0.6, -20) + up, Palette.BARK[1 if i % 2 else 0], true)
	# Yosun
	for i in 26:
		var x := -9.0 + fposmod(i * 7.3, 13.0)
		var y := -20.0 + fposmod(i * 3.7, 9.0) * fposmod(i * 0.37, 1.0)
		canvas.dot(Vector2(x, y) + up, Palette.FOREST[2 if i % 3 else 3], true)
	# Mantar rafları
	for shelf: Array in [[8.5, -11.0], [9.5, -7.0]]:
		canvas.ellipse(Vector2(shelf[0], shelf[1]) + up, Vector2(3.4, 1.3), Palette.BONE)
	# Kovuk; pusudaki Arçura'nın gözleri burada açılır.
	canvas.ellipse(Vector2(2, -14) + up, Vector2(4.6, 3.2), [Palette.BARK[0], Palette.OUTLINE, Palette.OUTLINE, Palette.OUTLINE])
	if eyes > 0.0:
		for x: float in [0.0, 4.0]:
			canvas.dot(Vector2(x, -14) + up, Palette.WISP[1 if eyes < 1.0 else 2])
			canvas.dot(Vector2(x, -15) + up, Palette.WISP[0])
