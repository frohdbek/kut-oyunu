extends "res://tools/environment/prop.gd"
## Alp'in oku: kayın sap, kartal yeleği, dövme demir temren. Sağa uçar.

const VANE: Array[Color] = [Color("241d24"), Color("4a3f45"), Color("8a7d74"), Color("cfc2a8")]


func _init() -> void:
	super()
	frame_size = Vector2i(30, 9)
	foot = Vector2(15, 8)


func draw(canvas: Canvas, _p: Dictionary) -> void:
	var mid := Vector2(0, -4)
	# İnce nesnedir: çevre çizgisi yerine altına tek sıra gölge düşer.
	canvas.line(mid + Vector2(-12, 1), mid + Vector2(9, 1), Palette.OUTLINE)
	canvas.line(mid + Vector2(-13, 0), mid + Vector2(9, 0), TIMBER[3])
	canvas.dot(mid + Vector2(-14, 0), BONE_NOCK)
	# Yelek: sapın üstünde ve altında geriye yatık tüyler
	for i in 6:
		canvas.dot(mid + Vector2(-13 + i, -1), VANE[3 if i % 3 else 1])
		canvas.dot(mid + Vector2(-13 + i, 1), VANE[2 if i % 3 else 0])
		if i < 4:
			canvas.dot(mid + Vector2(-14 + i, -2), VANE[2])
			canvas.dot(mid + Vector2(-14 + i, 2), VANE[1])
	canvas.dot(mid + Vector2(-6, 0), ROPE[3])
	canvas.dot(mid + Vector2(8, 0), ROPE[2])
	# Dövme temren: omuzlu, ince uçlu
	for i in 3:
		canvas.dot(mid + Vector2(9 + i, -1), METAL[3])
		canvas.dot(mid + Vector2(9 + i, 1), METAL[1])
	canvas.dot(mid + Vector2(9, -2), METAL[2])
	canvas.dot(mid + Vector2(9, 2), METAL[0])
	canvas.line(mid + Vector2(9, 0), mid + Vector2(14, 0), Color("e6eaf2"))


const BONE_NOCK := Color("b9ab8a")
