extends "res://tools/sprites/kulakli.gd"
## Temir Kan: Erlik'in oğullarından (İnan s. 40), demirhanenin bekçisi. Baştan ayağa kara demir, boynuzlu tolga;
## elinde örs çekici; göğüs pullarının arasından kor sızar [YORUM]. Kulaklı'nın pozlarını kullanır.

const HELM := [
	"k.........k..",
	"kk.......kk..",
	".kk.....kk...",
	"..kIIIIIk....",
	".kIJJJJJIk...",
	".kIJKKKJJIk..",
	"kIIIIIIIIIIk.",
	"kIdddddddIk..",
	"kIdEdddEdIk..",
	"kIIdddddIIk..",
	".kIIIIIIIk...",
	"..kIIIIIk....",
	"...kkkkk.....",
]

const HELM_COLORS := {
	k = Palette.OUTLINE, I = Palette.IRON[1], J = Palette.IRON[2], K = Palette.IRON[3],
	d = Palette.OUTLINE, E = Palette.EMBER[3],
}


func _init() -> void:
	super()
	zoom = 1.45
	frame_size = Vector2i(136, 112)
	foot = Vector2(68, 108)
	head_rows = HELM
	head_colors = HELM_COLORS
	head_anchor = Vector2(5, 10)
	cloak_ramp = Palette.IRON
	tunic_ramp = Palette.IRON
	shin_ramp = Palette.IRON
	foot_ramp = Palette.HAIR
	sleeve_ramp = Palette.IRON


## Demir pullu gövde, pulların arasından kor.
func draw_torso(canvas: Canvas, p: Dictionary) -> void:
	var top := shoulder(p)
	var down := Vector2.DOWN.rotated(deg_to_rad(p.lean))
	var across := Vector2.RIGHT.rotated(deg_to_rad(p.lean))
	var waist: Vector2 = p.hip + Vector2(0, -2)
	canvas.cloth(PackedVector2Array([
		top - across * 7.0 + down, top - across * 3.0 - down * 1.5, top + across * 5.0 - down,
		top + across * 7.5 + down * 3.0, waist + Vector2(6.0, 0.5), waist + Vector2(-6.0, 0.5),
	]), Palette.IRON)
	var glow: float = p.get("glow", 0.5)
	for row in 4:
		var left := top - across * 6.0 + down * (2.5 + row * 2.6)
		canvas.line(left, left + across * 12.0, Palette.EMBER[1] if glow < 0.8 else Palette.EMBER[2], true)
	canvas.line(waist + Vector2(-6, 0), waist + Vector2(6, 0), Palette.LEATHER[1], true)


## Örs çekici: kalın sap, kara demir baş.
func draw_weapon(canvas: Canvas, hand: Vector2, angle: float) -> void:
	var direction := blade_direction(angle)
	var side := direction.rotated(PI * 0.5)
	canvas.line(hand - direction * 3.0, hand + direction * 17.0, Palette.LEATHER[2])
	var head := hand + direction * 19.0
	canvas.capsule(head - side * 4.0, head + side * 4.0, 3.8, 3.8, Palette.IRON)
	canvas.dot(head + side * 3.0, Palette.EMBER[2], true)
