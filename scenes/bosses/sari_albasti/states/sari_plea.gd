extends SariState
## Diz çöküp söz verir ("bazen insana dokunmayacağına söz verir, daima fırsat bekler"). Bu sırada vurulmaz; süre dolunca tekeye
## dönüp koşar.

var _left := 0.0


func enter() -> void:
	_left = boss.boss_stats().plea_time
	boss.velocity.x = 0.0
	(boss.arena.owner as Level).hud.show_subtitle(boss.boss_stats().plea_line)


func physics_update(delta: float) -> void:
	_left -= delta
	boss.apply_friction(delta)
	if _left > 0.0:
		return
	AudioManager.play_at(&"albasti_scream", boss.global_position)
	GameFeel.burst(boss.arena, boss.hurtbox.global_position, Color(0.95, 0.75, 0.35))
	boss.take_shape(true)
	machine.transition_to(&"Charge")
