extends SceneTree
## Tanıtım videosunun yazıları: kalın Alegreya, adres Fira; saydam PNG. Çıktı build/tanitim/yazi/4_<ad>_<dil>.png (1920×1080)
## ve 4k_<ad>_<dil>.png (3840×2160).
## Punto 1920 genişliğe göredir; telefonda okunsun diye hiçbir satır 60'ın altına inmez.

const SPEECH := "res://assets/fonts/kut/speech.tres"
const MENU := "res://assets/fonts/kut/menu.tres"
const WEIGHT := 800 ## Alegreya'nın kalınlığı
const BONE := "efe3c8"
const GOLD := "e9b94e"
const SKY := "a9d8ee"

const TEXTS := { ## ad → satırlar: [söz, punto, orta yeri (0–1), renk, yazı tipi]
	soz1_en = [["Leave your body.", 168, 0.5, SKY, SPEECH]],
	soz1_tr = [["Bedeninden çık.", 168, 0.5, SKY, SPEECH]],
	soz2_en = [["Don't be gone long.", 168, 0.5, "d9604a", SPEECH]],
	soz2_tr = [["Ama fazla oyalanma.", 168, 0.5, "d9604a", SPEECH]],
	tur_en = [["A souls-like born of Turkic myth", 116, 0.16, BONE, SPEECH]],
	tur_tr = [["Türk mitolojisinden bir souls-like", 116, 0.16, BONE, SPEECH]],
	son_en = [["kuzgan-works.itch.io/kut", 96, 0.415, GOLD, MENU], ["Free on Windows", 84, 0.52, BONE, SPEECH]],
	son_tr = [["kuzgan-works.itch.io/kut", 96, 0.415, GOLD, MENU], ["Windows'ta ücretsiz", 84, 0.52, BONE, SPEECH]],
}


func _initialize() -> void:
	_run()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute("res://build/tanitim/yazi")
	var bold := (load(SPEECH) as FontVariation).duplicate() as FontVariation
	bold.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): WEIGHT}
	for id: String in TEXTS:
		for k: int in [1, 2]:
			var view := SubViewport.new()
			view.size = Vector2i(1920, 1080) * k
			view.transparent_bg = true
			view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
			root.add_child(view)
			for line: Array in TEXTS[id]:
				var label := Label.new()
				label.text = line[0]
				label.add_theme_font_override(&"font", bold if line[4] == SPEECH else load(line[4]))
				label.add_theme_font_size_override(&"font_size", line[1] * k)
				label.add_theme_color_override(&"font_color", Color(line[3]))
				label.add_theme_color_override(&"font_outline_color", Color(0.03, 0.02, 0.05, 0.9))
				label.add_theme_constant_override(&"outline_size", 22 * k)
				label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				label.size = Vector2(1920, 240) * k
				label.position.y = (1080.0 * line[2] - 120.0) * k
				view.add_child(label)
			for i in 4:
				await process_frame
			view.get_texture().get_image().save_png("res://build/tanitim/yazi/%s_%s.png" % ["4" if k == 1 else "4k", id])
			view.queue_free()
	quit()
