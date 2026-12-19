extends "res://tools/sprites/kara_kus.gd"
## Kara Kuş'un üçüncü formu: gök kuşu. Sağ kanadı güneşi, sol kanadı ayı örter; tüyleri kendi ışığıyla yanar.


func _init() -> void:
	super()
	is_eclipse = true
	is_lit = false
	glow_colors = [SUN_WING[3], MOON_WING[3]]
