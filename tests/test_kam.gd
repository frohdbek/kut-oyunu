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
	await _test_waits()
	await _test_wheel()
	await _test_other_spells()
	await _test_tokmak()
	await _close()
	await _test_gated()
	await _test_pickup()
	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _test_unlearned() -> void:
	_check("başta büyü yok", _player.spell == null and _game.spell_slots == ["", "", ""])
	_player.spell_waits.clear()
	await _tap(KEY_C)
	await _frames(4)
	_check("öğrenilmemiş büyü yapılmıyor", _player.state_machine.current.name != &"Cast")
	_check("büyü yokken yuvalar görünmüyor", not _level.hud.spell_slots.visible)
	load("res://data/spells/alazlama.tres").grant(_player)
	_check("davulsuz öğrenilen büyü yuvaları açmıyor", _player.owned_spells().size() == 1 and _player.spell == null and not _level.hud.spell_slots.visible)
	var locked := [0]
	_player.spell_locked.connect(func() -> void: locked[0] += 1)
	_player.spell_waits.clear()
	await _tap(KEY_C)
	await _frames(4)
	_check("davulsuz büyü yapılmıyor, nedeni söyleniyor", locked[0] == 1 and _player.state_machine.current.name != &"Cast")
	_game.flags.erase("kam:alazlama")
	_player.take_spell(load("res://data/spells/alazlama.tres"))


func _test_cast() -> void:
	load(DAVUL).grant(_player)
	_check("öğrenilen büyü kendiliğinden yuvaya girmiyor", _game.spell_slots == ["", "", ""])
	_player.put_spell(load(DAVUL))
	_check("Heybe'den yuvaya konuyor", _game.spell_slots[0] == "davul" and _player.spell.id == "davul")
	_check("davul bulununca yuvalar vuruş vuruş beliriyor", _level.hud.spell_slots.visible and _level.hud.spell_slots.is_revealing())
	await _frames(100)
	_check("açılış bitiyor, bedel görünüyor", not _level.hud.spell_slots.is_revealing() and _level.hud.spell_slots.cost_text() == "12")
	var near: Node2D = _spawn(GOLGE, 50.0)
	var far: Node2D = _spawn(GOLGE, 300.0)
	await _frames(4)
	_player.tin.reset()
	var before: float = _player.tin.current
	_player.spell_waits.clear()
	await _tap(KEY_C)
	await _frames(2)
	_check("C ile büyüye başlanıyor", _player.state_machine.current.name == &"Cast")
	await _until(func() -> bool: return _player.state_machine.current.name != &"Cast", 90)
	_check("Davul Tin harcıyor (%.0f → %.0f)" % [before, _player.tin.current], _player.tin.current <= before - 8.0)
	_check("yakındaki düşmanın duruşu kırılıyor", near.state_machine.current.name in [&"Hurt", &"Stunned"]
			or near.velocity.x != 0.0)
	_check("uzaktaki düşmana dokunmuyor", far.health.current == far.health.max_health)
	near.queue_free()
	far.queue_free()
	var shield: Node2D = _spawn(KALKANLI, 40.0)
	shield.facing = -1
	await _frames(4)
	_player.tin.reset()
	_player.spell_waits.clear()
	_key(KEY_C, true)
	await _until(func() -> bool: return shield.state_machine.current.name == &"Stunned", 90)
	_key(KEY_C, false)
	_check("Davulun ikinci vuruşu kalkanı düşürüyor", shield.state_machine.current.name == &"Stunned")
	shield.queue_free()
	await _until(func() -> bool: return _player.state_machine.current.name == &"Idle", 90)


func _test_refused() -> void:
	_player.tin.drain(1000.0)
	_player.spell_waits.clear()
	await _tap(KEY_C)
	await _frames(2)
	_check("Tin yetmezse büyü başlamıyor", _player.state_machine.current.name != &"Cast")


