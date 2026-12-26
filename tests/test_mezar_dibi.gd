extends "res://tests/test_bayterek_genis.gd"
## OT-139 testi: Mezar Yolu'nun dibi. Ninni, saç tarağı, demirci eşiği, canlar ve kandiller, saç sağnağı, kısa yol, dönen canlar.
## Yolun baştan sona tuşlarla oynanışı `tools/yol_olc.gd` ile: `-- mezar_alt`, `-- mezar_kuyu`.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_mezar_dibi.gd

const MEZAR := "res://scenes/levels/oba/mezar_yolu.tscn"
const DEAD := "res://scenes/levels/oba/yagmalanmis_oba.tscn:albasti"

var _game: Node


func _run() -> void:
	_game = root.get_node("GameManager")
	_save = root.get_node("SaveManager")
	_save.save_path = "user://test_save.json"
	_save.delete_save()
	_save.load_game()
	_game.skip_boss_intros = true
	await _open()
	await _lullaby()
	await _comb()
	await _threshold()
	await _lives()
	await _storm()
	await _lid()
	_check("yükselen can Albastı yaşarken yok", not _level.get_node("Yukselen1").visible)
	await _close()
	await _open()
	_check("çözülenler kayıtta", _level.get_node("SacBesik").is_open and _level.get_node("SacPerde3").is_open
			and _level.get_node("DemirKapak").is_open and _level.get_node("DemirciPerdesi").is_open)
	await _close()
	_save.delete_save()
	_save.load_game()
	_game.set_flag(DEAD)
	await _open()
	await _after()
	await _close()
	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _open() -> void:
	_level = load(MEZAR).instantiate()
	root.add_child(_level)
	await _frames(10)
	_player = _level.player


func _until(test: Callable, limit := 900) -> bool:
	for i in limit:
		if test.call():
			return true
		await _frames(1)
	return false


func _lullaby() -> void:
	var hall: Node2D = _level.get_node("Ninni")
	_stand(Vector2(50, 64))
	await _frames(5)
	_check("ninni alp girince başlıyor", hall._is_inside and hall.phase == 0)
	await _until(func() -> bool: return hall.phase == 2)
	var health: float = _player.health.current
	await _until(func() -> bool: return hall.phase == 0)
	_check("durana saç inmiyor", _player.health.current == health)
	await _until(func() -> bool: return hall.phase == 2)
	Input.action_press(&"move_right")
	await _frames(20)
	Input.action_release(&"move_right")
	await _frames(60)
	_check("kıpırdayana saç iniyor (%.0f → %.0f)" % [health, _player.health.current], _player.health.current < health)
	_player.health.reset()


func _comb() -> void:
	var comb: Node2D = _level.get_node("Tarak")
	var veil: Node2D = _level.get_node("SacBesik")
	_check("saç çıkışı tutuyor", not veil.is_open)
	comb.pull()
	await _until(func() -> bool: return veil.is_open, 200)
	_check("tarak çekilince çıkış açılıyor", veil.is_open)


func _threshold() -> void:
	var seal: Node2D = _level.get_node("DemirciDugumu")
	var veil: Node2D = _level.get_node("DemirciPerdesi")
	_check("düğüm eşikten erişilmiyor", seal.global_position.distance_to(veil.global_position) > 252.0)
	_stand(Vector2(79, 79))
	seal.untie()
	await _frames(4)
	_check("düğüm eşiği açıyor", veil.is_open)
	_stand(Vector2(61, 79))
	await _frames(400)
	_check("geçen için eşik açık kalıyor", veil.is_open)


