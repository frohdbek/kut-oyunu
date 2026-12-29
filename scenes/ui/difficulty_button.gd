class_name DifficultyButton
extends Button
## Duraklatma menüsündeki zorluk satırı: sağ / sol değiştirir, basmak sıradakine geçer. Hemen işler, kayda geçer.


func _ready() -> void:
	pressed.connect(func() -> void: GameManager.set_difficulty(posmod(GameManager.difficulty + 1, GameManager.RULES.size())))
	GameManager.difficulty_changed.connect(func(_health: float) -> void: refresh())
	visibility_changed.connect(refresh)
	UI.language_changed.connect(refresh)
	refresh()


func _gui_input(event: InputEvent) -> void:
	for action: StringName in [&"ui_left", &"ui_right"]:
		if event.is_action_pressed(action):
			accept_event()
			GameManager.set_difficulty(clampi(GameManager.difficulty + (1 if action == &"ui_right" else -1), 0, GameManager.RULES.size() - 1))
			AudioManager.play(&"ui_select")


func refresh() -> void:
	text = tr("Zorluk:  ‹ %s ›") % tr(GameManager.rules().display_name)
