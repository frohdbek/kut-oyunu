extends SceneTree
## Ölü kam (MD-41): yalnızca ruha görünür, üç karşılaşma sırayla, and bedenle yinelenir, eksik tanıklar sezdirilir.

const KURGAN := "res://scenes/levels/yazi/kurgan_yazisi.tscn"
const ORMAN := "res://scenes/levels/orman/kara_orman.tscn"
const YER_UCU := "res://scenes/levels/yer_ucu/yer_ucu.tscn"

var _failures := 0
var _level: Node
var _kam: Node2D
var _game: Node


func _initialize() -> void:
	_run()


func _run() -> void:
	_game = root.get_node("GameManager")
	var save: Node = root.get_node("SaveManager")
	save.save_path = "user://test_olu_kam.json"
	save.delete_save()
	save.load_game()

	# Sırasız gelen: her yerde önceki karşılaşmayı söyler, hiçbir şey ilerlemez
	await _open(YER_UCU)
	_check("bedene görünmüyor", is_zero_approx(_kam.modulate.a))
	await _call()
	_check("sırasız gelene davulu söylüyor", _said() == _kam.early_line)
	_check("ruha görünüyor", _kam.modulate.a > 0.5)
	await _open(ORMAN)
	await _call()
	_check("ormanda da önce mezar", _said() == _kam.early_line and not _game.has_flag("olu_kam:2"))

	# 1: davulsuz, sonra davullu
	await _open(KURGAN)
	await _call()
	_check("davul alınmadan yalnızca davulu gösteriyor (%s)" % _said(), _said() == _kam.early_line and not _game.has_flag("olu_kam:1"))
	_check("davulsuzken ses yok", not _kam._has_news())
	_game.set_flag("kam:davul")
	_check("davul alınınca kam çağırıyor", _kam._has_news())
	await _call()
	_check("davulla tanıyor (%s)" % _said(), _said() == _kam.lines[0])
	await _words(_kam.lines.size())
	_check("ruh dönse de sözünü bitiriyor", _said() == _kam.lines[-1] and _game.has_flag("olu_kam:1"))
	await _call()
	_check("yineleyince yolu gösteriyor", _said() == _kam.late_line)

	# 3, ikinciyi atlayarak
	await _open(YER_UCU)
	await _call()
	_check("orman atlanınca onu söylüyor", _said() == _kam.second_missing_line and not _game.has_flag("olu_kam:sir"))

	# 2
	await _open(ORMAN)
	await _call()
	await _words(_kam.lines.size())
	_check("ikinci karşılaşma kayda geçiyor", _game.has_flag("olu_kam:2"))

	# 3 ve and
	await _open(YER_UCU)
	await _call()
	_check("biz gitmedik", "Biz gitmedik" in _said())
	_check("söz bitmeden and yok", not _kam.look.enabled)
	await _words(_kam.lines.size())
	await _frames(5)
	_check("and sırası: kam bedene de görünüyor", _kam.look.enabled and _game.has_flag("olu_kam:sir"))
	# Yarıda bırakıp dönen oyuncu sözleri yeniden dinlemez
	await _open(YER_UCU)
	_check("yarım kalan and yerinde bekliyor", _kam.look.enabled)
	var spells: int = _game.count_flags(_game.SPELL)
	for i in 3:
		_check("and henüz içilmedi (%d)" % i, not _game.has_flag("olu_kam:and"))
		await _press(&"interact")
		_check("alp yineliyor: " + _kam.oath_lines[i], _said() == _kam.oath_lines[i])
	_check("and içildi", _game.has_flag("olu_kam:and") and not _kam.look.enabled)
	_check("and büyü sayılmıyor", _game.count_flags(_game.SPELL) == spells)
	await _frames(250)
	_check("andın ardından ilk eksiği söylüyor", _said() == "Kesileni görmeden kesene gidiyorsun.")

	# Eksikler sırayla
	var heard := {}
	for i in 4:
		await _call()
		heard[_said()] = true
	_check("her gelişte sıradaki eksik (%d)" % heard.size(), heard.size() == 4)
	for flag: String in ["oba:kesik_kayin", "yazi:han_yazit", "esya:kirik_tamga"]:
		_game.set_flag(flag)
	await _call()
	_check("yalnızca kalan eksik", "bir taş gömülü" in _said())
	_game.set_flag("esya:balbal_tasi")
	await _call()
	_check("eksik kalmayınca", _said() == _kam.late_line)
	save.load_game()
	_check("and kayıtta", _game.has_flag("olu_kam:and"))

	_level.free()
	save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _open(path: String) -> void:
	if is_instance_valid(_level):
		_level.free()
	_level = load(path).instantiate()
	root.add_child(_level)
	await _frames(5)
	_kam = _level.get_node("OluKam")
	_level.player.respawn(_kam.global_position + Vector2(28, 0))
	await _frames(20)
	_check("%s: kamın yanında zemin var" % path.get_file(), _level.player.is_on_floor() and absf(_level.player.global_position.y - _kam.global_position.y) < 3.0)


## Ruh çıkar, kama gider, döner.
func _call() -> void:
	var player: Node2D = _level.player
	await _frames(240) # Önceki söz bitsin
	player.tin.reset()
	player.state_machine.transition_to(&"Spirit")
	await _frames(35)
	player.spirit.global_position = _kam.global_position + Vector2(-20, -24)
	await _frames(4)


func _words(count: int) -> void:
	_level.player.state_machine.transition_to(&"Idle")
	await _frames(int((count - 1) * _kam.line_time * 60.0) + 10)


func _press(action: StringName) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	Input.parse_input_event(event)
	await _frames(3)
	event = InputEventAction.new()
	event.action = action
	Input.parse_input_event(event)
	await _frames(3)


func _said() -> String:
	return _level.hud.subtitle_label.text


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, passed: bool) -> void:
	print("%s  %s" % ["OK  " if passed else "HATA", label])
	_failures += int(not passed)
