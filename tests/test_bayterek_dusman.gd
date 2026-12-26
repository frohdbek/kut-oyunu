extends SceneTree
## Bayterek'in üç yeni düşmanı (OT-90): sayıları ve yerleri; Pura koşar, dalın ucunda durur, duvarda sersemler; Kara Tiyin
## kovuktayken vurulmaz, kozalağı durana değer, yürüyene değmez; Abırga alttakini ısırır, yana kaçana değmez; hiçbiri
## alp'i dalın ucundan düşürmez, basamaktakine saldırmaz.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_bayterek_dusman.gd

const BAYTEREK := "res://scenes/levels/bayterek/bayterek_dallari.tscn"
const TILE := 16.0
const NEW := ["Abirga1", "Abirga2", "Abirga3", "Tiyin1", "Tiyin2", "Tiyin3", "Pura1", "Pura2", "Pura3"]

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
	_level = load(BAYTEREK).instantiate()
	root.add_child(_level)
	await _frames(20)
	_player = _level.player
	_places()
	for enemy: Node in get_nodes_in_group(&"enemies"):
		if String(enemy.name) not in NEW:
			enemy.queue_free()
	for mark: Node in _level.find_children("Yildirim*", "", true, false):
		mark.queue_free()
	for wind: Node in _level.find_children("Yel*", "", true, false):
		wind.queue_free()
	await _pura()
	await _tiyin()
	await _abirga()
	save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _places() -> void:
	var enemies := get_nodes_in_group(&"enemies")
	_check("bayterekte %d düşman (28-30)" % enemies.size(), enemies.size() >= 28 and enemies.size() <= 30)
	var close := []
	for id: String in NEW:
		var at: Vector2 = _level.get_node(id).global_position
		for tree: Node2D in get_nodes_in_group(&"sacred_trees") if has_group(&"sacred_trees") else [_level.get_node("TreeFifth"), _level.get_node("TreeSun")]:
			if at.distance_to(tree.global_position) < 9 * TILE:
				close.append([id, tree.name])
		if at.distance_to(_level.get_node("Yayuci").global_position) < 14 * TILE:
			close.append([id, "Yayuci"])
		if at.y < 44 * TILE:
			close.append([id, "yuva yolu"])
	_check("ağaçların, Yayuçı'nın ve yuva yolunun yanı sakin %s" % [close], close.is_empty())
	var loose := []
	for id: String in NEW.slice(3):
		if not _level.get_node(id).is_on_floor():
			loose.append(id)
	_check("yürüyenler ve kütükler dala basıyor %s" % [loose], loose.is_empty())


func _pura() -> void:
	var pura: Node = _level.get_node("Pura2")
	_level.get_node("Tiyin2").process_mode = Node.PROCESS_MODE_DISABLED
	# Dal 88–106; alp batı ucunda, koç doğudan koşar
	await _stand(Vector2(89.2 * TILE, 91 * TILE))
	pura.global_position = Vector2(97 * TILE, 91 * TILE)
	var warned := 0
	var rammed := false
	var fell := false
	var lowest := 0.0
	var health: float = _player.health.current
	for i in 420:
		await physics_frame
		if pura.hitbox.attack == pura.ram_attack:
			if pura.hitbox.phase == 1:
				warned += 1
			elif pura.hitbox.phase == 2:
				rammed = true
		lowest = maxf(lowest, _player.global_position.y)
		fell = fell or pura.global_position.y > 91 * TILE + 8
		if rammed and _player.health.current < health and i > 200:
			break
	_check("Pura koşmadan önce uyarıyor (%d kare)" % warned, warned >= 45)
	_check("koşusu vuruyor (%.0f → %.0f)" % [health, _player.health.current], rammed and _player.health.current < health)
	_check("alp dalın ucundan düşmüyor", lowest < 91 * TILE + 8)
	# Alp yok: dalın ucuna koşan koç durur
	await _stand(Vector2(100 * TILE, 91 * TILE))
	pura.reset()
	pura.global_position = Vector2(94 * TILE, 91 * TILE)
	pura.facing = -1
	pura._combo = [pura.ram_attack] as Array[AttackData]
	pura.state_machine.transition_to(&"Attack")
	pura.facing = -1
	pura.hitbox.start(pura.ram_attack, -1)
	for i in 160:
		await physics_frame
		fell = fell or pura.global_position.y > 91 * TILE + 8
	_check("Pura dalın ucunda duruyor (x %.1f)" % (pura.global_position.x / TILE), not fell)
	# Takla içinden geçer
	pura.rip_kut(3.0)
	_check("kutu koparılınca sersemliyor", pura.state_machine.current.name == &"Stunned")
	# Duvara toslar
	pura.reset()
	var wall := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = Vector2(16, 64)
	wall.add_child(shape)
	_level.add_child(wall)
	wall.global_position = Vector2(92 * TILE, 89 * TILE)
	pura.global_position = Vector2(96 * TILE, 91 * TILE)
	await _stand(Vector2(100 * TILE, 91 * TILE))
	pura._combo = [pura.ram_attack] as Array[AttackData]
	pura.state_machine.transition_to(&"Attack")
	pura.facing = -1
	pura.hitbox.start(pura.ram_attack, -1)
	var stunned := false
	for i in 120:
		await physics_frame
		stunned = stunned or pura.state_machine.current.name == &"Stunned"
	_check("duvara toslayınca sersemliyor", stunned)
	wall.queue_free()
	pura.queue_free()
	_level.get_node("Tiyin2").process_mode = Node.PROCESS_MODE_INHERIT


