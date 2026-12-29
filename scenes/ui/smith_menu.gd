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
	_link_rows()
	_refresh()
	get_tree().paused = true
	show()
	(_buttons[0] if not _buttons.is_empty() else leave_button).grab_focus()
	UI.pop_in($Center)
	AudioManager.play(&"ui_open")


## Yön tuşları iki sütunda komşu satıra gider; son sıranın altı Ayrıl, onun altı ilk satırdır.
func _link_rows() -> void:
	var columns := weapon_grid.columns
	var count := _buttons.size()
	for i in count:
		var button := _buttons[i]
		var row := i - i % columns
		button.focus_neighbor_left = _buttons[row if i > row else mini(row + columns, count) - 1].get_path()
		button.focus_neighbor_right = _buttons[i + 1 if i + 1 < mini(row + columns, count) else row].get_path()
		button.focus_neighbor_top = (_buttons[i - columns] if i >= columns else leave_button).get_path()
		button.focus_neighbor_bottom = (_buttons[i + columns] if i + columns < count else leave_button).get_path()
		button.focus_next = (_buttons[i + 1] if i + 1 < count else leave_button).get_path()
		button.focus_previous = (_buttons[i - 1] if i > 0 else leave_button).get_path()
	if count > 0:
		leave_button.focus_neighbor_top = _buttons[-1].get_path()
		leave_button.focus_neighbor_bottom = _buttons[0].get_path()


func close() -> void:
	hide()
	get_tree().paused = false


func buttons() -> Array[Button]:
	return _buttons


func _upgrade(weapon: WeaponData, button: Button) -> void:
	if _smith.upgrade(weapon, _player):
		AudioManager.play(&"hit_heavy")
		info_label.text = tr("%s artık +%d.") % [tr(weapon.display_name), GameManager.weapon_level(weapon.id)]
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
	stock_label.text = tr("Kut  %d     Kara polad  %d") % [GameManager.kut, GameManager.goods_count(TarkanUsta.POLAD)]
	for i in _buttons.size():
		var weapon := _weapons[i]
		var level := GameManager.weapon_level(weapon.id)
		var cost := _smith.cost_of(weapon, _player)
		_buttons[i].text = "%s +%d  %s" % [tr(weapon.display_name), level, tr("en üst") if cost < 0 else tr("→ +%d  %d Kut") % [level + 1, cost]]
