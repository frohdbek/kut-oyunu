extends SceneTree
## Ulu Arçura'nın göğsündeki kor yarığın her karedeki yerini data/enemies/ulu_arcura_yarik.tres içine yazar.
## Çizim değişince çalıştır: godot --headless --path . -s res://tools/sprites/ulu_arcura_yarik.gd

const OUTPUT := "res://data/enemies/ulu_arcura_yarik.tres"


func _initialize() -> void:
	var rig = load("res://tools/sprites/ulu_arcura.gd").new()
	var all: Dictionary = rig.all_animations()
	var points := SpritePoints.new()
	for animation: String in all:
		var track := PackedVector2Array()
		for pose: Dictionary in all[animation].frames:
			track.append((rig.heart_at(pose) * rig.zoom).round())
		points.frames[StringName(animation)] = track
	print("ulu_arcura_yarik: %d animasyon, %s" % [points.frames.size(), error_string(ResourceSaver.save(points, OUTPUT))])
	quit()
