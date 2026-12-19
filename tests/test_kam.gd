extends SceneTree
## Kam yetenekleri testi: büyü öğrenilmeden yapılmaz; Davul öğrenilince yuvaya takılır, C ile yapılır,
## Tin harcar, çevredeki düşmanın duruşunu kırar ve kalkanını düşürür, uzaktakine dokunmaz; Tin yetmezse
## başlamaz; vurulan alp'in büyüsü boşa gider; Heybe'nin Kam sekmesi, V ile yuva değişimi ve kayıt.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_kam.gd

const OBA := "res://scenes/levels/oba/yagmalanmis_oba.tscn"
const KURGAN := "res://scenes/levels/yazi/kurgan_yazisi.tscn"
const DAVUL := "res://data/spells/davul.tres"
const GOLGE := "res://scenes/enemies/kara_golge/kara_golge.tscn"
const KALKANLI := "res://scenes/enemies/kalkanli_golge/kalkanli_golge.tscn"
const BLADE := "res://data/attacks/kara_golge_1.tres"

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
	await _open(OBA)
	await _test_unlearned()
	await _test_cast()
	await _test_refused()
	await _test_interrupted()
	await _test_heybe()
	await _test_other_spells()
	await _test_tokmak()
	await _close()
	await _test_gated()
	await _test_pickup()
	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _test_unlearned() -> void:
	_check("başta büyü yok", _player.spell == null and _game.spell_slots == ["", ""])
	await _tap(KEY_C)
	await _frames(4)
	_check("öğrenilmemiş büyü yapılmıyor", _player.state_machine.current.name != &"Cast")
	_check("HUD büyü yokken adını göstermiyor", not _level.hud.spell_label.visible)


func _test_cast() -> void:
	load(DAVUL).grant(_player)
	_check("Davul öğrenilince boş yuvaya takılıyor", _game.spell_slots[0] == "davul" and _player.spell.id == "davul")
	_check("HUD büyünün adını ve bedelini gösteriyor", _level.hud.spell_label.visible
			and _level.hud.spell_label.text.contains("Davul"))
	var near: Node2D = _spawn(GOLGE, 50.0)
	var far: Node2D = _spawn(GOLGE, 300.0)
	await _frames(4)
	_player.tin.reset()
	var before: float = _player.tin.current
	await _tap(KEY_C)
	await _frames(2)
	_check("C ile büyüye başlanıyor", _player.state_machine.current.name == &"Cast")
	await _until(func() -> bool: return _player.state_machine.current.name != &"Cast", 90)
	_check("Davul Tin harcıyor (%.0f → %.0f)" % [before, _player.tin.current], _player.tin.current <= before - 25.0)
	_check("yakındaki düşmanın duruşu kırılıyor", near.state_machine.current.name in [&"Hurt", &"Stunned"]
			or near.velocity.x != 0.0)
	_check("uzaktaki düşmana dokunmuyor", far.health.current == far.health.max_health)
	near.queue_free()
	far.queue_free()
	var shield: Node2D = _spawn(KALKANLI, 40.0)
	shield.facing = -1
	await _frames(4)
	_player.tin.reset()
	await _tap(KEY_C)
	await _until(func() -> bool: return shield.state_machine.current.name == &"Stunned", 60)
	_check("Davul kalkanlının kalkanını düşürüyor", shield.state_machine.current.name == &"Stunned")
	shield.queue_free()
	await _until(func() -> bool: return _player.state_machine.current.name == &"Idle", 90)


func _test_refused() -> void:
	_player.tin.drain(1000.0)
	await _tap(KEY_C)
	await _frames(2)
	_check("Tin yetmezse büyü başlamıyor", _player.state_machine.current.name != &"Cast")


func _test_interrupted() -> void:
	_player.tin.reset()
	await _frames(2)
	await _tap(KEY_C)
	await _frames(4)
	var hit := HitInfo.new()
	hit.attack = load(BLADE)
	hit.damage = 10.0
	hit.direction = 1
	_player.hurtbox.receive(hit)
	await _frames(40)
	_check("vurulan alp'in büyüsü boşa gidiyor, Tin gitmiyor", _player.tin.current >= _player.tin.max_tin - 1.0)
	await _until(func() -> bool: return _player.state_machine.current.name == &"Idle", 180)


func _test_heybe() -> void:
	var heybe: Node = _level.heybe
	heybe.open()
	heybe.show_tab(4)
	_check("Kam sekmesinde Davul var", heybe.items.size() == 1 and heybe.items[0].id == "davul"
			and heybe._mark(heybe.items[0]) == "I")
	heybe.use_selected()
	_check("Heybe'den büyü çıkarılıyor", _game.spell_slots == ["", ""] and _player.spell == null)
	heybe.use_selected()
	_check("Heybe'den büyü takılıyor", _game.spell_slots[0] == "davul")
	heybe.close()
	await _frames(2)
	# Öbür yuva boşken V yuvayı değiştirmez, büyü yine bulunur.
	await _tap(KEY_V)
	_check("öbür yuva boşken V büyüyü kaybettirmiyor", _player.spell != null)
	_save.save_game()
	_game.spell_slots.assign(["", ""])
	_save.load_game()
	_check("büyü yuvaları kayda geçiyor", _game.spell_slots[0] == "davul")
	_game.from_dict({"kut": 0})
	_check("eski kayıtta büyü yuvası boş", _game.spell_slots == ["", ""])


## Büyüyü doğrudan yapar (girdi ve animasyon beklemeden) ve sonucunu döndürür.
func _cast(path: String) -> bool:
	return load(path).cast(_player)


