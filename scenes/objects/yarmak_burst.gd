class_name YarmakBurst
extends Node2D
## Kırıktan saçılan tamgalı yarmaklar: sıçrar, yere seker, sonra alp'e uçar. Sayı kırılınca heybeye girer;
## buradaki uçuş yalnızca görünüştür.

const COLORS: Array[Color] = [Color("5a2f16"), Color("b8743a"), Color("f0bd74")]

@export var hop_time := 0.55 ## Uçmadan önce yerde kaldığı süre, sn
@export var pull := 420.0 ## Alp'e uçuş hızı, px/sn
@export var gravity := 620.0

var _coins: Array[Dictionary] = []
var _player: Player
var _time := 0.0


func setup(count: int, player: Player) -> void:
	_player = player
	z_index = 3
	for i in count:
		_coins.append({at = Vector2(0, -6), speed = Vector2(randf_range(-70.0, 70.0), randf_range(-190.0, -120.0)), turn = randf() * TAU})


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	_time += delta
	for coin in _coins.duplicate():
		if _time < hop_time:
			coin.speed.y += gravity * delta
			coin.at += coin.speed * delta
			if coin.at.y > -2.0 and coin.speed.y > 0.0:
				coin.at.y = -2.0
				coin.speed = Vector2(coin.speed.x * 0.5, -coin.speed.y * 0.4)
		else:
			var goal := to_local(_player.global_position + Vector2(0, -20))
			coin.at = coin.at.move_toward(goal, pull * delta * (1.0 + _time))
			if coin.at.distance_to(goal) < 5.0:
				_coins.erase(coin)
				AudioManager.play_at(&"yarmak", global_position)
		coin.turn += delta * 14.0
	if _coins.is_empty():
		queue_free()
	queue_redraw()


func _draw() -> void:
	for coin in _coins:
		var wide := maxf(absf(sin(coin.turn)) * 2.6, 0.7)
		draw_rect(Rect2(coin.at - Vector2(wide + 1.0, 3.6), Vector2(wide * 2.0 + 2.0, 7.2)), COLORS[0])
		draw_rect(Rect2(coin.at - Vector2(wide, 2.6), Vector2(wide * 2.0, 5.2)), COLORS[1])
		draw_rect(Rect2(coin.at - Vector2(wide * 0.5, 2.6), Vector2(wide, 1.4)), COLORS[2])
