class_name Boss
extends Enemy
## Bossların ortak tabanı. Savaşı BossArena başlatır ve bitirir.

var arena: BossArena
var is_intangible := false ## Işınlanma ve faz geçişi sırasında vurulamaz


func wake() -> void:
	AudioManager.play_at(stats.alert_sound, global_position)
	state_machine.transition_to(&"Chase")


func reset() -> void:
	if arena != null and arena.is_defeated():
		return
	is_intangible = false
	super()


func _receive_hit(hit: HitInfo) -> Hurtbox.Result:
	if is_intangible:
		return Hurtbox.Result.IGNORED
	return super(hit)