func _lives() -> void:
	var cans: Array = [null, _level.get_node("Can1"), _level.get_node("Can2"), _level.get_node("Can3")]
	var lamps: Array = [null, _level.get_node("Kandil1"), _level.get_node("Kandil2"), _level.get_node("Kandil3"), _level.get_node("Kandil4")]
	var veils: Array = [null, _level.get_node("SacPerde1"), _level.get_node("SacPerde2"), _level.get_node("SacPerde3")]
	_check("üç perde de kapalı", not veils[1].is_open and not veils[2].is_open and not veils[3].is_open)
	_stand(Vector2(36, 100))
	await _frames(20)
	_carry(cans[1], lamps[1])
	_check("birinci can birinci perdeyi açıyor", veils[1].is_open and not veils[2].is_open)
	_carry(cans[2], lamps[2])
	lamps[2].untie()
	_check("geri alınan can perdeyi kapatıyor", cans[2].is_carried and not veils[2].is_open)
	await _frames(3) # Ruh dışarıda değil: can kandiline döner
	_check("ruh dönünce can kandiline dönüyor", cans[2].lamp == lamps[2] and veils[2].is_open)
	_carry(cans[2], lamps[3])
	_check("bir can son perdeye yetmiyor, arkadaki kapanıyor", not veils[3].is_open and not veils[2].is_open)
	_stand(Vector2(9, 88))
	await _frames(20)
	_check("yüksekteki can basamağın üstünden erişilir", _player.global_position.distance_to(cans[3].global_position) < 205.0)
	for can: Node2D in cans.slice(1):
		can.reset()
	_check("dinlenince canlar suya dönüyor", lamps[1].can == null and lamps[3].can == null and not veils[1].is_open)
	_carry(cans[2], lamps[3])
	_carry(cans[3], lamps[4])
	_check("iki can bütün perdeleri kalıcı açıyor", veils[1].is_open and veils[2].is_open and veils[3].is_open and lamps[1].is_settled)


func _carry(can: Node2D, lamp: Node2D) -> void:
	if can.lamp == null:
		can.untie()
	else:
		can.lamp.untie()
	lamp.untie()


func _storm() -> void:
	var storm: Node2D = _level.get_node("Sagnak")
	_stand(Vector2(20, 118))
	var health: float = _player.health.current
	await _until(func() -> bool: return _player.health.current < health, 420)
	_check("açıkta durana saç vuruyor", _player.health.current < health)
	_stand(Vector2(27, 118))
	await _frames(60)
	health = _player.health.current
	await _frames(660)
	_check("ateşin dibinde duran korunuyor", _player.health.current >= health and storm._is_inside)


func _lid() -> void:
	var lid: Node2D = _level.get_node("DemirKapak")
	_stand(Vector2(48.5, 79))
	await _frames(20)
	_check("demir kapak taşıyor", absf(_player.global_position.y - 79 * 16) < 4.0)
	_level.get_node("DemirKol").pull()
	await _frames(150)
	_check("kol kapağı düşürüyor", lid.is_open)
	_stand(Vector2(47.5, 118))
	await _frames(20)
	await _climb("arenanın ağzından ağaca kısa yol", [[49, 115], [47.3, 112], [49, 109], [47.3, 106], [49, 103], [47.3, 100], [49, 97], [47.3, 94], [49, 91], [47.3, 88], [49, 85], [47.3, 82], [49, 79], [52, 79]])


## Albastı ölünce ve eski kayıtta: ninni susar, bütün yollar açıktır, canlar kuyuda yükselir.
func _after() -> void:
	var hall: Node2D = _level.get_node("Ninni")
	_stand(Vector2(50, 64))
	await _frames(200)
	_check("ninni sustu", hall.tempo == 0.0 and not hall.voice.playing)
	_check("bütün saçlar çekilmiş", ["SacBesik", "SacPerde1", "SacPerde2", "SacPerde3"].all(func(id: String) -> bool: return _level.get_node(id).is_open))
	_check("dönüş kapısı açık", _level.get_node("DonusKapisi").is_open)
	var light: Node2D = _level.get_node("Yukselen1")
	_check("canlar yükseliyor", light.visible)
	await _climb("salondan kapıya", [[54, 64]])
	_stand(Vector2(59, 68))
	await _frames(20)
	await _climb("çukurdan çıkış", [[62.5, 66], [66, 64]])
	_stand(Vector2(78, 68))
	await _frames(20)
	await _climb("ikinci çukurdan çıkış", [[84.5, 66], [87, 64]])
	_stand(Vector2(111, 66))
	var health: float = _player.health.current
	await _until(func() -> bool: return _player.is_on_floor() and _player.global_position.y > 117 * 16, 1200)
	_check("kuyuda düşeni canlar tutuyor, yaralanmıyor %s" % (_player.global_position / 16.0).round(), _player.is_on_floor() and _player.health.current >= health)
