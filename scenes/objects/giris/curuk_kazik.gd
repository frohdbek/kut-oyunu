class_name CurukKazik
extends StaticBody2D
## Yolu kesen çürük kazık: yalnızca doğru vuruşla kırılır. Hafif vuruş, ağır vuruş ya da havadan vuruş öğretir.

signal broken

enum Kind { LIGHT, HEAVY, AIR }

const ANIMATIONS: Array[StringName] = [&"Light", &"Heavy", &"Air"]

@export var kind := Kind.LIGHT

var is_broken := false

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var hurtbox: Hurtbox = $Hurtbox


func _ready() -> void:
	sprite.play(ANIMATIONS[kind])
	hurtbox.handler = _receive_hit


func _receive_hit(hit: HitInfo) -> Hurtbox.Result:
	if is_broken:
		return Hurtbox.Result.IGNORED
	if not _is_right(hit):
		AudioManager.play_at(&"block_1", global_position + Vector2(0, -30))
		return Hurtbox.Result.BLOCKED
	is_broken = true
	$CollisionShape2D.set_deferred(&"disabled", true)
	hurtbox.set_deferred(&"monitorable", false)
	AudioManager.play_at(&"plank_crack", global_position)
	for i in 3:
		GameFeel.spawn_dust(get_parent(), global_position + Vector2(0, -i * 22.0), 1.0)
	var tween := create_tween().set_parallel()
	tween.tween_property(sprite, "rotation_degrees", hit.direction * 84.0, 0.4).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(sprite, "modulate:a", 0.0, 0.3).set_delay(0.4)
	broken.emit()
	return Hurtbox.Result.GUARD_BROKEN


func _is_right(hit: HitInfo) -> bool:
	match kind:
		Kind.HEAVY:
			return hit.attack.force != AttackData.Force.LIGHT or hit.attack.breaks_guard
		Kind.AIR:
			var player: Player = get_tree().get_first_node_in_group(&"player")
			return player != null and not player.is_on_floor()
	return true
