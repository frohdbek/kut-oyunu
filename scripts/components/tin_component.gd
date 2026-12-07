class_name TinComponent
extends Node
## Tin: ruhun bedenden ayrı kalma gücü. Ruh dışarıdayken azalır, bedendeyken ve vurdukça dolar.

signal changed(current: float, maximum: float)

@export var max_tin := 100.0
@export var regen_rate := 9.0 ## Ruh bedendeyken saniyede dolan miktar
@export var leave_minimum := 30.0 ## Bundan azken bedenden ayrılınamaz

var current := 0.0
var is_draining := false


func _ready() -> void:
	reset()


func _physics_process(delta: float) -> void:
	if not is_draining and current < max_tin:
		gain(regen_rate * delta)


func reset() -> void:
	current = max_tin
	changed.emit(current, max_tin)


func can_leave() -> bool:
	return current >= leave_minimum


func gain(amount: float) -> void:
	current = minf(current + amount, max_tin)
	changed.emit(current, max_tin)


func drain(amount: float) -> void:
	current = maxf(current - amount, 0.0)
	changed.emit(current, max_tin)


func is_empty() -> bool:
	return current <= 0.0
