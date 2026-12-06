extends "res://tools/environment/prop.gd"
## Yolu kapatan diken duvarı.

const VINE: Array[Color] = [Color("0c0a10"), Color("241a22"), Color("3d2a30"), Color("654648")]


func _init() -> void:
	super()
	frame_size = Vector2i(72, 112)
	foot = Vector2(36, 109)


func draw(canvas: Canvas, _p: Dictionary) -> void:
	for i in 9:
		var x := -26.0 + i * 6.5
		var points := PackedVector2Array()
		for j in 8:
			points.append(Vector2(x + sin(j * 1.1 + i * 2.3) * 9.0, 2.0 - j * 14.5))
		canvas.merged(chain_capsules(points, 3.6, 2.2), VINE, VINE[0])
		for j in 22:
			var along := noise(j, i) * 6.9
			var index := int(along)
			var root := points[index].lerp(points[index + 1], along - index)
			canvas.line(root, root + Vector2(4.5, 0).rotated(noise(j, i + 20.0) * TAU), Palette.BONE[1 if j % 3 else 2])