func _test_interrupted() -> void:
	_player.tin.reset()
	await _frames(2)
	_player.spell_waits.clear()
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
	_check("Heybe'den büyü çıkarılıyor", _game.spell_slots == ["", "", ""] and _player.spell == null)
	heybe.use_selected()
	_check("Heybe'den büyü takılıyor", _game.spell_slots[0] == "davul")
	heybe.close()
	await _frames(2)
	# Öbür yuva boşken V yuvayı değiştirmez, büyü yine bulunur.
	await _tap(KEY_V)
	_check("öbür yuva boşken V büyüyü kaybettirmiyor", _player.spell != null)
	_save.save_game()
	_game.spell_slots.assign(["", "", ""])
	_save.load_game()
	_check("büyü yuvaları kayda geçiyor", _game.spell_slots[0] == "davul")
	_game.from_dict({"kut": 0})
	_check("eski kayıtta büyü yuvası boş", _game.spell_slots == ["", "", ""])


## Bekleme: büyü bitince başlar, bitene kadar yeniden yapılmaz, dinlenince sıfırlanır.
func _test_waits() -> void:
	_equip("davul")
	_player.restore()
	_player.tin.reset()
	await _frames(30)
	await _tap(KEY_C)
	await _frames(70)
	var left: float = _player.spell_waits.get("davul", 0.0)
	_check("büyüden sonra bekleme başlıyor (%.1f sn)" % left, left > 2.0)
	var tin: float = _player.tin.current
	await _tap(KEY_C)
	await _frames(6)
	_check("beklerken yapılmıyor, Tin gitmiyor", _player.state_machine.current.name != &"Cast" and _player.tin.current >= tin)
	await _frames(ceili(left * 60.0))
	_check("süre dolunca bekleme bitiyor", _player.spell_waits.is_empty())
	_player.spell_waits["davul"] = 3.0
	_player.restore()
	_check("dinlenince bekleme siliniyor", _player.spell_waits.is_empty())


## V kısa basış yuvalar arasında döner; basılı tutunca çember açılır, dünya yavaşlar, yönle seçilir.
func _test_wheel() -> void:
	_game.from_dict({"flags": ["kam:davul", "kam:alazlama", "kam:kut_cekme"], "spell_slots": ["davul", "alazlama"], "active_spell": 1})
	_check("iki yuvalı eski kayıt yükleniyor", _game.spell_slots == ["davul", "alazlama", ""] and _player.spell.id == "alazlama")
	_player.spells_changed.emit()
	_game.spell_slots[2] = "kut_cekme"
	for id: String in ["kut_cekme", "davul", "alazlama"]:
		await _tap(KEY_V)
		_check("V sıradakine geçiyor: " + id, _player.spell.id == id)
	var wheel: Control = _level.hud.spell_wheel
	var feel: Node = root.get_node("GameFeel")
	_game.set_flag("kam:aba_toz")
	_key(KEY_V, true)
	await _frames(20)
	_check("basılı V çemberi açıyor", wheel.visible and _player.input_locked and feel.slow_hold < 0.5)
	var index := 0
	for i in _player.spells.size():
		index = i if _player.spells[i].id == "aba_toz" else index
	wheel._point(wheel.direction(index))
	_check("yön öğrenilmiş büyüyü seçiyor", wheel.picked.id == "aba_toz")
	for i in _player.spells.size():
		if _player.spells[i].id == "bori_cagrisi":
			wheel._point(wheel.direction(i))
	_check("öğrenilmemiş büyü seçilmiyor", wheel.picked.id != "bori_cagrisi")
	wheel._point(wheel.direction(index))
	_key(KEY_V, false)
	await _frames(6)
	_check("bırakınca seçili yuvaya giriyor", not wheel.visible and _game.spell_slots == ["davul", "aba_toz", "kut_cekme"] and _player.spell.id == "aba_toz")
	_check("dünya hızına dönüyor", feel.slow_hold == 1.0 and not _player.input_locked)
	_game.from_dict({"flags": ["kam:alazlama"], "spell_slots": ["alazlama", ""]})
	_check("davulsuz eski kayıt büyüsünü yitirmiyor", _game.knows_drum())
	_game.from_dict(JSON.parse_string(JSON.stringify(_game.to_dict())))
	_check("bu hak kayda geçiyor", _game.knows_drum())
	_game.from_dict({"flags": ["kam:davul"], "spell_slots": ["davul"]})
	_player.spells_changed.emit()


