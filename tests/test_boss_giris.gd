extends SceneTree
## Boss girişi testi (OD-13): ilk girişte kara şeritler, Göktürk ve Türkçe ad; alp kilitli, boss bekler.
## Tuşla geçilmez, süresi dolunca savaş başlar (OT-18). Görülen giriş kayda geçer; ikinci denemede yalnızca kısa ad bandı çıkar, savaş hemen başlar.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_boss_giris.gd

const LEVEL := "res://scenes/levels/oba/mezar_yolu.tscn"

var _failures := 0
var _level: Node2D
var _player: CharacterBody2D
var _arena: Node2D


func _initialize() -> void:
	_run()


func _run() -> void:
	var save: Node = root.get_node("SaveManager")
	var game: Node = root.get_node("GameManager")
	save.save_path = "user://test_save.json"
	save.delete_save()
	save.load_game()
	_level = load(LEVEL).instantiate()
	root.add_child(_level)
	await _frames(5)
	_player = _level.get_node("Player")
	_arena = _level.get_node("AlbastiArena")
	var boss: Node = _arena.get_node("Boss")
	var ui: Node = root.get_node("UI")
	ui.scenes_seen = PackedStringArray()
	_check("Albastı savaştan önce görünmüyor (OT-182)", not boss.visible)
	_player.respawn(_arena.global_position + Vector2(90.0, 0.0))
	await _until(func() -> bool: return _arena.is_fighting, 120)
	await _frames(240)
	_check("gelişinde dipteki ateşler sönüyor, kendisi yok", _arena.fires[4].get_node("Glow").lit == 0.0 and not boss.visible and _player.input_locked)
	await _until(func() -> bool: return _arena._shadow.strength > 0.8, 500)
	_check("duvarda gölgesi uzuyor, ninni sürüyor, müzik yok", _arena._shadow.visible and not boss.visible and _arena.fires[0].get_node("Glow").lit > 0.9)
	await _until(func() -> bool: return _arena._eyes.visible, 500)
	_check("son ateş de sönüyor, karanlıkta gözler", _arena.fires[0].get_node("Glow").lit < 0.1 and not _arena._voice.playing)
	await _until(func() -> bool: return boss.visible and not _arena._eyes.visible, 500)
	await _frames(12)
	_check("ateşler birden yanıyor, kendisi orada", _arena.fires.all(func(fire: Node) -> bool: return fire.get_node("Glow").lit == 1.0) and ui.has_scene("albasti:gelis"))
	var intro: Node = _arena.intro
	_check("ilk girişte giriş sahnesi", is_instance_valid(intro) and intro.is_blocking())
	if is_instance_valid(intro):
		_check("Göktürk harfli ad ve Türkçe ad", intro.runes.texture != null and intro.title.text == "Albastı")
	_check("girişte barlar ve kutular gizli", not _level.hud.visible)
	await _frames(2)
	var strip: Rect2 = intro.bottom_bar.get_global_rect()
	for label: Control in [intro.runes, intro.title, intro.epithet]:
		var spot := label.get_global_rect()
		_check("%s kara şeridin içinde (%.0f–%.0f)" % [label.name, spot.position.y, spot.end.y], spot.position.y >= 270.0 - 43.0 and spot.end.y <= 271.0)
	_check("giriş sürerken alp kilitli, boss bekliyor", _player.input_locked and boss.state_machine.current.name == &"Idle")
	_check("giriş görüldü diye kayda geçiyor", game.has_flag(_arena.intro_flag()))
	for code: Key in [KEY_ENTER, KEY_J, KEY_SPACE]:
		await _tap(code)
	await _frames(5)
	_check("tuşlar sahneyi geçmiyor", _player.input_locked and boss.state_machine.current.name == &"Idle" and is_instance_valid(_arena.intro))
	await _until(func() -> bool: return not _player.input_locked, 400)
	await _frames(5)
	_check("süresi dolunca savaş başlıyor", not _player.input_locked and boss.state_machine.current.name != &"Idle"
			and _level.hud.boss_panel.visible and _level.hud.visible)
	_test_bar()
	# Ölüp yeniden girince kısa bant
	_player.die()
	await _frames(30)
	_level.restart()
	await _frames(30)
	_player.respawn(_arena.global_position + Vector2(90.0, 0.0))
	await _until(func() -> bool: return _arena.is_fighting, 120)
	await _frames(3)
	intro = _arena.intro
	_check("ikinci girişte kısa bant, kilit yok", is_instance_valid(intro) and not intro.is_blocking() and not _player.input_locked)
	_check("ikinci girişte savaş hemen başlıyor", boss.state_machine.current.name != &"Idle")
	await _frames(120)
	_check("kısa bant kendiliğinden gidiyor", not is_instance_valid(_arena.intro))
	save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


## Uzun bosslarda da zemin ile can barının arası açık kalır; ad ve bar aynı satırdadır.
func _test_bar() -> void:
	var hud: Node = _level.hud
	var top: float = hud.boss_panel.get_global_rect().position.y
	for path: String in ["res://scenes/bosses/erlik/erlik_arena.tscn", "res://scenes/bosses/tepegoz/tepegoz_arena.tscn"]:
		var arena: Node = load(path).instantiate()
		_check("%s: zemin barın %.0f px üstünde" % [arena.name, top - arena.ground_line], top - arena.ground_line >= 20.0)
		arena.free()
	_check("boss'un adı bara binmiyor", hud.boss_name.get_global_rect().end.x <= hud.boss_bar.get_global_rect().position.x)
	for title: String in ["Sarı Albastı", "Erlik Han", "Yelbegen", "Kara Kuş", "Tepegöz"]:
		var wide: float = hud.boss_name.get_theme_font(&"font").get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, hud.boss_name.get_theme_font_size(&"font_size")).x
		_check("%s yerine sığıyor (%.0f)" % [title, wide], wide <= hud.boss_name.size.x)


func _until(condition: Callable, limit := 400) -> void:
	for i in limit:
		if condition.call():
			return
		await physics_frame


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _tap(code: Key) -> void:
	_key(code, true)
	await process_frame
	await process_frame
	_key(code, false)


func _key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)


func _check(label: String, passed: bool) -> void:
	if not passed:
		_failures += 1
	print("%s  %s" % ["OK  " if passed else "HATA", label])
