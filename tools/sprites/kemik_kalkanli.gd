extends "res://tools/sprites/kalkanli_golge.gd"
## Mağaranın Kalkanlı Gölgesi: hanın savaşçılarından biri deve yem olmuş [YORUM]. Miğferinin yerinde koç kafatası,
## kalkanı devin yediği alpların kaburgasından; aynı hamleler, bambaşka görünüş.

const RAM := [
	"....hhhh......",
	"...hHHHHh.....",
	"..hHh.hHHkk...",
	"..hH...hBBBk..",
	"..hHh.kbBBBBk.",
	"...hHkbBBBBBBk",
	"....hkbBkkBBBk",
	"....kbbkEekBBk",
	"....kbbBkkBBBk",
	".....kbbBBBdBk",
	"......kbbbBBBk",
	".......kbtbtk.",
	"........k.k...",
]
const RAM_COLORS := {
	k = Palette.OUTLINE, b = Palette.BONE[1], B = Palette.BONE[2], t = Palette.BONE[3], d = Palette.BONE[0],
	h = Palette.LEATHER[1], H = Palette.LEATHER[3], e = Palette.EMBER[3], E = Palette.EMBER[2],
}


func _init() -> void:
	super()
	head_rows = RAM
	head_colors = RAM_COLORS
	head_anchor = Vector2(7, 11)
	cloak_ramp = Palette.CRIMSON
	tunic_ramp = Palette.LEATHER
	shin_ramp = Palette.BONE
	foot_ramp = Palette.LEATHER
	sleeve_ramp = Palette.DUST


## Kaburgalar omurgaya bağlı; ortasında kafatası.
func _shield(canvas: Canvas, at: Vector2) -> void:
	canvas.ellipse(at, SHIELD_RADIUS - Vector2(1.0, 1.0), Palette.LEATHER)
	canvas.capsule(at + Vector2(-0.5, -14), at + Vector2(-0.5, 14), 1.1, 1.1, Palette.BONE)
	for i in 6:
		var y := -11.0 + i * 4.4
		var reach_x := 5.8 * sqrt(maxf(1.0 - pow(y / 16.0, 2.0), 0.1))
		canvas.capsule(at + Vector2(-0.5, y), at + Vector2(reach_x, y + 1.6), 1.0, 0.7, Palette.BONE)
		canvas.capsule(at + Vector2(-0.5, y), at + Vector2(-reach_x, y + 1.6), 1.0, 0.7, Palette.BONE)
	canvas.capsule(at + Vector2(0.4, -1.5), at + Vector2(0.4, 1.0), 3.0, 2.2, Palette.BONE)
	canvas.dot(at + Vector2(-0.6, -1.5), Palette.EMBER[2])
	canvas.dot(at + Vector2(1.6, -1.5), Palette.EMBER[2])
