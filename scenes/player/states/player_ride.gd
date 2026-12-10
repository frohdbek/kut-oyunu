extends PlayerState
## Atlı: dörtnal stamina harcamaz, at yavaş hızlanır ve döner. Hafif saldırı tuşu atlı vuruştur,
## E iner. Takla, blok, kımız ve ruh yoktur. Ata binilebilen yerin (HorseZone) dışında alp kendiliğinden iner.

var _since_enter := 0.0


func enter() -> void:
	_since_enter = 0.0


func physics_update(delta: float) -> void:
	_since_enter += delta
	if player.horse == null:
		transition_to_neutral()
		return
	player.apply_gravity(delta)
	steer(player, delta)
	if player.is_on_floor() and player.consume(&"jump"):
		player.velocity.y = -player.stats.ride_jump_speed
	if player.try_attack(&"light_attack", player.weapon.ride_attack):
		machine.transition_to(&"RideAttack")
		return
	var wants_off := player.consume(&"interact") and _since_enter >= player.stats.dismount_delay
	var zone := player.horse.zone
	if wants_off or (zone != null and not zone.contains(player.global_position)):
		player.dismount()
		transition_to_neutral()


## Atın hızı tuşa göre yavaşça değişir; alp atın gittiği yöne bakar.
static func steer(rider: Player, delta: float) -> void:
	var stats := rider.stats
	var target := rider.move_input() * stats.ride_speed
	var turning := not is_zero_approx(target) and signf(target) != signf(rider.velocity.x)
	var rate := stats.ride_friction if is_zero_approx(target) or turning else stats.ride_acceleration
	rider.velocity.x = move_toward(rider.velocity.x, target, rate * delta)
	if absf(rider.velocity.x) > 4.0:
		rider.facing = 1 if rider.velocity.x > 0.0 else -1
	elif not is_zero_approx(target):
		rider.facing = 1 if target > 0.0 else -1
