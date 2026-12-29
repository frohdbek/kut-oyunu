class_name LanguageButton
extends Button
## Dil satırı: sağ / sol ya da basmak öbür dile geçer. Anında işler ve saklanır; kayda dokunmaz.
## Yazının iki dilde olması, dili bilmeyenin de satırı bulabilmesi içindir.


func _ready() -> void:
	auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	pressed.connect(_choose.bind(1))
	UI.language_changed.connect(_refresh)
	_refresh()


func _gui_input(event: InputEvent) -> void:
	for action: StringName in [&"ui_left", &"ui_right"]:
		if event.is_action_pressed(action):
			accept_event()
			_choose(1 if action == &"ui_right" else -1)
			AudioManager.play(&"ui_select")


func _choose(step: int) -> void:
	UI.set_language(UI.LANGUAGES[posmod(UI.LANGUAGES.find(UI.language) + step, UI.LANGUAGES.size())])


func _refresh() -> void:
	text = ("Dil / Language:  ‹ %s ›" if UI.language == "tr" else "Language / Dil:  ‹ %s ›") % UI.LANGUAGE_NAMES[UI.language]
