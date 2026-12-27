class_name IlkGece
extends Node2D
## Gözcü ateşinin ilk gecesi: gün batımının arka planı ve uzaktaki oba, alp uyandığında da aynen durur.
## Alp kaya geçidinin ortasına varınca, dışarısı görünmezken bölümün kendi ufkuna geçilir.

const BACKDROP := preload("res://scenes/levels/giris/gun_batimi_background.tscn")
const CLOCK := preload("res://scenes/levels/giris/bozkir_saati.tscn")
const FIRE_AT := 1741.5 / 1749.0 ## Ateşin obadan uzaklığı, gün batımındaki gibi
const FIRE_X := 120.0

@export var swap_at := 2520.0 ## Geçidin ortası, px
@export var post_fade := 300.0 ## Nöbet yeri bu kadar yolda gözden silinir, px
@export var back_at := 0.42 ## Oraya varınca obaya kalan yol; yürüdükçe oba yeniden büyür

var _own: Array[CanvasItem] = []
var _backdrop: Node
var _clock: BozkirSaati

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
	_own.append(level.get_node(^"UzakVadi"))


func _process(_delta: float) -> void:
	var is_first := level.player.global_position.x < swap_at
	_backdrop.visible = is_first
	var post := level.get_node(^"NobetYeri") as NobetYeri # Kaya geçidinin ardında artık görünmez
	post.strength = clampf(inverse_lerp(swap_at, swap_at - post_fade, level.player.global_position.x), 0.0, 1.0)
	_clock.distance = lerpf(FIRE_AT, back_at, clampf(inverse_lerp(FIRE_X, swap_at, level.player.global_position.x), 0.0, 1.0))
	_backdrop.get_node(^"SkyLayer").visible = is_first
	_clock.visible = is_first
	level.get_node(^"Background/SkyLayer").visible = not is_first
	for part in _own:
		part.visible = not is_first
