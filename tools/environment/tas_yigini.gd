extends "res://tools/environment/prop.gd"
## Oba: yolcuların taş ekleyerek yükselttiği taş yığını. Tepesine kurban bezi bağlı kısa bir sırık.
## "Done" karesinde tepeye bir taş daha konmuştur.


func _init() -> void:
	super()
	rest = {wave = 0.0, done = false}
	frame_size = Vector2i(48, 48)
	foot = Vector2(24, 45)


func animations() -> Dictionary:
	return {
		Idle = {fps = 1.0, loop = true, frames = [pose({})]},
		Done = {fps = 1.0, loop = true, frames = [pose({done = true})]},
	}


func draw(canvas: Canvas, p: Dictionary) -> void:
	# Taşlar alttan yukarı daralarak yığılır.
	var rows := [[-13.0, 13.0, 5], [-10.0, 10.0, 4], [-7.0, 7.0, 3], [-4.0, 4.0, 2]]
	var y := -3.0
	for r: int in rows.size():
		var row: Array = rows[r]
		var count: int = row[2]
		for i in count:
			var x := lerpf(row[0], row[1], (i + 0.5) / count) + (noise(r * 7 + i, 3.0) - 0.5) * 2.0
			var size := Vector2(3.4 + noise(i, r) * 1.6, 2.6 + noise(r, i) * 0.8)
			canvas.ellipse(Vector2(x, y), size, STONE if (r + i) % 3 != 0 else FELT)
		y -= 4.6
	# Sırık ve bez
	canvas.line(Vector2(1, y + 2), Vector2(1, y - 12), TIMBER[2])
	canvas.line(Vector2(2, y + 2), Vector2(2, y - 12), TIMBER[1])
	for i in 6:
		canvas.line(Vector2(2, y - 10 + i * 0.4), Vector2(7 + i * 0.3, y - 8 + i * 0.9), RED[2 if i < 3 else 1])
	if p.done:
		canvas.ellipse(Vector2(-2.5, y + 0.6), Vector2(2.6, 2.0), STONE)
		canvas.dot(Vector2(-3.5, y - 0.5), STONE[3], true)
