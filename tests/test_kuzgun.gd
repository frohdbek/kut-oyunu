extends SceneTree
## Kuzgun testi: alp'i görünce tepesine süzülür; uyarıp dalar; değerse başa konar, gagalar, ekranın kenarı kararır;
## takla kuşu silkeler; kılıçla ölür; kutu koparılınca yere düşer.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_kuzgun.gd

const BAYTEREK := "res://scenes/levels/bayterek/bayterek_dallari.tscn"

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
	await _frames(10)
	_player = _level.player
	_check("bayterekte sekiz kuzgun", _count() == 8)
	var bird: Node = _level.get_node("Kuzgun1")
	for other in ["Kuzgun2", "Kuzgun3", "Kuzgun4"]:
		_level.get_node(other).queue_free()
	_player.respawn(Vector2(bird.global_position.x - 40, 1984))
	_player.is_invulnerable = false
	await _frames(5)
	bird.global_position = _player.global_position + Vector2(60, -140)
	# Alp'in tepesine süzülür, uyarıp dalar
	var dived := false
	var above := false
	for i in 400:
		await physics_frame
		if bird.state_machine.current.name == &"Chase" and bird.global_position.y < _player.global_position.y - 40.0 and absf(bird.global_position.x - _player.global_position.x) < 60.0:
			above = true
		if bird.mode == 1:
			dived = true
		if bird.is_perched():
			break
	_check("alp'in tepesine süzülüyor", above)
	_check("dalıyor", dived)
	_check("başa konuyor", bird.is_perched())
	var health: float = _player.health.current
	await _frames(40)
	_check("gagalıyor (%.0f → %.0f)" % [health, _player.health.current], _player.health.current < health)
	_check("ekranın kenarı kararıyor", _level.hud.is_blind())
	_player.is_invulnerable = true # takla
	await _frames(3)
	_check("takla kuşu silkeliyor", not bird.is_perched())
	_player.is_invulnerable = false
	# Kut koparılınca yere düşer
	bird.rip_kut(3.0)
	await _frames(90)
	_check("kutu koparılınca yere düşüyor", bird.is_on_floor() and bird.state_machine.current.name == &"Stunned")
	# Kılıç öldürür
	var hit := HitInfo.new()
	hit.attack = load("res://data/attacks/sword_heavy.tres")
	hit.damage = 200.0
	hit.direction = 1
	bird.hurtbox.receive(hit)
	_check("kılıçla ölüyor", bird.is_dead())
	_level.queue_free()
	save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _count() -> int:
	var count := 0
	for enemy in _level.get_tree().get_nodes_in_group(&"enemies"):
		if enemy.name.begins_with("Kuzgun"):
			count += 1
	return count


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, passed: bool) -> void:
	print("%s  %s" % ["OK  " if passed else "HATA", label])
	_failures += int(not passed)
