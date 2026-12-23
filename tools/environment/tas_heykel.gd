extends "res://tools/environment/prop.gd"
## Taş heykel: elinde kadeh tutan, kemerli, bıyıklı taş savaşçı. Ölenin kendisini gösterir, balbal değildir (İnan, s. 230);
## Kurgan Yazısı'nda hanın yazıtının yanında tek başına durur.

const FIGURE := [
	".....sssssss......",
	"....sSSSSSSSs.....",
	"...sSSSSSLLLSs....",
	"...sSSSSSLLLLs....",
	"...sSkkkSSkkkLs...",
	"...sSSkkSSkkSLs...",
	"..ssSSSSkSSSSLs...",
	"..sSSSSSkSSSSLs...",
	"..sSSSSkkkSSSLs...",
	"...sSkkkSkkkSLs...",
	"...sSkSSSSSkSs....",
	"....sSSSkkSSLs....",
	"....ssSSSSSLs.....",
	"...ssssssssssss...",
	"..sSSSSSSSSSLLLs..",
	".sSSSSSSSSSSSLLLs.",
	".sSSkSSSSSSSSkLLs.",
	".sSSkSSkkkkSSkLLs.",
	".sSSkSSkSLkSSkLLs.",
	".sSSkSSSkkSSSkLLs.",
	".sSSSkSSkkSSkSLLs.",
	".sSSSkkSSSSkkSLLs.",
	".sSSSSkkkkkkSSLLs.",
	".sSSSSkSkSkSkSLLs.",
	".sSSSSSSSSSSSSLLs.",
	".skkkkkkkkkkkkkks.",
	".sSSkLkSSkLkSSLLs.",
	".skkkkkkkkkkkkkks.",
	".sSSSSSkSSSSSSLLs.",
	".sSSSSSkSSSSSSLLs.",
	".sSSSSkSSSSSkSLLs.",
	".sSSSSkSSSSkSSLLs.",
	".sSSSSSSSSSkSSLLs.",
	".mSSSSSSSSSSkSLLs.",
	"mMmSSSSSSSSSSSLLs.",
	"MMMmSSmSSSSSSSLLss",
	"mMMMmmMmSSSSSmSLLs",
	"mmMMMMMMmSSmmMmLLs",
]


func _init() -> void:
	super()
	frame_size = Vector2i(28, 44)
	foot = Vector2(14, 41)


func draw(canvas: Canvas, _p: Dictionary) -> void:
	canvas.stamp(FIGURE, {s = STONE[1], S = STONE[2], L = STONE[3], k = STONE[0], m = LICHEN[1], M = LICHEN[2]},
			Vector2(0, -1), Vector2(9, 37))
	for i in 14:
		var at := Vector2(noise(i, 2.0) * 13.0 - 7.0, -noise(i, 4.0) * 34.0 - 3.0)
		canvas.dot(at, STONE[1] if i % 3 else STONE[3], true)
