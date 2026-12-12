extends YelbegenState
## Kısa ara sahne: üç başı düşer, dev kan içinde diz çöker, sonra büyüyerek kükrer; kükredikçe ekran
## sarsılır, çevredeki ağaçlar devrilir. Canı tam dolar.

const ROAR_AT := 0.38 ## Kükreme, sürenin bu oranında başlar

var _elapsed := 0.0
var _has_roared := false
var _shake_left := 0.0


func enter() -> void:
	_elapsed = 0.0
	_has_roared = false
	boss.is_intangible = true
	boss.is_ripped = false
	boss.shed_heads()
	boss.release_moon()
	boss.arena.play_shift(boss.boss_stats().phase_shift_time)
	boss.health.max_health = boss.stats.max_health * boss.boss_stats().health_scale
	boss.health.reset()
	GameFeel.moment(6.0)
	_spill(26)
	GameFeel.spawn_dust(boss.arena, boss.global_position, 2.0)
	AudioManager.play_at(&"yelbegen_kneel", boss.global_position)


func exit() -> void:
	boss.is_intangible = false
	boss.target.shelter(0.4)


func physics_update(delta: float) -> void:
	var duration := boss.boss_stats().phase_shift_time
	_elapsed += delta
	boss.apply_friction(delta)
	if not _has_roared and _elapsed >= duration * ROAR_AT:
		_has_roared = true
		boss.swell()
		boss.arena.set_rage(true)
		boss.fell_trees()
		AudioManager.play_at(&"yelbegen_roar", boss.global_position)
		GameFeel.rumble(Vector2(0.7, 1.0), duration * (1.0 - ROAR_AT))
	if _has_roared:
		_shake_left -= delta
		if _shake_left <= 0.0:
			_shake_left = 0.16
			GameFeel.shake(6.0)
			_spill(4)
	if _elapsed >= duration:
		machine.transition_to(&"Devour")


func _spill(amount: int) -> void:
	var field := GameFeel.debris(boss.get_parent())
	if field != null:
		field.spray(boss.global_position + Vector2(0, -90), [-1, 1].pick_random(), boss.stats.blood_color, amount, 1.1)
