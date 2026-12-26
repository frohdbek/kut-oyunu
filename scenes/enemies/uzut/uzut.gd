class_name Uzut
extends Enemy
## Üzüt: ölünün serseri ruhu. Yere basmaz, duvar tanımaz; bedene doğru süzülür, değince Tin emer ve alp'i
## ağırlaştırır; yakınındakine pençe de atar (`stats.combo`, gölge klonları gibi). Kılıç içinden geçer. Ruh kutunu koparınca (Tin kazandırır) ya da büyü değince
## dağılmaz, bir süre ete bürünür (`is_solid`): olduğu yerde kalır, canı kılıçla da iner. Süre dolunca yine süzülür.
## Bedendeyken belli belirsiz görünür, ruh çıkınca açıkça (spirit_sight).

@export var drain_rate := 24.0 ## Değerken saniyede emilen Tin
@export var slow_time := 0.35 ## Değdikçe alp'in ağırlaştığı süre, sn
@export var touch_range := 18.0
@export var tin_reward := 20.0 ## Ruh koparınca oyuncuya geçen Tin
@export var hidden_alpha := 0.25
@export var bob := 3.0
@export var solid_time := 3.6 ## Kutu koparılınca ete kemiğe büründüğü süre, sn
@export var sink_speed := 150.0 ## Ete bürününce yere çöküşü, px/sn
@export var spell_solid_time := 1.8 ## Büyü değince
@export var rip_damage := 14.0 ## Koparılan kutun götürdüğü can
@export var spell_damage := 16.0 ## Bir büyü vuruşunun en az götürdüğü can

var _time := 0.0
var _noticed := false
var _is_seen := false ## Ruh dışarıda, açıkça görünür


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	if target == null:
		target = get_tree().get_first_node_in_group(&"player")
	if state_machine.current.name in [&"Dead", &"Stunned"]:
		velocity = Vector2.ZERO
		_sink(delta)
		state_machine.physics_update(delta)
		return
	_time += delta
	_cooldown_left -= delta
	if hitbox.phase != Hitbox.Phase.IDLE:
		_claw(delta)
		return
	var goal := _spawn_position
	if target != null and not target.is_dead():
		var distance := target.global_position.distance_to(global_position)
		if not _noticed and distance <= notice_range():
			_noticed = true
			AudioManager.play_at(stats.alert_sound, global_position)
			state_machine.transition_to(&"Chase")
		elif _noticed and distance > stats.lose_range:
			_noticed = false
			state_machine.transition_to(&"Idle")
		if _noticed:
			goal = target.global_position
			if distance <= touch_range:
				target.tin.drain(drain_rate * delta)
				target.slow(slow_time)
			if _can_claw():
				facing = 1 if target.global_position.x >= global_position.x else -1
				hitbox.start(stats.combo[0], facing)
	var away := goal - global_position
	velocity = away.limit_length(stats.move_speed) if away.length() > 2.0 else Vector2.ZERO
	global_position += velocity * delta
	if absf(away.x) > 2.0:
		facing = 1 if away.x > 0.0 else -1
	visual.position.y = roundf(sin(_time * 2.0) * bob - bob)
	visual.set_facing(facing)
	visual.set_motion(velocity.length())


## Görünürlük: ete bürününce tam, ruh dışarıdayken açık, yoksa belli belirsiz.
func _process(delta: float) -> void:
	var goal := 1.0 if _is_seen or is_solid() or is_dead() else hidden_alpha
	visual.modulate.a = move_toward(visual.modulate.a, goal, delta * 3.0)


func reset() -> void:
	super()
	hitbox.cancel()
	_noticed = false


## Ete kemiğe büründü: kılıç işler, kendisi kıpırdayamaz.
func is_solid() -> bool:
	return state_machine.current != null and state_machine.current.name == &"Stunned"


func _can_claw() -> bool:
	if stats.combo.is_empty() or _cooldown_left > 0.0:
		return false
	var offset := target.global_position - global_position
	return absf(offset.x) <= stats.attack_range and absf(offset.y) <= 24.0


## Pençe: durup kolunu kaldırır, vurur; parry ve kalkan işler.
func _claw(delta: float) -> void:
	hitbox.advance(delta)
	velocity = Vector2(facing * hitbox.attack.lunge_speed, 0) if hitbox.phase == Hitbox.Phase.ACTIVE else Vector2.ZERO
	global_position += velocity * delta
	visual.set_facing(facing)
	visual.show_attack(hitbox)
	if hitbox.phase == Hitbox.Phase.IDLE:
		start_attack_cooldown()


## Savuşturulan pençe kesilir; üzüt bir süre vurmaz.
func _on_hit_resolved(result: Hurtbox.Result) -> void:
	if result == Hurtbox.Result.PARRIED:
		hitbox.cancel()
		_cooldown_left = stats.attack_cooldown * 2.0


func can_be_ripped() -> bool:
	return stats.can_be_ripped and not is_dead() and not is_solid()


## Kopan kut onu ete büründürür, Tin oyuncuya geçer.
func rip_kut(_duration: float) -> void:
	if target != null:
		target.tin.gain(tin_reward)
	visual.flash()
	GameFeel.spawn_particles(get_parent(), hurtbox.global_position, 1, visual.dissolve_color, 10)
	AudioManager.play_at(stats.alert_sound, global_position)
	health.take_damage(rip_damage)
	_show_health_bar(true)
	if health.is_empty():
		die()
	else:
		_solidify(solid_time)


## Ete bürünen ağırlaşır: altındaki zemine çöker, kılıç erişir. Altı çukursa alp'in bastığı yana sürüklenir.
func _sink(delta: float) -> void:
	if is_dead():
		return
	visual.position.y = move_toward(visual.position.y, 0.0, sink_speed * delta)
	var from := global_position + Vector2(0, -20)
	var query := PhysicsRayQueryParameters2D.create(from, from + Vector2(0, 100), 1)
	var floor_hit := get_world_2d().direct_space_state.intersect_ray(query)
	if not floor_hit.is_empty() and floor_hit.position.y > from.y + 1.0:
		global_position.y = move_toward(global_position.y, floor_hit.position.y, sink_speed * delta)
	elif floor_hit.is_empty() and target != null:
		global_position.x = move_toward(global_position.x, target.global_position.x, sink_speed * delta)


func _solidify(duration: float) -> void:
	hitbox.cancel()
	velocity = Vector2.ZERO
	stun_time = duration
	if is_solid():
		state_machine.current.enter()
	else:
		state_machine.transition_to(&"Stunned")


func show_spirit(active: bool) -> void:
	_is_seen = active


func _receive_hit(hit: HitInfo) -> Hurtbox.Result:
	if is_dead() or not (is_solid() or hit.attack.is_spell):
		return Hurtbox.Result.IGNORED
	if hit.attack.is_spell:
		hit.damage = maxf(hit.damage, spell_damage)
	_wound(hit)
	if not is_dead() and hit.attack.is_spell and not is_solid():
		_solidify(spell_solid_time)
	return Hurtbox.Result.HIT


## Canı iner; bitince dağılır.
func _wound(hit: HitInfo) -> void:
	health.take_damage(hit.damage)
	_show_health_bar(true)
	hit.blood = stats.blood_color
	hit.is_kill = health.is_empty()
	visual.take_hit(hit)
	if health.is_empty():
		die()
