extends PlayerState
## Kam yeteneği: alp durur, davulu kaldırır. Etki cast_moment anında çıkar ve Tin o an ödenir;
## önce vurulursa büyü boşa gider. Saldırılar gibi kesilemez.

var _elapsed := 0.0
var _done := false
var _spell: SpellData


func enter() -> void:
	_elapsed = 0.0
	_done = false
	_spell = player.spell


func physics_update(delta: float) -> void:
	_elapsed += delta
	player.apply_gravity(delta)
	player.apply_friction(delta)
	if not _done and _elapsed >= _spell.cast_moment:
		_done = true
		if player.tin.current >= _spell.tin_cost and _spell.cast(player):
			player.tin.drain(_spell.tin_cost)
	if _elapsed >= _spell.cast_duration:
		transition_to_neutral()
