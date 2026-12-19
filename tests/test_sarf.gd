extends SceneTree
## Sarf eşyaları testi: heybede sayısıyla görünür, Enter ile kullanılır ve biter; anlık ve süreli etkiler,
## taşıma sınırı, kayıt, dinlenince etkilerin bitmesi, dolu eşyanın düşmemesi, yerden alınan tane.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_sarf.gd

const OBA := "res://scenes/levels/oba/yagmalanmis_oba.tscn"
const KECE := "res://data/items/kece_kulu.tres"
const MERHEM := "res://data/items/merhem.tres"
const TALKAN := "res://data/items/balli_talkan.tres"
const KURUT := "res://data/items/kurut.tres"
const KAK := "res://data/items/kak_et.tres"
const ARDIC := "res://data/items/ardic.tres"

var _failures := 0
var _save: Node
var _game: Node
var _level: Node2D
var _player: CharacterBody2D
var _heybe: CanvasLayer


func _initialize() -> void:
	_run()


## Eşyayı veren sahne ve düşman dosyaları.
func _sources_of(file: String) -> Array:
	var found := []
	var folders := ["res://scenes", "res://data/enemies"]
	while not folders.is_empty():
		var folder: String = folders.pop_back()
		for sub in DirAccess.get_directories_at(folder):
			folders.append(folder.path_join(sub))
		for entry in DirAccess.get_files_at(folder):
			if entry.get_extension() in ["tscn", "tres"] and FileAccess.get_file_as_string(folder.path_join(entry)).contains("items/" + file):
				found.append(folder.path_join(entry))
	return found


func _run() -> void:
	_game = root.get_node("GameManager")
	_save = root.get_node("SaveManager")
	_save.save_path = "user://test_save.json"
	_save.delete_save()
	_save.load_game()
	await _open()
	await _test_heybe()
	await _test_effects()
	await _test_carry_and_save()
	await _test_pickup()
	await _test_belt()
	_level.queue_free()
	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


## Kemer: 1-4 ile kullanılır, Heybe'den dizilir, kayda geçer; eski kayıtta eldekiler kendiliğinden dizilir.
func _test_belt() -> void:
	_game.from_dict({"quick_slots": []})
	for path in [KECE, MERHEM]:
		load(path).grant(_player)
	_check("ilk bulunan eşya kemere giriyor", _game.quick_slots == (["kece_kulu", "merhem", "", ""] as Array[String]))
	await _frames(30)
	_player.health.take_damage(60.0)
	await _tap(&"quick_1")
	_check("1 tuşu ilk yuvayı kullanıyor", _game.goods_count("kece_kulu") == 0 and _game.goods_count("merhem") == 1)
	await _tap(&"quick_1")
	_check("biten eşya yuvasında kalıyor", _game.quick_slots[0] == "kece_kulu" and _game.goods_count("kece_kulu") == 0)
	var ui := root.get_node("UI")
	ui.device = ui.Device.PAD
	Input.action_press(&"block")
	await _frames(6)
	await _tap(&"switch_weapon")
	Input.action_release(&"block")
	_check("gamepad: LB basılıyken sağ ok ikinci yuvayı kullanıyor", _game.goods_count("merhem") == 0)
	ui.device = ui.Device.KEYBOARD
	load(KURUT).grant(_player)
	_heybe.open()
	_heybe.show_tab(3)
	_heybe.select(_index_of("kurut"))
	_heybe.put_in_belt(3)
	_check("Heybe'de 4 tuşu eşyayı dördüncü yuvaya taşıyor", _game.quick_slots[3] == "kurut" and _game.quick_slots[2] == "")
	_heybe.put_in_belt(3)
	_check("aynı tuş çıkarıyor", "kurut" not in _game.quick_slots)
	_heybe.put_in_belt(4)
	_check("gamepad tuşu boş yuvaya koyuyor", _game.quick_slots[2] == "kurut")
	_heybe.close()
	var saved: Dictionary = _game.to_dict()
	_game.from_dict({})
	_game.from_dict(saved)
	_check("kemer kayda geçiyor", _game.quick_slots[2] == "kurut" and _game.quick_slots[0] == "kece_kulu")
	_game.from_dict({"goods": {"ardic": 2, "kara_polad": 1}})
	_player._fill_slots()
	_check("eski kayıtta eldeki eşya kemere diziliyor, malzeme girmiyor", _game.quick_slots[0] == "ardic" and _game.quick_slots[1] == "")


func _tap(action: StringName) -> void:
	Input.action_press(action)
	await _frames(2)
	Input.action_release(action)
	await _frames(2)


