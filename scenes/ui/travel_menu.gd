class_name TravelMenu
extends CanvasLayer
## Kazık yolu: bağlı kazıklar arasında atlı yolculuk. Açıkken oyun durur.

signal chosen(post_id: String)

@onready var rows: VBoxContainer = %Rows
@onready var stay_button: Button = %StayButton

var _buttons: Array[Button] = []


func _ready() -> void:
	hide()
	stay_button.pressed.connect(close)


func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		AudioManager.play(&"ui_back")
		close()


func open(post: HitchingPost) -> void:
	for button in _buttons:
		button.queue_free()
	_buttons.clear()
	for id in post.destinations():
		var button := Button.new()
		button.text = HitchingPost.post_name(id)
		button.pressed.connect(_choose.bind(id))
		rows.add_child(button)
		rows.move_child(button, stay_button.get_index())
		_buttons.append(button)
	get_tree().paused = true
	show()
	(_buttons[0] if not _buttons.is_empty() else stay_button).grab_focus()
	UI.pop_in($Center)
	AudioManager.play(&"ui_open")


func close() -> void:
	hide()
	get_tree().paused = false


func _choose(post_id: String) -> void:
	hide()
	AudioManager.play(&"ui_select")
	chosen.emit(post_id)


func buttons() -> Array[Button]:
	return _buttons
