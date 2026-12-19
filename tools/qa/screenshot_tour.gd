extends SceneTree
## Ekran turu: her bölümü gerçek pencerede açar, zeminlerin üstünde yaklaşık 20 karoda bir durup ekranı kaydeder;
## sonra bossların formlarını ve arayüzü çeker. Çıktı: qa/ekran/<bölüm>/<sıra>_<x>_<y>.png
## Çalıştırma (headless DEĞİL): godot --path . -s res://tools/qa/screenshot_tour.gd
## Yalnızca bazıları: sona `-- oba orman boss arayuz`

const OUT := "res://qa/ekran/"
const STEP := 20 ## Duraklar arası, karo
const LEVELS := {
	oba = "res://scenes/levels/oba/yagmalanmis_oba.tscn", mezar = "res://scenes/levels/oba/mezar_yolu.tscn", kurgan = "res://scenes/levels/yazi/kurgan_yazisi.tscn",
	orman = "res://scenes/levels/orman/kara_orman.tscn", magara = "res://scenes/levels/magara/tepegoz_magarasi.tscn",
	ak_yazi = "res://scenes/levels/yazi/ak_yazi.tscn", bayterek = "res://scenes/levels/bayterek/bayterek_dallari.tscn",
	yer_ucu = "res://scenes/levels/yer_ucu/yer_ucu.tscn", tamu = "res://scenes/levels/tamu/tamu.tscn",
}
const ARENAS := {
	sari = ["oba", "SariArena"], albasti = ["mezar", "AlbastiArena"], yelbegen = ["orman", "YelbegenArena"], tepegoz = ["magara", "TepegozArena"],
	kara_kus = ["bayterek", "KaraKusArena"], erlik = ["tamu", "ErlikArena"],
}

var _game: Node
var _level: Node2D
var _player: CharacterBody2D


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	_game = root.get_node("GameManager")
	var save := root.get_node("SaveManager")
	save.save_path = "user://qa_save.json"
	save.delete_save()
	save.load_game()
	var only := OS.get_cmdline_user_args()
	_game.skip_boss_intros = true
	for id: String in LEVELS:
		if only.is_empty() or id in only:
			await _walk_level(id)
	for id: String in ARENAS:
		if only.is_empty() or "boss" in only or id in only:
			await _boss(id)
	if only.is_empty() or "arayuz" in only:
		await _ui()
	save.delete_save()
	print("TUR BITTI")
	quit()


func _open(id: String) -> void:
	_game.from_dict({})
	change_scene_to_file(LEVELS[id])
	await _wait(40)
	_level = current_scene
	_player = _level.player
	for node in _level.get_children(): # Geçide ışınlanan alp bölümden çıkmasın
		if node.scene_file_path.ends_with("level_exit.tscn"):
			node.queue_free()


func _wait(frames: int) -> void:
	for i in frames:
		await physics_frame


func _shot(path: String) -> void:
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute((OUT + path).get_base_dir())
	root.get_texture().get_image().save_png(OUT + path + ".png")


## Sütundaki, üstünde en az üç boş karo olan zeminler; birbirine yakın olanlardan üsttekiler atlanır.
func _floors(tiles: TileMapLayer, x: int) -> Array[int]:
	var rect := tiles.get_used_rect()
	var out: Array[int] = []
	var open := 3 if tiles.get_cell_source_id(Vector2i(x, rect.position.y)) < 0 else 0
	for y in range(rect.position.y, rect.end.y):
		var data := tiles.get_cell_tile_data(Vector2i(x, y))
		var solid := data != null and data.get_collision_polygons_count(0) > 0
		if not solid:
			open += 1
			continue
		if open >= 3:
			if not out.is_empty() and y - out[-1] < 9:
				out[-1] = y
			else:
				out.append(y)
		open = 0
	return out


func _walk_level(id: String) -> void:
	await _open(id)
	await _shot("%s/000_giris" % id)
	await _wait(200)
	var tiles: TileMapLayer = _level.get_node("Tiles")
	var rect := tiles.get_used_rect()
	var index := 0
	var total := 0
	for x in range(rect.position.x + 8, rect.end.x, STEP):
		for y in _floors(tiles, x):
			index += 1
			_player.respawn(Vector2(x, y) * 16.0 + Vector2(8, 0))
			_player.shelter(9.0)
			await _wait(26 if not _level.has_node("Katlar") else 110) # Katların göğü değişirken bekle
			_player.shelter(9.0)
			await _shot("%s/%03d_%d_%d" % [id, index, x, y])
			total += 1
	print("%s: %d kare" % [id, total])


func _boss(id: String) -> void:
	await _open(ARENAS[id][0])
	var arena: Node2D = _level.get_node(String(ARENAS[id][1]))
	var boss: CharacterBody2D = arena.get_node("Boss")
	_game.skip_boss_intros = false
	_player.respawn(arena.get_node("Trigger").global_position)
	_player.shelter(999.0)
	for i in 4:
		await _wait(45)
		await _shot("boss_%s/giris_%d" % [id, i])
	_game.skip_boss_intros = true
	await _wait(120)
	_player.shelter(999.0)
	await _fight(id, boss, "form1", 8)
	var forms := 3 if id in ["albasti", "erlik", "kara_kus"] else 1 if id == "sari" else 2
	for form in range(2, forms + 1):
		if id == "kara_kus":
			boss.health.take_damage(maxf(boss.health.current - boss.health.max_health * (0.65 if form == 2 else 0.32), 0.0))
			boss._begin_shift()
		elif id == "tepegoz":
			boss.health.current = boss.health.max_health * 0.5
			boss.state_machine.transition_to(&"Reel")
			await _wait(50)
			await _shot("boss_%s/sersem" % id)
			boss.phase = 2
			boss.state_machine.transition_to(&"PhaseShift")
		else:
			boss.phase = form
			if id != "yelbegen":
				boss.health.take_damage(maxf(boss.health.current - boss.health.max_health * (0.66 if form == 2 else 0.33), 0.0))
			boss.state_machine.transition_to(&"PhaseShift")
		for i in 4:
			await _wait(50)
			await _shot("boss_%s/gecis%d_%d" % [id, form, i])
		await _wait(160)
		await _fight(id, boss, "form%d" % form, 10)
	print("boss ", id)


