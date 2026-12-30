extends SceneTree
## Albastı'nın üç formunda can ışıklarının ve uyarı parıltısının yerlerini data/enemies/albasti_noktalar_<form>.tres içine yazar.
## Çizim değişince çalıştır: godot --headless --path . -s res://tools/sprites/albasti_isik.gd

const RIGS: Array[String] = ["albasti_kambur", "albasti_dort", "albasti_sac"]


func _initialize() -> void:
	for i in RIGS.size():
		var rig: RefCounted = load("res://tools/sprites/%s.gd" % RIGS[i]).new()
		var all: Dictionary = rig.all_animations()
		var points: Resource = load("res://scenes/bosses/albasti/albasti_noktalari.gd").new()
		for id: String in all:
			var lights := PackedVector2Array()
			var glints := PackedVector2Array()
			var faces := PackedVector2Array()
			for pose: Dictionary in all[id].frames:
				for at: Vector2 in rig.lights_of(pose):
					lights.append(Vector2(at.x, at.y if pose.airborne else minf(at.y, -4.0)).round())
				faces.append(rig.face_at(pose).round())
				glints.append(rig.glint_of(pose, id).round())
			points.lights[StringName(id)] = lights
			points.faces[StringName(id)] = faces
			points.glints[StringName(id)] = glints
		points.count = rig.lights_of(rig.rest).size()
		print("%s: %d ışık, %s" % [RIGS[i], points.count, error_string(ResourceSaver.save(points, "res://data/enemies/albasti_noktalar_%d.tres" % (i + 1)))])
	quit()
