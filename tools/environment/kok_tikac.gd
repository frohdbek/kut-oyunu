extends "res://tools/environment/prop.gd"
## Kuyunun ağzını tutan kökler (KokTikaci). Üç parça, üç satır: iki yan küme ve ortadaki düğüm; davulun her vuruşunda biri kopar.
## Ayak noktası ağzın orta üstüdür, tepesi zeminle aynı hizadadır.

const HALF := 88
const ROOT: Array[Color] = [Color("150f12"), Color("2c1f1c"), Color("49342a"), Color("6b523b")]
const PALE: Array[Color] = [Color("1a1214"), Color("3a2a24"), Color("5e4735"), Color("866a4b")]


func _init() -> void:
	super()
	frame_size = Vector2i(HALF * 2, 92)
	foot = Vector2(HALF, 18)
	rest = {part = 0, airborne = true}


func animations() -> Dictionary:
	return {Left = {fps = 1.0, loop = false, frames = [pose({part = 0})]}, Right = {fps = 1.0, loop = false, frames = [pose({part = 1})]},
			Knot = {fps = 1.0, loop = false, frames = [pose({part = 2})]}}


func draw(canvas: Canvas, p: Dictionary) -> void:
	if p.part == 2:
		_knot(canvas)
	else:
		_side(canvas, -1.0 if p.part == 0 else 1.0)


## Yan küme: duvardan çıkıp ortaya uzanan, birbirine dolanan, sarkan kökler
func _side(canvas: Canvas, side: float) -> void:
	for i in 16: # İnce kökler geride
		var x := 82.0 - i * 5.4 + noise(i, 1.0 + side) * 4.0
		var length := 14.0 + noise(i, 2.0 + side) * 46.0
		for y in int(length):
			canvas.dot(Vector2(side * x + sin(y * 0.16 + i) * 2.0, 6 + y), ROOT[1 if y > length * 0.55 else 2])
	for strand: Array in [[28.0, 5.0, 0.6, 2.6, 10.0], [21.0, 6.0, 2.9, 3.2, 14.0], [15.0, 6.5, 0.9, 3.8, 6.0], [10.0, 5.0, 4.1, 2.8, 12.0], [4.6, 1.4, 2.0, 4.0, -4.0], [12.0, 7.0, 5.4, 2.2, 0.0]]:
		_strand(canvas, Vector2(side * 88, strand[0] + 4.0), Vector2(side * strand[4], strand[0]), strand[1], strand[2] + side, strand[3], PALE if strand[3] > 3.9 or strand[3] < 2.3 else ROOT)
	for i in 40: # Tepesinde toprak ve yosun
		canvas.dot(Vector2(side * (4 + i * 2 + int(noise(i, 4.0) * 2.0)), int(noise(i, 7.0) * 4.0)), LICHEN[1 + i % 3], true)


## Ortadaki düğüm: iki yandan gelenleri çaprazlama saran kökler, aralarında sıkışmış taş
func _knot(canvas: Canvas) -> void:
	for tail: Array in [[-17.0, 44.0, 0.3, 2.6], [-5.0, 58.0, 2.2, 3.0], [7.0, 50.0, 1.4, 2.8], [18.0, 36.0, 2.6, 2.4]]:
		_strand(canvas, Vector2(tail[0], 16), Vector2(tail[0] * 0.7, 18.0 + tail[1]), 4.0, tail[2], tail[3], ROOT, true)
	canvas.ellipse(Vector2(1, 15), Vector2(12, 10), STONE)
	for cross: Array in [[-30.0, 27.0, 24.0, 4.0, 3.2, 0.4], [30.0, 28.0, -25.0, 5.0, 3.4, 2.0], [-27.0, 10.0, 28.0, 21.0, 2.8, 4.2], [26.0, 9.0, -28.0, 18.0, 2.6, 1.2], [-13.0, 3.0, -8.0, 31.0, 2.8, 3.0], [14.0, 3.0, 10.0, 31.0, 3.0, 0.8]]:
		_strand(canvas, Vector2(cross[0], cross[1]), Vector2(cross[2], cross[3]), 3.0, cross[5], cross[4], PALE if cross[4] > 2.9 else ROOT)
	for i in 18:
		canvas.dot(Vector2(-26 + i * 3, 1 + int(noise(i, 9.0) * 6.0)), LICHEN[1 + i % 3], true)


## Eğri kök; `thins` ucu incelir
func _strand(canvas: Canvas, from: Vector2, to: Vector2, bend: float, phase: float, radius: float, ramp: Array[Color], thins := false) -> void:
	var parts := []
	var last := from
	var across := (to - from).orthogonal().normalized()
	for step in 24:
		var t := (step + 1) / 24.0
		var at := from.lerp(to, t) + across * bend * sin(t * from.distance_to(to) * 0.09 + phase) * minf(t * 6.0, 1.0)
		var thick := radius * (1.08 - t if thins else 0.86 + 0.24 * sin(t * 11.0 + phase))
		parts.append([last, at, thick, thick])
		last = at
	canvas.merged(parts, ramp, ROOT[0])
