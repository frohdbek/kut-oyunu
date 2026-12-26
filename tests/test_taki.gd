extends SceneTree
## Takı testi: iki yuva, Heybe'den takıp çıkarma, Peri Yüzüğü (silaha koruma, ruh çıkamaz),
## kutas (kritik, öldürünce Tin), muska (ruhsuz beden), yerdeki takılar ve kayıt.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_taki.gd

const LEVEL := "res://scenes/levels/oba/yagmalanmis_oba.tscn"
const BLADE := "res://data/attacks/kara_golge_1.tres"
const CRUSH := "res://data/attacks/tepegoz_grab.tres"
const CLAW := "res://data/attacks/albasti_claw_1.tres"

var _failures := 0
var _save: Node
var _game: Node
var _level: Node2D
var _player: CharacterBody2D
var _refused := 0


func _initialize() -> void:
	_run()


func _run() -> void:
	_game = root.get_node("GameManager")
	_save = root.get_node("SaveManager")
	_save.save_path = "user://test_save.json"
	_save.delete_save()
	_save.load_game()
	await _open_level()
	_check("başta takı yok, iki yuva boş", _player.owned_talismans().is_empty()
			and _game.talisman_slots == ["", ""])
	await _test_ring()
	await _test_kutas()
	await _test_muska()
	await _test_full_slots()
	await _test_save()
	await _test_spirit_talismans()
	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _test_ring() -> void:
	_game.set_flag("taki:peri_yuzugu")
	var heybe: Node = _level.heybe
	heybe.open()
	heybe.show_tab(2)
	_check("Peri Yüzüğü Takılar sekmesinde", heybe.items.size() == 1 and heybe.items[0].id == "peri_yuzugu")
	var blade_bare := await _hit(load(BLADE), false)
	var crush_bare := await _hit(load(CRUSH), false)
	heybe.use_selected()
	_check("Enter ile birinci yuvaya takılıyor", _game.talisman_slots == ["peri_yuzugu", ""]
			and heybe._mark(heybe.items[0]) == "I")
	_check("Heybe yüzüğün bedelini yazıyor", heybe.stats_label.text.contains("Ruh çıkamaz"))
	heybe.close()
	var blade_ring := await _hit(load(BLADE), false)
	var crush_ring := await _hit(load(CRUSH), false)
	_check("yüzük silah vuruşunu azaltıyor (%.1f → %.1f)" % [blade_bare, blade_ring],
			is_equal_approx(blade_ring, blade_bare * 0.75))
	_check("yüzük ezen vuruşu azaltmıyor (%.1f → %.1f)" % [crush_bare, crush_ring], is_equal_approx(crush_ring, crush_bare))
	_player.restore()
	await _frames(30)
	await _tap(KEY_Q)
	await _frames(20)
	_check("yüzük takılıyken ruh bedenden çıkamıyor", _refused == 1 and _player.state_machine.current.name != &"Spirit"
			and _level.hud.subtitle_label.text.contains("Peri Yüzüğü"))
	heybe.open()
	heybe.show_tab(2)
	heybe.use_selected()
	heybe.close()
	_check("Enter ile çıkarılıyor", _game.talisman_slots == ["", ""])
	await _frames(10)
	await _tap(KEY_Q)
	await _until(func() -> bool: return _player.state_machine.current.name == &"Spirit", 30)
	_check("yüzük çıkınca ruh yine ayrılıyor", _player.state_machine.current.name == &"Spirit")
	await _tap(KEY_Q)
	await _until(func() -> bool: return _player.state_machine.current.name == &"Idle", 120)


func _test_kutas() -> void:
	var pickup: Node2D = _level.get_node("Kutas")
	_check("kutas gözcü kulesinin tepesinde duruyor", pickup.talisman.id == "kutas")
	var plain: float = _player.critical_multiplier()
	_player.respawn(pickup.global_position + Vector2(-30.0, 0.0))
	await _frames(10)
	_player.respawn(pickup.global_position)
	await _frames(10)
	_check("kutas alınınca heybeye giriyor, takılmıyor", _game.has_flag("taki:kutas")
			and not _game.talisman_slots.has("kutas") and not is_instance_valid(pickup))
	_player.put_on(load("res://data/talismans/kutas.tres"))
	_check("kutas kritik çarpanını artırıyor (%.1f → %.1f)" % [plain, _player.critical_multiplier()],
			_player.critical_multiplier() > plain)
	_player.tin.drain(_player.tin.max_tin)
	var enemy: Node = _level.get_node("KaraGolge1")
	enemy.die()
	await _frames(5)
	_check("kutasla öldürmek Tin dolduruyor (%.0f)" % _player.tin.current, _player.tin.current >= 5.0)


func _test_muska() -> void:
	# Kule tepesindeki okçudan uzakta ölçülür.
	_player.respawn(_level.spawn_point.global_position)
	var muska: Resource = load("res://data/talismans/muska.tres")
	var bare := await _hit(load(BLADE), true)
	muska.grant(_player)
	_player.put_on(muska)
	_check("muska da boş yuvaya takılıyor", _game.talisman_slots.has("muska"))
	var guarded := await _hit(load(BLADE), true)
	_check("muska ruhsuz bedeni koruyor (%.1f → %.1f)" % [bare, guarded], is_equal_approx(guarded, bare * 0.5))


