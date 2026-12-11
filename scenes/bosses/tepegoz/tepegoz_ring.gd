class_name TepegozRing
extends Node2D
## Peri anasının parmağa taktığı yüzük: ona ok batmaz, kılıç kesmez (Dede Korkut).
## Ruh, göz bakmıyorken koparır; deri bir süre açılır, sonra yüzük yerine döner.

@export var dormant_alpha := 0.25 ## Bedendeyken belli belirsiz görünür
@export var color := Color(1.0, 0.82, 0.36)
@export var flash_time := 0.5 ## Kılıç sekince yüzüğün parladığı süre

var flash_left := 0.0

var _time := 0.0
var _is_seen := false

@onready var boss: Tepegoz = owner


func _physics_process(delta: float) -> void:
	_time += delta
	flash_left = maxf(flash_left - delta, 0.0)
	position = Vector2(absf(position.x) * boss.facing, position.y)
	visible = not boss.is_skin_open() and not boss.is_dead()
	queue_redraw()


func _draw() -> void:
	var alpha := 1.0 if _is_seen and can_be_untied() else dormant_alpha
	if flash_left > 0.0:
		# Seken vuruşta yüzük bedendeyken de açıkça görünür: genişleyen halka
		var t := 1.0 - flash_left / flash_time
		alpha = maxf(alpha, 1.0 - t * 0.5)
		draw_arc(Vector2.ZERO, 6.0 + t * 14.0, 0.0, TAU, 20, Color(color.lightened(0.5), 1.0 - t), 2.0)
	draw_arc(Vector2.ZERO, 4.0, 0.0, TAU, 12, Color(color, alpha), 2.0)
	draw_circle(Vector2(0, -4), 1.6, Color(color.lightened(0.4), alpha))
	if _is_seen and can_be_untied():
		var radius := 9.0 + sin(_time * 6.0)
		draw_arc(Vector2.ZERO, radius, _time * 2.0, _time * 2.0 + PI * 1.4, 10, Color(color, 0.5), 1.0)


## Kılıç yüzüğün koruduğu deriden sekti.
func flash() -> void:
	if flash_left <= flash_time * 0.5:
		AudioManager.play_at(&"ring_glance", global_position)
	flash_left = flash_time


func show_spirit(active: bool) -> void:
	_is_seen = active


func can_be_untied() -> bool:
	return boss.can_lose_ring()


func untie() -> void:
	var player := boss.target
	player.tin.drain(player.rip_cost())
	GameFeel.hit_stop(player.stats.rip_hit_stop)
	GameFeel.shake(player.stats.rip_shake * 2.0)
	GameFeel.spawn_particles(boss.get_parent(), global_position, -boss.facing, color, 20)
	AudioManager.play_at(&"kut_rip", global_position)
	boss.lose_ring()
