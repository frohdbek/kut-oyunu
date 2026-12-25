extends "res://tools/sprites/at.gd"
## Yılkı: eyersiz doru at. Ufukta koşar (DistantHerd), gün batımında otlar ve alp'in yanında koşar (YilkiSurusu). Boz At'ın iskeleti, rengi koyu.


func _init() -> void:
	super()
	coat = Palette.HIDE
	far_coat = Palette.HIDE_FAR
	mane = Palette.HAIR
	has_tack = false


func animations() -> Dictionary:
	var all := super()
	return {Idle = all.Idle, Graze = all.Graze, Walk = all.Walk, Gallop = all.Gallop, Jump = all.Jump, Rear = all.Rear}
