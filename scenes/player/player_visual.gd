class_name PlayerVisual
extends Node2D
## Geçici dikdörtgen görsel. Gerçek sprite gelince yalnızca bu sahne parçası değişir:
## play / set_facing / set_invulnerable aynı kalır, içleri AnimatedSprite2D'ye yönlendirilir.

@export var roll_scale := Vector2(1.1, 0.55)
@export var invulnerable_tint := Color(0.95, 0.78, 0.35)

var _facing := 1
var _width := 1.0


func play(animation: StringName) -> void:
	scale.y = roll_scale.y if animation == &"Roll" else 1.0
	_width = roll_scale.x if animation == &"Roll" else 1.0
	_apply_width()


func set_facing(direction: int) -> void:
	_facing = direction
	_apply_width()


func set_invulnerable(active: bool) -> void:
	modulate = invulnerable_tint if active else Color.WHITE


func _apply_width() -> void:
	scale.x = _width * _facing
