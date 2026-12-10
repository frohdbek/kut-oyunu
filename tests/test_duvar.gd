extends SceneTree
## Kırılan duvar testi: hafif vuruş seker, ağır vuruş çatlatır, iki güçlü vuruşta yıkılır ve kayda geçer;
## Oba'nın gizli odasına çukurdaki çıkıntıdan ulaşılır, içinde Kızıl Şerit var.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_duvar.gd

const OBA := "res://scenes/levels/oba/yagmalanmis_oba.tscn"
const LIGHT := "res://data/attacks/sword_light_1.tres"
const HEAVY := "res://data/attacks/sword_heavy.tres"
const AXE := "res://data/attacks/axe_light_2.tres"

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
	var wall: Node2D = _level.get_node("GizliDuvar")
	# Çıkıntıda durulabiliyor
	var ledge := Vector2(130 * 16 + 8, 41 * 16)
	_player.respawn(ledge + Vector2(0, -2))
	await _frames(30)
	_check("çukurdaki çıkıntıda durulabiliyor", _player.is_on_floor() and absf(_player.global_position.y - ledge.y) < 2.0)
	_check("duvar odaya geçişi kapatıyor", _player.test_move(_player.global_transform, Vector2(40, 0)))
	_check("hafif vuruş duvarı çatlatmıyor", _hit(wall, LIGHT) == 2 and wall.cracks == 0)
	_check("ağır vuruş çatlatıyor", _hit(wall, HEAVY) == 4 and wall.cracks == 1 and not wall.is_broken)
	_hit(wall, AXE)
	_check("ikinci güçlü vuruşta (balta) yıkılıyor", wall.is_broken)
	await _frames(4)
	_check("yıkılan duvarın ardına geçiliyor", not _player.test_move(_player.global_transform, Vector2(40, 0)))
	_check("odada Kızıl Şerit ve söz var", _level.has_node("KizilSerit") and _level.has_node("GizliOdaLore"))
	_level.queue_free()
	await _frames(2)
	await _open()
	_check("yıkılan duvar kayıtta yıkık kalıyor", _level.get_node("GizliDuvar").is_broken)
	_level.queue_free()
	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _hit(wall: Node2D, attack: String) -> int:
	var hit := HitInfo.new()
	hit.attack = load(attack)
	hit.damage = 30.0
	hit.direction = 1
	return wall.hurtbox.receive(hit)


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
