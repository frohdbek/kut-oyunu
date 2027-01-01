extends Node
## Vuruş hissi: hit-stop, ağır çekim, ekran sarsıntısı, iz, sıçrayanlar, ışık, titreşim ve çarpma sesi.
## Hit-stop ve ağır çekim oyunu duraklatmaz, Engine.time_scale'e dokunmaz: karakterler is_frozen() olan
## karelerde ilerlemez, girdi okunmaya devam eder. Darbe türlerinin sayıları data/impacts/ içinde.

const SPARK := preload("res://scenes/objects/hit_spark.tscn")
const FORCES: Array[ImpactData] = [ ## AttackData.Force sırasıyla
	preload("res://data/impacts/light.tres"),
	preload("res://data/impacts/heavy.tres"),
	preload("res://data/impacts/launch.tres"),
]
const GLANCE := preload("res://data/impacts/glance.tres")
const CRITICAL := preload("res://data/impacts/critical.tres")
const KILL := preload("res://data/impacts/kill.tres")
const BOSS_KILL := preload("res://data/impacts/boss_kill.tres")
const BURST := preload("res://data/impacts/burst.tres")
const PARRY := preload("res://data/impacts/parry.tres")
const BLOCK := preload("res://data/impacts/block.tres")
const GUARD_BREAK := preload("res://data/impacts/guard_break.tres")

@export_range(0.0, 1.0) var shake_strength := 1.0 ## Sarsıntı, itilme ve yaklaşmanın tamamı; 0 kapatır
@export_range(0.0, 1.0) var rumble_strength := 1.0 ## Gamepad titreşimi; 0 kapatır

@export_group("Zaman")
@export var parry_hit_stop_frames := 8
@export var moment_stop := 6 ## Boss faz değiştirirken duruş, kare
@export var moment_slow := Vector2(0.45, 0.35) ## Ardından ağır çekim: süre (sn) ve hız

@export_group("Kamera")
@export var max_shake := 9.0 ## Travma 1 iken en çok kayma, px
@export var trauma_decay := 1.9 ## Travmanın saniyede azalması; sarsıntı karesiyle söner
@export var shake_speed := 26.0 ## Sarsıntı gürültüsünün hızı
@export var quake_speed := 9.0 ## Yer sarsıntısının saniyedeki dalgası
@export var kick_ratio := 1.5 ## Ekranın darbe yönüne itilmesi, sarsıntıya oranla
@export var kick_decay := 13.0
@export var zoom_decay := 7.0
@export var moment_zoom := 0.05
@export var burst_shake := 4.0 ## Boss dağılırken
@export var screen_range := Vector2(300, 200) ## Ekran ortasından bundan uzaktaki darbe ekranı ve zamanı etkilemez, px

@export var guard_offset := Vector2(14, -5) ## Blok ve parry çakışının vurulana göre öne kayması, px

@export_group("Renkler")
@export var dust_color := Color(0.47, 0.43, 0.4, 0.75)
@export var quake_dust := Color(0.5, 0.4, 0.33, 0.75) ## Dev yere inince kalkan iri toz
@export var spark_color := Color(1.0, 0.66, 0.26)
@export var kut_color := Color(1.0, 0.78, 0.34)

@export_group("Kut")
@export var kut_per_mote := 8.0 ## Bu kadar Kut bir ışık tanesi
@export var kut_motes := Vector2i(4, 26) ## En az ve en çok

var shake_offset := Vector2.ZERO
var slow_hold := 1.0 ## 1'den küçükken dünya bu hızda kalır (büyü çemberi açıkken)
var zoom_punch := 0.0 ## Kameranın eklediği yaklaşma oranı

var _freeze_frames := 0
var _slow_left := 0.0
var _slow_time := 1.0
var _slow_rate := 1.0
var _slow_step := 0.0
var _is_held := false ## Ağır çekimde atlanan kare
var _trauma := 0.0
var _kick := Vector2.ZERO
var _quake := 0.0 ## Yer sarsıntısının boyu, px
var _quake_time := 1.0
var _quake_left := 0.0
var _noise := FastNoiseLite.new()
var _noise_time := 0.0
var _debris: HitDebris
var _uses_gamepad := false


