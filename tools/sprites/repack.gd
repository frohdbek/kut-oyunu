extends "res://tools/sprites/build_sprites.gd"
## Karakter sayfalarını yeniden çizmeden sıkı dizer: depodaki pikseller olduğu gibi kalır, yalnızca yerleri değişir.
## Çalıştırma: godot --headless --path . -s res://tools/sprites/repack.gd -- alp_uzun tepegoz (adsız çalışmaz)

func _initialize() -> void:
	quit.call_deferred()
	for id in OS.get_cmdline_user_args():
		_repack(id)


func _repack(id: String) -> void:
	var frames: SpriteFrames = load(OUTPUT + id + "_frames.tres")
	var layers: Array = ["", "_n", "_glow"].filter(func(layer: String) -> bool: return FileAccess.file_exists(OUTPUT + id + layer + ".png"))
	var sheets := {}
	for layer: String in layers:
		sheets[layer] = Image.load_from_file(OUTPUT + id + layer + ".png")
		sheets[layer].convert(Image.FORMAT_RGBA8)
	var glow: SpriteFrames = load(OUTPUT + id + "_glow_frames.tres") if "_glow" in layers else null
	var animations := {}
	var drawn: Array[Dictionary] = []
	var cell := Vector2i.ZERO
	for animation in frames.get_animation_names():
		var order: Array[int] = []
		var known := {}
		var first := drawn.size()
		for i in frames.get_frame_count(animation):
			var atlas := frames.get_frame_texture(animation, i) as AtlasTexture
			if glow != null and (glow.get_frame_texture(animation, i) as AtlasTexture).region != atlas.region:
				push_error("%s: parlayan katman başka dizili" % id)
				return
			if not known.has(atlas.region):
				known[atlas.region] = drawn.size() - first
				cell = Vector2i(atlas.get_size())
				var made := {}
				for layer: String in layers:
					var whole := Image.create_empty(cell.x, cell.y, false, Image.FORMAT_RGBA8)
					if layer == "_n":
						whole.fill(NormalMap.FLAT)
					whole.blit_rect(sheets[layer], Rect2i(atlas.region), Vector2i(atlas.margin.position))
					made[layer] = whole
				made.area = made[""].get_used_rect()
				if glow != null and made["_glow"].get_used_rect().has_area():
					made.area = made.area.merge(made["_glow"].get_used_rect())
				drawn.append(made)
			order.append(known[atlas.region])
		animations[String(animation)] = {order = order, first = first, count = drawn.size() - first,
				fps = frames.get_animation_speed(animation), loop = frames.get_animation_loop(animation)}
	_build_tight(id, animations, drawn, cell, layers)