func _test_heybe() -> void:
	var kece: Resource = load(KECE)
	_heybe.open()
	_heybe.show_tab(3)
	_check("sarf eşyası yokken Eşyalar'da görünmüyor", not _heybe.items.any(func(i: Resource) -> bool: return i.id == "kece_kulu"))
	_heybe.close()
	kece.grant(_player)
	kece.grant(_player)
	_heybe.open()
	_heybe.show_tab(3)
	var at := _index_of("kece_kulu")
	_check("keçe külü sayısıyla görünüyor", at != -1 and _heybe._mark(_heybe.items[at]) == "2/5")
	_heybe.select(at)
	_check("açıklamada etkisi yazıyor", _heybe.stats_label.text.contains("Can +20"))
	_player.health.take_damage(50.0)
	var before: float = _player.health.current
	_heybe.use_selected()
	await _frames(2)
	_check("Enter ile kullanılıyor: can doluyor, sayı azalıyor",
			_player.health.current >= before + 19.0 and _game.goods_count("kece_kulu") == 1)
	_heybe.use_selected()
	await _frames(2)
	_check("biten eşya heybeden düşüyor", _index_of("kece_kulu") == -1 and _game.goods_count("kece_kulu") == 0)
	_heybe.close()


func _test_effects() -> void:
	for path: String in [MERHEM, KURUT, KAK, ARDIC]:
		load(path).grant(_player)
	# Merhem: yavaş dolan can
	_player.health.take_damage(80.0)
	var before: float = _player.health.current
	load(MERHEM).use(_player)
	await _frames(2)
	var early: float = _player.health.current
	await _frames(240)
	_check("merhem can yavaş yavaş dolduruyor", early < before + 10.0 and _player.health.current >= before + 25.0)
	# Kurut ve kak et
	load(KURUT).use(_player)
	load(KAK).use(_player)
	_check("kurut stamina dolumunu hızlandırıyor", _player.stamina.boost > 1.0)
	_check("kak et hasarı artırıyor", _player.hitbox.boost > 1.0)
	# Ballı talkan
	_player.stamina.drain(90.0)
	load(TALKAN).grant(_player)
	load(TALKAN).use(_player)
	_check("ballı talkan staminayı o an dolduruyor", is_equal_approx(_player.stamina.current, _player.stamina.max_stamina))
	_check("ballı talkan yalnızca bezirganda", _sources_of("balli_talkan.tres") == ["res://scenes/npcs/bezirgan/bezirgan.tscn"])
	# Ardıç
	_player.tin.drain(80.0)
	before = _player.tin.current
	load(ARDIC).use(_player)
	_check("ardıç tütsüsü Tin dolduruyor", _player.tin.current >= before + 39.0)
	_player.restore()
	_check("dinlenince süreli etkiler bitiyor", _player.stamina.boost == 1.0 and _player.hitbox.boost == 1.0
			and not _player.boons.is_active())
	_check("hiç kalmayan eşya kullanılmıyor", not load(KURUT).use(_player))


func _test_carry_and_save() -> void:
	var kurut: Resource = load(KURUT)
	for i in 8:
		kurut.grant(_player)
	_check("taşıma sınırı aşılmıyor", _game.goods_count("kurut") == 5)
	_check("sınırdaki eşya düşmandan düşmüyor", not kurut.can_drop() and load(KAK).can_drop())
	_save.save_game()
	_game.goods.clear()
	_save.load_game()
	_check("sayılar kayda geçiyor", _game.goods_count("kurut") == 5)
	_game.from_dict({"kut": 3, "flags": []})
	_check("eski kayıtta sarf eşyası yok", _game.goods.is_empty())
	await _frames(1)


func _test_pickup() -> void:
	var pickup: Node = _level.get_node("KeceKulu1")
	_player.respawn(pickup.global_position)
	await _frames(6)
	_check("yanmış çadırdaki keçe külü alınıyor (iki tane)", _game.goods_count("kece_kulu") == 2
			and _game.has_flag("sarf:oba_kece_1"))
	_level.queue_free()
	await _frames(2)
	await _open()
	_check("alınan tane bir daha çıkmıyor", not _level.has_node("KeceKulu1") or _level.get_node("KeceKulu1").is_queued_for_deletion())


func _index_of(id: String) -> int:
	for i in _heybe.items.size():
		if _heybe.items[i].id == id:
			return i
	return -1


func _open() -> void:
	_level = load(OBA).instantiate()
	root.add_child(_level)
	await _frames(10)
	_player = _level.player
	_heybe = _level.heybe


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, passed: bool) -> void:
	print("%s  %s" % ["OK  " if passed else "HATA", label])
	_failures += int(not passed)
