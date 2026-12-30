extends SceneTree
## OT-211: yolun dönemeci. Kamera iki yönde adım adım gezdirilir; ufuktaki nöbet yeri ve oba görünürken sıçramamalı,
## dönüşte aynı yerde olmalı, varınca kendi yerine ve boyuna oturmalı.

const STEP := 8.0
const HALF := 335.0 ## Yarım ekran ve parçanın kendi eni, px

var _failures := 0


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	var game := root.get_node("GameManager")
	game.skip_boss_intros = true
	root.get_node("SaveManager").save_path = "user://test_viraj.json"
	for flag in ["giris:basladi", "giris:gb", "giris:gb:acilis", "giris:gb:boz_at", "giris:gb:alisti", "giris:gb:domuz"]:
		game.set_flag(flag)
	var level: Node2D = load("res://scenes/levels/giris/gun_batimi.tscn").instantiate()
	root.add_child(level)
	current_scene = level
	for i in 5:
		await physics_frame
	level.get_node("Saat").distance = 0.93 # Dönemeç yolun sonundadır
	level.process_mode = Node.PROCESS_MODE_DISABLED
	for id in ["NobetYeri", "Saat"]:
		level.get_node(id).process_mode = Node.PROCESS_MODE_ALWAYS
	var camera := Camera2D.new()
	root.add_child(camera)
	camera.make_current()
	var there := await _sweep(level, camera, 3200.0, 320.0)
	var back := await _sweep(level, camera, 320.0, 3200.0)
	back.reverse()
	var worst := 0.0
	for i in there.size():
		worst = maxf(worst, there[i].distance_to(back[i]) if absf(there[i].x) < HALF else 0.0)
	_check("dönüşte ufuk aynı yerde (en büyük fark %.1f px)" % worst, worst < 2.0)
	var post: Node2D = level.get_node("NobetYeri").back
	await _look(camera, 320.0)
	_check("varınca nöbet yeri kendi yerinde ve boyunda", post.global_position.is_equal_approx(Vector2.ZERO) and is_equal_approx(post.scale.x, 1.0))
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _look(camera: Camera2D, x: float) -> void:
	camera.global_position = Vector2(x, 250)
	camera.force_update_scroll()
	await process_frame
	await process_frame


## x: ateşin, y: obanın ekran ortasından uzaklığı.
func _sweep(level: Node2D, camera: Camera2D, from: float, to: float) -> Array[Vector2]:
	var post: Node2D = level.get_node("NobetYeri").back
	var oba: Node2D = level.get_node("Saat").oba
	var seen: Array[Vector2] = []
	var post_jump := 0.0
	var oba_jump := 0.0
	var size_jump := 0.0
	var last_size := 0.0
	var x := from
	while (x - to) * signf(from - to) >= 0.0:
		await _look(camera, x)
		var at := Vector2((post.global_transform * Vector2(120, 320)).x - x, oba.global_position.x - x)
		if not seen.is_empty():
			var last: Vector2 = seen.back()
			if absf(at.x) < HALF or absf(last.x) < HALF:
				post_jump = maxf(post_jump, absf(at.x - last.x))
				size_jump = maxf(size_jump, absf(post.scale.x - last_size))
			if absf(at.y) < HALF or absf(last.y) < HALF:
				oba_jump = maxf(oba_jump, absf(at.y - last.y))
		seen.append(at)
		last_size = post.scale.x
		x += STEP * signf(to - from)
	_check("%s giderken nöbet yeri sıçramıyor (adımda en çok %.1f px, boy %.3f)" % ["batıya" if to < from else "doğuya", post_jump, size_jump], post_jump < 12.0 and size_jump < 0.02)
	_check("oba sıçramıyor (%.1f px)" % oba_jump, oba_jump < 12.0)
	return seen


func _check(what: String, passed: bool) -> void:
	print("%s %s" % ["TAMAM" if passed else "HATA ", what])
	if not passed:
		_failures += 1
