class_name PlayerState
extends State
## Oyuncu durumlarının ortak tabanı.

@onready var player: Player = owner


## Yerdeki durumların ortak geçişleri. Geçiş olduysa true döner.
func handle_ground_transitions() -> bool:
	if player.try_roll():
		machine.transition_to(&"Roll")
	elif player.try_execute():
		machine.transition_to(&"Execute")
	elif player.try_attack(&"light_attack", player.weapon.light_combo[0]):
		machine.transition_to(&"LightAttack")
	elif player.try_attack(&"heavy_attack", player.weapon.heavy_attack):
		machine.transition_to(&"HeavyAttack")
	elif player.try_heal():
		machine.transition_to(&"Heal")
	elif player.try_spirit():
		machine.transition_to(&"Spirit")
	elif player.try_cast():
		machine.transition_to(&"Cast")
	elif player.try_drop():
		machine.transition_to(&"Fall")
	elif player.try_jump():
		machine.transition_to(&"Jump")
	elif not player.is_on_floor():
		machine.transition_to(&"Fall")
	elif player.wants_block() and machine.current.name != &"Block":
		machine.transition_to(&"Block")
	else:
		return false
	return true


func transition_to_ground_state() -> void:
	machine.transition_to(&"Idle" if is_zero_approx(player.move_input()) else &"Run")


## Bir eylem bitince yerdeyse Idle/Run, havadaysa Fall.
func transition_to_neutral() -> void:
	if player.is_on_floor():
		transition_to_ground_state()
	else:
		machine.transition_to(&"Fall")
