extends "res://tools/sprites/kuzgun.gd"
## Tuğrul: Kara Kuş'un kanat bekçisi yırtıcı kuş. Kuzgun'un pozlarıyla, iki kat iri; tunç tüylü, ak başlı, sorguçlu,
## çengel gagalı, demir pençeli.

const BRONZE: Array[Color] = [Color("1f120d"), Color("4a2a18"), Color("7d4a24"), Color("c08a42")]
const BRONZE_FAR: Array[Color] = [Color("160d0a"), Color("2f1b12"), Color("54311b"), Color("7d4a24")]
const WHITE: Array[Color] = [Color("5d5560"), Color("a39a98"), Color("d8cfc0"), Color("fbf4e2")]


func _init() -> void:
	super()
	frame_size = Vector2i(144, 112)
	foot = Vector2(72, 100)


func draw(canvas: Canvas, p: Dictionary) -> void:
	var center := Vector2(0, -p.lift * 2.0 - 6.0)
	var forward := Vector2.RIGHT.rotated(deg_to_rad(p.tilt))
	var up := forward.rotated(-PI * 0.5)
	_great_wing(canvas, center + up * 4.0 - forward * 2.0, p, -1.0, BRONZE_FAR)
	for i in 5: # Yelpaze kuyruk, ak uçlu
		var root := center - forward * 12.0 + up * (3.0 - i * 1.5)
		var tip := root - forward * 19.0 + up * (9.0 - i * 4.5)
		canvas.capsule(root, tip, 2.6, 1.8, BRONZE)
		canvas.line(tip, tip - forward * 3.0, WHITE[2])
	canvas.ellipse(center, Vector2(16.5, 9.5), BRONZE)
	for i in 12: # Göğüs pulları
		var at := center + forward * (-10.0 + (i % 6) * 4.0) - up * (2.0 + floorf(i / 6.0) * 4.0)
		canvas.line(at, at + Vector2(-2, 2), BRONZE[3 if i % 2 == 0 else 1], true)
	var head: Vector2 = center + forward * 18.0 + up * (7.0 - p.peck * 7.0)
	canvas.capsule(center + forward * 11.0 + up * 3.0, head, 6.0, 5.0, WHITE)
	canvas.ellipse(head, Vector2(6.4, 5.6), WHITE)
	for i in 3: # Sorguç
		canvas.line(head - forward * 3.0 + up * 4.0, head - forward * (10.0 + i * 2.0) + up * (9.0 - i * 4.0), BRONZE[3 - i])
	var beak: Vector2 = forward.rotated(deg_to_rad(p.peck * 45.0))
	canvas.capsule(head + beak * 5.0, head + beak * 12.0, 2.8, 1.5, Palette.GOLD)
	canvas.capsule(head + beak * 12.0, head + beak * 12.0 + Vector2(0, 4).rotated(beak.angle()), 1.4, 0.6, Palette.GOLD)
	canvas.ellipse(head + forward * 2.0 + up * 1.5, Vector2(1.5, 1.5), Palette.EMBER if p.dead < 0.5 else BRONZE)
	canvas.line(head + up * 3.5, head + forward * 5.0 + up * 2.5, BRONZE[0])
	if p.fold < 0.5:
		for x: float in [-4.0, 5.0]:
			var ankle := center + Vector2(x, 15)
			canvas.line(center + Vector2(x, 7), ankle, Palette.GOLD[1])
			canvas.line(center + Vector2(x + 1, 7), ankle + Vector2(1, 0), Palette.GOLD[2])
			for claw: float in [-3.0, 0.0, 3.0]:
				canvas.line(ankle, ankle + Vector2(claw, 4), Palette.STEEL[2])
	_great_wing(canvas, center + up * 4.0, p, 1.0, BRONZE)
	canvas.outline()


func _great_wing(canvas: Canvas, root: Vector2, p: Dictionary, side: float, ramp: Array[Color]) -> void:
	var theta: float = deg_to_rad(lerpf(-35.0, 75.0, p.flap) + (8.0 if side < 0.0 else 0.0))
	var open := root + Vector2(-cos(theta) * 0.6, -sin(theta)) * 40.0
	var tip: Vector2 = open.lerp(root + Vector2(-32, 2), p.fold)
	var mid := root.lerp(tip, 0.5) + Vector2(-9, 5)
	canvas.cloth(PackedVector2Array([root + Vector2(8, 0), root.lerp(tip, 0.6) + Vector2(5, -3), tip, mid + Vector2(-6, 6), root + Vector2(-12, 6)]), ramp, 3)
	for i in 7: # Kalem tüyleri
		var at := tip.lerp(mid, i * 0.16)
		canvas.capsule(at, at + Vector2(-6 - i * 0.4, 7), 1.7, 0.8, ramp)
