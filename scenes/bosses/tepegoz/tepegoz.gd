class_name Tepegoz
extends Boss
## Peri anasının yüzüğü derisini kılıca kapatır; yalnızca tepesindeki tek gözü yaralanır.
## Göz yüksektedir: dev eğilince (yumruk, yakalama, sersemleme) ya da fırlattığı kayanın üstünden erişilir.
## Göz ruhu da görür: önündeki ruhu kapar, Tin'ini emer. Bakmıyorken ruh yüzüğü koparırsa deri bir süre açılır.
## Bacaklarının arasına gireni çiğner, uzaktakinin üstüne sıçrar, yakaladığını avucunda ısırır (OT-23).
## Göz yarı yaralanınca gölcüğe gidip gözünü yıkar; ocaktaki kızgın şişle kör edilir (faz 2).
## Kör dev sese saldırır. Canı azalınca diz çöker; kayadaki kınsız kılıç ruha geçer ve başını o keser (KinsizKilic).

## Ses çıkaran oyuncu durumları. Yürümek, durmak ve ruh sessizdir.
const NOISY_STATES: Array[StringName] = [
	&"Sprint", &"Roll", &"LightAttack", &"HeavyAttack", &"AirAttack", &"SpecialAttack", &"Execute", &"Heal",
]
## Gözün yere eğildiği, ruhu göremediği durumlar.
const BLIND_SPOTS: Array[StringName] = [&"Idle", &"Rise", &"Stunned", &"Reel", &"Wash", &"PhaseShift", &"Spent", &"Eat", &"Dead"]

signal blinded
signal spent

var phase := 1
var skin_open_left := 0.0 ## Yüzük koparılınca deri bu kadar süre açık
var heard_at := Vector2.ZERO
var heard_left := 0.0

var _ring_return_left := 0.0
var _snatch_cooldown_left := 0.0
var _noise_cooldown_left := 0.0
var _guard_left := 0.0
var _guard_attack: AttackData
var _combo: Array[AttackData] = []
var _sighted_frames: SpriteFrames

@onready var eye: Hurtbox = $Eye
@onready var ring: TepegozRing = $Ring
@onready var leap_marker: Node2D = $LeapMarker


func _ready() -> void:
	_sighted_frames = ($Visual/Sprite as AnimatedSprite2D).sprite_frames
	eye.handler = _receive_eye_hit
	super()


func _physics_process(delta: float) -> void:
	super(delta)
	if GameFeel.is_frozen():
		return
	_guard_left -= delta
	_snatch_cooldown_left -= delta
	_noise_cooldown_left -= delta
	heard_left -= delta
	if skin_open_left > 0.0:
		skin_open_left -= delta
		if skin_open_left <= 0.0:
			_ring_return_left = boss_stats().ring_return_time
			visual.tint = Color.WHITE
			AudioManager.play_at(&"seal_tie", ring.global_position)
	else:
		_ring_return_left -= delta
	_follow_eye()
	if phase == 2:
		_listen()


func boss_stats() -> TepegozStats:
	return stats as TepegozStats


func state() -> StringName:
	return state_machine.current.name


func wake() -> void:
	AudioManager.play_at(stats.alert_sound, global_position)
	state_machine.transition_to(&"Rise")
	if arena is TepegozArena:
		(arena as TepegozArena).open_sword(1)


func think_time() -> float:
	var limits := boss_stats().think_time if phase == 1 else boss_stats().phase_two_think_time
	return randf_range(limits.x, limits.y)


func is_blind() -> bool:
	return phase == 2


func is_skin_open() -> bool:
	return skin_open_left > 0.0


## Saldırı durumuna girmeden önce yapacağı vuruşu seçer.
func choose_attack(move: StringName) -> void:
	var stats_ := boss_stats()
	var furious := phase == 2
	match move:
		&"swipe":
			_combo = [stats_.swipe_attack, stats_.back_attack]
			if furious:
				_combo.append(stats_.slam_attack)
		&"stomp":
			_combo = [stats_.stomp_attack]
			if furious:
				_combo.append(stats_.stomp_attack)
		&"slam":
			_combo = [stats_.slam_attack]
		&"grab":
			_combo = [stats_.grab_attack]
		&"throw":
			_combo = [stats_.throw_attack]


## Alp bacaklarının arasında mı? Orası güvenli değildir: dev çiğner, kör dev de bedenine değeni duyar.
func is_underfoot() -> bool:
	return target != null and not target.is_dead() and absf(target.global_position.x - global_position.x) <= boss_stats().underfoot \
			and target.global_position.y > global_position.y - 70.0


