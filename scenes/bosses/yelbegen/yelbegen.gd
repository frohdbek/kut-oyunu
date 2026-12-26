class_name Yelbegen
extends Boss
## Derisi kılıcı zor geçirir. Soluğu (YelbegenBreath) başlar arasında gezer; ruh onu koparınca diz çöker.
## Faz 2: üç başı düşer, canı tam dolar ve iki katına çıkar; büyür, derisi kızıla döner, yaralar açılır.
## Kopan üç baş arenada diri kalır (SeveredHead). Topuz ve koşu yerine yeni hamleler; her birinin bir karşılığı vardır (OT-61):
## boyun yağmuru (Strike) son başı yere saplı bırakır, baş savurma (HeadThrow) geri vurulur, yer yaran (Crush) topuzu
## saplar ve deriyi açar, ay soluğunun (MoonBreath) ardından soluğu yeniden koparılabilir.

var phase := 1
var is_dark := false

var _combo := 0
var _bleed_left := 0.0
var _is_neck_hit := false
var _devour_cooldown_left := 0.0
var _dark_left := 0.0
var _whole_frames: SpriteFrames

@onready var breath: YelbegenBreath = $Breath


func _ready() -> void:
	_whole_frames = ($Visual/Sprite as AnimatedSprite2D).sprite_frames
	super()


func _physics_process(delta: float) -> void:
	super(delta)
	if GameFeel.is_frozen():
		return
	_devour_cooldown_left -= delta
	_bleed(delta)
	if is_dark:
		_dark_left -= delta
		if _dark_left <= 0.0:
			release_moon()


func form() -> int:
	return phase


func form_count() -> int:
	return 2


func boss_stats() -> YelbegenStats:
	return stats as YelbegenStats


func state() -> StringName:
	return state_machine.current.name


func wake() -> void:
	AudioManager.play_at(stats.alert_sound, global_position)
	state_machine.transition_to(&"Rise")


func think_time() -> float:
	var limits := boss_stats().think_time if phase == 1 else boss_stats().phase_two_think_time
	return randf_range(limits.x, limits.y)


func can_devour() -> bool:
	return phase == 2 and not is_dark and _devour_cooldown_left <= 0.0


func can_spew() -> bool:
	return is_dark and _dark_left <= boss_stats().dark_time - boss_stats().moon_delay


func moves(is_close: bool) -> Dictionary[StringName, float]:
	var data := boss_stats()
	if phase == 2:
		var options: Dictionary[StringName, float] = (data.phase_two_close if is_close else data.phase_two_far).duplicate()
		if nearest_head() == null:
			options.erase(&"HeadThrow")
		return options
	return data.close_moves if is_close else data.far_moves


func start_devour_cooldown() -> void:
	_devour_cooldown_left = boss_stats().devour_cooldown


func swallow_moon() -> void:
	is_dark = true
	_dark_left = boss_stats().dark_time
	hitbox.power = boss_stats().phase_two_power * boss_stats().dark_power
	visual.modulate = Color(1.15, 1.1, 1.35) # Ay karnında: deri soluk ışır
	AudioManager.play_at(&"yelbegen_gulp", global_position)


func release_moon() -> void:
	is_dark = false
	hitbox.power = 1.0 if phase == 1 else boss_stats().phase_two_power
	hitbox.tempo = 1.0 if phase == 1 else boss_stats().phase_two_tempo
	visual.modulate = Color.WHITE


func can_lose_breath() -> bool:
	return not is_dead() and not is_intangible and state() not in [&"Idle", &"Rise", &"Breathless", &"Stunned"]


## Oyuncunun ruhu soluğunu kopardı.
func lose_breath() -> void:
	stun_time = boss_stats().breathless_time
	if state() == &"Devour":
		stun_time += boss_stats().breathless_bonus
	release_moon()
	state_machine.transition_to(&"Breathless")
	is_ripped = true
	visual.tint = visual.ripped_tint
	visual.flash()


## Isırık hep aynı bitmez: birleşik vuruşlar sırayla değişir.
func current_combo() -> Array[AttackData]:
	var combos := boss_stats().phase_one_combos if phase == 1 else boss_stats().phase_two_combos
	if combos.is_empty():
		return super()
	var picked: Array[AttackData] = []
	picked.assign(combos[_combo % combos.size()])
	return picked


func start_attack_cooldown() -> void:
	super()
	_combo += 1


## Kükreyince arenanın ağaçları devden dışa doğru devrilir.
func fell_trees() -> void:
	var left := arena.clamp_x(-INF, -boss_stats().tree_reach)
	var right := arena.clamp_x(INF, -boss_stats().tree_reach)
	for tree: FallingTree in get_tree().get_nodes_in_group(&"falling_trees"):
		var x := tree.global_position.x
		if x >= left and x <= right:
			tree.fall(1 if x >= global_position.x else -1, absf(x - global_position.x) / 500.0)


