class_name SpriteVisual
extends CharacterVisual
## Karakteri SpriteFrames ile çizer. Animasyon adları:
## - Durum adı: "Idle", "Hurt"... Hareket ederken varsa "<Durum>_move" kullanılır.
## - Saldırı: AttackData.animation + "_windup", "_active", "_recovery". Kare, fazın ilerlemesinden
##   seçilir; saldırı süreleri değişince animasyon kendiliğinden uyar.

const SHADER := preload("res://scripts/components/character.gdshader")
const MOVE_THRESHOLD := 5.0
const PHASE_SUFFIXES: Dictionary[Hitbox.Phase, String] = {
	Hitbox.Phase.WINDUP: "_windup",
	Hitbox.Phase.ACTIVE: "_active",
	Hitbox.Phase.RECOVERY: "_recovery",
}

## Döngüler rastgele kareden başlar ki yan yana düşmanlar aynı adımı atmasın.
@export var random_phase := false

## Çizimin dışındaki ince kenar; zeminle aynı renkteki yaratığı ayırır. Saydamsa çizilmez.
@export var outline := Color(0.6, 0.8, 0.95, 0.0)
@export_range(0.0, 1.0) var outline_alert := 0.95 ## Saldırıya hazırlanırken ya da `is_alert` iken kenarın saydamlığı

## Doluyken saldırı fazı yerine bu animasyon oynar (saldırının havadaki bölümü gibi).
var held_pose := &""

var _state := &""
var _is_attacking := false
var _forward_speed := 0.0

var _has_rim := false
var _framed: SpriteFrames ## Tam karesi boyaya verilen çizim
var _framed_at := Vector2.INF
var _grain_of := &""

var _paint := ShaderMaterial.new()

@onready var sprite: AnimatedSprite2D = $Sprite


func _ready() -> void:
	super()
	_paint.shader = SHADER
	_paint.set_shader_parameter(&"dissolve_color", dissolve_color)
	sprite.material = _paint


func _process(delta: float) -> void:
	super(delta)
	sprite.speed_scale = 0.0 if GameFeel.is_frozen() else 1.0
	# Ayak noktası sprite'ın başlangıcıdır; ezilen ve eğilen gövde yerden kopmaz.
	sprite.scale = Vector2(1.0 + _squash, 1.0 - _squash)
	sprite.skew = _lean
	_update_paint()


func play(animation: StringName) -> void:
	super(animation)
	_state = animation
	_is_attacking = false
	_play_state(true)


## Aynı animasyon adlarını taşıyan başka bir çizime geçer (silah değişince).
func set_frames(frames: SpriteFrames) -> void:
	if frames != sprite.sprite_frames:
		sprite.sprite_frames = frames
		_play_state(true)


func set_motion(forward_speed: float) -> void:
	_forward_speed = forward_speed
	if not _is_attacking:
		_play_state()


func show_attack(hitbox: Hitbox) -> void:
	super(hitbox)
	_is_attacking = hitbox.phase != Hitbox.Phase.IDLE
	if not _is_attacking:
		return
	if held_pose != &"":
		if sprite.animation != held_pose or not sprite.is_playing():
			sprite.play(held_pose)
		return
	var animation := StringName(attack_animation(hitbox.attack) + PHASE_SUFFIXES[hitbox.phase])
	var count := sprite.sprite_frames.get_frame_count(animation)
	sprite.pause()
	sprite.animation = animation
	var progress := hitbox.progress()
	# İsabet eden silah hit-stop'ta hedefin içinden geçmiş durur, havada asılı kalmaz.
	if hitbox.phase == Hitbox.Phase.ACTIVE and hitbox.has_connected():
		progress = 1.0
	sprite.frame = mini(int(progress * count), count - 1)


## Saldırının animasyon adı; yön seçen silahta değişir (PlayerVisual).
func attack_animation(attack: AttackData) -> String:
	return attack.animation


func _update_paint() -> void:
	_fit_frame()
	var flash_color := flash_paint()
	var edge := edge_paint()
	_paint.set_shader_parameter(&"body", body_paint())
	_paint.set_shader_parameter(&"flash", flash_color)
	_paint.set_shader_parameter(&"edge", edge)
	_paint.set_shader_parameter(&"dissolve", dissolve)
	if dissolve > 0.0 and sprite.animation != _grain_of:
		_grain_of = sprite.animation
		_paint.set_shader_parameter(&"grain_from", grain_start())
	var rim := outline
	if rim.a > 0.0 or _has_rim: # Sönen kenar son bir kez daha yazılır
		_has_rim = rim.a > 0.0
		rim.a = lerpf(rim.a, outline_alert, 1.0 if is_alert else minf(_telegraph * 3.0, 1.0)) * visibility
		_paint.set_shader_parameter(&"outline", rim)
	if rim.a > 0.0 or flash_color.a > 0.0 or edge.a > 0.0 or dissolve > 0.0:
		_paint.set_shader_parameter(&"gain", GameFeel.ambient_gain())


## Kareler dört yandan kırpılıdır; gölge, kenar ve dağılma tam kareye bakar.
func _fit_frame() -> void:
	var frames := sprite.sprite_frames
	if frames == null or (frames == _framed and sprite.offset == _framed_at):
		return
	_framed = frames
	_framed_at = sprite.offset
	var size := frames.get_frame_texture(sprite.animation, 0).get_size()
	var corner := sprite.offset - (size * 0.5 if sprite.centered else Vector2.ZERO)
	_paint.set_shader_parameter(&"frame", Vector4(corner.x, corner.y, size.x, size.y))


## Dağılma deseninin ilk sütunu: animasyonun bütün karelerinin kırpılmış sol kıyısı.
func grain_start() -> float:
	var left := INF
	for i in sprite.sprite_frames.get_frame_count(sprite.animation):
		var frame := sprite.sprite_frames.get_frame_texture(sprite.animation, i) as AtlasTexture
		left = minf(left, frame.margin.position.x if frame != null else 0.0)
	return left if left != INF else 0.0


func _play_state(restart := false) -> void:
	var frames := sprite.sprite_frames
	var animation := _state
	var direction := 1.0
	var moving := StringName(_state + "_move")
	if absf(_forward_speed) > MOVE_THRESHOLD and frames.has_animation(moving):
		animation = moving
		direction = signf(_forward_speed)
	# Saldırı durumlarının kendi animasyonu yoktur; kareyi show_attack seçer.
	if not frames.has_animation(animation):
		return
	var loops := frames.get_animation_loop(animation)
	if not restart and sprite.animation == animation:
		var is_finished := not loops and not sprite.is_playing()
		var same_direction := sprite.get_playing_speed() * direction >= 0.0
		if is_finished or (sprite.is_playing() and same_direction):
			return
	sprite.play(animation, direction)
	if random_phase and loops:
		sprite.set_frame_and_progress(randi() % frames.get_frame_count(animation), randf())
	elif restart:
		sprite.set_frame_and_progress(0, 0.0)
