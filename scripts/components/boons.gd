class_name Boons
extends Node
## Sarf eşyalarının süreli etkileri: yavaş dolan can, hızlı dolan stamina, artan hasar.
## Aynı etki yeniden verilince süresi baştan başlar. Dinlenince, dirilince ve ölünce biter.

signal guard_struck(direction: int) ## Aba Töz bir darbe taşıdı; yön darbenin gittiği yön

var heal_rate := 0.0
var heal_left := 0.0
var stamina_left := 0.0
var power_left := 0.0
var guard_left := 0.0 ## Aba Töz
var guard_ratio := 0.0
var guard_charges := 0 ## Ayının taşıyacağı darbe

var _stamina: StaminaComponent
var _health: HealthComponent
var _hitbox: Hitbox


func setup(health: HealthComponent, stamina: StaminaComponent, hitbox: Hitbox) -> void:
	_health = health
	_stamina = stamina
	_hitbox = hitbox


func apply(item: ConsumableData) -> void:
	if item.heal_over > 0.0 and item.heal_time > 0.0:
		heal_rate = item.heal_over / item.heal_time
		heal_left = item.heal_time
	if item.boost_time > 0.0 and not is_equal_approx(item.stamina_boost, 1.0):
		_stamina.boost = item.stamina_boost
		stamina_left = item.boost_time
	if item.boost_time > 0.0 and not is_equal_approx(item.power_boost, 1.0):
		_hitbox.boost = item.power_boost
		power_left = item.boost_time


## Aba Töz: süre ya da darbe hakkı bitene kadar gelen hasar azalır, alp sendelenmez.
func guard(ratio: float, duration: float, charges: int) -> void:
	guard_ratio = ratio
	guard_charges = charges
	guard_left = duration


func is_guarded() -> bool:
	return guard_left > 0.0 and guard_charges > 0


func spend_guard(direction: int) -> void:
	guard_charges -= 1
	guard_struck.emit(direction)


func clear() -> void:
	guard_left = 0.0
	heal_left = 0.0
	stamina_left = 0.0
	power_left = 0.0
	if _stamina != null:
		_stamina.boost = 1.0
		_hitbox.boost = 1.0


func is_active() -> bool:
	return heal_left > 0.0 or stamina_left > 0.0 or power_left > 0.0 or guard_left > 0.0


func _physics_process(delta: float) -> void:
	if _health == null or GameFeel.is_frozen():
		return
	guard_left -= delta
	if heal_left > 0.0:
		heal_left -= delta
		if not _health.is_empty():
			_health.heal(heal_rate * delta)
	if stamina_left > 0.0:
		stamina_left -= delta
		if stamina_left <= 0.0:
			_stamina.boost = 1.0
	if power_left > 0.0:
		power_left -= delta
		if power_left <= 0.0:
			_hitbox.boost = 1.0