func _fight(id: String, boss: Node2D, label: String, count: int) -> void:
	for i in count:
		if not is_instance_valid(boss):
			return
		_player.shelter(99.0)
		_player.health.heal(999.0)
		# Boss'un saldırı hazırlığını yakala; olmazsa süre dolunca çek
		for step in 150:
			await physics_frame
			if step > 20 and boss.hitbox.attack != null and boss.hitbox.windup_left() > 0.0 and boss.hitbox.windup_left() < 0.12:
				break
		var name: String = str(boss.state_machine.current.name)
		if boss.hitbox.attack != null:
			name += "_" + boss.hitbox.attack.resource_path.get_file().get_basename()
		await _shot("boss_%s/%s_%02d_%s" % [id, label, i, name])
		await _wait(30)


func _ui() -> void:
	change_scene_to_file("res://scenes/ui/main_menu.tscn")
	await _wait(120)
	await _shot("arayuz/01_ana_menu")
	current_scene._on_new_game_pressed() if root.get_node("SaveManager").has_save() else null
	await _wait(10)
	current_scene._open_settings()
	for page in 3:
		current_scene.settings_menu.show_page(page)
		await _wait(20)
		await _shot("arayuz/02_ayarlar_%d" % page)
	change_scene_to_file("res://scenes/ui/intro.tscn")
	for i in 7:
		await _wait(130)
		if current_scene == null or current_scene.scene_file_path != "res://scenes/ui/intro.tscn":
			break
		await _shot("arayuz/03_acilis_%d" % i)
	_game.skip_boss_intros = true
	await _wait(60)
	await _open("kurgan")
	_give_all()
	await _wait(200)
	_player.restore()
	await _wait(20)
	await _shot("arayuz/04_hud")
	var level_id := 0
	for tab in 5:
		_level.heybe.open()
		_level.heybe.show_tab(tab)
		await _wait(20)
		await _shot("arayuz/05_heybe_%d" % tab)
		for pick in [3, 7]:
			_level.heybe.select(pick)
			await _wait(8)
			await _shot("arayuz/05_heybe_%d_%d" % [tab, pick])
	_level.heybe.close()
	for region in _level.map_screen.WORLD.regions:
		var all: Array[int] = []
		for cy in range(0, 40):
			for cx in range(0, 64):
				all.append(cy * WorldMap_ROW() + cx)
		_game.mark_seen(region.id, all)
	_level.map_screen.open()
	await _wait(60)
	await _shot("arayuz/06_harita_0")
	for i in range(1, 9):
		_level.map_screen._jump_region(1)
		await _wait(60)
		await _shot("arayuz/06_harita_%d" % i)
	_level.map_screen.close()
	await _wait(10)
	var post: Node2D = _level.get_node("PostTree")
	_level.map_screen.open_road(post)
	await _wait(60)
	await _shot("arayuz/07_kazik_yolu")
	_level.map_screen.close()
	_level.pause_menu.open()
	await _wait(20)
	await _shot("arayuz/08_duraklat")
	_level.pause_menu.close()
	_level.rest_menu.open(_player)
	await _wait(20)
	await _shot("arayuz/09_dinlenme")
	_level.rest_menu.close()
	var merchant: Node = _level.get_node("Bezirgan")
	_player.respawn(merchant.global_position)
	merchant.get_node("ShopMenu").open(merchant)
	await _wait(20)
	await _shot("arayuz/10_bezirgan")
	merchant.get_node("ShopMenu").close()
	_level.death_screen.play()
	await _wait(90)
	await _shot("arayuz/11_olum")
	await _open("magara")
	_give_all()
	var smith: Node = _level.get_node("TarkanUsta")
	_player.respawn(smith.global_position)
	await _wait(30)
	await _shot("arayuz/12_demirci_dunya")
	smith.get_node("SmithMenu").open(smith, _player)
	await _wait(20)
	await _shot("arayuz/12_demirci")
	smith.get_node("SmithMenu").close()


func WorldMap_ROW() -> int:
	return load("res://scenes/ui/world_map.gd").ROW


## Bütün eşyalar ve bolca Kut: uzun adlar ve dolu listeler taşar mı?
func _give_all() -> void:
	for list: Array in [_player.weapons, _player.armors, _player.talismans, _player.spells, _level.heybe.goods]:
		for item: Resource in list:
			if item.has_method(&"save_flag") and not item.save_flag().is_empty():
				_game.set_flag(item.save_flag())
			if "flag" in item and not str(item.flag).is_empty():
				_game.set_flag(item.flag)
			if "max_carry" in item:
				_game.add_goods(item.id, 9, item.max_carry)
	for id in ["oba_bozkir", "kurgan_bati", "kurgan_agac", "ak_bati", "ak_dogu", "yer_ucu"]:
		_game.set_flag("kazik:" + id)
	_game.set_flag("at:boz_at")
	_game.set_flag("kut_birligi")
	_game.add_kut(12345)
