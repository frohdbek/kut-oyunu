extends "res://tools/environment/prop.gd"
## Ucu yontulmuş kazıklardan sur parçası; biri kırık, birinde kafatası.

const SKULL := [
	".www..",
	"wWWWw.",
	"WWWWWw",
	"WkkWkW",
	"WkkWkW",
	".WWkW.",
	".wWwW.",
]


func _init() -> void:
	super()
	frame_size = Vector2i(80, 72)
	foot = Vector2(38, 70)


func draw(canvas: Canvas, _p: Dictionary) -> void:
	for stake: Array in [[-27, 48, 2], [-17, 55, -1], [-7, 43, 1], [3, 53, 0], [13, 27, 3], [23, 50, -2]]:
		var base := Vector2(stake[0], 1)
		var top := Vector2(stake[0] + stake[2], -stake[1])
		beam(canvas, base, top, 4.0, TIMBER)
		if stake[1] < 30:
			# Kırık kazığın kıymıkları
			for i in 4:
				canvas.line(top + Vector2(-3 + i * 2, 1), top + Vector2(-3 + i * 2, -2 - noise(i, 3.0) * 5.0), TIMBER[2])
			continue
		canvas.cloth(PackedVector2Array([top + Vector2(-4, 1), top + Vector2(0.5, -9), top + Vector2(4, 1)]), [TIMBER[0], TIMBER[2], TIMBER[3], ROPE[2]])
	beam(canvas, Vector2(-33, -20), Vector2(31, -22), 2.0, TIMBER)
	for x: float in [-27.0, -17.0, -7.0, 3.0, 23.0]:
		rope_tie(canvas, Vector2(x, -21), 2.0, 5)
	canvas.stamp(SKULL, {w = Palette.BONE[0], W = Palette.BONE[1], k = Palette.OUTLINE}, Vector2(2, -62), Vector2(3, 3), 6.0)
