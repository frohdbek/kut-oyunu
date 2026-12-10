class_name KaraKus
extends Boss
## Kara Kuş: Bayterek'in tepesindeki gök kuşu. Kökü satan boyu suçlu görür, alp'i de boyuyla yargılar.
## Havada tüyü kılıcı geçirmez (`air_ratio`); yuvadaki yavruların kara düğümünü ruh çözünce ana yavrusuna iner,
## yerde diz çöker: deri açılır, ilk vuruş kritiktir. Alp'in tepesinde süzülür, dalar (parry edilir),
## yerdeyken kanatla savurur. Can yarıya inince fırtına başlar: dalışların arasında yelpaze gibi tüy atar.

@export var dive_attack: AttackData
@export var wing_attack: AttackData
@export var feather_attack: AttackData
@export var hover_height := 104.0
@export var hover_offset := 72.0
@export var dive_speed := 320.0
@export var air_ratio := 0.2 ## Havadayken vuruşun geçen payı
@export var kneel_time := 5.0 ## Yavrusuna inen ananın yerde kaldığı süre
@export var feather_count := 5
@export var feather_spread := 12.0

enum Mode { HOVER, DIVE, WING }

var mode := Mode.HOVER
var phase := 1

var _dive_direction := Vector2.ZERO
var _dive_floor := 0.0
var _attacks := 0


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
	if is_grounded():
		if mode != Mode.HOVER:
			hitbox.cancel()
		mode = Mode.HOVER
		velocity.y = minf(velocity.y + stats.gravity * delta, stats.max_fall_speed)
		state_machine.physics_update(delta)
		move_and_slide()
		visual.set_facing(facing)
		if state == &"Stunned":
			visual.sprite.play(&"Landed")
		return
	match mode:
		Mode.HOVER:
			_hover(delta)
		Mode.DIVE:
			_dive(delta)
	if phase == 1 and health.current <= health.max_health * 0.5:
		phase = 2
		arena.set_rage(true)
	visual.set_facing(facing)
	visual.set_motion(velocity.length())
	visual.show_attack(hitbox)


func reset() -> void:
	super()
	mode = Mode.HOVER
	phase = 1
	_attacks = 0
	hitbox.cancel()


## Yerde (yavrusuna inmiş, sendelemiş ya da ölmüş): yerçekimine teslim olur, kılıç tam işler.
func is_grounded() -> bool:
	return state_machine.current.name in [&"Dead", &"Stunned", &"Hurt"]


## Ruh bir yavrunun düğümünü çözdü: ana yavrusuna iner, diz çöker.
func descend() -> void:
	if is_dead():
		return
	hitbox.cancel()
	mode = Mode.HOVER
	velocity = Vector2(0, 60)
	stun_time = kneel_time
	state_machine.transition_to(&"Stunned")
	visual.flash()
	AudioManager.play_at(stats.alert_sound, global_position)


func can_be_ripped() -> bool:
	return false


func _receive_hit(hit: HitInfo) -> Hurtbox.Result:
	if not is_grounded():
		hit.damage *= air_ratio
	return super(hit)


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
				_volley()
		if hitbox.phase == Hitbox.Phase.IDLE and mode == Mode.HOVER:
			start_attack_cooldown()
		return
	var away := goal - global_position
	velocity = away.limit_length(stats.move_speed) if away.length() > 3.0 else Vector2.ZERO
	global_position += velocity * delta
	if away.length() < 28.0 and _cooldown_left <= 0.0:
		_attacks += 1
		var attack := dive_attack
		if phase == 2 and _attacks % 2 == 0 and feather_attack != null:
			attack = feather_attack
		hitbox.start(attack, facing)
		AudioManager.play_at(attack.windup_sound, global_position)


func _dive(delta: float) -> void:
	velocity = _dive_direction * dive_speed
	global_position += velocity * delta
	hitbox.advance(delta)
	if mode != Mode.DIVE:
		return
	if hitbox.phase == Hitbox.Phase.IDLE or global_position.y >= _dive_floor:
		hitbox.cancel()
		mode = Mode.HOVER
		# Dibe inen kuş kanatlarıyla savurur
		if wing_attack != null and absf(target.global_position.x - global_position.x) < 64.0:
			hitbox.start(wing_attack, facing)
			AudioManager.play_at(wing_attack.windup_sound, global_position)
		else:
			start_attack_cooldown()


func _volley() -> void:
	var aim := (target.hurtbox.global_position - global_position).normalized()
	for i in feather_count:
		var feather: Projectile = feather_attack.projectile.instantiate()
		feather.position = position + Vector2(0, -30)
		get_parent().add_child(feather)
		var offset := (i - (feather_count - 1) * 0.5) * feather_spread
		feather.launch(feather_attack, aim.rotated(deg_to_rad(offset)))
