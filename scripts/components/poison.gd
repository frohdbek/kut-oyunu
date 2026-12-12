class_name Poison
extends Node
## Zehir (ağu): süresi boyunca canı yavaş yavaş götürür. Yeni vuruş süreyi baştan başlatır, üst üste binmez.
## Kımız içince, dinlenince ve dirilince geçer; takılar hafifletir (`TalismanData.poison_resist`).

signal changed(seconds_left: float) ## Her saniye başı ve bitince; 0 ise zehir yok
signal drained_out ## Zehir son canı da götürdü

@export var tick := 0.5 ## Canın düştüğü aralık, sn
@export var color := Color(0.45, 0.85, 0.3)

var left := 0.0
var rate := 0.0 ## Saniyede giden can

var _tick_left := 0.0
var _shown := 0

@onready var _health: HealthComponent = get_parent().get_node(^"Health")


func infect(total: float, duration: float) -> void:
	if total <= 0.0 or duration <= 0.0:
		return
	rate = maxf(rate, total / duration) if is_active() else total / duration
	left = maxf(left, duration)
	_tick_left = tick
	_announce()


func cure() -> void:
	left = 0.0
	rate = 0.0
	_announce()


func is_active() -> bool:
	return left > 0.0


func _physics_process(delta: float) -> void:
	if not is_active() or GameFeel.is_frozen():
		return
	left -= delta
	_tick_left -= delta
	if _tick_left <= 0.0:
		_tick_left += tick
		_health.take_damage(rate * tick)
		get_parent().visual.pulse(color, 0.7)
		if _health.is_empty():
			cure()
			drained_out.emit()
			return
	if left <= 0.0:
		cure()
	elif ceili(left) != _shown:
		_announce()


func _announce() -> void:
	_shown = ceili(maxf(left, 0.0))
	changed.emit(maxf(left, 0.0))
