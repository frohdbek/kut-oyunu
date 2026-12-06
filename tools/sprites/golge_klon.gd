extends "res://tools/sprites/albasti.gd"
## Albastı'nın gölgeden kopyası: küçük, mavimsi, takısız ve yüzsüz. Yalnızca gözleri bellidir.

const SHADOW_FACE := [
	"...hhhhhh...",
	".hhHHHHHhh..",
	"hHHHIHHHHHh.",
	"hHIHHHHHHHh.",
	"hHIhffFFFFFh",
	"hHHhfFFFFFWh",
	"hHHhkkkFkkkh",
	"hHHhkrRkkrRh",
	"hHHhfkkFfkkh",
	".hHhffFFFFF.",
	".hHHhffFFFF.",
	".hHHhfkkkk..",
	"..hHhffFF...",
	"..hHHhff....",
]


func _init() -> void:
	super()
	frame_size = Vector2i(144, 112)
	foot = Vector2(72, 108)
	zoom = 0.75
	glow_colors = []
	face_rows = SHADOW_FACE
	scream_rows = SHADOW_FACE
	face_anchor = Vector2(5, 13)
	scream_drop = 0.0
	hair = Palette.GHOST_VEIL
	gown = Palette.GHOST_GOWN
	skin = Palette.GHOST_SKIN
	sash = Palette.GHOST_VEIL
	claw = Palette.GHOST_SKIN


func animations() -> Dictionary:
	var boss := super()
	var result := {}
	for id: String in ["Idle", "Chase", "Chase_move"]:
		result[id] = boss[id]
	for phase: String in ["_windup", "_active", "_recovery"]:
		result["klon_claw" + phase] = boss["claw_1" + phase]
	result.Hurt = boss.Hurt
	result.Stunned = boss.Stunned
	# 0,4 saniyede dağılır.
	result.Dead = _once(_vanish([boss.Hurt.frames[0], boss.Stunned.frames[0]], 6), 15.0)
	return result
