class_name AyakIzi
extends Node2D
## Kalabalığın bıraktığı ayak izleri ve sürüklenen dallar: düğümden doğuya `length` boyunca, hepsi aynı yöne.

@export var length := 600.0
@export var people := 7
@export var earth := Color(0.04, 0.03, 0.05, 0.85)
@export var rim := Color(0.72, 0.4, 0.26, 0.24) ## Ateşin değdiği kenar


func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(position.x) + people
	for i in people:
		var x := rng.randf() * 22.0
		var lane := lerpf(-1.0, -10.0, (i + 0.5) / people)
		var side := 1.0
		while x < length:
			side = -side
			var at := Vector2(x, lane + side * 1.1 + rng.randf_range(-0.5, 0.5)).round()
			draw_rect(Rect2(at, Vector2(6, 2)), earth)
			draw_rect(Rect2(at + Vector2(-2, 0), Vector2(1, 2)), earth) # Topuk
			draw_rect(Rect2(at + Vector2(0, 2), Vector2(6, 1)), rim)
			x += 17.0 + rng.randf_range(-2.0, 5.0)
	for i in int(length / 34.0): # Kırılıp basılmış dallar
		var at := Vector2(rng.randf() * length, rng.randf_range(-7.0, 1.0)).round()
		var way := Vector2(rng.randf_range(7.0, 17.0), rng.randf_range(-3.0, 3.0)).round()
		draw_line(at, at + way, Color(0.09, 0.06, 0.07), 2.0)
		draw_line(at + way * 0.5, at + way * 0.5 + Vector2(4, -5), Color(0.09, 0.06, 0.07), 1.0)
		if rng.randf() < 0.45:
			draw_rect(Rect2(at + way, Vector2(2, 1)), Color(1.0, 0.45, 0.13))
	for i in int(length / 13.0): # Sönmeyen közler
		var glow := rng.randf()
		draw_rect(Rect2(Vector2(rng.randf() * length, rng.randf_range(-9.0, 2.0)).round(), Vector2(1 + int(glow > 0.6), 1)),
				Color(0.75, 0.2, 0.09).lerp(Color(1.0, 0.62, 0.22), glow))
