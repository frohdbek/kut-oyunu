extends "res://tests/test_ay_golu.gd"
## OT-166 testi: Tamu'nun dibi. Boş beden kefeyle yükselir, ruh dönünce iner; altında duran binici sayılmaz; taşlar kefeye inince
## kapı kalkar; kol son kefenin zincirini çözer; Abra suretsiz kalkmaz, binen alp'i taşır, hakkı asılıyken yürümez, eller yaralar;
## kara su üstündeki kuyuya fırlatmaz. Hepsi kayda geçer. Tuşlarla geçiş `tools/yol_olc.gd -- tamu_dip`.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_abra.gd

const TAMU := "res://scenes/levels/tamu/tamu.tscn"


func _run() -> void:
	_game = root.get_node("GameManager")
	_save = root.get_node("SaveManager")
	_save.save_path = "user://test_save.json"
	_save.delete_save()
	_save.load_game()
	_game.skip_boss_intros = true
	await _open()
	await _weigh()
	await _load_stones()
	await _ride()
	await _well()
	await _close()
	await _open()
	_check("dolan kefe ve açılan kapı kayıtta", _level.get_node("TasKefesi1").landed == 3 and _level.get_node("TasKefesi1/Gate").position.y < -60.0)
	_check("son kefenin zinciri kayıtta çözük", not _level.get_node("Terazi3").locked)
	_check("Abra kayıtta uyanık", _level.get_node("Abra").is_awake)
	_check("düşen suretler kayıtta", get_nodes_in_group(&"abra_payi").is_empty())
	await _close()
	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _open() -> void:
	_level = load(TAMU).instantiate()
	root.add_child(_level)
	await _frames(10)
	_player = _level.player


func _tap(action: StringName) -> void:
	Input.action_press(action)
	await _frames(3)
	Input.action_release(action)
	await _frames(20)


func _weigh() -> void:
	var scale: Node2D = _level.get_node("Terazi1")
	_stand(Vector2(31, 126))
	await _frames(40)
	await _until(func() -> bool: return scale.at < 0.01, 300)
	_check("alp kefede", scale.rider() != null)
	_check("kutu içindeyken kefe durur", scale.at < 0.02)
	await _tap(&"spirit")
	_check("boş beden yükselir", await _until(func() -> bool: return scale.at > 0.97))
	_check("alp kefeyle birlikte", absf(_player.global_position.y - scale.pan.global_position.y) < 6.0)
	await _tap(&"spirit")
	_check("ruh dönünce iner", await _until(func() -> bool: return scale.at < 0.05))
	var last: Node2D = _level.get_node("Terazi3")
	_stand(Vector2(98, 140))
	await _frames(30)
	_check("kefenin altında duran binici değil", last.rider() == null)
	_player.global_position = last.pan.global_position + Vector2(0, -4)
	await _frames(30)
	_player.tin.reset()
	await _tap(&"spirit")
	await _frames(60)
	_check("zincirli kefe kalkmaz", last.at < 0.02 and last.rider() != null)
	await _tap(&"spirit")


func _load_stones() -> void:
	var scale: Node2D = _level.get_node("TasKefesi1")
	var gate: Node2D = scale.get_node("Gate")
	_check("kapı kapalı", gate.position.y > -4.0)
	for stone in scale.get_children():
		if stone.is_in_group(&"cuttable"):
			stone.untie()
			await _frames(50)
	_check("üç taş kefede", scale.landed == 3)
	_check("kapı alp'in boyunca kalktı", await _until(func() -> bool: return gate.position.y < -60.0))
	_level.get_node("KefeKolu").pull()
	_check("kol son kefeyi çözdü", not _level.get_node("Terazi3").locked)


func _ride() -> void:
	var beast: Node2D = _level.get_node("Abra")
	_stand(Vector2(8, 140))
	await _frames(20)
	_check("suretsiz Abra suyun altında", not beast.is_awake and beast.shape.disabled)
	_level.get_node("SuretAdagi").look.interacted.emit()
	_check("suret Abra'yı kaldırır", await _until(func() -> bool: return beast.is_awake and not beast.shape.disabled))
	beast.at = 880.0
	_player.global_position = beast.global_position + Vector2(880, -6)
	await _frames(4)
	_player.global_position = beast.global_position + Vector2(0, -4)
	_check("binince yürür", await _until(func() -> bool: return beast.at > 900.0))
	await _frames(300)
	_check("hakkı asılıyken durur", beast.at < 908.0 and beast._is_owed())
	for hung in get_nodes_in_group(&"abra_payi"):
		hung.untie()
	_check("hakkını alınca yürür", await _until(func() -> bool: return beast.at > 940.0))
	var health: float = _player.health.current
	_check("eller tuttuğunu yaralar", await _until(func() -> bool: return _player.health.current < health))


## Üstteki kuyunun basamağına basmış alp suya düşünce oraya değil kıyıya döner.
func _well() -> void:
	_player.health.reset()
	_stand(Vector2(63, 18))
	await _frames(30)
	_stand(Vector2(57, 62))
	await _frames(30)
	_player.global_position = Vector2(65 * 16, 62 * 16 + 20)
	await _frames(120)
	_check("kara su kuyunun basamağına fırlatmaz", _player.global_position.y > 55 * 16)
