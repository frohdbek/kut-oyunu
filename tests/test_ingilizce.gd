extends SceneTree
## İngilizce testi: menüler, Heybe, harita, altyazılar ve boss adları İngilizce açılır; taşan, kesilen ya da
## Türkçe kalan yazı yok, tuş adları doğru. Dil seçimi ve kaydın etkilenmediği de burada denetlenir.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_ingilizce.gd
## Ekran görüntüsü için (pencereyle): CEKIM=<klasör> ortam değişkeni verilir.

const SCREEN := Rect2(0, 0, 480, 270)
const MENU := "res://scenes/ui/main_menu.tscn"
const OBA := "res://scenes/levels/oba/yagmalanmis_oba.tscn"
const MAX_LINES := 2
const NAMES := {sari_albasti = "Sarı Albastı", albasti = "Albastı", yelbegen = "Yelbegen", tepegoz = "Tepegöz", kara_kus = "Kara Kuş", erlik_han = "Erlik Han"}

var _failures := 0
var _seen := 0
var _shots := OS.get_environment("CEKIM")
var _turkish: Dictionary[String, bool] = {} ## Yalnızca Türkçe sözlerde geçen kelimeler
var _split := RegEx.create_from_string("\\p{L}+")
var _ui: Node
var _game: Node
var _save: Node


func _initialize() -> void:
	_run()


func _run() -> void:
	_ui = root.get_node("UI")
	_game = root.get_node("GameManager")
	_save = root.get_node("SaveManager")
	_save.save_path = "user://test_save.json"
	_ui.settings_path = "user://test_ingilizce.cfg"
	_save.delete_save()
	_save.load_game()
	_learn_words()
	await _frames(2)
	_test_choice()
	_ui.set_language("en")
	_test_keys()
	await _test_main_menu()
	await _test_level()
	await _test_tips()
	await _test_endings()
	_ui.set_language("tr")
	_check("Türkçeye dönünce sözler eskisi gibi", _ui.fill("{jump}: Zıpla") == "Space: Zıpla" and _ui.title_case("KUTUN SAVRULDU") == "Kutun Savruldu")
	_save.delete_save()
	DirAccess.remove_absolute(_ui.settings_path)
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _learn_words() -> void:
	var english := TranslationServer.get_translation_object("en")
	var known: Dictionary[String, bool] = {}
	for key in english.get_message_list():
		for word in _words(english.get_message(key)):
			known[word] = true
	for key in english.get_message_list():
		for word in _words(key):
			if word not in known and word.length() > 2:
				_turkish[word] = true
	_check("Türkçe kelimeler tanınıyor (%d)" % _turkish.size(), _turkish.size() > 1500)


func _words(text: String) -> PackedStringArray:
	var found := PackedStringArray()
	for word in _split.search_all(text.replace("İ", "i").to_lower()):
		found.append(word.get_string())
	return found


func _test_choice() -> void:
	_check("test ve araçlar Türkçe başlar", _ui.language == "tr" and TranslationServer.get_locale() == "tr")
	_check("ilk açılış: Windows Türkçe → Türkçe", _ui.first_language("tr", false) == "tr")
	_check("ilk açılış: Windows İngilizce, Almanca → İngilizce", _ui.first_language("en", false) == "en" and _ui.first_language("de", false) == "en")
	_check("eski sürümle oynamış olan Türkçe kalır", _ui.first_language("en", true) == "tr")
	_game.kut = 321
	_save.save_game()
	var before := FileAccess.get_file_as_string(_save.save_path)
	_ui.set_language("en")
	_check("dil değişince kayıt dosyası değişmiyor", FileAccess.get_file_as_string(_save.save_path) == before)
	_save.save_game()
	_check("kayıtta dil yazmıyor", not "language" in FileAccess.get_file_as_string(_save.save_path) and not "locale" in FileAccess.get_file_as_string(_save.save_path))
	_save.load_game()
	_check("kayıt İngilizcede açılıyor", _game.kut == 321)
	var file := ConfigFile.new()
	file.load(_ui.settings_path)
	_check("seçim ayarlara yazılıyor", file.get_value("language", "locale", "") == "en")
	_ui.set_language("xx")
	_check("bilinmeyen dil yok sayılır", _ui.language == "en")


