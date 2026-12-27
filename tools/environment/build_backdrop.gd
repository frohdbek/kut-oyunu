extends SceneTree
## Arka plan resimlerini üretir. Uzak katmanlar burada, önceden bulanıklaştırılır; oyun sırasında bedeli yoktur.
## Çalıştırma: godot --headless --path . -s res://tools/environment/build_backdrop.gd (ardından --import); sona `-- tamu` eklenirse yalnızca adı onunla başlayanlar

const BACKDROPS: Array[GDScript] = [
	preload("res://tools/environment/backdrop.gd"),
	preload("res://tools/environment/forest_backdrop.gd"),
	preload("res://tools/environment/mountain_backdrop.gd"),
	preload("res://tools/environment/tamu_backdrop.gd"),
	preload("res://tools/environment/steppe_backdrop.gd"),
	preload("res://tools/environment/gun_batimi_ufuk.gd"),
	preload("res://tools/environment/yangin_ufuk.gd"),
	preload("res://tools/environment/bayterek_backdrop.gd"),
	preload("res://tools/environment/front_layers.gd"),
]
const SOFTNESS: Dictionary[String, float] = { ## Gauss genişliği, px; uzaktaki katman daha bulanık
	oba_clouds = 2.2, oba_mountains = 1.5, oba_ridge = 1.1, oba_steppe = 0.7,
	orman_sky = 2.5, orman_far = 2.4, orman_middle = 1.6, orman_near = 1.0, orman_fog = 2.5,
	magara_sky = 1.0, magara_far = 1.4, magara_middle = 0.9, magara_near = 0.5,
	yazi_gece_sky = 0.6, yazi_gece_far = 1.4, yazi_gece_near = 0.7, yazi_sabah_sky = 1.2, yazi_sabah_far = 1.6, yazi_sabah_near = 0.8,
	gb_dag = 0.7, gb_orta = 0.4, gb_orman = 0.35, gb_orman_on = 1.1, gun_batimi_far = 1.4, gun_batimi_near = 0.6,
	bayterek_bulut_sky = 1.3, bayterek_kaz_sky = 1.8, bayterek_ay_sky = 0.5, bayterek_gunes_sky = 0.9, bayterek_yuva_sky = 1.0,
	bayterek = 0.9, tamu_sky = 1.6, tamu_far = 1.5, tamu_middle = 0.9,
}


func _initialize() -> void:
	quit.call_deferred()
	var only := Array(OS.get_cmdline_user_args())
	for backdrop in BACKDROPS:
		var images: Dictionary[String, Image] = backdrop.images()
		for id in images:
			if not only.is_empty() and not only.any(func(prefix: String) -> bool: return id.begins_with(prefix)):
				continue
			if SOFTNESS.has(id):
				images[id] = _soften(images[id], SOFTNESS[id])
			images[id].save_png("res://assets/backgrounds/%s.png" % id)
		print("Arka plan yazıldı: ", images.keys())


## Yatayda başa döner, dikişi görünmez; saydam pikselin rengi kenara bulaşmaz.
func _soften(image: Image, sigma: float) -> Image:
	var size := image.get_size()
	var reach := ceili(sigma * 2.5)
	var weights: Array[float] = []
	var sum := 0.0
	for i in range(-reach, reach + 1):
		weights.append(exp(-i * i / (2.0 * sigma * sigma)))
		sum += weights[-1]
	var pixels: Array[Color] = []
	for y in size.y:
		for x in size.x:
			var color := image.get_pixel(x, y)
			pixels.append(Color(color.r * color.a, color.g * color.a, color.b * color.a, color.a))
	for step: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN]:
		var source := pixels.duplicate()
		for y in size.y:
			for x in size.x:
				var total := Color(0, 0, 0, 0)
				for i in weights.size():
					var at := Vector2i(x, y) + step * (i - reach)
					total += source[clampi(at.y, 0, size.y - 1) * size.x + posmod(at.x, size.x)] * weights[i]
				pixels[y * size.x + x] = total / sum
	var result := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	for y in size.y:
		for x in size.x:
			var color := pixels[y * size.x + x]
			if color.a > 0.001:
				result.set_pixel(x, y, Color(color.r / color.a, color.g / color.a, color.b / color.a, color.a))
	return result