## Avucundakini tuttuğu yer: ağzının önü.
func mouth() -> Vector2:
	return eye.global_position + Vector2(facing * 6.0, 34.0)


func _on_hit_resolved(result: Hurtbox.Result) -> void:
	super(result)
	if result != Hurtbox.Result.HIT or hitbox.attack != boss_stats().grab_attack or target == null:
		return
	if target.is_dead() or target.horse != null or target.swallowed_by != null:
		return
	state_machine.transition_to(&"Eat")


func current_combo() -> Array[AttackData]:
	return _combo if not _combo.is_empty() else stats.combo


## Kör dev oyuncuya değil son duyduğu yere döner.
func face_target() -> void:
	if not is_blind():
		super()
		return
	if heard_left > 0.0 and absf(heard_at.x - global_position.x) > 4.0:
		facing = 1 if heard_at.x > global_position.x else -1


## Göz bu noktayı görüyor mu? Kör, eğik ya da arkası dönükken görmez.
func sees(point: Vector2) -> bool:
	if is_blind() or state() in BLIND_SPOTS:
		return false
	# Göz öne ve yukarı bakar: gözün gerisinde ve altında kalan görülmez.
	var offset := point - eye.global_position
	return offset.x * facing > 8.0 and offset.length() <= boss_stats().sight_range


## Dışarıdaki ruh gözün önündeyse kapmaya gelir.
func wants_snatch() -> bool:
	if _snatch_cooldown_left > 0.0 or target == null or target.state_machine.current.name != &"Spirit":
		return false
	return sees(target.spirit.global_position)


func start_snatch_cooldown() -> void:
	_snatch_cooldown_left = boss_stats().snatch_cooldown


## Eli ruha yetişirse Tin'ini emer, ruhu bedenine geri savurur.
func try_snatch() -> bool:
	var spirit := target.spirit
	var hand := eye.global_position + Vector2(facing * 20.0, 4.0)
	if target.state_machine.current.name != &"Spirit" or spirit.global_position.distance_to(hand) > boss_stats().snatch_reach:
		return false
	target.tin.drain(boss_stats().snatch_tin)
	target.state_machine.current.recall()
	GameFeel.hit_stop(8)
	GameFeel.shake(5.0)
	GameFeel.spawn_particles(get_parent(), spirit.global_position, facing, spirit.target_color, 18)
	AudioManager.play_at(&"tepegoz_snatch", spirit.global_position)
	return true


func can_lose_ring() -> bool:
	if is_dead() or is_intangible or is_skin_open() or _ring_return_left > 0.0:
		return false
	if state() in [&"Idle", &"Rise", &"PhaseShift", &"Spent", &"Dead"]:
		return false
	return target == null or not sees(target.spirit.global_position)


## Ruh peri anasının yüzüğünü kopardı: deri kılıca açılır.
func lose_ring() -> void:
	skin_open_left = boss_stats().ring_cut_time
	visual.tint = visual.ripped_tint
	visual.flash()
	if state() == &"Eat":
		# Yüzüğü koparılan el açılır: av düşer, dev sersemler.
		stun_time = boss_stats().ring_drop_stun
		state_machine.transition_to(&"Stunned")
	elif state() in [&"Chase"]:
		state_machine.transition_to(&"Hurt")


## Duvardaki kılıcın bağı çözüldü: ışığı devi sersemletir, avucundaki av düşer.
func dazzle() -> void:
	if is_dead() or is_intangible or state() in [&"Idle", &"Rise", &"Reel", &"Wash", &"PhaseShift", &"Spent", &"Leap"]:
		return
	stun_time = boss_stats().dazzle_stun
	visual.flash()
	state_machine.transition_to(&"Stunned")


## Ocaktaki kızgın şiş gölcükte eğilen gözüne saplandı.
func blind() -> void:
	if phase == 2 or is_dead():
		return
	phase = 2
	visual.set_frames(boss_stats().blind_frames)
	eye.set_deferred(&"monitorable", false)
	hitbox.tempo = boss_stats().phase_two_tempo
	hitbox.power = boss_stats().phase_two_power
	heard_left = 0.0
	state_machine.transition_to(&"PhaseShift")
	blinded.emit()


func form() -> int:
	return 3 if state() == &"Spent" else phase


func form_count() -> int:
	return 3


func can_be_beheaded() -> bool:
	return state() == &"Spent" and not is_dead()


