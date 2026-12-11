extends SceneTree
## Kordoy testi (OD-11b): alp'in tepesine süzülüp dalar, başa konmaz; dalışın sonunda yere kokuşmuş bulut bırakır,
## bulut basanı yaralar ve bir süre sonra dağılır.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_kordoy.gd

const TAMU := "res://scenes/levels/tamu/tamu.tscn"

var _failures := 0
var _level: Node
var _player: CharacterBody2D


func _initialize() -> void:
	_run()


func _run() -> void:
	var save: Node = root.get_node("SaveManager")
	save.save_path = "user://test_save.json"
	save.delete_save()
	save.load_game()
	_level = load(TAMU).instantiate()
	root.add_child(_level)
	await _frames(10)
	_player = _level.player
	var bird: Node = _level.get_node("Kordoy1")
	for enemy: Node in get_nodes_in_group(&"enemies"):
		if enemy != bird and not enemy.is_in_group(&"bosses"):
			enemy.queue_free()
	_player.respawn(Vector2(1300.0, 480.0))
	_player.health.max_health = 9999.0
	_player.health.reset()
	await _frames(5)
	bird.global_position = _player.global_position + Vector2(60, -60)
	var perched := false
	var clouds: Array = []
	for i in 600:
		await physics_frame
		perched = perched or bird.is_perched()
		clouds = get_nodes_in_group(&"projectiles").filter(func(node: Node) -> bool: return node.name.begins_with("StinkCloud"))
		if not clouds.is_empty():
			break
	_check("başa konmuyor", not perched)
	_check("dalışın sonunda kokuşmuş bulut bırakıyor", clouds.size() == 1)
	if not clouds.is_empty():
		bird.set_physics_process(false)
		var cloud: Node2D = clouds[0]
		_check("bulut yere oturuyor", absf(cloud.global_position.y - 480.0) < 4.0)
		_player.respawn(cloud.global_position)
		var full: float = _player.health.current
		await _frames(60)
		_check("buluta basan yaralanıyor", _player.health.current < full)
		await _frames(300)
		_check("bulut dağılıyor", not is_instance_valid(cloud))
	_level.queue_free()
	save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, passed: bool) -> void:
	print("%s  %s" % ["OK  " if passed else "HATA", label])
	_failures += int(not passed)
