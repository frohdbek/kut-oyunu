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
	player.take_weapon(yay)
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


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, passed: bool) -> void:
	print("%s  %s" % ["OK  " if passed else "HATA", label])
	_failures += int(not passed)
