extends "res://tools/sprites/albasti.gd"
## Azgın Ocak İyesi: az beslenmiş ocağın ruhu. Ak saçlı, kızıl alevden kaftanlı bir kadın;
## külün içinde çömelir, yaklaşınca doğrulur. Albastı'nın iskeletinden, küçük ve ateş renkli.


func _init() -> void:
	super()
	frame_size = Vector2i(144, 112)
	foot = Vector2(72, 108)
	zoom = 0.72
	glow_colors = []
	hair = Palette.BONE
	gown = Palette.EMBER
	skin = Palette.ASH
	sash = Palette.CRIMSON
	claw = Palette.EMBER


func animations() -> Dictionary:
	var boss := super()
	var result := {}
	# Külde çömelmiş bekler (Idle), doğrulur (Rise)
	result.Idle = {fps = 5.0, loop = true, frames = [boss.Stunned.frames[0], boss.Stunned.frames[2], boss.Stunned.frames[4]]}
	result.Rise = _once(boss.Summon.frames.slice(0, 6), 9.0)
	for id: String in ["Chase", "Chase_move", "Hurt", "Stunned"]:
		result[id] = boss[id]
	for phase: String in ["_windup", "_active", "_recovery"]:
		result["ocak_alev" + phase] = boss["claw_2" + phase]
		result["ocak_kul" + phase] = boss["slam" + phase]
	result.Dead = _once(_tween([boss.Hurt.frames[0], boss.Stunned.frames[0]], 8), 12.0)
	return result