func _test_keys() -> void:
	_ui.device = 0
	_check("klavye tuşları: %s" % _ui.fill("{jump}: Zıpla"), _ui.fill("{jump}: Zıpla") == "Space: Jump")
	var keys: Node = root.get_node("Keys")
	for device in 2:
		_ui.device = device
		var names := PackedStringArray()
		for action: StringName in keys.ACTIONS:
			var label: String = keys.label(action, device)
			names.append(label)
			_expect_english(label, "tuş %s" % action)
		print("      ", " · ".join(names))
	_ui.device = 0


func _test_main_menu() -> void:
	_ui.giris_seen = true
	change_scene_to_file(MENU)
	await _frames(20)
	var menu := current_scene
	await _look("ana_menu", menu)
	menu._ask(menu.ERASE, false)
	await _look("kayit_silinecek", menu)
	menu._ask(menu.SKIP, true)
	await _look("girisi_atla", menu)
	menu._ask_difficulty(false)
	for i in 3:
		menu.difficulty_buttons[i].grab_focus()
		await _look("zorluk_%d" % i, menu)
	menu.difficulty_panel.hide()
	menu._open_settings()
	for page in 3:
		menu.settings_menu.show_page(page)
		await _look(["ayar_ses", "ayar_goruntu", "ayar_kontroller"][page], menu.settings_menu)
	menu.settings_menu.show_page(1)
	var row: Button = menu.settings_menu.get_node("%LanguageButton")
	row.pressed.emit()
	_check("ayarlardan Türkçeye geçiliyor: %s" % row.text, _ui.language == "tr" and row.text.contains("Türkçe") and row.text.contains("Language"))
	row.pressed.emit()
	_check("ayarlardan İngilizceye dönülüyor: %s" % row.text, _ui.language == "en" and row.text.contains("English"))
	menu.settings_menu.close()


func _test_level() -> void:
	change_scene_to_file(OBA)
	await _frames(20)
	var level := current_scene
	for node in level.get_children():
		if "preload_reach" in node:
			node.set_physics_process(false)
	await root.get_node("ScreenFade")._wait_running()
	level.player.input_locked = true
	await _look("oyun", level.hud)
	for device in 2:
		_ui.device = device
		_ui.device_changed.emit()
		var tag: String = ["", "_gamepad"][device]
		level.pause_menu.open()
		await _look("duraklat" + tag, level.pause_menu)
		level.pause_menu.close()
		await _heybe(level, tag)
		await _guide(level)
	_ui.device = 0
	_ui.device_changed.emit()
	level.rest_menu.open(level.player)
	await _look("dinlenme", level.rest_menu)
	level.rest_menu.close()
	for path: String in ["res://scenes/npcs/bezirgan/bezirgan.tscn", "res://scenes/npcs/tarkan/tarkan.tscn"]:
		var keeper: Node = load(path).instantiate()
		level.add_child(keeper)
		await _frames(2)
		if path.contains("tarkan"):
			keeper.menu.open(keeper, level.player)
		else:
			keeper.menu.open(keeper)
		for button: Button in keeper.menu.buttons():
			button.grab_focus()
			await _look("bezirgan" if path.contains("bezirgan") else "demirci", keeper.menu)
		keeper.menu.close()
		keeper.queue_free()
	await _riddles(level)
	_all_maps()
	level.map_screen.open()
	for i in level.map_screen.stops().size():
		level.map_screen.select(i)
		await _look("harita_%d" % i if i % 6 == 0 else "", level.map_screen)
	level.map_screen.close()
	await _subtitles(level)
	await _boss_names(level)


