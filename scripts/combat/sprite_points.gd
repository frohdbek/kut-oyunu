class_name SpritePoints
extends Resource
## Bir çizimin her karesindeki bir noktanın (göz, el) ayak noktasına göre yeri, sağa bakarken.
## Çizim aracı üretir; oyun kodu animasyon ve kareye göre okur.

@export var frames: Dictionary[StringName, PackedVector2Array] = {}


func point(animation: StringName, frame: int, fallback := Vector2.ZERO) -> Vector2:
	var points: PackedVector2Array = frames.get(animation, PackedVector2Array())
	if points.is_empty():
		return fallback
	return points[clampi(frame, 0, points.size() - 1)]
