class_name Projectile
extends Area2D
## Ok gibi düz giden mermi. Takla atan hedefin içinden geçer, blok ve parry ile durur.

const ENEMY_LAYER := 16 ## Düşman Hurtbox'larının katmanı

@export var speed := 210.0
@export var lifetime := 3.0
@export var stuck_time := 0.0 ## Zemine ya da duvara saplı kaldığı süre, sn; 0 ise değince kaybolur
@export var trail := 0.0 ## Ardındaki izin en uzun boyu, px
@export var trail_color := Color(0.86, 0.92, 1.0, 0.85)

var attack: AttackData
var power := 1.0 ## Atanın hasar çarpanı (oyuncunun oku: Güç, kademe, şarj, at hızı)

var _velocity := Vector2.ZERO
var _stuck_left := 0.0
var _flown := 0.0 ## Gidilen yol: iz yaydan çıktıkça uzar


func _ready() -> void:
	add_to_group(&"projectiles")


func launch(new_attack: AttackData, direction: Vector2) -> void:
	attack = new_attack
	_velocity = direction.normalized() * speed
	rotation = _velocity.angle()


func _physics_process(delta: float) -> void:
	if _stuck_left > 0.0:
		_stuck_left -= delta
		modulate.a = clampf(_stuck_left * 2.5, 0.0, 1.0)
		if _stuck_left <= 0.0:
			queue_free()
		return
	if GameFeel.is_frozen():
		return
	if stuck_time > 0.0 and has_overlapping_bodies():
		_stick()
		return
	lifetime -= delta
	if lifetime <= 0.0 or has_overlapping_bodies():
		queue_free()
		return
	for area in get_overlapping_areas():
		if area is Hurtbox and _try_hit(area):
			queue_free()
			return
	position += _velocity * delta
	if trail > 0.0 and _flown < trail:
		_flown += _velocity.length() * delta
		queue_redraw()


## Havayı yaran iz: okun ucunda parlak, geriye doğru incelip söner.
func _draw() -> void:
	if trail <= 0.0 or _stuck_left > 0.0:
		return
	var reach := minf(_flown, trail)
	var clear := Color(trail_color, 0.0)
	var shade := Color(0.05, 0.06, 0.12, trail_color.a * 0.45) # Aydınlık gökte de seçilsin
	draw_polygon(PackedVector2Array([Vector2(2, -2.6), Vector2(2, 2.6), Vector2(-reach * 0.8, 0.0)]),
			PackedColorArray([shade, shade, Color(shade, 0.0)]))
	draw_polygon(PackedVector2Array([Vector2(4, -1.4), Vector2(4, 1.4), Vector2(-reach, 0.0)]),
			PackedColorArray([Color(trail_color, trail_color.a * 0.55), Color(trail_color, trail_color.a * 0.55), clear]))
	for side: float in [-2.5, 2.5]: # Tüylerin iki yanından sıyrılan hava
		draw_polyline_colors(PackedVector2Array([Vector2(-10, side), Vector2(-10 - reach * 0.55, side * 0.4)]),
				PackedColorArray([Color(trail_color, trail_color.a * 0.5), clear]), 1.0)


func _stick() -> void:
	_stuck_left = stuck_time
	remove_from_group(&"projectiles")
	set_deferred(&"monitoring", false)
	queue_redraw()
	GameFeel.puff(get_parent(), global_position, -1 if _velocity.x > 0.0 else 1, 2, 0.5)
	AudioManager.play_at(&"arrow_stick", global_position)


## Yel oku geri savurur: artık alp'in oku gibi düşmana değer.
func turn_back(side: int) -> void:
	if collision_mask & ENEMY_LAYER:
		return
	collision_mask = (collision_mask & 1) | ENEMY_LAYER
	_velocity = Vector2(side * maxf(absf(_velocity.x), speed), minf(_velocity.y, 0.0) * 0.4)
	rotation = _velocity.angle()
	lifetime = maxf(lifetime, 1.5)


func _hit_direction(hurtbox: Hurtbox) -> int:
	if absf(_velocity.x) < 1.0: # Dümdüz yukarı atılan ok
		return 1 if hurtbox.global_position.x >= global_position.x else -1
	return 1 if _velocity.x > 0.0 else -1


func _try_hit(hurtbox: Hurtbox) -> bool:
	var hit := HitInfo.new()
	hit.attack = attack
	hit.damage = attack.damage * power
	hit.direction = _hit_direction(hurtbox)
	var result := hurtbox.receive(hit)
	if result == Hurtbox.Result.IGNORED:
		return false
	GameFeel.play_hit(get_parent(), global_position, hit, result)
	return true
