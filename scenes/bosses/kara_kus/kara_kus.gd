class_name KaraKus
extends Boss
## Kara Kuş: Bayterek'in tepesindeki gök kuşu. Kökü satan boyu suçlu görür, alp'i de boyuyla yargılar.
## Yerden uzanan kılıç tüyünden sıyrılır (`air_ratio`); dallara çıkıp ya da zıplayıp onunla göz göze vuran
## derisine yetişir (`level_ratio`). Yuvadaki yavruların kara düğümünü ruh çözünce ana yavrusuna iner,
## yerde diz çöker: deri açılır, ilk vuruş kritiktir. Alp'in tepesinde süzülür, dalar (parry edilir),
## dibe inince kanatla savurur, ara ara iki demir tüy atar (yalnızca kalkan tutar).
## Üç form (`form_steps`), vuruş bir formdan öbürüne taşmaz:
## 1. Ana: dalar, savurur, iki tüy atar.
## 2. Fırtına (%66): kanatlarını açar, gök kararır: art arda dalar, yelpaze tüy, kasırga, tüy yağmuru (`storm_moves`).
## 3. Gök kuşu (%33): havadayken tüyüne hiçbir vuruş geçmez; yalnızca iki yavrunun düğümü birden çözükken iner. Sağ kanadı güneşi, sol kanadı ayı örter, tutulma başlar (`eclipse_moves`): güneş kanadını
##    açınca gölgesiz yer yanar (`SunBlaze`), ay kanadını kapayınca gece iner, dört kez karanlıktan süzülür (`MOON`)
##    ve sonuncunun ardından kanadıyla savurur.
## Diz çökmüş ana bir açıklıkta canının ancak `kneel_limit` kadarını yitirir, sonra kanadıyla savurup kalkar.

@export var dive_attack: AttackData
@export var wing_attack: AttackData
@export var feather_attack: AttackData
@export var hover_height := 52.0
@export var hover_offset := 92.0
@export var dive_speed := 320.0
@export var air_ratio := 0.15 ## Havadayken vuruşun geçen payı
@export var level_ratio := 0.75 ## Alp havadayken ya da dalın üstündeyken geçen payı
@export var level_height := 14.0 ## Alp'in ayağı yuvadan bu kadar yüksekteyse göz göze sayılır, px
@export var kneel_time := 5.0 ## Yavrusuna inen ananın yerde kaldığı süre
@export var kneel_limit := 0.13 ## Bir açıklıkta yitirebileceği can payı
@export var form_steps: Array[float] = [0.66, 0.33]
@export var feather_count := 2 ## İlk formda
@export var feather_spread := 12.0
@export_group("Fırtına")
@export var storm_frames: SpriteFrames
@export var shift_time := 3.6 ## Form değişiminin süresi
@export var storm_scale := 1.1 ## Kanatlarını açınca büyür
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
@export_group("Tutulma")
@export var eclipse_frames: SpriteFrames
@export var moon_attack: AttackData
@export var eclipse_tempo := 1.5
@export var eclipse_power := 1.35
@export var eclipse_moves: Array[StringName] = [&"blaze", &"dives", &"moon", &"rain", &"blaze", &"gust", &"moon", &"feathers"]
@export var eclipse_glow := Color(2.0, 1.75, 1.45) ## Tutulmada tüyler kendi ışığıyla yanar
@export var moon_passes := 4
@export var moon_speed := 430.0
@export var moon_from := Vector2(250, 150) ## Süzülüşün başladığı yer, alp'e göre

enum Mode { HOVER, DIVE, SHIFT, GUST, RISE, RAIN, BLAZE, MOON }

const RISE_TIME := 0.8
const RAIN_HEIGHT := 230.0
const SKIM := 8.0 ## Dibe inen kuşun yerden payı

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
var _kneel_from := -1.0 ## Diz çöktüğü andaki canı; -1 ise açıklık yok
var _critical_ready := false
var _passes_left := 0
var _moon_path := Vector2.ZERO
var _path := Node2D.new() ## Ay ışığı; gecenin örtüsünün önünde

@onready var storm: Storm = get_parent().get_node_or_null(^"Storm")
@onready var eclipse: Eclipse = get_parent().get_node_or_null(^"Eclipse")


