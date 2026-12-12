extends AlbastiState
## Hayalet atılışı: hedefin içinden geçip arenada süzülür, sonra dönüp yineler. Ardından uzun süre açıktır.

var _left := 0


func enter() -> void:
	_left = boss.boss_stats().dash_count
	_begin()


func exit() -> void:
	boss.hitbox.cancel()


func physics_update(delta: float) -> void:
	var attack := boss.boss_stats().dash_attack
	var was_active := boss.hitbox.phase == Hitbox.Phase.ACTIVE
	boss.hitbox.advance(delta)
	if machine.current != self:
		return
	if boss.hitbox.phase == Hitbox.Phase.ACTIVE:
		boss.velocity.x = boss.facing * attack.lunge_speed
		return
	boss.apply_friction(delta * 2.0)
	if was_active and _left > 1:
		_left -= 1
		_begin()
	elif boss.hitbox.phase == Hitbox.Phase.IDLE:
		machine.transition_to(&"Chase")


func _begin() -> void:
	boss.facing = 1 if boss.target.global_position.x > boss.global_position.x else -1
	boss.hitbox.start(boss.boss_stats().dash_attack, boss.facing)
