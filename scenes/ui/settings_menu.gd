class_name SettingsMenu
extends CanvasLayer
## Ayarlar: Ses, Görüntü ve Kontroller sekmeleri. Ana menüden ve duraklatmadan açılır.
## Sekmeler Q / E (LB / RB) ile, satırlar W / S ile gezilir; değerler A / D ile değişir ve anında saklanır.

signal closed

enum Page { SOUND, DISPLAY, CONTROLS }

## Kontroller sekmesindeki tablo: eylem, klavye, gamepad.
const CONTROLS := [
	["Hareket", "A / D", "Sol çubuk"],
	["Zıpla", "Space", "A"],
	["Basamaktan in", "S + Space", "Aşağı + A"],
	["Takla / koş", "Shift (kısa / basılı)", "B (kısa / basılı)"],
	["Hafif / ağır saldırı", "J / K", "X / Y"],
	["Blok / parry", "L", "LB"],
	["Kımız", "R", "RB"],
	["Kemerdeki eşya", "1 / 2 / 3 / 4", "LB + yön tuşları"],
	["Ruhunu ayır / kut birliği", "Q / O", "LT / Sol çubuğa bas"],
	["Silah değiştir", "F", "Sağ ok"],
	["Büyü / değiştir (tut: çember)", "C / V", "RT / Sol ok"],
	["Heybe / harita", "I / M", "Select / Sağ çubuk"],
	["Etkileşim, ata bin", "E", "Yukarı ok"],
	["Atı çağır (bozkırda)", "H", "Aşağı ok"],
	["Duraklat", "Esc", "Start"],
	["Menü sekmesi", "Q / E", "LB / RB"],
]

var page := Page.SOUND

@onready var panel: Control = $Center
@onready var tabs: Array[Button] = [%SoundTab, %DisplayTab, %ControlsTab]
@onready var pages: Array[Control] = [%SoundPage, %DisplayPage, %ControlsPage]
@onready var controls_grid: GridContainer = %ControlsGrid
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
	UI.device_changed.connect(_show_hint)


func _input(event: InputEvent) -> void:
	if not visible or ScreenFade.is_busy:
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
	for i in pages.size():
		pages[i].visible = i == page
		tabs[i].set_pressed_no_signal(i == page)
	if with_sound:
		AudioManager.play(&"ui_tab")
	var first := _first_focus(pages[page])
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


func _fill_controls() -> void:
	for header: String in ["Eylem", "Klavye", "Gamepad"]:
		controls_grid.add_child(_cell(header, &"HeaderLabel"))
	for row: Array in CONTROLS:
		for i in 3:
			controls_grid.add_child(_cell(row[i], &"StatLabel" if i > 0 else &""))


func _cell(text: String, variation: StringName) -> Label:
	var label := Label.new()
	label.text = text
	label.theme_type_variation = variation
	label.add_theme_font_size_override(&"font_size", 8)
	return label


func _show_hint() -> void:
	if page == Page.CONTROLS:
		hint_label.text = UI.hint([["tab", "sekme"], ["back", "geri"]])
	else:
		hint_label.text = UI.hint([["move", "seç"], ["adjust", "değiştir"], ["tab", "sekme"], ["back", "geri"]])
