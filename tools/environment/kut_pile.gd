extends "res://tools/environment/prop.gd"
## Yere düşen Kut: yeryüzünden ayrılamayan altın ruh alevi.

const SOUL: Array[Color] = [Color("6e4417"), Color("c98a2c"), Color("f6d36e"), Color("fff6d8")]


func _init() -> void:
	super()
	is_lit = false
	frame_size = Vector2i(32, 40)
	foot = Vector2(16, 38)


func animations() -> Dictionary:
	return waves(8, 10.0)


func draw_light(canvas: Canvas, p: Dictionary) -> void:
	for layer in 4:
		var scale := 1.0 - layer * 0.24
		var height := 25.0 * scale
		for y in int(height):
			var t := y / height
			var width := 6.0 * scale * sqrt(maxf(1.0 - t, 0.0)) * (0.25 + 0.75 * sin(minf(t * 6.0 + 0.2, PI * 0.5)))
			var middle := sin((p.wave - t * 0.8) * TAU) * t * 3.0
			for x in range(roundi(middle - width), roundi(middle + width) + 1):
				canvas.dot(Vector2(x, -y - 1 - layer), SOUL[layer])
	# Çevresinde dönen kıvılcımlar
	for i in 5:
		var turn: float = p.wave + i / 5.0
		var at := Vector2(cos(turn * TAU) * 11.0, -8.0 - fposmod(p.wave + i * 0.37, 1.0) * 22.0)
		canvas.dot(at, SOUL[2 if i % 2 == 0 else 3])
