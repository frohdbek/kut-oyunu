extends SceneTree
## Bölgeye ilk varış (OT-155): geçitten ilk girişte bir kez oynar, ad ve iz görünür, alp kilitli ama güvendedir;
## ikinci girişte, eski kayıtta gezilmiş bölgede, kazıkla ve ağaçta uyanınca oynamaz. Atlı gelen at üstünde kalır.

const EXITS := {
	"oba/mezar_yolu": "oba_mezar", "yazi/kurgan_yazisi": "oba_yazi", "orman/kara_orman": "mezar_orman",
	"magara/tepegoz_magarasi": "orman_magara", "yazi/ak_yazi": "magara_yazi", "bayterek/bayterek_dallari": "yazi_bayterek",
	"yer_ucu/yer_ucu": "kus_yerucu", "tamu/tamu": "yer_tamu",
}
var _failures := 0
var _game: Node


func _initialize() -> void:
	_run()


func _check(label: String, ok: bool, extra: Variant = "") -> void:
	print("  TAMAM  " if ok else "  HATA  ", label, "" if ok else " %s" % [extra])
	if not ok:
		_failures += 1


func _run() -> void:
	await process_frame
	root.get_node("UI").scenes_seen.clear() # Önceki koşudan kalan
	_game = root.get_node("GameManager")
	var save: Node = root.get_node("SaveManager")
	save.save_path = "user://test_ilk_varis.json"
	save.delete_save()
	save.load_game()
	_game.leave_giris()
	for path: String in EXITS:
		_game.start_travel(EXITS[path], 60.0, 2)
		var level: Node2D = await _open(path)
		await _frames(150)
		var scene := _scene(level)
		_check(path + ": sahne oynuyor, HUD gizli, alp kilitli", scene != null and not level.hud.visible and level.player.input_locked)
		if scene == null:
			level.queue_free()
			continue
		var from: Vector2 = level.player.global_position
		await _frames(120)
		var drift: float = level.player.camera.get_screen_center_position().distance_to(from)
		_check("  kamera manzarada (%.0f px)" % drift, drift > 240.0, drift)
		_check("  bölgenin sesi var", ResourceLoader.exists("res://assets/audio/sfx/varis_%s.wav" % path.get_file()))
		var frames := 270
		while _scene(level) != null and frames < 900:
			await physics_frame
			frames += 1
		await _frames(5)
		_check("  bitince her şey geri geliyor (%.1f sn)" % (frames / 60.0), not level.player.input_locked and level.hud.visible and frames < 780
				and level.player.camera.position_smoothing_enabled, frames)
		_check("  alp yerinde, canı aynı", level.player.global_position.distance_to(from) < 4.0 and level.player.health.current == 60.0, level.player.health.current)
		level.queue_free()
		await process_frame
	print("— bir kez")
	_game.start_travel("mezar_orman", 60.0, 2)
	await _expect("ikinci girişte oynamıyor", "orman/kara_orman", false)
	_game.clear_flag("varis:ak_yazi")
	_game.seen.erase("ak_yazi")
	await _expect("geçitsiz açılışta (ağaçta uyanma) oynamıyor", "yazi/ak_yazi", false)
	_game.start_travel("magara_yazi", 60.0, 2)
	await _expect("eski kayıtta gezilmiş bölgede oynamıyor", "yazi/ak_yazi", false)
	print("— atlı")
	root.get_node("UI").scenes_seen.clear()
	_game.set_flag("at:boz_at")
	_game.clear_flag("varis:kurgan_yazisi")
	_game.seen.clear()
	_game.start_travel("oba_yazi", 60.0, 2, true)
	var level: Node2D = await _open("yazi/kurgan_yazisi")
	await _frames(400)
	_check("atlı gelen de manzarayı görüyor", _scene(level) != null)
	await _frames(420)
	_check("sonra yine at üstünde ve serbest", level.player.horse != null and not level.player.input_locked)
	save.delete_save()
	print("SONUÇ: ", "BAŞARILI" if _failures == 0 else "%d HATA" % _failures)
	quit(_failures)


func _expect(label: String, path: String, plays: bool) -> void:
	var level: Node2D = await _open(path)
	await _frames(20)
	_check(label, (_scene(level) != null) == plays and level.player.input_locked == plays)
	level.queue_free()
	await process_frame


func _open(path: String) -> Node2D:
	var level: Node2D = load("res://scenes/levels/%s.tscn" % path).instantiate()
	root.add_child(level)
	current_scene = level
	await _frames(5)
	return level


func _scene(level: Node) -> Node:
	for child in level.get_children():
		if child.get_script() != null and str(child.get_script().resource_path).ends_with("ilk_varis.gd"):
			return child
	return null


func _frames(count: int) -> void:
	for i in count:
		await physics_frame
