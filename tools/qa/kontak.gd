extends SceneTree
## Ekran karelerini 3 sütunlu tek resimde toplar (bakmayı kolaylaştırır): -- <klasör> → qa/kontak/<klasör>_<n>.png


func _initialize() -> void:
	for folder: String in OS.get_cmdline_user_args():
		var files := DirAccess.get_files_at("res://qa/ekran/" + folder)
		DirAccess.make_dir_recursive_absolute("res://qa/kontak")
		for page in ceili(files.size() / 9.0):
			var sheet := Image.create_empty(1920, 1080, false, Image.FORMAT_RGB8)
			for i in mini(9, files.size() - page * 9):
				var image := Image.new()
				image.load_png_from_buffer(FileAccess.get_file_as_bytes("res://qa/ekran/%s/%s" % [folder, files[page * 9 + i]]))
				image.convert(Image.FORMAT_RGB8)
				image.resize(636, 358, Image.INTERPOLATE_LANCZOS)
				sheet.blit_rect(image, Rect2i(0, 0, 636, 358), Vector2i(i % 3 * 640, i / 3 * 360))
			sheet.save_png("res://qa/kontak/%s_%d.png" % [folder, page])
			print("%s_%d: %s" % [folder, page, " | ".join(files.slice(page * 9, page * 9 + 9))])
	quit()
