class_name SariAlbasti
extends Boss
## Sarı Albastı (İnan s. 169): sarışın kız kılığında pençeler, teke kılığında koşar. Oba'nın mezar odasının mini boss'u.
## Tekeyken postu kılıcın çoğunu tutar; ruh postunu koparınca ya da duvara toslayınca kılığı düşer, diz çöker.
## Canı azalınca bir kez diz çöküp söz verir. Sözü hiledir: kalkar kalkmaz koşar.

var is_goat := false
var is_enraged := false
var has_pleaded := false
var moves_left := 0

var _hinted := false
var _girl_frames: SpriteFrames
var _girl_offset := Vector2.ZERO


func _ready() -> void:
	var sprite: AnimatedSprite2D = $Visual/Sprite
	_girl_frames = sprite.sprite_frames
	_girl_offset = sprite.offset
	super()


func form() -> int:
	return 2 if is_enraged else 1


func form_count() -> int:
	return 2


func boss_stats() -> SariAlbastiStats:
	return stats as SariAlbastiStats


func think_time() -> float:
	var limits := boss_stats().think_time
	return randf_range(limits.x, limits.y) * (boss_stats().rage_think_scale if is_enraged else 1.0)


func next_move(is_close: bool, last: StringName) -> StringName:
	var own := boss_stats()
	if moves_left <= 0:
		return &"Shift"
	if is_goat:
		return pick_move(own.goat_close if is_close else own.goat_far, last if last == &"Hoof" else &"")
	return pick_move(own.girl_close if is_close else own.girl_far, last if last == &"Teleport" else &"")


func take_shape(goat: bool) -> void:
	is_goat = goat
	moves_left = boss_stats().goat_moves if goat else boss_stats().girl_moves
	visual.sprite.offset = boss_stats().goat_offset if goat else _girl_offset
	visual.set_frames(boss_stats().goat_frames if goat else _girl_frames)


## Kılığı düşer: posttan çıkar, diz çöker.
func unmask(duration: float) -> void:
	hitbox.cancel()
	take_shape(false)
	velocity.x = 0.0
	stun_time = duration
	state_machine.transition_to(&"Stunned")
	GameFeel.burst(arena, hurtbox.global_position, Color(0.95, 0.75, 0.35))


func can_be_ripped() -> bool:
	return is_goat and not is_intangible and state_machine.current.name != &"Plea" and super()


func rip_kut(_duration: float) -> void:
	unmask(boss_stats().rip_stun)
	is_ripped = true # Bitirici vuruşa açık
	visual.tint = visual.ripped_tint
	visual.flash()
	AudioManager.play_at(&"albasti_scream", global_position)


func blocks_body() -> bool:
	return super() and not is_intangible


## Hedefin ardında, arenanın içinde bir yer.
func step_behind_target() -> void:
	var offset := -target.facing * boss_stats().teleport_distance
	var x := target.global_position.x + offset
	if not is_equal_approx(arena.clamp_x(x, boss_stats().wall_margin), x):
		x = target.global_position.x - offset
	global_position = Vector2(arena.clamp_x(x, boss_stats().wall_margin), _spawn_position.y)
	facing = 1 if target.global_position.x > x else -1


func reset() -> void:
	super()
	if arena == null or arena.is_defeated():
		return
	is_enraged = false
	has_pleaded = false
	_hinted = false
	take_shape(false)


func _receive_hit(hit: HitInfo) -> Hurtbox.Result:
	if state_machine.current.name == &"Plea": # Yalvarırken vuruş saçının üstünden kayar
		visual.pulse(boss_stats().plea_glow, 0.5)
		AudioManager.play_at(&"klon_vanish", global_position)
		return Hurtbox.Result.IGNORED
	if is_goat and not is_intangible and not is_dead():
		hit.damage *= boss_stats().pelt_ratio
		if not _hinted:
			_hinted = true
			(arena.owner as Level).hud.show_subtitle(boss_stats().pelt_hint)
	var result := super(hit)
	if is_dead() or result != Hurtbox.Result.HIT:
		return result
	is_enraged = health.current <= health.max_health * boss_stats().rage_ratio
	if not has_pleaded and health.current <= health.max_health * boss_stats().plea_ratio and state_machine.current.name != &"Stunned":
		has_pleaded = true
		take_shape(false)
		state_machine.transition_to(&"Plea")
	return result
