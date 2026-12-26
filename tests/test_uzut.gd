extends SceneTree
## Üzüt testi: bedene süzülür, değince Tin emer ve alp'i ağırlaştırır; kılıç içinden geçer;
## ruh kutunu koparınca dağılır ve Tin verir; büyü değince dağılır; ruh çıkınca açıkça görünür.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_uzut.gd

const OBA := "res://scenes/levels/oba/yagmalanmis_oba.tscn"
const SIGITCI := "res://scenes/enemies/sigitci/sigitci.tscn"
const KORMOS := "res://scenes/enemies/kormos/kormos.tscn"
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
	_check("Oba tünelinde ve gizli kurganda üzüt var", _level.has_node("Uzut1")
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
	_check("kut koparılınca dağılmıyor, ete bürünüyor ve Tin veriyor", not uzut.is_dead() and uzut.is_solid() and _player.tin.current >= 19.0)
	_check("ete bürünmüşken yeniden koparılamıyor, can barı görünüyor", not uzut.can_be_ripped() and uzut.health_bar.visible)
	var hits := 0
	while not uzut.is_dead() and hits < 9:
		var cut := HitInfo.new()
		cut.attack = load("res://data/attacks/sword_light_1.tres")
		cut.damage = 20.0
		cut.direction = 1
		uzut.hurtbox.receive(cut)
		hits += 1
	_check("kılıç dağıtıyor, tek vuruş yetmiyor (%d)" % hits, uzut.is_dead() and hits in [2, 3])
	# Büyü dağıtır
	var other: Node2D = _spawn(Vector2(30, -10))
	await _frames(2)
	_player.tin.gain(100.0)
	load("res://data/spells/davul.tres").cast(_player)
	await _frames(2)
	_check("büyü değince ete bürünüyor, ölmüyor", other.is_solid() and not other.is_dead() and other.health.current < other.health.max_health)
	await _until(func() -> bool: return not other.is_solid(), 200)
	_check("süre dolunca yine hayalet", not other.is_solid() and other.can_be_ripped())
	other.die()
	await _frames(60)
	_check("ağırlık geçiyor", not _player.is_slowed())
	await _test_sigitci()
	await _test_kormos()
	_level.queue_free()
	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


## OT-54: Sıgıtçı yerinde ağlar; ağıdı yaralar ve ağırlaştırır, kılıç hazırlıkta keser, ruh dağıtır.
func _test_sigitci() -> void:
	_player.restore()
	var ghost: Node2D = _spawn(Vector2(80, 0), SIGITCI)
	var at: Vector2 = ghost.global_position
	await _until(func() -> bool: return ghost.hitbox.phase == 1, 200)
	_check("sıgıtçı ağıda hazırlanıyor", ghost.hitbox.phase == 1)
	var hit := HitInfo.new()
	hit.attack = load(BLADE)
	hit.damage = 50.0
	ghost.hurtbox.receive(hit)
	_check("kılıç ağıdı kesiyor ama yaralamıyor", ghost.hitbox.phase == 0 and not ghost.is_dead())
	ghost._cooldown_left = 0.0
	var health: float = _player.health.current
	await _until(func() -> bool: return _player.health.current < health, 240)
	_check("ağıt yaralıyor, ağırlaştırıyor (%.1f)" % (health - _player.health.current), _player.health.current < health
			and _player.health.current > health - 12.0 and _player.is_slowed())
	_check("sıgıtçı yerinden kıpırdamıyor", ghost.global_position == at)
	ghost.rip_kut(1.0)
	_check("ruh koparınca susup ete bürünüyor", ghost.is_solid() and not ghost.is_dead())
	ghost.hurtbox.receive(hit)
	ghost.hurtbox.receive(hit)
	_check("sonra kılıç dağıtıyor", ghost.is_dead())
	await _frames(60)


## Körmös dolanır, sonra dalar: yalnızca dalarken kılıç işler.
func _test_kormos() -> void:
	_player.restore()
	var ghost: Node2D = _spawn(Vector2(110, -30), KORMOS)
	await _frames(20)
	var hit := HitInfo.new()
	hit.attack = load(BLADE)
	hit.damage = 50.0
	_check("dolanan körmösün içinden kılıç geçiyor", ghost.hurtbox.receive(hit) == 0 and not ghost.is_dead())
	var health: float = _player.health.current
	await _until(func() -> bool: return _player.health.current < health, 500)
	_check("körmös dalıp yaralıyor", _player.health.current < health)
	await _until(func() -> bool: return ghost.hitbox.phase == 0, 200)
	await _until(func() -> bool: return ghost.is_solid(), 500)
	ghost.hurtbox.receive(hit)
	_check("dalarken kılıç yaralıyor, tek vuruşta ölmüyor", not ghost.is_dead() and ghost.health.current < ghost.health.max_health)
	ghost.health.reset()
	ghost.hitbox.cancel()
	ghost.global_position = _player.global_position + Vector2(60, -44)
	ghost.rip_kut(1.0)
	await _frames(40)
	_check("ete bürününce yere çöküyor", absf(ghost.global_position.y - _player.global_position.y) < 3.0)
	ghost.hurtbox.receive(hit)
	_check("kutu koparılmışken kılıç dağıtıyor", ghost.is_dead())


func _spawn(offset: Vector2, path := UZUT) -> Node2D:
	var enemy: Node2D = load(path).instantiate()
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
