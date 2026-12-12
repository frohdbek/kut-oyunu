extends SceneTree
## Üzüt testi: bedene süzülür, değince Tin emer ve alp'i ağırlaştırır; kılıç içinden geçer;
## ruh kutunu koparınca dağılır ve Tin verir; büyü değince dağılır; ruh çıkınca açıkça görünür.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_uzut.gd

const OBA := "res://scenes/levels/oba/yagmalanmis_oba.tscn"
const UZUT := "res://scenes/enemies/uzut/uzut.tscn"
const BLADE := "res://data/attacks/sword_heavy.tres"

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
	_level = load(OBA).instantiate()
	root.add_child(_level)
	await _frames(10)
	_player = _level.player
	_check("Oba tünelinde ve gizli kurganda üzüt var", _level.has_node("Uzut1") and _level.has_node("Uzut2")
			and load("res://scenes/levels/yazi/kurgan_yazisi.tscn").instantiate().has_node("Uzut1"))
	var uzut: Node2D = _spawn(Vector2(90, -20))
	await _frames(2)
	_check("üzüt bedendeyken belli belirsiz", uzut.visual.modulate.a < 0.5)
	var start: float = uzut.global_position.distance_to(_player.global_position)
	await _frames(90)
	_check("üzüt bedene süzülüyor", uzut.global_position.distance_to(_player.global_position) < start - 20.0)
	await _until(func() -> bool: return uzut.global_position.distance_to(_player.global_position) < 16.0, 400)
	var tin: float = _player.tin.current
	await _frames(30)
	_check("değince Tin emiyor (%.1f)" % (tin - _player.tin.current), _player.tin.current < tin - 4.0)
	_check("değince alp ağırlaşıyor", _player.is_slowed())
	var hit := HitInfo.new()
	hit.attack = load(BLADE)
	hit.damage = 50.0
	hit.direction = 1
	_check("kılıç içinden geçiyor", uzut.hurtbox.receive(hit) == 0 and not uzut.is_dead())
	# Ruh görünce açık
	_player.restore()
	var health: float = _player.health.current
	await _until(func() -> bool: return _player.health.current < health, 300)
	_check("üzüt pençesiyle bedeni yaralıyor (OD2-09)", _player.health.current < health)
	get_nodes_in_group(&"spirit_sight").map(func(n: Node) -> void: n.show_spirit(true) if n.has_method(&"show_spirit") and n == uzut else null)
	await _frames(30)
	_check("ruh çıkınca açıkça görünüyor", uzut.visual.modulate.a > 0.9)
	# Ruh koparınca dağılır ve Tin verir
	_player.tin.drain(_player.tin.max_tin)
	_check("ruh kutunu koparabiliyor", uzut.can_be_ripped())
	uzut.rip_kut(1.0)
	_check("kut koparılınca dağılıyor ve Tin veriyor", uzut.is_dead() and _player.tin.current >= 19.0)
	# Büyü dağıtır
	var other: Node2D = _spawn(Vector2(30, -10))
	await _frames(2)
	_player.tin.gain(100.0)
	load("res://data/spells/davul.tres").cast(_player)
	await _frames(2)
	_check("büyü değince dağılıyor", other.is_dead())
	await _frames(60)
	_check("ağırlık geçiyor", not _player.is_slowed())
	_level.queue_free()
	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _spawn(offset: Vector2) -> Node2D:
	var enemy: Node2D = load(UZUT).instantiate()
	enemy.position = _player.position + offset
	_level.add_child(enemy)
	return enemy


func _until(condition: Callable, limit: int) -> void:
	for i in limit:
		if condition.call():
			return
		await physics_frame


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, passed: bool) -> void:
	print("%s  %s" % ["OK  " if passed else "HATA", label])
	_failures += int(not passed)
