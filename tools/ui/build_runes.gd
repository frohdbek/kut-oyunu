extends SceneTree
## Boss adlarının Göktürk harfli yazısı: Old Turkic harfleri (Unicode 10C00–10C4F) yazı tipinden piksel piksel
## basılır, sağdan sola dizilir → assets/ui/runes/<ad>.png. Yazı tipi yalnızca bu araçta gerekir
## (Windows: Segoe UI Historic); oyun yalnızca PNG'leri kullanır.
## Çalıştırma: godot --headless --path . -s res://tools/ui/build_runes.gd

const FONT_PATHS := ["C:/Windows/Fonts/seguihis.ttf", "/usr/share/fonts/truetype/noto/NotoSansOldTurkic-Regular.ttf"]
const SIZE := 16
const GAP := 3
const COLOR := Color("c9a24a")
const SHADE := Color("3a1a12")

## Yazımlar: soldan sağa okunuş sırasıyla (mantıksal sıra); ekranda sağdan sola dizilir.
## y¹ 10C16, ıç 10C32, a 10C00, ı/i 10C03, o/u 10C06, ö/ü 10C07, b¹ 10C09, b² 10C0B, g² 10C0F, y² 10C18, z 10C14, n² 10C24,
## l¹ 10C1E, l² 10C20, p 10C2F, k² 10C1A, q 10C34, oq 10C38, r¹ 10C3A, r² 10C3C, s¹ 10C3D, ş 10C41, t¹ 10C43, t² 10C45
const WORDS := {
	albasti = [0x10C00, 0x10C1E, 0x10C09, 0x10C3D, 0x10C43, 0x10C03],
	sari_albasti = [0x10C3D, 0x10C00, 0x10C3A, 0x10C03, -1, 0x10C00, 0x10C1E, 0x10C09, 0x10C3D, 0x10C43, 0x10C03],
	yelbegen = [0x10C18, 0x10C20, 0x10C0B, 0x10C0F, 0x10C24],
	ulu_arcura = [0x10C06, 0x10C1E, 0x10C06, -1, 0x10C3A, 0x10C31, 0x10C06, 0x10C3A, 0x10C00],
	tepegoz = [0x10C45, 0x10C2F, 0x10C0F, 0x10C07, 0x10C14],
	kara_kus = [0x10C34, 0x10C3A, 0x10C00, -1, 0x10C38, 0x10C06, 0x10C41],
	domuz = [0x10C43, 0x10C06, 0x10C2D, 0x10C06, 0x10C14], ## toŋuz
	yayuci = [0x10C16, 0x10C00, 0x10C16, 0x10C06, 0x10C32, 0x10C03], ## yayuçı
	erlik = [0x10C00, 0x10C3C, 0x10C20, 0x10C03, 0x10C1A],
}


func _initialize() -> void:
	var font := FontFile.new()
	var loaded := false
	for path: String in FONT_PATHS:
		if FileAccess.file_exists(path) and font.load_dynamic_font(path) == OK:
			loaded = true
			break
	if not loaded:
		push_error("Old Turkic yazı tipi bulunamadı")
		quit(1)
		return
	font.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	font.hinting = TextServer.HINTING_NONE
	var only: PackedStringArray = OS.get_cmdline_user_args()
	for id: String in WORDS:
		if not only.is_empty() and id not in only:
			continue
		var image := _render(font, WORDS[id])
		image.save_png("res://assets/ui/runes/%s.png" % id)
		print("runes/%s: %s px" % [id, image.get_size()])
	quit()


func _render(font: FontFile, codes: Array) -> Image:
	var ts := TextServerManager.get_primary_interface()
	var rid: RID = font.get_rids()[0]
	var size := Vector2i(SIZE, 0)
	var glyphs: Array[Image] = []
	var offsets: Array[Vector2] = []
	var advances: Array[float] = []
	for code: int in codes:
		if code < 0: # Sözcük arası: Göktürk yazısında iki nokta
			var colon := Image.create(3, 12, false, Image.FORMAT_RGBA8)
			colon.fill_rect(Rect2i(1, 3, 1, 1), Color.WHITE)
			colon.fill_rect(Rect2i(1, 8, 1, 1), Color.WHITE)
			glyphs.append(colon)
			offsets.append(Vector2(0, -12))
			advances.append(3.0)
			continue
		var index := ts.font_get_glyph_index(rid, SIZE, code, 0)
		ts.font_render_glyph(rid, size, index)
		var texture := ts.font_get_glyph_texture_idx(rid, size, index)
		var uv := ts.font_get_glyph_uv_rect(rid, size, index)
		var sheet := ts.font_get_texture_image(rid, size, texture)
		var glyph := Image.create(maxi(int(uv.size.x), 1), maxi(int(uv.size.y), 1), false, Image.FORMAT_RGBA8)
		if sheet != null and uv.size.x > 0:
			sheet.convert(Image.FORMAT_RGBA8)
			glyph.blit_rect(sheet, Rect2i(uv), Vector2i.ZERO)
		glyphs.append(glyph)
		offsets.append(ts.font_get_glyph_offset(rid, size, index))
		advances.append(ts.font_get_glyph_advance(rid, SIZE, index).x)
	var ascent := ts.font_get_ascent(rid, SIZE)
	var height := int(ascent + ts.font_get_descent(rid, SIZE)) + 2
	var width := 2
	for i in glyphs.size():
		width += int(maxf(advances[i], glyphs[i].get_width())) + GAP
	var image := Image.create(width, height, false, Image.FORMAT_RGBA8)
	# Sağdan sola: ilk harf en sağda
	var x := width - 1
	for i in glyphs.size():
		var step := int(maxf(advances[i], glyphs[i].get_width()))
		x -= step + GAP
		var glyph := glyphs[i]
		var top := int(ascent + offsets[i].y)
		for gy in glyph.get_height():
			for gx in glyph.get_width():
				var value := maxf(glyph.get_pixel(gx, gy).a, glyph.get_pixel(gx, gy).r) if glyph.get_pixel(gx, gy).a > 0.0 else 0.0
				if value < 0.5:
					continue
				var at := Vector2i(x + gx + int(offsets[i].x), top + gy)
				if at.x + 1 < width and at.y + 1 < height:
					if image.get_pixelv(at + Vector2i(1, 1)).a == 0.0:
						image.set_pixelv(at + Vector2i(1, 1), SHADE)
				if at.x >= 0 and at.x < width and at.y >= 0 and at.y < height:
					image.set_pixelv(at, COLOR)
	return image
