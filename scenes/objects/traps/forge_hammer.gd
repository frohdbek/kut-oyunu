class_name ForgeHammer
extends Node2D
## Demirhane çekici: tavandan zincirle iner, aynı aralıkla yere vurur. İnmeden önce titreyip kıvılcım döker.
## Düğümün yeri çekicin vurduğu zemindir; `lift` kadar yukarıda bekler. Yol üstünde ritmi okunarak geçilir.

enum Beat { WAITING, WARNING, FALLING, DOWN, RISING }

@export var lift := 96.0 ## Beklerken zeminden yüksekliği, px
@export var chain := 120.0 ## Çekicin tepesinden tavana zincir boyu, beklerken, px
@export var wait_time := 1.3
@export var warn_time := 0.45
@export var fall_time := 0.11
@export var down_time := 0.5
@export var rise_time := 0.9
@export var phase := 0.0 ## Ritimdeki başlangıç kayması, sn
@export var hear := 340.0 ## Alp bundan yakınsa ekran sarsılır, px

var state := Beat.WAITING

var _left := 0.0

@onready var head: Node2D = $Head
@onready var hazard: Hazard = $Head/Hazard


func _ready() -> void:
	reset()


func reset() -> void:
	state = Beat.WAITING
	_left = wait_time + phase
	head.position = Vector2(0, -lift)


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	_left -= delta
	match state:
		Beat.WAITING:
			if _left <= 0.0:
				_enter(Beat.WARNING, GameManager.warn_time(warn_time))
				AudioManager.play_at(&"log_creak", head.global_position)
		Beat.WARNING:
			head.position.x = randi_range(-1, 1)
			if _left <= 0.0:
				head.position.x = 0.0
				_enter(Beat.FALLING, fall_time)
		Beat.FALLING:
			head.position.y = -lift * clampf(_left / fall_time, 0.0, 1.0)
			hazard.strike()
			if _left <= 0.0:
				_land()
		Beat.DOWN:
			if _left > down_time - 0.08:
				hazard.strike()
			if _left <= 0.0:
				_enter(Beat.RISING, rise_time)
		Beat.RISING:
			head.position.y = -lift * smoothstep(0.0, 1.0, 1.0 - _left / rise_time)
			if _left <= 0.0:
				_enter(Beat.WAITING, wait_time)
	queue_redraw()


func _enter(next: Beat, duration: float) -> void:
	state = next
	_left = duration


func _land() -> void:
	head.position.y = 0.0
	_enter(Beat.DOWN, down_time)
	AudioManager.play_at(&"block_1", global_position)
	GameFeel.spawn_dust(get_parent(), global_position, 0.8)
	for side: int in [-1, 1]:
		GameFeel.spawn_particles(get_parent(), global_position + Vector2(side * 10, -4), side, Color(1.0, 0.6, 0.2), 5)
	var player := get_tree().get_first_node_in_group(&"player") as Node2D
	if player != null and player.global_position.distance_to(global_position) < hear:
		GameFeel.shake(1.6)


func _draw() -> void:
	var top := head.position + Vector2(0, -44)
	var ceiling := -lift - 44.0 - chain
	var y := top.y
	var link := 0
	while y > ceiling:
		var wide := 2.0 if link % 2 else 4.0
		draw_rect(Rect2(top.x - wide * 0.5, y - 6.0, wide, 6.0), Color(0.2, 0.19, 0.23) if link % 2 else Color(0.32, 0.31, 0.36))
		y -= 5.0
		link += 1
