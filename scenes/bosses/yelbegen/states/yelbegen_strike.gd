extends YelbegenState
## Boyun yağmuru: kalan dört başını göğe kaldırıp sırayla alp'in bulunduğu yere indirir.
## Sonuncudan sonra boyunları yerde kalır, uzun süre açıktır (ruhun soluğa yetişmesi için).

var _elapsed := 0.0
var _thrown := 0


func enter() -> void:
	_elapsed = 0.0
	_thrown = 0
	boss.velocity.x = 0.0
	AudioManager.play_at(&"yelbegen_windup", boss.global_position)


func exit() -> void:
	boss.visual.held_pose = &""


func physics_update(delta: float) -> void:
	var stats := boss.boss_stats()
	_elapsed += delta
	boss.apply_friction(delta)
	if _thrown < stats.strike_count and _elapsed >= stats.strike_raise + _thrown * stats.strike_gap:
		_thrown += 1
		var strike: HeadStrike = stats.strike_scene.instantiate()
		# Çift sayılar koşanın önüne iner.
		var lead := boss.target.velocity.x * 0.35 if _thrown % 2 == 0 else 0.0
		strike.position = Vector2(boss.arena.clamp_x(boss.target.global_position.x + lead, 14.0), boss._spawn_position.y) - boss.arena.global_position
		strike.root = boss.global_position + Vector2(boss.facing * (-12.0 + _thrown * 8.0), -100.0 * boss.visual.size_scale)
		boss.arena.add_child(strike)
	if _elapsed >= stats.strike_raise + stats.strike_count * stats.strike_gap + stats.strike_rest:
		machine.transition_to(&"Chase")
