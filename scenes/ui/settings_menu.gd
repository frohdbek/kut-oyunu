class_name SettingsMenu
extends CanvasLayer
## Ayarlar: Ses, Görüntü ve Kontroller sekmeleri. Ana menüden ve duraklatmadan açılır.
## Sekmeler Q / E (LB / RB) ile, satırlar W / S ile gezilir; değerler A / D ile değişir ve anında saklanır.

signal closed

enum Page { SOUND, DISPLAY, CONTROLS }

const WAIT := 5.0 ## Yeni tuş bu kadar beklenir, sn

var page := Page.SOUND
var _awaited: Button ## Yeni tuşu beklenen düğme
var _wait_left := 0.0

@onready var panel: Control = $Center
@onready var tabs: Array[Button] = [%SoundTab, %DisplayTab, %ControlsTab]
@onready var pages: Array[Control] = [%SoundPage, %DisplayPage, %ControlsPage]
@onready var controls_grid: GridContainer = %ControlsGrid
@onready var reset_button: Button = %ResetKeys
@onready var hint_label: Label = %Hint
@onready var effects_button: EffectsButton = %EffectsButton


func _ready() -> void:
	hide()
	for i in tabs.size():
		tabs[i].pressed.connect(show_page.bind(i))
	for row in _rows():
		var target := row.get_child(1) as Control
		target.focus_entered.connect(_light_row.bind(row, true))
		target.focus_exited.connect(_light_row.bind(row, false))
	_fill_controls()
	reset_button.pressed.connect(_reset_keys)
	Keys.changed.connect(_show_keys)
	UI.device_changed.connect(_show_hint)
	UI.language_changed.connect(_show_keys)


func _process(delta: float) -> void:
	if _awaited == null:
		return
	_wait_left -= delta
	if _wait_left <= 0.0:
		_stop_waiting()


func _input(event: InputEvent) -> void:
	if not visible or ScreenFade.is_busy:
		return
	if _awaited != null:
		_take_key(event)
		return
	var handled := true
	if event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause"):
		close()
	elif event.is_action_pressed(&"ui_tab_prev"):
		show_page(posmod(page - 1, pages.size()), true)
	elif event.is_action_pressed(&"ui_tab_next"):
		show_page(posmod(page + 1, pages.size()), true)
	else:
		handled = false
	if handled:
		get_viewport().set_input_as_handled()


func open() -> void:
	show()
	show_page(Page.SOUND)
	UI.pop_in(panel)
	AudioManager.play(&"ui_open")


func close() -> void:
	if not visible:
		return
	hide()
	AudioManager.play(&"ui_back")
	closed.emit()


func show_page(index: int, with_sound := false) -> void:
	page = index as Page
	_stop_waiting()
	for i in pages.size():
		pages[i].visible = i == page
		tabs[i].set_pressed_no_signal(i == page)
	if with_sound:
		AudioManager.play(&"ui_tab")
	var first := _first_focus(pages[page]) if page != Page.CONTROLS else controls_grid.get_child(4) as Control
	if first != null:
		first.grab_focus()
	elif get_viewport().gui_get_focus_owner() != null:
		get_viewport().gui_get_focus_owner().release_focus()
	_show_hint()


func _first_focus(root: Control) -> Control:
	for child in root.get_children():
		if child is Control and child.focus_mode == Control.FOCUS_ALL and child.visible:
			return child
		if child is HBoxContainer:
			var inner := _first_focus(child)
			if inner != null:
				return inner
	return null


## Etiket ve ayardan oluşan satırlar: ayar seçilince etiket de altın renge döner.
func _rows() -> Array[HBoxContainer]:
	var found: Array[HBoxContainer] = []
	for root in pages:
		for child in root.get_children():
			if child is HBoxContainer and child.get_child_count() >= 2 and child.get_child(0) is Label:
				found.append(child)
	return found


func _light_row(row: HBoxContainer, lit: bool) -> void:
	(row.get_child(0) as Label).theme_type_variation = &"HeaderLabel" if lit else &""


## Her eylemin satırında iki düğme: klavye ve gamepad tuşu.
func _fill_controls() -> void:
	for header: String in ["Eylem", "Klavye", "Gamepad"]:
		controls_grid.add_child(_cell(header, &"HeaderLabel"))
	for action: String in Keys.ACTIONS:
		controls_grid.add_child(_cell(Keys.ACTIONS[action], &""))
		for device: int in Keys.Device.values():
			var button := Button.new()
			button.theme_type_variation = &"KeyButton"
			button.custom_minimum_size = Vector2(92, 0)
			button.clip_text = true
			button.set_meta(&"action", action)
			button.set_meta(&"device", device)
			button.pressed.connect(_await_key.bind(button))
			controls_grid.add_child(button)
	_show_keys()


func _key_buttons() -> Array[Button]:
	var found: Array[Button] = []
	for child in controls_grid.get_children():
		if child is Button:
			found.append(child)
	return found


func _show_keys() -> void:
	for button in _key_buttons():
		button.text = Keys.label(button.get_meta(&"action"), button.get_meta(&"device"))


func is_waiting() -> bool:
	return _awaited != null


func _await_key(button: Button) -> void:
	_awaited = button
	_wait_left = WAIT
	button.text = "tuşa bas..."
	_show_hint()


## Klavye düğmesi klavye ve fare, gamepad düğmesi gamepad bekler. Esc vazgeçer (Duraklat dışında).
func _take_key(event: InputEvent) -> void:
	get_viewport().set_input_as_handled()
	var action: String = _awaited.get_meta(&"action")
	if event is InputEventKey and event.physical_keycode == KEY_ESCAPE and action != "pause":
		if event.is_pressed():
			_stop_waiting()
		return
	if Keys.is_bindable(event, _awaited.get_meta(&"device")):
		Keys.bind(action, _awaited.get_meta(&"device"), event)
		AudioManager.play(&"ui_select")
		_stop_waiting()


func _stop_waiting() -> void:
	if _awaited == null:
		return
	_awaited = null
	_show_keys()
	_show_hint()


func _reset_keys() -> void:
	Keys.reset()
	AudioManager.play(&"ui_select")


func _cell(text: String, variation: StringName) -> Label:
	var label := Label.new()
	label.text = text
	label.theme_type_variation = variation
	label.add_theme_font_size_override(&"font_size", 9)
	return label


func _show_hint() -> void:
	if page == Page.CONTROLS:
		hint_label.text = "Yeni tuşa bas     Esc  vazgeç" if is_waiting() else UI.hint([["move", "seç"], ["accept", "tuşu değiştir"], ["tab", "sekme"], ["back", "geri"]])
	else:
		hint_label.text = UI.hint([["move", "seç"], ["adjust", "değiştir"], ["tab", "sekme"], ["back", "geri"]])
