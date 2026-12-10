class_name KaraKiz
extends Uzut
## Kara Kız: Erlik'in kızlarından; göğe çıkan kamı yolundan şaşırtır. Yalnızca ruh dışarıdayken görünür ve
## ona saldırır: değince ruhun ipini dolar, ruhu yolundan kendi yerine doğru sürükler ve Tin emer.
## Bedene dokunmaz, kılıç ona işlemez; ruh kutunu koparınca dağılır (Tin verir), büyü de dağıtır.

@export var pull_force := 80.0 ## Değerken ruhu sürükleme hızı, px/sn
@export var pull_direction := Vector2(0, 1) ## Kendi yerindeyken ruhu çektiği yön (aşağı: köke doğru)


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	if target == null:
		target = get_tree().get_first_node_in_group(&"player")
	if state_machine.current.name in [&"Dead", &"Stunned"]:
		velocity = Vector2.ZERO
		state_machine.physics_update(delta)
		return
	_time += delta
	var goal := _spawn_position
	var spirit_out := target != null and not target.is_dead() and target.is_spirit_out()
	if spirit_out:
		var spirit: Spirit = target.spirit
		var distance := spirit.global_position.distance_to(global_position)
		if not _noticed and distance <= stats.detection_range:
			_noticed = true
			AudioManager.play_at(stats.alert_sound, global_position)
			state_machine.transition_to(&"Chase")
		if _noticed:
			goal = spirit.global_position
			if distance <= touch_range:
				target.tin.drain(drain_rate * delta)
				# Ruhu yolundan, kendi yerine doğru sürükler
				var lure := _spawn_position - spirit.global_position
				spirit.pull((lure if lure.length() > 12.0 else pull_direction).normalized() * pull_force)
	elif _noticed:
		_noticed = false
		state_machine.transition_to(&"Idle")
	var away := goal - global_position
	velocity = away.limit_length(stats.move_speed) if away.length() > 2.0 else Vector2.ZERO
	global_position += velocity * delta
	if absf(away.x) > 2.0:
		facing = 1 if away.x > 0.0 else -1
	visual.position.y = roundf(sin(_time * 1.6) * bob - bob)
	visual.set_facing(facing)
	visual.set_motion(velocity.length())


## Kara Kız bedene dokunmaz; ruhun dışarıda olduğunu gördüğünde döner.
func is_touching_spirit() -> bool:
	return _noticed and target != null and target.is_spirit_out() and target.spirit.global_position.distance_to(global_position) <= touch_range
