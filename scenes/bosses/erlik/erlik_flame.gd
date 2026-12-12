extends RootSpike
## Erlik'in ocağından taşan alev: toprak kızarır, sonra sütun gibi fışkırır. Zıplanır ya da aradan geçilir.


func _draw() -> void:
	if _age < warn_time:
		var heat := _age / warn_time
		draw_line(Vector2(-4 - 6 * heat, 0), Vector2(4 + 6 * heat, 0), Color(1.0, 0.35 + 0.4 * heat, 0.12, 0.4 + 0.6 * heat), 2.0)
		for i in 3:
			draw_circle(Vector2(sin(_age * 19.0 + i * 2.0) * 6.0, -fposmod(_age * 34.0 + i * 5.0, 14.0)), 1.0, Color(1.0, 0.7, 0.3, heat))
		return
	var grow := clampf((_age - warn_time) / 0.07, 0.0, 1.0) * clampf((lifetime - _age) / 0.18, 0.0, 1.0)
	if grow < 0.25:
		return
	for layer: Array in [[8.0, 1.0, Color(0.72, 0.14, 0.08, 0.85)], [5.5, 0.82, Color(0.98, 0.45, 0.14, 0.95)], [3.0, 0.58, Color(1.0, 0.88, 0.5)]]:
		var points := PackedVector2Array([Vector2(-layer[0], 0)])
		for i in 5:
			var t := (i + 1) / 6.0
			var lick := sin(_age * 31.0 + i * 2.3 + layer[0]) * 3.0 * grow
			points.append(Vector2(lerpf(-layer[0], layer[0], t), -height * grow * layer[1] * (1.0 - absf(t - 0.5) * 1.1) + lick))
		points.append(Vector2(layer[0], 0))
		draw_colored_polygon(points, layer[2])
