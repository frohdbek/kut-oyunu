class_name MoonCloud
extends Node2D
## Ayın önündeki bulut: düğümü ruhla çözülünce çekilir, bağlı ay basamakları (`steps`) sönmez olur.
## Süreli düğümle bağlanır (`SpiritSeal.hold_time`); süre bitince bulut geri gelir.

@export var steps: Array[Node2D] = []


func open(_instant := false) -> void:
	_hold(true)


func close() -> void:
	_hold(false)


func _hold(held: bool) -> void:
	for step: MoonStep in steps:
		step.hold(held)
	create_tween().tween_property($Sprite, "modulate:a", 0.0 if held else 1.0, 0.5)