func _test_full_slots() -> void:
	var heybe: Node = _level.heybe
	heybe.open()
	heybe.show_tab(2)
	heybe.select(0)
	heybe.use_selected()
	_check("iki yuva doluyken üçüncü takılmıyor", heybe.selected().id == "peri_yuzugu"
			and not _game.talisman_slots.has("peri_yuzugu") and heybe.hint_label.text.contains("dolu"))
	heybe.close()


func _test_save() -> void:
	var worn: Array = _game.talisman_slots.duplicate()
	_save.save_game()
	_game.talisman_slots.assign(["", ""])
	_level.queue_free()
	await _frames(2)
	_save.load_game()
	await _open_level()
	_check("takılar kayıtta kalıyor %s" % [_game.talisman_slots], _game.talisman_slots == worn)
	_check("alınan kutas yerde yeniden belirmiyor", not _level.has_node("Kutas"))


class Door:
	extends Node2D
	func open(_instant := false) -> void:
		pass
	func close() -> void:
		pass


## Bakır Ayna ruh ipini uzatır; Dokuz Düğümlü Börk süreli düğümü uzatır, Tin'i yavaş harcatır; Kızıl Şerit ruhani vuruşa korur.
func _test_spirit_talismans() -> void:
	for id: String in _game.talisman_slots.duplicate():
		if not id.is_empty():
			_player.take_off(_player.talismans.filter(func(t: Resource) -> bool: return t.id == id)[0])
	_player.respawn(_level.spawn_point.global_position)
	var bare_tether: float = _player.spirit.tether_length()
	var bare_drain := await _spirit_drain()
	var bare_claw := await _hit(load(CLAW), false)
	var ayna: Resource = load("res://data/talismans/bakir_ayna.tres")
	ayna.grant(_player)
	_player.put_on(ayna)
	_check("Bakır Ayna ruh ipini %%30 uzatıyor (%.0f → %.0f)" % [bare_tether, _player.spirit.tether_length()],
			is_equal_approx(_player.spirit.tether_length(), bare_tether * 1.3))
	_player.take_off(ayna)
	load("res://data/talismans/dokuz_dugum.tres").grant(_player)
	_player.put_on(load("res://data/talismans/dokuz_dugum.tres"))
	var drain := await _spirit_drain()
	_check("Börk ruhun Tin'ini yavaş harcatıyor (%.1f → %.1f)" % [bare_drain, drain], drain < bare_drain * 0.85 and drain > 0.0)
	var seal: Node2D = load("res://scenes/objects/spirit/spirit_seal.tscn").instantiate()
	var door := Door.new()
	_level.add_child(door)
	seal.bound = door
	seal.hold_time = 4.0
	seal.seal_id = "deneme_bork"
	_level.add_child(seal)
	seal.owner = _level
	seal.untie()
	_check("Börk süreli düğümü uzun tutuyor", is_equal_approx(seal._hold_left, 6.4))
	load("res://data/talismans/kizil_serit.tres").grant(_player)
	_player.put_on(load("res://data/talismans/kizil_serit.tres"))
	var guarded := await _hit(load(CLAW), false)
	_check("Kızıl Şerit Albastı'nın pençesine korur (%.1f → %.1f)" % [bare_claw, guarded], is_equal_approx(guarded, bare_claw * 0.8))
	var blade := await _hit(load(BLADE), false)
	_check("Kızıl Şerit sıradan kılıca korumuyor", is_equal_approx(blade, 30.0))


## Ruh yarım saniye dışarıdayken giden Tin.
func _spirit_drain() -> float:
	_player.restore()
	_player.tin.reset()
	await _frames(5)
	await _tap(KEY_Q)
	await _until(func() -> bool: return _player.state_machine.current.name == &"Spirit", 30)
	var before: float = _player.tin.current
	await _frames(30)
	var spent: float = before - _player.tin.current
	await _tap(KEY_Q)
	await _until(func() -> bool: return _player.state_machine.current.name == &"Idle", 120)
	return spent


## Alp'in bir vuruştan kaybettiği can. empty_body ise vuruş ruh dışarıdayken gelir.
func _hit(attack: Resource, empty_body: bool) -> float:
	_player.restore()
	await _frames(70)
	if empty_body:
		_player.tin.reset()
		await _tap(KEY_Q)
		await _until(func() -> bool: return _player.state_machine.current.name == &"Spirit", 30)
	if empty_body and _player.state_machine.current.name != &"Spirit":
		push_error("ruh ayrılmadı: %s" % _player.state_machine.current.name)
	var before: float = _player.health.current
	var hit := HitInfo.new()
	hit.attack = attack
	hit.damage = 30.0
	hit.direction = 1
	_player.hurtbox.receive(hit)
	var lost: float = before - _player.health.current
	await _until(func() -> bool: return _player.state_machine.current.name == &"Idle", 180)
	_player.restore()
	return lost


func _open_level() -> void:
	_level = load(LEVEL).instantiate()
	root.add_child(_level)
	await _frames(10)
	_player = _level.player
	_player.spirit_refused.connect(func(_talisman: Resource) -> void: _refused += 1)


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