## İpucu kutusu menünün, boss adının ve ara sahnenin üstüne binmez; iki dilde de. Kapanınca geri gelir.
func _test_tips() -> void:
	var level := current_scene
	level.player.input_locked = false
	var note := _source("Kut: ölenden")
	var shop: Node = load("res://scenes/npcs/bezirgan/bezirgan.tscn").instantiate()
	var smith: Node = load("res://scenes/npcs/tarkan/tarkan.tscn").instantiate()
	var weaver: Node = load("res://scenes/npcs/yayuci/yayuci.tscn").instantiate()
	for keeper: Node in [shop, smith, weaver]:
		level.add_child(keeper)
	for lesson: Node in level.find_children("*", "Node", true, false):
		if "jar_reach" in lesson:
			lesson.process_mode = Node.PROCESS_MODE_DISABLED
	var menus := {
		bezirgan_ipucu = [shop.menu.open.bind(shop), shop.menu.close],
		demirci_ipucu = [smith.menu.open.bind(smith, level.player), smith.menu.close],
		yayuci_ipucu = [weaver.menu.open.bind(weaver.questions), weaver.menu.close],
		dinlenme_ipucu = [level.rest_menu.open.bind(level.player), level.rest_menu.close],
		harita_ipucu = [level.map_screen.open, level.map_screen.close],
		duraklat_ipucu = [level.pause_menu.open, level.pause_menu.close],
	}
	for language: String in ["tr", "en"]:
		_ui.set_language(language)
		level.hud.hide_title()
		level.guide.note = note
		var box: Control = level.guide._box
		await _frames(40)
		_check("%s: ipucu oyunda görünüyor: %s" % [language, level.guide._label.text], box.is_visible_in_tree() and box.modulate.a > 0.9 and level.guide._label.text == _ui.fill(note))
		for id: String in menus:
			menus[id][0].call()
			await process_frame
			_check("%s: %s menünün üstünde değil" % [language, id], paused and not box.is_visible_in_tree())
			if not _shots.is_empty():
				await _frames(20)
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("%s/%s_%s.png" % [_shots, id, language])
			menus[id][1].call()
			await _frames(3)
			_check("%s: %s kapanınca ipucu geri geliyor" % [language, id], not paused and box.is_visible_in_tree())
		for full: bool in [false, true]:
			var intro: Node = load("res://scenes/ui/boss_intro.tscn").instantiate()
			level.add_child(intro)
			intro.play(level.player, level.player, null, "Albastı", "Umay'ın bıraktığı boşlukta", full, 0.6)
			await process_frame
			_check("%s: boss adında ipucu gizli (%s giriş)" % [language, "tam" if full else "kısa"], not box.is_visible_in_tree())
			await intro.tree_exited
			await _frames(3)
			_check("%s: boss adından sonra ipucu geri geliyor" % language, box.is_visible_in_tree())
		level.hud.set_cinematic(true)
		await process_frame
		_check("%s: ara sahnede ipucu gizli" % language, not box.is_visible_in_tree())
		level.hud.set_cinematic(false)
		await _frames(2)
	level.guide.note = ""
	await _test_queue(level.hud)


## Art arda alınan eşyaların sözleri sırayla, okunacak kadar kalır; başka bir söz sırayı boşaltır.
func _test_queue(hud: Node) -> void:
	var label: Label = hud.subtitle_label
	var first := _source("Boyun azığından bir tulum")
	var second := _source("Yaraya basılır, kanı durdurur")
	hud.subtitle_label.hide()
	hud.queue_subtitle(first)
	await _frames(30)
	hud.queue_subtitle(second)
	hud.queue_subtitle(first)
	await _frames(120)
	_check("ilk eşyanın sözü silinmiyor", label.text == first)
	await _frames(300)
	_check("ikincinin sözü ardından geliyor", label.text == second and label.visible)
	hud.show_subtitle(second)
	await _frames(480)
	_check("yeni söz bekleyenleri boşaltıyor", not label.visible)


## Haritada her yer görülmüş, her ağaç bilinir olsun.
func _all_maps() -> void:
	var world: Resource = load("res://data/world_map.tres")
	for region: Dictionary in world.regions:
		var seen := {}
		for id: String in region.trees:
			for chunk: int in load("res://scenes/ui/world_map.gd").chunks_around(region.trees[id]):
				seen[chunk] = true
		_game.seen[region.id] = seen
		for id: String in region.posts:
			_game.set_flag("kazik:%s" % id)
		if not region.boss.is_empty():
			_game.set_flag("%s:%s" % [region.boss.level, region.boss.id])


func _heybe(level: Node, tag: String) -> void:
	var heybe: Node = level.get_node("Heybe")
	var player: Node = level.player
	for item: Resource in heybe.goods + player.weapons + player.armors + player.talismans + player.spells:
		if "flag" in item and not item.flag.is_empty():
			_game.set_flag(item.flag)
		elif not item.save_flag().is_empty():
			_game.set_flag(item.save_flag())
		if "max_carry" in item:
			_game.add_goods(item.id, 1, item.max_carry)
	heybe.open()
	for tab in 5:
		heybe.show_tab(tab)
		for i in heybe.items.size():
			heybe.select(i)
			await _look("heybe_%d%s" % [tab, tag] if i == 1 else "", heybe)
			if "completed" in heybe.items[i] and heybe.items[i].completed != null:
				heybe._show_details(heybe.items[i].completed)
				await _look("", heybe)
	heybe.close()


