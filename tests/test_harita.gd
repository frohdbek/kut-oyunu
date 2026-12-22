extends SceneTree
## OD-28: harita. Gezilen yer açılıyor ve kayda geçiyor mu, işaretler doğru mu, kazık haritadan seçilip yola çıkılıyor mu,
## klavye ve gamepad ile geziliyor mu, çizimler ve veri bölümlerle uyuşuyor mu?
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_harita.gd

const KURGAN := "res://scenes/levels/yazi/kurgan_yazisi.tscn"
const OBA := "res://scenes/levels/oba/yagmalanmis_oba.tscn"
const DATA := "res://data/world_map.tres"
const MAP_SCRIPT := "res://scenes/ui/world_map.gd"

var _failures := 0
var _game: Node
var _save: Node
var _level: Node
var _map: Node
var _chosen := ""


func _initialize() -> void:
	_run()


func _run() -> void:
	_game = root.get_node("GameManager")
	_save = root.get_node("SaveManager")
	_save.save_path = "user://test_save.json"
	_save.delete_save()
	_save.load_game()
	_test_data()
	await _open(KURGAN)
	await _test_seen()
	await _test_view()
	await _test_road()
	await _close()
	_test_saves()
	await _open(OBA)
	_check("başka bölgede öncekiler haritada kalıyor", _marks("post").size() == 3)
	await _close()
	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


## Çizim ve veri bölümlerden üretilir; bölüm değişip harita üretilmediyse burada görülür.
func _test_data() -> void:
	var build: GDScript = load("res://tools/ui/build_map.gd")
	var world: Resource = load(DATA)
	var entries: Array = build.REGIONS
	_check("haritada bütün bölgeler var", world.regions.size() == entries.size())
	var posts: Array[String] = []
	var x := 0
	for i in entries.size():
		var level: Node = load(entries[i][0]).instantiate()
		var image: Image = build.draw(level, entries[i][4])
		var region: Dictionary = world.regions[i]
		var stored := (load("res://assets/ui/maps/%s.png" % region.id) as Texture2D).get_image()
		stored.convert(Image.FORMAT_RGBA8)
		var same: bool = _same(stored, image)
		_check("%s: harita güncel (değilse tools/ui/build_map.gd)" % region.id, same and build.describe(level, entries[i], build.left_of(entries[i], x)) == region)
		posts.append_array(region.posts.keys())
		x += build.advance(entries[i], image)
		level.free()
	var listed: Array = load("res://scenes/objects/horse/hitching_post.gd").POSTS.keys()
	_check("bütün kazıklar haritada", listed.all(func(id: String) -> bool: return id in posts) and listed.size() == posts.size())


## İçe aktarma saydam piksellerin rengini değiştirir; yalnızca görünenler karşılaştırılır.
func _same(a: Image, b: Image) -> bool:
	if a.get_size() != b.get_size():
		return false
	for y in a.get_height():
		for x in a.get_width():
			var one := a.get_pixel(x, y)
			var two := b.get_pixel(x, y)
			if one.a != two.a or one.a > 0.0 and one != two:
				return false
	return true


func _test_seen() -> void:
	var script: GDScript = load(MAP_SCRIPT)
	var region: Dictionary = _map.WORLD.region_of(KURGAN)
	_level.player.respawn(Vector2(400, 318))
	await _frames(5)
	var chunks: Array = _game.seen[region.id].keys()
	_check("alp'in çevresi açılıyor", script.chunk_of(Vector2(25, 19)) in chunks)
	_check("gidilmeyen yer kapalı", script.chunk_of(Vector2(300, 19)) not in chunks)
	_level.player.respawn(Vector2(4800, 318))
	await _frames(5)
	_check("gidince açılıyor", script.chunk_of(Vector2(300, 19)) in _game.seen[region.id].keys())


func _test_view() -> void:
	_press(KEY_M)
	await _frames(3)
	_check("M haritayı açıyor, oyun duruyor", _map.visible and paused and _map.heading.text == "Harita")
	_check("alp'in yeri seçili", _map.stops()[_map.canvas.selected].kind == "alp" and _map.note_label.text == "Buradasın")
	_check("görülmeyen ağaç ve kazık yok", _marks("tree").is_empty() and _marks("post").is_empty())
	_check("öbür bölgeler kapalı", _map.canvas.is_known(_map.WORLD.region_of(KURGAN)) and not _map.canvas.is_known(_map.WORLD.region_of(OBA)))
	_press(KEY_M)
	await _frames(3)
	_check("M yine kapatıyor", not _map.visible and not paused)
	_level.pause_menu.open()
	_level.pause_menu.map_button.pressed.emit()
	await _frames(3)
	_check("duraklatma menüsünden de açılıyor", _map.visible and paused and not _level.pause_menu.visible)
	_press(KEY_ESCAPE)
	await _frames(3)
	_check("Esc kapatıyor, duraklatma açılmıyor", not _map.visible and not paused and not _level.pause_menu.visible)


