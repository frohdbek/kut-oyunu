extends "res://tools/environment/prop.gd"
## Gizli kurganın kapak taşı: kuyunun ağzını örten, toprağa gömülü yassı taş. Üstü zeminle aynı hizadadır.

const HEIGHT := 13.0


func _init() -> void:
	super()
	frame_size = Vector2i(44, 20)
	foot = Vector2(22, 17) # Dibi; üst yüzü HEIGHT yukarıda


func draw(canvas: Canvas, _p: Dictionary) -> void:
	canvas.cloth(PackedVector2Array([Vector2(-18, 0), Vector2(18, 0), Vector2(18, -HEIGHT), Vector2(-18, -HEIGHT)]), STONE, 2)
	for i in 36: # Yürünen yüz ışık alır
		canvas.dot(Vector2(-18.0 + i, 0.5 - HEIGHT), STONE[3 if noise(i, 2.0) > 0.35 else 2], true)
	for crack: Array in [[-9, 1, -6, 8], [5, 3, 9, 10]]:
		canvas.line(Vector2(crack[0], crack[1] - HEIGHT), Vector2(crack[2], crack[3] - HEIGHT), STONE[0], true)
	for i in 9: # Kenarlarından liken yürümüş
		var side := -1.0 if i % 2 == 0 else 1.0
		canvas.dot(Vector2(side * (8.0 + noise(i, 7.0) * 7.0), 1.0 + noise(i, 8.0) * 3.0 - HEIGHT), LICHEN[2 + i % 2], true)