## Eşya rehberinin kurduğu bütün adımlar tek satırda ekrana sığmalı.
func _guide(level: Node) -> void:
	for start: String in ["{inventory}: Heybe'yi aç", "Kökleri yalnız kam davulu", "Demir Asa gerek", "Çalınan Can gerek", "Taşın öbür yarısı gerek", "Bu ocağı yalnız Alazlama"]:
		_one_line("rehber", _ui.fill(_source(start)), 11, 440.0)
	var lessons := load("res://scenes/levels/oba/oba_dersleri.gd") as GDScript
	for name: StringName in lessons.get_script_constant_map():
		var value: Variant = lessons.get_script_constant_map()[name]
		if value is String and " " in value:
			_one_line("oba dersi", _ui.fill(value), 11, 440.0)
	await _frames(1)


## Başı verilen Türkçe sözün tamamı.
func _source(start: String) -> String:
	for key in TranslationServer.get_translation_object("en").get_message_list():
		if key.begins_with(start):
			return key
	_check("böyle bir söz var: %s" % start, false)
	return ""


func _riddles(level: Node) -> void:
	var weaver: Node = load("res://scenes/npcs/yayuci/yayuci.tscn").instantiate()
	level.add_child(weaver)
	await _frames(2)
	weaver.menu.open(weaver.questions)
	for i in weaver.questions.size():
		weaver.menu._index = i
		weaver.menu._show_question()
		await _look("yayuci_%d" % i, weaver.menu)
	weaver.menu.close()
	weaver.queue_free()


## Bütün altyazılar en çok iki satır, öğretici yazılar tek satır.
func _subtitles(level: Node) -> void:
	var label: Label = level.hud.subtitle_label
	level.hud.show_subtitle(_source("Kutun gitti, tının duruyor."))
	await _frames(40)
	await _look("altyazi", level.hud)
	var texts := {}
	for path in _scenes("res://scenes/levels") + _scenes("res://scenes/npcs") + _scenes("res://scenes/bosses") + _scenes("res://scenes/objects"):
		var state: SceneState = (load(path) as PackedScene).get_state()
		for node in state.get_node_count():
			for i in state.get_node_property_count(node):
				var value: Variant = state.get_node_property_value(node, i)
				match state.get_node_property_name(node, i):
					&"line", &"late_line", &"early_line", &"second_missing_line", &"defeat_line", &"plea":
						texts[str(value)] = path
					&"lines", &"guide_lines", &"half_lines", &"joined_lines", &"oath_lines", &"greeting":
						for text: String in value:
							texts[text] = path
					&"text", &"prompt":
						if value is String and not value.is_empty() and path.contains("objects"):
							_expect_english(_ui.fill(value), path.get_file())
	for witness: Dictionary in load("res://scripts/story/taniklar.gd").LIST:
		texts[witness.kam] = "taniklar.gd"
		texts[witness.han] = "taniklar.gd"
	for source: String in ["res://scenes/levels/giris/giris_metni.gd", "res://scripts/story/tutanlar.gd", "res://scenes/levels/ilk_varis.gd",
			"res://scenes/bosses/tepegoz/tepegoz_arena.gd", "res://scenes/bosses/kara_kus/kara_kus_arena.gd"]:
		var constants := (load(source) as GDScript).get_script_constant_map()
		for name: StringName in constants:
			_gather(constants[name], texts, source)
	for name: String in ["LESSONS", "SUNSET_LESSONS"]:
		var lessons: Dictionary = load("res://scenes/levels/giris/giris_metni.gd").get(name)
		for lesson: Array in lessons.values():
			for device in 2:
				_ui.device = device
				_one_line("ipucu", _ui.fill(lesson[1]), 0, 432.0, label)
	_ui.device = 0
	for text: String in texts:
		if " " not in text and not text.ends_with("."):
			continue
		var shown: String = _ui.fill(text)
		_expect_english(shown, texts[text].get_file())
		label.text = shown
		if label.get_line_count() > MAX_LINES:
			_check("%s: iki satırı aşıyor: %s" % [texts[text].get_file(), shown], false)
	var longest := _source("Kırık Yay. Üst kolu")
	_check("uzun çeviri ekranda uzun kalır (%.1f sn)" % _ui.read_time(longest, 4.0), _ui.read_time(longest, 4.0) >= TranslationServer.translate(longest).length() / 18.0)
	_ui.language = "tr"
	_check("Türkçede süreler değişmez", _ui.read_time(longest, 4.0) == 4.0)
	_ui.language = "en"
	_check("altyazılar ölçüldü (%d)" % texts.size(), texts.size() > 350)
	label.text = ""


