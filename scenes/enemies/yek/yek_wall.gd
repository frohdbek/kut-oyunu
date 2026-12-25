extends EnemyState
## Sıçrayışı duvarda biten yek duvara tutunur, başını alp'e çevirir, sonra oradan geri atılır.

@export var hold := 0.55
@export var slide := 14.0

var _left := 0.0


func enter() -> void:
	_left = hold
	enemy.velocity = Vector2.ZERO
	AudioManager.play_at(&"yek_click", enemy.global_position)
	GameFeel.puff(enemy.get_parent(), enemy.global_position + Vector2(enemy.facing * 12, -12), -enemy.facing, 4, 0.7)


func physics_update(delta: float) -> void:
	_left -= delta
	enemy.velocity = Vector2(enemy.facing * 10.0, slide)
	if enemy.is_on_floor() and _left < hold * 0.5 or not enemy.can_sense_target(enemy.stats.lose_range):
		machine.transition_to(&"Chase")
	elif _left <= 0.0:
		enemy.facing = -enemy.facing
		machine.transition_to(&"Attack" if enemy.is_facing_target() else &"Chase")
