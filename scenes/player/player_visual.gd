class_name PlayerVisual
extends SpriteVisual

@export var invulnerable_tint := Color(1.25, 1.1, 0.75)
@export var charged_tint := Color(1.7, 1.45, 0.9)
@export var unity_color := Color(0.3, 0.72, 1.0) ## Kut bedenle birken alp'in ışıltısı
@export_range(0.0, 1.0) var unity_gain := 0.3 ## Karanlık yerde ışıltının açılma payı; çoğu çizimi örter
@export var unity_time := 0.35 ## Rengin oturma süresi, sn

var unity := 0.0 ## 0 beden, 1 kut haline gelmiş
var cast_pose := &"" ## Yapılan büyünün hareketi (`Cast_<id>`)
var hurt_pose := &"Hurt" ## Savrulmanın kademesi (alp.gd `_jolted`, `_skidding`, `_launched`)
var _must_rise := false ## Yerden kalkış sürüyor; alp kıpırdarsa kesilir
var _shot_pose := "" ## Nişan yönünün saldırı animasyonu; düz atışta boş
var _unity_tween: Tween
var _is_reversed := false


## Her büyünün kendi hareketi vardır; çizimi olmayan sayfa ortak davul hareketini oynatır.
func play(animation: StringName) -> void:
	_is_reversed = false
	if animation == &"Hurt" and sprite.sprite_frames.has_animation(hurt_pose):
		super(hurt_pose)
		_must_rise = hurt_pose == &"Hurt_launch"
		return
	if _must_rise and animation == &"Idle":
		_must_rise = false
		super(&"Rise")
		await sprite.animation_finished
		if sprite.animation == &"Rise":
			super.play(&"Idle")
		return
	_must_rise = false
	super(cast_pose if animation == &"Cast" and sprite.sprite_frames.has_animation(cast_pose) else animation)


## Ruhun ilk çıkışı: beden savrulur, çöker, gözünün kanını siler; bitince olağan diz çöküşünde kalır.
func play_rift() -> void:
	if not sprite.sprite_frames.has_animation(&"Kopus"):
		return
	play(&"Kopus")
	await sprite.animation_finished
	if sprite.animation == &"Kopus":
		play(&"Spirit")
		sprite.frame = sprite.sprite_frames.get_frame_count(&"Spirit") - 1


## Davulun sonraki vuruşu: hareket baştan değil, tokmağın kalktığı kareden başlar.
func replay_cast(from_frame: int) -> void:
	play(&"Cast")
	sprite.set_frame_and_progress(from_frame, 0.0)


## Geri takla: aynı hareket sondan başa oynar.
func play_reversed() -> void:
	_is_reversed = true
	sprite.play(&"Roll", -1.0, true)


func set_motion(forward_speed: float) -> void:
	if not _is_reversed:
		super(forward_speed)


func set_unity(active: bool) -> void:
	if _unity_tween != null:
		_unity_tween.kill()
	_unity_tween = create_tween()
	_unity_tween.tween_property(self, "unity", 1.0 if active else 0.0, unity_time)


## Yayın yönü: alp.gd'den türeyen yay sayfasında her yönün kendi duruşu vardır (alp_yay.gd, AIMS).
func set_aim(angle: float, is_riding: bool, in_air: bool) -> void:
	_shot_pose = ""
	if not is_zero_approx(angle):
		var way := "fall" if angle < 0.0 else ("up" if angle > 1.2 else "rise")
		_shot_pose = ("ride_" if is_riding else "air_" if in_air else "") + "aim_" + way


func attack_animation(attack: AttackData) -> String:
	return super(attack) if attack.projectile == null or _shot_pose.is_empty() else _shot_pose


func _update_paint() -> void:
	super()
	_paint.set_shader_parameter(&"kut", unity)
	_paint.set_shader_parameter(&"scar", Tutanlar.scar())
	if unity > 0.0:
		_paint.set_shader_parameter(&"kut_color", unity_color)
		_paint.set_shader_parameter(&"gain", Vector3.ONE.lerp(GameFeel.ambient_gain(), unity_gain))


func set_status(invulnerable: bool, charge: float) -> void:
	tint = invulnerable_tint if invulnerable else Color.WHITE.lerp(charged_tint, charge)
