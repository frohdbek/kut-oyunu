extends SceneTree
## Kara Kuş testi: savaş yuvada başlar; havadayken kılıç az işler; ruh yavrunun kara düğümünü çözünce
## ana iner ve yerde tam yaralanır, ama bir açıklıkta canının ancak bir payını yitirir; %66'da fırtına, %33'te tutulma
## başlar, vuruş formdan forma taşmaz; güneş kanadı gölgesiz yeri yakar, o formda havada hiçbir vuruş işlemez, ana ancak iki yavru birden çözülünce iner; yenilince kayda geçer, yada taşı belirir.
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
	# Delikten tırmanan, ayağı daha yuvaya basmamış alp savaşı başlatmaz
	player.set_physics_process(false)
	player.global_position = arena.global_position + Vector2(768, 30)
	await _frames(12)
	_check("yuvaya basmadan savaş başlamıyor", not arena.is_fighting)
	player.set_physics_process(true)
	player.respawn(arena.global_position + Vector2(760, 0))
	await _frames(20)
	_check("savaşta delik kapanıyor", not arena.lid_shape.disabled)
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
	var branch: Node2D = arena.get_node("Dal1")
	player.respawn(arena.global_position + Vector2(224, -50))
	await _frames(30)
	_check("kapalı dal bedeni taşımıyor", player.global_position.y > arena.global_position.y - 20.0)
	branch.untie()
	await _frames(60)
	_check("ruh dokununca o yanın dört dalı açılıyor, öbür yan kapalı", range(1, 5).all(func(i: int) -> bool: return arena.get_node("Dal%d" % i).is_open)
			and range(5, 9).all(func(i: int) -> bool: return not arena.get_node("Dal%d" % i).is_open))
	player.respawn(arena.global_position + Vector2(224, -50))
	await _frames(12)
	_check("dalın üstünde duruluyor", player.is_on_floor() and player.global_position.y < arena.global_position.y - 40.0)
	before = bird.health.current
	hit = HitInfo.new()
	hit.attack = load("res://data/attacks/sword_heavy.tres")
	hit.damage = 100.0
	hit.direction = 1
	bird.hurtbox.receive(hit)
	_check("daldan vurunca kılıç işliyor (%.0f)" % (before - bird.health.current), before - bird.health.current >= 70.0)
	player.respawn(arena.global_position + Vector2(224, 0))
	bird.set_physics_process(false)
	await _frames(780)
	_check("dal on dört saniye sonra daha açık", branch.is_open)
	await _frames(120)
	_check("on beş saniyede kapanıyor, yeniden açılabilir", not branch.is_open and branch.can_be_untied())
	bird.set_physics_process(true)
	_check("yavrunun düğümü çözülebilir", chick.can_be_untied())
	var untied: bool = await _spirit_unties(player, arena, chick)
	_check("ruh düğümü tuşla çözüyor", untied)
	await _frames(60)
	_check("ana yere iniyor", bird.is_grounded() and bird.is_on_floor())
	var paint: ShaderMaterial = bird.visual.sprite.material
	_check("çökünce kendi renginde, altın kenarı atıyor", bird.visual.body_paint() == Color.WHITE and paint.get_shader_parameter(&"opening").a >= 0.5)
	_check("düğüm yeniden bağlanana dek çözülmez", not chick.can_be_untied())
	before = bird.health.current
	hit = HitInfo.new()
	hit.attack = load("res://data/attacks/sword_heavy.tres")
	hit.damage = 100.0
	hit.direction = 1
	bird.hurtbox.receive(hit)
	_check("yerde tam yaralanıyor (%.0f)" % (before - bird.health.current), before - bird.health.current >= 100.0)
	for i in 6:
		_strike(bird, 60.0)
		await _frames(2)
	_check("kalkarken kızıl uyarı tek başına, altın kenar sönük", paint.get_shader_parameter(&"edge").a > 0.0 and paint.get_shader_parameter(&"opening").a == 0.0)
	_check("bir açıklıkta canı tükenmiyor, savurup kalkıyor (%.0f)" % bird.health.current, not bird.is_grounded() and bird.phase == 1 and bird.health.current > bird.health.max_health * 0.66)
	bird.health.current = bird.health.max_health * 0.67
	_strike(bird, 5000.0)
	_check("vuruş öbür forma taşmıyor", bird.health.current >= bird.health.max_health * 0.659)
	await _frames(400)
	_check("faz 2", bird.phase == 2)
	var storm: Node = arena.get_node("Storm")
	_check("fırtına koptu, gök karardı, kuş büyüdü", storm.is_raging and storm.sky.visible and bird.visual.size_scale > 1.05 and _level.atmosphere.depth > 0.9)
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
	await _test_eclipse(player, arena, bird)
	await _test_feather(player, bird)
	bird.die()
	await _frames(150)
	_check("yenilince kayda geçiyor", game.has_flag(BAYTEREK + ":kara_kus"))
	_check("savaş bitiyor", not arena.is_fighting)
	_check("tutulma bitiyor", not arena.get_node("Eclipse").is_up)
	_check("fırtına diniyor", not storm.is_raging and _level.atmosphere.depth < 0.1)
	_check("yada taşı beliriyor", game.has_flag("esya:yada_tasi") or (is_instance_valid(reward) and reward.visible))
	_level.queue_free()
	save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _test_eclipse(player: CharacterBody2D, arena: Node, bird: Node) -> void:
	bird.health.current = bird.health.max_health * 0.34
	_strike(bird, 5000.0)
	_strike(bird, 5000.0)
	_check("ikinci formdan üçüncüye taşmıyor", bird.health.current >= bird.health.max_health * 0.329)
	bird.health.current = bird.health.max_health * 0.33
	for i in 600:
		await physics_frame
		player.health.reset()
		if bird.phase == 3 and bird.mode != 2:
			break
	var eclipse: Node = arena.get_node("Eclipse")
	_check("faz 3: gök tutuluyor, fırtına diniyor", bird.phase == 3 and eclipse.is_up and eclipse.sky.visible and not arena.get_node("Storm").is_raging)
	_check("kanatları gün ile ay", bird.visual.sprite.sprite_frames == bird.eclipse_frames)
	var blaze: Node
	for i in 900:
		await physics_frame
		player.health.reset()
		var found := get_nodes_in_group(&"sun_blaze")
		if not found.is_empty():
			blaze = found[0]
			break
	_check("güneş kanadı açılıyor, iki gölge var", blaze != null and blaze.shades.size() == 2)
	if blaze != null:
		while not blaze.is_burning():
			await physics_frame
		for node in get_nodes_in_group(&"projectiles"):
			node.queue_free()
		player.health.reset()
		for i in 50:
			player.global_position.x = blaze.shades[0]
			await physics_frame
		_check("bulutun gölgesi koruyor", player.health.current == player.health.max_health)
		var bare: float = blaze.shades[0] + (60.0 if not blaze.is_shaded(blaze.shades[0] + 60.0) else -60.0)
		for i in 40:
			player.global_position.x = bare
			await physics_frame
		_check("gölgesiz yer yakıyor", player.health.current < player.health.max_health)
	var was_night := false
	var tired := false
	var highest := -INF
	for i in 2400:
		await physics_frame
		player.health.reset()
		highest = maxf(highest, bird.global_position.y - arena.global_position.y)
		was_night = was_night or bird.mode == 7 and eclipse.night > 0.8
		tired = tired or bird.is_grounded()
		if was_night and bird.mode != 7:
			break
	_check("ay kanadı: gece iniyor, sonunda bedava açıklık yok", was_night and not tired)
	_check("dala gömülmüyor (%.0f)" % highest, highest <= 1.0)
	await _test_split(player, arena, bird)
	await _frames(40)


