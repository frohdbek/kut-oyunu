class_name Hitbox
extends Area2D
## Bir AttackData'yı hazırlık → vuruş → toparlanma sırasıyla oynatır.
## Sahibinin saldırı durumu her karede advance() çağırır; bitince faz IDLE olur.

signal hit_resolved(result: Hurtbox.Result)

enum Phase { IDLE, WINDUP, ACTIVE, RECOVERY }

var attack: AttackData
var phase := Phase.IDLE
var power := 1.0 ## Sahibinin kalıcı hasar çarpanı (Güç özelliği)
var boost := 1.0 ## Süreli hasar çarpanı (sarf eşyaları)
var damage_multiplier := 1.0 ## Tek saldırıya özel çarpan (şarj)
var critical_multiplier := 1.0
var warning := 1.0 ## Hazırlık bu kadar uzun sürer (düşmanlarda zorluk)
var tempo := 1.0 ## Hazırlık ve toparlanma bu kadar hızlı geçer (öfkelenen boss)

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
	AudioManager.play_at(attack.windup_sound, global_position)


func cancel() -> void:
	_set_phase(Phase.IDLE)


## Vuruş sekince (kalkana çarpınca) doğrudan toparlanmaya geçer.
func interrupt() -> void:
	if phase == Phase.ACTIVE:
		_set_phase(Phase.RECOVERY)


## hold_windup true iken hazırlık tamamlansa da vuruşa geçilmez (şarj için).
func advance(delta: float, hold_windup := false) -> void:
	if phase == Phase.IDLE:
		return
	_elapsed += delta * (1.0 if phase == Phase.ACTIVE else tempo) / (warning if phase == Phase.WINDUP else 1.0)
	match phase:
		Phase.WINDUP:
			if is_windup_done() and not hold_windup:
				_set_phase(Phase.ACTIVE)
				AudioManager.play_at(attack.swing_sound, global_position)
		Phase.ACTIVE:
			if attack.projectile == null:
				_hit_overlapping()
			if phase == Phase.ACTIVE and _elapsed >= attack.active:
				_set_phase(Phase.RECOVERY)
		Phase.RECOVERY:
			if _elapsed >= attack.recovery:
				_set_phase(Phase.IDLE)


func is_windup_done() -> bool:
	return phase != Phase.WINDUP or _elapsed >= attack.windup


func windup_left() -> float:
	return (attack.windup - _elapsed) * warning / tempo


## Bu saldırı birine değdi mi?
func has_connected() -> bool:
	return not _already_hit.is_empty()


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
		hit.damage = attack.damage * damage_multiplier * power * boost
		hit.critical_multiplier = critical_multiplier
		hit.direction = _facing
		if attack.radial:
			hit.direction = 1 if hurtbox.global_position.x >= global_position.x else -1
		var result := hurtbox.receive(hit)
		# Takla ile sıyrılan hedef, dokunulmazlığı vuruş sürerken biterse yine vurulabilir.
		if result == Hurtbox.Result.IGNORED:
			continue
		_already_hit.append(hurtbox)
		var contact := (global_position + hurtbox.global_position) * 0.5
		GameFeel.play_hit(owner.get_parent(), contact, hit, result)
		hit_resolved.emit(result)
