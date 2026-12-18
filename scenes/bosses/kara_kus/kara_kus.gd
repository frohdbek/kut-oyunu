class_name KaraKus
extends Boss
## Kara Kuş: Bayterek'in tepesindeki gök kuşu. Kökü satan boyu suçlu görür, alp'i de boyuyla yargılar.
## Havada tüyü kılıcı geçirmez (`air_ratio`); yuvadaki yavruların kara düğümünü ruh çözünce ana yavrusuna iner,
## yerde diz çöker: deri açılır, ilk vuruş kritiktir. Alp'in tepesinde süzülür, dalar (parry edilir),
## dibe inince kanatla savurur, ara ara iki demir tüy atar (yalnızca kalkan tutar).
## Can yarıya inince göğe yükselip kanatlarını açar, fırtına kopar: art arda dalar, yelpaze gibi tüy atar,
## kasırgayla alp'i sürükler, göğe çıkıp tüy yağdırır (`storm_moves`).

@export var dive_attack: AttackData
@export var wing_attack: AttackData
@export var feather_attack: AttackData
@export var hover_height := 84.0
@export var hover_offset := 72.0
@export var dive_speed := 320.0
@export var air_ratio := 0.2 ## Havadayken vuruşun geçen payı
@export var freed_ratio := 0.3 ## Düğümü surete taşınan her yavru, havada geçen payı bu kadar artırır
@export var kneel_time := 5.0 ## Yavrusuna inen ananın yerde kaldığı süre
@export var feather_count := 2 ## İlk formda
@export var feather_spread := 12.0
@export_group("Fırtına")
@export var storm_frames: SpriteFrames
@export var shift_time := 3.6 ## Form değişiminin süresi
@export var storm_scale := 1.2 ## Kanatlarını açınca büyür
@export var storm_tempo := 1.25
@export var storm_power := 1.15
@export var storm_feathers := 5
@export var storm_moves: Array[StringName] = [&"feathers", &"dives", &"gust", &"dives", &"rain"]
@export var gust_attack: AttackData
@export var gust_speed := 92.0 ## Yelin alp'i sürüklediği hız; kalkanın ardında dörtte biri
@export var gust_every := 0.6 ## Yelin içinde tüy atışlarının arası
@export var rain_waves := 4
@export var rain_every := 0.75
@export var rain_gap := 62.0 ## Yan yana inen tüylerin arası
@export var rain_delay := 0.7 ## İşaretten düşüşe geçen süre

enum Mode { HOVER, DIVE, SHIFT, GUST, RISE, RAIN }

const RISE_TIME := 0.8
const RAIN_HEIGHT := 230.0

var mode := Mode.HOVER
var phase := 1

var _dive_direction := Vector2.ZERO
var _dive_floor := 0.0
var _attacks := 0
var _elapsed := 0.0
var _has_cried := false
var _dives_left := 0
var _waves_left := 0
var _wait := 0.0
var _calm_frames: SpriteFrames

@onready var storm: Storm = get_parent().get_node_or_null(^"Storm")

var chicks_freed := 0


func _ready() -> void:
	_calm_frames = ($Visual/Sprite as AnimatedSprite2D).sprite_frames
	super()


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	if target == null:
		target = get_tree().get_first_node_in_group(&"player")
	_cooldown_left -= delta
	var state := state_machine.current.name
	if state == &"Idle" or not (arena != null and arena.is_fighting) and state != &"Dead":
		# Yuvasında oturur; savaş BossArena ile başlar
		velocity = Vector2.ZERO
		visual.sprite.play(&"Landed")
		return
	if phase == 1 and state != &"Dead" and health.current <= health.max_health * 0.5:
		_begin_shift()
	if is_grounded():
		if mode != Mode.HOVER:
			hitbox.cancel()
		_settle()
		velocity.y = minf(velocity.y + stats.gravity * delta, stats.max_fall_speed)
		state_machine.physics_update(delta)
		move_and_slide()
		visual.set_facing(facing)
		return
	match mode:
		Mode.HOVER:
			_hover(delta)
		Mode.DIVE:
			_dive(delta)
		Mode.SHIFT:
			_shift(delta)
		Mode.GUST:
			_gust(delta)
		Mode.RISE:
			_rise(delta)
		Mode.RAIN:
			_rain(delta)
	visual.set_facing(facing)
	visual.set_motion(velocity.length())
	visual.show_attack(hitbox)
	if visual.held_pose != &"" and hitbox.phase == Hitbox.Phase.IDLE and visual.sprite.animation != visual.held_pose:
		visual.sprite.play(visual.held_pose)


func reset() -> void:
	if arena != null and arena.is_defeated():
		return
	super()
	_settle()
	phase = 1
	_attacks = 0
	_dives_left = 0
	chicks_freed = 0
	hitbox.cancel()
	hitbox.tempo = 1.0
	hitbox.power = 1.0
	visual.size_scale = 1.0
	visual.set_frames(_calm_frames)
	if storm != null:
		storm.stop()


