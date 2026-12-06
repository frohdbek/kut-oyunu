class_name PlayerVisual
extends SpriteVisual

@export var invulnerable_tint := Color(1.25, 1.1, 0.75)
@export var charged_tint := Color(1.7, 1.45, 0.9)


func set_status(invulnerable: bool, charge: float) -> void:
	tint = invulnerable_tint if invulnerable else Color.WHITE.lerp(charged_tint, charge)