func _test_other_spells() -> void:
	_player.facing = 1
	# Alazlama ruhani yaratığı çok yakar
	var golge: Node2D = _spawn(GOLGE, 40.0)
	var klon: Node2D = _spawn("res://scenes/bosses/albasti/golge_klon.tscn", -40.0)
	await _frames(4)
	var golge_hp: float = golge.health.current
	_cast("res://data/spells/alazlama.tres")
	await _frames(2)
	var golge_lost: float = golge_hp - golge.health.current
	_check("Alazlama yakındakini yakıyor (%.1f)" % golge_lost, golge_lost > 0.0)
	_check("Alazlama gölge klonunu dağıtıyor", klon.is_dead() or not is_instance_valid(klon))
	golge.queue_free()
	# Aba Töz: hasar azalır, sendelenmez
	await _until(func() -> bool: return _player.state_machine.current.name == &"Idle", 120)
	_player.restore()
	_cast("res://data/spells/aba_toz.tres")
	var before: float = _player.health.current
	var hit := HitInfo.new()
	hit.attack = load(BLADE)
	hit.damage = 20.0
	hit.direction = 1
	_player.hurtbox.receive(hit)
	await _frames(2)
	_check("Aba Töz hasarı azaltıyor (%.1f)" % (before - _player.health.current), is_equal_approx(before - _player.health.current, 12.0))
	_check("Aba Töz sürerken alp sendelenmiyor", _player.state_machine.current.name != &"Hurt")
	await _frames(320)
	_check("Aba Töz süresi bitiyor", not _player.boons.is_guarded())
	# Kut Çekme
	_player.restore()
	_player.health.take_damage(60.0)
	_check("kutu koparılmış düşman yokken Kut Çekme boşa gitmiyor", not _cast("res://data/spells/kut_cekme.tres"))
	var ripped: Node2D = _spawn(GOLGE, 40.0)
	await _frames(4)
	ripped.rip_kut(3.0)
	before = _player.health.current
	_check("Kut Çekme kutu koparılmış düşmandan can çekiyor", _cast("res://data/spells/kut_cekme.tres")
			and _player.health.current >= before + 39.0 and not ripped.is_ripped)
	ripped.queue_free()
	# Yel Soluğu: öndekini savurur, arkadakine dokunmaz, oku siler
	var ahead: Node2D = _spawn(GOLGE, 50.0)
	var behind: Node2D = _spawn(GOLGE, -50.0)
	var arrow: Node2D = load("res://scenes/objects/arrow.tscn").instantiate()
	_level.add_child(arrow)
	arrow.global_position = _player.global_position + Vector2(90, -20)
	arrow.launch(load("res://data/attacks/abasi_okcu_arrow.tres"), Vector2.LEFT)
	await _frames(4)
	_cast("res://data/spells/yel_solugu.tres")
	await _frames(3)
	_check("Yel Soluğu öndekini savuruyor", absf(ahead.velocity.x) > 100.0 or ahead.state_machine.current.name == &"Hurt")
	_check("Yel Soluğu arkadakine dokunmuyor", behind.health.current == behind.health.max_health)
	if true:
		_check("Yel Soluğu oku savuruyor", not is_instance_valid(arrow) or arrow.is_queued_for_deletion())
	ahead.queue_free()
	behind.queue_free()


## Geyik Boynuzu Tokmak büyülerin bedelini %25 düşürür; HUD indirimli bedeli gösterir.
func _test_tokmak() -> void:
	var davul: Resource = load(DAVUL)
	davul.grant(_player)
	var full: float = _player.spell_cost(davul)
	load("res://data/talismans/geyik_tokmak.tres").grant(_player)
	_check("Tokmak büyü bedelini düşürüyor (%.0f → %.0f)" % [full, _player.spell_cost(davul)], is_equal_approx(_player.spell_cost(davul), full * 0.75))
	_check("HUD indirimli bedeli gösteriyor (%s)" % _level.hud.spell_label.text, _level.hud.spell_label.text.ends_with(str(roundi(full * 0.75))))


## Boss yenilmeden Alazlama ata odasında görünmez, yenilince belirir.
func _test_gated() -> void:
	await _open(OBA)
	var pickup: Node2D = _level.get_node("Alazlama")
	_check("Albastı yenilmeden Alazlama görünmüyor", not pickup.visible)
	_game.set_flag("res://scenes/levels/oba/yagmalanmis_oba.tscn:sari_albasti")
	_check("Albastı yenilince Alazlama beliriyor", pickup.visible)
	await _close()


func _test_pickup() -> void:
	_game.from_dict({})
	await _open(KURGAN)
	var pickup: Node2D = _level.get_node("Davul")
	_check("Davul Kurgan Yazısı'ndaki kam mezarında", pickup != null and _level.has_node("KamMezariLore"))
	_player.respawn(pickup.global_position)
	await _frames(6)
	_check("davul alınınca öğreniliyor", _game.has_flag("kam:davul") and _game.spell_slots.has("davul"))
	await _close()


func _spawn(path: String, offset: float) -> Node2D:
	var enemy: Node2D = load(path).instantiate()
	_level.add_child(enemy)
	enemy.global_position = _player.global_position + Vector2(offset, 0)
	return enemy


func _open(path: String) -> void:
	_level = load(path).instantiate()
	root.add_child(_level)
	await _frames(10)
	_player = _level.player


func _close() -> void:
	_level.queue_free()
	await _frames(2)


func _until(condition: Callable, limit: int) -> void:
	for i in limit:
		if condition.call():
			return
		await physics_frame


func _tap(code: Key) -> void:
	_key(code, true)
	await _frames(2)
	_key(code, false)
	await _frames(2)


func _key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, passed: bool) -> void:
	print("%s  %s" % ["OK  " if passed else "HATA", label])
	_failures += int(not passed)
