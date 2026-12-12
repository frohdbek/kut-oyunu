extends "res://tools/environment/prop.gd"
## Taş merdivenin basamakları: yan yana dört çeşit (12 px genişlik). Üstte aşınmış basamak taşı, altında örgü taş.
## StoneStair her basamağa birini keser.

const STEP := 12
const DEPTH := 56


func _init() -> void:
	super()
	frame_size = Vector2i(STEP * 4, DEPTH)
	foot = Vector2(0, DEPTH)


func draw_light(canvas: Canvas, _p: Dictionary) -> void:
	for kind in 4:
		for x in STEP:
			for y in DEPTH:
				canvas.dot(Vector2(kind * STEP + x, y - DEPTH), _color(kind, x, y))


func _color(kind: int, x: int, y: int) -> Color:
	var grain := noise(x + kind * 17.0, y * 3.0 + kind)
	# Basamak taşı: 5 px; burnu aşınmış, dibinde gölge
	if y < 5:
		if y == 0:
			return STONE[3] if grain > 0.25 else STONE[2].lightened(0.1)
		if y == 4:
			return STONE[0]
		if x == 0 or x == STEP - 1:
			return STONE[1]
		return STONE[2] if grain > 0.3 else STONE[1].lightened(0.08)
	# Örgü: 8 px sıralar, şaşırtmalı derzler
	var row := int((y - 5) / 8.0)
	var joint := posmod(x + kind * STEP + (row % 2) * 9, 18)
	var deep := clampf((y - 5) / float(DEPTH), 0.0, 1.0) * 0.45
	if posmod(y - 5, 8) == 7 or joint == 0:
		return STONE[0].darkened(deep)
	var tone := STONE[1].lerp(STONE[2], 0.35 if posmod(y - 5, 8) == 0 else 0.12 * grain)
	return tone.darkened(deep)
