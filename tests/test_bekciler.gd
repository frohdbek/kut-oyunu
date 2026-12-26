extends SceneTree
## Suyla Kırığı (Bayterek) ve Gök Dilli (Tamu), OT-149: üzüt iki bölgede de yok; Suyla uyarıp ışığını yollar, zıplayana
## değmez, yakındakini biçer, ruh onu dağıtır; Gök Dilli diliyle çeker, ardından yumruklar, boşa giden dilin ardından
## yumruk gelmez, savurması zıplanır, yerdeki dili kesilir. Hiçbiri alp'i daldan düşürmez.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_bekciler.gd

const BAYTEREK := "res://scenes/levels/bayterek/bayterek_dallari.tscn"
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
	await _open(BAYTEREK, "Suyla")
	await _suyla()
	_level.free()
	await _open(TAMU, "GokDilli")
	await _gok_dilli()
	save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _open(path: String, kind: String) -> void:
	_level = load(path).instantiate()
	root.add_child(_level)
	await _frames(20)
	_player = _level.player
	_player.health.max_health = 5000.0
	_player.health.reset()
	var ghosts := 0
	var loose := []
	var close := []
	for enemy: Node2D in get_nodes_in_group(&"enemies"):
		if enemy.scene_file_path.ends_with("/uzut.tscn"):
			ghosts += 1
		if String(enemy.name).begins_with(kind):
			if not enemy.is_on_floor():
				loose.append(enemy.name)
			for tree: Node2D in get_nodes_in_group(&"sacred_trees"):
				if enemy.global_position.distance_to(tree.global_position) < 144.0:
					close.append(enemy.name)
		elif enemy.name != &"Boss":
			enemy.queue_free()
	_check("%s içinde üzüt yok" % path.get_file(), ghosts == 0)
	_check("%s yere basıyor %s, ağaçtan uzak %s" % [kind, loose, close], loose.is_empty() and close.is_empty())
	await _frames(2)


func _suyla() -> void:
	var foe: Node = _level.get_node("Suyla1")
	var home: Vector2 = foe.global_position
	var ray := await _meet(foe, home + Vector2(-140, 0), foe.gaze_attack, false)
	_check("ışık uyarıyla geliyor (%d kare) ve değiyor" % ray.warned, ray.warned >= 50 and ray.hurt)
	_check("ışık alp'i daldan düşürmedi", _player.global_position.y < home.y + 8.0)
	ray = await _meet(foe, home + Vector2(-140, 0), foe.gaze_attack, true)
	_check("ışığın üstünden zıplanıyor", ray.seen and not ray.hurt)
	ray = await _meet(foe, home + Vector2(-40, 0), foe.stats.combo[0], false)
	_check("yakındakini orakla biçiyor", ray.hurt)
	foe.reset()
	foe.rip_kut(1.0)
	await _frames(5)
	_check("kutu koparılınca dağılıyor", foe.state_machine.current.name == &"Stunned" and not foe._beam.visible)
	await _frames(70)
	_check("sonra yeniden toplanıyor", foe.state_machine.current.name != &"Stunned")
	foe.die()
	await _frames(90)
	_check("ölünce kayboluyor", not foe.visible)


func _gok_dilli() -> void:
	var foe: Node = _level.get_node("GokDilli1")
	var home: Vector2 = foe.global_position
	var tongue := await _meet(foe, home + Vector2(-120, 0), foe.spear_combo[0], false)
	_check("dil uyarıyla geliyor (%d kare) ve değiyor" % tongue.warned, tongue.warned >= 38 and tongue.hurt)
	var near := 999.0
	var fists := 0
	for i in 100:
		await physics_frame
		near = minf(near, absf(_player.global_position.x - foe.global_position.x))
		if foe.hitbox.attack == foe.spear_combo[1] and foe.hitbox.phase == 2:
			fists += 1
	_check("dil önüne çekiyor (%.0f px), ardından yumruk" % near, near < 70.0 and fists > 0)
	# Boşa giden dilin ardından yumruk gelmez
	tongue = await _meet(foe, home + Vector2(-120, 0), foe.spear_combo[0], true)
	fists = 0
	for i in 50:
		await physics_frame
		if foe.hitbox.attack == foe.spear_combo[1] and foe.hitbox.phase != 0:
			fists += 1
	_check("dilin üstünden zıplanıyor, boşa gidince yumruk yok (%d)" % fists, tongue.seen and not tongue.hurt and fists == 0)
	tongue = await _meet(foe, home + Vector2(-120, 0), foe.lash_attack, false)
	_check("savurma durana değiyor", tongue.hurt)
	tongue = await _meet(foe, home + Vector2(-120, 0), foe.lash_attack, true)
	_check("savurmanın üstünden zıplanıyor", tongue.seen and not tongue.hurt)
	await _frames(2)
	# Yerde yatan dil uzaktan kesilir
	var life: float = foe.health.current
	Input.action_press(&"light_attack")
	await _frames(4)
	Input.action_release(&"light_attack")
	await _frames(26)
	_check("yerdeki dil kesiliyor (%.0f px uzaktan)" % absf(_player.global_position.x - foe.global_position.x), foe.health.current < life)
	foe.reset()
	await _frames(3)
	_check("dilini toplayınca uzaktan vurulmuyor", foe.get_node("Hurtbox/TongueShape").disabled)
	foe.rip_kut(1.0)
	_check("kutu koparılabiliyor", foe.state_machine.current.name == &"Stunned")


## Alp'i `at` noktasına koyar, düşmana verilen saldırıyı yaptırır. `leaps` ise vuruş gelirken zıplar.
func _meet(foe: Node, at: Vector2, attack: Resource, leaps: bool) -> Dictionary:
	foe.reset()
	_player.respawn(at)
	_player.facing = 1
	await _frames(12)
	foe.facing = -1
	var list: Array = [attack] if attack != foe.stats.combo[0] else foe.stats.combo
	if "spear_combo" in foe and attack == foe.spear_combo[0]:
		list = foe.spear_combo
	foe._combo = Array(list, TYPE_OBJECT, &"Resource", load("res://scripts/combat/attack_data.gd"))
	foe.target = _player
	foe.state_machine.transition_to(&"Attack")
	var health: float = _player.health.current
	var result := {warned = 0, hurt = false, seen = false}
	for i in 150:
		_player.is_invulnerable = false
		await physics_frame
		if foe.hitbox.phase == 1 and foe.hitbox.attack == attack:
			result.warned += 1
			if leaps and foe.hitbox.windup_left() < (0.16 if attack.offset.y > -20.0 else 0.28):
				Input.action_press(&"jump")
		elif foe.hitbox.phase == 2:
			result.seen = true
		elif foe.hitbox.phase == 3:
			break
		result.hurt = result.hurt or _player.health.current < health
		if result.hurt and attack != foe.stats.combo[0] and foe.hitbox.phase == 2:
			break
	Input.action_release(&"jump")
	if leaps:
		for i in 60:
			if _player.is_on_floor():
				break
			await physics_frame
	return result


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(what: String, ok: bool) -> void:
	print("%s %s" % ["  ok " if ok else "HATA ", what])
	if not ok:
		_failures += 1