## Üçüncü form ruhsuz yenilmez: havada vuruş geçmez, parry yere indirmez; ana iki yarı birden çözükken iner.
func _test_split(player: CharacterBody2D, arena: Node, bird: Node) -> void:
	var chicks: Array = arena.chicks
	arena.retie_chicks()
	player.respawn(arena.global_position + Vector2(300, 0))
	for i in 600:
		await physics_frame
		player.health.reset()
		if bird.can_descend():
			break
	var before: float = bird.health.current
	for i in 12:
		_strike(bird, 400.0)
	_check("tutulmada havada vuruş işlemiyor, sendelemiyor", bird.health.current == before and not bird.is_grounded())
	bird._on_hit_resolved(3) # PARRIED
	_check("parry de yere indirmiyor", not bird.is_grounded())
	chicks[0].untie()
	await _frames(20)
	_check("tek yarı yetmiyor", not bird.is_grounded() and chicks[0].is_loose())
	_check("öbür yarı çözülebilir", chicks[1].can_be_untied())
	chicks[1].untie()
	for i in 600:
		await physics_frame
		player.health.reset()
		if bird.is_grounded():
			break
	_check("ikisi çözülünce ana iniyor", bird.is_grounded())
	before = bird.health.current
	for i in 8:
		_strike(bird, 80.0)
		await _frames(2)
	_check("açıklıkta yaralanıyor (%.0f), payı dolunca kalkıyor" % (before - bird.health.current), bird.health.current < before and not bird.is_grounded())
	_check("kalkınca iki düğüm de yeniden bağlı", chicks.all(func(chick: Node) -> bool: return not chick.is_loose()))


## Oyuncunun tuşlarıyla: ruh çıkar, yavruya uçar, J ile çözer. Kuşun darbesi hazırlığı kesebilir, yeniden dener.
func _spirit_unties(player: CharacterBody2D, arena: Node, chick: Node2D) -> bool:
	player.respawn(arena.global_position + Vector2(190, 0))
	for attempt in 8:
		player.health.reset()
		player.tin.reset()
		if not player.is_spirit_out():
			Input.action_press(&"spirit")
			await _frames(4)
			Input.action_release(&"spirit")
			await _frames(40)
		for i in 90:
			if not player.is_spirit_out() or player.spirit.point_of(chick).distance_to(player.spirit.global_position) < 34.0:
				break
			Input.action_press(&"move_left")
			await physics_frame
		Input.action_release(&"move_left")
		if player.is_spirit_out():
			Input.action_press(&"light_attack")
			await _frames(5)
			Input.action_release(&"light_attack")
			await _frames(8)
		if chick.is_loose():
			return true
	return false


func _strike(bird: Node, damage: float) -> void:
	var hit := HitInfo.new()
	hit.attack = load("res://data/attacks/sword_heavy.tres")
	hit.damage = damage
	hit.direction = 1
	bird.hurtbox.receive(hit)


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
