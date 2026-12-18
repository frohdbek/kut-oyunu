extends RefCounted
## Altı kanatlı gürz: demir saplı, başında altı kalın dilim. Alp'in elinde ve dala saplıyken çizilir.

const Palette := preload("res://tools/sprites/palette.gd")
const Canvas := preload("res://tools/sprites/pixel_canvas.gd")


static func draw(canvas: Canvas, hand: Vector2, direction: Vector2) -> void:
	var side := direction.rotated(PI * 0.5)
	for offset: float in [0.0, 0.8, 1.6]:
		canvas.line(hand - direction * 4.0 + side * (offset - 0.8), hand + direction * 14.0 + side * (offset - 0.8), Palette.IRON[1 + int(offset)])
	for i in 3:
		canvas.dot(hand + direction * (3.0 + i * 2.5), Palette.CRIMSON[3])
	var head := hand + direction * 18.0
	canvas.capsule(head - direction * 4.0, head + direction * 4.0, 3.0, 3.0, Palette.IRON)
	for wing: float in [-5.0, -2.6, 2.6, 5.0]: # Öne ve yana bakan dilimler
		var tone := 3 if wing > 0.0 else 2
		canvas.line(head - direction * 3.5 + side * wing * 0.7, head + side * wing, Palette.STEEL[tone])
		canvas.line(head + side * wing, head + direction * 4.0 + side * wing * 0.7, Palette.STEEL[tone])
		canvas.line(head - direction * 2.0 + side * wing * 0.8, head + direction * 2.5 + side * wing * 0.8, Palette.STEEL[tone - 1])
	canvas.line(head - direction * 4.0, head + direction * 5.0, Palette.STEEL[3])
	canvas.dot(head + direction * 6.0, Palette.GOLD[3])
	canvas.line(hand + direction * 13.0 - side * 2.2, hand + direction * 13.0 + side * 2.2, Palette.GOLD[2])
	canvas.dot(hand - direction * 5.0, Palette.GOLD[2])
