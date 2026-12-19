extends "res://tools/environment/prop.gd"
## Tepegöz'den önceki devin leşi: kayaya gömülü koca kafatası ve kemer gibi yükselen kaburgalar. [UYDURMA]

const OLD: Array[Color] = [Color("1f1712"), Color("43362a"), Color("6e5b45"), Color("97805f")]


func _init() -> void:
	super()
	frame_size = Vector2i(208, 112)
	foot = Vector2(104, 108)


func draw(canvas: Canvas, _p: Dictionary) -> void:
	# Arka sıradaki kaburgalar koyudur
	for row in 2:
		var ramp: Array[Color] = OLD
		if row == 0:
			ramp.assign([OLD[0], OLD[0], OLD[1], OLD[1]])
		for i in 5:
			var base := Vector2(-18.0 + i * 24.0 - row * 9.0, 2)
			var height := 92.0 - absf(i - 1.6) * 13.0
			var from := base
			for j in 14:
				var t := (j + 1) / 14.0
				var to := base + Vector2(-sin(t * PI * 0.62) * 30.0 + t * 8.0, -height * sin(t * PI * 0.5))
				canvas.capsule(from, to, 4.6 * (1.0 - t * 0.55), 4.4 * (1.0 - t * 0.55), ramp)
				from = to
	# Tek gözlü kafatası: alnının ortasında tek çukur
	var skull := Vector2(-66, -22)
	canvas.ellipse(skull, Vector2(27, 24), OLD)
	canvas.ellipse(skull + Vector2(-13, 13), Vector2(17, 12), OLD)
	canvas.ellipse(skull + Vector2(-8, -5), Vector2(9, 8), [OLD[0], OLD[0], OLD[0], Color("2c211a")])
	canvas.line(skull + Vector2(-24, 7), skull + Vector2(-20, 11), OLD[0])
	for i in 6:
		canvas.capsule(skull + Vector2(-27 + i * 5.0, 18), skull + Vector2(-28 + i * 5.0, 24), 2.0, 1.2, Palette.BONE)
	canvas.line(skull + Vector2(8, -20), skull + Vector2(3, -8), OLD[0])
	canvas.line(skull + Vector2(3, -8), skull + Vector2(10, 2), OLD[0])
