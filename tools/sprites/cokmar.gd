extends "res://tools/sprites/temir_kan.gd"
## Temir Kan'ın zincirinden boşalan çokmar başı.


func _init() -> void:
	super()
	frame_size = Vector2i(32, 32)
	foot = Vector2(16, 16)
	rest = {airborne = true}
	glow_colors = []


func fills_between() -> bool:
	return false


func fall_angle() -> float:
	return 0.0


func draw(canvas: Canvas, _p: Dictionary) -> void:
	club_head(canvas, Vector2.ZERO, 0.0)


func animations() -> Dictionary:
	return {Idle = {fps = 1.0, loop = true, frames = [rest]}}
