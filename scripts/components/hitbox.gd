class_name Hitbox
extends Area2D
## Bir AttackData'yı hazırlık → vuruş → toparlanma sırasıyla oynatır.
## Sahibinin saldırı durumu her karede advance() çağırır; bitince faz IDLE olur.

signal hit_resolved(result: Hurtbox.Result)

enum Phase { IDLE, WINDUP, ACTIVE, RECOVERY }

@export var hit_color := Color(0.7, 0.12, 0.14)
@export var block_color := Color(0.85, 0.66, 0.25)
@export var parry_color := Color(1.0, 0.97, 0.85)
@export var parry_hit_stop_frames := 6

var attack: AttackData
var phase := Phase.IDLE
var power := 1.0 ## Sahibinin kalıcı hasar çarpanı (Güç özelliği)
var damage_multiplier := 1.0 ## Tek saldırıya özel çarpan (şarj)
var critical_multiplier := 1.0

var _facing := 1
var _elapsed := 0.0
var _already_hit: Array[Hurtbox] = []
var _rect := RectangleShape2D.new()


func _ready() -> void:
	# Şekil kod içinde oluşturulur ki aynı sahnenin kopyaları onu paylaşmasın.
	$CollisionShape2D.shape = _rect


func start(new_attack: AttackData, facing: int) -> void:
	attack = new_attack
	damage_multiplier = 1.0
	_facing = facing
	_already_hit.clear()
	_rect.size = attack.size
	position = Vector2(attack.offset.x * facing, attack.offset.y)
	_set_phase(Phase.WINDUP)


func cancel() -> void:
	_set_phase(Phase.IDLE)


## hold_windup true iken hazırlık tamamlansa da vuruşa geçilmez (şarj için).
func advance(delta: float, hold_windup := false) -> void:
	if phase == Phase.IDLE:
		return
	_elapsed += delta
	match phase:
		Phase.WINDUP:
			if is_windup_done() and not hold_windup:
				_set_phase(Phase.ACTIVE)
		Phase.ACTIVE:
			_hit_overlapping()
			if phase == Phase.ACTIVE and _elapsed >= attack.active:
				_set_phase(Phase.RECOVERY)
		Phase.RECOVERY:
			if _elapsed >= attack.recovery:
				_set_phase(Phase.IDLE)


func is_windup_done() -> bool:
	return phase != Phase.WINDUP or _elapsed >= attack.windup


## Geçerli fazın 0–1 arası ilerlemesi (görseller için).
func progress() -> float:
	var duration := 0.0
	match phase:
		Phase.WINDUP:
			duration = attack.windup
		Phase.ACTIVE:
			duration = attack.active
		Phase.RECOVERY:
			duration = attack.recovery
	return clampf(_elapsed / duration, 0.0, 1.0) if duration > 0.0 else 1.0


func _set_phase(new_phase: Phase) -> void:
	phase = new_phase
	_elapsed = 0.0


func _hit_overlapping() -> void:
	for area in get_overlapping_areas():
		var hurtbox := area as Hurtbox
		if hurtbox == null or hurtbox in _already_hit:
			continue
		var hit := HitInfo.new()
		hit.attack = attack
		hit.damage = attack.damage * damage_multiplier * power
		hit.critical_multiplier = critical_multiplier
		hit.direction = _facing
		var result := hurtbox.receive(hit)
		# Takla ile sıyrılan hedef, dokunulmazlığı vuruş sürerken biterse yine vurulabilir.
		if result == Hurtbox.Result.IGNORED:
			continue
		_already_hit.append(hurtbox)
		_play_feedback(hurtbox, result)
		hit_resolved.emit(result)


func _play_feedback(hurtbox: Hurtbox, result: Hurtbox.Result) -> void:
	var contact := (global_position + hurtbox.global_position) * 0.5
	var color := hit_color
	var frames := attack.hit_stop_frames
	match result:
		Hurtbox.Result.BLOCKED:
			color = block_color
		Hurtbox.Result.PARRIED:
			color = parry_color
			frames = parry_hit_stop_frames
	GameFeel.hit_stop(frames)
	GameFeel.shake(attack.shake)
	# Blok ve parry kıvılcımları saldırana doğru sıçrar.
	var direction := _facing if result == Hurtbox.Result.HIT else -_facing
	GameFeel.spawn_particles(owner.get_parent(), contact, direction, color)
