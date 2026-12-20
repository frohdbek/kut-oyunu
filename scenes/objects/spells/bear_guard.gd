class_name BearGuard
extends SpellEffect
## Aba Töz: alp'in ardında dikilen ayı gölgesi. Koruma sürdükçe (`Boons.is_guarded`) alp'i izler; darbe gelince
## pençesini vuranın üstüne indirir. Üç darbeden ya da sürenin sonunda dağılır.

const FRAMES := preload("res://assets/sprites/ayi_tozu_frames.tres")
const CLAW_REACH := Vector2(84, 60)
const FUR := Color(0.58, 0.41, 0.27)

var _sprite := AnimatedSprite2D.new()
var _charge_marks := 0


func _ready() -> void:
	z_index = -1
	_sprite.sprite_frames = FRAMES
	_sprite.centered = false
	_sprite.offset = Vector2(-50, -92)
	add_child(_sprite)
	_sprite.play(&"Idle")
	_sprite.animation_finished.connect(func() -> void: _sprite.play(&"Idle"))
	_sprite.modulate = Color(shine(Color(0.78, 0.72, 0.74), 0.1), 0.0)
	create_tween().tween_property(_sprite, "modulate:a", 0.8, 0.3)
	add_glow(Color(0.95, 0.55, 0.25, 0.1), 1.4, Vector2(0, -44), 0.25)
	player.boons.guard_struck.connect(_on_guard_struck)
	global_position = player.global_position
	_charge_marks = player.boons.guard_charges


func tick(delta: float) -> void:
	if not player.boons.is_guarded() or player.is_dead():
		_shed(14)
		fade(0.4)
		return
	global_position = global_position.lerp(player.global_position, 1.0 - exp(-18.0 * delta))
	_sprite.scale.x = player.facing
	queue_redraw()


func _on_guard_struck(direction: int) -> void:
	if is_fading:
		return
	_charge_marks = player.boons.guard_charges
	_shed(8)
	_sprite.scale.x = -direction
	_sprite.play(&"Claw")
	AudioManager.play_at(&"kam_ayi_pence", global_position)
	var nearest: Enemy = null
	for enemy in foes():
		var away := enemy.hurtbox.global_position - (player.global_position + Vector2(0, -20))
		if absf(away.x) <= CLAW_REACH.x and absf(away.y) <= CLAW_REACH.y and away.x * -direction > -8.0:
			if nearest == null or absf(away.x) < absf(nearest.global_position.x - player.global_position.x):
				nearest = enemy
	if nearest != null:
		strike(nearest, spell.attack, -direction)


## Saçılan post tüyü.
func _shed(amount: int) -> void:
	for side: int in [-1, 1]:
		GameFeel.spawn_particles(get_parent(), player.global_position + Vector2(side * 6, -34), side, FUR, amount / 2)


## Kalan darbe hakkı: omuz üstünde üç pençe izi.
func _draw() -> void:
	for i in _charge_marks:
		var at := Vector2(-6.0 + i * 6.0, -86)
		draw_line(at, at + Vector2(-2, 6), shine(Color(1.0, 0.76, 0.4, 0.9)), 1.5)
