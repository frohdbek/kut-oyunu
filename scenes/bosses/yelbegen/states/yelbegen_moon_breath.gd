extends YelbegenState
## Ay soluğu: karnındaki ayı kusar. Soğuk ışık önünden duvara kadar yürür, geri döner. Bitince ay göğe kaçar,
## dev soluk soluğa kalır ve soluğu hemen yeniden koparılabilir.

const RAISE := 0.95

var _elapsed := 0.0
var _fire: MoonFire
var _rest_left := 0.0


func enter() -> void:
	_elapsed = 0.0
	_rest_left = 0.0
	boss.velocity.x = 0.0
	AudioManager.play_at(&"yelbegen_devour", boss.global_position)


func exit() -> void:
	if is_instance_valid(_fire):
		_fire.queue_free()
	_fire = null


func physics_update(delta: float) -> void:
	_elapsed += delta
	boss.apply_friction(delta)
	if _elapsed < RAISE:
		return
	if _fire == null and boss.is_dark:
		_fire = boss.boss_stats().moon_scene.instantiate()
		boss.visual.play(&"MoonSpew")
		_fire.direction = boss.facing
		_fire.mouth = func() -> Vector2: return boss.global_position + Vector2(boss.facing * 52.0, -104.0 * boss.visual.size_scale)
		var start := boss.arena.clamp_x(boss.global_position.x + boss.facing * 58.0, 8.0)
		_fire.position = Vector2(start, boss._spawn_position.y) - boss.arena.global_position
		_fire.limit = Vector2(boss.arena.clamp_x(-INF, 6.0), boss.arena.clamp_x(INF, 6.0))
		boss.arena.add_child(_fire)
		_fire.turn_limits(start - boss.facing * 2.0)
		AudioManager.play_at(&"yelbegen_roar", boss.global_position)
		GameFeel.shake(4.0)
		return
	if is_instance_valid(_fire):
		return
	if _rest_left <= 0.0:
		_rest_left = boss.boss_stats().moon_rest
		boss.release_moon()
		boss.breath.restore()
		boss.visual.play(&"Stunned")
		AudioManager.play_at(&"yelbegen_kneel", boss.global_position)
		return
	_rest_left -= delta
	if _rest_left <= 0.0:
		machine.transition_to(&"Chase")
