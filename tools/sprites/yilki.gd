extends "res://tools/sprites/at.gd"
## Yılkı: ufukta koşan, eyersiz doru at (DistantHerd). Boz At'ın iskeleti, rengi koyu.


func _init() -> void:
	super()
	coat = Palette.HIDE
	far_coat = Palette.HIDE_FAR
	mane = Palette.HAIR
	has_tack = false


func animations() -> Dictionary:
	return {Gallop = super().Gallop}
