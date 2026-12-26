extends SceneTree
## Çomak testi: ağıldaki mezardan alınır, yuvaya girer; saldırıları kılıçtan hızlı ve duruşu daha çok kırar,
## ağır vuruşu kalkanı yarar; her zırhta kendi çizimi ve bütün saldırı kareleri vardır.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_comak.gd

const MAGARA := "res://scenes/levels/magara/tepegoz_magarasi.tscn"

var _failures := 0


func _initialize() -> void:
	_run()


func _run() -> void:
	var game: Node = root.get_node("GameManager")
	var save: Node = root.get_node("SaveManager")
	save.save_path = "user://test_save.json"
	save.delete_save()
	save.load_game()
	var comak: Resource = load("res://data/weapons/comak.tres")
	var sword: Resource = load("res://data/weapons/sword.tres")
	_check("hafif vuruş kılıçtan hızlı", comak.light_combo[0].windup < sword.light_combo[0].windup)
	_check("duruşu daha çok kırar", comak.light_combo.all(func(a: Resource) -> bool: return a.poise_damage > sword.light_combo[0].poise_damage))
	_check("ağır vuruş kalkanı yarar", comak.heavy_attack.breaks_guard)
	for armor_path in ["kuyak", "abasi", "golge_zirhi"]:
		var armor: Resource = load("res://data/armors/%s.tres" % armor_path)
		var frames: SpriteFrames = armor.frames_for(comak)
		_check("%s ile kendi çizimi" % armor_path, frames != null and frames != armor.frames_for(sword))
	var missing: Array[String] = []
	for attack: Resource in comak.all_attacks():
		if attack == null:
			continue
		for phase in ["_windup", "_active", "_recovery"]:
			if not comak.frames.has_animation(attack.animation + phase):
				missing.append(attack.animation + phase)
	_check("bütün saldırı kareleri var %s" % str(missing), missing.is_empty())
	var level: Node = load(MAGARA).instantiate()
	root.add_child(level)
	await _frames(10)
	var player: Node = level.player
	var pickup: Node = level.get_node("PlantedComak")
	player.respawn(pickup.global_position + Vector2(-4, 0))
	await _frames(20)
	if is_instance_valid(pickup):
		pickup.grant(player)
	await _frames(2)
	_check("çomak alınıyor, kuşanmak oyuncuya kalıyor", player.owned_weapons().has(comak) and not game.weapon_slots.has("comak"))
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
