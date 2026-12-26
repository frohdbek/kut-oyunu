class_name OcakIyesi
extends Enemy
## Azgın Ocak İyesi: az beslenmiş ocağın ruhu. Külün içinde çömelir, yaklaşınca doğrulur (Rise).
## Yakındakine alev savurur (parry edilmez), uzaktakinin önüne yanan kül döker. Kutu koparılırsa söner.
## Ocağına saçı saçılırsa (Offering → open) yatışır: düşman olmaktan çıkar, yanında duranı ısıtır.

@export var ember_attack: AttackData ## Yere kül dökme; mermisi yanan iz
@export var melee_range := 44.0
@export var ember_cooldown := 4.5
@export var warmth := 3.0 ## Yatışınca yakındakine saniyede verilen can
@export var warmth_range := 56.0
@export var murmur_gap := Vector2(3.5, 6.5) ## Külün başında iki mırıltının arası, sn
@export var murmur_range := 260.0 ## Alp bundan yakınken duyulur, px
@export var calm_tint := Color(1.0, 0.85, 0.6, 0.85)

var is_calm := false

var _ember_left := 0.0
var _murmur_left := 1.0
var _combo: Array[AttackData] = []


func _physics_process(delta: float) -> void:
	if not GameFeel.is_frozen():
		_murmur(delta)
	if is_calm:
		_warm(delta)
		return
	if not GameFeel.is_frozen():
		_ember_left -= delta
	super(delta)


func reset() -> void:
	if is_calm:
		return
	super()
	_ember_left = 0.0


## Saçı: ocak doydu (Offering.bound).
func open(instant := false) -> void:
	is_calm = true
	remove_from_group(&"enemies")
	state_machine.transition_to(&"Idle")
	hitbox.cancel()
	velocity = Vector2.ZERO
	global_position = _spawn_position
	health.reset()
	_show_health_bar(false)
	visual.modulate = calm_tint
	if not instant:
		visual.flash()
		AudioManager.play_at(&"ocak_calm", global_position)


## Kutu koparılan ocak söner.
func rip_kut(_duration: float) -> void:
	die()


func current_combo() -> Array[AttackData]:
	return _combo if not _combo.is_empty() else stats.combo


func can_attack() -> bool:
	if not super():
		return false
	if _ember_left <= 0.0 and not can_sense_target(melee_range):
		_combo = [ember_attack]
		_ember_left = ember_cooldown
	else:
		_combo = stats.combo
	return true


func is_in_attack_position(range_ratio: float) -> bool:
	var distance := stats.attack_range if _ember_left <= 0.0 else melee_range
	return can_sense_target(distance * range_ratio)


func _receive_hit(hit: HitInfo) -> Hurtbox.Result:
	if is_calm:
		return Hurtbox.Result.IGNORED
	var result := super(hit)
	if result == Hurtbox.Result.HIT and not is_dead():
		AudioManager.play_at(&"ocak_hurt", global_position)
	return result


# Uyurken ve yatışmışken ocağın başında kendi kendine mırıldanır: ses, görünmeden önce orada birinin olduğunu söyler.
func _murmur(delta: float) -> void:
	_murmur_left -= delta
	if _murmur_left > 0.0 or state_machine.current.name != &"Idle":
		return
	_murmur_left = randf_range(murmur_gap.x, murmur_gap.y)
	var player := get_tree().get_first_node_in_group(&"player") as Node2D
	if player != null and player.global_position.distance_to(global_position) < murmur_range:
		AudioManager.play_at(&"ocak_murmur", global_position)


func _warm(delta: float) -> void:
	if target == null:
		target = get_tree().get_first_node_in_group(&"player")
	if target != null and not target.is_dead() and target.global_position.distance_to(global_position) <= warmth_range:
		target.health.heal(warmth * delta)
