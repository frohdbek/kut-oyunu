extends "res://scenes/enemies/states/enemy_dead.gd"
## Yumak çözülür, çalınan canlar birer birer yükselir. Her çıkan canla saçı ve bedeni söner; canlar bitince gövde
## parçalanmadan, tutam tutam yere akar (`melt`). Veda (BossFarewell) bu canlara bağlanır.

@export var flow_from := 2.3 ## Bedenin akmaya başladığı an, sn
@export var flow_time := 2.3

var _shade := Color.BLACK
var _width := 0.0


func enter() -> void:
	super()
	var boss := enemy as Albasti
	_shade = _shadow().color
	_width = _shadow().half_width
	boss.lights.release_all()
	create_tween().tween_property(boss.lights, "strength", 1.4, 0.4)
	AudioManager.play_at(&"yumak_cozulme", boss.global_position)


func exit() -> void:
	super()
	_paint(0.0, 0.0)
	_shadow().color = _shade


func physics_update(delta: float) -> void:
	_left -= delta
	enemy.apply_friction(delta)
	var elapsed := enemy.stats.death_duration - _left
	var lights := (enemy as Albasti).lights
	var flow := clampf((elapsed - flow_from) / flow_time, 0.0, 1.0)
	_paint(move_toward(_visual().fade, lights.gone_share(), delta * 0.8), flow * flow * (1.6 - 0.6 * flow))
	if not _has_released and flow > 0.0:
		_has_released = true
		GameFeel.release_kut(enemy.get_parent(), enemy.hurtbox.global_position, enemy.stats.kut_reward)
	if _left <= 0.0:
		enemy.hide()
		enemy.set_physics_process(false)


## Akan saç yerde birikir, sonra toprağa çekilir.
func _paint(fade: float, melt: float) -> void:
	_visual().fade = fade
	_visual().melt = melt
	_shadow().half_width = _width * (1.0 + 0.5 * melt)
	_shadow().color = Color(_shade, lerpf(_shade.a, 0.95, minf(melt * 2.0, 1.0)) * (1.0 - smoothstep(0.75, 1.0, melt)))
	_shadow().queue_redraw()


func _visual() -> AlbastiVisual:
	return enemy.visual as AlbastiVisual


func _shadow() -> GroundShadow:
	return enemy.get_node(^"Shadow")