func _ready() -> void:
	_noise.frequency = 1.0


func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf(event.axis_value) > 0.3):
		_uses_gamepad = true
	elif event is InputEventKey:
		_uses_gamepad = false


func _physics_process(delta: float) -> void:
	_freeze_frames = maxi(_freeze_frames - 1, 0)
	_advance_slow_motion(delta)
	_trauma = move_toward(_trauma, 0.0, trauma_decay * delta)
	_kick *= exp(-kick_decay * delta)
	if _freeze_frames == 0:
		zoom_punch *= exp(-zoom_decay * delta)
	_noise_time += shake_speed * delta
	var wobble := Vector2(_noise.get_noise_2d(_noise_time, 0.0), _noise.get_noise_2d(0.0, _noise_time + 50.0))
	_quake_left = maxf(_quake_left - delta, 0.0)
	var heave := _quake * pow(_quake_left / _quake_time, 1.4) * cos((_quake_time - _quake_left) * TAU * quake_speed)
	shake_offset = (_kick + Vector2(wobble.x * absf(heave), heave) + wobble * 1.6 * max_shake * _trauma * _trauma) * shake_strength


## Karakterler bu karede ilerlemesin mi? Hit-stop'ta hep, ağır çekimde bazı karelerde true.
func is_frozen() -> bool:
	return _freeze_frames > 0 or _is_held


## Yalnızca hit-stop: vurulan bu sırada titrer.
func is_stopped() -> bool:
	return _freeze_frames > 0


func is_slowed() -> bool:
	return _slow_left > 0.0


func hit_stop(frames: int) -> void:
	_freeze_frames = maxi(_freeze_frames, frames + 1)


## Hız `rate` ile başlar, süre sonunda 1'e döner. Hit-stop bitmeden saymaz.
func slow_motion(duration: float, rate: float) -> void:
	if duration <= _slow_left:
		return
	_slow_left = duration
	_slow_time = duration
	_slow_rate = rate
	_slow_step = 0.0


## strength: en çok kayma, px.
func shake(strength: float) -> void:
	_trauma = maxf(_trauma, minf(sqrt(strength / max_shake), 1.0))


## Dev yere iner: yer aşağı yukarı sallanır, `duration` içinde söner; toz iki yana dalga dalga yürür.
func quake(parent: Node, at: Vector2, strength: float, duration: float) -> void:
	_quake = strength
	_quake_time = duration
	_quake_left = duration
	rumble(Vector2(0.5, 1.0), duration * 0.7)
	for i in 5:
		var field := debris(parent)
		for side: int in [-1, 1]:
			if field != null:
				field.dust(at + Vector2(side * (20.0 + i * 38.0), 0), side, quake_dust, 16 - i * 2, 2.0 - i * 0.2, 2.6 - i * 0.3)
		await get_tree().create_timer(0.06, false, true).timeout
		if not is_instance_valid(parent) or not parent.is_inside_tree():
			return


func punch_zoom(amount: float) -> void:
	zoom_punch = maxf(zoom_punch, amount * shake_strength)


## Boss faz değiştirir: dünya bir an durur ve ağırlaşır.
func moment(strength: float) -> void:
	hit_stop(moment_stop)
	slow_motion(moment_slow.x, moment_slow.y)
	shake(strength)
	punch_zoom(moment_zoom)
	AudioManager.duck(-8.0, 0.5)
	rumble(Vector2(0.6, 0.9), 0.4)


## Yalnızca son kullanılan aygıt gamepad ise titrer.
func rumble(motors: Vector2, duration: float) -> void:
	if not _uses_gamepad or rumble_strength <= 0.0 or motors.is_zero_approx():
		return
	for device in Input.get_connected_joypads():
		Input.start_joy_vibration(device, motors.x * rumble_strength, motors.y * rumble_strength, duration)


