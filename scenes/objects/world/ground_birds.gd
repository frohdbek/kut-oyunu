class_name GroundBirds
extends Node2D
## Otların arasında saklanan toygarlar. Hızlı geçen (koşan ya da atlı) yaklaşınca havalanıp dağılır,
## bir süre sonra yerlerine döner. Efekt düzeyi Düşük iken yoktur.

@export var spots := 6 ## Bölüğün sayısı; span boyunca dağılır
@export var span := 1200.0 ## Bölüklerin yayıldığı genişlik, px
@export var per_spot := 5
@export var startle_reach := 44.0
@export var startle_speed := 110.0 ## Bundan yavaş geçen ürkütmez, px/sn
@export var rest_time := 22.0 ## Kalktıktan sonra dönmesi
@export var color := Color(0.1, 0.09, 0.11, 1)

var flocks: Array[Dictionary] = []

var _random := RandomNumberGenerator.new()


func _ready() -> void:
	z_index = 2
	_random.seed = hash(name)
	for i in spots:
		var x := (i + 0.5) / spots * span + _random.randf_range(-40.0, 40.0)
		flocks.append({x = x, up = false, timer = 0.0, birds = []})
	var on := LivingWorld.effects(self) > 0
	visible = on
	set_physics_process(on)


func _physics_process(delta: float) -> void:
	var player := _player()
	for flock in flocks:
		if flock.up:
			flock.timer -= delta
			for bird: Dictionary in flock.birds:
				bird.velocity += Vector2(0, -30.0) * delta
				bird.at += bird.velocity * delta
			if flock.timer <= 0.0 and (player == null or absf(player.global_position.x - global_position.x - flock.x) > 300.0):
				flock.up = false
		elif player != null and _startles(player, flock):
			_take_off(flock, player)
	queue_redraw()


## Kalkmış bölük var mı (testler okur).
func any_flying() -> bool:
	return flocks.any(func(flock: Dictionary) -> bool: return flock.up)


## Gürültü bütün bölükleri birden kaldırır.
func scatter(player: Player) -> void:
	for flock in flocks:
		if not flock.up:
			_take_off(flock, player)


func _startles(player: Player, flock: Dictionary) -> bool:
	var offset := player.global_position - (global_position + Vector2(flock.x, 0.0))
	return absf(offset.x) < startle_reach and absf(offset.y) < 40.0 and absf(player.velocity.x) > startle_speed


func _take_off(flock: Dictionary, player: Player) -> void:
	flock.up = true
	flock.timer = rest_time
	flock.birds = []
	var away := signf(player.velocity.x) if not is_zero_approx(player.velocity.x) else 1.0
	for i in per_spot:
		flock.birds.append({
			at = Vector2(flock.x + _random.randf_range(-10.0, 10.0), -2.0),
			velocity = Vector2(away * _random.randf_range(60.0, 140.0), _random.randf_range(-90.0, -50.0)),
			phase = _random.randf() * TAU,
		})
	AudioManager.play_at(&"birds_flush", global_position + Vector2(flock.x, 0.0))


func _draw() -> void:
	var time := Time.get_ticks_msec() / 1000.0
	for flock in flocks:
		if not flock.up:
			continue
		var fade := clampf(flock.timer - (rest_time - 2.0), 0.0, 1.0)
		var tone := Color(color, fade)
		for bird: Dictionary in flock.birds:
			var flap := sin(time * 22.0 + bird.phase)
			var at: Vector2 = bird.at.round()
			draw_line(at + Vector2(-2, -flap * 1.5), at, tone, 1.0)
			draw_line(at, at + Vector2(2, -flap * 1.5), tone, 1.0)


func _player() -> Player:
	var players := get_tree().get_nodes_in_group(&"player")
	return players[0] as Player if not players.is_empty() else null
