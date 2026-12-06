class_name FlaskComponent
extends Node
## Kımız tulumu: sınırlı sayıda şifa, kutsal ağaçta dolar.

signal changed(charges: int)

@export var max_charges := 3
@export var heal_amount := 45.0

var charges := 0


func _ready() -> void:
	refill()


func refill() -> void:
	charges = max_charges
	changed.emit(charges)


func consume() -> void:
	charges -= 1
	changed.emit(charges)
