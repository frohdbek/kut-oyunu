extends PlayerAttackState
## Tuş basılı tutulursa hazırlık sonunda şarj olur; tam şarjda kendiliğinden vurur.
## Yay tuş bırakılana kadar gerili kalır, ok o an çıkar. Gerili tutmak stamina yer; stamina bitince yay gevşer, ok yerinde kalır.

const FULL_COLOR := Color(1.0, 0.82, 0.35)

var _charge_elapsed := 0.0
var _is_full := false


func physics_update(delta: float) -> void:
	super(delta)
	if player.hitbox.phase == Hitbox.Phase.WINDUP and player.weapon.hold_stamina > 0.0 and player.stamina.is_empty() and _charge_elapsed > 0.0:
		AudioManager.play_at(&"log_creak", player.global_position)
		player.hitbox.cancel()
		finish()


func enter() -> void:
	_charge_elapsed = 0.0
	_is_full = false
	begin(player.weapon.heavy_attack)


func exit() -> void:
	super()
	player.charge = 0.0


func holds_windup(delta: float) -> bool:
	var hitbox := player.hitbox
	var weapon := player.weapon
	if hitbox.phase != Hitbox.Phase.WINDUP or not player.is_held(&"heavy_attack"):
		return false
	if hitbox.is_windup_done():
		if is_zero_approx(_charge_elapsed):
			AudioManager.play_at(&"charge", player.global_position)
		_charge_elapsed += delta
		player.charge = minf(_charge_elapsed / weapon.charge_time, 1.0)
		hitbox.damage_multiplier = lerpf(1.0, weapon.charge_multiplier, player.charge)
		if player.charge >= 1.0 and not _is_full:
			_is_full = true
			player.visual.pulse(FULL_COLOR)
		if weapon.hold_stamina > 0.0:
			player.stamina.drain(weapon.hold_stamina * delta)
	return player.charge < 1.0 or weapon.hold_stamina > 0.0
