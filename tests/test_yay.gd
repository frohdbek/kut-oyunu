extends SceneTree
## Yay testi: hafif saldırı ok fırlatır, ok düşmanı yaralar ve sadaktan düşer; ok bitince atış boşa gider;
## dinlenince sadak dolar; ok Güç ve şarjla güçlenir; her zırhta kendi çizimi; Ak Yazı kurganında bulunur.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_yay.gd

const OBA := "res://scenes/levels/oba/yagmalanmis_oba.tscn"
const AK := "res://scenes/levels/yazi/ak_yazi.tscn"

var _failures := 0


func _initialize() -> void:
	_run()


func _run() -> void:
	var game: Node = root.get_node("GameManager")
	var save: Node = root.get_node("SaveManager")
	save.save_path = "user://test_save.json"
	save.delete_save()
	save.load_game()
	var yay: Resource = load("res://data/weapons/yay.tres")
	var sword: Resource = load("res://data/weapons/sword.tres")
	for armor_path in ["kuyak", "abasi", "golge_zirhi"]:
		var armor: Resource = load("res://data/armors/%s.tres" % armor_path)
		_check("%s ile kendi çizimi" % armor_path, armor.frames_for(yay) != armor.frames_for(sword))
	var level: Node = load(OBA).instantiate()
	root.add_child(level)
	await _frames(10)
	var player: Node = level.player
	yay.grant(player)
	player.equip(yay)
	await _frames(2)
	_check("yay elde, sadak dolu", player.weapon == yay and player.arrows == player.stats.arrow_capacity)
	# Ok uçar ve önündeki düşmanı yaralar
	var foe: Node = null
	for enemy in level.get_tree().get_nodes_in_group(&"enemies"):
		if enemy.get("health") != null and enemy.is_on_floor():
			foe = enemy
			break
	player.respawn(foe.global_position + Vector2(-140, 0))
	await _frames(10)
	player.facing = 1
	var before: float = foe.health.current
	player.release_arrow(yay.light_combo[0])
	_check("atış sadaktan bir ok düşürür", player.arrows == player.stats.arrow_capacity - 1)
	await _frames(40)
	_check("ok düşmanı yaralıyor (%.0f → %.0f)" % [before, foe.health.current], foe.health.current < before)
	player.arrows = 0
	var flying := level.get_tree().get_nodes_in_group(&"projectiles").size()
	player.release_arrow(yay.light_combo[0])
	_check("ok bitince atış boşa", level.get_tree().get_nodes_in_group(&"projectiles").size() == flying and player.arrows == 0)
	player.restore()
	_check("ok ağaçta dolmuyor, bezirgandan alınıyor", player.arrows == 0)
	var arrow_item: Resource = load("res://data/items/ok.tres")
	arrow_item.grant(player)
	_check("bir demet sekiz ok", player.arrows == 8)
	player.arrows = player.stats.arrow_capacity
	root.get_node("GameManager").set_flag("weapon:yay")
	var kept: Dictionary = root.get_node("GameManager").to_dict()
	kept.goods.erase("ok")
	root.get_node("GameManager").from_dict(kept)
	_check("eski kayıtta sadak boş kalmıyor", player.arrows == player.stats.arrow_capacity)
	player.state_machine.transition_to(&"LightAttack")
	await _frames(30)
	_check("hafif saldırı ok bırakıyor", player.arrows == player.stats.arrow_capacity - 1)
	await _frames(30)
	player.hitbox.damage_multiplier = 1.6
	player.release_arrow(yay.heavy_attack)
	var arrows: Array = level.get_tree().get_nodes_in_group(&"projectiles")
	_check("şarjlı ok güçlü", not arrows.is_empty() and arrows[-1].power >= 1.6)
	player.hitbox.damage_multiplier = 1.0
	await _test_aim(level, player)
	await _test_draw(player)
	level.queue_free()
	await _frames(2)
	root.get_node("GameManager").from_dict({})
	level = load(AK).instantiate()
	root.add_child(level)
	await _frames(10)
	_check("yay Ak Yazı kurganında", level.has_node("FallenYay") and level.get_node("FallenYay").weapon == yay)
	level.queue_free()
	save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


## Yön tuşları oku yatay, çapraz, dümdüz yukarı ve çapraz aşağı yollar; duruş da döner.
func _test_aim(level: Node, player: Node) -> void:
	for enemy in level.get_tree().get_nodes_in_group(&"enemies"):
		enemy.queue_free()
	for way: Array in [["düz", [], 0.0, "light_1"], ["çapraz yukarı", [&"move_up", &"move_right"], 45.0, "aim_rise"], ["sol çapraz yukarı", [&"move_up", &"move_left"], 135.0, "aim_rise"],
			["dümdüz yukarı", [&"move_up"], 90.0, "aim_up"], ["çapraz aşağı", [&"move_down", &"move_right"], -45.0, "aim_fall"]]:
		for arrow in level.get_tree().get_nodes_in_group(&"projectiles"):
			arrow.queue_free()
		await _frames(50)
		player.facing = 1
		player.stamina.reset()
		for key: StringName in way[1]:
			Input.action_press(key)
		player.state_machine.transition_to(&"LightAttack")
		await _frames(6)
		_check("%s: alp o yöne geriyor" % way[0], player.visual.sprite.animation == StringName(way[3] + "_windup"))
		var shot: Node = null
		for i in 30:
			await _frames(1)
			for arrow in level.get_tree().get_nodes_in_group(&"projectiles"):
				if arrow.attack == player.weapon.light_combo[0]:
					shot = arrow
			if shot != null:
				break
		_check("%s: ok o yöne gidiyor" % way[0], shot != null and absf(angle_difference(-shot.rotation, deg_to_rad(way[2]))) < 0.02)
		for key: StringName in way[1]:
			Input.action_release(key)


## Ağır atış tuş bırakılana kadar gerili kalır, uzun gerilen ok güçlüdür; stamina bitince ok yerinde kalır.
func _test_draw(player: Node) -> void:
	var powers := []
	for hold: int in [24, 60, 150]:
		await _frames(60)
		player.stamina.reset()
		var left: int = player.arrows
		Input.action_press(&"heavy_attack")
		player.state_machine.transition_to(&"HeavyAttack")
		await _frames(hold)
		_check("%d kare: tuş basılıyken ok çıkmıyor" % hold, player.arrows == left and player.hitbox.phase == 1)
		powers.append(player.hitbox.damage_multiplier)
		Input.action_release(&"heavy_attack")
		await _frames(3)
		_check("%d kare: bırakınca ok çıkıyor" % hold, player.arrows == left - 1)
	_check("uzun gerilen güçlü, üst sınırı var %s" % [powers], powers[0] < powers[1] and powers[1] < powers[2] and is_equal_approx(powers[2], player.weapon.charge_multiplier))
	await _frames(60)
	player.stamina.reset()
	var kept: int = player.arrows
	Input.action_press(&"heavy_attack")
	player.state_machine.transition_to(&"HeavyAttack")
	await _frames(600)
	_check("stamina bitince yay gevşiyor, ok yerinde", player.arrows == kept and player.hitbox.phase == 0)
	Input.action_release(&"heavy_attack")


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, passed: bool) -> void:
	print("%s  %s" % ["OK  " if passed else "HATA", label])
	_failures += int(not passed)
