class_name SpriteVisual
extends CharacterVisual
## Karakteri SpriteFrames ile çizer. Animasyon adları:
## - Durum adı: "Idle", "Hurt"... Hareket ederken varsa "<Durum>_move" kullanılır.
## - Saldırı: AttackData.animation + "_windup", "_active", "_recovery". Kare, fazın ilerlemesinden
##   seçilir; saldırı süreleri değişince animasyon kendiliğinden uyar.

const MOVE_THRESHOLD := 5.0
const PHASE_SUFFIXES: Dictionary[Hitbox.Phase, String] = {
	Hitbox.Phase.WINDUP: "_windup",
	Hitbox.Phase.ACTIVE: "_active",
	Hitbox.Phase.RECOVERY: "_recovery",
}

var _state := &""
var _is_attacking := false
var _forward_speed := 0.0

@onready var sprite: AnimatedSprite2D = $Sprite


func _process(delta: float) -> void:
	super(delta)
	sprite.speed_scale = 0.0 if GameFeel.is_frozen() else 1.0


func play(animation: StringName) -> void:
	super(animation)
	_state = animation
	_is_attacking = false
	_play_state()
	sprite.set_frame_and_progress(0, 0.0)


func set_motion(forward_speed: float) -> void:
	_forward_speed = forward_speed
	if not _is_attacking:
		_play_state()


func show_attack(hitbox: Hitbox) -> void:
	super(hitbox)
	_is_attacking = hitbox.phase != Hitbox.Phase.IDLE
	if not _is_attacking:
		return
	var animation := StringName(hitbox.attack.animation + PHASE_SUFFIXES[hitbox.phase])
	var count := sprite.sprite_frames.get_frame_count(animation)
	sprite.pause()
	sprite.animation = animation
	sprite.frame = mini(int(hitbox.progress() * count), count - 1)


func _play_state() -> void:
	var animation := _state
	var direction := 1.0
	var moving := StringName(_state + "_move")
	if absf(_forward_speed) > MOVE_THRESHOLD and sprite.sprite_frames.has_animation(moving):
		animation = moving
		direction = signf(_forward_speed)
	# Saldırı durumlarının kendi animasyonu yoktur; kareyi show_attack seçer.
	if not sprite.sprite_frames.has_animation(animation):
		return
	if sprite.animation != animation or (not sprite.is_playing() and sprite.sprite_frames.get_animation_loop(animation)) \
			or sprite.get_playing_speed() * direction < 0.0:
		sprite.play(animation, direction)
