class_name WolfShadow
extends Node2D
## Böri Çağrısı: Asena'nın gölgesi alp'in yanından ileri atılır, önüne çıkan ilk düşmanı yere serer, dağılır.
## Yere basmaz, duvardan geçmez; kimseyi bulamazsa menzilinin sonunda söner.

@export var speed := 430.0
@export var bite_reach := Vector2(30, 46)

var _attack: AttackData
var _left := 0.0
var _facing := 1
var _power := 1.0
var _is_spent := false

@onready var sprite: AnimatedSprite2D = $Sprite


func setup(player: Player, attack: AttackData, reach: float) -> void:
	_attack = attack
	_left = reach
	_facing = player.facing
	_power = player.hitbox.power


func _ready() -> void:
	sprite.flip_h = _facing < 0
	if sprite.flip_h:
		sprite.offset.x = -sprite.sprite_frames.get_frame_texture(sprite.animation, 0).get_width() - sprite.offset.x
	AudioManager.play_at(&"asena", global_position)


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen() or _is_spent:
		return
	var step := minf(speed * delta, _left)
	_left -= step
	var space := get_world_2d().direct_space_state
	var from := global_position + Vector2(0, -16)
	if not space.intersect_ray(PhysicsRayQueryParameters2D.create(from, from + Vector2(_facing * (step + 14.0), 0), 1)).is_empty():
		_fade()
		return
	global_position.x += step * _facing
	for node in get_tree().get_nodes_in_group(&"enemies") + get_tree().get_nodes_in_group(&"boss_minions"):
		var enemy := node as Enemy
		if enemy == null or enemy.is_dead() or not enemy.visible:
			continue
		var away := enemy.hurtbox.global_position - (global_position + Vector2(0, -20))
		if absf(away.x) <= bite_reach.x and absf(away.y) <= bite_reach.y and _bite(enemy):
			_fade()
			return
	if _left <= 0.0:
		_fade()


func _bite(enemy: Enemy) -> bool:
	var hit := HitInfo.new()
	hit.attack = _attack
	hit.damage = _attack.damage * _power
	hit.direction = _facing
	var result := enemy.hurtbox.receive(hit)
	if result == Hurtbox.Result.IGNORED:
		return false
	GameFeel.play_hit(get_parent(), enemy.hurtbox.global_position, hit, result)
	return true


func _fade() -> void:
	_is_spent = true
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.35)
	tween.tween_callback(queue_free)
