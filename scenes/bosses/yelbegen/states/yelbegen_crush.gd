extends YelbegenState
## Yer yaran (OT-21): topuzu iki eliyle göğe kaldırır, bütün arenayı yarar. Kalkan tutsa da tutmasa da yaralar ve
## savurur; yalnızca tam zamanında atılan takla kurtarır. Zamanı alp'in çevresinde daralan halka gösterir.

var _ring: CrushRing


func enter() -> void:
	boss.velocity.x = 0.0
	boss.hitbox.start(boss.boss_stats().crush_attack, boss.facing)
	_ring = CrushRing.new()
	_ring.z_index = 5
	_ring.target = boss.target
	_ring.total = boss.hitbox.windup_left()
	boss.arena.add_child(_ring)


func exit() -> void:
	boss.hitbox.cancel()
	_drop_ring()


func physics_update(delta: float) -> void:
	var hitbox := boss.hitbox
	var was_winding_up := hitbox.phase == Hitbox.Phase.WINDUP
	boss.apply_friction(delta)
	hitbox.advance(delta)
	if is_instance_valid(_ring):
		_ring.left = hitbox.windup_left()
	if was_winding_up and hitbox.phase == Hitbox.Phase.ACTIVE:
		_drop_ring()
		GameFeel.shake(hitbox.attack.impact_shake)
		for i in range(-5, 6):
			GameFeel.spawn_dust(boss.arena, Vector2(boss.arena.clamp_x(boss.global_position.x + i * 70.0, 6.0), boss.global_position.y), 1.6)
	if hitbox.phase == Hitbox.Phase.IDLE:
		machine.transition_to(&"Chase")


func _drop_ring() -> void:
	if is_instance_valid(_ring):
		_ring.queue_free()
	_ring = null
