class_name NalIzi
extends Node2D
## Yola basılmış nal izleri: düğümden doğuya `length` boyunca. `way` -1 alp'in akşam bıraktığı, 1 kaçan yılkınınki.
## İzler yolun üst yüzeyinde, zeminin çizgisinin gerisinde durur.

@export var length := 600.0
@export_enum("Batıya:-1", "Doğuya:1") var way := -1
@export var horses := 1 ## Sürüde izler üst üste biner, toprak yarılır
@export var stride := 34.0
@export var earth := Color(0.05, 0.04, 0.07, 0.85)
@export var rim := Color(0.5, 0.5, 0.66, 0.2) ## Ayın değdiği kenar


func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(position.x) + horses
	for horse in horses:
		var x := rng.randf() * stride
		var lane := lerpf(-3.0, -11.0, (horse + 0.5) / horses) if horses > 1 else -6.0
		while x < length:
			for hoof in 4: # Dörtnal: dört nal bir arada, sonra boşluk
				var at := Vector2(x + hoof * 5.0, lane + (1.5 if hoof % 2 else -1.5) + rng.randf_range(-0.6, 0.6)).round()
				draw_rect(Rect2(at, Vector2(4, 2)), earth)
				draw_rect(Rect2(at + Vector2(3 if way > 0 else 0, 0), Vector2(1, 2)), Color(earth, 0.0))
				draw_rect(Rect2(at + Vector2(0, 2), Vector2(4, 1)), rim)
				if rng.randf() < 0.35 * horses: # Arkaya atılan topak
					draw_rect(Rect2(at + Vector2(-way * rng.randf_range(5.0, 9.0), rng.randf_range(-3.0, 0.0)), Vector2(2, 1)), Color(earth, 0.7))
			x += stride + 20.0 + rng.randf_range(-3.0, 5.0)
