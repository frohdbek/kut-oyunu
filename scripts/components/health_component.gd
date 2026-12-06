class_name HealthComponent
extends Node
## Can. Oyuncu, düşman ve bosslarda ortak kullanılır.

signal changed(current: float, maximum: float)

@export var max_health := 100.0

var current := 0.0


func _ready() -> void:
	reset()


func reset() -> void:
	current = max_health
	changed.emit(current, max_health)


func take_damage(amount: float) -> void:
	current = maxf(current - amount, 0.0)
	changed.emit(current, max_health)


func is_empty() -> bool:
	return current <= 0.0


func heal(amount: float) -> void:
	current = minf(current + amount, max_health)
	changed.emit(current, max_health)
