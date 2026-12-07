extends RefCounted
## Alp baltası: deri sarılı uzun sap, sakallı çelik ağız. Hem alp'in elinde hem toprağa saplıyken çizilir.

const Palette := preload("res://tools/sprites/palette.gd")
const Canvas := preload("res://tools/sprites/pixel_canvas.gd")
const HEAD_CENTER := 15.5 ## Ağzın elden uzaklığı
const HEAD_DEPTH := 7.0 ## Sapla ağız arası


## edge: 1 ise ağız saat yönüne, -1 ise tersine bakar.
static func draw(canvas: Canvas, hand: Vector2, direction: Vector2, edge := 1.0) -> void:
	var side := direction.rotated(PI * 0.5) * edge
	for offset: float in [0.0, 0.8]:
		canvas.line(hand - direction * 5.0 + side * offset, hand + direction * 19.0 + side * offset,
				Palette.LEATHER[2 if offset == 0.0 else 3])
	for i in 3:
		canvas.dot(hand + direction * (4.0 + i * 2.5), Palette.GOLD[1])
	# Ağız saptan uzaklaştıkça açılır, altı sakal gibi sarkar.
	for step in range(-4, int(HEAD_DEPTH * 2.0) + 1):
		var depth := step * 0.5
		var spread := pow(maxf(depth, 0.0) / HEAD_DEPTH, 1.4)
		var tone := 3 if depth > HEAD_DEPTH - 1.3 else (2 if depth > 3.0 else 1)
		var low := HEAD_CENTER - lerpf(1.8, 5.2, spread)
		var high := HEAD_CENTER + lerpf(1.8, 3.6, spread)
		for i in int((high - low) * 2.0) + 1:
			canvas.dot(hand + direction * (low + i * 0.5) + side * depth, Palette.STEEL[tone])
	canvas.dot(hand + direction * HEAD_CENTER + side * 2.4, Palette.GOLD[3])
	canvas.dot(hand + direction * 19.5, Palette.STEEL[2])
	canvas.dot(hand - direction * 5.5, Palette.GOLD[2])
