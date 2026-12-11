extends "res://tools/sprites/kulakli.gd"
## Aldaçı: Erlik'in elçisi; yaklaştığı yerde kamın davulu kirlenir (İnan s. 94–95). Uzun, kara cübbeli,
## yüzü kurum kara bir maske; asasının ucunda kanı kurumuş küçük bir davul asılı [YORUM].
## Kulaklı'nın pozlarını kullanır; yalnızca boyu, başı, cübbesi ve asası kendinedir.

const MASK := [
	"....kkkkk....",
	"...kHHHHHk...",
	"..kHHHHHHHk..",
	"..kmmmmmmmk..",
	"..kmMMMMMmk..",
	"..kmMdMMdMk..",
	"..kmMMMMMMk..",
	"..kmMMMMMk...",
	"..kmmMMMmk...",
	"...kmmmmk....",
	"....kkkk.....",
]

const MASK_COLORS := {
	k = Palette.OUTLINE, H = Palette.VEIL[1], m = Palette.ASH[0], M = Palette.ASH[1], d = Palette.EYE[0],
}

const DRUM_SKIN: Array[Color] = [Color("2b1a14"), Color("4f3322"), Color("6d4a33"), Color("8a6248")]


func _init() -> void:
	super()
	zoom = 1.15
	head_rows = MASK
	head_colors = MASK_COLORS
	head_anchor = Vector2(6, 10)
	cloak_ramp = Palette.VEIL
	tunic_ramp = Palette.VEIL
	shin_ramp = Palette.VEIL
	foot_ramp = Palette.HAIR
	sleeve_ramp = Palette.VEIL
	rest.merge({hip = Vector2(-1, -19.0), lean = 12.0, head = 0.0}, true)


## Uzun kara cübbe, göğsünde kemik boncuk dizisi.
func draw_torso(canvas: Canvas, p: Dictionary) -> void:
	var top := shoulder(p)
	var down := Vector2.DOWN.rotated(deg_to_rad(p.lean))
	var across := Vector2.RIGHT.rotated(deg_to_rad(p.lean))
	var hem: Vector2 = p.hip + Vector2(0, 14)
	canvas.cloth(PackedVector2Array([
		top - across * 5.0, top + across * 5.0, hem + Vector2(7.0, 0), hem + Vector2(-8.0, 0),
	]), Palette.VEIL, 2)
	for i in 4:
		canvas.dot(top + down * (3.0 + i * 2.5) + across * 1.0, Palette.BONE[2], true)


## Asa, ucunda iple asılı küçük kirli davul.
func draw_weapon(canvas: Canvas, hand: Vector2, angle: float) -> void:
	var direction := blade_direction(angle)
	var side := direction.rotated(PI * 0.5)
	canvas.line(hand - direction * 6.0, hand + direction * 22.0, Palette.LEATHER[2])
	var drum := hand + direction * 22.0 + side * 3.0
	canvas.ellipse(drum, Vector2(3.5, 3.5), DRUM_SKIN)
	canvas.dot(drum + Vector2(-1, -1), Palette.CRIMSON[1], true)
	canvas.dot(drum + Vector2(1, 1), Palette.OUTLINE, true)
