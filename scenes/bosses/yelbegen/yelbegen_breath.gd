class_name YelbegenBreath
extends Node2D
## Yelbegen'in tek soluğu. Başların arasında gezer; ruh görür ve koparır (SpiritSeal gibi davranır).

## Canlı başların ağız hizaları, sağa bakarken ayak noktasına göre. İlk dördü faz 2'de de kalır.
@export var mouths: Array[Vector2] = [
	Vector2(8, -128), Vector2(40, -118), Vector2(-30, -112), Vector2(-12, -122), Vector2(30, -128), Vector2(50, -100),
]
@export var phase_two_mouths := 4
@export var glide_speed := 90.0
@export var dormant_alpha := 0.22 ## Bedendeyken belli belirsiz görünür
@export var color := Color(0.6, 0.92, 1.0)

var _index := 0
var _hop_left := 0.0
var _return_left := 0.0
var _time := 0.0
var _is_seen := false

@onready var boss: Yelbegen = owner


func _ready() -> void:
	restore()


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	_time += delta
	if boss.can_lose_breath():
		_return_left -= delta
	visible = can_be_untied()
	_hop_left -= delta
	if _hop_left <= 0.0:
		var stats := boss.boss_stats()
		_hop_left = stats.breath_hop_time if boss.phase == 1 else stats.phase_two_hop_time
		var count := mouths.size() if boss.phase == 1 else phase_two_mouths
		_index = (_index + randi_range(1, count - 1)) % count
	position = position.move_toward(mouths[_index] * Vector2(boss.facing, 1), glide_speed * delta)
	queue_redraw()


func _draw() -> void:
	var alpha := 1.0 if _is_seen else dormant_alpha
	for ring: Array in [[13.0, 0.1], [9.0, 0.2], [5.5, 0.45], [3.0, 1.0]]:
		draw_circle(Vector2.ZERO, ring[0] + sin(_time * 5.0) * ring[0] * 0.1, Color(color, ring[1] * alpha))
	for i in 3:
		var from := _time * 2.4 + i * TAU / 3.0
		draw_arc(Vector2.ZERO, 11.0, from, from + 1.1, 6, Color(color.lightened(0.4), 0.8 * alpha), 1.0)


func show_spirit(active: bool) -> void:
	_is_seen = active


func can_be_untied() -> bool:
	return _return_left <= 0.0 and boss.can_lose_breath()


func untie() -> void:
	_return_left = boss.boss_stats().breath_return_time
	hide()
	var player := boss.target
	player.tin.drain(player.stats.rip_cost)
	GameFeel.hit_stop(player.stats.rip_hit_stop)
	GameFeel.shake(player.stats.rip_shake * 2.0)
	GameFeel.spawn_particles(boss.arena, global_position, -boss.facing, color, 20)
	AudioManager.play_at(&"kut_rip", global_position)
	boss.lose_breath()


func restore() -> void:
	_return_left = 0.0
	_index = 0
	_hop_left = 0.0
	position = mouths[0]
