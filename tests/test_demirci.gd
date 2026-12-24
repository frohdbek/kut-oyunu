extends SceneTree
## Demirci testi: Tarkan Usta mağara ağılında; kara polad ve Kut ile silahı bir kademe güçlendirir, hasar artar,
## kademe kayda geçer; polad ya da Kut yetmezse dövmez; +5'ten ötesi yok. Kara polad heybede kullanılmaz.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_demirci.gd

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
	_level = load(MAGARA).instantiate()
	root.add_child(_level)
	await _frames(10)
	_player = _level.player
	var smith: Node = _level.get_node("TarkanUsta")
	var polad: Resource = load("res://data/items/kara_polad.tres")
	_check("kara polad beş yerde", _level.has_node("PoladAsci") and _level.has_node("PoladYarik"))
	_check("kara polad kullanılmıyor", not polad.use(_player))
	var weapon: Resource = _player.weapon
	var power: float = _player.hitbox.power
	smith.look.player = _player
	smith.look.interacted.emit()
	await _frames(2)
	_check("örs menüsü açılıyor, silah satırı var", smith.menu.visible and smith.menu.buttons().size() >= 1)
	var row: Button = smith.menu.buttons()[0]
	_game.kut = 5000
	row.pressed.emit()
	_check("polad yoksa dövmüyor", _game.weapon_level(weapon.id) == 0 and _game.kut == 5000)
	polad.grant(_player)
	_game.kut = 100
	row.pressed.emit()
	_check("Kut yetmezse dövmüyor", _game.weapon_level(weapon.id) == 0 and polad.count() == 1)
	_game.kut = 5000
	row.pressed.emit()
	_check("polad ve Kut ile +1", _game.weapon_level(weapon.id) == 1 and polad.count() == 0 and _game.kut == 4700)
	_check("hasar artıyor (%.2f → %.2f)" % [power, _player.hitbox.power], is_equal_approx(_player.hitbox.power, power * 1.08))
	_check("satır kademeyi gösteriyor", row.text.contains("+1"))
	for i in 6:
		polad.grant(_player)
		_game.kut = 99999
		row.pressed.emit()
	_check("+5'ten ötesi yok", _game.weapon_level(weapon.id) == 5)
	smith.menu.close()
	for owned: Resource in _player.weapons:
		_game.set_flag(owned.save_flag())
	smith.menu.open(smith, _player)
	await _frames(30)
	var screen := Rect2(Vector2.ZERO, root.get_visible_rect().size)
	_check("altı silahla menü ekrana sığıyor, Ayrıl görünüyor", smith.menu.buttons().size() == 6 \
			and screen.encloses(smith.menu.get_node("Center/Panel").get_global_rect()) and screen.encloses(smith.menu.leave_button.get_global_rect()))
	smith.menu.close()
	_save.save_game()
	_game.from_dict({})
	_save.load_game()
	_check("kademe kayıtta", _game.weapon_level(weapon.id) == 5)
	_level.queue_free()
	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, passed: bool) -> void:
	print("%s  %s" % ["OK  " if passed else "HATA", label])
	_failures += int(not passed)
