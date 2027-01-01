extends SceneTree
## Tanıtım videosunun yazıları: oyunun yazı tipiyle saydam PNG. Çıktı build/tanitim/yazi/4_<ad>_<dil>.png (1920×1080).
## Punto 1920 genişliğe göredir; telefonda okunsun diye hiçbir satır 60'ın altına inmez.

const TITLE := "res://assets/fonts/kut/title.tres"
const SPEECH := "res://assets/fonts/kut/speech.tres"
const MENU := "res://assets/fonts/kut/menu.tres"
const BONE := "efe3c8"
const GOLD := "e9b94e"
const SKY := "a9d8ee"

const TEXTS := { ## ad → satırlar: [söz, punto, orta yeri (0–1), renk, yazı tipi]
	soz1_en = [["Leave your body.", 150, 0.5, SKY, TITLE]],
	soz1_tr = [["Bedeninden çık.", 150, 0.5, SKY, TITLE]],
	soz2_en = [["Don't be gone long.", 150, 0.5, "d9604a", TITLE]],
	soz2_tr = [["Ama fazla oyalanma.", 150, 0.5, "d9604a", TITLE]],
	tur_en = [["A souls-like born of Turkic myth", 104, 0.16, BONE, TITLE]],
	tur_tr = [["Türk mitolojisinden bir souls-like", 104, 0.16, BONE, TITLE]],
	son_en = [["Free on Windows", 84, 0.475, BONE, TITLE], ["kuzgan-works.itch.io/kut", 104, 0.595, GOLD, MENU]],
	son_tr = [["Windows'ta ücretsiz", 84, 0.475, BONE, TITLE], ["kuzgan-works.itch.io/kut", 104, 0.595, GOLD, MENU]],
}


func _initialize() -> void:
	_run()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute("res://build/tanitim/yazi")
	for id: String in TEXTS:
		var view := SubViewport.new()
		view.size = Vector2i(1920, 1080)
		view.transparent_bg = true
		view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(view)
		if id.begins_with("son"): # Adres ağacın ve tuğun önünde de okunsun
			var shade := TextureRect.new()
			var gradient := GradientTexture2D.new()
			gradient.gradient = Gradient.new()
			gradient.gradient.offsets = [0.0, 0.3, 0.7, 1.0]
			gradient.gradient.colors = [Color(0.03, 0.02, 0.06, 0.0), Color(0.03, 0.02, 0.06, 0.8), Color(0.03, 0.02, 0.06, 0.8), Color(0.03, 0.02, 0.06, 0.0)]
			gradient.fill_to = Vector2(0, 1)
			shade.texture = gradient
			shade.position.y = 410
			shade.size = Vector2(1920, 340)
			view.add_child(shade)
		for line: Array in TEXTS[id]:
			var label := Label.new()
			label.text = line[0]
			label.add_theme_font_override(&"font", load(line[4]))
			label.add_theme_font_size_override(&"font_size", line[1])
			label.add_theme_color_override(&"font_color", Color(line[3]))
			label.add_theme_color_override(&"font_outline_color", Color(0.03, 0.02, 0.05, 0.9))
			label.add_theme_constant_override(&"outline_size", 22)
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			label.size = Vector2(1920, 240)
			label.position.y = 1080.0 * line[2] - 120.0
			view.add_child(label)
		for i in 4:
			await process_frame
		view.get_texture().get_image().save_png("res://build/tanitim/yazi/4_%s.png" % id)
		view.queue_free()
	quit()