func _tiyin() -> void:
	var tiyin: Node = _level.get_node("Tiyin3")
	var hit := HitInfo.new()
	hit.attack = load("res://data/attacks/kara_golge_slash_1.tres") if ResourceLoader.exists("res://data/attacks/kara_golge_slash_1.tres") else load("res://data/attacks/pura_toss.tres")
	hit.damage = 10.0
	hit.direction = 1
	var full: float = tiyin.health.current
	tiyin.hurtbox.receive(hit)
	_check("kovuktaki Tiyin'e kılıç işlemiyor", is_equal_approx(tiyin.health.current, full))
	tiyin.reset()
	# Uzaktaki alp'e doğru yürümez
	await _stand(Vector2(88.2 * TILE, 100 * TILE))
	await _frames(60)
	tiyin.reset()
	await _frames(60) # Yoldaki kozalak sönsün
	tiyin.reset()
	# Duran alp'e değer
	await _stand(Vector2(86 * TILE, 100 * TILE))
	var health: float = _player.health.current
	var peeked := false
	for i in 240:
		await physics_frame
		peeked = peeked or tiyin.hitbox.phase == 1
		if _player.health.current < health:
			break
	_check("çıkıp kozalak atıyor, durana değiyor", peeked and _player.health.current < health)
	_check("kütüğünden ayrılmıyor", absf(tiyin.global_position.x - tiyin._stump.global_position.x) < 1.0)
	# Atış çıkınca yana yürüyene değmez
	await _stand(Vector2(86 * TILE, 100 * TILE))
	health = _player.health.current
	for i in 260:
		if tiyin.hitbox.phase == 2:
			Input.action_press(&"move_right")
		await physics_frame
	Input.action_release(&"move_right")
	_check("yürüyen kozalaktan kurtuluyor", is_equal_approx(_player.health.current, health))
	# Havadakine atmaz
	tiyin.reset()
	var threw := false
	for i in 150:
		_player.velocity = Vector2.ZERO
		_player.global_position = Vector2(86 * TILE, 99 * TILE)
		await physics_frame
		threw = threw or tiyin.hitbox.phase != 0
	_check("havadaki alp'e atmıyor", not threw)
	# Hazırlıkta vurulur ve ölür
	await _stand(Vector2(81 * TILE, 100 * TILE))
	for i in 240:
		await physics_frame
		if tiyin.hitbox.phase == 1 and tiyin.hitbox.progress() > 0.4:
			break
	tiyin.hurtbox.receive(hit)
	_check("başını çıkarınca yaralanıyor", tiyin.health.current < full)
	tiyin.die()
	await _frames(90)
	_check("ölünce kütüğü kalıyor", not tiyin.visible and tiyin._stump.is_visible_in_tree())


