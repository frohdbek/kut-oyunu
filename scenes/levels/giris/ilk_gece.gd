class_name IlkGece
extends Node2D
## Gözcü ateşinin ilk gecesi: gün batımının arka planı ve uzaktaki oba, alp uyandığında da aynen durur.
## Bozkır, alp'in yanan çadırına kadar akşamki ufkun altındadır; ormanın dumanı içinde bölümün kendi ufkuna geçilir.

const BACKDROP := preload("res://scenes/levels/giris/gun_batimi_background.tscn")
const CLOCK := preload("res://scenes/levels/giris/bozkir_saati.tscn")
const FIRE_AT := 1741.5 / 1749.0 ## Ateşin obadan uzaklığı, gün batımındaki gibi
const FIRE_X := 120.0

@export var swap_at := 7220.0 ## Orman burada ufku bütünüyle kapatır, px
@export var swap_span := 260.0 ## Geçiş bu kadar yolda olur, px
@export var post_fade := 900.0 ## Nöbet yeri çadıra varırken gözden silinir, px
@export var tent_at := 6560.0 ## Alp'in çadırı: akşam yola buradan çıkılmıştı, px
@export var back_at := 0.014 ## Çadıra varınca obaya kalan yol, akşamki gibi

var _own: Array[CanvasItem] = []
var _backdrop: Node
var _clock: BozkirSaati
var _night: CanvasItem
var _far_tree: Landmark

@onready var level: Level = owner


func _ready() -> void:
	_backdrop = BACKDROP.instantiate()
	for part: String in ["Atmosphere", "Front", "DeepFront", "Geese"]: # Bölümün kendi havası sürer
		var node := _backdrop.get_node(part)
		_backdrop.remove_child(node)
		node.queue_free()
	add_child(_backdrop)
	_clock = CLOCK.instantiate()
	_clock.backdrop = _backdrop
	_clock.hour = 1.0
	_clock.distance = FIRE_AT
	_clock.asleep = GunBatimi.ASLEEP
	add_child(_clock)
	for node: Node in level.get_node(^"Background").get_children():
		if node is Parallax2D and not node.is_in_group(&"foregrounds"):
			_own.append(node)
		elif node is Landmark: # Akşam kayının ardında kalan ağaç gece de ikinci bir ağaç gibi durmasın
			_far_tree = node
	_own.append(level.get_node(^"UzakVadi"))
	_night = _backdrop.get_node(^"SkyLayer/Night")
	for part: String in ["Sky", "Red", "Sun"]: # Gece yalnızca yıldızlı gök kalır
		_backdrop.get_node("SkyLayer/" + part).hide()


func _process(_delta: float) -> void:
	var x := level.player.global_position.x
	var share := smoothstep(swap_at - swap_span * 0.5, swap_at + swap_span * 0.5, x) # 0 akşamki ufuk, 1 bölümünki
	var post := level.get_node(^"NobetYeri") as NobetYeri # Çadırdan sonra artık görünmez
	post.strength = clampf(inverse_lerp(tent_at, tent_at - post_fade, x), 0.0, 1.0)
	_clock.distance = lerpf(FIRE_AT, back_at, clampf(inverse_lerp(FIRE_X, tent_at, x), 0.0, 1.0))
	_backdrop.visible = share < 1.0
	_backdrop.modulate.a = 1.0 - share
	var sky := _backdrop.get_node(^"SkyLayer") as CanvasLayer
	sky.visible = share < 1.0
	_night.self_modulate.a = 1.0 - share # Saati kendi saydamlığını yazar
	_clock.visible = share < 1.0
	_clock.modulate.a = 1.0 - share
	level.get_node(^"Background/SkyLayer").visible = share > 0.0
	_far_tree.visible = share >= 1.0
	for part in _own:
		part.visible = share > 0.0
		(part.get_child(0) as CanvasItem if part is Parallax2D else part).modulate.a = share
