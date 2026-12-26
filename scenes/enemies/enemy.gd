class_name Enemy
extends CharacterBody2D
## Düşmanların ortak tabanı. Davranış durumlarda, sayılar EnemyStats içinde.

signal died(enemy: Enemy)

@export var stats: EnemyStats
@export_enum("Sol:-1", "Sağ:1") var start_facing := -1
@export var look: SpriteFrames ## Doluysa sahnedeki çizimin yerine geçer (mağaranın Kalkanlı Gölgesi)
@export var music_slot := "" ## Boş değilse yoldaki dövüşün kendi müziği: `<yuva>_1`, `_2`, `_son` (RoadMusic)
@export var once_id := "" ## Boş değilse bir kez yenilir (mini boss): kayda geçer, bir daha doğmaz

var facing := -1
var target: Player
var is_ripped := false ## Kutu koparıldı; bitirici vuruşa açık
var stagger_scale := 1.0 ## Sıradaki Hurt durumunun süre çarpanı
var stun_time := 0.0 ## Sıradaki sersemlemeye özel süre; 0 ise EnemyStats.stun_duration

var _spawn_position: Vector2
var _poise_left := 0.0
var _poise_reset_left := 0.0
var _cooldown_left := 0.0
var _retreat_cooldown_left := 0.0
var _target_behind_for := 0.0

@onready var state_machine: StateMachine = $StateMachine
@onready var visual: SpriteVisual = $Visual
@onready var health: HealthComponent = $Health
@onready var hitbox: Hitbox = $Hitbox
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var floor_check: RayCast2D = $FloorCheck
@onready var health_bar: StatBar = get_node_or_null(^"HealthBar") # Bossların barı HUD'dadır.


func _ready() -> void:
	_spawn_position = global_position
	health.max_health = base_health()
	hitbox.warning = GameManager.rules().warning
	GameManager.difficulty_changed.connect(_on_difficulty_changed)
	if health_bar != null:
		health.changed.connect(health_bar.set_value)
	if look != null:
		visual.set_frames(look)
	hurtbox.handler = _receive_hit
	hitbox.hit_resolved.connect(_on_hit_resolved)
	state_machine.state_changed.connect(visual.play)
	state_machine.start()
	if not music_slot.is_empty():
		add_child(RoadMusic.new())
	reset()


## Zorluğa göre tam can.
func base_health() -> float:
	return stats.max_health * GameManager.rules().enemy_health


## Oyunun ortasında zorluk değişti: canın kalan payı korunur, uyarılar hemen uzar ya da kısalır.
func _on_difficulty_changed(health_ratio: float) -> void:
	hitbox.warning = GameManager.rules().warning
	health.max_health *= health_ratio
	health.current *= health_ratio
	health.changed.emit(health.current, health.max_health)


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	if target == null:
		target = get_tree().get_first_node_in_group(&"player")
	_cooldown_left -= delta
	_retreat_cooldown_left -= delta
	_target_behind_for = 0.0 if is_facing_target() else _target_behind_for + delta
	_poise_reset_left -= delta
	if _poise_reset_left <= 0.0:
		_poise_left = stats.poise
	velocity.y = minf(velocity.y + stats.gravity * delta, stats.max_fall_speed)
	state_machine.physics_update(delta)
	move_and_slide()
	visual.set_facing(facing)
	visual.set_motion(velocity.x * facing)
	visual.show_attack(hitbox)


## Başlangıç hâline döndürür (oyuncu ölünce, ileride ağaçta dinlenince).
func reset() -> void:
	if not once_id.is_empty() and GameManager.has_flag(defeat_flag()):
		_vanish()
		return
	state_machine.transition_to(&"Idle")
	global_position = _spawn_position
	velocity = Vector2.ZERO
	facing = start_facing
	_poise_left = stats.poise
	_cooldown_left = 0.0
	_retreat_cooldown_left = 0.0
	_target_behind_for = 0.0
	health.reset()
	_show_health_bar(false)
	show()
	set_physics_process(true)


func is_dead() -> bool:
	return health.is_empty()


## Alp'in yolunu keser mi? Yerde yatan ve kılık değiştirip bekleyen (Rise) kesmez.
func blocks_body() -> bool:
	var state := state_machine.current.name
	return stats.blocks_body and can_process() and not is_dead() and state != &"Fallen" \
			and not (state == &"Idle" and state_machine.has_node(^"Rise"))


