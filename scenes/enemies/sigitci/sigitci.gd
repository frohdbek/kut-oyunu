class_name Sigitci
extends Uzut
## Sıgıtçı: yuğda ağlayan kadının ruhu. Yerinden kıpırdamaz; alp yaklaşınca tırnaklarını yüzüne geçirir, sonra
## ağıdı halka halka yayılır (`Wail`): değdiğini yaralar, soluğunu keser, ağırlaştırır. Takla halkanın içinden geçirir,
## kalkan yarısını tutar. Kılıç onu ancak kutu koparılınca ya da büyü değince yaralar; hazırlanırken değerse ağıdı boğazında kalır.

@export var wail_range := 150.0
@export var wail_damage := 8.0
@export var wail_stamina := 30.0
@export var wail_slow := 2.2 ## sn
@export var choke_time := 3.0 ## Ağıdı kesilince susar, sn

var _wail: Wail


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	if target == null:
		target = get_tree().get_first_node_in_group(&"player")
	if state_machine.current.name in [&"Dead", &"Stunned"]:
		state_machine.physics_update(delta)
		return
	_time += delta
	_cooldown_left -= delta
	visual.position.y = roundf(sin(_time * 1.6) * bob - bob)
	if hitbox.phase != Hitbox.Phase.IDLE:
		var before := hitbox.phase
		hitbox.advance(delta)
		if hitbox.phase == Hitbox.Phase.ACTIVE and before == Hitbox.Phase.WINDUP:
			_cry()
		visual.show_attack(hitbox)
		if hitbox.phase == Hitbox.Phase.IDLE:
			start_attack_cooldown()
		return
	visual.set_motion(0.0)
	if target == null or target.is_dead() or target.global_position.distance_to(global_position) > notice_range():
		return
	facing = 1 if target.global_position.x >= global_position.x else -1
	visual.set_facing(facing)
	if state_machine.current.name == &"Idle":
		state_machine.transition_to(&"Chase")
	if _cooldown_left <= 0.0:
		hitbox.start(stats.combo[0], facing)


func _cry() -> void:
	_wail = Wail.new()
	_wail.source = self
	_wail.reach = wail_range
	_wail.position = Vector2(0, -58)
	add_child(_wail)
	AudioManager.play_at(&"sigit", global_position)
	GameFeel.shake(1.5)


## Halka alp'e değdi.
func strike(player: Player) -> void:
	var ratio := 0.5 if player.state_machine.current.name == &"Block" else 1.0
	var hit := HitInfo.new()
	hit.attack = stats.combo[0]
	player.stamina.drain(wail_stamina * ratio)
	player.slow(wail_slow * ratio)
	player.health.take_damage(wail_damage * ratio * player.armor_ratio(hit) * player.talisman_ratio(hit, false))
	player.visual.pulse(Color(1.0, 0.5, 0.45), 0.8)
	if player.health.is_empty():
		player.die()


func _receive_hit(hit: HitInfo) -> Hurtbox.Result:
	if not hit.attack.is_spell and not is_dead() and not is_solid() and hitbox.phase == Hitbox.Phase.WINDUP:
		hitbox.cancel()
		visual.flash()
		_cooldown_left = choke_time
		AudioManager.play_at(&"klon_vanish", global_position)
		return Hurtbox.Result.IGNORED
	return super(hit)
