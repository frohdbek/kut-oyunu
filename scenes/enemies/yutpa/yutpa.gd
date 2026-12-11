class_name Yutpa
extends Enemy
## Yutpa: canlıyı diri diri yutan yeraltı canavarı (Ögel M1 s. 441; Er Yutpa, M2 s. 565–566). Mini boss.
## Isırır, sonra ağzını sonuna dek açıp atılır: değerse alp'i yutar. Karnındaki beden kıpırdayamaz, yavaşça erir;
## yalnızca ruhunu çıkarabilir. Ruh Yutpa'nın kutunu içeriden koparınca canavar bedeni tükürür ve sersemler.
## Ruh çıkamıyorsa (Peri Yüzüğü, Tin yok) bir süre sonra kendiliğinden tükürür, ama beden çok yaralanır.

@export var swallow_attack: AttackData ## Değerse yutar (bloklanmaz, takla ile kaçılır)
@export var hold_time := 5.0 ## Karnında tutma süresi, sn
@export var digest_damage := 7.0
@export var digest_every := 0.5
@export var spit_speed := 220.0
@export var rip_stun_scale := 1.6 ## İçeriden koparılınca daha uzun sersemler

var _held: Node2D = null
var _hold_left := 0.0
var _digest_left := 0.0


func is_holding() -> bool:
	return _held != null


func _physics_process(delta: float) -> void:
	if _held == null:
		super(delta)
		return
	if GameFeel.is_frozen():
		return
	velocity.x = 0.0
	velocity.y = minf(velocity.y + stats.gravity * delta, stats.max_fall_speed)
	move_and_slide()
	visual.sprite.play(&"Full")
	_hold_left -= delta
	_digest_left -= delta
	if _digest_left <= 0.0:
		_digest_left = digest_every
		_held.health.take_damage(digest_damage)
		if _held.health.is_empty():
			var body := _held
			_spit()
			body.die()
			return
	if _hold_left <= 0.0:
		_spit()
		start_attack_cooldown()


func _on_hit_resolved(result: Hurtbox.Result) -> void:
	super(result)
	if result != Hurtbox.Result.HIT or hitbox.attack != swallow_attack or target == null or _held != null:
		return
	if target.is_dead() or target.horse != null:
		return
	hitbox.cancel()
	_held = target
	_hold_left = hold_time
	_digest_left = digest_every
	target.swallow(self)
	AudioManager.play_at(&"yutpa_gulp", global_position)


func rip_kut(duration: float) -> void:
	var inside := _held != null
	if inside:
		_spit()
	super(duration * (rip_stun_scale if inside else 1.0))


func reset() -> void:
	if _held != null:
		_spit()
	super()


func die() -> void:
	if _held != null:
		_spit()
	super()


## Bedeni önüne tükürür.
func _spit() -> void:
	var body := _held
	_held = null
	if body == null:
		return
	body.swallow(null)
	body.global_position = global_position + Vector2(facing * 30.0, -4.0)
	body.velocity = Vector2(facing * spit_speed, -120.0)
	AudioManager.play_at(&"yutpa_spit", global_position)