func body_size() -> Vector2:
	return ($CollisionShape2D.shape as RectangleShape2D).size


func die() -> void:
	if state_machine.current.name == &"Dead":
		return
	health.take_damage(health.current)
	_show_health_bar(false)
	state_machine.transition_to(&"Dead")
	AudioManager.play_at(stats.death_sound, global_position)
	if not once_id.is_empty():
		GameManager.set_flag(defeat_flag())
	died.emit(self)


## Bir kez yenilen düşmanın kayıt adı: `<bölüm>:<once_id>`. Ödüller `Pickup.needs_flag` ile buna bağlanır.
func defeat_flag() -> String:
	return "%s:%s" % [owner.scene_file_path if owner != null else "", once_id]


## Yenilmiş tek düşman: görünmez, çarpışmaz, düşman sayılmaz.
func _vanish() -> void:
	remove_from_group(&"enemies")
	hide()
	set_physics_process(false)
	process_mode = Node.PROCESS_MODE_DISABLED
	$CollisionShape2D.set_deferred(&"disabled", true)


func can_be_ripped() -> bool:
	return (
		stats.can_be_ripped
		and not is_dead()
		and state_machine.has_node(^"Stunned")
		and state_machine.current.name not in [&"Stunned", &"Fallen"]
	)


## Oyuncunun ruhu kutunu koparır: kalkanı düşer, sıradaki vuruş kritik olur.
func rip_kut(duration: float) -> void:
	velocity.x = 0.0
	stun_time = duration
	state_machine.transition_to(&"Stunned")
	is_ripped = true
	visual.tint = visual.ripped_tint
	visual.flash()


## Saldırı durumunun sırayla yapacağı vuruşlar. Bosslar faza göre değiştirir.
func current_combo() -> Array[AttackData]:
	return stats.combo


func can_sense_target(distance: float) -> bool:
	if target == null or target.is_dead():
		return false
	var offset := target.global_position - global_position
	return absf(offset.x) <= distance and absf(offset.y) <= stats.vertical_range


## Fark etme uzaklığı, px. Kara tilki börkü (`stealth`) kısaltır.
func notice_range() -> float:
	return stats.detection_range * (1.0 - minf(target.talisman_total(&"stealth"), 0.8) if target != null else 1.0)


func can_attack() -> bool:
	return _cooldown_left <= 0.0 and is_facing_target() and is_in_attack_position(1.0)


## Hedef saldırı menzilinin verilen oranı içinde ve (gerekiyorsa) görüş hattında mı?
func is_in_attack_position(range_ratio: float) -> bool:
	if not can_sense_target(stats.attack_range * range_ratio):
		return false
	return not stats.needs_line_of_sight or _has_line_of_sight()


func should_retreat() -> bool:
	return (
		stats.retreat_range > 0.0
		and _retreat_cooldown_left <= 0.0
		and can_sense_target(stats.retreat_range)
	)


func start_retreat_cooldown() -> void:
	_retreat_cooldown_left = stats.retreat_cooldown


## Hedefi fark edince çağrılır; sürüsünü de uyandırır.
func notice_target() -> void:
	AudioManager.play_at(stats.alert_sound, global_position)
	state_machine.transition_to(&"Rise" if state_machine.has_node(^"Rise") else &"Chase")
	for other: Enemy in get_tree().get_nodes_in_group(&"enemies"):
		if (
			other.stats == stats
			and other.state_machine.current.name == &"Idle"
			and other.global_position.distance_to(global_position) <= stats.pack_radius
		):
			other.state_machine.transition_to(&"Chase")


func start_attack_cooldown() -> void:
	_cooldown_left = stats.attack_cooldown + randf() * stats.cooldown_variance


func face_target() -> void:
	if not is_facing_target() and _target_behind_for >= stats.turn_delay:
		facing = -facing
		_target_behind_for = 0.0


func is_facing_target() -> bool:
	if target == null:
		return true
	# Tam üst üsteyken sürekli dönmesin diye küçük pay.
	return (target.global_position.x - global_position.x) * facing > -4.0


## AttackData.projectile'ı hedefe doğru fırlatır.
func shoot(attack: AttackData) -> void:
	var projectile: Projectile = attack.projectile.instantiate()
	projectile.position = position + Vector2(attack.offset.x * facing, attack.offset.y)
	get_parent().add_child(projectile)
	var direction := target.hurtbox.global_position - projectile.global_position
	if direction.x * facing <= 0.0:
		direction = Vector2(facing, 0)
	projectile.launch(attack, direction)


