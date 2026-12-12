extends AlbastiState
## Form 3: ete kemiğe bürünmüş süresi bitti, yeniden hayalete döner. Bu sırada vurulamaz.

var _elapsed := 0.0


func enter() -> void:
	_elapsed = 0.0
	boss.is_intangible = true
	boss.is_casting = true
	AudioManager.play_at(&"albasti_vanish", boss.global_position)


func exit() -> void:
	boss.is_intangible = false
	boss.is_casting = false
	boss.visual.dissolve = 0.0


func physics_update(delta: float) -> void:
	var half := boss.boss_stats().fade_time * 0.5
	_elapsed += delta
	boss.velocity.x = 0.0
	boss.visual.dissolve = 0.8 * (1.0 - clampf(absf(_elapsed - half) / half, 0.0, 1.0))
	if not boss.is_ghost and _elapsed >= half:
		boss.become_ghost()
	if _elapsed >= half * 2.0:
		machine.transition_to(&"Chase")
