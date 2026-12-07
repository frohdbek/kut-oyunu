extends SceneTree
## Sprite sayfalarını ve SpriteFrames kaynaklarını üretir.
## Çalıştırma: godot --headless --path . -s res://tools/sprites/build_sprites.gd
## Yalnızca bazılarını üretmek için sona adlarını ekle: ... -- albasti tug
## Sayfada her satır bir animasyondur; elle çizilmiş PNG aynı düzenle üstüne yazılabilir.

const Objects := preload("res://tools/sprites/objects.gd")
const OUTPUT := "res://assets/sprites/"

var _characters := {
	alp = "res://tools/sprites/alp.gd",
	alp_balta = "res://tools/sprites/alp_balta.gd",
	alp_ruh = "res://tools/sprites/alp_ruh.gd",
	kara_golge = "res://tools/sprites/kara_golge.gd",
	kalkanli_golge = "res://tools/sprites/kalkanli_golge.gd",
	abasi_okcu = "res://tools/sprites/abasi_okcu.gd",
	kara_kurt = "res://tools/sprites/kara_kurt.gd",
	arcura = "res://tools/sprites/arcura.gd",
	albasti = "res://tools/sprites/albasti.gd",
	golge_klon = "res://tools/sprites/golge_klon.gd",
	asena = "res://tools/sprites/asena.gd",
}
var _props := {
	sacred_tree = "res://tools/environment/sacred_tree.gd",
	burnt_yurt = "res://tools/environment/burnt_yurt.gd",
	campfire = "res://tools/environment/campfire.gd",
	brazier = "res://tools/environment/brazier.gd",
	palisade = "res://tools/environment/palisade.gd",
	balbal = "res://tools/environment/balbal.gd",
	tug = "res://tools/environment/tug.gd",
	shortcut_gate = "res://tools/environment/shortcut_gate.gd",
	kut_pile = "res://tools/environment/kut_pile.gd",
	fog_gate = "res://tools/environment/fog_gate.gd",
	stump = "res://tools/environment/stump.gd",
	dark_pine = "res://tools/environment/dark_pine.gd",
	glow_mushrooms = "res://tools/environment/glow_mushrooms.gd",
	thorns = "res://tools/environment/thorns.gd",
	jaw_trap = "res://tools/environment/jaw_trap.gd",
	swinging_log = "res://tools/environment/swinging_log.gd",
	rotten_plank = "res://tools/environment/rotten_plank.gd",
	spikes = "res://tools/environment/spikes.gd",
	spirit_seal = "res://tools/environment/spirit_seal.gd",
	tin_relic = "res://tools/environment/tin_relic.gd",
	planted_axe = "res://tools/environment/planted_axe.gd",
}


func _initialize() -> void:
	quit.call_deferred() # Bir betik hata verse de araç askıda kalmasın.
	var wanted := OS.get_cmdline_user_args()
	for id: String in _characters:
		if wanted.is_empty() or id in wanted:
			_build(id, load(_characters[id]).new())
	for id: String in _props:
		if wanted.is_empty() or id in wanted:
			_build(id, load(_props[id]).new())
	var objects := Objects.images()
	for id in objects:
		objects[id].save_png(OUTPUT + id + ".png")


func _build(id: String, rig: RefCounted) -> void:
	var animations: Dictionary = rig.all_animations()
	var columns := 0
	for animation: Dictionary in animations.values():
		columns = maxi(columns, animation.frames.size())
	var cell: Vector2i = rig.frame_size
	var sheet := Image.create_empty(columns * cell.x, animations.size() * cell.y, false, Image.FORMAT_RGBA8)
	var glow_sheet: Image = null if rig.glow_colors.is_empty() else sheet.duplicate()
	var row := 0
	for animation: Dictionary in animations.values():
		for column: int in animation.frames.size():
			var frame: Image = rig.render(animation.frames[column])
			sheet.blit_rect(frame, Rect2i(Vector2i.ZERO, cell), Vector2i(column, row) * cell)
			if glow_sheet != null:
				glow_sheet.blit_rect(rig.render_glow(frame), Rect2i(Vector2i.ZERO, cell), Vector2i(column, row) * cell)
		row += 1
	sheet.save_png(OUTPUT + id + ".png")
	if sheet.get_size() != cell: # Tek karelik nesneye SpriteFrames gerekmez.
		_write_frames(id, animations, cell)
	if glow_sheet != null:
		glow_sheet.save_png(OUTPUT + id + "_glow.png")
		_write_frames(id + "_glow", animations, cell)
	print("%s: %d animasyon, %s px" % [id, animations.size(), sheet.get_size()])


func _write_frames(id: String, animations: Dictionary, cell: Vector2i) -> void:
	var regions := ""
	var entries: Array[String] = []
	var row := 0
	for animation_name: String in animations:
		var animation: Dictionary = animations[animation_name]
		var frames: Array[String] = []
		for column: int in animation.frames.size():
			var region := "%s_%d" % [animation_name, column]
			var at := Vector2i(column, row) * cell
			regions += "[sub_resource type=\"AtlasTexture\" id=\"%s\"]\natlas = ExtResource(\"sheet\")\nregion = Rect2(%d, %d, %d, %d)\n\n" % [
					region, at.x, at.y, cell.x, cell.y]
			frames.append("{\n\"duration\": 1.0,\n\"texture\": SubResource(\"%s\")\n}" % region)
		entries.append("{\n\"frames\": [%s],\n\"loop\": %s,\n\"name\": &\"%s\",\n\"speed\": %s\n}" % [
				", ".join(frames), animation.loop, animation_name, animation.fps])
		row += 1
	var file := FileAccess.open(OUTPUT + id + "_frames.tres", FileAccess.WRITE)
	file.store_string("[gd_resource type=\"SpriteFrames\" format=3]\n\n"
			+ "[ext_resource type=\"Texture2D\" path=\"%s%s.png\" id=\"sheet\"]\n\n" % [OUTPUT, id]
			+ regions + "[resource]\nanimations = [%s]\n" % ", ".join(entries))
