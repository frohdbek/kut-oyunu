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
	set_charges(max_charges)


func consume() -> void:
	set_charges(charges - 1)


func set_charges(amount: int) -> void:
	charges = amount
	changed.emit(charges)
