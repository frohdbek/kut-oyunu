extends SceneTree
## GN-01 testi: Tamu'nun yeni parçaları. Kıl köprü zırhın ağırlığına göre kopar, düğümü çözülünce kopmaz; çekiç, kurşun
## ve kara su yaralar; üç ocak Alazlama ile yanınca kapı açılır; Oba'ya geçit yoktur (OT-69).
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_tamu_genis.gd

const TAMU := "res://scenes/levels/tamu/tamu.tscn"
const OBA := "res://scenes/levels/oba/yagmalanmis_oba.tscn"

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
	await _open(TAMU)
	await _bridges()
	await _hazards()
	await _hearths()
	_check("OcakOtag dinlenme yeri", _level.get_node("OcakOtag").tree_id == "tamu_otag")
	_check("Kam Çıngırağı alp'in takı listesinde", _player.talismans.any(func(item: Resource) -> bool: return item.id == "kam_cingiragi"))
	await _close()
	await _open(TAMU)
	_check("ocaklar, kapı ve köprü kayıtta", _level.get_node("SonukOcak1").is_lit and _level.get_node("ColKapisi").is_open and _level.get_node("KilKopru3").is_braided)
	await _close()
	await _gate()
	await _old_kut()
	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _bridges() -> void:
	var bridge: Node2D = _level.get_node("KilKopru1")
	var light: Node2D = _level.get_node("KilKopru3")
	for armor: Array in [["golge_zirhi", false, false], ["kuyak", false, false]]:
		_player.armor = load("res://data/armors/%s.tres" % armor[0])
		for pair: Array in [[bridge, armor[1]], [light, armor[2]]]:
			_player.respawn(pair[0].global_position + Vector2(0, -2))
			await _frames(70)
			var stayed: bool = _player.global_position.y < pair[0].global_position.y + 8.0
			_check("%s: %s %s" % [armor[0], pair[0].name, "taşıyor" if pair[1] else "kopuyor"], stayed == pair[1])
			await _frames(int(60 * 4.3))
			_check("%s: yeniden gerili" % pair[0].name, pair[0].state == 0)
	_player.armor = load("res://data/armors/kaftan.tres")
	for gait: Array in [["yürüyen", 94.0, true], ["koşan", 155.0, false]]:
		var lost := false
		for i in 100:
			if i == 0:
				_player.respawn(bridge.global_position + Vector2(-bridge.length * 0.5 + 8.0, -2))
			_player.velocity.x = gait[1]
			_player.global_position.x = minf(_player.global_position.x, bridge.global_position.x + 60.0)
			await _frames(1)
			lost = lost or bridge.state == 2
		_check("kaftanla %s: %s" % [gait[0], "taşıyor" if gait[2] else "kopuyor"], lost != gait[2])
		await _frames(int(60 * 4.3))
	_player.respawn(bridge.global_position + Vector2(0, -60))
	await _frames(80)
	_check("üstüne atlayan düşüyor", _player.global_position.y > bridge.global_position.y + 8.0)
	_player.armor = load("res://data/armors/kuyak.tres")
	await _frames(int(60 * 4.3))
	var seal: Node2D = _level.get_node("KilDugum3")
	var bank := light.global_position + Vector2(-light.length * 0.5 - 12.0, -20)
	_check("düğüme yakadan ruh erişiyor (%d px)" % seal.global_position.distance_to(bank), seal.global_position.distance_to(bank) < _player.spirit.tether_length())
	seal.untie()
	_player.respawn(light.global_position + Vector2(0, -2))
	await _frames(90)
	_check("örülen köprü ağır zırhı taşıyor", _player.global_position.y < light.global_position.y + 8.0)
	_player.armor = _player.armors[0]


