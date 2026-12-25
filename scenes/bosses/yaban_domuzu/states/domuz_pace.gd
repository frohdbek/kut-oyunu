extends EnemyState
## Hamle seçer. Uzaktaysa yaklaşır; koşu ile toprağı yarmayı sırayla yapar, dibinde oyalanana döner.
## Alp yayaysa geri çekilip bekler.

var _wait := 0.0
var _close_for := 0.0
var _was_on_foot := false

@onready var boss: YabanDomuzu = owner


func enter() -> void:
	_wait = boss.boss_stats().rest_time
	_close_for = 0.0


func physics_update(delta: float) -> void:
	var stats := boss.boss_stats()
	var player := boss.target
	if player == null or player.is_dead() or not boss.arena.is_fighting:
		boss.apply_friction(delta)
		return
	var side := boss.side_of_target()
	var distance := absf(player.global_position.x - boss.global_position.x)
	_wait -= delta
	if player.horse == null:
		_was_on_foot = true
		boss.facing = side
		if distance < stats.stand_off and _has_room(-side):
			boss.velocity.x = -side * stats.move_speed * 0.8
		else:
			boss.apply_friction(delta)
		return
	if _was_on_foot:
		_was_on_foot = false
		_wait = stats.remount_grace
	_close_for = _close_for + delta if distance < stats.whip_reach else 0.0
	if _close_for >= stats.whip_patience:
		boss.start_move(&"Whip")
		return
	boss.facing = side
	if distance > stats.charge_from or (_wait > 0.0 and distance > 220.0):
		boss.velocity.x = side * stats.move_speed
	else:
		boss.apply_friction(delta)
	if _wait <= 0.0 and distance <= stats.charge_from and distance >= stats.whip_reach:
		boss.start_move(&"Gore" if boss.last_far_move == &"Charge" else &"Charge")


func _has_room(way: int) -> bool:
	var ahead := boss.global_position.x + way * 4.0
	return is_equal_approx(boss.arena.clamp_x(ahead, boss.boss_stats().edge_margin), ahead)
