extends SceneTree
## Balbal Beyi testi: canı eşiğe inince yere vurur ve iki uyuyan balbalı uyandırır; ruhla yatıştırılan
## balbal uyanmaz; yenilince kayda geçer, ödülleri belirir ve bir daha doğmaz.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_balbal.gd

const OBA := "res://scenes/levels/oba/yagmalanmis_oba.tscn"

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
	await _open()
	var bey: Node = _level.get_node("BalbalBeyi")
	_check("Balbal Beyi odada ve düşman sayılıyor", bey.is_in_group(&"enemies") and bey.visible)
	_check("ödüller bey yenilmeden görünmüyor", not _level.get_node("KutCekme").visible and not _level.get_node("BalbalTasi").visible)
	# İki balbal ruhla yatıştırılır
	for id in ["UyuyanBalbal1", "UyuyanBalbal2"]:
		_level.get_node(id).seal.untie()
	_check("ruhun çözdüğü balbal yatışıyor", _level.get_node("UyuyanBalbal1").is_calm)
	# Bey yaralı: ilk saldırısı yere vuruş olmalı
	_player.respawn(bey.global_position + Vector2(-40, -2))
	bey.health.take_damage(bey.health.max_health * 0.4)
	var called := false
	for i in 600:
		_player.health.current = _player.health.max_health
		if bey.hitbox.attack == bey.call_attack and bey.hitbox.phase == 2:
			called = true
		if called and bey.hitbox.phase == 0:
			break
		await physics_frame
	_check("canı eşiğe inen bey yere vuruyor", called)
	await _frames(3)
	var risen := 0
	for balbal in _level.get_tree().get_nodes_in_group(&"sleeping_balbals"):
		risen += int(balbal.risen != null)
	_check("iki balbal uyanıyor (%d)" % risen, risen == 2)
	_check("yatışmış balballar uyanmıyor", _level.get_node("UyuyanBalbal1").risen == null and _level.get_node("UyuyanBalbal2").risen == null)
	var golge: Node = _level.get_node("UyuyanBalbal3").risen
	_check("uyanan balbal Kara Gölge olarak saldırıya geçiyor", golge != null and golge.state_machine.current.name != &"Idle")
	# Ölüp dirilince uyanan gölgeler gider, balballar yerine gelir
	_level.call(&"_reset_enemies")
	await _frames(3)
	_check("sıfırlanınca uyanan gölgeler gidiyor", not is_instance_valid(golge) or golge.is_queued_for_deletion())
	_check("sıfırlanınca bey canını topluyor", bey.health.current == bey.health.max_health)
	# Yenilgi
	bey.die()
	await _frames(2)
	_check("yenilen bey kayda geçiyor", _game.has_flag(OBA + ":balbal_beyi"))
	_check("Kut Çekme ve balbal taşı beliriyor", _level.get_node("KutCekme").visible and _level.get_node("BalbalTasi").visible)
	_level.queue_free()
	await _frames(2)
	await _open()
	bey = _level.get_node("BalbalBeyi")
	_check("yenilen bey bir daha doğmuyor", not bey.visible and not bey.is_in_group(&"enemies"))
	_check("yatışmış balbal kayıtta yatışık", _level.get_node("UyuyanBalbal1").is_calm)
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
