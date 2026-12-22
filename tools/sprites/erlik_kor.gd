extends "res://tools/sprites/erlik.gd"
## Erlik Han'ın üçüncü formu: kut geri fırlayınca kaftanı ve pelerini yırtılmış, göğsü çıplak; sönmez ocağı
## kaburgalarının arasından vurur. Kılıcının özü akkor, boynuzlarının uçları köz [YORUM].

const CHARRED: Array[Color] = [Color("12080a"), Color("2c1113"), Color("4e1c1a"), Color("7c3322")]
const BLAZE: Array[Color] = [Color("8c1a22"), Color("dd3a2c"), Color("ff9a3c"), Color("ffe9a0")]
const FIRE_CLOAK: Array[Color] = [Color("3d0a16"), Color("7d1a1c"), Color("c8452a"), Color("ff9a4a")]

const SCORCHED: Array[Color] = [Color("1d0d10"), Color("40201f"), Color("6e3a32"), Color("a8604a")]


func _init() -> void:
	super()
	heat = 1.0
	torn = true
	skin = SCORCHED
	crack = BLAZE
	coat = CHARRED
	lining = FIRE_CLOAK
	cloak_ramp = FIRE_CLOAK
	tunic_ramp = CHARRED
	sleeve_ramp = CHARRED
