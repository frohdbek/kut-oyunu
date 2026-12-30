extends SceneTree
## Erlik Han testi: üç formun kuralları (kılıç, ruhun söktüğü kut, kutun bedenle birliği), geçişler, bütün
## hamleler ve yeni yeteneğin kaydı. Savaşın kazanılabilirliğini test_erlik_savas denetler.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_erlik.gd

const TAMU := "res://scenes/levels/tamu/tamu.tscn"

var _failures := 0


func _initialize() -> void:
	_run()


func _run() -> void:
	var game: Node = root.get_node("GameManager")
	var save: Node = root.get_node("SaveManager")
	save.save_path = "user://test_save.json"
	save.delete_save()
	save.load_game()
	root.get_node("GameManager").skip_boss_intros = true # Giriş ayrı sınanıyor (test_boss_giris)
	var level: Node = load(TAMU).instantiate()
	root.add_child(level)
	await _frames(10)
	for name in ["Yek1", "Yek2", "Yek3", "Yek4"]:
		level.get_node(name).queue_free()
	var player: CharacterBody2D = level.player
	var arena: Node = level.get_node("ErlikArena")
	var erlik: Node = arena.get_node("Boss")
	var chain: Node = arena.get_node("HanChain")
	_check("savaştan önce zincir çözülmez", not chain.can_be_untied())
	var fires: Array = arena.get_node("Fires").get_children()
	_check("savaştan önce otağın mangalları sönük (OD-16)", fires.size() >= 4 and fires.all(func(fire: Node) -> bool: return not fire.is_lit and fire.glow.lit < 0.01))
	player.health.max_health = 99999.0
	player.health.reset()
	player.respawn(arena.global_position + Vector2(110, 0))
	player.health.max_health = 99999.0
	player.health.reset()
	await _frames(20)
	_check("savaş başlıyor", arena.is_fighting)
	await _frames(90)
	_check("savaşla mangallar sırayla tutuşuyor", fires.all(func(fire: Node) -> bool: return fire.is_lit and fire.glow.lit > 0.9))
	_check("Erlik ayakta, yerde", erlik.is_on_floor() and not erlik.is_collecting())
	_check("Erlik kendi çiziminde (OD-11g)", erlik.visual.sprite.sprite_frames.resource_path.ends_with("erlik_frames.tres") and erlik.visual.scale.y == 1.0)
	await _frames(60)
	# Form 1: kılıç işler, hanın zinciri açıklık verir
	var before: float = erlik.health.current
	_hit(erlik, 50.0)
	_check("form 1: kılıç işliyor", is_equal_approx(before - erlik.health.current, 50.0))
	_check("form 1: ruh Erlik'in kutunu koparamaz", not erlik.can_be_ripped())
	_check("hanın zinciri çözülebilir", chain.can_be_untied())
	# Han konuşur, seçimini söylemez (MD-33)
	player.state_machine.transition_to(&"Spirit")
	await _frames(30)
	_check("han uzaktan konuşmuyor", not "Ya sen" in level.hud.subtitle_label.text)
	player.spirit.global_position = chain.global_position + Vector2(-20, -24)
	await _frames(4)
	_check("ruh yaklaşınca han konuşuyor", level.hud.subtitle_label.text == chain.line and "sorma" in chain.line)
	player.state_machine.transition_to(&"Idle")
	await _frames(5)
	chain.untie()
	await _frames(5)
	_check("Erlik borcunu almaya diz çöküyor", erlik.is_collecting())
	_check("zincir yeniden bağlanana dek çözülmez", not chain.can_be_untied())
	before = erlik.health.current
	_hit(erlik, 40.0, 2.0)
	var first: float = before - erlik.health.current
	before = erlik.health.current
	_hit(erlik, 40.0, 2.0)
	_check("diz çökünce yalnızca ilk vuruş kritik (%.0f, %.0f)" % [first, before - erlik.health.current], is_equal_approx(first, 80.0) and is_equal_approx(before - erlik.health.current, 40.0))
	_check("vuruş diz çökmeyi kısaltmıyor", erlik.state_machine.current.name == &"Stunned")
	_hit(erlik, 9999.0)
	_check("vuruş bir formdan öbürüne taşmıyor", not erlik.is_dead() and is_equal_approx(erlik.health.current, erlik.health.max_health * erlik.stats.form_two_ratio))

	# Form 2: hanın kutunu üstüne giyer
	await _frames(5)
	_check("form 2'ye geçiş sahnesi", erlik.phase == 2 and erlik.is_shifting() and erlik.is_intangible)
	await _until(func() -> bool: return not erlik.is_shifting(), 400)
	var yeks := get_nodes_in_group(&"enemies").filter(func(n: Node) -> bool: return String(n.name).begins_with("ErlikYek"))
	_check("iki Yek çağırıyor (%d)" % yeks.size(), yeks.size() == 2)
	yeks.map(func(yek: Node) -> void: yek.queue_free())
	_check("zincir boş kaldı: han kutu Erlik'te", not chain.can_be_untied())
	for cycle in 3:
		before = erlik.health.current
		_hit(erlik, 100.0)
		_check("form 2: kılıç işlemiyor (%d)" % (cycle + 1), is_equal_approx(before, erlik.health.current))
		_check("ruh kutunu sökebilir (%d)" % (cycle + 1), erlik.can_be_ripped())
		erlik.rip_kut(1.0)
		await _frames(3)
		_hit(erlik, 100.0)
		_check("sersemleyince yaralanıyor (%d)" % (cycle + 1), before - erlik.health.current >= 100.0)
		player.health.reset()
		await _until(func() -> bool: return erlik.open_left <= 0.0, 600)

	# Form 3: kut gerilir, geri fırlar; birlik açılır
	erlik.rip_kut(1.0)
	_check("yetenek henüz yok", not player.knows_unity())
	_hit(erlik, 9999.0)
	await _frames(5)
	var thrown_from: float = player.global_position.x
	_check("form 3'e geçiş sahnesi", erlik.phase == 3 and erlik.is_shifting())
	await _until(func() -> bool: return not erlik.is_shifting() and not player.is_flung, 600)
	_check("kut bedenle bir oldu, yetenek kayda geçti", player.knows_unity() and player.is_united and game.has_flag(game.UNITY))
	_check("fırlayış alp'i uzağa savurdu (%.0f px)" % absf(player.global_position.x - thrown_from), absf(player.global_position.x - thrown_from) > 160.0)
	_check("Erlik'in üçüncü çizimi", erlik.visual.sprite.sprite_frames.resource_path.ends_with("erlik_kor_frames.tres"))
	_check("Tin dolu başlıyor", player.tin.current > player.tin.max_tin * 0.9)
	before = erlik.health.current
	_hit(erlik, 50.0)
	_check("birlikteyken vuruş işliyor", before - erlik.health.current >= 50.0)
	var tin: float = player.tin.current
	await _frames(60)
	_check("birlikte Tin azalıyor (%.0f)" % (tin - player.tin.current), tin - player.tin.current > 6.0)
	await _press(KEY_Q)
	_check("birlikteyken ruh ayrılmıyor", not player.is_spirit_out())
	await _press(KEY_G)
	_check("O birliği kapatıyor", not player.is_united)
	before = erlik.health.current
	_hit(erlik, 100.0)
	_check("birlik dışında vuruş işlemiyor", is_equal_approx(before, erlik.health.current))
	tin = player.tin.current
	await _frames(60)
	_check("birlik dışında Tin doluyor", player.tin.current > tin or is_equal_approx(player.tin.current, player.tin.max_tin))
	player.tin.drain(999.0)
	player.tin.gain(player.stats.unity_minimum + 4.0)
	await _press(KEY_G)
	_check("O birliği kuruyor", player.is_united)
	await _until(func() -> bool: return not player.is_united, 400)
	_check("Tin bitince birlik kendiliğinden kapanıyor", not player.is_united and player.tin.current < 5.0)
	await _press(KEY_G)
	_check("Tin yetmezken kurulmuyor", not player.is_united)

	# Bütün hamleler
	var effects := {}
	var wanted := ["erlik_1.tres", "erlik_2.tres", "erlik_slam.tres", "erlik_lash.tres", "erlik_rush.tres", "erlik_call.tres", "erlik_flame.tscn", "dead_hand.tscn"]
	for i in 16200: # Hamle zarla seçilir: hepsi görülünce biter
		if wanted.all(func(n: String) -> bool: return effects.has(n)):
			break
		await physics_frame
		player.health.reset()
		if i % 200 == 0: # Uzaklık değişsin: kamçı ve atılış orta mesafe ister
			var side := 1.0 if erlik.global_position.x < arena.global_position.x + 480.0 else -1.0
			var away: float = [150.0, 60.0, 260.0][i / 200 % 3]
			player.respawn(Vector2(erlik.global_position.x + side * away, arena.global_position.y))
			player.health.max_health = 99999.0
		if erlik.hitbox.attack != null:
			effects[erlik.hitbox.attack.resource_path.get_file()] = true
		for node in get_nodes_in_group(&"projectiles"):
			effects[node.scene_file_path.get_file()] = true
	_check("üçüncü formda bütün hamleler (%s)" % ", ".join(wanted.filter(func(n: String) -> bool: return not effects.has(n))), wanted.all(func(n: String) -> bool: return effects.has(n)))
	# Yenilen alp birliği yitirir (OT-71); yarım kalan savaşın kaydı da onu taşımaz
	player.unite(true)
	arena.reset()
	erlik.reset()
	_check("ölünce birlik sıfırlanıyor", not player.knows_unity() and not player.is_united and erlik.phase == 1)
	game.set_flag(game.UNITY)
	save.save_game()
	save.load_game()
	_check("yarım savaşın kaydında birlik yok", not game.has_flag(game.UNITY))
	player.respawn(arena.global_position + Vector2(110, 0))
	await _frames(30)
	game.set_flag(game.UNITY)
	erlik.die()
	await _frames(200)
	_check("yenilince kayda geçiyor", game.has_flag(TAMU + ":erlik_han"))
	_check("savaş bitiyor", not arena.is_fighting)
	# Ölmez, diz çöker (MD-34)
	_check("Erlik dağılmıyor, diz çöküyor", erlik.visible and erlik.visual.sprite.animation == &"Yielded" and is_zero_approx(erlik.visual.dissolve))
	_check("son sözünü söylüyor", "Alacağımı yenemedin" in level.hud.subtitle_label.text)
	_check("yolu kesmiyor, vurulmuyor, kutu kopmuyor", not erlik.blocks_body() and not erlik.can_be_ripped())
	player.respawn(erlik.global_position + Vector2(-50, 0))
	await _frames(12)
	_check("yanında E ile konuşuluyor", erlik.talk.look.player == player and erlik.talk.look.enabled)
	for i in 2:
		erlik.talk.look.interacted.emit()
	_check("ikinci sözü", "hakan demişti" in level.hud.subtitle_label.text)
	_check("hanın kutu zincirine döndü, otağda çözülmüyor (kökün dibinde çözülür, test_kok)", chain._taker == null and not chain.can_be_untied())
	call_group(&"enemies", &"reset")
	await _frames(5)
	_check("dinlenince savaş yeniden başlamıyor", erlik.is_dead() and erlik.state_machine.current.name == &"Dead")
	level.free()
	level = load(TAMU).instantiate()
	root.add_child(level)
	await _frames(10)
	player = level.player
	arena = level.get_node("ErlikArena")
	erlik = arena.get_node("Boss")
	var kut: int = game.kut
	player.respawn(arena.global_position + Vector2(110, 0))
	await _frames(150)
	_check("bölüme dönünce Erlik hâlâ diz çökmüş, savaş yok", erlik.visible and erlik.visual.sprite.animation == &"Yielded" and not arena.is_fighting and erlik.talk.look.enabled)
	_check("Kut ikinci kez verilmiyor", game.kut == kut)
	save.save_game()
	game.new_game()
	_check("yeni oyunda yetenek yok", not player.knows_unity())
	save.load_game()
	_check("yetenek kayıttan geliyor", player.knows_unity())
	await _press(KEY_G)
	_check("Erlik'ten sonra da kullanılıyor", player.is_united)
	# Kayıttan dönünce yarık açık, otağ sönmüş, yol menüsüz (OT-218)
	_check("kayıttan dönünce yarık açık, otağın ateşleri sönük", arena.rift.amount == 1.0 and arena.rift.visible and not arena.get_node("Fires/Brazier7").is_lit and not arena.get_node("Fires/Brazier2").is_lit)
	_check("menü açılmıyor, oyun durmuyor", not paused and arena.get_children().all(func(n: Node) -> bool: return not n is CanvasLayer))
	_check("otağ soğuk", level.atmosphere.chill > 0.9)
	var crack: Sprite2D = arena.rift.crack
	_check("yarık tavandan yere iniyor, tahtın ardında, tünele uzanıyor", crack.texture.get_height() >= arena.rift.tall and arena.rift.z_index < level.get_node("Taht").z_index
			and crack.offset.x + crack.texture.get_width() >= arena.rift.tunnel and crack.material.get_shader_parameter(&"amount") == 1.0)
	arena.rift.nudge_after = arena.rift._waited + 0.2
	await _frames(60)
	_check("oyalanınca ışık bir kez daha atıyor", arena.rift.has_nudged and arena.rift._wave < 1.0 and arena.rift.wave.lit > 0.0)
	await _frames(360)
	_check("sonra yalnızca yanıyor", arena.rift._wave == 1.0 and arena.rift.amount == 1.0)
	player.respawn(arena.global_position + Vector2(-60, 0))
	await _frames(100)
	_check("otağdan çıkınca Tamu kendi rengine dönüyor", level.atmosphere.chill < 0.1)
	level.queue_free()
	save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _hit(target: Node, damage: float, critical := 1.0) -> void:
	var hit := HitInfo.new()
	hit.attack = load("res://data/attacks/sword_heavy.tres")
	hit.damage = damage
	hit.critical_multiplier = critical
	hit.direction = 1
	target.hurtbox.receive(hit)


func _until(condition: Callable, limit: int) -> void:
	for i in limit:
		if condition.call():
			return
		await physics_frame


func _press(code: Key) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventKey.new()
		event.physical_keycode = code
		event.keycode = code
		event.pressed = pressed
		Input.parse_input_event(event)
		await _frames(4)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, passed: bool) -> void:
	print("%s  %s" % ["OK  " if passed else "HATA", label])
	_failures += int(not passed)
