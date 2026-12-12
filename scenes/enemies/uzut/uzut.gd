class_name Uzut
extends Enemy
## Üzüt: ölünün serseri ruhu. Yere basmaz, duvar tanımaz; bedene doğru süzülür, değince Tin emer ve alp'i
## ağırlaştırır; yakınındakine pençe de atar (`stats.combo`, gölge klonları gibi). Kılıç içinden geçer: yalnızca ruh kutunu koparırsa (Tin kazandırır) ya da büyü değerse dağılır.
## Bedendeyken belli belirsiz görünür, ruh çıkınca açıkça (spirit_sight).

@export var drain_rate := 24.0 ## Değerken saniyede emilen Tin
@export var slow_time := 0.35 ## Değdikçe alp'in ağırlaştığı süre, sn
@export var touch_range := 18.0
@export var tin_reward := 20.0 ## Ruh koparınca oyuncuya geçen Tin
@export var hidden_alpha := 0.25
@export var bob := 3.0

var _time := 0.0
var _noticed := false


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
		_claw(delta)
		return
	var goal := _spawn_position
	if target != null and not target.is_dead():
		var distance := target.global_position.distance_to(global_position)
		if not _noticed and distance <= stats.detection_range:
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


func reset() -> void:
	super()
	hitbox.cancel()
	_noticed = false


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
	return stats.can_be_ripped and not is_dead()


## Kopan kut dağıtır: üzüt söner, Tin oyuncuya geçer.
func rip_kut(_duration: float) -> void:
	if target != null:
		target.tin.gain(tin_reward)
	die()


func show_spirit(active: bool) -> void:
	create_tween().tween_property(visual, "modulate:a", 1.0 if active else hidden_alpha, 0.3)


func _receive_hit(hit: HitInfo) -> Hurtbox.Result:
	if is_dead() or not hit.attack.is_spell:
		return Hurtbox.Result.IGNORED
	visual.flash()
	die()
	return Hurtbox.Result.HIT
