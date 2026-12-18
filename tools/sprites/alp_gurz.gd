extends "res://tools/sprites/alp_balta.gd"
## Altı kanatlı gürz taşıyan alp. Baltanın ağır, gövdeyle savrulan vuruşlarını kullanır; üçüncü vuruşu tepeden iner.

const Mace := preload("res://tools/sprites/mace.gd")


func _blade(canvas: Canvas, hand: Vector2, angle: float) -> void:
	Mace.draw(canvas, hand, blade_direction(angle))


func animations() -> Dictionary:
	var result := super()
	for phase: String in ["_windup", "_active", "_recovery"]:
		result["light_3" + phase] = result["heavy" + phase]
	return result
