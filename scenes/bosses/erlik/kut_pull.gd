class_name KutPull
extends Node2D
## Erlik'in alp'in kutunu çekişi: kut göğüsten sökülüp ele doğru gerilir, bağ incelip titrer, kopmaz.
## `release()` ile lastik gibi bedene döner.

@export var cord := Color(0.55, 0.85, 1.0)
@export var strained := Color(1.0, 0.97, 0.88)
@export var snap_time := 0.13

var _player: Player
var _boss: Node2D
var _duration := 1.0
var _elapsed := 0.0
var _back := -1.0
var _far := 0.0
var _sprite := AnimatedSprite2D.new()


func begin(player: Player, boss: Node2D, duration: float) -> void:
	_player = player
	_boss = boss
	_duration = duration
	z_index = 5
	_sprite.sprite_frames = player.spirit.sprite.sprite_frames
	_sprite.offset = player.spirit.sprite.offset
	_sprite.centered = player.spirit.sprite.centered
	add_child(_sprite)
	_sprite.play(&"Fly")
	AudioManager.play(&"kut_stretch")


func release() -> void:
	_back = 0.0
	_far = _ratio()


func _physics_process(delta: float) -> void:
	_elapsed += delta
	if _back >= 0.0:
		_back += delta
		if _back >= snap_time:
			queue_free()
			return
	elif _strain() > 0.5:
		GameFeel.shake(1.2 * _strain())
	queue_redraw()


func _strain() -> float:
	return clampf(_elapsed / _duration, 0.0, 1.0)


## Kutun göğüsten ele uzaklığı: hızlı sökülür, gerildikçe yavaşlar, sonunda yerinde titrer.
func _ratio() -> float:
	if _back >= 0.0:
		return _far * (1.0 - _back / snap_time)
	return 0.78 * ease(_strain(), 0.35)


func _draw() -> void:
	var start := to_local(_player.spirit.home())
	var hand := to_local(_boss.global_position + Vector2(_boss.facing * 28.0, -79.0))
	var strain := _strain()
	var tremble := 0.0 if _back >= 0.0 else strain * strain * 3.0
	var at := start.lerp(hand, _ratio()) + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * tremble
	_sprite.position = at + Vector2(0, 14)
	_sprite.flip_h = _boss.global_position.x < _player.global_position.x
	var side := (at - start).normalized().orthogonal()
	var color := cord.lerp(strained, strain)
	# Bağ: gevşekken dalgalı, gerildikçe düz ve parlak
	for strand in 3:
		var last := start
		for i in range(1, 25):
			var t := i / 24.0
			var sway := sin(t * 11.0 + strand * 2.1 - _elapsed * 14.0) * sin(t * PI) * (lerpf(7.0, 1.2, strain) + tremble)
			var point := start.lerp(at, t) + side * sway
			draw_line(last, point, Color(color, 0.85 - strand * 0.22), 2.0 if strand == 0 else 1.0)
			last = point
	# Erlik'in elinden kuta uzanan kızıl çekim
	for i in 4:
		var t := fposmod(_elapsed * 1.6 + i * 0.25, 1.0)
		var point := at.lerp(hand, t)
		draw_circle(point, 2.2 * (1.0 - t) + 0.6, Color(1.0, 0.3, 0.15, 0.8 if _back < 0.0 else 0.0))
	draw_arc(hand, 7.0 + sin(_elapsed * 20.0) * 1.5, 0.0, TAU, 18, Color(1.0, 0.35, 0.18, 0.8 if _back < 0.0 else 0.0), 2.0)
