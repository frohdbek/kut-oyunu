extends SceneTree
## Kara Kız testi: ruh bedendeyken görünmez ve kıpırdamaz; ruh çıkınca görünür, ruha süzülür, değince ruhu
## yolundan sürükler ve Tin emer; kılıç işlemez; ruh kutunu koparınca dağılır ve Tin verir.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_kara_kiz.gd

const BAYTEREK := "res://scenes/levels/bayterek/bayterek_dallari.tscn"

var _failures := 0


func _initialize() -> void:
	_run()


func _run() -> void:
	var save: Node = root.get_node("SaveManager")
	save.save_path = "user://test_save.json"
	save.delete_save()
	save.load_game()
	var level: Node = load(BAYTEREK).instantiate()
	root.add_child(level)
	await _frames(10)
	var player: CharacterBody2D = level.player
	_check("bayterekte dört kara kız", level.has_node("KaraKiz1") and level.has_node("KaraKiz4"))
	for name in ["Kuzgun1", "Kuzgun2", "Kuzgun3", "Kuzgun4", "KaraKiz2"]:
		level.get_node(name).queue_free()
	var kiz: Node = level.get_node("KaraKiz1")
	# Kızın altındaki dala, yakınına konur
	player.respawn(Vector2(24 * 16, 91 * 16 - 2))
	await _frames(20)
	var start: Vector2 = kiz.global_position
	await _frames(60)
	_check("ruh bedendeyken görünmez ve kıpırdamaz", kiz.visual.modulate.a < 0.05 and kiz.global_position == start)
	player.state_machine.transition_to(&"Spirit")
	await _frames(30)
	_check("ruh çıkınca görünüyor", kiz.visual.modulate.a > 0.5)
	var touched := false
	var spirit_at: Vector2 = player.spirit.global_position
	var tin_before: float = player.tin.current
	var farthest := 0.0
	var held := 0
	for i in 400:
		await physics_frame
		touched = touched or kiz.is_touching_spirit()
		farthest = maxf(farthest, player.spirit.global_position.distance_to(spirit_at))
		held += int(touched)
		if held > 90:
			break
	_check("ruha süzülüp değiyor", touched)
	_check("ruhu yolundan sürüklüyor (%.0f px)" % farthest, farthest > 20.0)
	_check("Tin emiyor", player.tin.current < tin_before)
	_check("ruhu emerken yaralıyor", player.health.current < player.health.max_health)
	var hit := HitInfo.new()
	hit.attack = load("res://data/attacks/sword_heavy.tres")
	hit.damage = 200.0
	hit.direction = 1
	_check("kılıç işlemiyor", kiz.hurtbox.receive(hit) == 0 and not kiz.is_dead())
	var tin: float = player.tin.current
	kiz.rip_kut(1.0)
	_check("ilk koparışta dağılmıyor, kabuğa çekiliyor", not kiz.is_dead() and kiz.is_shelled() and not kiz.can_be_ripped())
	kiz.rip_kut(1.0)
	_check("kabuk varken işlemiyor", not kiz.is_dead())
	player.health.max_health = 9999.0
	player.health.reset()
	await _frames(260)
	_check("kabuk kalkıyor", not kiz.is_shelled() and kiz.can_be_ripped())
	tin = player.tin.current
	kiz.rip_kut(1.0)
	_check("ikinci koparışta dağılıyor ve Tin veriyor", kiz.is_dead() and player.tin.current > tin)
	level.queue_free()
	save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, passed: bool) -> void:
	print("%s  %s" % ["OK  " if passed else "HATA", label])
	_failures += int(not passed)
