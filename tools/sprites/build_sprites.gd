extends SceneTree
## Sprite sayfalarını ve SpriteFrames kaynaklarını üretir.
## Çalıştırma: godot --headless --path . -s res://tools/sprites/build_sprites.gd
## Sayfada her satır bir animasyondur; elle çizilmiş PNG aynı düzenle üstüne yazılabilir.

const Canvas := preload("res://tools/sprites/pixel_canvas.gd")
const Objects := preload("res://tools/sprites/objects.gd")
const OUTPUT := "res://assets/sprites/"

var _characters := {
	alp = "res://tools/sprites/alp.gd",
	kara_golge = "res://tools/sprites/kara_golge.gd",
	kalkanli_golge = "res://tools/sprites/kalkanli_golge.gd",
	abasi_okcu = "res://tools/sprites/abasi_okcu.gd",
	kara_kurt = "res://tools/sprites/kara_kurt.gd",
}


func _initialize() -> void:
	quit.call_deferred() # Bir betik hata verse de araç askıda kalmasın.
	for id: String in _characters:
		_build(id, load(_characters[id]).new())
	var objects := Objects.images()
	for id in objects:
		objects[id].save_png(OUTPUT + id + ".png")


func _build(id: String, rig: RefCounted) -> void:
	var animations: Dictionary = rig.animations()
	var columns := 0
	for animation: Dictionary in animations.values():
		columns = maxi(columns, animation.frames.size())
	var cell := Canvas.SIZE
	var sheet := Image.create_empty(columns * cell.x, animations.size() * cell.y, false, Image.FORMAT_RGBA8)
	var row := 0
	for animation: Dictionary in animations.values():
		for column: int in animation.frames.size():
			var frame: Image = rig.render(animation.frames[column])
			sheet.blit_rect(frame, Rect2i(Vector2i.ZERO, cell), Vector2i(column, row) * cell)
		row += 1
	sheet.save_png(OUTPUT + id + ".png")
	_write_frames(id, animations)
	print("%s: %d animasyon, %s px" % [id, animations.size(), sheet.get_size()])


func _write_frames(id: String, animations: Dictionary) -> void:
	var regions := ""
	var entries: Array[String] = []
	var row := 0
	for animation_name: String in animations:
		var animation: Dictionary = animations[animation_name]
		var frames: Array[String] = []
		for column: int in animation.frames.size():
			var region := "%s_%d" % [animation_name, column]
			var at := Vector2i(column, row) * Canvas.SIZE
			regions += "[sub_resource type=\"AtlasTexture\" id=\"%s\"]\natlas = ExtResource(\"sheet\")\nregion = Rect2(%d, %d, %d, %d)\n\n" % [
					region, at.x, at.y, Canvas.SIZE.x, Canvas.SIZE.y]
			frames.append("{\n\"duration\": 1.0,\n\"texture\": SubResource(\"%s\")\n}" % region)
		entries.append("{\n\"frames\": [%s],\n\"loop\": %s,\n\"name\": &\"%s\",\n\"speed\": %s\n}" % [
				", ".join(frames), animation.loop, animation_name, animation.fps])
		row += 1
	var file := FileAccess.open(OUTPUT + id + "_frames.tres", FileAccess.WRITE)
	file.store_string("[gd_resource type=\"SpriteFrames\" format=3]\n\n"
			+ "[ext_resource type=\"Texture2D\" path=\"%s%s.png\" id=\"sheet\"]\n\n" % [OUTPUT, id]
			+ regions + "[resource]\nanimations = [%s]\n" % ", ".join(entries))
