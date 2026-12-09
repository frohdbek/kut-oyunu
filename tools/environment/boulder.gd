extends "res://tools/environment/prop.gd"
## Kaya tıkacı: geçidi kapatan iri taş. Üstüne ruh düğümünün ipi sarılıdır.

const ROCK: Array[Color] = [Color("17141a"), Color("2e2a30"), Color("4a4448"), Color("6f6766")]


func _init() -> void:
	super()
	frame_size = Vector2i(60, 56)
	foot = Vector2(30, 54)


func draw(canvas: Canvas, _p: Dictionary) -> void:
	canvas.ellipse(Vector2(0, -24), Vector2(25, 24), ROCK)
	canvas.ellipse(Vector2(-9, -34), Vector2(9, 7), [ROCK[1], ROCK[2], ROCK[3], ROCK[3]])
	# Çatlaklar
	for crack: Array in [[Vector2(-4, -46), Vector2(2, -30), Vector2(-3, -18)], [Vector2(12, -38), Vector2(8, -26), Vector2(15, -12)], [Vector2(-20, -20), Vector2(-10, -14)]]:
		for i in crack.size() - 1:
			canvas.line(crack[i], crack[i + 1], ROCK[0], true)
	# Kazınmış Göktürk "kut": düğüm buna bağlıdır
	for at: Vector2 in [Vector2(-4, -28), Vector2(0, -28), Vector2(4, -28), Vector2(0, -32), Vector2(0, -24)]:
		canvas.dot(at, BRASS[1], true)
	# İp
	for i in 50:
		var t := i / 49.0
		canvas.dot(Vector2(lerpf(-23, 22, t), -26 + sin(t * PI) * 10.0), ROPE[2 if i % 3 else 1], true)
		canvas.dot(Vector2(lerpf(-14, 18, t), -44 + t * 40.0 + sin(t * PI) * 3.0), ROPE[1 if i % 2 else 2], true)
