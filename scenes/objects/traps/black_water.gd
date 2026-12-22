class_name BlackWater
extends Node2D
## Pay-Tengis'in kara suyu: düşeni yutar, ağır yaralar ve geri püskürtür: beden sudan fırlayıp en yakın
## batan taşa ya da kıyıya iner.
## Düğümün yeri suyun ortası, kıyı zemininin hizasıdır. Batan taşlar (`sinking_stone.tscn`) üstünde durur.

const SURFACE := 7.0 ## Suyun yüzü kıyıdan bu kadar aşağıda, px
const SWALLOW := 22.0 ## Ayak bu kadar batınca yutar, px
const SHORE_REACH := 320.0 ## Kıyı sayılan zeminin sudan en çok uzaklığı, px

@export var size := Vector2(240, 100)
@export var leap := 74.0 ## Püskürtünün iniş yerini aştığı yükseklik, px
@export var attack: AttackData
@export var deep := Color(0.02, 0.012, 0.022)
@export var face := Color(0.16, 0.05, 0.07)
@export var shine := Color(0.62, 0.2, 0.15)

var _time := 0.0
var _shore := Vector2.INF
var _ripples: Array[Vector2] = [] ## x, yaş


func _physics_process(delta: float) -> void:
	_time += delta
	for i in range(_ripples.size() - 1, -1, -1):
		_ripples[i].y += delta
		if _ripples[i].y > 1.4:
			_ripples.remove_at(i)
	queue_redraw()
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if player == null or player.is_dead():
		return
	var at := to_local(player.global_position)
	if absf(at.x) >= size.x * 0.5:
		if player.is_on_floor() and absf(at.x) < size.x * 0.5 + SHORE_REACH and absf(at.y) < 90.0:
			_shore = player.global_position
		return
	if at.y > SWALLOW and at.y < size.y + 40.0 and _shore != Vector2.INF:
		_swallow(player, at.x)


func _swallow(player: Player, x: float) -> void:
	_ripples.append(Vector2(x, 0.0))
	AudioManager.play_at(&"yutpa_gulp", player.global_position)
	GameFeel.spawn_particles(get_parent(), to_global(Vector2(x, SURFACE)), 0, shine, 10)
	var hit := HitInfo.new()
	hit.attack = attack
	hit.damage = attack.damage
	if player.hurtbox.receive(hit) == Hurtbox.Result.IGNORED:
		player.health.take_damage(attack.damage) # Takla suyun içinde korumaz
	if player.is_dead():
		player.state_machine.transition_to(&"Dead")
		return
	GameFeel.shake(4.0)
	GameFeel.spawn_particles(get_parent(), to_global(Vector2(x, SURFACE)), 0, shine, 18)
	_hurl(player)


## En yakın iniş yerine kavisli atış: tepe, inişin `leap` kadar üstünde.
func _hurl(player: Player) -> void:
	var from := player.global_position
	var goal := _landing(from)
	var rise := player.stats.rise_gravity()
	var height := maxf(from.y - goal.y, 0.0) + leap
	var up := sqrt(2.0 * rise * height)
	var time := up / rise + sqrt(2.0 * (height - (from.y - goal.y)) / player.stats.fall_gravity())
	player.fling(Vector2((goal.x - from.x) / time, -up), time + 0.1)


## Suyun üstündeki ayakta taşlar ve son basılan kıyı içinde en yakını.
func _landing(from: Vector2) -> Vector2:
	var best := _shore
	for node: Node in get_tree().get_nodes_in_group(&"traps"):
		var stone := node as RottenPlank
		if stone == null or stone.is_fallen or stone._tween != null:
			continue
		if absf(to_local(stone.global_position).x) < size.x * 0.5 and stone.global_position.distance_to(from) < best.distance_to(from):
			best = stone.global_position
	return best


func _draw() -> void:
	var left := -size.x * 0.5
	draw_rect(Rect2(left, SURFACE + 3.0, size.x, size.y - SURFACE - 3.0), Color(deep, 0.94))
	for x in range(0, int(size.x), 2):
		var wave := sin(x * 0.05 + _time * 0.8) + sin(x * 0.13 - _time * 0.6) * 0.6
		for ring in _ripples:
			var away := absf(left + x - ring.x)
			wave += sin(away * 0.4 - ring.y * 14.0) * 2.5 * maxf(1.0 - absf(away - ring.y * 60.0) / 26.0, 0.0) * (1.4 - ring.y)
		var top := SURFACE + roundf(wave)
		draw_rect(Rect2(left + x, top, 2, SURFACE + 6.0 - top), Color(face, 0.96))
		if sin(x * 0.07 + _time * 0.5) + sin(x * 0.023 - _time * 0.3) > 0.9:
			draw_rect(Rect2(left + x, top, 2, 1), Color(shine, 0.8))
	# Dipte kayan ışıklar: söylenmemiş sözler
	for i in int(size.x / 60.0):
		var glide := fposmod(i * 73.0 + _time * (5.0 + i % 3 * 3.0), size.x)
		draw_rect(Rect2(left + glide, 22.0 + i * 17 % 40, 7 + i % 4 * 3, 1), Color(shine, 0.14 + 0.08 * sin(_time + i)))
