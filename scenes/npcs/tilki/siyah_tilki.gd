class_name SiyahTilki
extends CharacterBody2D
## Siyah Tilki: Irle Han'ın kızının kılığı. Kurgan Yazısı'nda gece görünür; yaklaşanı görünce bir sonraki
## durağa (`stops`) kaçar. Yaya kılıç ona işlemez; atlı vuruş yakalar: tilki kaybolup ileride belirir.
## Üç kez yakalanınca kaçmaz: ödül verir ve kayda geçer (`tilki:kurgan`).

const FLAG := "tilki:kurgan"

@export var stops: PackedFloat32Array = [] ## Durakların x konumları (soldan sağa)
@export var catches_needed := 3
@export var notice_range := 240.0
@export var wait_range := 520.0 ## Kovalayan bu kadar geride kalınca bekler
@export var flee_speed := 190.0 ## Dörtnaldan yavaş, yürüyüşten hızlı
@export var jump_speed := 260.0
@export var gravity := 900.0
@export var reward_kut := 800
@export var den: Node2D ## Üçüncü yakalanışta açılan in (`open`, kalıcı)
@export_multiline var caught_lines: PackedStringArray = []

var catches := 0
var is_fleeing := false

var _stop := 0
var _target: Player
var _floor_y := 0.0
var _fade: Tween

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var hurtbox: Hurtbox = $Hurtbox


func _ready() -> void:
	if GameManager.has_flag(FLAG):
		if den != null:
			den.open.call_deferred(true)
		queue_free()
		return
	hurtbox.handler = _receive_hit
	_floor_y = global_position.y - 40.0
	if not stops.is_empty():
		global_position.x = stops[0]


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	if _target == null:
		_target = get_tree().get_first_node_in_group(&"player")
	velocity.y = minf(velocity.y + gravity * delta, 400.0)
	var gap := INF if _target == null else _target.global_position.x - global_position.x
	if not is_fleeing:
		velocity.x = 0.0
		if absf(gap) <= notice_range and _stop < stops.size() - 1:
			is_fleeing = true
			AudioManager.play_at(&"kurt_alert", global_position)
	else:
		var goal := stops[_stop + 1]
		var direction := signf(goal - global_position.x)
		velocity.x = direction * flee_speed
		if absf(gap) > wait_range:
			velocity.x = 0.0 # Geride kalanı bekler, bakar
		if is_on_wall() and is_on_floor():
			velocity.y = -jump_speed
		if absf(goal - global_position.x) < 6.0:
			_stop += 1
			is_fleeing = false
	move_and_slide()
	if global_position.y > _floor_y + 200.0: # Kendi çukuruna düşmez
		global_position = Vector2(stops[mini(_stop + 1, stops.size() - 1)], _floor_y)
	if not is_zero_approx(velocity.x):
		sprite.flip_h = velocity.x < 0.0
	elif _target != null:
		sprite.flip_h = gap < 0.0
	sprite.play(&"Run" if absf(velocity.x) > 1.0 else &"Idle")


## Yalnızca atlı vuruş yakalar.
func _receive_hit(_hit: HitInfo) -> Hurtbox.Result:
	if _target == null or _target.horse == null or not visible:
		return Hurtbox.Result.IGNORED
	catch()
	return Hurtbox.Result.HIT


func catch() -> void:
	catches += 1
	AudioManager.play_at(&"klon_vanish", global_position)
	_say(catches - 1)
	if catches >= catches_needed:
		GameManager.set_flag(FLAG)
		GameManager.add_kut(reward_kut)
		if den != null:
			den.open()
		SaveManager.save_game()
		_vanish(true)
		return
	_vanish(false)


func _vanish(for_good: bool) -> void:
	hurtbox.set_deferred(&"monitorable", false)
	set_physics_process(false)
	if _fade != null:
		_fade.kill()
	_fade = create_tween()
	_fade.tween_property(sprite, "modulate:a", 0.0, 0.35)
	if for_good:
		_fade.tween_callback(queue_free)
		return
	# İleride, kovalayandan uzak bir durakta belirir
	_stop = mini(_stop + 2, stops.size() - 1)
	is_fleeing = false
	_fade.tween_callback(func() -> void:
		global_position = Vector2(stops[_stop], global_position.y - 40.0)
		hide())
	_fade.tween_interval(0.6)
	_fade.tween_callback(func() -> void:
		show()
		set_physics_process(true)
		hurtbox.monitorable = true)
	_fade.tween_property(sprite, "modulate:a", 1.0, 0.4)


func _say(index: int) -> void:
	if index < 0 or index >= caught_lines.size():
		return
	var level := owner as Level
	if level != null:
		level.hud.show_subtitle(caught_lines[index])
