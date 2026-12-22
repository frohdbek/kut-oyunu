extends "res://tests/test_bayterek_genis.gd"
## GN-03 testi: Kurgan Yazısı'nın yeraltı. Hendeğin tabanı yayanın altında çöker, atlıyı taşır; düşen tırmanıp çıkar.
## Mezar odasından tilkinin odasına zincir iki yönde tuşlarla yürünür, in ağzı üçüncü yakalanışta açılır; mahzenin
## süreli düğümü, kolla açılan göz, kara tilki börkü. Tırmanış sürücüsü Bayterek testinden gelir.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_kurgan_zinciri.gd

const KURGAN := "res://scenes/levels/yazi/kurgan_yazisi.tscn"
const EAST := [[174.5, 33], [172.5, 36], [176, 39], [211, 39], [217, 39], [222, 41], [226, 43], [250, 43], "CurukTahta1", "CurukTahta2", [262, 43], [265, 43],
		[269, 40], [271, 37], [275, 35], [283, 35], [286, 37], [288, 40], [293, 43], [301, 43], [309, 43], [324, 43], [326.5, 40], [328.5, 37], [326.5, 34], [332, 31]]
const PIT_OUT := [[277.5, 32], [279.5, 29], [277.5, 26], [275.8, 23], [274, 20]]
const DEN_OUT := [[348.5, 28], [349.5, 25], [348.5, 22], [346, 19]]
const WEST := [[328.5, 37], [326.5, 40], [324, 43], [308, 43], [300, 43], [291, 43], [288, 40], [286, 37], [283, 35], [274, 35], [271, 37], [269, 40], [265, 43]]
const CRYPT := [[308, 43], [304, 46], [305, 49], [304, 52], [306, 55]]
const CRYPT_OUT := [[304, 52], [305, 49], [303.6, 46], [301, 43]]

var _game: Node


func _run() -> void:
	_game = root.get_node("GameManager")
	_save = root.get_node("SaveManager")
	_save.save_path = "user://test_save.json"
	_save.delete_save()
	_save.load_game()
	await _open()
	await _pit()
	await _chain()
	await _vault()
	await _den()
	await _close()
	await _open()
	_check("zincir kapısı, in ağzı ve tilkinin gözü kayıtta", _level.get_node("ZincirKapisi").is_open and _level.get_node("TilkiIni").is_open
			and _level.get_node("TilkiKapisi").is_open and not _level.get_node("TilkiCukuru").is_open)
	_check("börk inde bekliyor", _level.get_node("TilkiBorku").visible)
	await _close()
	await _stealth()
	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _pit() -> void:
	var pit: Node2D = _level.get_node("TilkiCukuru")
	var horse: Node = load("res://scenes/objects/horse/horse.tscn").instantiate()
	_player.horse = horse # Atlı sayılsın
	_player.respawn(pit.global_position + Vector2(0, -2))
	_player.horse = horse
	await _frames(90)
	_check("hendeğin tabanı atlıyı taşıyor", not pit.is_open)
	_player.horse = null
	horse.free()
	_player.respawn(Vector2(278.6, 22.8) * 16)
	var health: float = _player.health.current
	await _frames(150)
	_check("yayanın altında çöküyor", pit.is_open and _player.global_position.y > 26 * 16 - 2)
	_stand(Vector2(279, 23))
	await _frames(150)
	_check("düşüş yaralamıyor", _player.health.current >= health)
	_stand(Vector2(275, 35))
	await _climb("çukurdan yüzeye", PIT_OUT)
	for node in get_nodes_in_group(&"traps"):
		node.reset()
	await _frames(3)
	_check("dinlenince taban yerine oturuyor", not pit.is_open and pit.turf.visible)
	_stand(Vector2(279.5, 29))
	await _climb("alttan tırmanan da açıyor", [[277.5, 26]])
	await _frames(60)
	_check("taban alttan da çöküyor", pit.is_open)


