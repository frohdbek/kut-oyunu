extends SceneTree
## Tuğrul testi: kanat bekçisi alp'in tepesinde süzülür, dalar, ara ara yelpaze gibi üç tüy atar; başa konmaz;
## öldürülünce kayda geçer, kartal tüyü belirir ve bir daha doğmaz.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_tugrul.gd

const BAYTEREK := "res://scenes/levels/bayterek/bayterek_dallari.tscn"

var _failures := 0
var _level: Node


func _initialize() -> void:
	_run()


func _run() -> void:
	var game: Node = root.get_node("GameManager")
	var save: Node = root.get_node("SaveManager")
	save.save_path = "user://test_save.json"
	save.delete_save()
	save.load_game()
	await _open()
	var player: CharacterBody2D = _level.player
	var bird: Node = _level.get_node("Tugrul")
	var reward: Node = _level.get_node("KartalTuyu")
	_check("kartal tüyü baştan gizli", not reward.visible)
	for name in ["Kuzgun1", "Kuzgun2", "Kuzgun3", "Kuzgun4", "KaraKiz1", "KaraKiz2", "Hollotuk1", "Hollotuk2"]:
		_level.get_node(name).queue_free()
	player.respawn(Vector2(880, 640))
	player.health.max_health = 9999.0
	player.health.reset()
	await _frames(5)
	var dived := false
	var feathers := 0
	var perched := false
	for i in 900:
		await physics_frame
		dived = dived or bird.mode == 1
		perched = perched or bird.is_perched()
		var count := 0
		for node in _level.get_tree().get_nodes_in_group(&"projectiles"):
			if node.name.begins_with("Feather") or node.scene_file_path.ends_with("feather.tscn"):
				count += 1
		feathers = maxi(feathers, count)
	_check("dalıyor", dived)
	_check("yelpaze gibi üç tüy atıyor (%d)" % feathers, feathers >= 3)
	_check("başa konmuyor", not perched)
	var hit := HitInfo.new()
	hit.attack = load("res://data/attacks/sword_heavy.tres")
	hit.damage = 9999.0
	hit.direction = 1
	bird.hurtbox.receive(hit)
	await _frames(90)
	_check("yenilince kayda geçiyor", game.has_flag(BAYTEREK + ":tugrul"))
	_check("kartal tüyü beliriyor", game.has_flag("esya:kartal_tuyu") or (is_instance_valid(reward) and reward.visible))
	_level.queue_free()
	await _frames(2)
	await _open()
	_check("bir daha doğmuyor", not is_instance_valid(_level.get_node_or_null("Tugrul")) or not _level.get_node("Tugrul").visible)
	_level.queue_free()
	save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _open() -> void:
	_level = load(BAYTEREK).instantiate()
	root.add_child(_level)
	await _frames(10)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, passed: bool) -> void:
	print("%s  %s" % ["OK  " if passed else "HATA", label])
	_failures += int(not passed)
