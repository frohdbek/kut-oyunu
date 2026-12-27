extends SceneTree
## Metin testi: bölümlerdeki yankılar, yazıtlar, Asena'nın ve bezirganın sözleri iki satırı aşmıyor;
## Heybe'de hiçbir eşyanın açıklaması paneli ekrandan taşırmıyor.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_metin.gd

const LEVELS := "res://scenes/levels"
const MAX_LINES := 2 ## Söz şeridi 32 pikseldir

var _failures := 0
var _label: Label


func _initialize() -> void:
	_run()


func _run() -> void:
	var game: Node = root.get_node("GameManager")
	var save: Node = root.get_node("SaveManager")
	save.save_path = "user://test_save.json"
	save.delete_save()
	save.load_game()
	var level: Node = load("res://scenes/levels/yer_ucu/yer_ucu.tscn").instantiate()
	root.add_child(level)
	for node in level.get_children(): # Komşu bölümü arka planda yüklemesin: aşağıda hepsi art arda yükleniyor
		if "preload_reach" in node:
			node.set_physics_process(false)
	await _frames(5)
	_label = level.hud.subtitle_label
	level.hud.show_subtitle("…")
	await _frames(3)

	await root.get_node("ScreenFade")._wait_running() # İlk karede başlayan komşu yüklemesi bitsin: aynı anda elle yükleyince motor ara sıra kilitleniyordu
	var count := 0
	var texts := {}
	for path in _scenes(LEVELS) + _scenes("res://scenes/npcs") + _scenes("res://scenes/bosses"):
		var state: SceneState = (load(path) as PackedScene).get_state()
		for node in state.get_node_count():
			for i in state.get_node_property_count(node):
				var value: Variant = state.get_node_property_value(node, i)
				match state.get_node_property_name(node, i):
					&"line", &"late_line", &"early_line", &"second_missing_line", &"defeat_line", &"plea":
						texts[str(value)] = path
					&"lines", &"guide_lines", &"half_lines", &"joined_lines", &"oath_lines":
						for text: String in value:
							texts[text] = path
	for witness: Dictionary in load("res://scripts/story/taniklar.gd").LIST:
		texts[witness.kam] = "taniklar.gd"
		texts[witness.han] = "taniklar.gd"
	var giris := load("res://scenes/levels/giris/giris_metni.gd") as GDScript
	for name: StringName in giris.get_script_constant_map():
		var value: Variant = giris.get_script_constant_map()[name]
		if value is String:
			texts[value] = "giris_metni.gd"
	for line: String in giris.KOPUK_IP:
		texts[line] = "giris_metni.gd"
	for lesson: Array in giris.LESSONS.values() + giris.SUNSET_LESSONS.values(): # Öğretici yazı tek satırdır, kutusu ekranın %90'ını aşmaz
		var tip: String = root.get_node("UI").fill(lesson[1])
		var width := _label.get_theme_font(&"font").get_string_size(tip, 0, -1, _label.get_theme_font_size(&"font_size")).x
		_check("ipucu tek satır: %s" % tip, width < 432.0)
	for text: String in texts:
		count += 1
		_fits(text, texts[text].get_file())
	_check("bölümlerin sözleri ölçüldü (%d)" % count, count > 60)

	# Heybe: her eşya, panel ekrana sığmalı
	var heybe: Node = level.get_node("Heybe")
	var player: Node = level.player
	for item: Resource in heybe.goods + player.weapons + player.armors + player.talismans + player.spells:
		if "flag" in item and not item.flag.is_empty():
			game.set_flag(item.flag)
		elif not item.save_flag().is_empty():
			game.set_flag(item.save_flag())
		if "max_carry" in item:
			game.add_goods(item.id, 1, item.max_carry)
	heybe.open()
	var screen := root.get_visible_rect().size.y
	var seen := 0
	for tab in 5:
		heybe.show_tab(tab)
		for i in heybe.items.size():
			heybe.select(i)
			await process_frame
			await process_frame
			seen += 1
			if "completed" in heybe.items[i] and heybe.items[i].completed != null: # Tamamlanınca da sığmalı
				heybe._show_details(heybe.items[i].completed)
				await process_frame
				await process_frame
			var box: Rect2 = heybe.get_node("Center/Panel").get_global_rect()
			if box.position.y < 0.0 or box.end.y > screen:
				_check("%s Heybe'ye sığıyor (%.0f px)" % [heybe.items[i].display_name, box.size.y], false)
	var ui: Node = root.get_node("UI")
	for folder: String in ["items", "armors", "weapons", "talismans", "spells"]:
		for file: String in DirAccess.get_files_at("res://data/" + folder):
			var item: Resource = load("res://data/%s/%s" % [folder, file.trim_suffix(".remap")])
			if item == null or not "description" in item:
				continue
			if ui.title_case(item.display_name) != item.display_name:
				_check("adı başlık yazımında: %s" % item.display_name, false)
			var key := RegEx.create_from_string("\\b[A-Z] (basılı|tuşu|ile)")
			if key.search(item.description) != null or "  " in item.description:
				_check("%s: açıklamada elle yazılmış tuş ya da çift boşluk" % item.display_name, false)
	_check("Heybe'nin bütün eşyaları ekrana sığıyor (%d)" % seen, seen > 40)
	level.queue_free()
	save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _fits(text: String, where: String) -> void:
	_label.text = root.get_node("UI").fill(text)
	if _label.get_line_count() > MAX_LINES:
		_check("%s: iki satırı aşıyor: %s" % [where, text], false)


func _scenes(folder: String) -> PackedStringArray:
	var found := PackedStringArray()
	for sub in ResourceLoader.list_directory(folder):
		if sub.ends_with("/"):
			found.append_array(_scenes(folder + "/" + sub.trim_suffix("/")))
		elif sub.ends_with(".tscn"):
			found.append(folder + "/" + sub)
	return found


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, passed: bool) -> void:
	print("%s  %s" % ["OK  " if passed else "HATA", label])
	_failures += int(not passed)