func die() -> void:
	super()
	show()
	_settle()
	if storm != null:
		storm.stop()


## Yerde (yavrusuna inmiş, sendelemiş ya da ölmüş): yerçekimine teslim olur, kılıç tam işler.
func is_grounded() -> bool:
	return state_machine.current.name in [&"Dead", &"Stunned", &"Hurt"]


## Göğün içindeyken ve form değiştirirken yavrusuna inmez.
func can_descend() -> bool:
	return not is_dead() and not is_grounded() and mode not in [Mode.SHIFT, Mode.RISE, Mode.RAIN]


## Ruh bir yavrunun düğümünü çözdü: ana yavrusuna iner, diz çöker.
func descend() -> void:
	if not can_descend():
		return
	hitbox.cancel()
	_settle()
	_dives_left = 0
	velocity = Vector2(0, 60)
	stun_time = kneel_time
	state_machine.transition_to(&"Stunned")
	visual.flash()
	AudioManager.play_at(stats.alert_sound, global_position)


## Bir yavrunun düğümü kartal suretinde kaldı: ana bu savaşta daha az korunur.
func free_chick() -> void:
	chicks_freed += 1
	visual.flash()
	AudioManager.play_at(stats.alert_sound, global_position)


func can_be_ripped() -> bool:
	return false


func _receive_hit(hit: HitInfo) -> Hurtbox.Result:
	if not is_grounded():
		hit.damage *= minf(air_ratio + chicks_freed * freed_ratio, 1.0)
	return super(hit)


func _settle() -> void:
	mode = Mode.HOVER
	visual.held_pose = &""
	if storm != null:
		storm.wind = 0.0


func _hover(delta: float) -> void:
	var side := -1.0 if target.global_position.x < global_position.x else 1.0
	var goal := target.global_position + Vector2(-side * hover_offset, -hover_height)
	goal.x = arena.clamp_x(goal.x, 24.0)
	facing = 1 if side > 0.0 else -1
	if hitbox.phase != Hitbox.Phase.IDLE:
		velocity = velocity.move_toward(Vector2(0, -12), 400.0 * delta)
		global_position += velocity * delta
		var was_windup := hitbox.phase == Hitbox.Phase.WINDUP
		hitbox.advance(delta)
		if was_windup and hitbox.phase == Hitbox.Phase.ACTIVE:
			if hitbox.attack == dive_attack:
				mode = Mode.DIVE
				_dive_direction = ((target.global_position + Vector2(0, -24)) - global_position).normalized()
				_dive_floor = target.global_position.y
				facing = 1 if _dive_direction.x >= 0.0 else -1
			elif hitbox.attack == feather_attack:
				_loose(storm_feathers if phase == 2 else feather_count)
		if hitbox.phase == Hitbox.Phase.IDLE and mode == Mode.HOVER:
			start_attack_cooldown()
		return
	var away := goal - global_position
	velocity = away.limit_length(stats.move_speed * hitbox.tempo) if away.length() > 3.0 else Vector2.ZERO
	global_position += velocity * delta
	if away.length() < 28.0 and (_cooldown_left <= 0.0 or _dives_left > 0):
		_choose()


func _choose() -> void:
	if _dives_left > 0:
		_dives_left -= 1
		hitbox.start(dive_attack, facing)
		return
	_attacks += 1
	if phase == 1:
		hitbox.start(feather_attack if _attacks % 3 == 0 else dive_attack, facing)
		return
	match storm_moves[(_attacks - 1) % storm_moves.size()]:
		&"feathers":
			hitbox.start(feather_attack, facing)
		&"dives":
			_dives_left = 1
			hitbox.start(dive_attack, facing)
		&"gust":
			mode = Mode.GUST
			_wait = 0.0
			hitbox.start(gust_attack, facing)
		&"rain":
			mode = Mode.RISE
			_elapsed = 0.0
			visual.held_pose = &"Soar"
			AudioManager.play_at(&"kara_kus_cry", global_position)


func _dive(delta: float) -> void:
	velocity = _dive_direction * dive_speed * hitbox.tempo
	global_position += velocity * delta
	hitbox.advance(delta)
	if mode != Mode.DIVE:
		return
	if hitbox.phase == Hitbox.Phase.IDLE or global_position.y >= _dive_floor:
		hitbox.cancel()
		mode = Mode.HOVER
		if _dives_left > 0:
			return
		# Dibe inen kuş kanatlarıyla savurur
		if wing_attack != null and absf(target.global_position.x - global_position.x) < 64.0:
			hitbox.start(wing_attack, facing)
		else:
			start_attack_cooldown()


