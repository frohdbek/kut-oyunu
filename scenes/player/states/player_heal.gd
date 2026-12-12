extends PlayerState
## Kımız içme. Oyuncu savunmasızdır; yudumdan önce vurulursa şifa gelmez, hak da gitmez.

var _elapsed := 0.0
var _drunk := false


func enter() -> void:
	_elapsed = 0.0
	_drunk = false


func physics_update(delta: float) -> void:
	_elapsed += delta
	player.apply_gravity(delta)
	player.apply_friction(delta)
	if not _drunk and _elapsed >= player.stats.heal_moment:
		_drunk = true
		player.flask.consume()
		player.health.heal(player.flask.heal_amount)
		player.poison.cure()
	if _elapsed >= player.stats.heal_duration:
		transition_to_neutral()