func _ready() -> void:
	_calm_frames = ($Visual/Sprite as AnimatedSprite2D).sprite_frames
	super()
	var unlit := CanvasItemMaterial.new()
	unlit.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_path.material = unlit
	_path.z_index = 6
	_path.draw.connect(_draw_path)
	add_child(_path)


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
		(visual as KaraKusVisual).hold(&"Landed")
		return
	if phase <= form_steps.size() and state != &"Dead" and mode != Mode.SHIFT and health.current <= health.max_health * form_steps[phase - 1] + 0.5:
		_begin_shift()
	if is_grounded():
		if mode != Mode.HOVER:
			hitbox.cancel()
		_settle()
		if state == &"Stunned" and _kneel_from >= 0.0 and _kneel_from - health.current >= health.max_health * kneel_limit:
			_stand_up()
			return
		velocity.y = minf(velocity.y + stats.gravity * delta, stats.max_fall_speed)
		state_machine.physics_update(delta)
		move_and_slide()
		visual.set_facing(facing)
		return
	if _kneel_from >= 0.0: # Süresi dolup kalktı: düğümler bağlanmazsa aynı anda yine çökerdi (OT-199)
		_kneel_from = -1.0
		if phase == 3 and arena is KaraKusArena:
			(arena as KaraKusArena).retie_chicks()
	if phase == 3 and can_descend() and arena is KaraKusArena and (arena as KaraKusArena).both_loose():
		descend()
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
		Mode.BLAZE:
			_blaze(delta)
		Mode.MOON:
			_moon(delta)
	global_position.y = minf(global_position.y, arena.global_position.y - SKIM)
	_path.queue_redraw()
	visual.set_facing(facing)
	visual.set_motion(velocity.length())
	visual.show_attack(hitbox)
	if visual.held_pose != &"" and hitbox.phase == Hitbox.Phase.IDLE:
		(visual as KaraKusVisual).hold(visual.held_pose)


func reset() -> void:
	if arena != null and arena.is_defeated():
		return
	super()
	_settle()
	phase = 1
	_attacks = 0
	_dives_left = 0
	_kneel_from = -1.0
	is_intangible = false
	visual.visibility = 1.0
	show()
	hitbox.cancel()
	hitbox.tempo = 1.0
	hitbox.power = 1.0
	visual.size_scale = 1.0
	visual.set_frames(_calm_frames)
	visual.sprite.self_modulate = Color.WHITE
	(visual as KaraKusVisual).is_golden = false
	_quiet_sky()


func die() -> void:
	super()
	show()
	_settle()
	visual.sprite.self_modulate = Color.WHITE
	(visual as KaraKusVisual).is_golden = false
	_quiet_sky()


## Ölmez, yatışır: yuvasında kalır (kara_kus_rest.gd).
func stays_beaten() -> bool:
	return true


func rest_beaten() -> void:
	health.current = 0.0
	(state_machine.get_node(^"Dead") as Node).is_settled = true
	state_machine.transition_to(&"Dead")


## Yerde (yavrusuna inmiş, sendelemiş ya da ölmüş): yerçekimine teslim olur, kılıç tam işler.
func is_grounded() -> bool:
	return state_machine.current.name in [&"Dead", &"Stunned", &"Hurt"]


## Göğün içindeyken ve form değiştirirken yavrusuna inmez.
func can_descend() -> bool:
	return not is_dead() and not is_grounded() and mode not in [Mode.SHIFT, Mode.RISE, Mode.RAIN, Mode.MOON]


## Yavruların düğümü şimdi çözülebilir mi? Üçüncü formda ilk yarı, ana göğün içindeyken de çözülür.
func can_loosen() -> bool:
	if phase < 3:
		return can_descend()
	return not is_dead() and not is_grounded() and mode != Mode.SHIFT


## Ruh bir yavrunun düğümünü çözdü. Üçüncü formda ana ancak ikisi birden çözükken iner (`_physics_process` bekler).
func loosen() -> void:
	if phase < 3:
		descend()
	elif arena is KaraKusArena and not (arena as KaraKusArena).both_loose():
		visual.flash()
		AudioManager.play_at(stats.alert_sound, global_position)
		(arena as KaraKusArena).hint(&"half")


## Ana yavrusuna iner, diz çöker.
func descend() -> void:
	if not can_descend():
		return
	if phase == 3 and arena is KaraKusArena:
		(arena as KaraKusArena).hold_chicks(kneel_time + 1.0)
	hitbox.cancel()
	_settle()
	_dives_left = 0
	_kneel(kneel_time)
	AudioManager.play_at(stats.alert_sound, global_position)


func can_be_ripped() -> bool:
	return false


func _receive_hit(hit: HitInfo) -> Hurtbox.Result:
	if is_intangible or is_dead():
		return Hurtbox.Result.IGNORED
	if not is_grounded():
		var share := 0.0 if phase == 3 else level_ratio if _is_level_with(target) else air_ratio
		hit.damage *= share
		hit.is_glancing = hit.is_glancing or share < 0.4
		if phase == 3 and arena is KaraKusArena:
			(arena as KaraKusArena).hint(&"glance")
	elif _kneel_from >= 0.0 and not _critical_ready:
		hit.critical_multiplier = 1.0
	_critical_ready = false
	if phase <= form_steps.size():
		var room := health.current - health.max_health * form_steps[phase - 1]
		hit.damage = minf(hit.damage, maxf(room, 0.0) / (hit.critical_multiplier if state_machine.current.name == &"Stunned" else 1.0))
	return super(hit)