## Kanadın altından hedefe tüy yelpazesi.
func _loose(count: int) -> void:
	var from := global_position + Vector2(0, -40)
	Feather.volley(self, from, feather_attack, (target.hurtbox.global_position - from).normalized(), count, feather_spread)


## Kasırga: alçalıp kanat çırpar, yel alp'i öteye sürükler, içinde tek tek tüy gelir.
func _gust(delta: float) -> void:
	var push := float(facing)
	var goal := target.global_position + Vector2(-push * 150.0, -44.0)
	goal.x = arena.clamp_x(goal.x, 40.0)
	velocity = (goal - global_position).limit_length(stats.move_speed * 0.8)
	global_position += velocity * delta
	hitbox.advance(delta)
	visual.held_pose = &"gust" if hitbox.phase == Hitbox.Phase.ACTIVE else &""
	if hitbox.phase == Hitbox.Phase.ACTIVE:
		target.wind = push * gust_speed
		if storm != null:
			storm.wind = push * 2.2
		_wait -= delta
		if _wait <= 0.0:
			_wait = gust_every
			GameFeel.shake(1.2)
			GameFeel.puff(get_parent(), target.global_position, int(push), 5, 1.4)
			AudioManager.play_at(&"kam_yel", global_position)
			_loose(1)
	elif storm != null:
		storm.wind = 0.0
	if hitbox.phase == Hitbox.Phase.IDLE:
		_settle()
		start_attack_cooldown()


## Tüy yağmuruna çıkış: göğün içine yükselir.
func _rise(delta: float) -> void:
	_elapsed += delta
	velocity = Vector2(facing * 40.0, -330.0)
	global_position += velocity * delta
	if _elapsed >= RISE_TIME:
		mode = Mode.RAIN
		_waves_left = rain_waves
		_wait = 0.0
		is_intangible = true
		hide()


func _rain(delta: float) -> void:
	velocity = Vector2.ZERO
	_wait -= delta
	if _wait > 0.0:
		return
	if _waves_left > 0:
		_waves_left -= 1
		_wait = rain_every if _waves_left > 0 else rain_delay + 0.5
		_drop_wave()
		return
	show()
	is_intangible = false
	global_position = Vector2(arena.clamp_x(target.global_position.x, 60.0), arena.global_position.y - RAIN_HEIGHT)
	_settle()
	_dives_left = 1 # Yağmurun ardından gökten iner


## Biri alp'in üstüne, kalanı iki yanına eşit aralıkla iner.
func _drop_wave() -> void:
	var spots: Array[float] = []
	for i in range(-3, 4):
		var x := target.global_position.x + i * rain_gap
		if is_equal_approx(x, arena.clamp_x(x, 8.0)):
			spots.append(x)
	var rain := FeatherRain.new()
	rain.add_to_group(&"projectiles")
	get_parent().add_child(rain)
	rain.global_position = Vector2(target.global_position.x, arena.global_position.y)
	rain.fall(feather_attack, spots, RAIN_HEIGHT, rain_delay)


## Form değişimi: yuvanın ortasına yükselir, kanatlarını açıp çığlık atar, fırtına kopar.
func _begin_shift() -> void:
	phase = 2
	hitbox.cancel()
	if is_grounded():
		state_machine.transition_to(&"Chase")
	mode = Mode.SHIFT
	_elapsed = 0.0
	_has_cried = false
	_dives_left = 0
	_attacks = 0
	is_intangible = true
	visual.held_pose = &"Chase"
	# Kamera açılan kanatların ortasına bakar
	arena.shift_focus = Vector2(_shift_goal().x, arena.global_position.y - 112.0) - global_position
	arena.play_shift(shift_time)
	GameFeel.moment(4.0)


func _shift_goal() -> Vector2:
	var x := clampf(arena.center_x(), target.global_position.x - 130.0, target.global_position.x + 130.0)
	return Vector2(x, arena.global_position.y - 44.0)


func _shift(delta: float) -> void:
	_elapsed += delta
	velocity = (_shift_goal() - global_position) * 3.0
	global_position += velocity * delta
	facing = 1 if target.global_position.x > global_position.x else -1
	if not _has_cried and _elapsed >= shift_time * 0.36:
		_has_cried = true
		visual.set_frames(storm_frames)
		visual.held_pose = &"Unfurl"
		visual.flash(0.5, Color(0.7, 0.85, 1.0))
		create_tween().tween_property(visual, "size_scale", storm_scale, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		arena.set_rage(true)
		if storm != null:
			storm.start()
		AudioManager.play_at(&"kara_kus_cry", global_position)
		GameFeel.rumble(Vector2(0.5, 0.9), shift_time * 0.5)
		GameFeel.shake(6.0)
	if _elapsed < shift_time:
		return
	is_intangible = false
	hitbox.tempo = storm_tempo
	hitbox.power = storm_power
	target.shelter(0.4)
	_settle()
	start_attack_cooldown()
