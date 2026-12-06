class_name Hazard
extends Area2D
## Değen herkese vuran alan; oyuncu da düşman da olabilir. Tuzaklar strike() çağırır,
## `continuous` ise kendisi sürekli vurur (kazıklar).

@export var attack: AttackData
@export var continuous := false
@export var repeat_delay := 0.8 ## Aynı hedefe yeniden vurma aralığı, sn

var _time := 0.0
var _last_hits: Dictionary[Hurtbox, float] = {}


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	_time += delta
	if continuous:
		strike()


func has_target() -> bool:
	return get_overlapping_areas().any(func(area: Area2D) -> bool: return area is Hurtbox)


## direction 0 ise vuruş hedefi alanın ortasından dışarı iter.
func strike(direction := 0) -> void:
	for area in get_overlapping_areas():
		var hurtbox := area as Hurtbox
		if hurtbox == null or _time - _last_hits.get(hurtbox, -INF) < repeat_delay:
			continue
		var hit := HitInfo.new()
		hit.attack = attack
		hit.damage = attack.damage
		hit.direction = direction
		if direction == 0:
			hit.direction = 1 if hurtbox.global_position.x >= global_position.x else -1
		var result := hurtbox.receive(hit)
		if result == Hurtbox.Result.IGNORED:
			continue
		_last_hits[hurtbox] = _time
		GameFeel.play_hit(get_parent(), hurtbox.global_position, hit, result)