## Büyüyü doğrudan yapar (girdi ve animasyon beklemeden) ve sonucunu döndürür.
func _cast(path: String) -> bool:
	return load(path).cast(_player)


func _equip(id: String) -> void:
	_game.spell_slots.assign(_game.spell_slots.map(func(_old: String) -> String: return ""))
	_game.spell_slots[0] = id
	_game.active_spell = 0
	_game.set_flag("kam:" + id)
	_player.tin.reset()


func _idle() -> void:
	await _until(func() -> bool: return _player.state_machine.current.name == &"Idle", 240)


func _effect(type: String) -> Node2D:
	for child in _level.get_children():
		if child.get_script() != null and child.get_script().get_global_name() == type and not child.is_fading:
			return child
	return null


## Her büyünün kendi hareketi, sesi ve etkisi vardır.
func _test_distinct() -> void:
	var sounds := {}
	for item: Resource in _player.spells:
		_check("%s: kendi hareketi bütün sayfalarda" % item.display_name, _player.weapons.all(func(w: Resource) -> bool:
			return w.frames.has_animation("Cast_" + item.id)) and _player.armors.slice(1).all(func(a: Resource) -> bool:
			return a.sheets.values().all(func(f: String) -> bool: return load(f).has_animation("Cast_" + item.id))))
		sounds[item.sounds[0]] = true
	_check("altı büyünün altı ayrı sesi var", sounds.size() == _player.spells.size() and sounds.size() == 6)


## C basılı tutulunca üç vuruş: sarsar, kalkan düşürür, yere serer.
func _test_drum_hold() -> void:
	await _idle()
	_equip("davul")
	var foe: Node2D = _spawn(GOLGE, 46.0)
	foe.health.max_health = 400.0
	foe.health.reset()
	await _frames(4)
	var fell := [false]
	foe.state_machine.state_changed.connect(func(state: StringName) -> void: fell[0] = fell[0] or state == &"Fallen")
	var before: float = _player.tin.current
	_player.spell_waits.clear()
	_key(KEY_C, true)
	await _frames(10)
	_check("davulun kendi hareketi oynuyor", _player.visual.sprite.animation == &"Cast_davul")
	await _frames(26)
	_check("ilk vuruş yere sermiyor", not fell[0])
	await _until(func() -> bool: return _player.state_machine.current.name != &"Cast", 150)
	_key(KEY_C, false)
	_check("üçüncü vuruş yere seriyor", fell[0])
	_check("üç vuruş 36 Tin (%.0f)" % (before - _player.tin.current), before - _player.tin.current > 15.0 and before - _player.tin.current <= 36.5)
	foe.queue_free()
	_player.tin.reset()
	before = _player.tin.current
	await _idle()
	_player.spell_waits.clear()
	await _tap(KEY_C)
	await _until(func() -> bool: return _player.state_machine.current.name != &"Cast", 150)
	_check("kısa basış tek vuruş", before - _player.tin.current <= 12.5)


