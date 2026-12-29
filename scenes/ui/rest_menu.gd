class_name RestMenu
extends CanvasLayer
## Kutsal ağaç menüsü: Kut harcayarak özellik yükseltme. Açıkken oyun durur.

var _player: Player

@onready var kut_label: Label = %KutLabel
@onready var leave_button: Button = %LeaveButton
@onready var buttons: Dictionary[StringName, Button] = {
	GameManager.VITALITY: %VitalityButton,
	GameManager.STRENGTH: %StrengthButton,
	GameManager.ENDURANCE: %EnduranceButton,
}


func _ready() -> void:
	hide()
	leave_button.pressed.connect(close)
	for attribute in buttons:
		buttons[attribute].pressed.connect(_on_attribute_pressed.bind(attribute))


func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		AudioManager.play(&"ui_back")
		close()


func open(player: Player) -> void:
	_player = player
	get_tree().paused = true
	_refresh()
	show()
	buttons[GameManager.VITALITY].grab_focus()
	UI.pop_in($Center)
	AudioManager.play(&"ui_open")


func close() -> void:
	hide()
	get_tree().paused = false


func _on_attribute_pressed(attribute: StringName) -> void:
	if not GameManager.try_level_up(attribute):
		return
	AudioManager.play(&"level_up")
	_player.restore()
	SaveManager.save_game()
	_refresh()


func _refresh() -> void:
	var cost := GameManager.level_up_cost()
	var progression := GameManager.PROGRESSION
	kut_label.text = tr("Kut: %d     Bedel: %d") % [GameManager.kut, cost]
	_show_row(GameManager.VITALITY, "Can",
			_player.health.max_health, progression.health_per_level)
	_show_row(GameManager.STRENGTH, "Güç (hasar %)",
			_player.hitbox.power * 100.0, progression.damage_per_level * 100.0)
	_show_row(GameManager.ENDURANCE, "Dayanıklılık",
			_player.stamina.max_stamina, progression.stamina_per_level)
	for button: Button in buttons.values():
		button.disabled = GameManager.kut < cost


func _show_row(attribute: StringName, title: String, value: float, step: float) -> void:
	buttons[attribute].text = tr("%s  Sv %d:  %d > %d") % [
		tr(title), GameManager.levels[attribute] + 1, roundi(value), roundi(value + step)]
