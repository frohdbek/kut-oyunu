class_name JawTrap
extends Node2D
## Kapan: basanın bacağına kapanır. Takla atan zarar görmeden kapatabilir. Dinlenince yeniden kurulur.

var is_armed := true

@onready var hazard: Hazard = $Hazard
@onready var sprite: AnimatedSprite2D = $Sprite


func _physics_process(_delta: float) -> void:
	if is_armed and not GameFeel.is_frozen() and hazard.has_target():
		is_armed = false
		sprite.play(&"Snap")
		AudioManager.play_at(&"trap_snap", global_position)
		hazard.strike()


func reset() -> void:
	is_armed = true
	sprite.play(&"Idle")