func _hazards() -> void:
	var hammer: Node2D = _level.get_node("Cekic4")
	_player.respawn(hammer.global_position + Vector2(0, -2))
	_check("çekiç üç saniyede vuruyor", await _hurt(200))
	_player.respawn(_level.get_node("Kursun3").global_position + Vector2(0, -4))
	_check("kurşun yakıyor", await _hurt(60))
	_player.respawn(Vector2(107 * 16, 62 * 16 - 2))
	await _frames(20)
	var shore := _player.global_position
	_player.global_position = Vector2(97 * 16, 62 * 16 + 4)
	var full: float = _player.health.current
	_check("kara su yaralıyor", await _hurt(60))
	_check("çok can alıyor (%.0f)" % (full - _player.health.current), full - _player.health.current >= 40.0)
	var biggest := 0.0
	var last := _player.global_position
	for i in 240:
		await physics_frame
		biggest = maxf(biggest, _player.global_position.distance_to(last))
		last = _player.global_position
		if i > 20 and _player.is_on_floor():
			break
	_check("ışınlanmıyor, sudan sıçrıyor (en çok %.0f px/kare)" % biggest, biggest < 14.0)
	_check("basamağa ya da kıyıya iniyor", _player.is_on_floor() and _player.global_position.y <= shore.y + 3.0 and not _player.is_dead())
	var stone: Node2D = _level.get_node("BatanTas1")
	_player.respawn(stone.global_position + Vector2(0, -2))
	await _frames(25)
	_check("batan taş önce taşıyor", _player.is_on_floor() and _player.global_position.y < stone.global_position.y + 6.0)
	await _frames(60)
	_check("sonra batıyor", _player.global_position.distance_to(stone.global_position) > 12.0)


func _hearths() -> void:
	var fire: Resource = load("res://data/spells/alazlama.tres")
	var gate: Node = _level.get_node("ColKapisi")
	for i in 3:
		var hearth: Node2D = _level.get_node("SonukOcak%d" % (i + 1))
		_check("ocak %d sönük, kapı kapalı" % (i + 1), not hearth.is_lit and not gate.is_open)
		_player.respawn(hearth.global_position + Vector2(20, -2))
		await _frames(10)
		fire.cast(_player)
		await _frames(5)
		_check("Alazlama ocağı yakıyor", hearth.is_lit)
	await _frames(90)
	_check("üç ocak yanınca kapı açık", gate.is_open)


## OT-69: Oba'ya çıkan geçit kalktı; yolun ucundaki kuyu adakların odasına iner, oradan otağın önüne çıkılır.
func _gate() -> void:
	await _open(TAMU)
	_check("Tamu'dan Oba'ya geçit yok", get_nodes_in_group(&"level_exits").all(func(e: Node) -> bool: return e.target_level != OBA))
	_check("adakların odasında kara polad", _level.get_node("PoladAdak").position.y > 1500.0)
	await _close()
	await _open(OBA)
	_check("Oba'dan Tamu'ya geçit yok", get_nodes_in_group(&"level_exits").all(func(e: Node) -> bool: return e.target_level != TAMU))
	await _close()


## Genişlemeden önceki kayıt: düşen Kut havada ya da kayada kalırsa ocağın yanına gelir; yerindeyse kıpırdamaz.
func _old_kut() -> void:
	var game: Node = root.get_node("GameManager")
	for place: Array in [[Vector2(2100, 768), false], [Vector2(1000, 400), false], [Vector2(40 * 16, 12 * 16), true], [Vector2(124 * 16, 30 * 16), true]]:
		game.dropped_amount = 500
		game.dropped_level = TAMU
		game.dropped_position = place[0]
		await _open(TAMU)
		var moved: bool = _level._kut_pile.position != place[0]
		_check("düşen Kut %s: %s" % [place[0], "yerinde" if place[1] else "ocağın yanına geldi"], moved != place[1])
		await _close()


func _hurt(limit: int) -> bool:
	var before: float = _player.health.current
	for i in limit:
		await physics_frame
		if _player.health.current < before:
			return true
	return false


func _open(path: String) -> void:
	_level = load(path).instantiate()
	root.add_child(_level)
	await _frames(10)
	_player = _level.player
	for enemy in get_nodes_in_group(&"enemies"):
		enemy.queue_free()
	await _frames(2)


func _close() -> void:
	_level.queue_free()
	await _frames(3)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, passed: bool) -> void:
	print("%s  %s" % ["OK  " if passed else "HATA", label])
	_failures += int(not passed)
