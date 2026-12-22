class_name SiyahTilki
extends CharacterBody2D
## Siyah Tilki (OT-58): yeraltı hanının kızı, kara bir kürkün içine dikilmiş tutsak. Düşman değildir, kılıç ona işlemez.
## Kürkün kara bağı toprağa kazıklıdır; ruh bağı çözünce (SpiritSeal gibi) koşar, ama doğuda yeniden bağlanır.
## Üçüncü bağ çözülünce kürk düşer, ruhu göğe çıkar: Kut bırakır, inini açar, kayda geçer (`tilki:kurgan`).

const FLAG := "tilki:kurgan"

@export var stops: PackedFloat32Array = [] ## Yolun durakları, x (soldan sağa)
@export var knot_stops: PackedInt32Array = [0, 3, 6] ## Bağın kazıklı olduğu duraklar
@export var notice_range := 200.0
@export var wait_range := 420.0 ## Yol gösterirken geride kalanı bu uzaklıkta bekler
@export var run_speed := 190.0 ## Dörtnaldan yavaş, yürüyüşten hızlı
@export var jump_speed := 340.0
@export var gravity := 900.0
@export var tie_time := 0.6 ## Durağa varınca bağın yeniden gerilmesi, sn
@export var reward_kut := 800
@export var den: Node2D ## Son bağ çözülünce açılan in (`open`, kalıcı)
@export_multiline var plea := ""
@export_multiline var freed_lines: PackedStringArray = []

var knots := 0 ## Çözülen bağ
var is_bound := true
var is_free := false

var _stop := 0
var _tie_left := 0.0
var _has_pleaded := false
var _target: Player
var _floor_y := 0.0
var _time := 0.0

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var bond: TilkiBagi = $Bond


func _ready() -> void:
	if GameManager.has_flag(FLAG):
		if den != null:
			den.open.call_deferred(true)
		queue_free()
		return
	_floor_y = global_position.y - 40.0
	if not stops.is_empty():
		global_position.x = stops[0]


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen() or is_free:
		return
	_time += delta
	if _target == null:
		_target = get_tree().get_first_node_in_group(&"player")
	velocity.y = minf(velocity.y + gravity * delta, 400.0)
	var gap := INF if _target == null else _target.global_position.x - global_position.x
	velocity.x = 0.0
	if is_bound:
		_struggle(gap)
	elif _tie_left > 0.0:
		_tie_left -= delta
		if _tie_left <= 0.0:
			is_bound = true
			AudioManager.play_at(&"seal_tie", global_position)
	else:
		_run_on(gap)
	move_and_slide()
	if is_bound and is_on_floor():
		bond.tie(global_position)
	if global_position.y > _floor_y + 200.0: # Çukura düşerse yolun ilerisine çıkar
		global_position = Vector2(stops[mini(_stop + 1, stops.size() - 1)], _floor_y)
	if not is_zero_approx(velocity.x):
		sprite.flip_h = velocity.x < 0.0
	elif _target != null:
		sprite.flip_h = gap < 0.0
	sprite.play(&"Run" if absf(velocity.x) > 1.0 else &"Idle")


## Bağlıyken yaklaşana bakar, bağı gerer; ilk görüşte yalvarır.
func _struggle(gap: float) -> void:
	sprite.position.x = sin(_time * 30.0) * 0.8 if fmod(_time, 2.4) < 0.4 else 0.0
	if not _has_pleaded and absf(gap) <= notice_range:
		_has_pleaded = true
		AudioManager.play_at(&"kurt_alert", global_position)
		_say(plea)


func _run_on(gap: float) -> void:
	var goal := stops[_stop + 1]
	if absf(gap) <= wait_range:
		velocity.x = signf(goal - global_position.x) * run_speed
	if is_on_wall() and is_on_floor():
		velocity.y = -jump_speed
	if absf(goal - global_position.x) < 6.0:
		_stop += 1
		if _stop in knot_stops:
			_tie_left = tie_time


func can_be_untied() -> bool:
	return is_bound and not is_free


func show_spirit(active: bool) -> void:
	sprite.self_modulate = Color(0.75, 1.15, 1.5) if active else Color.WHITE # Ruh, kürkün içindekini görür


## Ruh bağı çözdü.
func untie() -> void:
	is_bound = false
	knots += 1
	sprite.position.x = 0.0
	bond.snap()
	AudioManager.play_at(&"seal_untie", global_position)
	GameFeel.spawn_particles(get_parent(), global_position + Vector2(0, -10), 1, Color(0.6, 0.92, 1.0), 14)
	if knots - 1 < freed_lines.size():
		_say(freed_lines[knots - 1])
	if knots >= knot_stops.size():
		_release()


func _release() -> void:
	is_free = true
	GameManager.set_flag(FLAG)
	GameManager.add_kut(reward_kut)
	GameFeel.release_kut(get_parent(), global_position + Vector2(0, -10), reward_kut)
	if den != null:
		den.open()
	SaveManager.save_game()
	sprite.play(&"Idle")
	sprite.self_modulate = Color(0.75, 1.3, 1.8)
	var tween := create_tween().set_parallel()
	tween.tween_property(sprite, "position:y", -70.0, 1.8).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(sprite, "modulate:a", 0.0, 1.8)
	tween.chain().tween_callback(queue_free)


func _say(line: String) -> void:
	var level := owner as Level
	if level != null and not line.is_empty():
		level.hud.show_subtitle(line)
