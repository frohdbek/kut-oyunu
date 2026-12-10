class_name Bezirgan
extends Node2D
## Bezirgan: kervandan kalmış tüccar. E ile alışveriş menüsü açılır; Kut karşılığı sarf eşyası satar.
## İlk görüşte kısa bir söz söyler (`greeting`), her açılışta sıradaki sözü.

@export var stock: Array[ConsumableData] = []
@export var prices: PackedInt32Array = []
@export_multiline var lines: PackedStringArray = []

var _line := 0

@onready var look: Interactable = $Look
@onready var menu: ShopMenu = $ShopMenu


func _ready() -> void:
	look.prompt.text = "E: Alışveriş"
	look.interacted.connect(_on_look)


func price_of(item: ConsumableData) -> int:
	var index := stock.find(item)
	return prices[index] if index >= 0 and index < prices.size() else 0


## Satın alma: Kut yeterse ve heybede yer varsa. Başarırsa true.
func buy(item: ConsumableData) -> bool:
	var price := price_of(item)
	if GameManager.kut < price or not item.can_drop():
		return false
	GameManager.add_kut(-price)
	item.grant(null)
	SaveManager.save_game()
	return true


func _on_look() -> void:
	if not lines.is_empty():
		var level := owner as Level
		if level != null:
			level.hud.show_subtitle(lines[_line % lines.size()])
		_line += 1
	menu.open(self)