## Gök kuşunun dalışı parry edilince kuş sarsılıp uzaklaşır ama yere düşmez.
func _on_hit_resolved(result: Hurtbox.Result) -> void:
	if phase < 3 or result != Hurtbox.Result.PARRIED:
		super(result)
		return
	hitbox.cancel()
	_settle() # Süzülüş savuşturulduysa gece de kapanır
	is_intangible = false
	visual.visibility = 1.0
	_passes_left = 0
	_dives_left = 0
	visual.flash()
	_cooldown_left = 1.6


func _is_level_with(alp: Player) -> bool:
	return alp != null and arena != null and alp.global_position.y < arena.global_position.y - level_height


## Diz çökmüş anayı vuruşlar uyandırmaz; açıklığı süre ya da `kneel_limit` bitirir.
func _react(hit: HitInfo) -> void:
	if _kneel_from < 0.0 and phase < 3: # Gök kuşu sendelemez: açıklık yalnızca yavrularındadır
		super(hit)


func _kneel(time: float) -> void:
	velocity = Vector2(0, 60)
	stun_time = time
	_kneel_from = health.current
	_critical_ready = true
	state_machine.transition_to(&"Stunned")


func _stand_up() -> void:
	_kneel_from = -1.0
	if phase == 3 and arena is KaraKusArena:
		(arena as KaraKusArena).retie_chicks()
	state_machine.transition_to(&"Chase")
	hitbox.start(wing_attack, facing)


func _quiet_sky() -> void:
	if storm != null:
		storm.stop()
	if eclipse != null:
		eclipse.stop()
	for blaze: Node in get_tree().get_nodes_in_group(&"sun_blaze"):
		blaze.queue_free()


func _settle() -> void:
	mode = Mode.HOVER
	visual.held_pose = &""
	if storm != null:
		storm.wind = 0.0
	if eclipse != null and eclipse.night > 0.0:
		eclipse.set_night(false)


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
				_dive_floor = arena.global_position.y - SKIM
				facing = 1 if _dive_direction.x >= 0.0 else -1
			elif hitbox.attack == feather_attack:
				_loose(storm_feathers if phase > 1 else feather_count)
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
	var moves := storm_moves if phase == 2 else eclipse_moves
	match moves[(_attacks - 1) % moves.size()]:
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
		&"blaze":
			_begin_blaze()
		&"moon":
			_begin_moon()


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
		if wing_attack != null and absf(target.global_position.x - global_position.x) < 84.0:
			hitbox.start(wing_attack, facing)
		else:
			start_attack_cooldown()


## Kanadın altından hedefe tüy yelpazesi.
func _loose(count: int) -> void:
	var from := global_position + Vector2(0, -60)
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
		_wait = rain_every if _waves_left > 0 else GameManager.warn_time(rain_delay) + 0.5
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
	rain.fall(feather_attack, spots, RAIN_HEIGHT, GameManager.warn_time(rain_delay))


## Güneş kanadı: alp'in üstünde iki kanadını açar, yuva yanar; yalnızca bulutların gölgesi korur.
func _begin_blaze() -> void:
	mode = Mode.BLAZE
	_elapsed = 0.0
	visual.held_pose = &"Blaze"
	AudioManager.play_at(&"kara_kus_cry", global_position)
	var blaze := SunBlaze.new()
	blaze.add_to_group(&"sun_blaze")
	get_parent().add_child(blaze)
	blaze.global_position = arena.global_position
	blaze.begin(target.global_position.x, arena.clamp_x(-INF, 20.0), arena.clamp_x(INF, 20.0))
	blaze.finished.connect(func() -> void:
		if mode == Mode.BLAZE:
			_settle()
			start_attack_cooldown())


func _blaze(delta: float) -> void:
	var goal := Vector2(arena.clamp_x(target.global_position.x, 90.0), arena.global_position.y - 78.0)
	velocity = (goal - global_position).limit_length(stats.move_speed * 0.55)
	global_position += velocity * delta
	if get_tree().get_nodes_in_group(&"sun_blaze").is_empty():
		_settle()


## Ay kanadı: gece iner, kuş karanlığa karışır; ince bir ay ışığı geleceği yolu gösterir, sonra o yoldan süzülür.
func _begin_moon() -> void:
	mode = Mode.MOON
	_passes_left = moon_passes
	is_intangible = true
	hitbox.cancel()
	if eclipse != null:
		eclipse.set_night(true)
	AudioManager.play_at(&"kara_kus_cry", global_position)
	_next_pass()


