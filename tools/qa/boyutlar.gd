extends SceneTree
## Karakter sayfalarının kare boyutu, duruşun piksel yüksekliği, normal map eşleşmesi, yazı tipinde eksik harfler → qa/boyutlar.txt
## Çalıştırma: godot --headless --path . -s res://tools/qa/boyutlar.gd


func _initialize() -> void:
	var out := PackedStringArray()
	for file in DirAccess.get_files_at("res://assets/sprites"):
		if file.ends_with("_frames.tres"):
			var frames: SpriteFrames = load("res://assets/sprites/" + file)
			var anim: StringName = &"Idle" if frames.has_animation(&"Idle") else frames.get_animation_names()[0]
			var texture := frames.get_frame_texture(anim, 0)
			var kind := ""
			var size := Vector2.ZERO
			var body := Rect2i()
			if texture is AtlasTexture:
				size = texture.region.size
				var atlas: Texture2D = texture.atlas
				kind = "normal" if atlas is CanvasTexture and atlas.normal_texture != null else "NORMALSİZ"
				var image: Image = (atlas.diffuse_texture if atlas is CanvasTexture else atlas).get_image()
				if image.is_compressed():
					image.decompress()
				body = image.get_region(Rect2i(texture.region)).get_used_rect()
			out.append("%s  kare %dx%d  %s  gövde %dx%d  alt %d  kaynak %s" % [file, size.x, size.y, anim, body.size.x, body.size.y, body.end.y, kind])
	for dir in ["res://assets/sprites", "res://assets/tiles"]:
		for file in DirAccess.get_files_at(dir):
			if not file.ends_with(".png") or file.ends_with("_n.png"):
				continue
			var normal := "%s/%s_n.png" % [dir, file.get_basename()]
			if not FileAccess.file_exists(normal):
				out.append("NORMAL YOK %s/%s" % [dir, file])
				continue
			var a := Image.load_from_file("%s/%s" % [dir, file])
			var b := Image.load_from_file(normal)
			if a.get_size() != b.get_size():
				out.append("NORMAL BOYU FARKLI %s %s / %s" % [file, a.get_size(), b.get_size()])
				continue
			var off := 0
			for y in a.get_height():
				for x in a.get_width():
					if (a.get_pixel(x, y).a > 0.5) != (b.get_pixel(x, y).a > 0.5):
						off += 1
			if off > 0:
				out.append("NORMAL BAYAT? %s farklı piksel %d" % [file, off])
	var font := ThemeDB.fallback_font
	for path in ["res://assets/ui_theme.tres"]:
		var theme: Theme = load(path)
		if theme.default_font != null:
			font = theme.default_font
	var missing := ""
	for c in FileAccess.get_file_as_string("res://qa/veri/karakterler.txt"):
		if not font.has_char(c.unicode_at(0)) and c.unicode_at(0) > 32:
			missing += c
	out.append("YAZI TİPİNDE OLMAYAN: '%s'" % missing)
	FileAccess.open("res://qa/boyutlar.txt", FileAccess.WRITE).store_string("\n".join(out))
	print("\n".join(out))
	quit()
