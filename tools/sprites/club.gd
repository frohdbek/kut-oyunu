extends RefCounted
## Çoban çomağı: eğri başlı ardıç değneği, başı demir halkayla sarılı. Alp'in elinde ve toprağa saplıyken çizilir.

const Palette := preload("res://tools/sprites/palette.gd")
const Canvas := preload("res://tools/sprites/pixel_canvas.gd")


static func draw(canvas: Canvas, hand: Vector2, direction: Vector2) -> void:
	var side := direction.rotated(PI * 0.5)
	for offset: float in [0.0, 0.8]:
		canvas.line(hand - direction * 3.0 + side * offset, hand + direction * 15.0 + side * offset,
				Palette.LEATHER[2 if offset == 0.0 else 3])
	# Eğri baş: ucunda geriye kıvrılan kalın topuz
	var head := hand + direction * 17.0
	canvas.ellipse(head - side * 0.8, Vector2(3.2, 3.2), Palette.LEATHER)
	canvas.ellipse(head - side * 2.6 - direction * 1.6, Vector2(2.2, 2.2), Palette.LEATHER)
	canvas.dot(head + direction * 1.2, Palette.LEATHER[3])
	canvas.line(hand + direction * 13.0 - side * 1.6, hand + direction * 13.0 + side * 2.0, Palette.STEEL[2])
	canvas.dot(hand - direction * 3.5, Palette.BONE[2])