## Baktığı yöne yürür. Uçurum veya duvar varsa durur ve false döner.
func walk_forward(delta: float, speed := stats.move_speed) -> bool:
	floor_check.position.x = absf(floor_check.position.x) * facing
	floor_check.force_raycast_update()
	if not floor_check.is_colliding():
		apply_friction(delta)
		return false
	velocity.x = facing * speed
	return not (is_on_wall() and get_wall_normal().x * facing < 0.0)


func apply_friction(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, stats.friction * delta)


func _receive_hit(hit: HitInfo) -> Hurtbox.Result:
	if is_dead():
		return Hurtbox.Result.IGNORED
	if _guards_against(hit):
		if state_machine.current.name == &"Idle":
			notice_target()
		if hit.attack.breaks_guard:
			_break_guard(hit)
			return Hurtbox.Result.GUARD_BROKEN
		return Hurtbox.Result.BLOCKED
	var was_stunned := state_machine.current.name == &"Stunned"
	health.take_damage(hit.damage * (hit.critical_multiplier if was_stunned else 1.0))
	_show_health_bar(true)
	hit.blood = stats.blood_color
	hit.is_critical = hit.is_critical or (was_stunned and hit.critical_multiplier > 1.0)
	hit.is_kill = is_dead()
	hit.is_boss_kill = is_dead() and self is Boss
	visual.take_hit(hit)
	if is_dead():
		_throw(hit)
		die()
		return Hurtbox.Result.HIT
	if state_machine.current.name == &"Fallen":
		return Hurtbox.Result.HIT # Yerde yatan yeniden savrulmaz.
	_poise_left -= hit.attack.poise_damage
	_poise_reset_left = stats.poise_reset_time
	if _poise_left <= 0.0 or was_stunned:
		_poise_left = stats.poise
		_react(hit)
	elif state_machine.current.name == &"Idle":
		# Arkadan vurulan düşman uyanır.
		facing = -hit.direction
		notice_target()
	return Hurtbox.Result.HIT


func _break_guard(hit: HitInfo) -> void:
	visual.jolt(hit.direction, hit.attack.force)
	velocity.x = hit.direction * hit.attack.knockback
	stun_time = stats.guard_break_stun
	state_machine.transition_to(&"Stunned")


## Davul kalkanın ardındakini de sarsar: ilk vuruşta saldırısı kesilir (`drops` yok), sonrakinde kalkanı düşer.
func rattle(drops: bool) -> void:
	if not stats.guards_front or is_dead() or state_machine.current.name in [&"Stunned", &"Fallen"]:
		return
	stagger_scale = 1.0
	stun_time = stats.guard_break_stun
	state_machine.transition_to(&"Stunned" if drops else &"Hurt")


## Duruşu kırılan düşmanın darbenin gücüne göre tepkisi.
func _react(hit: HitInfo) -> void:
	_throw(hit)
	if hit.attack.force == AttackData.Force.LAUNCH and state_machine.has_node(^"Fallen"):
		facing = -hit.direction
		state_machine.transition_to(&"Fallen")
		return
	stagger_scale = 1.0 if hit.attack.force == AttackData.Force.LIGHT else stats.heavy_stagger
	state_machine.transition_to(&"Hurt")


func _throw(hit: HitInfo) -> void:
	velocity.x = hit.direction * hit.attack.knockback
	if hit.attack.force == AttackData.Force.LAUNCH and state_machine.has_node(^"Fallen"):
		velocity.y = -stats.launch_speed


func _show_health_bar(shown: bool) -> void:
	if health_bar != null:
		health_bar.visible = shown


func _guards_against(hit: HitInfo) -> bool:
	return (
		stats.guards_front
		and hit.attack.can_be_blocked
		and hit.direction != facing
		and state_machine.current.name not in [&"Hurt", &"Stunned", &"Fallen"]
	)


func _has_line_of_sight() -> bool:
	var query := PhysicsRayQueryParameters2D.create(
			hurtbox.global_position, target.hurtbox.global_position, collision_mask)
	return get_world_2d().direct_space_state.intersect_ray(query).is_empty()


func _on_hit_resolved(result: Hurtbox.Result) -> void:
	if result == Hurtbox.Result.PARRIED:
		velocity.x = 0.0
		state_machine.transition_to(&"Stunned")
