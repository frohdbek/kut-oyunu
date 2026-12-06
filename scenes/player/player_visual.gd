class_name PlayerVisual
extends CharacterVisual

@export var roll_scale := Vector2(1.1, 0.55)
@export var dead_scale := Vector2(1.4, 0.25)
@export var invulnerable_tint := Color(0.95, 0.78, 0.35)
@export var charged_tint := Color(1.7, 1.45, 0.9)

@onready var shield: CanvasItem = $Shield
@onready var flask: CanvasItem = $Flask


func play(animation: StringName) -> void:
	var shape := Vector2.ONE
	match animation:
		&"Roll":
			shape = roll_scale
		&"Dead":
			shape = dead_scale
	shield.visible = animation == &"Block"
	flask.visible = animation == &"Heal"
	weapon.visible = animation not in [&"Roll", &"Heal"]
	scale.y = shape.y
	_width = shape.x
	set_facing(_facing)


func set_status(invulnerable: bool, charge: float) -> void:
	tint = invulnerable_tint if invulnerable else Color.WHITE.lerp(charged_tint, charge)
