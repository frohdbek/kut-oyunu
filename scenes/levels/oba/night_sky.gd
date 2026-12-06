extends Node2D
## Ekrana sabit gece göğü: renk kuşakları, yıldızlar ve ay.

@export var screen_size := Vector2(480, 270)
@export var top_color := Color(0.035, 0.045, 0.1)
@export var horizon_color := Color(0.13, 0.13, 0.23)
@export var bands := 9
@export var star_count := 70
@export var star_color := Color(0.75, 0.77, 0.86)
@export var moon_position := Vector2(372, 58)
@export var moon_radius := 17.0
@export var moon_color := Color(0.87, 0.83, 0.73)


func _draw() -> void:
	var band_height := ceilf(screen_size.y / bands)
	for i in bands:
		var color := top_color.lerp(horizon_color, float(i) / (bands - 1))
		draw_rect(Rect2(0, i * band_height, screen_size.x, band_height), color)
	var random := RandomNumberGenerator.new()
	random.seed = 7
	for i in star_count:
		var at := Vector2(random.randi_range(0, int(screen_size.x)), random.randi_range(0, 170))
		draw_rect(Rect2(at, Vector2.ONE), Color(star_color, random.randf_range(0.25, 0.9)))
	draw_circle(moon_position, moon_radius * 1.7, Color(moon_color, 0.05))
	draw_circle(moon_position, moon_radius * 1.3, Color(moon_color, 0.07))
	draw_circle(moon_position, moon_radius, moon_color)
	draw_circle(moon_position + Vector2(-5, -4), 3.0, moon_color.darkened(0.13))
	draw_circle(moon_position + Vector2(6, 5), 4.0, moon_color.darkened(0.1))
