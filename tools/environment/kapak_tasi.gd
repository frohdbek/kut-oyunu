extends "res://tools/environment/boulder.gd"
## Gizli kurganın kapağı: kuyunun ağzına oturmuş yuvarlak kaya. Tepesi düzdür ve zeminle aynı hizada durur.

const FLAT := 41.0 ## Düz tepenin dipten yüksekliği, px


func _init() -> void:
	super()
	frame_size = Vector2i(64, 64)
	foot = Vector2(32, 60)


func draw(canvas: Canvas, _p: Dictionary) -> void:
	canvas.ellipse(Vector2(0, -26), Vector2(26, 26), ROCK)
	for crack: Array in [[Vector2(-6, -38), Vector2(0, -26), Vector2(-5, -14)], [Vector2(13, -36), Vector2(9, -24), Vector2(16, -11)], [Vector2(-21, -22), Vector2(-11, -16)]]:
		for i in crack.size() - 1:
			canvas.line(crack[i], crack[i + 1], ROCK[0], true)
	# Düğümün sarıldığı ip
	for i in 54:
		var t := i / 53.0
		canvas.dot(Vector2(lerpf(-25, 25, t), -30 + sin(t * PI) * 11.0), ROPE[2 if i % 3 else 1], true)
	# Tepesi kesik: düz yüz, hafif yukarıdan görünür
	for y in int(foot.y - FLAT):
		for x in frame_size.x:
			canvas.image.set_pixel(x, y, Color.TRANSPARENT)
	canvas.ellipse(Vector2(0, -FLAT - 2), Vector2(21.5, 4.5), [ROCK[1], ROCK[2], ROCK[3], ROCK[3]])
	for i in 16:
		canvas.dot(Vector2(-19.0 + noise(i, 3.0) * 38.0, -FLAT - 5.0 + noise(i, 4.0) * 6.0), [ROCK[1], ROCK[2], LICHEN[2], LICHEN[3]][i % 4], true)
