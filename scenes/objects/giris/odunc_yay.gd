class_name OduncYay
extends Area2D
## Yerdeki ödünç yay: heybeye girmez, elden bırakılınca (F) yerine döner. Köprü inince kirişi kopar.

signal taken

@export var bow: WeaponData
@export var arrow_count := 10

var is_spent := false

var _player: Player


func _ready() -> void:
	body_entered.connect(_on_body_entered)


## Yay artık işe yaramaz: eldeyse düşer.
func spend() -> void:
	is_spent = true
	hide()
	if _player != null and _player.borrowed == bow:
		_player.drop_borrowed()


func _on_body_entered(body: Node2D) -> void:
	if is_spent or not visible or body is not Player or body.is_dead():
		return
	_player = body
	_player.borrow(bow)
	_player.arrows = arrow_count
	if not _player.borrowed_dropped.is_connected(_on_dropped):
		_player.borrowed_dropped.connect(_on_dropped)
	hide()
	taken.emit()


func _on_dropped() -> void:
	if not is_spent:
		show()
