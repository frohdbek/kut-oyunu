class_name GroundWave
extends Node2D
## Topuzun yerden yürüttüğü toprak dalgası: üstünden zıplanır. Dövüş alanının kenarında söner.

@export var speed := 165.0
@export var reach := 250.0 ## Bu kadar yol alınca söner, px
@export var height := 17.0
@export var ramp: Array[Color] = [Color("100c10"), Color("3a2c28"), Color("5d493a"), Color("8a7256")]

var direction := 1
var limit := Vector2(-INF, INF) ## Dünya koordinatında en sol ve en sağ x

var _travelled := 0.0

@onready var hazard: Hazard = $Hazard


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	position.x += direction * speed * delta
	_travelled += speed * delta
	hazard.strike(direction)
	queue_redraw()
	if _travelled >= reach or global_position.x < limit.x or global_position.x > limit.y:
		queue_free()


func _draw() -> void:
	var fade := clampf((reach - _travelled) / 50.0, 0.3, 1.0)
	for i in 7:
		var x := (i - 3) * 5.0
		var wobble := fposmod(sin((i + floorf(_travelled / 12.0)) * 12.9) * 43.7, 1.0)
		var tall := roundf(height * fade * (1.0 - absf(i - 3.0 - direction) * 0.2) * (0.75 + wobble * 0.4))
		if tall < 2.0:
			continue
		var lean := direction * 3.0
		var points := PackedVector2Array([Vector2(x - 4, 1), Vector2(x + lean, -tall), Vector2(x + 4, 1)])
		draw_colored_polygon(PackedVector2Array([Vector2(x - 6, 1), Vector2(x + lean, -tall - 2), Vector2(x + 6, 1)]), ramp[0])
		draw_colored_polygon(points, ramp[1 + i % 2])
		draw_line(Vector2(x + lean, -tall), Vector2(x + 2, -1), ramp[3], 1.0)
