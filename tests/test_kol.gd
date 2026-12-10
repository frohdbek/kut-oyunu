extends SceneTree
## Kol testi: Ak Yazı'nın kurganında kolla açılan kapı. Düğüm tutarken kol kıpırdamaz; ruh kapının aralığından
## geçip süreli düğümü çözünce kol çekilir, kapı kalkar ve kayıtta açık kalır. Düğüm geri bağlanırsa kol yine takılır.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_kol.gd

const AK := "res://scenes/levels/yazi/ak_yazi.tscn"

var _failures := 0
var _save: Node
var _level: Node2D
var _player: CharacterBody2D


func _initialize() -> void:
	_run()


func _run() -> void:
	_save = root.get_node("SaveManager")
	_save.save_path = "user://test_save.json"
	_save.delete_save()
	_save.load_game()
	await _open()
	var gate: Node = _level.get_node("KurganKapisi")
	var lever: Node = _level.get_node("KurganKolu")
	var seal: Node = _level.get_node("KurganDugumu")
	_check("kol, düğüme ruh ipinden uzak", lever.global_position.distance_to(seal.global_position) > _player.spirit.tether_length())
	_player.respawn(gate.global_position + Vector2(-20, -2))
	await _frames(20)
	_check("kapı bedeni durduruyor", _player.test_move(_player.global_transform, Vector2(40, 0)))
	_check("ruh kapının aralığından geçebiliyor", _player.collision_mask & gate.collision_layer != 0
			and _player.spirit.collision_mask & gate.collision_layer == 0)
	_check("kapı elle açılmıyor", gate.interactable.prompt.text != gate.open_text or not gate.call(&"_is_on_opening_side"))
	lever.pull()
	_check("düğüm tutarken kol kıpırdamıyor", not lever.is_pulled and not gate.is_open)
	seal.untie()
	await _frames(int(60 * 5.5))
	_check("süreli düğüm geri bağlanınca kol yine takılı", not lever.is_free)
	lever.pull()
	_check("takılı kol çekilmiyor", not lever.is_pulled)
	seal.untie()
	_player.respawn(lever.global_position + Vector2(6, -2))
	await _frames(30)
	lever.pull()
	_check("düğüm çözükken kol çekiliyor", lever.is_pulled)
	await _frames(70)
	_player.respawn(gate.global_position + Vector2(-20, -2))
	await _frames(10)
	_check("kapı kalkıyor, beden geçiyor", gate.is_open and not _player.test_move(_player.global_transform, Vector2(40, 0)))
	_check("odada Bakır Ayna", _level.get_node("BakirAyna").global_position.x > gate.global_position.x)
	_level.queue_free()
	await _frames(2)
	await _open()
	_check("kol ve kapı kayıtta açık", _level.get_node("KurganKolu").is_pulled and _level.get_node("KurganKapisi").is_open)
	_level.queue_free()
	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _open() -> void:
	_level = load(AK).instantiate()
	root.add_child(_level)
	await _frames(10)
	_player = _level.player


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, passed: bool) -> void:
	print("%s  %s" % ["OK  " if passed else "HATA", label])
	_failures += int(not passed)
