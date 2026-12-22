extends "res://tools/sprites/kazanci.gd"
## Aşçıbaşı: kazancıların ulusu [UYDURMA]. Dağ gibi göbekli; omzundaki kemik boyunduruğun iki ucunda iki kazan asılı.
## Ağzı dikişli, tek gözü efendisininki gibi oyuk; belinde kurbanlarının kafatasları, elinde satır ağızlı kepçe.

const BIG_HEAD := [
	"......kkkkkk....",
	"....kkSSSSSSk...",
	"...ksSSSSSSSSk..",
	"..ksSSSSSSSSSSk.",
	"..ksSSkkkSSkkkk.",
	".kksSSSSkkSkEekk",
	"kSksSSSSSSSkEESk",
	"kskssSSSSSSSkkSk",
	".kkssSSSSSSSSSSk",
	"..kssscccccccck.",
	"..ksssktktktktk.",
	"..kssscccccccck.",
	"...ksssSSSSSSk..",
	"....kkkssSSkk...",
	".......kkkk.....",
]
const BIG_COLORS := {
	k = Palette.OUTLINE, s = Palette.SALLOW[1], S = Palette.SALLOW[2], t = Palette.BONE[3], c = Palette.CRIMSON[1],
	e = Palette.EMBER[3], E = Palette.EMBER[2],
}


func _init() -> void:
	super()
	zoom = 1.6
	frame_size = Vector2i(200, 160)
	foot = Vector2(100, 152)
	head_rows = BIG_HEAD
	head_colors = BIG_COLORS
	head_anchor = Vector2(6, 11)
	pots = 2
	belly = 7.0
	limb = 1.35


func draw_torso(canvas: Canvas, p: Dictionary) -> void:
	var top := shoulder(p)
	var down := Vector2.DOWN.rotated(deg_to_rad(p.lean))
	var across := Vector2.RIGHT.rotated(deg_to_rad(p.lean))
	var waist: Vector2 = p.hip + Vector2(0, -2)
	canvas.capsule(top + down * 2.0, waist, 7.0, 6.5, Palette.SALLOW)
	# Göbek: önlüğün üstünden taşar, dikiş izli
	var gut := waist + Vector2(4.0, -2.5)
	canvas.ellipse(gut, Vector2(9.0, 8.0), Palette.SALLOW)
	canvas.line(gut + Vector2(0, -6), gut + Vector2(5, 4), Palette.CRIMSON[1], true)
	for i in 4:
		var stitch := gut + Vector2(1.0 + i * 1.3, -4.0 + i * 2.4)
		canvas.line(stitch - Vector2(1.6, -0.8), stitch + Vector2(1.6, -0.8), Palette.CRIMSON[0], true)
	# Bel kuşağında kafatasları
	canvas.line(waist + Vector2(-6.0, 3.5), waist + Vector2(12.0, 4.5), Palette.LEATHER[0], true)
	for i in 3:
		var skull := waist + Vector2(-2.0 + i * 5.0, 5.5)
		canvas.capsule(skull, skull + Vector2(0, 1.0), 1.9, 1.4, Palette.BONE)
		canvas.dot(skull + Vector2(0.7, 0), Palette.OUTLINE)
	# Omuz postu
	canvas.capsule(top - across * 5.0 + down * 1.5, top + across * 2.0 + down * 0.5, 4.2, 3.4, Palette.FUR)
	for i in 6:
		canvas.line(top - across * (6.0 - i * 1.7) + down * 3.0, top - across * (6.6 - i * 1.7) + down * (5.5 + i % 2), Palette.FUR[2], true)


## İlk kazan sırtta, ikincisi boyunduruğun gerisinde daha alçakta asılı.
func _pot_frame(p: Dictionary, index: int) -> Dictionary:
	var frame := super(p, index)
	var tilt: float = p.get("tilt", 0.0)
	frame.size = 8.5
	if index == 0:
		frame.center += Vector2(-2.0, -5.0) * (1.0 - tilt)
	else:
		frame.center = p.hip + Vector2(-15.0 - p.sway * 0.6, -4.0) + Vector2(10.0, -22.0) * tilt
		frame.up = Vector2.UP.rotated(deg_to_rad(-p.sway * 3.0 + 70.0 * tilt))
		frame.side = frame.up.rotated(PI * 0.5)
		frame.size = 7.0
	frame.mouth = frame.center + frame.up * frame.size * 0.75
	return frame


func _pots(canvas: Canvas, p: Dictionary) -> void:
	if pots > 1:
		var second := _pot_frame(p, 1)
		canvas.line(shoulder(p) + Vector2(-5, 0), second.mouth + second.side * 6.0, Palette.IRON[2])
		canvas.line(shoulder(p) + Vector2(-7, -1), second.mouth - second.side * 6.0, Palette.IRON[1])
	super(canvas, p)


## Kepçenin çanağı satır gibi yassı ve geniş.
func draw_weapon(canvas: Canvas, hand: Vector2, angle: float) -> void:
	var direction := blade_direction(angle)
	var side := direction.rotated(PI * 0.5)
	canvas.capsule(hand - direction * 5.0, hand + direction * 15.0, 1.3, 1.3, Palette.BONE)
	canvas.cloth(PackedVector2Array([
		hand + direction * 13.0 - side * 2.0, hand + direction * 26.0 - side * 2.5,
		hand + direction * 27.0 + side * 5.5, hand + direction * 20.0 + side * 7.0, hand + direction * 14.0 + side * 5.0,
	]), Palette.IRON)
	canvas.line(hand + direction * 14.5 + side * 5.0, hand + direction * 27.0 + side * 5.5, Palette.STEEL[3], true)
	canvas.line(hand + direction * 17.0 + side * 3.0, hand + direction * 24.0 + side * 4.0, Palette.CRIMSON[2], true)
