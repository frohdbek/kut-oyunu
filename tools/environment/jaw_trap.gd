extends "res://tools/environment/prop.gd"
## Demir kapan: dişli iki çene, ortada yay tablası, yanda zincir.


func _init() -> void:
	super()
	frame_size = Vector2i(40, 24)
	foot = Vector2(20, 22)


func animations() -> Dictionary:
	return {
		Idle = {fps = 1.0, loop = true, frames = [pose({close = 0.0})]},
		Snap = {fps = 30.0, loop = false, frames = [pose({close = 0.5}), pose({close = 1.0}), pose({close = 0.92})]},
	}


func draw(canvas: Canvas, p: Dictionary) -> void:
	for i in 5:
		canvas.dot(Vector2(13 + i, -1 - i % 2), METAL[2])
	canvas.merged([[Vector2(-4, -1), Vector2(4, -1), 1.4, 1.4]], METAL, METAL[0])
	for side: float in [-1.0, 1.0]:
		var angle := lerpf(80.0, 12.0, p.close) * side
		var direction := Vector2.UP.rotated(deg_to_rad(angle))
		var inward := direction.orthogonal() * -side
		var hinge := Vector2(side * 1.5, -1)
		canvas.capsule(hinge, hinge + direction * 12.0, 1.3, 1.1, METAL)
		for i in 4:
			var root := hinge + direction * (3.0 + i * 2.8)
			canvas.line(root, root - inward * 3.2, Palette.STEEL[2])
		canvas.dot(hinge + direction * 11.0, Palette.STEEL[3])
