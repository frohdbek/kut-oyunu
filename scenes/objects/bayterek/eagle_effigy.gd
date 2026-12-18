class_name EagleEffigy
extends Node2D
## Kartal sureti: çürük ağaçtan yontulmuş kuş. Yavrunun kara düğümünü çözen ruh onu buraya taşırsa düğüm surette
## kalır, yavru o savaşta bir daha bağlanmaz (İnan s. 119). Taşıyan ruhun elinde düğüm görünür (`ChickKnot`).

@export var reach := 34.0

var is_bound := false ## Bir düğüm taşıyor

var _time := 0.0


func _ready() -> void:
	add_to_group(&"eagle_effigies")


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func takes(at: Vector2) -> bool:
	return not is_bound and at.distance_to(global_position + Vector2(0, -22)) <= reach


func bind_knot() -> void:
	is_bound = true
	AudioManager.play_at(&"seal_tie", global_position)
	GameFeel.spawn_dust(get_parent(), global_position, 0.6)


func reset() -> void:
	is_bound = false


func _draw() -> void:
	if is_bound:
		for ring: Array in [[9.0, 0.2], [6.0, 0.4], [3.0, 1.0]]:
			draw_circle(Vector2(0, -20), ring[0] + sin(_time * 4.0) * 0.6, Color(0.55, 0.3, 0.7, ring[1]))
