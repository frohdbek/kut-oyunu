extends YelbegenState
## Baş savurma (OT-61): kopan başlarından birini boynuyla kapar, göğe kaldırır, alp'in durduğu yere savurur.
## Uçan başa vuran onu geri yollar: kendi başı deve çarpar, dev diz çöker (Yelbegen.struck_by_head).

var _head: SeveredHead
var _elapsed := 0.0
var _has_thrown := false


func enter() -> void:
	_elapsed = 0.0
	_has_thrown = false
	boss.velocity.x = 0.0
	boss.visual.held_pose = &"Strike"
	_head = boss.nearest_head()
	if _head != null:
		_head.lift(boss)
	AudioManager.play_at(&"yelbegen_windup", boss.global_position)


func exit() -> void:
	boss.visual.held_pose = &""
	if is_instance_valid(_head) and not _has_thrown:
		_head.drop()


func physics_update(delta: float) -> void:
	var stats := boss.boss_stats()
	_elapsed += delta
	boss.apply_friction(delta)
	if not is_instance_valid(_head):
		machine.transition_to(&"Chase")
		return
	if not _has_thrown and _elapsed >= stats.head_raise:
		_has_thrown = true
		boss.visual.held_pose = &"MoonSpew"
		_head.throw(Vector2(boss.arena.clamp_x(boss.target.global_position.x, 20.0), boss._spawn_position.y))
	if _elapsed >= stats.head_raise + stats.head_rest:
		machine.transition_to(&"Chase")
