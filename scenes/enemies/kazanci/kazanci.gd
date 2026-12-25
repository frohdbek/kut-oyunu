class_name Kazanci
extends Enemy
## Tepegöz'ün aşçısı. Yakındakini kepçenin çanağıyla kendine çeker, ardından kazana daldırıp yüzüne kaynar çorba savurur.
## Uzaktakinin önüne kazanı döker.
## Kutu koparılınca kazan elinden kayar: çorba ayağının dibine dökülür, bir daha dökemez; savuracak çorbası da kalmaz,
## çektiğine koç başıyla tos vurur (`bare_combo`).

@export var pour_attack: AttackData
@export var bare_combo: Array[AttackData] = [] ## Kazansızken
@export var melee_range := 40.0 ## Bundan yakındaysa kepçe, uzaktaysa çorba
@export var pour_cooldown := 5.0 ## İki döküş arası en az, sn

@export var pot_frames: Array[SpriteFrames] = [] ## Kazan sayısına göre çizim: 0, 1, 2

var has_pot := true

var _pour_left := 0.0
var _combo: Array[AttackData] = []


func _physics_process(delta: float) -> void:
	if not GameFeel.is_frozen():
		_pour_left -= delta
	super(delta)


func reset() -> void:
	super()
	has_pot = true
	_pour_left = 0.0
	_show_pots(pot_frames.size() - 1)


func current_combo() -> Array[AttackData]:
	return _combo if not _combo.is_empty() else stats.combo


## Saldırıya geçerken hangi vuruşları yapacağını o anda seçer; saldırı boyunca değişmez.
func can_attack() -> bool:
	if not super():
		return false
	if _can_pour() and not _is_close():
		_combo = [pour_attack]
		_pour_left = pour_cooldown
	else:
		_combo = stats.combo
		if not has_pot and not bare_combo.is_empty():
			_combo = bare_combo
	return true


func is_in_attack_position(range_ratio: float) -> bool:
	var distance := stats.attack_range if _can_pour() else melee_range
	if not can_sense_target(distance * range_ratio):
		return false
	return not stats.needs_line_of_sight or _has_line_of_sight()


func rip_kut(duration: float) -> void:
	super(duration)
	if has_pot:
		has_pot = false
		_show_pots(0)
		var spill: BoilingSpill = pour_attack.projectile.instantiate()
		spill.position = position + Vector2(-8 * facing, 0)
		get_parent().add_child(spill)
		spill.launch(pour_attack, Vector2(facing, 0))


func _show_pots(count: int) -> void:
	if count >= 0 and count < pot_frames.size():
		visual.set_frames(pot_frames[count])


func _can_pour() -> bool:
	return has_pot and pour_attack != null and _pour_left <= 0.0


func _is_close() -> bool:
	return target != null and absf(target.global_position.x - global_position.x) <= melee_range
