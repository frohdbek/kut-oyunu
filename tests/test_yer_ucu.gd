extends SceneTree
## Yer Ucu testi: Kara Kuş'un bıraktığı bozkır. Kökün yanında ağaç ve kazık; ata binilir; doğuda uçurum.
## Kara Kuş yenilmeden yuvanın doğu kapısı kapalı, yenilince açık.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_yer_ucu.gd

const YER_UCU := "res://scenes/levels/yer_ucu/yer_ucu.tscn"
const BAYTEREK := "res://scenes/levels/bayterek/bayterek_dallari.tscn"

var _failures := 0


func _initialize() -> void:
	_run()


func _run() -> void:
	var game: Node = root.get_node("GameManager")
	var save: Node = root.get_node("SaveManager")
	save.save_path = "user://test_save.json"
	save.delete_save()
	save.load_game()
	var level: Node = load(YER_UCU).instantiate()
	root.add_child(level)
	await _frames(10)
	_check("bölüm adı", level.display_name == "YER UCU")
	var tree: Node2D = level.get_node("TreeYerUcu")
	_check("kökün yanında ağaç", tree.tree_id == "yer_ucu")
	var post: Node2D = level.get_node("PostYerUcu")
	_check("kazık Kazık Yolu listesinde", post.POSTS.has("yer_ucu") and post.POSTS["yer_ucu"][1] == YER_UCU)
	var zone: Node2D = level.get_node("HorseZone")
	_check("düzlüğün boyunca ata binilir", zone.contains(Vector2(200, 310)) and zone.contains(Vector2(3800, 310)))
	var tiles: TileMapLayer = level.get_node("Tiles")
	_check("hendek dörtnalda atlanır (5 karo)", tiles.get_cell_source_id(Vector2i(180, 20)) == -1 and tiles.get_cell_source_id(Vector2i(177, 20)) != -1)
	var staff: Node2D = level.get_node("DemirAsa")
	var at: Vector2 = staff.position
	var id: String = staff.goods.id
	level.player.respawn(at)
	await _frames(5)
	_check("Demir Asa doğu tümseğinin üstünde, alana geçiyor (OD2-15)", id == "demir_asa"
			and game.has_flag("esya:demir_asa") and level.player.is_on_floor() and absf(level.player.position.y - at.y) < 3.0)
	_check("alınınca adı görünüyor (OT-30)", level.hud.title_label.text == "Demir Asa" and level.hud.subtitle_label.text.begins_with("İlk kamın"))
	_check("doğuda uçurum duvarı", tiles.get_cell_source_id(Vector2i(252, 4)) != -1)
	level.queue_free()
	await _frames(2)
	var bayterek: Node = load(BAYTEREK).instantiate()
	root.add_child(bayterek)
	await _frames(10)
	var door: Node = bayterek.get_node("KaraKusArena/ExitDoor")
	_check("Kara Kuş yenilmeden doğu kapısı kapalı", not door.get_node("CollisionShape2D").disabled)
	bayterek.queue_free()
	await _frames(2)
	game.set_flag(BAYTEREK + ":kara_kus")
	bayterek = load(BAYTEREK).instantiate()
	root.add_child(bayterek)
	await _frames(10)
	door = bayterek.get_node("KaraKusArena/ExitDoor")
	_check("Kara Kuş yenilince doğu kapısı açık", door.get_node("CollisionShape2D").disabled)
	var exit: Node2D = bayterek.get_node("ExitToYerUcu")
	_check("kapının ardında Yer Ucu'na iniş", exit.exit_id == "kus_yerucu" and exit.position.x > door.global_position.x)
	# OD-24: yuvadan eşiğe kesintisiz, en çok birer karo inen bir dal uzanır
	var limb: TileMapLayer = bayterek.get_node("Tiles")
	var last := 16
	var walkable := true
	for x in range(78, 100):
		var row := 14
		while row < 30 and limb.get_cell_source_id(Vector2i(x, row)) == -1:
			row += 1
		walkable = walkable and row - last in [0, 1]
		last = row
	_check("yuvadan kök eşiğine yürünen dal var (OD-24)", walkable and bayterek.has_node("KokEsigi"))
	bayterek.queue_free()
	save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, passed: bool) -> void:
	print("%s  %s" % ["OK  " if passed else "HATA", label])
	_failures += int(not passed)