## Bir vuruşun sonucuna göre bütün etkileri birlikte oynatır.
func play_hit(parent: Node, at: Vector2, hit: HitInfo, result: Hurtbox.Result) -> void:
	var impact := impact_for(hit, result)
	var sound := hit.attack.hit_sound
	var frames := hit.attack.hit_stop_frames + impact.extra_stop
	match result:
		Hurtbox.Result.BLOCKED:
			sound = &"block"
		Hurtbox.Result.PARRIED:
			sound = &"parry"
			frames = parry_hit_stop_frames
		Hurtbox.Result.GUARD_BROKEN:
			sound = &"guard_break"
	if result != Hurtbox.Result.HIT:
		# Kalkan önde karşılar: çakış gövdenin ortasında değil, silahların değdiği yerde.
		at += Vector2(-hit.direction * guard_offset.x, guard_offset.y)
	AudioManager.play_at(sound, at)
	AudioManager.play_at(impact.stinger_sound, at)
	if _is_near_screen(at):
		hit_stop(frames)
		if impact.slow_time > 0.0:
			slow_motion(impact.slow_time, impact.slow_rate)
		shake(hit.attack.shake * impact.shake_scale)
		_kick = Vector2(hit.direction, -0.12) * hit.attack.shake * kick_ratio * impact.kick_scale
		punch_zoom(impact.zoom)
		AudioManager.duck(impact.duck_db, frames / 60.0 + impact.slow_time)
		rumble(impact.rumble, impact.rumble_time)
	# Blok ve parry kıvılcımları saldırana doğru sıçrar.
	var direction := hit.direction if result == Hurtbox.Result.HIT else -hit.direction
	var color := impact.tint if impact.tint.a > 0.0 else hit.blood
	_spawn_spark(parent, at, direction, color, impact)
	var field := debris(parent)
	if field == null:
		return
	var share := 1.0 if effects_level() > 0 else 0.4
	field.spray(at, direction, hit.blood, int(impact.drops * share), 0.8 + 0.2 * hit.attack.force)
	field.sparks(at, direction, spark_color, int(impact.sparks * share))


## Hafif < ağır < seren < öldüren < kritik < parry; boss'un ölümü hepsinin üstünde.
func impact_for(hit: HitInfo, result: Hurtbox.Result) -> ImpactData:
	match result:
		Hurtbox.Result.BLOCKED:
			return BLOCK
		Hurtbox.Result.PARRIED:
			return PARRY
		Hurtbox.Result.GUARD_BROKEN:
			return GUARD_BREAK
	if hit.is_boss_kill:
		return BOSS_KILL
	if hit.is_critical:
		return CRITICAL
	if hit.is_kill:
		return KILL
	return GLANCE if hit.is_glancing else FORCES[hit.attack.force]


func spawn_particles(parent: Node, at: Vector2, direction: int, color: Color, amount := 10) -> void:
	var field := debris(parent)
	if field != null:
		field.sparks(at, direction, color, amount)


## Ağır silahın toprağa inişi.
func slam(parent: Node, at: Vector2, strength: float) -> void:
	shake(strength)
	_kick = Vector2(0, strength * 0.8)
	rumble(Vector2(0.2, 0.6), 0.14)
	spawn_dust(parent, at, strength * 0.35)
	AudioManager.play_at(&"axe_ground", at)


## Yere çarpınca iki yana kalkan toz.
func spawn_dust(parent: Node, at: Vector2, power := 1.0) -> void:
	for side: int in [-1, 1]:
		puff(parent, at, side, 7, power)


## Adım, duruş ve takla tozu: verilen yöne savrulur.
func puff(parent: Node, at: Vector2, direction: int, amount: int, power := 1.0) -> void:
	var field := debris(parent)
	if field != null:
		field.dust(at, direction, dust_color, amount, clampf(power, 0.5, 2.0))


## Ölen düşmanın Kut'u oyuncuya akar. Yalnızca görüntü; Kut'u bölüm ekler.
func release_kut(parent: Node, at: Vector2, reward: int) -> void:
	var field := debris(parent)
	if field != null and reward > 0:
		field.release_kut(at, kut_color, clampi(roundi(reward / kut_per_mote), kut_motes.x, kut_motes.y))


