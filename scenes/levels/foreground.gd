class_name Foreground
extends Parallax2D
## Kameraya yakın karaltılar. Yüzeyin ve yeraltının ön planı ayrıdır; bölüm geçişte birini söndürür.

@export var underground := false
@export var fade_time := 0.8

var _tween: Tween


func show_depth(is_deep: bool) -> void:
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "modulate:a", 1.0 if is_deep == underground else 0.0, fade_time)
