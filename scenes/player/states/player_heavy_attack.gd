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
		_charge_elapsed += delta
		player.charge = minf(_charge_elapsed / weapon.charge_time, 1.0)
		hitbox.damage_multiplier = lerpf(1.0, weapon.charge_multiplier, player.charge)
	return player.charge < 1.0
