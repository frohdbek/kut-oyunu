class_name GolDali
extends StaticBody2D
## Ay gölünün üstündeki dal: karanlıkta seçilmez, yalnızca sudaki yansısı (`AyGolu`) yerini verir.
## Alp yaklaşınca belirir, basılan dal bir süre görünür kalır. Yelbegen ölünce ay bütündür, dallar açıktadır.

const NEAR := 44.0 ## px
const REMEMBER := 7.0 ## Basıldıktan sonra görünür kaldığı süre, sn

@export var is_plain := false ## İlk dal hep görünür: yansıyla bağını o öğretir

var is_clear := false ## AyGolu açar
var _left := 0.0

@onready var sprite: Sprite2D = $Sprite


func _ready() -> void:
	add_to_group(&"gol_dali")
	sprite.modulate.a = 1.0 if is_plain else 0.0


func _physics_process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if player == null:
		return
	var away := player.global_position - global_position
	if player.is_on_floor() and absf(away.x) < 28.0 and absf(away.y) < 4.0:
		_left = REMEMBER
	_left = maxf(_left - delta, 0.0)
	var wish := 1.0 if is_plain or is_clear or _left > 0.0 else 0.85 if away.length() < NEAR else 0.0
	sprite.modulate.a = move_toward(sprite.modulate.a, wish, delta * (5.0 if wish > sprite.modulate.a else 1.2))
