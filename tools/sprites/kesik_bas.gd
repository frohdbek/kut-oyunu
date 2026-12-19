extends "res://tools/sprites/yelbegen.gd"
## Yelbegen'in kopan başı: boynunun kökü kanlı, hâlâ diri. Boyun yağmurunun başı da buradan çizilir.

const Rage := preload("res://tools/sprites/yelbegen_yarali.gd")


func _init() -> void:
	super()
	frame_size = Vector2i(64, 48)
	foot = Vector2(32, 40)
	hide = Rage.HIDE_RAGE
	hide_far = Rage.HIDE_RAGE_FAR
	rest.merge({tilt = 0.0, lift = 0.0, shut = false}, true)


func draw(canvas: Canvas, p: Dictionary) -> void:
	var at := Vector2(-7, -8.0 - p.lift)
	canvas.merged([[at + Vector2(-11, 3), at + Vector2(2, 0), 5.0, 6.0]], hide, hide[0])
	canvas.ellipse(at + Vector2(-14, 3), Vector2(3, 5), BLOOD)
	canvas.stamp(ROAR if p.roar else HEAD, {
		d = hide[1], D = hide[2], L = hide[3], h = Palette.BONE[1], H = Palette.BONE[2], k = Palette.OUTLINE,
		e = hide[0] if p.shut else Palette.AMBER[1], E = hide[0] if p.shut else Palette.AMBER[2], n = Palette.OUTLINE, t = Palette.BONE[3],
		m = Palette.CRIMSON[1], M = Palette.CRIMSON[2],
	}, at, Vector2(4, 7), p.tilt)
	for i in 5:
		canvas.dot(Vector2(-22 + i * 3, 0), BLOOD[1 + i % 2])


func animations() -> Dictionary:
	return {
		Idle = {fps = 4.0, loop = true, frames = [pose({tilt = 4.0}), pose({tilt = 2.0}), pose({tilt = 4.0}), pose({tilt = 7.0})]},
		Open = {fps = 10.0, loop = false, frames = [pose({tilt = -10.0}), pose({tilt = -24.0, roar = true, lift = 2.0}), pose({tilt = -30.0, roar = true, lift = 3.0})]},
		Bite = {fps = 12.0, loop = false, frames = [pose({tilt = 0.0, roar = true, lift = 6.0}), pose({tilt = 12.0, lift = 3.0}), pose({tilt = 8.0})]},
		Quiet = {fps = 4.0, loop = false, frames = [pose({tilt = 20.0, roar = true, shut = true}), pose({tilt = 14.0, shut = true})]},
	}


func all_animations() -> Dictionary:
	return animations()
