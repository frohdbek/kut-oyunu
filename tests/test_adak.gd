extends SceneTree
## Adak testi: taş yığınına taş koymak Tin verir, kayda geçer, bir daha yapılmaz; saçı kımız harcar,
## tulum boşken yapılmaz; ok ve bez adağı bağlı nesneyi açar.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_adak.gd

const OBA := "res://scenes/levels/oba/yagmalanmis_oba.tscn"
const OFFERING := "res://scenes/objects/offering.tscn"

var _failures := 0
var _save: Node
var _game: Node
var _level: Node2D
var _player: CharacterBody2D


class Door:
	extends Node2D
	var opened := false
	var instantly := false

	func open(instant := false) -> void:
		opened = true
		instantly = instant


func _initialize() -> void:
	_run()


func _run() -> void:
	_game = root.get_node("GameManager")
	_save = root.get_node("SaveManager")
	_save.save_path = "user://test_save.json"
	_save.delete_save()
	_save.load_game()
	await _test_stone()
	await _test_libation()
	await _test_bound()
	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _test_stone() -> void:
	await _open(OBA)
	var heap: Node2D = _level.get_node("TasYigini1")
	_check("doğu ucunda taş yığını var", heap.gift == 0 and heap.position.x > 2700.0)
	_player.tin.drain(80.0)
	var before: float = _player.tin.current
	_player.respawn(heap.global_position)
	await _frames(6)
	_check("yığının yanında taş koyma sorulur", heap.look.player == _player)
	heap.look.interacted.emit()
	await _frames(2)
	_check("taş koymak Tin verir", _player.tin.current >= before + 39.0)
	_check("adak kayda geçer", _game.has_flag("adak:oba_tas_yigini"))
	_check("yığına taş eklenmiş görünür", heap.sprite.animation == &"Done")
	_check("adak bir daha sorulmaz", not heap.look.enabled)
	await _close()
	await _open(OBA)
	_check("yeniden yüklenince adak yapılmış kalır", _level.get_node("TasYigini1").is_done)
	await _close()


func _test_libation() -> void:
	await _open(OBA)
	var fire: Node2D = _place(2, "deneme_saci")
	_player.respawn(fire.global_position)
	await _frames(6)
	_player.flask.set_charges(0)
	fire.look.interacted.emit()
	await _frames(2)
	_check("tulum boşken saçı yapılmaz", not fire.is_done and not _game.has_flag("adak:deneme_saci"))
	_player.flask.set_charges(2)
	fire.look.interacted.emit()
	await _frames(2)
	_check("saçı bir yudum kımız harcar", fire.is_done and _player.flask.charges == 1)
	await _close()


func _test_bound() -> void:
	await _open(OBA)
	var door := Door.new()
	_level.add_child(door)
	var balbal: Node2D = _place(1, "deneme_ok", door)
	_player.respawn(balbal.global_position)
	await _frames(6)
	balbal.look.interacted.emit()
	await _frames(2)
	_check("ok adağı bağlı nesneyi açar", door.opened and not door.instantly)
	await _close()
	await _open(OBA)
	door = Door.new()
	_level.add_child(door)
	_place(1, "deneme_ok", door)
	await _frames(2)
	_check("kayıtlı adak bağlı nesneyi hemen açar", door.opened and door.instantly)
	await _close()


func _place(gift: int, id: String, bound: Node2D = null) -> Node2D:
	var offering: Node2D = load(OFFERING).instantiate()
	offering.gift = gift
	offering.offering_id = id
	offering.bound = bound
	offering.position = _player.global_position + Vector2(-200, 0)
	_level.add_child(offering)
	return offering


func _open(path: String) -> void:
	_level = load(path).instantiate()
	root.add_child(_level)
	await _frames(10)
	_player = _level.player


func _close() -> void:
	_level.queue_free()
	await _frames(2)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, passed: bool) -> void:
	print("%s  %s" % ["OK  " if passed else "HATA", label])
	_failures += int(not passed)
