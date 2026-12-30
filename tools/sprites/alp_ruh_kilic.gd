extends "res://tools/sprites/alp_ruh.gd"
## Kınsız kılıcı taşıyan ruh (OT-208): kılıç her karede elindedir, ruhun gök renklerinden örülür, aynı ışığı alır.
## Koçboynuzu balçak ve namludaki harfler kayadaki kılıçtan (duvardaki_kilic.gd), boyu ruha göredir.

const KUT: Array[Color] = [Color("16294a"), Color("35608f"), Color("7db0d6"), Color("d2eefb")]
const EDGE := Color("fafeff")
const LENGTH := 33.0 ## Balçaktan uca

var _marks: Array[Color] = [KUT[0], KUT[1], KUT[2], KUT[3], EDGE]


func _init() -> void:
	super()
	frame_size = Vector2i(136, 128)
	foot = Vector2(68, 104)


func animations() -> Dictionary:
	var result := super()
	var held := {no_blade = false}
	var hover: Dictionary = pose(held, result.Idle.frames[0])
	result.Idle.frames = _armed(result.Idle.frames, {hand = Vector2(4, 9), blade = 118.0}) # Yanında, ucu öne aşağı
	result.Fly.frames = _armed(result.Fly.frames, {hand = Vector2(-7, 7), blade = 252.0}) # Ardında sürüklenir
	result.Rip.frames = _armed(result.Rip.frames, {hand = Vector2(-5, 8), blade = 232.0})
	var ready := pose({hip = Vector2(-1, -22), lean = -4.0, sway = 1.0}, hover)
	# Savuruş: omzun ardından öne, aşağıya
	result.Cut_windup = {fps = 24.0, loop = false, frames = [
		pose({hand = Vector2(2, -7), blade = -10.0, far_hand = Vector2(8, 3), lean = 0.0}, ready),
		pose({hand = Vector2(-6, -7), blade = -62.0, far_hand = Vector2(10, 1), lean = -10.0, sway = -1.0}, ready),
	]}
	result.Cut_active = {fps = 24.0, loop = false, frames = [
		pose({hip = Vector2(2, -22), hand = Vector2(10, -7), blade = 38.0, far_hand = Vector2(-2, 6), lean = 12.0, sway = 3.0}, ready),
		pose({hip = Vector2(3, -21), hand = Vector2(12, 5), blade = 108.0, far_hand = Vector2(-7, 5), lean = 24.0, sway = 5.0}, ready),
	]}
	result.Cut_recovery = {fps = 12.0, loop = false, frames = [
		pose({hip = Vector2(3, -21), hand = Vector2(8, 10), blade = 146.0, far_hand = Vector2(-5, 7), lean = 22.0, sway = 3.0}, ready),
		pose({hip = Vector2(1, -22), hand = Vector2(5, 10), blade = 128.0, far_hand = Vector2(2, 8), lean = 12.0, sway = 1.5}, ready),
	]}
	# Kavrayış ve kuşanma: iki eliyle önünde dik tutar, sonra göğe kaldırır
	var grip := pose({hand = Vector2(10, 2), far_hand = Vector2(8, 5), blade = 4.0, lean = 4.0, head = -6.0}, ready)
	result.Grip = {fps = 7.0, loop = true, frames = _armed(_drift(grip), {})}
	result.Take = {fps = 7.0, loop = true, frames = _armed(_drift(pose({no_blade = true}, grip)), {no_blade = true})}
	var raised := pose({hip = Vector2(0, -23), hand = Vector2(5, -11), far_hand = Vector2(9, 5), blade = 6.0, lean = -8.0, head = -14.0, sway = -1.0}, ready)
	result.Raised = {fps = 7.0, loop = true, frames = _armed(_drift(raised), {})}
	return result


func _armed(frames: Array, extra: Dictionary) -> Array:
	return frames.map(func(frame: Dictionary) -> Dictionary: return pose({no_blade = false}.merged(extra, true), frame))


func _blade(canvas: Canvas, hand: Vector2, angle: float) -> void:
	var along := blade_direction(angle)
	var side := along.rotated(PI * 0.5)
	for i in int(LENGTH * 3.0):
		var t := i / (LENGTH * 3.0)
		var half := 1.7 if t < 0.82 else lerpf(1.7, 0.0, (t - 0.82) / 0.18)
		var at := hand + along * (5.0 + t * LENGTH)
		for x: float in [-1.7, -0.85, 0.0, 0.85, 1.7]:
			if absf(x) <= half + 0.2:
				canvas.dot(at + side * x, EDGE if x > 0.9 else KUT[3] if x > 0.0 else KUT[2] if x > -1.0 else KUT[1])
	for i in 7: # Namludaki harfler
		canvas.dot(hand + along * (9.0 + i * 3.4), KUT[0] if i % 3 != 2 else EDGE, true)
	canvas.line(hand - along * 5.0, hand + along * 3.0, KUT[2])
	canvas.line(hand - along * 5.0 + side, hand + along * 3.0 + side, KUT[1])
	for x: float in [-1.0, 1.0]: # Koçboynuzu balçak
		canvas.line(hand + along * 4.0, hand + along * 4.0 + side * x * 4.5, KUT[3])
		canvas.line(hand + along * 3.0, hand + along * 3.0 + side * x * 4.0, KUT[1])
		canvas.dot(hand + along * 2.6 + side * x * 5.2, KUT[2])
		canvas.dot(hand + along * 1.6 + side * x * 5.0, KUT[2])
	canvas.dot(hand - along * 5.6, EDGE)


## Kılıç dağılmaz: bedenin ucu dumana karışırken namlu bütün kalır.
func _keeps(color: Color) -> bool:
	return _marks.any(color.is_equal_approx)
