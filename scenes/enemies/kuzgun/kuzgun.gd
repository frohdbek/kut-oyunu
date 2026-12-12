class_name Kuzgun
extends Enemy
## Kuzgun: Bayterek'in çürüyen dallarının kara kuşu. Alp'in tepesinde süzülür; kanatlarını kaldırıp uyarır,
## sonra dalar (parry edilir). Değerse başa konup gagalar, gözü oyar: ekranın kenarı kararır. Takla silkeler.
## Kutu koparılınca yere düşüp çırpınır. Ölünce, sersemleyince ve sendelerken yerçekimine teslim olur.

@export var dive_attack: AttackData
@export var feather_attack: AttackData ## Boşsa tüy atmaz
@export var feather_count := 1
@export var feather_spread := 14.0 ## Tüylerin arasındaki açı, derece
@export var volley_every := 2 ## Kaç dalışta bir tüy atar
@export var hover_height := 64.0 ## Alp'in ne kadar üstünde süzülür
@export var hover_offset := 36.0 ## Alp'in ne kadar gerisinde süzülür
@export var dive_speed := 260.0
@export var peck_time := 1.6 ## Başta kalma süresi, sn
@export var peck_every := 0.4
@export var peck_damage := 6.0
@export var blind_time := 2.5

enum Mode { HOVER, DIVE, PERCH }

var mode := Mode.HOVER

var _dive_direction := Vector2.ZERO
var _dive_floor := 0.0
var _perch_left := 0.0
var _peck_left := 0.0
var _noticed := false
var _attacks := 0


func _ready() -> void:
	super()
	hitbox.hit_resolved.connect(_on_dive_hit)


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	if target == null:
		target = get_tree().get_first_node_in_group(&"player")
	_cooldown_left -= delta
	var state := state_machine.current.name
	if state in [&"Dead", &"Stunned", &"Hurt"]:
		_land_mode()
		velocity.y = minf(velocity.y + stats.gravity * delta, stats.max_fall_speed)
		state_machine.physics_update(delta)
		move_and_slide()
		visual.set_facing(facing)
		visual.show_attack(hitbox)
		return
	_watch()
	match mode:
		Mode.HOVER:
			_hover(delta)
		Mode.DIVE:
			_dive(delta)
		Mode.PERCH:
			_perch(delta)
	visual.set_facing(facing)
	visual.set_motion(velocity.length())
	visual.show_attack(hitbox)
	if mode == Mode.PERCH:
		visual.sprite.play(&"Perch")


func reset() -> void:
	super()
	mode = Mode.HOVER
	_noticed = false
	hitbox.cancel()


func is_perched() -> bool:
	return mode == Mode.PERCH


func _watch() -> void:
	if target == null or target.is_dead():
		_noticed = false
		return
	# Boss savaşına karışmaz, yuvasına döner
	for other: BossArena in get_tree().get_nodes_in_group(&"boss_arenas"):
		if other.is_fighting:
			if _noticed:
				_noticed = false
				state_machine.transition_to(&"Idle")
			return
	var distance := target.global_position.distance_to(global_position)
	if not _noticed and distance <= stats.detection_range:
		_noticed = true
		AudioManager.play_at(stats.alert_sound, global_position)
		state_machine.transition_to(&"Chase")
	elif _noticed and distance > stats.lose_range:
		_noticed = false
		state_machine.transition_to(&"Idle")


func _hover(delta: float) -> void:
	var goal := _spawn_position
	if _noticed:
		var side := -1.0 if target.global_position.x < global_position.x else 1.0
		goal = target.global_position + Vector2(-side * hover_offset, -hover_height)
		facing = 1 if side > 0.0 else -1
	if hitbox.phase != Hitbox.Phase.IDLE and hitbox.attack == feather_attack:
		_loose(delta)
		return
	if hitbox.phase == Hitbox.Phase.WINDUP:
		velocity = velocity.move_toward(Vector2(0, -12), 400.0 * delta)
		global_position += velocity * delta
		hitbox.advance(delta)
		if hitbox.phase == Hitbox.Phase.ACTIVE:
			mode = Mode.DIVE
			_dive_direction = ((target.global_position + Vector2(0, -24)) - global_position).normalized()
			_dive_floor = target.global_position.y
			facing = 1 if _dive_direction.x >= 0.0 else -1
		return
	var away := goal - global_position
	velocity = away.limit_length(stats.move_speed) if away.length() > 3.0 else Vector2.ZERO
	global_position += velocity * delta # Uçan kuş dallara takılmaz
	if _noticed and away.length() < 20.0 and _cooldown_left <= 0.0 and dive_attack != null:
		_attacks += 1
		var throws := feather_attack != null and _attacks % (volley_every + 1) == 0
		hitbox.start(feather_attack if throws else dive_attack, facing)


## Olduğu yerde kanat kaldırır, tüylerini yelpaze gibi savurur.
func _loose(delta: float) -> void:
	velocity = velocity.move_toward(Vector2.ZERO, 400.0 * delta)
	global_position += velocity * delta
	var was_windup := hitbox.phase == Hitbox.Phase.WINDUP
	hitbox.advance(delta)
	if was_windup and hitbox.phase == Hitbox.Phase.ACTIVE:
		var from := global_position + Vector2(0, -16)
		Feather.volley(self, from, feather_attack, (target.hurtbox.global_position - from).normalized(), feather_count, feather_spread)
	if hitbox.phase == Hitbox.Phase.IDLE:
		start_attack_cooldown()


func _dive(delta: float) -> void:
	velocity = _dive_direction * dive_speed
	global_position += velocity * delta
	hitbox.advance(delta)
	if mode != Mode.DIVE:
		return
	if hitbox.phase == Hitbox.Phase.IDLE or global_position.y >= _dive_floor:
		hitbox.cancel()
		mode = Mode.HOVER
		start_attack_cooldown()


func _on_dive_hit(result: Hurtbox.Result) -> void:
	if result != Hurtbox.Result.HIT or mode != Mode.DIVE or target == null:
		return
	hitbox.cancel()
	mode = Mode.PERCH
	_perch_left = peck_time
	_peck_left = peck_every
	state_machine.transition_to(&"Chase")
	if target.has_method("blind"):
		target.blind(blind_time)


func _perch(delta: float) -> void:
	velocity = Vector2.ZERO
	global_position = target.global_position + Vector2(-facing * 2.0, -40)
	_perch_left -= delta
	_peck_left -= delta
	if _peck_left <= 0.0:
		_peck_left = peck_every
		target.health.take_damage(peck_damage)
		AudioManager.play_at(&"hit", global_position)
	# Takla atan alp kuşu silkeler
	if _perch_left <= 0.0 or target.is_invulnerable or target.is_dead():
		_leave_perch()


func _leave_perch() -> void:
	mode = Mode.HOVER
	velocity = Vector2(-facing * 120.0, -160.0)
	start_attack_cooldown()


func _land_mode() -> void:
	if mode != Mode.HOVER:
		hitbox.cancel()
	mode = Mode.HOVER