func _gather(value: Variant, into: Dictionary, source: String) -> void:
	if value is String and " " in value and not value.begins_with("res:"):
		into[value] = source
	elif value is Array:
		for part: Variant in value:
			_gather(part, into, source)
	elif value is Dictionary:
		for part: Variant in value.values():
			_gather(part, into, source)


## Boss girişleri, vedaları ve bölge adları kara şeridin içinde kalır.
func _boss_names(level: Node) -> void:
	var intro: Node = load("res://scenes/ui/boss_intro.tscn").instantiate()
	intro.process_mode = Node.PROCESS_MODE_DISABLED
	level.add_child(intro)
	if not _shots.is_empty():
		await _frames(400) # Önceki sözler sönsün
	await _frames(1)
	var count := 0
	for path in _scenes("res://scenes/bosses") + _scenes("res://scenes/levels"):
		var state: SceneState = (load(path) as PackedScene).get_state()
		for node in state.get_node_count():
			var found := {}
			for i in state.get_node_property_count(node):
				found[state.get_node_property_name(node, i)] = state.get_node_property_value(node, i)
			if found.has(&"victory_text"):
				_expect_english(_ui.title_case(found.victory_text), path.get_file())
			if not str(found.get(&"intro_epithet", "")).is_empty():
				count += 1
				intro.runes.texture = found.get(&"intro_runes")
				intro.title.text = _ui.title_case(NAMES.get(found.boss_id, "Azılı Domuz"))
				intro.epithet.text = found.intro_epithet
				intro.card.modulate.a = 1.0
				intro.bottom_bar.scale.y = 1.0
				await _look("boss_%d" % count, intro)
	_check("boss adları ölçüldü (%d)" % count, count >= 6)
	intro.queue_free()
	for file in DirAccess.get_files_at("res://data/enemies"): # Can barının yanındaki ad tokanın altına girmesin
		var stats: Resource = load("res://data/enemies/" + file)
		if stats.get(&"display_name") != null:
			_one_line("can barındaki ad", tr(stats.display_name), 0, level.hud.boss_name.size.x, level.hud.boss_name)
	var bar_health: Node = load("res://scripts/components/health_component.gd").new()
	bar_health.max_health = 100.0
	level.add_child(bar_health)
	level.hud.show_boss("Azılı Domuz", bar_health)
	await _look("can_bari", level.hud)
	level.hud.boss_panel.hide()
	for region: Dictionary in load("res://data/world_map.tres").regions:
		level.hud.show_title(region.name)
		await _look("", level.hud)
	level.hud.show_title("YAĞMALANMIŞ OBA")
	await _frames(60)
	await _look("bolge_adi", level.hud)


func _test_endings() -> void:
	for ending: String in ["alp", "kam", "han", "birakilan"]:
		var scene: Node = load("res://scenes/ui/son_sahnesi.tscn").instantiate()
		scene.ending = StringName(ending)
		if current_scene != null:
			current_scene.free()
		root.add_child(scene)
		for i in 1800: # Söz kendi sahnesinde, ekrandayken
			await process_frame
			if scene.line_panel.modulate.a > 0.99:
				break
		_check("son %s: söz sahnesinde görünüyor: %s" % [ending, scene.line_label.text], scene.line_panel.modulate.a > 0.99 and not scene.is_over)
		await _look("son_%s_soz" % ending, scene.line_panel)
		scene._show_tally()
		await _frames(130)
		await _look("son_%s" % ending, scene.get_node("%Center"))
		scene.queue_free()
		await _frames(2)
	var victory: Node = load("res://scenes/ui/victory_screen.tscn").instantiate()
	root.add_child(victory)
	await _frames(90)
	await _look("zafer", victory)
	paused = false
	victory.queue_free()
	var death: Node = load("res://scenes/ui/death_screen.tscn").instantiate()
	root.add_child(death)
	await _frames(2)
	await _look("", death)
	death.queue_free()


