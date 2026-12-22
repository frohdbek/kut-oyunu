extends PlayerState
## Beden diz çöker, ruh dışarı çıkar. Aynı tuş, takla veya biten Tin ruhu geri çağırır.
## Bu sırada beden savunmasızdır; vurulursa durum değişir ve ruh o an geri çekilir.

var _is_returning := false


func enter() -> void:
	_is_returning = false
	player.tin.is_draining = true
	player.spirit.leave(player.facing)
	player.set_spirit_sight(true)


func exit() -> void:
	player.tin.is_draining = false
	player.spirit.vanish()
	player.set_spirit_sight(false)
	player.camera.position = player.camera_rest
	AudioManager.play_at(&"spirit_return", player.global_position)


func physics_update(delta: float) -> void:
	player.apply_gravity(delta)
	player.apply_friction(delta)
	var spirit := player.spirit
	if _is_returning:
		if spirit.fly_home(delta):
			transition_to_neutral()
			return
	else:
		player.tin.drain(player.stats.spirit_drain * (1.0 - minf(player.gear_total(&"spirit_drain_cut"), 0.9)) * delta)
		spirit.fly(delta)
		if player.consume(&"light_attack"):
			_grasp()
		if player.consume(&"heavy_attack"):
			_slash()
		# Altındaki zemin çöken beden düşerken ruh dışarıda kalmaz.
		if player.consume(&"spirit") or player.consume(&"roll") or player.tin.is_empty() or not player.is_on_floor():
			_is_returning = true
	player.camera.position = player.camera_rest + spirit.global_position - spirit.home()


func _grasp() -> void:
	if player.spirit.carries_blade and _execute():
		return
	var target := player.spirit.grasp()
	if target == null:
		_slash()
		return
	if target is not Enemy:
		target.untie()
		return
	player.tin.drain(player.rip_cost())
	target.rip_kut(player.stats.rip_stun)
	GameFeel.hit_stop(player.stats.rip_hit_stop)
	GameFeel.shake(player.stats.rip_shake)
	var direction := 1 if player.spirit.global_position.x > target.global_position.x else -1
	GameFeel.spawn_particles(player.get_parent(), player.spirit.point_of(target), direction, player.spirit.target_color)
	AudioManager.play_at(&"kut_rip", target.global_position)


func _slash() -> void:
	if player.spirit.carries_blade and _execute():
		return
	if player.spirit.slash():
		player.tin.drain(player.stats.blade_cost)


## Kınsız kılıçla diz çökmüş devin başını ruh keser.
func _execute() -> bool:
	var sword := get_tree().get_first_node_in_group(&"kinsiz_kilic") as KinsizKilic
	return sword != null and sword.try_behead(player.spirit)


## Dışarıdan bir güç ruhu bedene geri savurur (Tepegöz'ün eli).
func recall() -> void:
	_is_returning = true
