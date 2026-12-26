class_name KaraKiz
extends Uzut
## Kara Kız: Erlik'in kızlarından; göğe çıkan kamı yolundan şaşırtır. Yalnızca ruh dışarıdayken görünür ve
## ona saldırır: değince ruhun ipini dolar, ruhu yolundan kendi yerine doğru sürükler ve Tin emer.
## Emerken yaralar: ruhun yarası bedene işler. Kılıç ona işlemez. İlk koparışta ya da büyüde dağılmaz, üstüne
## ruh kabuğu çeker (`shell_time`); kabuk kalkınca ikincisi yine yarı canını alır. Canı bitince dağılır ve Tin verir.

@export var pull_force := 80.0 ## Değerken ruhu sürükleme hızı, px/sn
@export var bite := 7.0 ## Değerken her ısırıkta giden can
@export var bite_every := 0.7 ## sn
@export var shell_time := 4.0 ## İlk vuruştan sonra kabuğun kalma süresi, sn
@export_range(0.0, 1.0) var wound_share := 0.5 ## Her vuruşun götürdüğü can payı
@export var recoil := 170.0 ## İlk vuruşta geri savrulma hızı
@export var shell_color := Color(1.0, 0.3, 0.42)
@export var pull_direction := Vector2(0, 1) ## Kendi yerindeyken ruhu çektiği yön (aşağı: köke doğru)


var _shell_left := 0.0
var _bite_left := 0.0
var _recoil := Vector2.ZERO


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
	_advance_shell(delta)
	var goal := _spawn_position
	var spirit_out := target != null and not target.is_dead() and target.is_spirit_out()
	if spirit_out:
		var spirit: Spirit = target.spirit
		var distance := spirit.global_position.distance_to(global_position)
		if not _noticed and distance <= notice_range():
			_noticed = true
			AudioManager.play_at(stats.alert_sound, global_position)
			state_machine.transition_to(&"Chase")
		if _noticed:
			goal = spirit.global_position
			if distance <= touch_range:
				target.tin.drain(drain_rate * delta)
				_bite(delta)
				# Ruhu yolundan, kendi yerine doğru sürükler
				var lure := _spawn_position - spirit.global_position
				spirit.pull((lure if lure.length() > 12.0 else pull_direction).normalized() * pull_force)
	elif _noticed:
		_noticed = false
		state_machine.transition_to(&"Idle")
	var away := goal - global_position
	velocity = (away.limit_length(stats.move_speed) if away.length() > 2.0 else Vector2.ZERO) + _recoil
	_recoil = _recoil.move_toward(Vector2.ZERO, 260.0 * delta)
	global_position += velocity * delta
	if absf(away.x) > 2.0:
		facing = 1 if away.x > 0.0 else -1
	visual.position.y = roundf(sin(_time * 1.6) * bob - bob)
	visual.set_facing(facing)
	visual.set_motion(velocity.length())


## Kara Kız bedene dokunmaz; ruhun dışarıda olduğunu gördüğünde döner.
func is_touching_spirit() -> bool:
	return _noticed and target != null and target.is_spirit_out() and target.spirit.global_position.distance_to(global_position) <= touch_range


func is_shelled() -> bool:
	return _shell_left > 0.0


func can_be_ripped() -> bool:
	return super() and not is_shelled()


func rip_kut(_duration: float) -> void:
	if not is_shelled():
		_take_wound()


func reset() -> void:
	super()
	_shell_left = 0.0
	_recoil = Vector2.ZERO
	queue_redraw()


func _receive_hit(hit: HitInfo) -> Hurtbox.Result:
	if is_dead() or not hit.attack.is_spell:
		return Hurtbox.Result.IGNORED
	if is_shelled():
		AudioManager.play_at(&"block", global_position)
		return Hurtbox.Result.IGNORED
	_take_wound()
	return Hurtbox.Result.HIT


## Vuruş: canının yarısı gider, savrulur, kutunu kabuğa çeker. Kabuk varken ne ruh ne büyü işler, ama emmeyi bırakmaz.
func _take_wound() -> void:
	health.take_damage(health.max_health * wound_share)
	_show_health_bar(true)
	if health.is_empty():
		target.tin.gain(tin_reward)
		die()
		return
	_shell_left = shell_time
	var from: Vector2 = target.spirit.global_position if target.is_spirit_out() else target.global_position
	_recoil = (global_position - from).normalized() * recoil
	visual.flash()
	GameFeel.spawn_particles(get_parent(), global_position + Vector2(0, -26), 1, shell_color, 10)
	AudioManager.play_at(stats.alert_sound, global_position)


func _bite(delta: float) -> void:
	_bite_left -= delta
	if _bite_left > 0.0:
		return
	_bite_left = bite_every
	target.health.take_damage(bite)
	target.visual.pulse(shell_color, 0.8)
	GameFeel.spawn_particles(get_parent(), target.spirit.global_position, facing, shell_color, 5)
	AudioManager.play_at(&"hurt", target.global_position)
	if target.health.is_empty():
		target.die()


func _advance_shell(delta: float) -> void:
	if _shell_left <= 0.0:
		return
	_shell_left -= delta
	queue_redraw()
	if _shell_left <= 0.0:
		GameFeel.spawn_particles(get_parent(), global_position + Vector2(0, -26), 1, shell_color, 8)
		AudioManager.play_at(&"seal_untie", global_position)


## Kabuk: dönen iki halka ve içi dolu hale; kalkmasına yakın kırpışır. Yalnızca ruh dışarıdayken görünür.
func _draw() -> void:
	if _shell_left <= 0.0 or visual.modulate.a <= 0.05:
		return
	var alpha: float = visual.modulate.a
	if _shell_left < 1.0:
		alpha *= 0.4 + 0.6 * absf(sin(_shell_left * 14.0))
	var middle := Vector2(0, -28.0 + visual.position.y)
	draw_circle(middle, 30.0, Color(shell_color, 0.16 * alpha))
	draw_arc(middle, 30.0, 0.0, TAU, 40, Color(shell_color, 0.9 * alpha), 2.0)
	for i in 3: # Kalan süre kadar uzun yaylar
		var turn := _time * 2.2 + i * TAU / 3.0
		draw_arc(middle, 25.0, turn, turn + 1.7 * _shell_left / shell_time, 12, Color(1.0, 0.8, 0.82, 0.8 * alpha), 1.5)
