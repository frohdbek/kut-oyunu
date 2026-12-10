extends "res://tools/environment/prop.gd"
## Kök kapısı: Bayterek'in dibinde, kökler arasındaki taş eşik. Kökler kapıyı sarmış; ardı Dallar'a çıkar.

const ROOT: Array[Color] = [Color("120d10"), Color("2c2221"), Color("4d3c33"), Color("75604c")]


func _init() -> void:
	super()
	frame_size = Vector2i(128, 112)
	foot = Vector2(64, 109)


func draw(canvas: Canvas, _p: Dictionary) -> void:
	# Taş eşik ve kapı boşluğu
	canvas.cloth(PackedVector2Array([Vector2(-24, 0), Vector2(24, 0), Vector2(22, -60), Vector2(0, -74), Vector2(-22, -60)]), STONE)
	canvas.cloth(PackedVector2Array([Vector2(-15, 0), Vector2(15, 0), Vector2(14, -52), Vector2(0, -62), Vector2(-14, -52)]), CHAR)
	# Kapıyı saran kökler
	# Kapının iki yanından çıkıp kemerin üstünde birleşen kökler
	for side: float in [-1.0, 1.0]:
		for strand in 3:
			var spread := 1.0 + strand * 0.35
			var points: Array[Vector2] = []
			for i in 9:
				var t := i / 8.0
				var angle := lerpf(PI * 0.98, PI * 0.5, t)
				points.append(Vector2(side * (cos(angle) * -1.0) * 30.0 * spread * (1.0 - t * 0.5), -sin(angle) * (64.0 + strand * 9.0) * t - (1.0 - t) * 2.0) + Vector2(side * (sin(t * 9.0 + strand) * 1.5), 0))
			var parts := []
			for i in points.size() - 1:
				var width := lerpf(4.2 - strand, 1.2, i / 8.0)
				parts.append([points[i], points[i + 1], width, width * 0.85])
			canvas.merged(parts, ROOT, ROOT[0])
	# Köklere bağlı bezler
	for knot: Array in [[Vector2(-17, -44), 0], [Vector2(18, -38), 1], [Vector2(3, -70), 0]]:
		var at: Vector2 = knot[0]
		canvas.cloth(PackedVector2Array([at, at + Vector2(3, 0), at + Vector2(4, 8), at + Vector2(1, 7)]), RED if knot[1] == 0 else FELT)
