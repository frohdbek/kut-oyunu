class_name GroundShadow
extends RayCast2D
## Karakterin ayak altındaki gölge: zeminde kalır, havadayken küçülüp solar.

@export var half_width := 11.0
@export var color := Color(0.0, 0.01, 0.03, 0.5)
@export var max_height := 70.0

var _height := -1.0


func _ready() -> void:
	# Karakterin çiziminden önce çizilsin diye ilk çocuk olarak konur.
	position = Vector2(0, -4)
	target_position = Vector2(0, max_height + 4.0)
	hit_from_inside = false


func _physics_process(_delta: float) -> void:
	var height := get_collision_point().y - global_position.y - 4.0 if is_colliding() else max_height
	if not is_equal_approx(height, _height):
		_height = height
		queue_redraw()


func _draw() -> void:
	var near := clampf(1.0 - _height / max_height, 0.0, 1.0)
	if _height < 0.0 and _height < -4.0 or near <= 0.0:
		return
	for layer: Array in [[1.0, 0.45], [0.66, 0.55]]:
		var half := Vector2(half_width * lerpf(0.55, 1.0, near), 3.4) * float(layer[0])
		for y in range(-ceili(half.y), ceili(half.y) + 1):
			var across := 1.0 - pow(y / half.y, 2.0)
			if across > 0.0:
				var width := roundf(half.x * sqrt(across))
				draw_rect(Rect2(-width, roundf(_height + 5.0) + y, width * 2.0, 1.0), Color(color, color.a * layer[1] * near))
