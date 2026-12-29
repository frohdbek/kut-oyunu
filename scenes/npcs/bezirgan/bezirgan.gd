class_name Bezirgan
extends Node2D
## Bezirgan: yağmadan sonra gelip ölülerin malını toplayan tüccar (OT-181). E ile alışveriş menüsü açılır; tamgalı
## yarmak karşılığı sarf eşyası satar. İlk karşılaşmada neden orada olduğunu kendi söyler (`greeting`), menüde sıradaki sözü.

@export var stock: Array[ConsumableData] = []
@export var prices: PackedInt32Array = []
@export_multiline var greeting: PackedStringArray = [] ## İlk yaklaşmada sırayla, oyunda bir kez
@export var greet_reach := 92.0
@export var greet_time := 4.6 ## Bir sözün süresi, sn
@export_multiline var lines: PackedStringArray = []
@export_multiline var late_line := "" ## Sırrı bilen söz: `late_flag` kayda geçince ilk sözün yerini alır
@export var late_flag := ""

const MET := "bezirgan:tanisti"

var _line := 0
var _is_greeting := false

@onready var look: Interactable = $Look
@onready var menu: ShopMenu = $ShopMenu


func _ready() -> void:
	UI.write(look.prompt, "{interact}: Alışveriş")
	look.interacted.connect(_on_look)


func _physics_process(_delta: float) -> void:
	if _is_greeting or GameManager.has_flag(MET):
		set_physics_process(false)
		return
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if player != null and not player.input_locked and player.global_position.distance_to(global_position) < greet_reach:
		_greet()


## Alp uzaklaşırsa ya da alışveriş açılırsa kalan söz söylenmez.
func _greet() -> void:
	_is_greeting = true
	GameManager.set_flag(MET)
	var level := owner as Level
	for line in greeting:
		if level == null or menu.visible or level.player.global_position.distance_to(global_position) > greet_reach * 2.5:
			return
		level.hud.show_subtitle(line)
		AudioManager.play_at(&"terazi_tin", global_position)
		await get_tree().create_timer(UI.read_time(line, greet_time - 0.8) + 0.8, false).timeout
		if not is_inside_tree():
			return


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
