class_name OduncYay
extends Area2D
## Gözcü Sırtı'nın Kırık Yay'ı: her atışta gıcırdar, kıymık atar. Heybeye girmez, elden bırakılınca (F) yerine döner. Köprü inince kirişi kopar.

signal taken

@export var bow: WeaponData
@export var arrow_count := 10

var is_spent := false

const SPLINTER: Array[Color] = [Color("efe3c4"), Color("b59a72"), Color("6d4f36")]

var _player: Player
var _shots := 0
var _left := 0
var _is_drawn := false


func _ready() -> void:
	bow = bow.duplicate()
	bow.display_name = "Kırık Yay"
	body_entered.connect(_on_body_entered)
	_expect.call_deferred(bow)


# Gerilince gıcırdar, bırakınca çatlaktan kıymık uçar; atış sayısı arttıkça ikisi de büyür.
func _physics_process(_delta: float) -> void:
	if _player == null or _player.borrowed != bow:
		return
	var drawn := _player.hitbox.phase == Hitbox.Phase.WINDUP
	if drawn and not _is_drawn:
		AudioManager.play_at(&"yay_gicirti", _player.global_position)
	_is_drawn = drawn
	if _player.arrows < _left:
		_shots += 1
		AudioManager.play_at(&"yay_catirti", _player.global_position)
		var field := GameFeel.debris(_player.get_parent())
		if field != null:
			field.shards(_player.global_position + Vector2(_player.facing * 13, -32), -_player.facing, SPLINTER, mini(3 + _shots * 2, 11))
		GameFeel.shake(minf(0.6 + _shots * 0.3, 2.0))
	_left = _player.arrows


## Yay artık işe yaramaz: eldeyse düşer.
func spend() -> void:
	is_spent = true
	hide()
	_expect(null)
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


func _expect(item: WeaponData) -> void:
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if player != null:
		player.expect_borrow(item)


func _on_dropped() -> void:
	if not is_spent:
		show()
