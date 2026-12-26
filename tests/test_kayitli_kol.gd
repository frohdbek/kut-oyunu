extends SceneTree
## Çekilmiş kollar ve çözülmüş düğümler kayıttan açılınca bağladıkları nesneyi hatasız açar (OT-139).
## Kapak kolundan sonra sahneye giriyorsa kol onu hazır olmadan çağırıyordu.
## Oyun sınıflarının adı burada geçmez: test, otomatik yüklenenlerden önce derlenir.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_kayitli_kol.gd

const LEVELS := ["oba/yagmalanmis_oba", "oba/mezar_yolu", "yazi/kurgan_yazisi", "orman/kara_orman",
	"magara/tepegoz_magarasi", "yazi/ak_yazi", "bayterek/bayterek_dallari", "tamu/tamu", "yer_ucu/yer_ucu"]


class Errors extends Logger:
	var lines: PackedStringArray = []

	func _log_error(_function: String, file: String, line: int, code: String, rationale: String, _editor: bool, type: int, _traces: Array[ScriptBacktrace]) -> void:
		if type == ERROR_TYPE_SCRIPT:
			lines.append("%s:%d %s %s" % [file, line, code, rationale])


var _failures := 0


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	var errors := Errors.new()
	OS.add_logger(errors)
	var game := root.get_node("GameManager")
	var save := root.get_node("SaveManager")
	save.save_path = "user://test_kayitli_kol.json"
	save.delete_save()
	save.load_game()
	game.skip_boss_intros = true
	for path: String in LEVELS:
		var scene: PackedScene = load("res://scenes/levels/%s.tscn" % path)
		var level := await _open(scene)
		for node: Node in level.find_children("*", "", true, false):
			if "lever_id" in node or "seal_id" in node and "hold_time" in node and node.hold_time <= 0.0:
				game.set_flag(node._flag())
		await _close(level)
		errors.lines.clear()
		level = await _open(scene)
		_check("%s hatasız açılıyor %s" % [path, errors.lines], errors.lines.is_empty())
		for lever: Node in level.find_children("*", "", true, false):
			if "lever_id" in lever and lever.bound != null and "turf" in lever.bound:
				_check("%s: %s kapağı kayıtta görünmüyor" % [path, lever.name], lever.is_pulled and lever.bound.is_open and not lever.bound.turf.visible)
		await _close(level)
	save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _open(scene: PackedScene) -> Node:
	var level := scene.instantiate()
	root.add_child(level)
	for i in 8:
		await physics_frame
	return level


func _close(level: Node) -> void:
	level.queue_free()
	for i in 3:
		await process_frame


func _check(what: String, ok: bool) -> void:
	print("%s %s" % ["TAMAM" if ok else "HATA ", what])
	if not ok:
		_failures += 1
