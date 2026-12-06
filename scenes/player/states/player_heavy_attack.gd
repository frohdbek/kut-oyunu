extends PlayerAttackState
## Tuş basılı tutulursa hazırlık sonunda şarj olur; tam şarjda kendiliğinden vurur.

var _charge_elapsed := 0.0


func enter() -> void:
	_charge_elapsed = 0.0
	begin(player.weapon.heavy_attack)


func exit() -> void:
	super()
	player.charge = 0.0


func holds_windup(delta: float) -> bool:
	var hitbox := player.hitbox
	var weapon := player.weapon
	if hitbox.phase != Hitbox.Phase.WINDUP or not Input.is_action_pressed(&"heavy_attack"):
		return false
	if hitbox.is_windup_done():
		if is_zero_approx(_charge_elapsed):
			AudioManager.play_at(&"charge", player.global_position)
		_charge_elapsed += delta
		player.charge = minf(_charge_elapsed / weapon.charge_time, 1.0)
		hitbox.damage_multiplier = lerpf(1.0, weapon.charge_multiplier, player.charge)
	return player.charge < 1.0
