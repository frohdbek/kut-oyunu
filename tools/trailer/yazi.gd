extends SceneTree
## Tanıtım videosunun yazıları: oyunun yazı tipiyle saydam PNG. Çıktı build/tanitim/yazi/<ad>.png (1920×1080).

const TEXTS := { ## ad → [söz, punto (480×270'e göre), dikey yer, renk]
	agac = ["Bir ağaç kesildi.", 20, 0.945, "efe3c8"],
	kut = ["Kutun bedeninden koptu.", 20, 0.945, "efe3c8"],
	asena = ["Seni çağıran düşman değil, ataların.", 20, 0.945, "a9d8ee"],
	erlik = ["“Bana verileni aldım.”", 22, 0.945, "d9604a"],
	son = ["Türk mitolojisinden bir souls-like", 15, 0.42, "efe3c8"],
}


func _initialize() -> void:
	_run()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute("res://build/tanitim/yazi")
	for id: String in TEXTS:
		var view := SubViewport.new()
		view.size = Vector2i(1920, 1080)
		view.transparent_bg = true
		view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(view)
		var label := Label.new()
		label.text = TEXTS[id][0]
		label.add_theme_font_override(&"font", load("res://assets/fonts/grenze/title.tres" if id != "son" else "res://assets/fonts/grenze/body.tres"))
		label.add_theme_font_size_override(&"font_size", TEXTS[id][1] * 4)
		label.add_theme_color_override(&"font_color", Color(TEXTS[id][3]))
		label.add_theme_color_override(&"font_outline_color", Color(0, 0, 0, 0.75))
		label.add_theme_constant_override(&"outline_size", 14)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.size = Vector2(1920, 200)
		label.position.y = 1080.0 * TEXTS[id][2] - 100.0
		view.add_child(label)
		for i in 4:
			await process_frame
		view.get_texture().get_image().save_png("res://build/tanitim/yazi/%s.png" % id)
		view.queue_free()
	quit()
