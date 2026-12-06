class_name PlayerState
extends State
## Oyuncu durumlarının ortak tabanı.

@onready var player: Player = owner


## Yerdeki durumların ortak geçişleri. Geçiş olduysa true döner.
func handle_ground_transitions() -> bool:
	if player.try_roll():
		machine.transition_to(&"Roll")
	elif player.try_jump():
		machine.transition_to(&"Jump")
	elif not player.is_on_floor():
		machine.transition_to(&"Fall")
	else:
		return false
	return true


func transition_to_ground_state() -> void:
	machine.transition_to(&"Idle" if is_zero_approx(player.move_input()) else &"Run")
