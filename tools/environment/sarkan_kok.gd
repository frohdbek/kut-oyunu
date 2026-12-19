extends "res://tools/environment/prop.gd"
## Tavandan sarkan kökler: Mezar Yolu'nu Kara Orman'a bağlayan yarık. Üst ucu tavana girer, ayak noktası tepededir.

const ROOT: Array[Color] = [Color("120d12"), Color("251a1b"), Color("3b2a24"), Color("54402f")]


func _init() -> void:
	super()
	frame_size = Vector2i(72, 112)
	foot = Vector2(36, 4)
	rest = {wave = 0.0, airborne = true}


func draw(canvas: Canvas, _p: Dictionary) -> void:
	for i in 7: # İnce kökler geride
		var x := -28.0 + i * 8.5 + noise(i, 3.0) * 4.0
		var length := 26.0 + noise(i, 5.0) * 44.0
		for y in int(length):
			canvas.dot(Vector2(x + sin(y * 0.11 + i * 1.7) * 3.0, y - 3), TIMBER[0 if y > length * 0.5 else 1])
	for root: Array in [[-17.0, 70.0, 3.6, 0.4], [14.0, 88.0, 4.4, 2.1], [-2.0, 102.0, 5.4, 4.0]]:
		var parts := []
		var last := Vector2(root[0], -4)
		for step in 30:
			var t := (step + 1) / 30.0
			var at := Vector2(root[0] * (1.0 - t * 0.45) + sin(t * 6.0 + root[3]) * 6.0, root[1] * t)
			parts.append([last, at, root[2] * (1.12 - t), root[2] * (1.09 - t)])
			last = at
		canvas.merged(parts, ROOT, ROOT[0])
		for knot in 2:
			canvas.dot(Vector2(root[0] * 0.8 + sin(1.8 + root[3] + knot) * 5.0, 22 + knot * 21), LICHEN[2], true)