func _next_pass() -> void:
	_passes_left -= 1
	var side := -1.0 if _passes_left % 2 == 0 else 1.0
	var from := target.global_position + Vector2(-side * moon_from.x, 0)
	if not is_equal_approx(from.x, arena.clamp_x(from.x, 10.0)): # Duvarın ötesinden gelmez
		side = -side
		from = target.global_position + Vector2(-side * moon_from.x, 0)
	global_position = Vector2(from.x, arena.global_position.y - moon_from.y)
	facing = int(side)
	_moon_path = Vector2(target.global_position.x, arena.global_position.y - SKIM)
	visual.visibility = 0.12
	hitbox.start(moon_attack, facing)


func _moon(delta: float) -> void:
	var was_windup := hitbox.phase == Hitbox.Phase.WINDUP
	hitbox.advance(delta)
	velocity = Vector2.ZERO
	if was_windup and hitbox.phase == Hitbox.Phase.ACTIVE:
		is_intangible = false
		visual.visibility = 1.0
		_dive_direction = global_position.direction_to(_moon_path)
	if hitbox.phase == Hitbox.Phase.ACTIVE:
		if global_position.y >= arena.global_position.y - SKIM - 1.0: # Dipte yuvayı sıyırır
			_dive_direction = Vector2(facing, 0)
		velocity = _dive_direction * moon_speed * hitbox.tempo
		global_position += velocity * delta
	if hitbox.phase != Hitbox.Phase.IDLE:
		return
	if _passes_left > 0:
		is_intangible = true
		_next_pass()
		return
	global_position.x = arena.clamp_x(global_position.x, 60.0)
	_settle()
	hitbox.start(wing_attack, facing) # Son süzülüşün ardından yanındakini savurur


## Ay ışığının çizdiği yol.
func _draw_path() -> void:
	if mode != Mode.MOON or hitbox.phase != Hitbox.Phase.WINDUP:
		return
	var ready := hitbox.progress()
	var from := Vector2(0, -50)
	var dip := to_local(_moon_path) + Vector2(0, -30)
	var out := dip + Vector2(facing * 230.0, 0)
	for width: float in [26.0, 12.0, 3.0]:
		var tone := Color(0.72, 0.86, 1.0, (0.1 if width > 20.0 else 0.22 if width > 5.0 else 0.95) * (0.3 + 0.7 * ready))
		_path.draw_polyline(PackedVector2Array([from, from.lerp(dip, minf(ready * 1.6, 1.0))]), tone, width)
		if ready > 0.6:
			_path.draw_line(dip, dip.lerp(out, (ready - 0.6) / 0.4), tone, width)


## Form değişimi: yuvanın ortasına yükselir, kanatlarını açıp çığlık atar; fırtına kopar ya da gök tutulur.
func form() -> int:
	return phase


func form_count() -> int:
	return 3


func _begin_shift() -> void:
	phase += 1
	_kneel_from = -1.0
	for blaze: Node in get_tree().get_nodes_in_group(&"sun_blaze"):
		blaze.queue_free()
	show()
	visual.visibility = 1.0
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
	arena.shift_focus = Vector2(_shift_goal().x, arena.global_position.y - 118.0) - global_position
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
		visual.set_frames(storm_frames if phase == 2 else eclipse_frames)
		visual.held_pose = &"Unfurl"
		visual.flash(0.5, Color(0.7, 0.85, 1.0) if phase == 2 else Color(1.0, 0.86, 0.5))
		create_tween().tween_property(visual, "size_scale", storm_scale, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		arena.set_rage(true)
		if phase == 2 and storm != null:
			storm.start()
		elif phase == 3:
			if storm != null:
				storm.stop()
			visual.sprite.self_modulate = eclipse_glow
			(visual as KaraKusVisual).is_golden = true
			if eclipse != null:
				eclipse.start()
		AudioManager.play_at(&"kara_kus_cry", global_position)
		GameFeel.rumble(Vector2(0.5, 0.9), shift_time * 0.5)
		GameFeel.shake(6.0)
	if _elapsed < shift_time:
		return
	is_intangible = false
	hitbox.tempo = storm_tempo if phase == 2 else eclipse_tempo
	hitbox.power = storm_power if phase == 2 else eclipse_power
	target.shelter(0.4)
	_settle()
	if phase == 3 and arena is KaraKusArena:
		(arena as KaraKusArena).retie_chicks()
		(arena as KaraKusArena).hint(&"split")
	start_attack_cooldown()
