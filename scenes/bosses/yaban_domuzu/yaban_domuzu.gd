class_name YabanDomuzu
extends Boss
## Girişin sonundaki azılı domuz: Boz At'ın sırtında dövüşülür. Koşar (üstünden atlanır), dibinde oyalanana döner,
## dişiyle toprağı yarar (dalganın üstünden atlanır). Yaya kalan alp'e saldırmaz, atına binmesini bekler.
## Derisinin altındaki korları kimse anmaz; ölünce de sönmezler (`KorDerisi`).

const WAVE := preload("res://scenes/bosses/yelbegen/ground_wave.tscn")

signal move_started(move: StringName)

var is_enraged := false
var last_far_move := &"Gore" ## Koşu ile toprağı yarma sırayla gelir

var _combo: Array[AttackData] = []

@onready var embers: KorDerisi = $Visual/Glow


func form() -> int:
	return 2 if is_enraged else 1


func form_count() -> int:
	return 2


func boss_stats() -> DomuzStats:
	return stats


func reset() -> void:
	if arena != null and arena.is_defeated():
		return
	is_enraged = false
	last_far_move = &"Gore"
	hitbox.tempo = 1.0
	super()


func wake() -> void:
	super()
	GameFeel.shake(3.0)


func current_combo() -> Array[AttackData]:
	return _combo


func start_move(move: StringName) -> void:
	if move != &"Whip":
		last_far_move = move
	facing = side_of_target()
	move_started.emit(move)
	if move != &"Charge":
		_combo = [boss_stats().gore_attack if move == &"Gore" else boss_stats().whip_attack]
	state_machine.transition_to(move)


func side_of_target() -> int:
	return 1 if target.global_position.x > global_position.x else -1


func _receive_hit(hit: HitInfo) -> Hurtbox.Result:
	var result := super(hit)
	if not is_enraged and not is_dead() and health.current <= health.max_health * boss_stats().rage_at:
		is_enraged = true
		hitbox.tempo = boss_stats().rage_tempo
		arena.set_rage(true)
		AudioManager.play_at(&"domuz_squeal", global_position)
	return result


## Dişini toprağa geçirip kaldırır: toprak alp'e doğru yarılır; öfkelenince iki yana.
func split_ground() -> void:
	GameFeel.spawn_dust(arena, global_position + Vector2(facing * 40.0, 0), 1.8)
	AudioManager.play_at(&"domuz_wave", global_position)
	for side: int in [facing, -facing] if is_enraged else [facing]:
		var wave: GroundWave = WAVE.instantiate()
		(wave.get_node(^"Hazard") as Hazard).attack = boss_stats().wave_attack
		wave.speed = boss_stats().wave_speed
		wave.reach = boss_stats().wave_reach
		wave.direction = side
		wave.limit = Vector2(arena.global_position.x + arena.bounds.position.x, arena.global_position.x + arena.bounds.end.x)
		arena.add_child(wave)
		wave.global_position = global_position + Vector2(side * 46.0, 0)


func stays_beaten() -> bool:
	return true


func rest_beaten() -> void:
	health.current = 0.0
	(state_machine.get_node(^"Dead") as Node).is_settled = true
	state_machine.transition_to(&"Dead")
