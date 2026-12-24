class_name SmithMenu
extends CanvasLayer
## Demircinin örs menüsü: sahip olunan her silah bir satır; kademesi, bedeli. Açıkken oyun durur.

@onready var weapon_grid: GridContainer = %Weapons ## İki sütun: altı silahla da ekrana sığar
@onready var leave_button: Button = %LeaveButton
@onready var stock_label: Label = %StockLabel
@onready var info_label: Label = %InfoLabel

const PRICE := "Her kademe Kut ve bir kara polad ister."

var _smith: TarkanUsta
var _player: Player
var _weapons: Array[WeaponData] = []
var _buttons: Array[Button] = []


func _ready() -> void:
	hide()
	leave_button.pressed.connect(close)


func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		AudioManager.play(&"ui_back")
		close()


func open(smith: TarkanUsta, player: Player) -> void:
	_smith = smith
	_player = player
	for button in _buttons:
		weapon_grid.remove_child(button)
		button.queue_free()
	_buttons.clear()
	_weapons.clear()
	for weapon in player.owned_weapons():
		var button := Button.new()
		button.icon = weapon.icon
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(_upgrade.bind(weapon, button))
		weapon_grid.add_child(button)
		_buttons.append(button)
		_weapons.append(weapon)
	info_label.text = PRICE
	_refresh()
	get_tree().paused = true
	show()
	(_buttons[0] if not _buttons.is_empty() else leave_button).grab_focus()
	UI.pop_in($Center)
	AudioManager.play(&"ui_open")


func close() -> void:
	hide()
	get_tree().paused = false


func buttons() -> Array[Button]:
	return _buttons


func _upgrade(weapon: WeaponData, button: Button) -> void:
	if _smith.upgrade(weapon, _player):
		AudioManager.play(&"hit_heavy")
		info_label.text = "%s artık +%d." % [weapon.display_name, GameManager.weapon_level(weapon.id)]
	else:
		AudioManager.play(&"ui_back")
		var cost := _smith.cost_of(weapon, _player)
		if cost < 0:
			info_label.text = "Bundan iyisini dövemem."
		elif GameManager.goods_count(TarkanUsta.POLAD) <= 0:
			info_label.text = "Kara polad getir."
		else:
			info_label.text = "Kut'un yetmiyor."
	_refresh()
	button.grab_focus()


func _refresh() -> void:
	stock_label.text = "Kut  %d     Kara polad  %d" % [GameManager.kut, GameManager.goods_count(TarkanUsta.POLAD)]
	for i in _buttons.size():
		var weapon := _weapons[i]
		var level := GameManager.weapon_level(weapon.id)
		var cost := _smith.cost_of(weapon, _player)
		_buttons[i].text = "%s +%d  %s" % [weapon.display_name, level, "en üst" if cost < 0 else "→ +%d  %d Kut" % [level + 1, cost]]
