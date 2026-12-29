class_name ShopMenu
extends CanvasLayer
## Bezirgan'ın alışveriş menüsü: her satır bir sarf eşyası, bedeli ve heybedeki sayısı. Açıkken oyun durur.

const UNAFFORDABLE := Color(1, 1, 1, 0.45) ## Yarmak yetmeyen ya da heybeye sığmayan mal

@onready var goods_grid: GridContainer = %Goods
@onready var leave_button: Button = %LeaveButton
@onready var kut_label: Label = %KutLabel
@onready var info_label: Label = %InfoLabel

var _merchant: Bezirgan
var _buttons: Array[Button] = []


func _ready() -> void:
	hide()
	leave_button.pressed.connect(close)


func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		AudioManager.play(&"ui_back")
		close()


func open(merchant: Bezirgan) -> void:
	_merchant = merchant
	for button in _buttons:
		button.queue_free()
	_buttons.clear()
	for item in merchant.stock:
		var button := Button.new()
		button.icon = item.icon
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.pressed.connect(_buy.bind(item, button))
		button.focus_entered.connect(_describe.bind(item))
		button.add_theme_font_size_override(&"font_size", 10)
		button.add_theme_constant_override(&"icon_max_width", 18)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		goods_grid.add_child(button)
		_buttons.append(button)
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


func _buy(item: ConsumableData, button: Button) -> void:
	button.grab_focus()
	if _merchant.buy(item):
		AudioManager.play(&"kut_recover")
		info_label.text = tr("%s alındı, %d yarmak verdin.") % [tr(item.display_name), _merchant.price_of(item)]
	else:
		AudioManager.play(&"ui_back")
		info_label.text = "Heyben dolu." if not item.can_drop() else tr("Yarmağın yetmiyor: %d ister.") % _merchant.price_of(item)
	_refresh()


func _describe(item: ConsumableData) -> void:
	info_label.text = tr(item.description).get_slice("\n", 0)


func _refresh() -> void:
	kut_label.text = tr("Tamgalı yarmak  %d") % GameManager.goods_count(GameManager.COIN)
	for i in _buttons.size():
		var item: ConsumableData = _merchant.stock[i]
		_buttons[i].text = tr("%s   %d yarmak   (%d/%d)") % [tr(item.display_name) + (" ×%d" % item.bundle if item.bundle > 1 else ""), _merchant.price_of(item), item.count(), item.max_carry]
		_buttons[i].self_modulate = Color.WHITE if _merchant.can_afford(item) and item.can_drop() else UNAFFORDABLE
