extends SceneTree
## Görüntü belleği: yalnızca kuşanılan silahların çizimi yüklü durur, Heybe'de seçilen önceden hazırlanır,
## saldırı eski silahın çizimiyle başlamaz; uzaklaşılan geçidin ve terk edilen bölgenin çizimleri bırakılır.

const OBA := "res://scenes/levels/oba/yagmalanmis_oba.tscn"
const ORMAN := "res://scenes/levels/orman/kara_orman.tscn"
const MAGARA := "res://scenes/levels/magara/tepegoz_magarasi.tscn"
const BIG := "res://assets/sprites/tepegoz.png"
const YELBEGEN := "res://assets/sprites/yelbegen.png"

var _failed := 0
var _player: Node
var _sheets: Node
var _fade: Node


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	_sheets = root.get_node("AlpSheets")
	_fade = root.get_node("ScreenFade")
	var game: Node = root.get_node("GameManager")
	var save: Node = root.get_node("SaveManager")
	save.save_path = "user://test_bellek.json"
	game.new_game()
	game.leave_giris()
	game.skip_boss_intros = true
	for flag: String in ["weapon:balta", "weapon:gurz", game.ARMOR + "kuyak"]:
		game.set_flag(flag)
	game.weapon_slots[1] = "balta"
	await _fade.change_scene(OBA)
	_player = current_scene.get("player")
	call_group(&"enemies", &"queue_free")
	await _settle()
	await _test_sheets()
	await _test_regions()
	save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failed == 0 else "%d HATA" % _failed))
	quit(mini(_failed, 1))


func _test_sheets() -> void:
	_check("yalnızca iki yuvanın çizimi yüklü", _names() == ["alp_balta", "alp_uzun"] and _cached_alps() == 2)
	_player.equip(_item(_player.weapons, "gurz"))
	_check("yüklenmemiş silahta eski çizim durur, oyun beklemez", _shown() == "alp_uzun")
	await _settle()
	_check("hazır olunca yeni çizim gelir, eskisi bırakılır", _shown() == "alp_gurz" and _names() == ["alp_balta", "alp_gurz"] and _cached_alps() == 2)
	var armor: Resource = _item(_player.armors, "kuyak")
	_player.prepare_look(armor)
	await _settle()
	_check("Heybe'de seçilen zırh önceden yükleniyor", "alp_gurz_kuyak" in _names())
	_player.wear(armor)
	_check("hazırlanan zırh aynı karede giyiliyor", _shown() == "alp_gurz_kuyak")
	_player.prepare_look(null)
	await _settle()
	_check("zırhla iki silahın çizimi de değişti", _names() == ["alp_balta_kuyak", "alp_gurz_kuyak"] and _cached_alps() == 2)
	_player.equip(_item(_player.weapons, "kilic"))
	_player.state_machine.transition_to(&"LightAttack")
	await physics_frame
	await physics_frame
	_check("saldırı yeni silahın çizimiyle başlıyor", _shown() == "alp_kuyak")
	await _settle()


func _test_regions() -> void:
	await _fade.change_scene(ORMAN)
	_player = current_scene.get("player")
	await _settle()
	_check("geçişte alp'in çizimi elde kalıyor", _shown() == "alp_kuyak" and _cached_alps() == 2)
	_check("ormanda Yelbegen yüklü, Tepegöz değil", ResourceLoader.has_cached(YELBEGEN) and not ResourceLoader.has_cached(BIG))
	var gate: Node2D
	for node in current_scene.find_children("*", "Area2D", true, false):
		if node.get("target_level") == MAGARA:
			gate = node
	_player.respawn(gate.global_position + gate.arrival_offset * 3.0)
	await _until(func() -> bool: return ResourceLoader.has_cached(BIG))
	_check("geçide yaklaşınca mağara yükleniyor", _fade.is_preloading(MAGARA) and ResourceLoader.has_cached(BIG))
	_player.respawn(gate.global_position - Vector2(2600, 0))
	await _until(func() -> bool: return not ResourceLoader.has_cached(BIG))
	_check("uzaklaşınca bırakılıyor", not _fade.is_preloading(MAGARA) and not ResourceLoader.has_cached(BIG))
	await _fade.change_scene(OBA)
	await _until(func() -> bool: return not ResourceLoader.has_cached(YELBEGEN))
	_check("bölgeden çıkınca bossun çizimi ve müziği bırakılıyor", not ResourceLoader.has_cached(YELBEGEN)
			and not ResourceLoader.has_cached("res://assets/audio/music/yelbegen.wav"))


func _item(items: Array, id: String) -> Resource:
	return items.filter(func(item: Resource) -> bool: return item.id == id)[0]


func _names() -> Array:
	var names: Array = _sheets.held().map(func(path: String) -> String: return path.get_file().trim_suffix("_frames.tres"))
	names.sort()
	return names


func _shown() -> String:
	return _player.visual.sprite.sprite_frames.resource_path.get_file().trim_suffix("_frames.tres")


## Bellekteki alp sayfaları (ruhunki hariç).
func _cached_alps() -> int:
	var count := 0
	for file in ResourceLoader.list_directory("res://assets/sprites/"):
		if file.begins_with("alp_") and file.ends_with("_frames.tres") and not file.begins_with("alp_ruh"):
			count += int(ResourceLoader.has_cached("res://assets/sprites/" + file))
	return count


func _settle() -> void:
	await _until(func() -> bool: return not _sheets.is_loading())
	for i in 5:
		await physics_frame


func _until(done: Callable) -> void:
	var limit := Time.get_ticks_msec() + 20000
	while not done.call() and Time.get_ticks_msec() < limit:
		await process_frame


func _check(what: String, ok: bool) -> void:
	print(("tamam: " if ok else "HATA: ") + what)
	if not ok:
		_failed += 1
