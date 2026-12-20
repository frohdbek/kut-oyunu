class_name WolfShadow
extends SpellEffect
## Böri Çağrısı: Asena'nın gölgesi. Bir süre alp'in yanında kalır, en yakın düşmana üç kez atılır; sonuncusu
## yere serer. Ruhtur: yere basar ama duvar yolunu kesmez. Düşman yokken alp'in yanında bekler.

enum Mode { FOLLOW, RUN, CROUCH, LEAP, BACK }

const FRAMES := preload("res://assets/sprites/kara_kurt_frames.tres")
const SKY := Color(0.55, 0.85, 1.0)
const BITE_GAP := 46.0 ## Bu uzaklıktan atılır, px

@export var run_speed := 330.0
@export var leap_time := 0.2
@export var crouch_time := 0.16
@export var back_time := 0.34

var bites := 0

var _mode := Mode.FOLLOW
var _mode_left := 0.0
var _facing := 1
var _prey: Enemy
var _leap_from := Vector2.ZERO
var _step_left := 0.0
var _prints: Array[Vector3] = [] ## Ayak izi: x, y, doğduğu an
var _sprite := AnimatedSprite2D.new()


func _ready() -> void:
	z_index = 2
	_facing = player.facing
	_sprite.sprite_frames = FRAMES
	_sprite.centered = false
	_sprite.speed_scale = 1.4
	add_child(_sprite)
	_sprite.modulate = Color(shine(Color(1.5, 3.1, 4.6), 0.12), 0.0)
	create_tween().tween_property(_sprite, "modulate:a", 0.85, 0.3)
	add_glow(Color(0.42, 0.72, 1.0, 0.2), 1.5, Vector2(0, -18), 0.4)
	_show(&"Idle")


func tick(delta: float) -> void:
	_mode_left -= delta
	if age >= spell.duration and _mode != Mode.LEAP:
		fade(0.5)
		return
	match _mode:
		Mode.FOLLOW, Mode.RUN:
			_prey = _nearest()
			if _prey == null:
				_mode = Mode.FOLLOW
				_run_to(player.global_position + Vector2(-player.facing * 26, 0), delta, 6.0)
			else:
				_mode = Mode.RUN
				_run_to(_prey.global_position, delta, BITE_GAP)
				if absf(_prey.global_position.x - global_position.x) <= BITE_GAP + 2.0:
					_enter(Mode.CROUCH, crouch_time, &"leap_windup")
					AudioManager.play_at(&"kurt_windup", global_position)
		Mode.CROUCH:
			if _mode_left <= 0.0:
				_leap_from = global_position
				_enter(Mode.LEAP, leap_time, &"leap_active")
		Mode.LEAP:
			_leap()
		Mode.BACK:
			if _mode_left <= 0.0:
				if bites >= spell.beats:
					fade(0.5)
				else:
					_mode = Mode.FOLLOW
	queue_redraw()


func _leap() -> void:
	if not is_instance_valid(_prey) or _prey.is_dead():
		_enter(Mode.BACK, 0.1, &"leap_recovery")
		return
	var t := clampf(1.0 - _mode_left / leap_time, 0.0, 1.0)
	global_position = _leap_from.lerp(_prey.global_position, t) - Vector2(0, sin(t * PI) * 16.0)
	if t < 1.0:
		return
	bites += 1
	strike(_prey, spell.attack if bites >= spell.beats else spell.follow_attacks[0], _facing)
	global_position.y = _prey.global_position.y
	_enter(Mode.BACK, back_time, &"leap_recovery")


func _nearest() -> Enemy:
	var best: Enemy = null
	for enemy in foes():
		var away := enemy.global_position - player.global_position
		if absf(away.x) > spell.radius or absf(away.y) > 56.0:
			continue
		if best == null or absf(enemy.global_position.x - global_position.x) < absf(best.global_position.x - global_position.x):
			best = enemy
	return best


func _run_to(to: Vector2, delta: float, gap: float) -> void:
	var away := to.x - global_position.x
	global_position.y = move_toward(global_position.y, to.y, 260.0 * delta)
	if absf(away) <= gap:
		_facing = signi(int(signf(away))) if _mode == Mode.RUN and absf(away) > 2.0 else player.facing
		_show(&"Idle")
		return
	_facing = 1 if away > 0.0 else -1
	global_position.x += _facing * minf(run_speed * delta, absf(away) - gap + 1.0)
	_show(&"Chase_move")
	_step_left -= delta
	if _step_left <= 0.0 and not is_calm():
		_step_left = 0.07
		_prints.append(Vector3(global_position.x, global_position.y, age))


func _enter(mode: Mode, duration: float, animation: StringName) -> void:
	_mode = mode
	_mode_left = duration
	if is_instance_valid(_prey) and absf(_prey.global_position.x - global_position.x) > 2.0:
		_facing = 1 if _prey.global_position.x > global_position.x else -1
	_show(animation)


func _show(animation: StringName) -> void:
	if _sprite.animation != animation:
		_sprite.play(animation)
	_sprite.offset = Vector2(-48, -76)
	_sprite.scale.x = _facing


## Ardında kalan, ay ışığı gibi solan pati izleri.
func _draw() -> void:
	for track in _prints:
		var left := 1.0 - (age - track.z) / 0.9
		if left > 0.0:
			var at := (Vector2(track.x, track.y) - global_position).round()
			draw_rect(Rect2(at + Vector2(-3, -2), Vector2(4, 2)), shine(Color(SKY, left * 0.8)))
			draw_rect(Rect2(at + Vector2(1, -3), Vector2(2, 1)), shine(Color(SKY, left * 0.8)))