func _test_other_spells() -> void:
	_test_distinct()
	await _test_drum_hold()
	await _idle()
	_player.facing = 1
	# Alazlama: çember yanar, ruhani yaratık giremez
	var golge: Node2D = _spawn(GOLGE, 40.0)
	var klon: Node2D = _spawn("res://scenes/bosses/albasti/golge_klon.tscn", -40.0)
	await _frames(4)
	var golge_hp: float = golge.health.current
	_cast("res://data/spells/alazlama.tres")
	await _frames(2)
	_check("Alazlama yakındakini yakıyor", golge.health.current < golge_hp)
	_check("Alazlama gölge klonunu dağıtıyor", klon.is_dead() or not is_instance_valid(klon))
	golge.queue_free()
	var ring: Node2D = _effect("FireRing")
	_check("ateş çemberi yanıyor", ring != null and ring.get_child_count() > 12)
	var crosser: Node2D = _spawn(GOLGE, 72.0)
	crosser.set_physics_process(false)
	await _frames(12)
	_check("çemberin üstündeki yanıyor", crosser.health.current < crosser.health.max_health)
	crosser.queue_free()
	var uzut: Node2D = _spawn("res://scenes/enemies/ocak_iyesi/ocak_iyesi.tscn", 88.0)
	uzut.health.max_health = 900.0
	uzut.health.reset()
	var nearest := 999.0
	for i in 60:
		uzut.velocity.x = 0.0
		uzut.move_and_collide(Vector2(-2.0, 0))
		await physics_frame
		nearest = minf(nearest, absf(uzut.global_position.x - ring.global_position.x))
	_check("ruhani yaratık çembere giremiyor (%.0f px)" % nearest, nearest > 50.0)
	uzut.queue_free()
	await _until(func() -> bool: return _effect("FireRing") == null, 240)
	_check("çember sönüyor", _effect("FireRing") == null)
	await _test_bear()
	await _test_draw()
	await _test_wind()
	await _test_wolf()


func _blow(damage: float, direction: int) -> void:
	var hit := HitInfo.new()
	hit.attack = load(BLADE)
	hit.damage = damage
	hit.direction = direction
	_player.hurtbox.receive(hit)


## Aba Töz: üç darbe taşır, her birinde ayı karşılık verir.
func _test_bear() -> void:
	await _idle()
	_player.restore()
	_cast("res://data/spells/aba_toz.tres")
	var foe: Node2D = _spawn(GOLGE, 40.0)
	foe.health.max_health = 400.0
	foe.health.reset()
	foe.set_physics_process(false)
	await _frames(3)
	_check("ayı alp'in ardında dikiliyor", _effect("BearGuard") != null)
	for i in 3:
		var before: float = _player.health.current
		var foe_before: float = foe.health.current
		_blow(20.0, -1)
		_check("%d. darbe yarıya iniyor" % (i + 1), is_equal_approx(before - _player.health.current, 10.0))
		_check("ayının pençesi vurana iniyor", foe.health.current < foe_before)
		_check("alp sendelenmiyor", _player.state_machine.current.name != &"Hurt")
		await _frames(60)
	_check("üç darbeden sonra ayı gidiyor", not _player.boons.is_guarded() and _effect("BearGuard") == null)
	_blow(5.0, -1)
	await _frames(2)
	_check("koruma bitince alp yine sendeler", _player.state_machine.current.name == &"Hurt")
	foe.queue_free()
	await _idle()


## Kut Çekme: basılı tutulunca can akar, yürüyünce kopar.
func _test_draw() -> void:
	_player.restore()
	_player.health.take_damage(60.0)
	_check("kaynak yokken Kut Çekme boşa gitmiyor", not _cast("res://data/spells/kut_cekme.tres"))
	_equip("kut_cekme")
	var foe: Node2D = _spawn(GOLGE, 40.0)
	foe.health.max_health = 400.0
	foe.health.reset()
	await _frames(2)
	foe.rip_kut(5.0)
	var before: float = _player.health.current
	_player.spell_waits.clear()
	_key(KEY_C, true)
	await _frames(60)
	_check("iplik var, can akıyor", _effect("KutThreads") != null and _player.health.current > before + 8.0)
	await _until(func() -> bool: return _player.state_machine.current.name != &"Cast", 200)
	_key(KEY_C, false)
	var gained: float = _player.health.current - before
	_check("bütün çekiş ~45 can (%.0f)" % gained, gained > 36.0 and gained < 52.0)
	await _frames(3)
	_check("bitirici vuruş harcanıyor", not foe.is_ripped)
	foe.rip_kut(5.0)
	_player.health.take_damage(_player.health.current - 30.0)
	_equip("kut_cekme")
	await _idle()
	_player.spell_waits.clear()
	_key(KEY_C, true)
	await _frames(45)
	_key(KEY_D, true)
	await _frames(4)
	_check("yürüyünce iplik kopuyor", _player.state_machine.current.name != &"Cast")
	_key(KEY_D, false)
	_key(KEY_C, false)
	foe.queue_free()
	await _idle()


