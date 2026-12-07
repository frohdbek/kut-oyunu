extends SceneTree
## Arka plan resimlerini üretir.
## Çalıştırma: godot --headless --path . -s res://tools/environment/build_backdrop.gd (ardından --import)

const BACKDROPS: Array[GDScript] = [
	preload("res://tools/environment/backdrop.gd"),
	preload("res://tools/environment/forest_backdrop.gd"),
	preload("res://tools/environment/front_layers.gd"),
]


func _initialize() -> void:
	quit.call_deferred()
	for backdrop in BACKDROPS:
		var images: Dictionary[String, Image] = backdrop.images()
		for id in images:
			images[id].save_png("res://assets/backgrounds/%s.png" % id)
		print("Arka plan yazıldı: ", images.keys())
