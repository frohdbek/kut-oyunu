class_name RootSpike
extends Projectile
## Ulu Arçura'nın kökü: hedefin altındaki toprak çatlar, sonra sivri kök fırlar. Zıplanır; kalkan tutar.

@export var warn_time := 0.65 ## Toprak çatlarken; kaçmaya yeter
@export var up_time := 0.45
@export var height := 22.0
@export var root_color := Color(0.19, 0.135, 0.1)
@export var is_root := true ## Kabuklu, burgulu kök; kapalıysa düz diken (Albastı'nın saçı)
@export var seeks_target := true ## Hedefin altından çıkar; kapalıysa konduğu yerden (Albastı'nın saçı)

var _age := 0.0
var _has_hit := false


func launch(new_attack: AttackData, _direction: Vector2) -> void:
	attack = new_attack
	var player := get_tree().get_first_node_in_group(&"player") as Node2D
	if player != null and seeks_target:
		global_position.x = player.global_position.x
	var query := PhysicsRayQueryParameters2D.create(global_position + Vector2(0, -30), global_position + Vector2(0, 80), 1)
	var found := get_world_2d().direct_space_state.intersect_ray(query)
	if not found.is_empty():
		global_position.y = found.position.y
	warn_time = GameManager.warn_time(warn_time)
	lifetime = warn_time + up_time
	monitoring = false
	AudioManager.play_at(&"stone_crack", global_position)


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	_age += delta
	queue_redraw()
	if _age >= lifetime:
		queue_free()
		return
	if _age < warn_time:
		return
	if not monitoring:
		monitoring = true
		GameFeel.spawn_dust(get_parent(), global_position, 0.8)
		AudioManager.play_at(&"swing_heavy", global_position)
		return
	if _has_hit:
		return
	for area in get_overlapping_areas():
		if area is Hurtbox and _try_hit(area):
			_has_hit = true
			return


func _draw() -> void:
	if _age < warn_time:
		var crack := 3.0 + 7.0 * _age / warn_time
		draw_line(Vector2(-crack, 0), Vector2(crack, 0), Color(0.75, 0.32, 0.18, 0.9), 1.0)
		draw_line(Vector2(-crack * 0.5, -1), Vector2(crack * 0.4, -1), Color(0.2, 0.13, 0.08), 1.0)
		return
	var grow := clampf((_age - warn_time) / 0.08, 0.0, 1.0) * clampf((lifetime - _age) / 0.15, 0.0, 1.0)
	if is_root:
		_draw_root(grow)
		return
	for i in 3:
		var x := -5.0 + i * 5.0
		var tip := height * grow * (0.7 if i != 1 else 1.0)
		draw_colored_polygon(PackedVector2Array([Vector2(x - 2.5, 0), Vector2(x + 2.5, 0), Vector2(x + 0.5, -tip)]), root_color.darkened(0.15 * (i % 2)))


## Ulu Arçura'nın kollarındaki gibi burularak çıkan üç kök, dibinde kabaran toprak.
func _draw_root(grow: float) -> void:
	for i: int in [0, 2, 1]:
		var tall := height * 1.25 * grow * (0.66 if i != 1 else 1.0)
		var lean := (i - 1) * 5.0
		var bark := root_color.darkened(0.3 if i != 1 else 0.0)
		for step in int(tall):
			var t := step / maxf(tall, 1.0)
			var half := lerpf(4.2 if i == 1 else 3.0, 0.5, t)
			var x := roundf(lean + (i - 1) * 5.0 * t + sin(t * 5.0 + i * 2.0) * 2.0)
			draw_rect(Rect2(x - ceilf(half) - 1.0, -step - 1, ceilf(half) * 2.0 + 2.0, 1), Color(0.05, 0.035, 0.035))
			draw_rect(Rect2(x - half, -step - 1, half * 2.0, 1), bark)
			if half > 1.0:
				draw_rect(Rect2(x + half - 1.0, -step - 1, 1, 1), bark.lightened(0.28) if step % 5 != 0 else bark.darkened(0.4))
	for i in 7:
		draw_circle(Vector2(-12 + i * 4, 0), 2.0 + (i % 3) * 0.7 * grow, Color(0.14, 0.1, 0.08))
