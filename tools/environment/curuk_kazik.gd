extends "res://tools/environment/prop.gd"
## Yolu kesen çürük kazık demeti. Hafif: ince ve kurtlu; ağır: demir kuşaklı kalın; hava: ucuna bez bağlı.


func _init() -> void:
	super()
	frame_size = Vector2i(40, 88)
	foot = Vector2(20, 84)
	rest = {kind = 0.0}


func animations() -> Dictionary:
	var out := {}
	for i in 3:
		out[[&"Light", &"Heavy", &"Air"][i]] = {fps = 1.0, loop = true, frames = [pose({kind = float(i)})]}
	return out


func draw(canvas: Canvas, p: Dictionary) -> void:
	var kind := int(p.kind)
	var stakes: Array = [[[-3, 70, 1, 4.0], [4, 60, -1, 3.0]], [[-6, 66, 1, 5.0], [6, 70, -1, 5.0], [0, 73, 0, 5.0]], [[-4, 64, 2, 4.0], [4, 72, -1, 4.0]]][kind]
	for stake: Array in stakes:
		var top := Vector2(stake[0] + stake[2], -stake[1])
		beam(canvas, Vector2(stake[0], 2), top, stake[3], TIMBER)
		canvas.cloth(PackedVector2Array([top + Vector2(-stake[3], 1), top + Vector2(0.5, -8), top + Vector2(stake[3], 1)]), [TIMBER[0], TIMBER[2], TIMBER[3], ROPE[2]])
	if kind == 1:
		for y: int in [-18, -44]: # Demir kuşak: hafif vuruş seker
			beam(canvas, Vector2(-11, y), Vector2(11, y - 1), 3.0, METAL)
	else:
		for y: int in [-14, -40]:
			rope_tie(canvas, Vector2(0, y), 4.0, 6)
		for i in 5: # Kurt yenikleri
			canvas.dot(Vector2(-3 + noise(i, 2.0) * 8.0, -8 - i * 11), TIMBER[0])
	if kind == 2: # Bez: göz yukarı, kırılacak yere gitsin
		canvas.cloth(PackedVector2Array([Vector2(3, -62), Vector2(14, -58), Vector2(12, -46), Vector2(8, -50), Vector2(3, -54)]), [RED[0], RED[1], RED[2], RED[3]])
