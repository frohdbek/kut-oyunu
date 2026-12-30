extends SceneTree
## Ulu Arçura ve Aşçıbaşı testi: Ulu Arçura uzaktakinin altından kök fırlatır, kutu koparılınca kökleri kurur;
## Aşçıbaşı iki kazan taşır, ruh her koparışta birini düşürür. İkisi de bir kez yenilir, ödülleri o an belirir.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_mini_boss.gd

const ORMAN := "res://scenes/levels/orman/kara_orman.tscn"
const MAGARA := "res://scenes/levels/magara/tepegoz_magarasi.tscn"

var _failures := 0
var _save: Node
var _game: Node
var _level: Node2D
var _player: CharacterBody2D


func _initialize() -> void:
	_run()


func _run() -> void:
	_game = root.get_node("GameManager")
	_save = root.get_node("SaveManager")
	_save.save_path = "user://test_save.json"
	_save.delete_save()
	_save.load_game()
	await _test_ulu_arcura()
	await _test_asci_basi()
	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _test_ulu_arcura() -> void:
	await _open(ORMAN)
	var ulu: Node = _level.get_node("UluArcura")
	var arena: Node = _level.get_node("YelbegenArena")
	var boss: Node = arena.get_node("Boss")
	_game.skip_boss_intros = true
	_check("Ulu Arçura Yelbegen'in açıklığında, Yelbegen görünmüyor (OT-140)", ulu.is_in_group(&"enemies") and arena.has_herald()
			and not boss.visible and not _level.get_node("UluArdic").visible)
	_player.respawn(arena.global_position + Vector2(8, -2))
	await _frames(60)
	_check("alp girmeden Ulu Arçura kıpırdamıyor", ulu.is_waiting() and ulu.state_machine.current.name == &"Idle")
	_player.respawn(arena.global_position + Vector2(90, -2))
	await _frames(5)
	_check("girince Ulu Arçura'nın savaşı başlıyor", arena.is_fighting and _level.hud.boss_name.text == "Ulu Arçura" and not boss.visible)
	var height: float = ulu.visual.sprite.sprite_frames.get_frame_texture("Chase", 0).get_height()
	_check("Ulu Arçura iri çizimiyle, önünde kapan yok (OD2-12)", height > 150.0 and not _level.has_node("JawTrap8"))
	_player.respawn(ulu.global_position + Vector2(-112, -2))
	var rooted := false
	var hurt := false
	for i in 600:
		for node in get_nodes_in_group(&"projectiles"):
			rooted = rooted or node.name.begins_with("RootSpike")
		if rooted:
			break
		await physics_frame
	_check("uzaktakinin altından kök fırlatıyor (%s, %.0f px)" % [ulu.state_machine.current.name, _player.global_position.x - ulu.global_position.x], rooted)
	var before: float = _player.health.current
	await _frames(60)
	hurt = _player.health.current < before
	_check("duran alp'i kök yaralıyor", hurt)
	_player.health.reset()
	var crack: Node = ulu.get_node("Visual/KorYarik")
	var narrow: float = crack.goal()
	ulu.health.current = ulu.health.max_health * 0.4
	_check("göğsündeki yarık canı azaldıkça açılıyor (%.2f → %.2f)" % [narrow, crack.goal()], narrow < 0.4 and crack.goal() > 0.8)
	ulu.health.reset()
	ulu._burrow_left = 0.0
	_player.respawn(ulu.global_position + Vector2(-110, -2))
	for i in 600:
		if ulu.state_machine.current.name == &"Burrow":
			break
		await physics_frame
	for i in 120:
		if ulu.is_buried():
			break
		await physics_frame
	for spike: Node in get_nodes_in_group(&"projectiles"): # Önceki kökler ölçümü bozmasın
		spike.queue_free()
	_player.health.reset()
	_check("toprağa gömülüyor, gömülüyken vurulamıyor", ulu.is_buried() and not ulu.can_be_ripped())
	for i in 200:
		if _player.health.current < _player.health.max_health:
			break
		await physics_frame
	_check("alp'in altından fırlıyor", _player.health.current < _player.health.max_health and absf(ulu.global_position.x - _player.global_position.x) < 80.0)
	for i in 200:
		if ulu.state_machine.current.name == &"Chase":
			break
		await physics_frame
	ulu.rip_kut(1.0)
	_check("kutu koparılınca kökleri kuruyor", not ulu.has_roots)
	var before_kut: int = _game.kut
	for i in 40:
		var hit := HitInfo.new()
		hit.attack = load("res://data/attacks/kam_davul.tres")
		hit.damage = 90.0
		hit.critical_multiplier = 2.0
		hit.direction = 1
		ulu.hurtbox.receive(hit)
		if not arena.has_herald():
			break
		await physics_frame
	await _frames(10)
	_check("canı azalınca Yelbegen iniyor, savaş onunla sürüyor", boss.visible and arena.is_fighting and _level.hud.boss_name.text == "Yelbegen"
			and boss.state_machine.current.name == &"Chase" and boss.can_process() and _game.kut >= before_kut + 700)
	_check("yenilince ardıç beliriyor", _level.get_node("UluArdic").visible and _game.has_flag(ORMAN + ":ulu_arcura"))
	await _close()
	await _open(ORMAN)
	_check("yenilen Ulu Arçura bir daha doğmuyor, Yelbegen uyuyor", not _level.get_node("UluArcura").is_in_group(&"enemies") and _level.get_node("YelbegenArena/Boss").visible)
	await _close()


func _test_asci_basi() -> void:
	await _open(MAGARA)
	var asci: Node = _level.get_node("AsciBasi")
	_check("Aşçıbaşı iki kazanla bekliyor", asci.pots == 2 and asci.has_pot and not _level.get_node("KazanKulpu").visible)
	asci.rip_kut(1.0)
	_check("ruh bir kazanı düşürüyor, öteki kalıyor", asci.pots == 1 and asci.has_pot)
	await _frames(200)
	asci.rip_kut(1.0)
	_check("ikinci koparışta kazan kalmıyor", asci.pots == 0 and not asci.has_pot)
	_level.call(&"_reset_enemies")
	_check("dirilişte kazanlar geri geliyor", asci.pots == 2)
	asci.die()
	await _frames(2)
	_check("yenilince kazan kulpu beliriyor", _level.get_node("KazanKulpu").visible)
	await _close()
	await _open(MAGARA)
	_check("yenilen Aşçıbaşı bir daha doğmuyor", not _level.get_node("AsciBasi").is_in_group(&"enemies"))
	await _close()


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
