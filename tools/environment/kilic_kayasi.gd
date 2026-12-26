extends "res://tools/environment/prop.gd"
## Tepegöz'ün yatağının ortasında tabandan tavana çıkan kaya direği; kınsız kılıç onun yüzüne gömülüdür (OT-144).
## Mağaranın arka duvarının renginde ve gölgesindedir ki öndeki dövüşü örtmesin.

const ROCK: Array[Color] = [Color("0b080b"), Color("1a1316"), Color("292023"), Color("3a2f2e")]


func _init() -> void:
	super()
	frame_size = Vector2i(208, 280)
	foot = Vector2(104, 276)
	surfaces = [[ROCK, &"bark"]]


func draw(canvas: Canvas, _p: Dictionary) -> void:
	# Yarı eni yüksekliğe göre: dipte yayılır, ortada incelir, tavana doğru açılır
	var parts := []
	for i in 15:
		var y := -i * 20.0
		var t := i / 14.0
		var half := 46.0 + 34.0 * pow(1.0 - t, 5.0) + 34.0 * pow(t, 2.2)
		for side: float in [-1.0, 1.0]:
			var x := side * (half - 20.0 + (noise(i, side + 3.0) - 0.5) * 14.0)
			parts.append([Vector2(x, y), Vector2(x * 0.3, y - 10.0), 19.0, 22.0])
	canvas.merged(parts, ROCK, ROCK[0])
	# Düşey yarıklar ve katman çizgileri
	for i in 9:
		var at := Vector2((noise(i, 1.0) - 0.5) * 104.0, -10.0 - noise(i, 2.0) * 60.0)
		for j in 12:
			var to := at + Vector2((noise(i * 13 + j, 4.0) - 0.5) * 7.0, -9.0 - noise(j, i) * 7.0)
			canvas.line(at, to, ROCK[0], true)
			canvas.line(at + Vector2(1, 0), to + Vector2(1, 0), ROCK[3] if j % 3 == 0 else ROCK[1], true)
			at = to
	for i in 60:
		var spot := Vector2((noise(i, 7.0) - 0.5) * 150.0, -noise(i, 8.0) * 268.0)
		canvas.line(spot, spot + Vector2(4.0 + noise(i, 9.0) * 9.0, 1.5), ROCK[3 if i % 4 == 0 else 0], true)
	# Dipte dökülmüş parçalar
	for i in 9:
		canvas.ellipse(Vector2(-78.0 + i * 19.0, -4.0), Vector2(8.0 + noise(i, 3.0) * 6.0, 5.0 + noise(i, 5.0) * 4.0), ROCK)
