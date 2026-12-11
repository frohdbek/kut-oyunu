extends "res://tools/sprites/kara_golge.gd"
## Yek (kara neme): Erlik'e bağlı kötü ruhların genel adı (İnan s. 41). Kara Gölge'nin iskeleti ve hamleleri,
## ama başı boynuzlu ve çıplak, teni is kara, sırtı kızıl; göğsündeki boşluk yerine ağzında ve gözünde kor [YORUM].

const YEK_HEAD := [
	"..k.....k....",
	"..kk...kk....",
	"...kk.kk.....",
	"...kkkkk.....",
	"..kSSSSSk....",
	".kSSSSSSSk...",
	".kSSSSdSSk...",
	".kSsSSEdSSk..",
	".kSsSSSSSSk..",
	".kSsSSSSkkk..",
	".kssSSEeEk...",
	"..ksSSSSk....",
	"...kkkkk.....",
]

const YEK_COLORS := {
	k = Palette.OUTLINE, S = Palette.HAIR[2], s = Palette.HAIR[1], d = Palette.OUTLINE,
	E = Palette.EMBER[2], e = Palette.EMBER[3],
}


func _init() -> void:
	super()
	head_rows = YEK_HEAD
	head_colors = YEK_COLORS
	head_anchor = Vector2(5, 11)
	cloak_ramp = Palette.CRIMSON
	tunic_ramp = Palette.HAIR
	shin_ramp = Palette.HAIR
	foot_ramp = Palette.HAIR
	sleeve_ramp = Palette.HAIR


## Zırhsız, is kara gövde; kaburgalarda kor çatlakları.
func draw_torso(canvas: Canvas, p: Dictionary) -> void:
	var top := shoulder(p)
	var down := Vector2.DOWN.rotated(deg_to_rad(p.lean))
	var across := Vector2.RIGHT.rotated(deg_to_rad(p.lean))
	var waist: Vector2 = p.hip + Vector2(0, -2)
	canvas.cloth(PackedVector2Array([
		top - across * 6.0 + down, top - across * 3.0 - down * 1.5, top + across * 4.5 - down,
		top + across * 6.5 + down * 3.0, waist + Vector2(5.0, 0.5), waist + Vector2(-5.0, 0.5),
	]), Palette.HAIR)
	var glow: float = p.get("glow", 0.5)
	for row in 3:
		var left := top - across * 4.0 + down * (3.0 + row * 2.8)
		canvas.line(left, left + across * (7.0 - row) + down * 0.6, Palette.EMBER[1] if glow < 0.8 else Palette.EMBER[2], true)
	canvas.line(waist + Vector2(-5, 0), waist + Vector2(5, 0), Palette.CRIMSON[1], true)