## Görünen her yazı İngilizce mi, kutusuna ve ekrana sığıyor mu? Ad verilirse görüntüsü de alınır.
func _look(shot: String, from: Node) -> void:
	await process_frame
	await process_frame
	_walk(from, shot if not shot.is_empty() else String(from.name))
	if not shot.is_empty() and not _shots.is_empty():
		await _frames(14)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/%s.png" % [_shots, shot])


func _walk(node: Node, where: String) -> void:
	if node is CanvasItem and not node.visible or node is CanvasLayer and not node.visible:
		return
	if node is Label or node is Button:
		var shown: String = node.atr(node.text) if node.can_auto_translate() else node.text
		if not shown.strip_edges().is_empty():
			_seen += 1
			if node.name != &"LanguageButton":
				_expect_english(shown, where)
			var box: Rect2 = node.get_global_rect()
			var needed: Vector2 = node.get_minimum_size()
			var is_scrolled := _in_scroll(node)
			if needed.x > box.size.x + 0.5 or needed.y > box.size.y + 0.5 and not is_scrolled:
				_check("%s: kutusuna sığmıyor: %s" % [where, shown], false)
			if not is_scrolled and not SCREEN.grow(0.5).encloses(box) :
				_check("%s: ekrandan taşıyor %s: %s" % [where, box, shown], false)
			if node is Button: # Satırın sağındaki sayı yazının üstüne binmesin
				var mark := node.get_children().filter(func(child: Node) -> bool: return child is Label and child.visible and not child.text.is_empty())
				for label: Label in mark:
					var font: Font = node.get_theme_font(&"font")
					var end: float = box.position.x + (node.icon.get_width() if node.icon != null else 0) + 14.0 + font.get_string_size(shown, 0, -1, node.get_theme_font_size(&"font_size")).x
					var start: float = label.get_global_rect().end.x - label.get_theme_font(&"font").get_string_size(label.text, 0, -1, label.get_theme_font_size(&"font_size")).x
					if end > start and label.horizontal_alignment == HORIZONTAL_ALIGNMENT_RIGHT:
						_check("%s: %s ile %s üst üste (%.0f > %.0f)" % [where, shown, label.text, end, start], false)
			if node is Label:
				if node.get_visible_line_count() < node.get_line_count():
					_check("%s: satırı kesiliyor: %s" % [where, shown], false)
				elif node.autowrap_mode == TextServer.AUTOWRAP_OFF and node.text_overrun_behavior != TextServer.OVERRUN_NO_TRIMMING:
					var font: Font = node.get_theme_font(&"font")
					if font.get_string_size(shown, 0, -1, node.get_theme_font_size(&"font_size")).x > box.size.x + 0.5:
						_check("%s: ucu kesiliyor: %s" % [where, shown], false)
	for child in node.get_children():
		_walk(child, where)


func _in_scroll(node: Node) -> bool:
	while node != null:
		if node is ScrollContainer:
			return true
		node = node.get_parent()
	return false


func _one_line(kind: String, text: String, size: int, limit: float, like: Label = null) -> void:
	_expect_english(text, kind)
	var font: Font = like.get_theme_font(&"font") if like != null else ThemeDB.get_project_theme().default_font
	var width := font.get_string_size(text, 0, -1, size if like == null else like.get_theme_font_size(&"font_size")).x
	if width > limit:
		_check("%s tek satıra sığmıyor (%.0f px): %s" % [kind, width, text], false)


func _expect_english(text: String, where: String) -> void:
	for word in _words(text):
		if word in _turkish:
			_check("%s: Türkçe kalmış [%s]: %s" % [where, word, text], false)
			return


func _scenes(folder: String) -> PackedStringArray:
	var found := PackedStringArray()
	for sub in ResourceLoader.list_directory(folder):
		if sub.ends_with("/"):
			found.append_array(_scenes(folder + "/" + sub.trim_suffix("/")))
		elif sub.ends_with(".tscn") and sub != "test_level.tscn":
			found.append(folder + "/" + sub)
	return found


func _frames(count: int) -> void:
	for i in count:
		await process_frame


func _check(label: String, passed: bool) -> void:
	print("%s  %s" % ["OK  " if passed else "HATA", label])
	_failures += int(not passed)
