class_name KokDugumu
extends Node2D
## Hanın zincirindeki tek düğüm; ruh ona SpiritSeal'e uzandığı gibi uzanır. Çizimi ve sözü KokHan'dadır.

var han: KokHan
var witness := 0


func _ready() -> void:
	add_to_group(&"spirit_seals")


func can_be_untied() -> bool:
	return not han.is_free and (not Taniklar.is_found(witness) or Taniklar.is_complete())


func untie() -> void:
	han.touch(witness)
