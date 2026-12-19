extends EnemyState
## Yumruklarını toprağa saplayıp gömülür; toprak alp'e doğru kabarır, kökler uç verir, sonra altından fırlar.
## Fırlayınca uzun süre açıktır. Kabarmayı gören yana kaçar ya da takla atar.

const SINK_TIME := 0.7
const CREEP_TIME := 1.5

var is_under := false

var _elapsed := 0.0
var _crumb_left := 0.0


func enter() -> void:
	_elapsed = 0.0
	is_under = false
	enemy.velocity = Vector2.ZERO
	AudioManager.play_at(&"arcura_windup", enemy.global_position)
	GameFeel.spawn_dust(enemy.get_parent(), enemy.global_position, 1.5)


func exit() -> void:
	is_under = false
	enemy.hitbox.cancel()


func physics_update(delta: float) -> void:
	var ulu := enemy as UluArcura
	_elapsed += delta
	enemy.velocity.x = 0.0
	if enemy.hitbox.phase != Hitbox.Phase.IDLE:
		_erupt(ulu, delta)
		return
	if _elapsed < SINK_TIME:
		return
	if not is_under:
		is_under = true
		AudioManager.play_at(&"stone_crack", enemy.global_position)
	_crumb_left -= delta
	if _crumb_left <= 0.0:
		_crumb_left = 0.09
		GameFeel.spawn_dust(enemy.get_parent(), enemy.global_position, 0.9)
		GameFeel.shake(1.2)
	var home: float = enemy._spawn_position.x
	var goal := clampf(enemy.target.global_position.x, home - ulu.burrow_reach, home + ulu.burrow_reach)
	var away := goal - enemy.global_position.x
	if absf(away) > 5.0:
		var step := signf(away)
		enemy.facing = int(step)
		if enemy.walk_forward(delta, ulu.burrow_speed):
			if _elapsed < SINK_TIME + CREEP_TIME:
				return
	enemy.velocity.x = 0.0
	enemy.hitbox.start(ulu.erupt_attack, enemy.facing)


func _erupt(ulu: UluArcura, delta: float) -> void:
	var was_winding := enemy.hitbox.phase == Hitbox.Phase.WINDUP
	enemy.hitbox.advance(delta)
	if was_winding and enemy.hitbox.phase == Hitbox.Phase.ACTIVE:
		is_under = false
		GameFeel.spawn_dust(enemy.get_parent(), enemy.global_position, 2.2)
		GameFeel.shake(ulu.erupt_attack.impact_shake)
		AudioManager.play_at(&"arcura_alert", enemy.global_position)
	if enemy.hitbox.phase == Hitbox.Phase.IDLE:
		machine.transition_to(&"Chase")