func _raise_trees() -> void:
	for tree: FallingTree in get_tree().get_nodes_in_group(&"falling_trees"):
		tree.stand()


func _bleed(delta: float) -> void:
	_bleed_left -= delta
	if phase == 1 or is_dead() or _bleed_left > 0.0 or UI.is_calm():
		return
	_bleed_left = boss_stats().bleed_every
	var field := GameFeel.debris(get_parent())
	if field != null:
		field.spray(global_position + Vector2(randf_range(-26.0, 18.0), randf_range(-100.0, -55.0)), -facing, stats.blood_color, 3, 0.25)


func shed_heads() -> void:
	visual.set_frames(boss_stats().wounded_frames)
	_clear_heads()
	for offset: float in boss_stats().head_drops:
		var head: SeveredHead = boss_stats().head_scene.instantiate()
		arena.add_child(head)
		head.fall_from(global_position + Vector2(signf(offset) * 20.0, -100.0), Vector2(arena.clamp_x(global_position.x + offset, 26.0), _spawn_position.y))


func _clear_heads() -> void:
	for head: Node in get_tree().get_nodes_in_group(&"severed_heads"):
		head.queue_free()


## Savrulabilecek en yakın baş: yerde ve susturulmamış.
func nearest_head() -> SeveredHead:
	var best: SeveredHead = null
	for head: SeveredHead in get_tree().get_nodes_in_group(&"severed_heads"):
		if head.can_be_lifted() and (best == null
				or absf(head.global_position.x - global_position.x) < absf(best.global_position.x - global_position.x)):
			best = head
	return best


## Geri vurulan kendi başı çarptı: diz çöker, sıradaki vuruş kritiktir.
func struck_by_head() -> void:
	if is_dead() or is_intangible or state() == &"Breathless":
		return
	stun_time = boss_stats().head_stun
	release_moon()
	state_machine.transition_to(&"Breathless")
	is_ripped = true
	visual.flash()
	GameFeel.shake(6.0)
	AudioManager.play_at(&"guard_break", global_position)


## Yere saplı boyna inen vuruş: orada deri incedir.
func hit_neck(hit: HitInfo) -> Hurtbox.Result:
	_is_neck_hit = true
	var result := _receive_hit(hit)
	_is_neck_hit = false
	return result


## Topuzu yere saplıyken derisi gerilir, kılıcı tutmaz.
func is_club_stuck() -> bool:
	return state() == &"Crush" and hitbox.phase == Hitbox.Phase.RECOVERY


## Faz 2: dev büyür.
func swell() -> void:
	var tween := create_tween()
	tween.tween_property(visual, "size_scale", boss_stats().size_scale, 0.0 if UI.is_calm() else 1.2) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func spawn_waves() -> void:
	var at := arena.clamp_x(global_position.x + facing * boss_stats().wave_offset, 4.0)
	for side: int in [-1, 1]:
		var wave: GroundWave = boss_stats().wave_scene.instantiate()
		wave.direction = side
		wave.position = Vector2(at, _spawn_position.y) - arena.global_position
		arena.add_child(wave)
		wave.limit = Vector2(arena.clamp_x(-INF, 0.0), arena.clamp_x(INF, 0.0))


func reset() -> void:
	super()
	if arena == null or arena.is_defeated():
		return
	phase = 1
	is_ripped = false
	health.max_health = stats.max_health
	health.reset()
	visual.size_scale = 1.0
	_devour_cooldown_left = 0.0
	_raise_trees()
	_clear_heads()
	visual.set_frames(_whole_frames)
	breath.restore()
	release_moon()


func die() -> void:
	super()
	release_moon()
	_clear_heads()


func _receive_hit(hit: HitInfo) -> Hurtbox.Result:
	var is_open := state() in [&"Breathless", &"Stunned"]
	if not is_open and not _is_neck_hit and not is_club_stuck():
		hit.damage *= boss_stats().hide_ratio if phase == 1 else boss_stats().phase_two_hide_ratio
		hit.is_glancing = true
	elif is_ripped:
		# Diz çöktükten sonraki ilk vuruş kritiktir; bitirici vuruş da buna girer.
		hit.damage *= hit.critical_multiplier
		hit.is_critical = true
		is_ripped = false
	var result := super(hit)
	if phase == 1 and not is_dead() and health.current <= health.max_health * boss_stats().phase_two_ratio:
		phase = 2
		state_machine.transition_to(&"PhaseShift")
	return result


# Soluksuzken vuruşlar onu yerinden oynatmaz; açıklık süresi dolana kadar sürer.
func _react(hit: HitInfo) -> void:
	if state() != &"Breathless":
		super(hit)
