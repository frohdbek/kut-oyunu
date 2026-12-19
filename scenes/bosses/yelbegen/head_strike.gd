class_name HeadStrike
extends Node2D
## Boyun yağmuru: yerde kızıl işaret belirir, sonra dev başlarından birini oraya yukarıdan indirir.
## İşaretten çıkmak, kalkan ya da takla kurtarır.

@export var frames: SpriteFrames
@export var warn_time := 0.62
@export var stay_time := 0.34
@export var skin: Array[Color] = [Color("1f0a0e"), Color("5e1b22"), Color("9a3428"), Color("d0613a")]

var root := Vector2.ZERO ## Boynun devdeki kökü, dünya koordinatı

var _age := 0.0
var _has_landed := false

@onready var hazard: Hazard = $Hazard


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	_age += delta
	queue_redraw()
	if _age < warn_time:
		return
	if not _has_landed:
		_has_landed = true
		GameFeel.spawn_dust(get_parent(), global_position, 1.1)
		GameFeel.shake(3.0)
		AudioManager.play_at(&"yelbegen_bite", global_position)
	if _age < warn_time + 0.12:
		hazard.strike()
	if _age >= warn_time + stay_time:
		queue_free()


func _draw() -> void:
	var from := to_local(root)
	if _age < warn_time:
		var ready := _age / warn_time
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.28))
		draw_arc(Vector2.ZERO, lerpf(30.0, 17.0, ready), 0.0, TAU, 20, Color(0.95, 0.2, 0.12, 0.35 + ready * 0.6), 2.5)
		draw_circle(Vector2.ZERO, 16.0 * ready, Color(0.6, 0.06, 0.05, 0.4))
		draw_set_transform(Vector2.ZERO)
		# Baş tepede gerilir
		var lift := ease(ready, 0.4)
		_neck(from, from.lerp(Vector2(0, -230), lift), lift)
		return
	var back := clampf((_age - warn_time - stay_time * 0.5) / (stay_time * 0.5), 0.0, 1.0)
	_neck(from, Vector2(0, -12).lerp(from * 0.6 + Vector2(0, -120), back), 1.0)


func _neck(from: Vector2, to: Vector2, bow: float) -> void:
	var middle := from.lerp(to, 0.5) + Vector2(0, -90.0 * bow)
	var last := from
	for i in range(1, 15):
		var t := i / 14.0
		var at := from.lerp(middle, t).lerp(middle.lerp(to, t), t)
		draw_line(last, at, skin[0], 15.0 - t * 4.0)
		draw_line(last, at, skin[1], 12.0 - t * 4.0)
		draw_line(last + Vector2(-2, -1), at + Vector2(-2, -1), skin[2], 5.0 - t * 1.5)
		if i % 2 == 0:
			draw_circle(at + Vector2(0, -5), 1.6, Color("c9bb9d"))
		last = at
	var texture := frames.get_frame_texture(&"Bite", 0)
	draw_set_transform(to, (to - middle).angle() - 0.15)
	draw_texture(texture, Vector2(-26, -26))
	draw_set_transform(Vector2.ZERO)
