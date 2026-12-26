extends SceneTree
## Hollotuk testi: dalın üstünde gidip gelir, dalın ucundan düşmez; alp'i görünce ona yürür, değince savurur
## (bloklanmaz); kılıç ve büyü işlemez; ruh iyenin kutunu koparınca dağılır.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_hollotuk.gd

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
	_check("bayterekte dört hollotuk", level.has_node("Hollotuk1") and level.has_node("Hollotuk4"))
	for name in ["Kuzgun1", "Kuzgun2", "Kuzgun3", "Kuzgun4", "KaraKiz1", "KaraKiz2", "Hollotuk2"]:
		level.get_node(name).queue_free()
	var wind: Node = level.get_node("Hollotuk1")
	var y: float = wind.global_position.y
	var low := INF
	var high := -INF
	var start: float = wind.global_position.x
	for i in 600:
		await physics_frame
		low = minf(low, wind.global_position.x)
		high = maxf(high, wind.global_position.x)
	_check("dalda gidip geliyor (%.0f … %.0f)" % [low, high], high - low > 100.0 and absf(wind.global_position.y - y) < 4.0)
	player.respawn(Vector2(wind.global_position.x + 100.0, wind.global_position.y))
	await _frames(5)
	var before: float = wind.global_position.distance_to(player.global_position)
	var health: float = player.health.current
	var launched := false
	for i in 300:
		await physics_frame
		if player.state_machine.current.name in [&"Hurt", &"Fallen"] or player.velocity.length() > 150.0:
			launched = true
			break
	_check("alp'e yürüyüp savuruyor", launched and player.health.current < health)
	var hit := HitInfo.new()
	hit.attack = load("res://data/attacks/sword_heavy.tres")
	hit.damage = 200.0
	hit.direction = 1
	_check("kılıç işlemiyor", wind.hurtbox.receive(hit) == 0 and not wind.is_dead())
	hit.attack = load("res://data/attacks/kam_alaz.tres")
	_check("büyü işlemiyor", wind.hurtbox.receive(hit) == 0 and not wind.is_dead())
	_check("ruh koparabiliyor", wind.can_be_ripped())
	wind.rip_kut(1.0)
	_check("ilk koparışta durulan hortum dağılmıyor", not wind.is_dead())
	wind.rip_kut(1.0)
	_check("ikinci koparışta dağılıyor", wind.is_dead())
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
