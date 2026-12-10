extends SceneTree
## Tepegöz'ün gözünün her karedeki yerini data/enemies/tepegoz_eye.tres içine yazar.
## Çizim değişince çalıştır: godot --headless --path . -s res://tools/sprites/tepegoz_eye.gd

const OUTPUT := "res://data/enemies/tepegoz_eye.tres"


func _initialize() -> void:
	var rig = load("res://tools/sprites/tepegoz.gd").new()
	var all: Dictionary = rig.all_animations()
	var points := SpritePoints.new()
	for animation: String in all:
		var track := PackedVector2Array()
		for pose: Dictionary in all[animation].frames:
			track.append((rig.eye_point(pose) * rig.zoom).round())
		points.frames[StringName(animation)] = track
	print("tepegoz_eye: %d animasyon, %s" % [points.frames.size(), error_string(ResourceSaver.save(points, OUTPUT))])
	quit()
