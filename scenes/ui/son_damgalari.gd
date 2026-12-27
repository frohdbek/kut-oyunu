class_name SonDamgalari
extends Control
## Görülen sonların damgaları: dikilen taş, davul, taht, kopan ip. Görülen altındır, görülmeyen siliktir.
## Ana menüde hiç son görülmediyse çizilmez; ne olduklarını oyun söylemez.

const ORDER: Array[String] = ["alp", "kam", "han", "birakilan"]

@export var gap := 34.0
@export var seen_color := Color(0.96, 0.83, 0.43)
@export var unseen_color := Color(0.55, 0.52, 0.5, 0.3)
@export var hides_when_empty := false


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	visible = not hides_when_empty or not UI.endings_seen.is_empty()
	visibility_changed.connect(queue_redraw)


func _draw() -> void:
	for i in ORDER.size():
		var at := size * 0.5 + Vector2((i - (ORDER.size() - 1) * 0.5) * gap, 0)
		var color := seen_color if ORDER[i] in UI.endings_seen else unseen_color
		match ORDER[i]:
			"alp":
				draw_polyline(PackedVector2Array([at + Vector2(-5, 9), at + Vector2(-6, -5), at + Vector2(-1, -9), at + Vector2(5, -6), at + Vector2(6, 9)]), color, 1.5)
				draw_line(at + Vector2(-9, 9), at + Vector2(9, 9), color, 1.5)
			"kam":
				draw_arc(at, 9.0, 0.0, TAU, 24, color, 1.5)
				draw_line(at + Vector2(0, -8), at + Vector2(0, 8), color, 1.0)
				draw_line(at + Vector2(-6, -2), at + Vector2(6, -2), color, 1.0)
			"han":
				draw_polyline(PackedVector2Array([at + Vector2(-6, 9), at + Vector2(-6, -4), at + Vector2(0, -9), at + Vector2(6, -4), at + Vector2(6, 9)]), color, 1.5)
				draw_line(at + Vector2(-9, 2), at + Vector2(9, 2), color, 1.5)
			"birakilan": # Kopan ip, yukarıda giden ışık
				draw_polyline(PackedVector2Array([at + Vector2(0, 9), at + Vector2(-2, 5), at + Vector2(1, 2)]), color, 1.5)
				draw_polyline(PackedVector2Array([at + Vector2(-1, -1), at + Vector2(2, -3), at + Vector2(0, -5)]), color, 1.0)
				draw_arc(at + Vector2(0, -8), 2.2, 0.0, TAU, 12, color, 1.5)