## Dağılan boss'un içinden taşan son ışık.
func burst(parent: Node, at: Vector2, color: Color) -> void:
	_spawn_spark(parent, at, 1, color, BURST)
	shake(burst_shake)
	punch_zoom(BURST.zoom)
	rumble(BURST.rumble, BURST.rumble_time)
	var field := debris(parent)
	if field != null:
		for side: int in [-1, 1]:
			field.sparks(at, side, color, BURST.sparks)


## İlk vuruşta takılma olmasın: iz ve çakış bölüm açılırken gözle görülmeyecek kadar saydam çizilir.
func warm_up(parent: Node, attack: AttackData) -> void:
	if not parent.is_inside_tree():
		return
	debris(parent)
	var at: Vector2 = get_tree().get_first_node_in_group(&"player").global_position
	var spark := _spawn_spark(parent, at, 1, Color.WHITE, GLANCE, false)
	spark.modulate.a = 0.01
	var trail := HitTrail.new()
	trail.modulate.a = 0.01
	spark.add_child(trail)
	trail.follow(attack, 0.5, Color.WHITE, 0.4, 1)
	for id: StringName in [attack.hit_sound, &"block", &"parry", KILL.stinger_sound, CRITICAL.stinger_sound]:
		AudioManager.prepare(id)


func kut_arrived(collector: Node2D) -> void:
	collector.visual.pulse(kut_color, 0.4)


## Uçuşanların ortak düğümü; bölümle birlikte doğar ve silinir.
func debris(parent: Node) -> HitDebris:
	if is_instance_valid(_debris) and _debris.is_inside_tree() and not _debris.is_queued_for_deletion():
		return _debris
	if not parent.is_inside_tree():
		return null
	var player := get_tree().get_first_node_in_group(&"player")
	_debris = HitDebris.new()
	_debris.collector = player
	(player.get_parent() if player != null else parent).add_child(_debris)
	return _debris


## Parlayan şeyler karanlık bölümde de aynı parlasın diye ortam renginin tersi.
func ambient_gain() -> Vector3:
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if player == null:
		return Vector3.ONE
	var light := player.sight.color
	return Vector3(1.0 / maxf(light.r, 0.25), 1.0 / maxf(light.g, 0.25), 1.0 / maxf(light.b, 0.25))


## Soğuk ışıyan rengi (kut, han) bölümün kızıl ya da mavi ışığından kurtarır; saydamlık değişmez.
func unlit_color(color: Color) -> Color:
	var gain := ambient_gain()
	return Color(color.r * gain.x, color.g * gain.y, color.b * gain.z, color.a)


## 0 düşük, 1 orta, 2 yüksek. Görüntü ayarları yoksa yüksek sayılır.
func effects_level() -> int:
	var settings := get_node_or_null(^"/root/GraphicsSettings")
	return settings.effects if settings != null else 2


func _advance_slow_motion(delta: float) -> void:
	_is_held = false
	if _freeze_frames > 0:
		return
	if slow_hold < 1.0:
		_slow_step += slow_hold
		_is_held = _slow_step < 1.0
		if not _is_held:
			_slow_step -= 1.0
		return
	if _slow_left <= 0.0:
		return
	_slow_left -= delta
	_slow_step += lerpf(1.0, _slow_rate, clampf(_slow_left / _slow_time * 1.6, 0.0, 1.0))
	_is_held = _slow_step < 1.0
	if not _is_held:
		_slow_step -= 1.0


func _is_near_screen(at: Vector2) -> bool:
	var camera := get_viewport().get_camera_2d()
	if camera == null:
		return true
	var away := (at - camera.get_screen_center_position()).abs()
	return away.x <= screen_range.x and away.y <= screen_range.y


func _spawn_spark(parent: Node, at: Vector2, direction: int, color: Color, impact: ImpactData, has_light := true) -> HitSpark:
	var spark: HitSpark = SPARK.instantiate()
	spark.impact = impact
	spark.color = color
	spark.direction = direction
	spark.has_light = has_light and effects_level() > 0
	parent.add_child(spark)
	spark.global_position = at.round()
	return spark
