extends CanvasLayer
## Sahneler arasında kararma geçişi. Geçiş sürerken tuşlar menülere ve dünyaya ulaşmaz.

@export var duration := 0.35

var is_busy := false

var _black := ColorRect.new()


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_black.color = Color.BLACK
	_black.set_anchors_preset(Control.PRESET_FULL_RECT)
	_black.modulate.a = 0.0
	_black.hide()
	add_child(_black)


func _input(_event: InputEvent) -> void:
	if is_busy:
		get_viewport().set_input_as_handled()


## Ekranı karartır, sahneyi değiştirir, duraklatmayı kaldırır ve yeniden açar.
func change_scene(path: String) -> void:
	if is_busy:
		return
	is_busy = true
	_black.show()
	await _fade_to(1.0)
	var error := get_tree().change_scene_to_file(path)
	if error == OK:
		await get_tree().scene_changed
	else:
		push_error("Sahne açılamadı: %s (%s)" % [path, error_string(error)])
	get_tree().paused = false
	await _fade_to(0.0)
	_black.hide()
	is_busy = false


func _fade_to(alpha: float) -> void:
	var tween := create_tween()
	tween.tween_property(_black, "modulate:a", alpha, duration)
	await tween.finished
