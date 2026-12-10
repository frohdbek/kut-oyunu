class_name Uzut
extends Enemy
## Üzüt: ölünün serseri ruhu. Yere basmaz, duvar tanımaz; bedene doğru süzülür, değince Tin emer ve alp'i
## ağırlaştırır. Kılıç içinden geçer: yalnızca ruh kutunu koparırsa (Tin kazandırır) ya da büyü değerse dağılır.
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
	_noticed = false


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