## Yel Soluğu: öndekini taşır, arkadakine dokunmaz, oku geri çevirir.
func _test_wind() -> void:
	_player.facing = 1
	var ahead: Node2D = _spawn(GOLGE, 50.0)
	var behind: Node2D = _spawn(GOLGE, -50.0)
	behind.set_physics_process(false)
	ahead.health.max_health = 400.0
	ahead.health.reset()
	var arrow: Node2D = load("res://scenes/objects/arrow.tscn").instantiate()
	_level.add_child(arrow)
	arrow.global_position = _player.global_position + Vector2(110, -20)
	arrow.launch(load("res://data/attacks/abasi_okcu_arrow.tres"), Vector2.LEFT)
	await _frames(2)
	var from: float = ahead.global_position.x
	_cast("res://data/spells/yel_solugu.tres")
	var turned := false
	for i in 50:
		await physics_frame
		turned = turned or (is_instance_valid(arrow) and arrow._velocity.x > 0.0)
	_check("hortum öndekini taşıyor (%.0f px)" % (ahead.global_position.x - from), ahead.global_position.x - from > 70.0)
	_check("arkadakine dokunmuyor", behind.health.current == behind.health.max_health)
	_check("ok geri dönüyor", turned)
	await _until(func() -> bool: return _effect("Whirlwind") == null, 120)
	_check("hortum menzilinin sonunda diniyor", _effect("Whirlwind") == null)
	ahead.queue_free()
	behind.queue_free()


## Böri Çağrısı: kurt üç kez atılır, sonuncusu serer.
func _test_wolf() -> void:
	var foe: Node2D = _spawn(GOLGE, 110.0)
	foe.health.max_health = 900.0
	foe.health.reset()
	var fell := [false]
	foe.state_machine.state_changed.connect(func(state: StringName) -> void: fell[0] = fell[0] or state == &"Fallen")
	_cast("res://data/spells/bori_cagrisi.tres")
	var wolf: Node2D = _effect("WolfShadow")
	await _until(func() -> bool: return not is_instance_valid(wolf) or wolf.bites == 1, 200)
	_check("kurt ilk ısırıkta sermiyor", is_instance_valid(wolf) and wolf.bites == 1 and not fell[0])
	await _until(func() -> bool: return not is_instance_valid(wolf) or wolf.bites == 3, 300)
	_check("üçüncü atılışta seriyor", fell[0])
	await _until(func() -> bool: return not is_instance_valid(wolf), 120)
	_check("kurt dağılıyor", not is_instance_valid(wolf))
	foe.queue_free()


## Geyik Boynuzu Tokmak büyülerin bedelini %25 düşürür; HUD indirimli bedeli gösterir.
func _test_tokmak() -> void:
	var davul: Resource = load(DAVUL)
	davul.grant(_player)
	_equip("davul")
	var full: float = _player.spell_cost(davul)
	load("res://data/talismans/geyik_tokmak.tres").grant(_player)
	_player.put_on(load("res://data/talismans/geyik_tokmak.tres"))
	_check("Tokmak büyü bedelini düşürüyor (%.0f → %.0f)" % [full, _player.spell_cost(davul)], is_equal_approx(_player.spell_cost(davul), full * 0.75))
	_check("HUD indirimli bedeli gösteriyor (%s)" % _level.hud.spell_slots.cost_text(), _level.hud.spell_slots.cost_text() == str(roundi(full * 0.75)))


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
	_check("davul alınınca öğreniliyor", _game.has_flag("kam:davul") and not _game.spell_slots.has("davul"))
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
