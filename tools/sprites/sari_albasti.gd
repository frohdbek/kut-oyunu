extends "res://tools/sprites/albasti.gd"
## Sarı Albastı: sarışın kız kılığındaki al karısı (İnan s. 169). Güler yüzlü, başında iki küçük keçi boynuzu,
## keten entarisinin altında toynakları belli olur. Teke kılığı: sari_teke.gd.

const GIRL := [
	"....hhhhhhh......",
	"..hhHHHHHHHhh....",
	".hHHHIIIHHHHHh...",
	".hHHIIHHHIIHHHh..",
	"hHHHHIHHIHHHIHHh.",
	"hHHhHHhHHHhHFHHh.",
	"hHHhfFFFHFFFFWHh.",
	"hHIhfFFFFFFFFWW..",
	"hHIhfkkFFFFFkkW..",
	"hHHhfFkkFFFkkFW..",
	"hHHhfkrRkFkrRkW..",
	"hHHhfFkkFFFkkFW..",
	"hHHhffFFFFWFFWW..",
	".hHHhfFFFFfkFWW..",
	".hHHhfkFFFFFFkW..",
	".hHHhfFktktktkF..",
	".hhHHhffkkkkkF...",
	"..hHHhffFFFFF....",
	"..hhHHhffFFF.....",
	"...hHHh.fffF.....",
]
const STRAW: Array[Color] = [Color("3d2412"), Color("8a5a20"), Color("cf9c3e"), Color("f7dd8c")]
const LINEN: Array[Color] = [Color("2a2118"), Color("5d4a30"), Color("94794c"), Color("cdb27a")]
const CREAM: Array[Color] = [Color("5a3a2e"), Color("a87d62"), Color("dcb894"), Color("f8e6c8")]


func _init() -> void:
	super()
	zoom = 0.86
	glow_colors = []
	face_rows = GIRL
	scream_rows = GIRL
	scream_drop = 0.0
	hair = STRAW
	gown = LINEN
	skin = CREAM
	sash = Palette.MOSS
	claw = Palette.LEATHER


func _head(canvas: Canvas, p: Dictionary) -> void:
	var tilt := deg_to_rad(p.lean * 0.4 + p.head)
	var crown := _head_place(p) + Vector2(0, -15).rotated(tilt)
	for side: float in [-1.0, 1.0]:
		var root := crown + Vector2(side * 4.0 + 1.0, 1.0).rotated(tilt)
		var bend := root + Vector2(side * 2.0 - 2.0, -5.0).rotated(tilt)
		canvas.merged([[root, bend, 2.2, 1.6], [bend, bend + Vector2(-4.0, -2.0).rotated(tilt), 1.6, 0.6]], Palette.BONE, Palette.BONE[0])
	super(canvas, p)


func animations() -> Dictionary:
	var all := super()
	var result := {}
	for id: String in ["Idle", "Chase", "Chase_move", "Teleport", "Hurt", "Stunned", "Dead"]:
		result[id] = all[id]
	for claw_id: String in ["claw_1", "claw_2", "claw_3"]:
		for phase: String in ["_windup", "_active", "_recovery"]:
			result[claw_id + phase] = all[claw_id + phase]
	result.Shift = all.Teleport
	# Yalvarış: dizlerinin üstünde, elleri öne açık
	var plead := pose({lean = 22.0, head = -16.0, hip = Vector2(-4, -31), hand = Vector2(22, 4), claws = 60.0, far_hand = Vector2(24, -2), far_claws = 40.0,
			spread = 0.12, hair_flow = Vector2(-0.08, 0.95), hem = Vector2(-4, -1), flare = 1.35})
	result.Plea = {fps = 7.0, loop = true, frames = waving(plead, 8, 0.8)}
	return result
