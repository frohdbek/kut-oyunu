extends TepegozState
## Yakaladığı alp'i avucunda ısırır. Beden kıpırdayamaz ama ruh çıkabilir: avucundaki peri yüzüğü burnunun dibindedir,
## koparılınca el açılır ve dev sersemler. Yüzük koparılmazsa birkaç ısırıktan sonra avını fırlatır.

var _elapsed := 0.0
var _bites := 0


func enter() -> void:
	_elapsed = 0.0
	_bites = 0
	boss.hitbox.cancel()
	boss.velocity.x = 0.0
	boss.target.state_machine.transition_to(&"Idle") # Sendelemesin: ruhunu hemen çıkarabilsin
	boss.target.swallow(boss, true)
	AudioManager.play_at(&"tepegoz_snatch", boss.global_position)
	if boss.arena is TepegozArena:
		boss.arena.hint(&"eat")


func exit() -> void:
	var prey := boss.target
	if prey == null or prey.swallowed_by != boss:
		return
	prey.swallow(null)
	prey.global_position = Vector2(boss.arena.clamp_x(boss.global_position.x + boss.facing * 70.0, 20.0), boss.global_position.y - 4.0)
	if not prey.is_dead():
		prey.shove(boss.facing, boss.boss_stats().toss_speed, 0.35)
		prey.shelter(0.7)


func physics_update(delta: float) -> void:
	var stats := boss.boss_stats()
	var prey := boss.target
	if prey == null or prey.swallowed_by != boss:
		machine.transition_to(&"Chase")
		return
	_elapsed += delta
	boss.apply_friction(delta)
	_hold(prey)
	if _elapsed < stats.bite_every * (_bites + 1):
		return
	_bites += 1
	prey.health.take_damage(stats.bite_damage * boss.hitbox.power)
	GameFeel.shake(3.0)
	GameFeel.spawn_particles(boss.get_parent(), boss.mouth(), boss.facing, Color(0.7, 0.08, 0.08), 14)
	AudioManager.play_at(&"hit_heavy", boss.mouth())
	if prey.health.is_empty():
		machine.transition_to(&"Chase")
		prey.die()
	elif _bites >= stats.bites:
		boss.start_attack_cooldown()
		machine.transition_to(&"Chase")


## Beden devin avucunda sallanır; gerçek yeri ayaklarının dibidir.
func _hold(prey: Player) -> void:
	var sprite := prey.visual.sprite
	var away := boss.mouth() - prey.global_position
	sprite.position = Vector2(away.x * prey.facing, away.y + 24.0)
	sprite.rotation = sin(_elapsed * 11.0) * 0.16
