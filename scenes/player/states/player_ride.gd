extends PlayerState
## Atlı: dörtnal stamina harcamaz, at yavaş hızlanır ve döner. Hafif saldırı tuşu atlı vuruştur,
## E iner. Takla, blok, kımız ve ruh yoktur. Ata binilebilen yerin (HorseZone) dışında alp kendiliğinden iner.

var _since_enter := 0.0
var _carried := 0.0 ## Duvara dayanmadan önceki hız
var _blocked := 0.0 ## Ne zamandır dayanıyor, sn


func enter() -> void:
	_since_enter = 0.0
	_blocked = 0.0
	_carried = player.velocity.x


func physics_update(delta: float) -> void:
	_since_enter += delta
	if player.horse == null:
		transition_to_neutral()
		return
	player.apply_gravity(delta)
	steer(player, delta)
	_keep_pace(delta)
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


## Geç zıplanınca at basamağa dayanır; üstüne çıkınca durduğu yerden değil, eski hızıyla sürer.
func _keep_pace(delta: float) -> void:
	if is_zero_approx(player.move_input()) or signf(player.move_input()) != signf(_carried):
		_blocked = 0.0
		_carried = player.velocity.x
	elif player.is_on_wall():
		_blocked += delta
	elif _blocked > 0.0:
		if _blocked <= player.stats.ride_carry_time:
			player.velocity.x = _carried
		_blocked = 0.0
	else:
		_carried = player.velocity.x


## Önündeki tek karoluk basamağa varmadan küçük bir sıçrayış: tuş istemez, hız kesmez.
static func _hop_step(rider: Player) -> void:
	if not rider.is_on_floor() or is_zero_approx(rider.move_input()):
		return
	var rise := rider.stats.rise_gravity()
	var speed := sqrt(2.0 * rise * (rider.stats.ride_step + 2.0))
	var ahead := Vector2(rider.facing * maxf(absf(rider.velocity.x) * speed / rise * 0.75, 3.0), 0.0)
	var feet := rider.global_transform.translated(Vector2(0, -2))
	if rider.test_move(feet, ahead) and not rider.test_move(feet, Vector2(0, -rider.stats.ride_step)) \
			and not rider.test_move(feet.translated(Vector2(0, -rider.stats.ride_step)), ahead + Vector2(rider.facing * 8.0, 0)):
		rider.velocity.y = -speed


## Atın hızı tuşa göre yavaşça değişir; alp atın gittiği yöne bakar.
static func steer(rider: Player, delta: float) -> void:
	var stats := rider.stats
	var target := rider.move_input() * stats.ride_speed * rider.ride_pace
	var turning := not is_zero_approx(target) and signf(target) != signf(rider.velocity.x)
	var rate := stats.ride_friction if is_zero_approx(target) or turning else stats.ride_acceleration
	rider.velocity.x = move_toward(rider.velocity.x, target, rate * delta)
	if absf(rider.velocity.x) > 4.0:
		rider.facing = 1 if rider.velocity.x > 0.0 else -1
	elif not is_zero_approx(target):
		rider.facing = 1 if target > 0.0 else -1
	_hop_step(rider)
