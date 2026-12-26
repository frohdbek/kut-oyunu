extends "res://tools/sprites/tepegoz.gd"
## Tepegöz faz 2: gözü kızgın şişle dağlanmış (Ögel M2, s. 66). Ölümü yalnızca başının kesilmesidir: Dead karelerinde
## baş yoktur; kopan baş ayrı çizilir (Head) ve oyunda kendi yolunu yuvarlanır (kinsiz_kilic.gd).


func _init() -> void:
	super()
	blind = true
	glow_colors = []
	rest.merge({headless = 0.0, only_head = 0.0})


func draw(canvas: Canvas, p: Dictionary) -> void:
	if p.only_head > 0.5:
		_head(canvas, p)
		return
	super(canvas, p)


func _head(canvas: Canvas, p: Dictionary) -> void:
	if p.headless < 0.5:
		super(canvas, p)
		return
	# Kesik boyun: ortasında kemik, kenarında yırtılmayan dümdüz bir kesik
	var from := _rotated(p, 4, 6)
	var cut := _rotated(p, 12, -1)
	var way := (cut - from).normalized()
	canvas.merged([[from, cut, 12.0, 10.0]], OGRE, OGRE[0])
	for i in 21:
		var t := i / 20.0 * 2.0 - 1.0
		var on := cut + way * 7.0 + way.orthogonal() * t * 9.0
		var deep := sqrt(maxf(1.0 - t * t, 0.0)) * 3.2
		canvas.line(on - way * deep, on + way * deep, Palette.CRIMSON[2 if absf(t) < 0.75 else 1])
	canvas.ellipse(cut + way * 7.0, Vector2(3, 2.6), Palette.BONE)
	for i in 5:
		var drip := cut + way * 7.0 + way.orthogonal() * (i * 3.6 - 7.2)
		canvas.line(drip, drip + Vector2(0, 6 + (i * 5 + int(p.wave * 6.0)) % 7), Palette.CRIMSON[1 + i % 2])


func animations() -> Dictionary:
	var result := super()
	var kneeling := pose({headless = 1.0, hip = Vector2(-6, -23), lean = 74.0, near_foot = Vector2(-32, 0), far_foot = Vector2(16, 0),
			hand = Vector2(26, 34), far_hand = Vector2(36, 32)})
	var jolted := pose({hip = Vector2(-10, -26), lean = 52.0, hand = Vector2(10, 40), far_hand = Vector2(34, 18)}, kneeling)
	var groping := pose({hip = Vector2(-8, -25), lean = 60.0, hand = Vector2(30, -6), far_hand = Vector2(38, -2)}, kneeling)
	var fallen := pose({hip = Vector2(2, -15), lean = 90.0, near_foot = Vector2(-40, 0), far_foot = Vector2(-18, 0),
			hand = Vector2(34, 14), far_hand = Vector2(44, 12)}, kneeling)
	result.Dead = _once([kneeling, jolted] + _tween(jolted, groping, 2) + _waved(groping, 2) + _tween(groping, fallen, 3) + [fallen, fallen], 5.0)
	result.Head = {fps = 1.0, loop = true, frames = [pose({only_head = 1.0, hip = Vector2(-4, 0), lean = 0.0, head = 0.0, jaw = 0.7})]}
	return result
