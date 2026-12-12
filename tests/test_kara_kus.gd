extends SceneTree
## Kara Kuş testi: savaş yuvada başlar; havadayken kılıç az işler; ruh yavrunun kara düğümünü çözünce
## ana iner ve yerde tam yaralanır; can yarıya inince tüy atar; yenilince kayda geçer, yada taşı belirir.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_kara_kus.gd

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
	root.get_node("GameManager").skip_boss_intros = true # Giriş ayrı sınanıyor (test_boss_giris)
	_level = load(BAYTEREK).instantiate()
	root.add_child(_level)
	await _frames(10)
	var player: CharacterBody2D = _level.player
	var arena: Node = _level.get_node("KaraKusArena")
	var bird: Node = arena.get_node("Boss")
	var chick: Node = arena.get_node("Chick1")
	var reward: Node = _level.get_node("YadaTasi")
	_check("yada taşı baştan gizli", not reward.visible)
	_check("savaştan önce yavrunun düğümü çözülmez", not chick.can_be_untied())
	player.health.max_health = 99999.0
	player.health.reset()
	player.respawn(arena.global_position + Vector2(480, 0))
	await _frames(20)
	_check("savaş başlıyor", arena.is_fighting)
	await _frames(120)
	_check("kuş havada", not bird.is_grounded() and bird.global_position.y < arena.global_position.y - 40.0)
	var before: float = bird.health.current
	var hit := HitInfo.new()
	hit.attack = load("res://data/attacks/sword_heavy.tres")
	hit.damage = 100.0
	hit.direction = 1
	bird.hurtbox.receive(hit)
	var air_loss: float = before - bird.health.current
	_check("havada kılıç az işliyor (%.0f)" % air_loss, air_loss > 0.0 and air_loss <= 30.0)
	_check("yavrunun düğümü çözülebilir", chick.can_be_untied())
	chick.untie()
	await _frames(90)
	_check("ana yere iniyor", bird.is_grounded() and bird.is_on_floor())
	_check("düğüm yeniden bağlanana dek çözülmez", not chick.can_be_untied())
	before = bird.health.current
	hit = HitInfo.new()
	hit.attack = load("res://data/attacks/sword_heavy.tres")
	hit.damage = 100.0
	hit.direction = 1
	bird.hurtbox.receive(hit)
	_check("yerde tam yaralanıyor (%.0f)" % (before - bird.health.current), before - bird.health.current >= 100.0)
	bird.health.take_damage(bird.health.current - bird.health.max_health * 0.4)
	await _frames(400)
	_check("faz 2", bird.phase == 2)
	var storm: Node = arena.get_node("Storm")
	_check("fırtına koptu, gök karardı, kuş büyüdü", storm.is_raging and storm.sky.visible and bird.visual.size_scale > 1.1 and _level.atmosphere.depth > 0.9)
	var feathers := 0
	var seen := {}
	var pushed := 0.0
	for i in 2400:
		var x := player.global_position.x
		await physics_frame
		seen[int(bird.mode)] = true
		player.health.reset()
		if bird.mode == 3 and player.state_machine.current.name == &"Idle":
			pushed = maxf(pushed, absf(player.global_position.x - x))
		var count := 0
		for node in _level.get_tree().get_nodes_in_group(&"projectiles"):
			if node.scene_file_path.ends_with("feather.tscn"):
				count += 1
		feathers = maxi(feathers, count)
	_check("fırtınada tüy atıyor (%d)" % feathers, feathers >= 5)
	_check("dalış, kasırga, yükseliş ve tüy yağmuru görülüyor %s" % [seen.keys()], seen.has(1) and seen.has(3) and seen.has(4) and seen.has(5))
	_check("kasırga alp'i sürüklüyor (%.2f px/kare)" % pushed, pushed > 1.0)
	await _test_feather(player, bird)
	bird.die()
	await _frames(150)
	_check("yenilince kayda geçiyor", game.has_flag(BAYTEREK + ":kara_kus"))
	_check("savaş bitiyor", not arena.is_fighting)
	_check("fırtına diniyor", not storm.is_raging and _level.atmosphere.depth < 0.1)
	_check("yada taşı beliriyor", game.has_flag("esya:yada_tasi") or (is_instance_valid(reward) and reward.visible))
	_level.queue_free()
	save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


## Tüyü kalkan durdurur; taklanın yalnızca ilk anı kurtarır, sonu kurtarmaz.
func _test_feather(player: CharacterBody2D, bird: Node) -> void:
	bird.set_physics_process(false)
	for node in get_nodes_in_group(&"projectiles"):
		node.queue_free()
	_check("tüy oktan çok hızlı", (load("res://scenes/objects/feather.tscn").instantiate() as Node2D).speed > 400.0)
	var results := {}
	for action: String in ["none", "block", "early", "late"]:
		player.respawn(Vector2(player.global_position.x, player.global_position.y - 1.0))
		player.facing = 1
		await _frames(50)
		player.facing = 1
		var full: float = player.health.current
		if action == "block":
			_key(KEY_L, true)
			await _frames(30)
		elif action != "none":
			player.state_machine.transition_to(&"Roll")
			await _frames(4 if action == "early" else 14)
		var hit := HitInfo.new()
		hit.attack = load("res://data/attacks/kara_kus_feather.tres")
		hit.damage = hit.attack.damage
		hit.direction = -1
		player._receive_hit(hit)
		results[action] = full - player.health.current
		_key(KEY_L, false)
		await _frames(40)
	_check("tüy: kalkan tutuyor, erken takla sıyrılıyor, geç takla yetmiyor %s" % results,
			results.none > 0.0 and results.block == 0.0 and results.early == 0.0 and results.late > 0.0)
	bird.set_physics_process(true)


func _key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, passed: bool) -> void:
	print("%s  %s" % ["OK  " if passed else "HATA", label])
	_failures += int(not passed)
