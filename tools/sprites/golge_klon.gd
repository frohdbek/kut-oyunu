extends "res://tools/sprites/albasti_dort.gd"
## Albastı'nın gölge klonu: 2. formun (klonlar yalnızca o formda çıkar) küçük, mavimsi, bezsiz kopyası. Yalnızca gözleri bellidir.

const SHADOW_FACES := [
	["..FFFFFWW..", ".fFFFWWWWW.", ".fFFFWWWWW.", "ffmmFFmmWW.", "ffmimFmimW.", "ffFmFFFmFW.", ".fFFFFWWWW.", ".ffFFFFFWW.", ".fmmmmmmmW.", "..ffFFFFW..", "...fFFF...."],
	["..FFFFFWW..", ".fFFFWWWWW.", "ffmmFFmmWW.", "ffmimFmimW.", "ffFmFFFmFW.", ".fFFFFWWWW.", ".mmmmmmmmW.", ".fmkkkkkmW.", "..fmkkkmW..", "..ffmmmF...", "...fFFF...."],
	["..FFFFFWW..", ".fFFFWWWWW.", "ffmmFFmmWW.", "ffmimFmimW.", "ffFmFFFmFW.", ".mmmmmmmmW.", ".mkkkkkkkm.", ".mkkDDDkkm.", ".fmkDDDkm..", "..mkkkkkm..", "..ffmmmm...", "...fFFF...."],
]


func _init() -> void:
	super()
	frame_size = Vector2i(176, 124)
	foot = Vector2(88, 118)
	zoom = 0.62
	glow_colors = []
	faces = SHADOW_FACES
	face_anchor = Vector2(5, 6)
	hair = Palette.GHOST_VEIL
	hair_far = [Palette.GHOST_VEIL[0], Color("10152a"), Palette.GHOST_VEIL[1], Palette.GHOST_VEIL[2]]
	skin = Palette.GHOST_SKIN
	skin_far = [Palette.GHOST_VEIL[0], Color("2a3459"), Color("44527f"), Palette.GHOST_SKIN[2]]
	shroud = Palette.GHOST_GOWN
	nail = Palette.GHOST_SKIN
	iris = Palette.EYE[1]
	throat = Color("6d2140")
	has_things = false


func animations() -> Dictionary:
	var boss := super()
	var result := {}
	for id: String in ["Idle", "Chase", "Chase_move"]:
		result[id] = boss[id]
	for phase: String in ["_windup", "_active", "_recovery"]:
		result["klon_claw" + phase] = boss["claw_1" + phase]
	result.Hurt = boss.Hurt
	result.Stunned = boss.Stunned
	result.Dead = _once(_tween(boss.Hurt.frames[0], boss.Stunned.frames[0], 6), 15.0) # 0,4 saniyede dağılır
	return result