func _chain() -> void:
	var gate: Node2D = _level.get_node("ZincirKapisi")
	_stand(Vector2(215.6, 39))
	await _frames(5)
	_check("zincir kapısı doğudan açılmıyor", not gate._is_on_opening_side())
	_stand(Vector2(213, 39))
	await _frames(5)
	gate._on_interacted()
	await _frames(80)
	_check("mezar odası tarafından açılıyor", gate.is_open)
	_stand(Vector2(177, 30))
	await _climb("mezar odasından tilkinin odasına", EAST)
	await _climb("tilkinin odasından geriye, çürük geçide", WEST)
	_stand(Vector2(309, 43))
	await _climb("mahzene iniş", CRYPT)
	await _climb("mahzenden çıkış", CRYPT_OUT)


func _vault() -> void:
	var veil: Node2D = _level.get_node("MahzenPerdesi")
	var seal: Node2D = _level.get_node("MahzenDugumu")
	_check("mahzen düğümü perdenin dibinden çözülmüyor", seal.global_position.distance_to(veil.global_position + Vector2(-14, -20)) > _player.spirit.tether_length())
	_reach_knot(seal, Vector2(308, 55))
	_stand(Vector2(308, 55))
	await _frames(20)
	seal.untie()
	await _climb("süre bitmeden perdenin ötesine", [[319, 55]], 1)
	var gate: Node2D = _level.get_node("TilkiKapisi")
	var lever: Node2D = _level.get_node("TilkiKolu")
	var knot: Node2D = _level.get_node("TilkiDugumu")
	_check("tilki düğümü kolun yanından çözülmüyor", knot.global_position.distance_to(lever.global_position + Vector2(0, -20)) > _player.spirit.tether_length())
	_reach_knot(knot, Vector2(357, 31))
	lever.pull()
	_check("kol düğüm bağlıyken takılı", not lever.is_pulled)
	_stand(Vector2(357, 31))
	await _frames(20)
	knot.untie()
	await _climb("süre bitmeden kola", [[343, 31]], 1)
	lever.pull()
	_check("kol çekiliyor, göz açılıyor", lever.is_pulled and _game.has_flag(gate._flag()))
	await _frames(80)
	await _climb("tilkinin gözüne", [[368, 31]])


func _den() -> void:
	var den: Node2D = _level.get_node("TilkiIni")
	var fox: Node = _level.get_node("SiyahTilki")
	_stand(Vector2(349, 19))
	await _frames(60)
	_check("in ağzı yakalanıştan önce yayayı da taşıyor", not den.is_open and _player.is_on_floor() and _player.global_position.y < 19 * 16 + 4)
	_check("börk yakalanıştan önce görünmüyor", not _level.get_node("TilkiBorku").visible)
	for i in 3:
		fox.untie()
	await _frames(90)
	_check("üçüncü yakalanışta in ağzı açılıyor", den.is_open and _game.has_flag("tilki:kurgan"))
	await _until_low(27 * 16)
	_check("in ağzından aşağı iniliyor", _player.global_position.y > 20 * 16)
	_stand(Vector2(346, 31))
	await _climb("inden yüzeye", DEN_OUT)


func _until_low(y: float) -> void:
	for i in 200:
		if _player.global_position.y > y:
			return
		await physics_frame


func _stealth() -> void:
	_level = load(KURGAN).instantiate()
	root.add_child(_level)
	await _frames(10)
	_player = _level.player
	var foe: Node = _level.get_node("KaraGolge1")
	foe.target = _player
	var far: float = foe.notice_range()
	var cap: Resource = load("res://data/talismans/kara_tilki_borku.tres")
	_check("börk alp'in takı listesinde", cap in _player.talismans)
	_game.set_flag(cap.save_flag())
	_player.put_on(cap)
	_check("börk fark etme uzaklığını kısaltıyor (%d → %d)" % [far, foe.notice_range()], foe.notice_range() < far * 0.65)
	await _close()


func _open() -> void:
	_level = load(KURGAN).instantiate()
	root.add_child(_level)
	await _frames(10)
	_player = _level.player
	for enemy in get_nodes_in_group(&"enemies"):
		enemy.queue_free()
	for i in 4: # Kazıklar ayrı sınanıyor; sürücü üstlerinden geçerken savrulmasın
		_level.get_node("Kazik%d" % (i + 1)).process_mode = Node.PROCESS_MODE_DISABLED
	await _frames(2)
