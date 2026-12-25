extends EnemyState
## Toprağı eşer, başını eğip alp'in üstünden geçer. Durunca soluklanır: vurma anı. Öfkeliyken bir kez daha döner.

var _again := false

@onready var boss: YabanDomuzu = owner


func enter() -> void:
	_again = boss.is_enraged
	boss.hitbox.start(boss.boss_stats().charge_attack, boss.facing)


func exit() -> void:
	boss.hitbox.cancel()


func physics_update(delta: float) -> void:
	var stats := boss.boss_stats()
	var phase := boss.hitbox.phase
	boss.hitbox.advance(delta)
	if machine.current != self:
		return
	if boss.hitbox.phase == Hitbox.Phase.WINDUP and boss.target.horse == null:
		machine.transition_to(&"Chase") # Alp bu arada düştü
		return
	match boss.hitbox.phase:
		Hitbox.Phase.ACTIVE:
			if phase == Hitbox.Phase.WINDUP:
				GameFeel.spawn_dust(boss.arena, boss.global_position, 1.6)
			boss.velocity.x = boss.facing * stats.charge_speed
			var past := (boss.global_position.x - boss.target.global_position.x) * boss.facing
			var ahead := boss.global_position.x + boss.facing * 4.0
			if past > stats.charge_past or not is_equal_approx(boss.arena.clamp_x(ahead, stats.edge_margin), ahead):
				_stop()
		Hitbox.Phase.IDLE:
			machine.transition_to(&"Chase")
		_:
			boss.velocity.x = move_toward(boss.velocity.x, 0.0, 620.0 * delta)


func _stop() -> void:
	GameFeel.spawn_dust(boss.arena, boss.global_position + Vector2(boss.facing * 30.0, 0), 1.4)
	if _again and boss.target.horse != null:
		_again = false
		boss.facing = boss.side_of_target()
		boss.hitbox.start(boss.boss_stats().charge_attack, boss.facing)
		return
	boss.hitbox.interrupt()
