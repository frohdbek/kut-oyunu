extends "res://tools/sprites/alp_govde.gd"
## Çomak taşıyan alp. Saldırılar kılıcınkilerdir; elde eğri başlı çoban çomağı durur.

const Club := preload("res://tools/sprites/club.gd")


func _blade(canvas: Canvas, hand: Vector2, angle: float) -> void:
	Club.draw(canvas, hand, blade_direction(angle))
