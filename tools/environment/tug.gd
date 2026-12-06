extends "res://tools/environment/prop.gd"
## Tuğ: tepesi altın, at kılı püsküllü sancak direği. Rüzgârda savrulur.


func _init() -> void:
	super()
	frame_size = Vector2i(52, 96)
	foot = Vector2(22, 94)


func animations() -> Dictionary:
	return waves(8, 8.0)


func draw(canvas: Canvas, p: Dictionary) -> void:
	canvas.merged([[Vector2(0, 0), Vector2(0, -78), 1.6, 1.2]], TIMBER, TIMBER[0])
	for y in range(8, 70, 11):
		canvas.line(Vector2(-1, -y), Vector2(1, -y - 2), RED[2], true)
	var ring := Vector2(0, -74)
	for i in 9:
		var t := i / 8.0
		var root := ring + Vector2(lerpf(-4.5, 4.5, t), 1)
		var hair := strand(root, Vector2(0.28 + t * 0.12, 1.0), 25.0 + (i % 3) * 4.0, 7, p.wave + t * 0.4, 3.2)
		canvas.merged(chain_capsules(hair, 1.7, 0.5), [CHAR[0], CHAR[0], CHAR[1], CHAR[3]], CHAR[0])
	for i in 2:
		var ribbon := strand(ring + Vector2(3 - i * 6, 2), Vector2(0.6, 0.85), 22.0 - i * 5.0, 6, p.wave + 0.3 + i * 0.3, 3.0)
		canvas.merged(chain_capsules(ribbon, 1.3, 0.9), RED, RED[0])
	canvas.merged([[ring + Vector2(-5, 0), ring + Vector2(5, 0), 1.7, 1.7]], BRASS, BRASS[0])
	canvas.ellipse(Vector2(0, -80), Vector2(2.6, 2.6), BRASS)
	# Hilal ve mızrak ucu
	canvas.merged([[Vector2(-4.5, -88), Vector2(-3, -84), 0.7, 1.2], [Vector2(-3, -84), Vector2(3, -84), 1.2, 1.2], [Vector2(3, -84), Vector2(4.5, -88), 1.2, 0.7]], BRASS, BRASS[0])
	canvas.merged([[Vector2(0, -84), Vector2(0, -90), 1.1, 0.5]], BRASS, BRASS[0])
