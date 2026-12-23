class_name Bezirgan
extends Node2D
## Bezirgan: kervandan kalmış tüccar. E ile alışveriş menüsü açılır; tamgalı yarmak karşılığı sarf eşyası satar.
## İlk görüşte kısa bir söz söyler (`greeting`), her açılışta sıradaki sözü.

@export var stock: Array[ConsumableData] = []
@export var prices: PackedInt32Array = []
@export_multiline var lines: PackedStringArray = []
@export_multiline var late_line := "" ## Sırrı bilen söz: `late_flag` kayda geçince ilk sözün yerini alır
@export var late_flag := ""

var _line := 0

@onready var look: Interactable = $Look
@onready var menu: ShopMenu = $ShopMenu


func _ready() -> void:
	UI.write(look.prompt, "{interact}: Alışveriş")
	look.interacted.connect(_on_look)


## Malın bedeli; fiyatı verilmemişse -1 (satılmaz).
func price_of(item: ConsumableData) -> int:
	var index := stock.find(item)
	return prices[index] if index >= 0 and index < prices.size() else -1


func can_afford(item: ConsumableData) -> bool:
	var price := price_of(item)
	return price > 0 and GameManager.goods_count(GameManager.COIN) >= price


## Satın alma: yarmak yeterse ve heybede yer varsa. Başarırsa true.
func buy(item: ConsumableData) -> bool:
	if not can_afford(item) or not item.can_drop():
		return false
	GameManager.add_goods(GameManager.COIN, -price_of(item), GameManager.COIN_LIMIT)
	item.grant(null)
	SaveManager.save_game()
	return true


## Sıradaki söz. Hanın Kut'u sattığını ancak oyuncu bunu Bayterek'te öğrendikten sonra söyler (MD-37).
func line_at(index: int) -> String:
	index %= lines.size()
	return late_line if index == 0 and not late_line.is_empty() and GameManager.has_flag(late_flag) else lines[index]


func _on_look() -> void:
	if not lines.is_empty():
		var level := owner as Level
		if level != null:
			level.hud.show_subtitle(line_at(_line))
		_line += 1
	menu.open(self)
