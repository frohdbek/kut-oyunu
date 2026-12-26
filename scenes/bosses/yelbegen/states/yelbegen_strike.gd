extends YelbegenState
## Boyun yağmuru (OT-61): dört işaret aynı anda belirir, biri alp'in altındadır; başlar bir uçtan öbürüne sırayla iner.
## İşaretlerin arasında durulabilir. Son inen baş yere saplı kalır: orada deri incedir, kılıç tam yaralar.

var _elapsed := 0.0
var _has_marked := false


func enter() -> void:
	_elapsed = 0.0
	_has_marked = false
	boss.velocity.x = 0.0
	AudioManager.play_at(&"yelbegen_windup", boss.global_position)


func exit() -> void:
	boss.visual.held_pose = &""


func physics_update(delta: float) -> void:
	var stats := boss.boss_stats()
	_elapsed += delta
	boss.apply_friction(delta)
	if not _has_marked and _elapsed >= stats.strike_raise:
		_has_marked = true
		_mark()
	if _elapsed >= stats.strike_raise + GameManager.warn_time(stats.strike_warn) + stats.strike_count * stats.strike_gap + stats.strike_stuck:
		machine.transition_to(&"Chase")


func _mark() -> void:
	var stats := boss.boss_stats()
	var side: int = [-1, 1].pick_random()
	var middle := boss.arena.clamp_x(boss.target.global_position.x, stats.strike_spacing * 2.0)
	for i in stats.strike_count:
		var strike: HeadStrike = stats.strike_scene.instantiate()
		strike.position = Vector2(boss.arena.clamp_x(middle + side * (i - 1) * stats.strike_spacing, 14.0), boss._spawn_position.y) - boss.arena.global_position
		strike.root = boss.global_position + Vector2(boss.facing * (-12.0 + i * 8.0), -100.0 * boss.visual.size_scale)
		strike.warn_time = GameManager.warn_time(stats.strike_warn) + i * stats.strike_gap
		if i == stats.strike_count - 1:
			strike.stay_time = stats.strike_stuck
			strike.boss = boss
		boss.arena.add_child(strike)
