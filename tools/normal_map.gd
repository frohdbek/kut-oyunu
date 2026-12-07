extends RefCounted
## Çizimden normal map üretir: yan yatan ışık kabartıları görsün diye pikselin baktığı yönü renge yazar.
## Kabartı iki şeyden okunur: ton farkı (açık yüksek, koyu alçak) ve saydam kenara uzaklık (gövde yuvarlaktır).

const FLAT := Color(0.5, 0.5, 1.0, 0.0)
const REACH := 6 ## Kenarın yuvarlattığı mesafe, px


## cell: komşu karelerin birbirine karışmaması için kare boyu. lift: bu dikdörtgenlerdeki yüzey yukarı bakar.
static func build(source: Image, cell: Vector2i, relief := 3.0, roundness := 0.0, lift: Array[Rect2i] = []) -> Image:
	var size := source.get_size()
	var height := PackedFloat32Array()
	height.resize(size.x * size.y)
	var bytes := source.get_data() # RGBA8
	for i in height.size():
		var a := bytes[i * 4 + 3] / 255.0
		height[i] = (bytes[i * 4] * 0.299 + bytes[i * 4 + 1] * 0.587 + bytes[i * 4 + 2] * 0.114) / 255.0 * a
	var result := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	result.fill(FLAT)
	for y in size.y:
		var top := y / cell.y * cell.y
		var bottom := mini(top + cell.y, size.y) - 1
		var up_bias := 0.0
		for area in lift:
			if y >= area.position.y and y < area.end.y:
				up_bias = 0.55
		for x in size.x:
			if bytes[(y * size.x + x) * 4 + 3] < 128:
				continue
			var left := x / cell.x * cell.x
			var right := mini(left + cell.x, size.x) - 1
			var slope := Vector2(
					height[y * size.x + maxi(x - 1, left)] - height[y * size.x + mini(x + 1, right)],
					height[maxi(y - 1, top) * size.x + x] - height[mini(y + 1, bottom) * size.x + x]) * relief
			if roundness > 0.0:
				var sides := [0, 0, 0, 0]
				for step in range(1, REACH + 1):
					for side in 4:
						if sides[side] != step - 1:
							continue
						var at: Vector2i = Vector2i(x, y) + [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN][side] * step
						if at.x >= left and at.x <= right and at.y >= top and at.y <= bottom and bytes[(at.y * size.x + at.x) * 4 + 3] >= 128:
							sides[side] = step
				slope += Vector2(sides[0] - sides[1], sides[2] - sides[3]) / float(REACH) * roundness
			slope.y -= up_bias
			var normal := Vector3(slope.x, slope.y, 1.0).normalized()
			# Godot'ta yeşil yukarıyı gösterir, ekranda y aşağı artar.
			result.set_pixel(x, y, Color(normal.x * 0.5 + 0.5, -normal.y * 0.5 + 0.5, normal.z * 0.5 + 0.5))
	return result
