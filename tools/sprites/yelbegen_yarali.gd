extends "res://tools/sprites/yelbegen.gd"
## Yelbegen'in ikinci fazı: üç baş kopmuştur (yerde diri kalırlar: kesik_bas), boyunlarının kökü kanar; derisi yanık kızıla döner, gövdesi,
## kolu, bacağı ve boyunları kanayan açık yaralarla dolu.

## Yanık, kızıla dönmüş deri
const HIDE_RAGE: Array[Color] = [Color("1f0a0e"), Color("5e1b22"), Color("9a3428"), Color("d0613a")]
const HIDE_RAGE_FAR: Array[Color] = [Color("170910"), Color("43151d"), Color("702a26"), Color("a14c36")]


func _init() -> void:
	super()
	dead_heads = [1, 4, 6]
	hide = HIDE_RAGE
	hide_far = HIDE_RAGE_FAR
	surfaces.append_array([[hide, &"scales"], [hide_far, &"scales"]])
	scars = 5
	are_severed = true
