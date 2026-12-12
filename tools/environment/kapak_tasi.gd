extends "res://tools/environment/prop.gd"
## Gizli kurganın kapak taşı: kuyunun ağzını örten, toprağa gömülü yassı taş. Üstünü sahnede zeminin otu örter;
## taşın kendisi altta, eğri kenarı ve hafif yatıklığıyla görünür.

const HEIGHT := 13.0


func _init() -> void:
	super()
	frame_size = Vector2i(44, 20)
	foot = Vector2(22, 17) # Dibi; üst yüzü HEIGHT yukarıda


func draw(canvas: Canvas, _p: Dictionary) -> void:
	var soil: Array[Color] = []
	for i in 4: # Toprağın rengine çalar, öne çıkmaz
		soil.append(STONE[i].lerp(Color("2c2531"), 0.25))
	# Üstü otun altında kalır; alt kenarı sola yatık ve kırıktır
	canvas.cloth(PackedVector2Array([Vector2(-18, -HEIGHT + 1), Vector2(18, -HEIGHT + 1), Vector2(18, -4), Vector2(12, -3), Vector2(7, -4.5), Vector2(1, -1.5), Vector2(-5, -2), Vector2(-10, 0), Vector2(-18, -1)]), soil, 1)
	canvas.line(Vector2(-7, -8), Vector2(-4, -2), soil[0], true)
	canvas.line(Vector2(6, -9), Vector2(9, -5), soil[0], true)
	for i in 5:
		canvas.dot(Vector2(-14.0 + noise(i, 7.0) * 28.0, -7.0 + noise(i, 8.0) * 3.0), LICHEN[1 + i % 2], true)
