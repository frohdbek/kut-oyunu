class_name PlayerAttackState
extends PlayerState
## Hafif ve ağır saldırının ortak akışı. Saldırı başladıktan sonra iptal edilemez.


func begin(attack: AttackData) -> void:
	player.face_input()
	if attack.projectile != null:
		player.read_aim()
	player.hitbox.start(attack, player.facing)
	player.hitbox.critical_multiplier = player.critical_multiplier()


func exit() -> void:
	player.hitbox.cancel()


func physics_update(delta: float) -> void:
	advance(delta)
	player.apply_gravity(delta)
	if player.hitbox.phase == Hitbox.Phase.ACTIVE:
		player.velocity.x = player.facing * player.hitbox.attack.lunge_speed
	else:
		player.apply_friction(delta)
	if player.hitbox.phase == Hitbox.Phase.IDLE:
		finish()


## Saldırıyı ilerletir; ağır silah vuruşun sonunda toprağa iner.
func advance(delta: float) -> void:
	var hitbox := player.hitbox
	var was_active := hitbox.phase == Hitbox.Phase.ACTIVE
	var was_windup := hitbox.phase == Hitbox.Phase.WINDUP
	if was_windup and hitbox.attack.projectile != null:
		player.read_aim()
	hitbox.advance(delta, holds_windup(delta))
	if was_windup and hitbox.phase == Hitbox.Phase.ACTIVE and hitbox.attack.projectile != null:
		player.release_arrow(hitbox.attack)
	if was_active and hitbox.phase == Hitbox.Phase.RECOVERY:
		slam()


func slam() -> void:
	var attack := player.hitbox.attack
	if attack.impact_shake > 0.0 and player.is_on_floor():
		var at := player.global_position + Vector2(player.facing * attack.offset.x, 0)
		GameFeel.slam(player.get_parent(), at, attack.impact_shake)


func holds_windup(_delta: float) -> bool:
	return false


func finish() -> void:
	transition_to_neutral()
