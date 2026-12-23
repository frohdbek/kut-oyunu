extends "res://tools/environment/prop.gd"
## Hanın gömdürdüğü satır, ikiye bölünmüş taş (MD-37). Yazı sağdan sola okunduğu için satır başları sağ parçadadır:
## "yarim" Tamu'daki sağ parça; "tam" Oba'dan getirilen sol parçayla birleşmiş taş, ortasında çatlağı.

const HEIGHT := 27
const HALF := 11.0

var kind := "yarim"


func _init() -> void:
	super()
	frame_size = Vector2i(34, 36)
	foot = Vector2(17, 33)


func draw(canvas: Canvas, _p: Dictionary) -> void:
	for y in HEIGHT:
		var crack := _crack(y)
		for x in range(-int(HALF), int(HALF) + 1):
			if absf(x) + noise(floorf(y / 3.0), 3.0) * 2.0 > HALF or y > HEIGHT - 2 - absi(x) * 0.3 - noise(x, 5.0) * 1.5:
				continue
			if x < crack and kind == "yarim":
				continue
			var tone := 3 if x > 7 else 2
			if noise(x * 3.0 + y, 6.0) > 0.84:
				tone -= 1
			if kind == "yarim" and x < crack + 2:
				tone = 3 # Taze kırık yüz
			canvas.dot(Vector2(x, -y - 1), STONE[tone])
	# Üç sütun yazı; son satır (en soldaki) hanın adağıdır, ortadan bölünmüştür
	for row in 5:
		var y := -23.0 + row * 4.4
		for column in 4:
			var x := 7.5 - column * 5.0
			if kind == "yarim" and x < _crack(int(-y)) + 2.0:
				continue
			canvas.line(Vector2(x, y), Vector2(x, y + 2.6), Palette.OUTLINE, true)
			if noise(row * 5 + column, 9.0) > 0.45:
				canvas.line(Vector2(x, y + 1), Vector2(x - 1.6, y), Palette.OUTLINE, true)
			else:
				canvas.line(Vector2(x, y + 2), Vector2(x + 1.6, y + 1), Palette.OUTLINE, true)
	if kind == "tam":
		for y in HEIGHT - 2:
			canvas.dot(Vector2(_crack(y), -y - 1), STONE[0], true)
	for i in 10:
		canvas.dot(Vector2(noise(i, 1.0) * 9.0, -1.0 - noise(i, 7.0) * 4.0), SOOT, true)


func _crack(y: int) -> float:
	return roundf((noise(floorf(y / 3.0), 11.0) - 0.5) * 4.0) - 1.0


const SOOT := Color("1d1719")