func _abirga() -> void:
	for id in ["Abirga1", "Abirga2", "Abirga3"]:
		var snake: Node = _level.get_node(id)
		var floor_y: float = {Abirga1 = 140.0, Abirga2 = 65.0, Abirga3 = 61.0}[id] * TILE
		var spot := Vector2(snake.global_position.x + 20.0, floor_y)
		await _stand(spot)
		var health: float = _player.health.current
		var warned := 0
		var struck := false
		for i in 260:
			await physics_frame
			if snake.hitbox.phase == 1:
				warned += 1
			if _player.health.current < health:
				struck = true
				break
		_check("%s alttakini uyarıp ısırıyor (%d kare)" % [id, warned], struck and warned >= 50)
		_check("%s başı alp'in boyuna iniyor (%.0f px)" % [id, floor_y - snake.global_position.y - snake.head.y], floor_y - snake.global_position.y - snake.head.y < 44.0)
		await _frames(50)
		_check("%s alp'i daldan düşürmedi" % id, _player.global_position.y < floor_y + 8)
		# Nişan donunca yana çekilen kurtulur
		snake.reset()
		await _stand(spot)
		health = _player.health.current
		var way := &"move_right"
		var locked := false
		for i in 220:
			await physics_frame
			if snake.hitbox.phase == 1 and snake.hitbox.windup_left() < snake.lock_time:
				locked = true
				_player.is_invulnerable = false
				Input.action_press(way)
			elif locked and snake.hitbox.phase == 3:
				break
		Input.action_release(way)
		_check("%s nişan donunca yana yürüyene değmiyor" % id, locked and is_equal_approx(_player.health.current, health))
		# Üstündeki dalda duranı kuyruğuyla karşılar: uyarır, vurur, zıplayana değmez, düşürmez
		snake.reset()
		var top := Vector2(snake.global_position.x + (-40.0 if id == "Abirga1" else 40.0), snake.global_position.y + snake._surface)
		_check("%s dalın yüzünü biliyor (%.0f)" % [id, snake._surface], snake._surface < 0.0)
		await _stand(top)
		health = _player.health.current
		warned = 0
		struck = false
		for i in 200:
			await physics_frame
			if snake.hitbox.phase == 1:
				warned += 1
			if _player.health.current < health:
				struck = true
				break
		_check("%s üstündekine kuyruğuyla vuruyor (%d kare uyarı)" % [id, warned], struck and warned >= 45)
		await _frames(20)
		_check("%s kuyruğu daldan düşürmüyor" % id, absf(_player.global_position.y - top.y) < 12.0)
		var tail_health: float = snake.health.current
		_check("%s yatan kuyruğa kılıç yetişiyor" % id, snake.is_tail_out() and absf(snake.hurtbox.global_position.y - _player.global_position.y) < 24.0 and tail_health > 0.0)
		snake.reset()
		await _stand(top)
		health = _player.health.current
		var jumped := false
		var lashed := false # Güneş dalında can kendiliğinden de iner: kuyruğun değmesine bakılır
		for i in 200:
			await physics_frame
			if not jumped and snake.hitbox.phase == 1 and snake.hitbox.windup_left() < 0.14:
				jumped = true
				Input.action_press(&"jump")
			lashed = lashed or snake.hitbox.has_connected()
			if jumped and snake.hitbox.phase == 3:
				break
		Input.action_release(&"jump")
		_check("%s kuyruğun üstünden zıplanıyor" % id, jumped and not lashed)
	var snake: Node = _level.get_node("Abirga1")
	snake.rip_kut(3.0)
	await _frames(60)
	_check("kutu koparılınca başı kılıcın önüne sarkıyor (%.0f px)" % (140 * TILE - snake.global_position.y - snake.head.y), 140 * TILE - snake.global_position.y - snake.head.y < 30.0)
	snake.die()
	await _frames(90)
	_check("ölünce dağılıyor", not snake.visible)


func _stand(at: Vector2) -> void:
	_player.respawn(at)
	_player.is_invulnerable = false
	await _frames(4)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(what: String, ok: bool) -> void:
	print("%s %s" % ["  ok " if ok else "HATA ", what])
	if not ok:
		_failures += 1
