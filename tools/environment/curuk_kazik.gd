extends "res://tools/environment/yangin_props.gd"
## Yolu kesen çürük ağaç. Hafif: ince ve kurtlu; ağır: budaklı kalın gövde; hava: yüksekteki dibi oyuk gövde, dalına bez takılı.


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
	var stage := int(p.kind)
	var tall: float = [66.0, 68.0, 70.0][stage]
	var thick: float = [5.0, 12.0, 6.5][stage]
	var lean: float = [3.0, -1.0, 2.0][stage]
	for side: int in [-1, 1]:
		canvas.capsule(Vector2(side * thick * 0.6, -5), Vector2(side * (thick + 4), 1), 3.6, 1.6, [BARK[0], BARK[1], BARK[2], BARK[3]])
	_log(canvas, Vector2(0, 1), Vector2(lean, -tall), thick, thick * 0.82, [0.12, 0.3, 0.25][stage], stage * 5.0 + 1.0)
	_splinters(canvas, Vector2(lean, -tall), thick * 0.8, Vector2.UP)
	if stage == 0:
		for i in 7: # Kurt yenikleri
			canvas.dot(Vector2(-3 + noise(i, 2.0) * 6.0, -8 - i * 8), BARK[0])
			canvas.dot(Vector2(-2 + noise(i, 2.0) * 6.0, -8 - i * 8), WOOD[1])
	elif stage == 1:
		for y: int in [-18, -36, -54]: # Budaklar: hafif vuruş seker
			canvas.ellipse(Vector2(-4 + noise(y, 3.0) * 8.0, y), Vector2(5.4, 4.2), [BARK[0], BARK[2], BARK[3], BARK[4]])
			canvas.dot(Vector2(-4 + noise(y, 3.0) * 8.0, y), BARK[0])
	else: # Bez: göz yukarı, kırılacak yere gitsin
		canvas.cloth(PackedVector2Array([Vector2(5, -62), Vector2(16, -58), Vector2(14, -46), Vector2(10, -50), Vector2(5, -54)]), [RED[0], RED[1], RED[2], RED[3]])
	canvas.outline()
