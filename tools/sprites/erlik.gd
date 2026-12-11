extends "res://tools/sprites/kara_golge.gd"
## Erlik Han: yeraltının hakanı ("sen de bir hakansın"; İnan s. 15, 39–40). Kara Gölge'nin iskeleti ve hamleleri,
## ama iki kat boylu: başında kızıl taşlı demir taç ve kıvrık boynuzlar, kulaklarının ardına dolanan kara bıyık,
## dizine inen sakal, kızıl astarlı kara kaftan [YORUM]. Gövdesindeki kor çatlakları ocağının ateşidir.

const CROWN := [
	"kk.........kk",
	".kk.......kk.",
	"..kk.k.k.kk..",
	"..kGkGkGkGk..",
	"..kGGRGGGGk..",
	"..kSSSSSSSk..",
	".kSSdSSSdSSk.",
	".kSSEdSSEdSk.",
	"kBBSSSSSSSBBk",
	"kB.BBBBBBB.Bk",
	"..kbBBBBBbk..",
	"..kbBBBBBbk..",
	"...kbBBBbk...",
	"...kbBBBk....",
	"....kBBk.....",
]

const CROWN_COLORS := {
	k = Palette.OUTLINE, G = Palette.IRON[2], R = Palette.CRIMSON[2], S = Palette.ASH[0], d = Palette.OUTLINE,
	E = Palette.EMBER[3], B = Palette.HAIR[0], b = Palette.HAIR[1],
}


func _init() -> void:
	super()
	zoom = 2.0
	frame_size = Vector2i(192, 160)
	foot = Vector2(96, 152)
	head_rows = CROWN
	head_colors = CROWN_COLORS
	cloak_ramp = Palette.CRIMSON
	tunic_ramp = Palette.HAIR
	shin_ramp = Palette.HAIR
	foot_ramp = Palette.IRON
	sleeve_ramp = Palette.HAIR


## Kara kaftan, kızıl astar, kor çatlakları ve altın kemer.
func draw_torso(canvas: Canvas, p: Dictionary) -> void:
	var top := shoulder(p)
	var down := Vector2.DOWN.rotated(deg_to_rad(p.lean))
	var across := Vector2.RIGHT.rotated(deg_to_rad(p.lean))
	var waist: Vector2 = p.hip + Vector2(0, -2)
	canvas.cloth(PackedVector2Array([
		top - across * 7.0 + down, top - across * 3.0 - down * 1.5, top + across * 5.0 - down,
		top + across * 7.0 + down * 3.0, waist + Vector2(6.0, 0.5), waist + Vector2(-6.0, 0.5),
	]), Palette.HAIR)
	canvas.line(top + across * 1.0, waist + Vector2(1, 0), Palette.CRIMSON[2], true)
	var glow: float = p.get("glow", 0.5)
	for crack: Vector2 in [Vector2(-3, 4), Vector2(3, 6), Vector2(-2, 9)]:
		var at := top + down * crack.y + across * crack.x
		canvas.dot(at, Palette.EMBER[2] if glow > 0.7 else Palette.EMBER[1], true)
	canvas.line(waist + Vector2(-6, 0), waist + Vector2(6, 0), Palette.GOLD[1], true)
	canvas.dot(waist + Vector2(1, 0), Palette.GOLD[3], true)