## Kınsız kılıçla başı kesilir.
func behead(direction: int) -> void:
	if not can_be_beheaded():
		return
	var hit := HitInfo.new()
	hit.attack = boss_stats().slam_attack
	hit.damage = boss_stats().behead_damage
	hit.direction = direction
	hit.blood = stats.blood_color
	hit.is_critical = true
	hit.is_kill = true
	hit.is_boss_kill = true
	visual.take_hit(hit)
	GameFeel.play_hit(get_parent(), eye.global_position, hit, Hurtbox.Result.HIT)
	die()


## Duyduğu yer; kör dev oraya döner ve saldırır.
func hear(at: Vector2) -> void:
	heard_at = at
	heard_left = boss_stats().hearing_memory
	_noise_cooldown_left = boss_stats().noise_interval
	var ring_effect: Node2D = preload("res://scenes/bosses/tepegoz/noise_ring.tscn").instantiate()
	ring_effect.position = at - get_parent().global_position
	get_parent().add_child(ring_effect)


func can_hear_target() -> bool:
	return heard_left > 0.0


func reset() -> void:
	super()
	if arena == null or arena.is_defeated():
		return
	phase = 1
	hitbox.tempo = 1.0
	hitbox.power = 1.0
	skin_open_left = 0.0
	heard_left = 0.0
	_ring_return_left = 0.0
	_snatch_cooldown_left = 0.0
	_combo.clear()
	visual.set_frames(_sighted_frames)
	visual.tint = Color.WHITE
	eye.set_deferred(&"monitorable", true)


func _receive_hit(hit: HitInfo) -> Hurtbox.Result:
	if arena is TepegozArena and (arena as TepegozArena).try_stab():
		return Hurtbox.Result.HIT
	if is_intangible or _is_same_swing(hit):
		return Hurtbox.Result.IGNORED if is_intangible else Hurtbox.Result.HIT
	if not is_skin_open() or state() == &"Spent":
		hit.damage *= boss_stats().skin_ratio
		hit.is_glancing = true
		# Yüzük kılıcı sektirir; oyuncu nedenini görsün diye yüzük parlar ve çınlar.
		if not is_skin_open():
			ring.flash()
	return _resolve(hit)


func _receive_eye_hit(hit: HitInfo) -> Hurtbox.Result:
	if arena is TepegozArena and (arena as TepegozArena).try_stab():
		return Hurtbox.Result.HIT
	if is_intangible or is_blind() or is_dead():
		return Hurtbox.Result.IGNORED
	if _is_same_swing(hit):
		return Hurtbox.Result.HIT
	hit.damage *= boss_stats().eye_ratio
	return _resolve(hit)


## Hasarı fazın tabanında keser; taban aşılırsa dev sendeler (faz 1) ya da diz çöker (faz 2).
func _resolve(hit: HitInfo) -> Hurtbox.Result:
	if is_dead():
		return Hurtbox.Result.IGNORED
	var floor_ratio := boss_stats().phase_two_ratio if phase == 1 else boss_stats().spent_ratio
	var limit := maxf(health.current - health.max_health * floor_ratio, 0.0)
	if hit.damage > limit:
		hit.damage = limit
		hit.critical_multiplier = 1.0
	# Yüzükten seken vuruş korumaya girmez: aynı savuruş göze de değebilir.
	if hit.damage > 0.0:
		_guard_left = boss_stats().double_hit_guard
		_guard_attack = hit.attack
	if phase == 2:
		hear(target.global_position if target != null else global_position)
	var result := super._receive_hit(hit)
	if health.current <= health.max_health * floor_ratio + 0.01 and state() not in [&"Reel", &"Wash", &"PhaseShift", &"Spent", &"Dead"]:
		if phase == 1:
			state_machine.transition_to(&"Reel")
		else:
			state_machine.transition_to(&"Spent")
			spent.emit()
	return result


func _is_same_swing(hit: HitInfo) -> bool:
	return _guard_left > 0.0 and hit.attack == _guard_attack


# Sendeleme, yıkanma, faz geçişi ve diz çökme vuruşla bölünmez.
func _react(hit: HitInfo) -> void:
	if state() not in [&"Reel", &"Wash", &"PhaseShift", &"Spent", &"Snatch", &"Leap", &"Eat"]:
		super(hit)


func _follow_eye() -> void:
	var sprite := visual.sprite
	var point := boss_stats().eye_points.point(sprite.animation, sprite.frame, Vector2(34, -109))
	eye.position = Vector2(point.x * facing, point.y)


func _listen() -> void:
	if target == null or target.is_dead() or _noise_cooldown_left > 0.0:
		return
	if target.state_machine.current.name in NOISY_STATES or is_underfoot():
		hear(target.global_position)
