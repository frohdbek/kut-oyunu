extends RefCounted
## Mızrak: uzun ağaç sap, yaprak biçimli demir uç, ucun altında kızıl püskül. Elde ve düşmüşken çizilir.

const Palette := preload("res://tools/sprites/palette.gd")
const Canvas := preload("res://tools/sprites/pixel_canvas.gd")
const BUTT := 11.0 ## Sapın elin gerisinde kalan boyu
const SHAFT := 21.0 ## Sapın elin önündeki boyu
const HEAD := 6.0 ## Demir ucun boyu


static func draw(canvas: Canvas, hand: Vector2, direction: Vector2) -> void:
	var side := direction.rotated(PI * 0.5)
	canvas.line(hand - direction * BUTT, hand + direction * SHAFT, Palette.LEATHER[2])
	canvas.line(hand - direction * BUTT + side * 0.7, hand + direction * SHAFT + side * 0.7, Palette.LEATHER[3])
	canvas.dot(hand - direction * (BUTT + 0.5), Palette.STEEL[1])
	# Püskül ucun hemen altından sarkar.
	var neck := hand + direction * SHAFT
	for i in 3:
		canvas.line(neck + side * (i - 1.0) * 0.8, neck + side * (i - 1.0) * 0.8 + Vector2(0, 3.5 + i % 2), Palette.CRIMSON[2 + i % 2])
	# Yaprak biçimli uç: ortası geniş, iki ucu ince.
	for step in int(HEAD * 2.0) + 1:
		var along := step * 0.5
		var width := sin(along / HEAD * PI) * 1.8 + 0.4
		var at := neck + direction * along
		canvas.line(at - side * width, at + side * width, Palette.STEEL[2 if along < HEAD * 0.6 else 3])
	canvas.line(neck, neck + direction * HEAD, Palette.STEEL[1], true)
	canvas.dot(neck + direction * (HEAD + 0.5), Palette.STEEL[3])
