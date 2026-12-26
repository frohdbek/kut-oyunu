class_name RiddleMenu
extends CanvasLayer
## Yayuçı'nın soru menüsü: sorular sırayla gelir, ilk yanlış sözde biter. Açıkken oyun durur.
## Geri tuşu sormadan bırakır; cevap sayılmaz.

signal finished(right: bool)
signal closed ## Cevaplı ya da cevapsız kapandı

var _questions: Array[RiddleQuestion] = []
var _index := 0
var _buttons: Array[Button] = []

@onready var rows: VBoxContainer = %Rows
@onready var question_label: Label = %QuestionLabel
@onready var count_label: Label = %CountLabel


func _ready() -> void:
	hide()


func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		AudioManager.play(&"ui_back")
		close()


func open(questions: Array[RiddleQuestion]) -> void:
	_questions = questions
	_index = 0
	get_tree().paused = true
	show()
	_show_question()
	UI.pop_in($Center)
	AudioManager.play(&"ui_open")


func close() -> void:
	hide()
	get_tree().paused = false
	closed.emit()


func buttons() -> Array[Button]:
	return _buttons


func choose(answer: int) -> void:
	if answer != _questions[_index].right:
		close()
		finished.emit(false)
		return
	_index += 1
	if _index < _questions.size():
		_show_question()
		return
	close()
	finished.emit(true)


func _show_question() -> void:
	for button in _buttons:
		button.queue_free()
	_buttons.clear()
	var question := _questions[_index]
	count_label.text = "%d / %d" % [_index + 1, _questions.size()]
	question_label.text = question.text
	for i in question.answers.size():
		var button := Button.new()
		button.text = question.answers[i]
		button.pressed.connect(choose.bind(i))
		rows.add_child(button)
		_buttons.append(button)
	_buttons[0].grab_focus()
