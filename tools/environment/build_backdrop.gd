extends SceneTree
## Arka plan resimlerini üretir.
## Çalıştırma: godot --headless --path . -s res://tools/environment/build_backdrop.gd (ardından --import)

const Backdrop := preload("res://tools/environment/backdrop.gd")


func _initialize() -> void:
	quit.call_deferred()
	var images := Backdrop.images()
	for id in images:
		images[id].save_png("res://assets/backgrounds/%s.png" % id)
	print("Arka plan yazıldı: ", images.keys())