func _test_road() -> void:
	_game.set_flag("at:boz_at")
	for id in ["kurgan_bati", "kurgan_agac", "ak_bati"]:
		_game.set_flag("kazik:" + id)
	_game.set_checkpoint(KURGAN, "kurgan_yazisi")
	var post: Node2D = _level.get_node("PostTree")
	_level.player.respawn(post.global_position)
	await _frames(10)
	_map.open()
	await _frames(3)
	_check("bağlı kazıklar, ağaç ve kendi yeri işaretli %s" % [[_marks("post").size(), _marks("tree").size()]], _marks("post").size() == 3 and _marks("tree").size() == 1 and _marks("alp").size() == 1)
	_map.chosen.connect(func(id: String) -> void: _chosen = id)
	_map.chosen.disconnect(_level.travel_to)
	_press(KEY_ENTER)
	await _frames(2)
	_check("haritaya bakarken yolculuk yok", _map.visible and _chosen.is_empty())
	_map.close()
	_level._on_travel_requested(post)
	await _frames(3)
	var names: Array = _map.stops().map(func(mark: Dictionary) -> String: return mark.post)
	_check("yolda yalnızca gidilecek kazıklar seçiliyor, batıdan doğuya %s" % [names], names == ["kurgan_bati", "ak_bati"])
	_check("en yakın kazıktan başlanıyor", _map.canvas.selected == 0)
	_press(KEY_D)
	await _frames(2)
	_check("D bir doğudaki kazığa geçiyor", _map.canvas.selected == 1 and _map.title_label.text == "Ak Yazı: Dağın ardı")
	_stick(-1.0)
	_stick(-0.9)
	await _frames(2)
	_check("çubuk bir itişte bir adım", _map.canvas.selected == 0)
	_stick(0.0)
	_pad(JOY_BUTTON_DPAD_RIGHT)
	await _frames(2)
	_check("yön tuşu da geziyor", _map.canvas.selected == 1)
	_pad(JOY_BUTTON_A)
	await _frames(2)
	_check("A seçilen kazığa yolluyor", _chosen == "ak_bati" and not _map.visible)
	paused = false


func _test_saves() -> void:
	_save.save_game()
	var before: Dictionary = _game.seen.duplicate(true)
	_game.from_dict({})
	_check("yeni oyunda harita kapalı", _game.seen.is_empty())
	_save.load_game()
	_check("harita kayıtta kalıyor", _game.seen == before and not before.is_empty())
	var old: Dictionary = _game.to_dict()
	old.erase("seen")
	_game.from_dict(old)
	var world: Resource = load(DATA)
	_check("eski kayıtta bağlı kazıkların çevresi açık",
			not load(MAP_SCRIPT).seen_chunks(world.region_of(KURGAN)).is_empty())


func _marks(kind: String) -> Array:
	if not _map.visible:
		return _map._collect([] as Array[String]).filter(func(mark: Dictionary) -> bool: return mark.kind == kind)
	return _map.canvas.marks.filter(func(mark: Dictionary) -> bool: return mark.kind == kind)


func _press(key: Key) -> void:
	for is_down: bool in [true, false]:
		var event := InputEventKey.new()
		event.physical_keycode = key
		event.keycode = key
		event.pressed = is_down
		root.push_input(event)


func _pad(button: JoyButton) -> void:
	for is_down: bool in [true, false]:
		var event := InputEventJoypadButton.new()
		event.button_index = button
		event.pressed = is_down
		root.push_input(event)


func _stick(value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.axis = JOY_AXIS_LEFT_X
	event.axis_value = value
	root.push_input(event)


func _open(path: String) -> void:
	_level = load(path).instantiate()
	root.add_child(_level)
	await _frames(10)
	_map = _level.map_screen


func _close() -> void:
	paused = false
	_level.queue_free()
	await _frames(3)


func _frames(count: int) -> void:
	for i in count:
		await process_frame
		await physics_frame


func _check(label: String, ok: bool) -> void:
	print("%s  %s" % ["OK  " if ok else "HATA", label])
	if not ok:
		_failures += 1
