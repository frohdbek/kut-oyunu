extends EnemyState
## Düşer, sonra közlenerek dağılır. Sahne silinmez; Enemy.reset() ile yeniden doğar.

@export var fall_share := 0.35 ## Sürenin bu kadarında beden bütün düşer, kalanında dağılır
@export_range(0.0, 1.0) var kut_moment := 0.12 ## Dağılmanın bu anında Kut'u kopup oyuncuya akar
@export_range(0.0, 1.0) var boss_moment := 0.45 ## Bossta daha geç: beden ışıkla patlar
@export var ash_per_second := 50.0 ## Dağılırken kalkan köz; gövde büyüdükçe artar

var _left := 0.0
var _ash := 0.0
var _has_released := false


func enter() -> void:
	_left = enemy.stats.death_duration
	_ash = 0.0
	_has_released = false


func exit() -> void:
	enemy.visual.dissolve = 0.0


func physics_update(delta: float) -> void:
	_left -= delta
	enemy.apply_friction(delta)
	var progress := 1.0 - clampf(_left / enemy.stats.death_duration, 0.0, 1.0)
	enemy.visual.dissolve = clampf((progress - fall_share) / (1.0 - fall_share), 0.0, 1.0)
	_shed_ash(delta)
	if not _has_released and enemy.visual.dissolve >= (boss_moment if enemy is Boss else kut_moment):
		_has_released = true
		var level := enemy.owner as Level
		if level == null or level.gives_kut:
			GameFeel.release_kut(enemy.get_parent(), enemy.hurtbox.global_position, enemy.stats.kut_reward)
		if enemy is Boss:
			GameFeel.burst(enemy.get_parent(), enemy.hurtbox.global_position, enemy.visual.dissolve_color)
	if _left <= 0.0:
		enemy.hide()
		enemy.set_physics_process(false)


func _shed_ash(delta: float) -> void:
	if is_zero_approx(enemy.visual.dissolve) or enemy.visual.visibility < 0.3:
		return
	var body := (enemy.hurtbox.get_node(^"CollisionShape2D") as CollisionShape2D).shape.get_rect().size
	_ash += ash_per_second * body.x * body.y / 800.0 * delta
	var field := GameFeel.debris(enemy.get_parent())
	if _ash < 1.0 or field == null:
		return
	# Dağılma ayaktan başa çıkar; köz de o hizadan kopar.
	var low := enemy.global_position.y - body.y * enemy.visual.dissolve
	field.ash(Rect2(enemy.global_position.x - body.x * 0.7, low - body.y * 0.2, body.x * 1.4, body.y * 0.3),
			enemy.visual.dissolve_color, int(_ash))
	_ash = fmod(_ash, 1.0)
