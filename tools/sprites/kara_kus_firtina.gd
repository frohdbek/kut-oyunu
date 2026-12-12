extends "res://tools/sprites/kara_kus.gd"
## Kara Kuş'un ikinci formu: fırtınanın rengi tüylerine geçer, kanatlarında şimşek yürür, gözü gök yanar.


func _init() -> void:
	super()
	is_storm = true
	glow_colors = [BOLT[1], BOLT[0]]
