class_name AnimatedProp
extends AnimatedSprite2D
## Sürekli oynayan çevre nesnesi. Rastgele kareden başlar ki yan yana duranlar aynı anda kıpırdamasın.


func _ready() -> void:
	play(&"Idle")
	set_frame_and_progress(randi() % sprite_frames.get_frame_count(&"Idle"), randf())
