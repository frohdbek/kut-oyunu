extends SceneTree
## Azgın Ocak İyesi testi: külde bekler, yaklaşınca doğrulur; uzaktakinin önüne yanan kül döker;
## kutu koparılınca söner; ocağına saçı saçılınca yatışır, düşman olmaktan çıkar ve yanındakini ısıtır.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_ocak.gd

const OBA := "res://scenes/levels/oba/yagmalanmis_oba.tscn"

var _failures := 0
var _save: Node
var _level: Node2D
var _player: CharacterBody2D


func _initialize() -> void:
	_run()


func _run() -> void:
	_save = root.get_node("SaveManager")
	_save.save_path = "user://test_save.json"
	_save.delete_save()
	_save.load_game()
	await _open()
	var ocak: Node = _level.get_node("OcakIyesi")
	_check("ocak iyesi külde bekliyor", ocak.is_in_group(&"enemies") and ocak.state_machine.current.name == &"Idle")
	_player.respawn(ocak.global_position + Vector2(-70, -2))
	var rose := false
	var spilled := false
	for i in 400:
		_player.health.current = _player.health.max_health
		rose = rose or ocak.state_machine.current.name == &"Rise"
		for node in get_nodes_in_group(&"projectiles"):
			spilled = spilled or node.name.begins_with("EmberTrail")
		if rose and spilled:
			break
		await physics_frame
	_check("yaklaşınca doğruluyor", rose)
	_check("uzaktakinin önüne yanan kül döküyor", spilled)
	ocak.rip_kut(1.0)
	_check("kutu koparılınca sönüyor", ocak.is_dead())
	_level.queue_free()
	await _frames(2)
	# Saçı
	await _open()
	ocak = _level.get_node("OcakIyesi")
	var saci: Node = _level.get_node("OcakSaci")
	var charges: int = _player.flask.charges
	saci.look.player = _player
	saci.call(&"_on_offer")
	_check("saçı bir yudum kımız harcıyor", _player.flask.charges == charges - 1)
	_check("saçılan ocak yatışıyor", ocak.is_calm and not ocak.is_in_group(&"enemies"))
	var hit := HitInfo.new()
	hit.attack = load("res://data/attacks/sword_heavy.tres")
	hit.damage = 40.0
	hit.direction = 1
	_check("yatışan ocak vurulmuyor", ocak.hurtbox.receive(hit) == 0)
	for enemy in get_nodes_in_group(&"enemies"):
		enemy.die()
	_player.respawn(ocak.global_position + Vector2(-20, -2))
	await _frames(5)
	_player.health.take_damage(30.0)
	var before: float = _player.health.current
	await _frames(120)
	_check("yanındakini ısıtıyor (%.1f)" % (_player.health.current - before), _player.health.current > before + 4.0)
	_level.queue_free()
	await _frames(2)
	await _open()
	_check("yatışan ocak kayıtta yatışık", _level.get_node("OcakIyesi").is_calm)
	_level.queue_free()
	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _open() -> void:
	_level = load(OBA).instantiate()
	root.add_child(_level)
	await _frames(10)
	_player = _level.player


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, passed: bool) -> void:
	print("%s  %s" % ["OK  " if passed else "HATA", label])
	_failures += int(not passed)
