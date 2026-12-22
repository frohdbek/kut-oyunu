class_name Kormos
extends Uzut
## Körmös: aşı verilmemiş ölü yiğidin ruhu. Alp'in çevresinde, kılıcın erişemediği uzaklıkta dolanır; sonra durup
## kılıcını kaldırır ve düz bir çizgide dalar. Yalnızca dalarken ete kemiğe bürünür: o an bir kılıç vuruşu ya da
## parry onu dağıtır. Dolanırken kılıç içinden geçer; ruh ve büyü her zaman işler.

@export var orbit := Vector2(96, 34) ## Dolandığı uzaklık ve yükseklik, px
@export var orbit_time := 2.4 ## Bir yandan öbürüne geçiş, sn
@export var solid_alpha := 1.0

var _side := 1.0
var _dive := Vector2.RIGHT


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
	_cooldown_left -= delta
	if hitbox.phase != Hitbox.Phase.IDLE:
		_advance_dive(delta)
		return
	var goal := _spawn_position
	if target != null and not target.is_dead():
		var distance := target.global_position.distance_to(global_position)
		if not _noticed and distance <= notice_range():
			_noticed = true
			_side = signf(global_position.x - target.global_position.x)
			_cooldown_left = maxf(_cooldown_left, 0.8)
			AudioManager.play_at(stats.alert_sound, global_position)
			state_machine.transition_to(&"Chase")
		elif _noticed and distance > stats.lose_range:
			_noticed = false
			state_machine.transition_to(&"Idle")
		if _noticed:
			goal = target.global_position + Vector2(_side * orbit.x, -orbit.y + sin(_time * TAU / orbit_time) * 10.0)
			if _cooldown_left <= 0.0 and global_position.distance_to(goal) < 26.0:
				_start_dive()
				return
	var away := goal - global_position
	velocity = velocity.lerp((away * 3.0).limit_length(stats.move_speed), minf(delta * 5.0, 1.0))
	global_position += velocity * delta
	var look := target.global_position.x - global_position.x if _noticed else velocity.x
	if absf(look) > 4.0:
		facing = 1 if look > 0.0 else -1
	visual.set_facing(facing)
	visual.set_motion(velocity.length())


func _start_dive() -> void:
	facing = 1 if target.global_position.x >= global_position.x else -1
	_dive = (target.global_position + Vector2(0, -8) - global_position).normalized()
	create_tween().tween_property(visual, "modulate:a", solid_alpha, 0.3)
	hitbox.start(stats.combo[0], facing)


func _advance_dive(delta: float) -> void:
	hitbox.advance(delta)
	match hitbox.phase:
		Hitbox.Phase.ACTIVE:
			velocity = _dive * hitbox.attack.lunge_speed
		Hitbox.Phase.WINDUP: # Hedefini son ana dek izler, sonra çizgi kilitlenir
			velocity = Vector2(-facing * 14.0, -6.0)
			if hitbox.windup_left() > 0.18:
				_dive = (target.global_position + Vector2(0, -8) - global_position).normalized()
		_:
			velocity = velocity.lerp(Vector2.ZERO, minf(delta * 6.0, 1.0))
	global_position += velocity * delta
	visual.set_facing(facing)
	visual.show_attack(hitbox)
	if hitbox.phase == Hitbox.Phase.IDLE:
		_side = signf(global_position.x - target.global_position.x)
		start_attack_cooldown()
		create_tween().tween_property(visual, "modulate:a", hidden_alpha, 0.5)


func is_solid() -> bool:
	return hitbox.phase in [Hitbox.Phase.ACTIVE, Hitbox.Phase.RECOVERY]


func _on_hit_resolved(result: Hurtbox.Result) -> void:
	if result == Hurtbox.Result.PARRIED:
		target.tin.gain(tin_reward)
		die()


func _receive_hit(hit: HitInfo) -> Hurtbox.Result:
	if is_dead() or not (is_solid() or hit.attack.is_spell):
		return Hurtbox.Result.IGNORED
	hit.is_kill = true
	visual.flash()
	die()
	return Hurtbox.Result.HIT
