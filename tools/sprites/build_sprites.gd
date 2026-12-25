extends SceneTree
## Sprite sayfalarını, normal map'lerini (<ad>_n.png) ve SpriteFrames kaynaklarını üretir.
## Çalıştırma: godot --headless --path . -s res://tools/sprites/build_sprites.gd
## Yalnızca bazılarını üretmek için sona adlarını ekle: ... -- albasti tug
## Sayfada her animasyon bitişik bir şerittir; yerleri <ad>_frames.tres içindedir, elle çizilmiş PNG aynı düzenle üstüne yazılabilir.

const Objects := preload("res://tools/sprites/objects.gd")
const NormalMap := preload("res://tools/normal_map.gd")
const OUTPUT := "res://assets/sprites/"
const EDGE := 4 ## Karenin yanlarında bırakılan boşluk: çevre çizgisi ve kenar ışığı komşu piksele bakar
const LIT := "diffuse_texture = ExtResource(\"sheet\")\nnormal_texture = ExtResource(\"normal\")\n"

var _characters := {
	alp = "res://tools/sprites/alp.gd",
	alp_balta = "res://tools/sprites/alp_balta.gd",
	alp_mizrak = "res://tools/sprites/alp_mizrak.gd",
	alp_comak = "res://tools/sprites/alp_comak.gd",
	alp_yay = "res://tools/sprites/alp_yay.gd",
	alp_yay_kuyak = "res://tools/sprites/alp_yay_kuyak.gd",
	alp_yay_abasi = "res://tools/sprites/alp_yay_abasi.gd",
	alp_yay_golge = "res://tools/sprites/alp_yay_golge.gd",
	alp_comak_kuyak = "res://tools/sprites/alp_comak_kuyak.gd",
	alp_comak_abasi = "res://tools/sprites/alp_comak_abasi.gd",
	alp_comak_golge = "res://tools/sprites/alp_comak_golge.gd",
	alp_mizrak_kuyak = "res://tools/sprites/alp_mizrak_kuyak.gd",
	alp_kuyak = "res://tools/sprites/alp_kuyak.gd",
	alp_abasi = "res://tools/sprites/alp_abasi.gd",
	alp_balta_abasi = "res://tools/sprites/alp_balta_abasi.gd",
	alp_mizrak_abasi = "res://tools/sprites/alp_mizrak_abasi.gd",
	alp_golge = "res://tools/sprites/alp_golge.gd",
	alp_balta_golge = "res://tools/sprites/alp_balta_golge.gd",
	alp_mizrak_golge = "res://tools/sprites/alp_mizrak_golge.gd",
	alp_balta_kuyak = "res://tools/sprites/alp_balta_kuyak.gd",
	alp_elbise = "res://tools/sprites/alp_elbise.gd",
	alp_balta_elbise = "res://tools/sprites/alp_balta_elbise.gd",
	alp_mizrak_elbise = "res://tools/sprites/alp_mizrak_elbise.gd",
	alp_comak_elbise = "res://tools/sprites/alp_comak_elbise.gd",
	alp_yay_elbise = "res://tools/sprites/alp_yay_elbise.gd",
	alp_gurz = "res://tools/sprites/alp_gurz.gd",
	alp_gurz_kuyak = "res://tools/sprites/alp_gurz_kuyak.gd",
	alp_gurz_abasi = "res://tools/sprites/alp_gurz_abasi.gd",
	alp_gurz_golge = "res://tools/sprites/alp_gurz_golge.gd",
	alp_gurz_elbise = "res://tools/sprites/alp_gurz_elbise.gd",
	alp_uzun = "res://tools/sprites/alp_uzun.gd",
	alp_uzun_once = "res://tools/sprites/alp_uzun_once.gd",
	alp_ruh = "res://tools/sprites/alp_ruh.gd",
	kara_golge = "res://tools/sprites/kara_golge.gd",
	kalkanli_golge = "res://tools/sprites/kalkanli_golge.gd",
	abasi_okcu = "res://tools/sprites/abasi_okcu.gd",
	kara_kurt = "res://tools/sprites/kara_kurt.gd",
	arcura = "res://tools/sprites/arcura.gd",
	ulu_arcura = "res://tools/sprites/ulu_arcura.gd",
	albasti = "res://tools/sprites/albasti.gd",
	sari_albasti = "res://tools/sprites/sari_albasti.gd",
	sari_teke = "res://tools/sprites/sari_teke.gd",
	golge_klon = "res://tools/sprites/golge_klon.gd",
	uzut = "res://tools/sprites/uzut.gd",
	kormos = "res://tools/sprites/kormos.gd",
	sigitci = "res://tools/sprites/sigitci.gd",
	ocak_iyesi = "res://tools/sprites/ocak_iyesi.gd",
	tilki = "res://tools/sprites/tilki.gd",
	kuzgun = "res://tools/sprites/kuzgun.gd",
	tugrul = "res://tools/sprites/tugrul.gd",
	kara_kiz = "res://tools/sprites/kara_kiz.gd",
	hollotuk = "res://tools/sprites/hollotuk.gd",
	pura = "res://tools/sprites/pura.gd",
	tiyin = "res://tools/sprites/tiyin.gd",
	abirga = "res://tools/sprites/abirga.gd",
	kara_kus = "res://tools/sprites/kara_kus.gd",
	kara_kus_firtina = "res://tools/sprites/kara_kus_firtina.gd",
	kara_kus_tutulma = "res://tools/sprites/kara_kus_tutulma.gd",
	yelbegen = "res://tools/sprites/yelbegen.gd",
	yelbegen_yarali = "res://tools/sprites/yelbegen_yarali.gd",
	kesik_bas = "res://tools/sprites/kesik_bas.gd",
	asena = "res://tools/sprites/asena.gd",
	at = "res://tools/sprites/at.gd",
	kazanci = "res://tools/sprites/kazanci.gd",
	alp_sis = "res://tools/sprites/alp_sis.gd",
	alp_sis_kuyak = "res://tools/sprites/alp_sis_kuyak.gd",
	alp_sis_abasi = "res://tools/sprites/alp_sis_abasi.gd",
	alp_sis_golge = "res://tools/sprites/alp_sis_golge.gd",
	alp_sis_elbise = "res://tools/sprites/alp_sis_elbise.gd",
	kazanci_bos = "res://tools/sprites/kazanci_bos.gd",
	asci_basi = "res://tools/sprites/asci_basi.gd",
	asci_basi_tek = "res://tools/sprites/asci_basi_tek.gd",
	asci_basi_bos = "res://tools/sprites/asci_basi_bos.gd",
	kemik_kalkanli = "res://tools/sprites/kemik_kalkanli.gd",
	kulakli = "res://tools/sprites/kulakli.gd",
	ors_kurbagasi = "res://tools/sprites/ors_kurbagasi.gd",
	kordoy = "res://tools/sprites/kordoy.gd",
	aldaci = "res://tools/sprites/aldaci.gd",
	kara_ulak = "res://tools/sprites/kara_ulak.gd",
	yek = "res://tools/sprites/yek.gd",
	yutpa = "res://tools/sprites/yutpa.gd",
	temir_kan = "res://tools/sprites/temir_kan.gd",
	temir_kan_2 = "res://tools/sprites/temir_kan_2.gd",
	temir_kan_1 = "res://tools/sprites/temir_kan_1.gd",
	temir_kan_0 = "res://tools/sprites/temir_kan_0.gd",
	cokmar = "res://tools/sprites/cokmar.gd",
	erlik = "res://tools/sprites/erlik.gd",
	erlik_kor = "res://tools/sprites/erlik_kor.gd",
	tepegoz = "res://tools/sprites/tepegoz.gd",
	tepegoz_kor = "res://tools/sprites/tepegoz_kor.gd",
	yilki = "res://tools/sprites/yilki.gd",
	yilki_kara = "res://tools/sprites/yilki_kara.gd",
	yaban_domuzu = "res://tools/sprites/yaban_domuzu.gd",
}
var _props := {
	sacred_tree = "res://tools/environment/sacred_tree.gd",
	ak_yurt = "res://tools/environment/ak_yurt.gd",
	burnt_yurt = "res://tools/environment/burnt_yurt.gd",
	arrow = "res://tools/environment/arrow.gd",
	arrow_kara = "res://tools/environment/arrow_kara.gd",
	feather = "res://tools/environment/feather.gd",
	campfire = "res://tools/environment/campfire.gd",
	brazier = "res://tools/environment/brazier.gd",
	palisade = "res://tools/environment/palisade.gd",
	curuk_kazik = "res://tools/environment/curuk_kazik.gd",
	tas_heykel = "res://tools/environment/tas_heykel.gd",
	tug = "res://tools/environment/tug.gd",
	shortcut_gate = "res://tools/environment/shortcut_gate.gd",
	kut_pile = "res://tools/environment/kut_pile.gd",
	fog_gate = "res://tools/environment/fog_gate.gd",
	stump = "res://tools/environment/stump.gd",
	sarkan_kok = "res://tools/environment/sarkan_kok.gd",
	kirik_davul = "res://tools/environment/kirik_davul.gd",
	dark_pine = "res://tools/environment/dark_pine.gd",
	glow_mushrooms = "res://tools/environment/glow_mushrooms.gd",
	thorns = "res://tools/environment/thorns.gd",
	jaw_trap = "res://tools/environment/jaw_trap.gd",
	swinging_log = "res://tools/environment/swinging_log.gd",
	rotten_plank = "res://tools/environment/rotten_plank.gd",
	spikes = "res://tools/environment/spikes.gd",
	spirit_seal = "res://tools/environment/spirit_seal.gd",
	root_bridge = "res://tools/environment/root_bridge.gd",
	calinan_can = "res://tools/environment/calinan_can.gd",
	tin_relic = "res://tools/environment/tin_relic.gd",
	planted_axe = "res://tools/environment/planted_axe.gd",
	planted_spear = "res://tools/environment/planted_spear.gd",
	planted_comak = "res://tools/environment/planted_comak.gd",
	fallen_yay = "res://tools/environment/fallen_yay.gd",
	fallen_kuyak = "res://tools/environment/fallen_kuyak.gd",
	hitching_post = "res://tools/environment/hitching_post.gd",
	bezirgan = "res://tools/environment/bezirgan.gd",
	yasli_kam = "res://tools/environment/yasli_kam.gd",
	lever = "res://tools/environment/lever.gd",
	tarkan = "res://tools/environment/tarkan.gd",
	reeds = "res://tools/environment/reeds.gd",
	boulder = "res://tools/environment/boulder.gd",
	rock_crack = "res://tools/environment/rock_crack.gd",
	stalactite = "res://tools/environment/stalactite.gd",
	bone_pile = "res://tools/environment/bone_pile.gd",
	kizgin_sis = "res://tools/environment/kizgin_sis.gd",
	kinsiz_kilic = "res://tools/environment/kinsiz_kilic.gd",
	tepegoz_resmi = "res://tools/environment/tepegoz_resmi.gd",
	asili_post = "res://tools/environment/asili_post.gd",
	dev_kaburga = "res://tools/environment/dev_kaburga.gd",
	at_iskeleti = "res://tools/environment/at_iskeleti.gd",
	cut_birch = "res://tools/environment/cut_birch.gd",
	stele = "res://tools/environment/stele.gd",
	tas_yigini = "res://tools/environment/tas_yigini.gd",
	keregu = "res://tools/environment/keregu.gd",
	root_gate = "res://tools/environment/root_gate.gd",
	devrik_kayin = "res://tools/environment/devrik_kayin.gd",
	kurgan_kapi = "res://tools/environment/kurgan_kapi.gd",
	kapak_tasi = "res://tools/environment/kapak_tasi.gd",
	kirik_zemin = "res://tools/environment/kirik_zemin.gd",
}


## Aynı betiğin türleri: ad → [betik, `kind`].
var _variants := {
	talim_kazigi = ["res://tools/environment/gun_batimi_props.gd", "talim"],
	at_kazigi = ["res://tools/environment/gun_batimi_props.gd", "at_kazigi"],
	sag_oba = ["res://tools/environment/gun_batimi_props.gd", "sag_oba"],
	kopuk_ip = ["res://tools/environment/gun_batimi_props.gd", "kopuk_ip"],
	balbal = ["res://tools/environment/balbal.gd", "0"],
	balbal_2 = ["res://tools/environment/balbal.gd", "1"],
	balbal_3 = ["res://tools/environment/balbal.gd", "2"],
	balbal_damgali = ["res://tools/environment/balbal.gd", "damgali"],
	balbal_bos = ["res://tools/environment/balbal.gd", "bos"],
	kirik_yazit = ["res://tools/environment/kirik_yazit.gd", "yarim"],
	kirik_yazit_tam = ["res://tools/environment/kirik_yazit.gd", "tam"],
	kir_yayik = ["res://tools/environment/breakables.gd", "yayik"],
	kir_tekerlek = ["res://tools/environment/breakables.gd", "tekerlek"],
	kir_besik = ["res://tools/environment/breakables.gd", "besik"],
	kir_as_kabi = ["res://tools/environment/breakables.gd", "as_kabi"],
	kir_kovan = ["res://tools/environment/breakables.gd", "kovan"],
	kir_kafa_kazik = ["res://tools/environment/breakables.gd", "kafa_kazik"],
	kir_kabuk_kova = ["res://tools/environment/breakables.gd", "kabuk_kova"],
	kir_curuf = ["res://tools/environment/breakables.gd", "curuf"],
	kir_yel_calisi = ["res://tools/environment/breakables.gd", "yel_calisi"],
	kir_sandik = ["res://tools/environment/breakables.gd", "sandik"],
	kir_comlek = ["res://tools/environment/breakables.gd", "comlek"],
	kir_kutuk = ["res://tools/environment/breakables.gd", "kutuk"],
	kir_mantar = ["res://tools/environment/breakables.gd", "mantar"],
	kir_kemik = ["res://tools/environment/breakables.gd", "kemik"],
	kir_kazan = ["res://tools/environment/breakables.gd", "kazan"],
	kir_dal = ["res://tools/environment/breakables.gd", "dal"],
	kir_yuva = ["res://tools/environment/breakables.gd", "yuva"],
	kir_kara_comlek = ["res://tools/environment/breakables.gd", "kara_comlek"],
	kir_kara_kup = ["res://tools/environment/breakables.gd", "kara_kup"],
	oba_yigini = ["res://tools/environment/rest_places.gd", "oba_yigini"],
	yuvali_cam = ["res://tools/environment/rest_places.gd", "yuvali_cam"],
	kutlu_pinar = ["res://tools/environment/rest_places.gd", "kutlu_pinar"],
	ardicli_mezar = ["res://tools/environment/rest_places.gd", "ardicli_mezar"],
	ak_kayin = ["res://tools/environment/rest_places.gd", "ak_kayin"],
	altin_kayin = ["res://tools/environment/rest_places.gd", "altin_kayin"],
	demir_kavak = ["res://tools/environment/rest_places.gd", "demir_kavak"],
	erlik_ocagi = ["res://tools/environment/tamu_props.gd", "ocak"],
	ocak_tas = ["res://tools/environment/tamu_props.gd", "ocak_tas"],
	ocak_alev = ["res://tools/environment/tamu_props.gd", "ocak_alev"],
	batan_tas = ["res://tools/environment/tamu_props.gd", "batan_tas"],
	demir_cekic = ["res://tools/environment/tamu_props.gd", "cekic"],
	erlik_orsu = ["res://tools/environment/tamu_props.gd", "ors"],
	erlik_korugu = ["res://tools/environment/tamu_props.gd", "koruk"],
	erlik_tahti = ["res://tools/environment/tamu_props.gd", "taht"],
	kagni = ["res://tools/environment/giris_props.gd", "kagni"],
	yanan_oba = ["res://tools/environment/giris_props.gd", "yanan_oba"],
	yanan_tepe = ["res://tools/environment/giris_props.gd", "yanan_tepe"],
	kopru_halat = ["res://tools/environment/kopru_props.gd", "halat"],
	kopru_kalin_halat = ["res://tools/environment/kopru_props.gd", "kalin_halat"],
	kopru_dugum = ["res://tools/environment/kopru_props.gd", "dugum"],
	kopru_kalin_dugum = ["res://tools/environment/kopru_props.gd", "kalin_dugum"],
	kopru_halat_ucu = ["res://tools/environment/kopru_props.gd", "halat_ucu"],
	kopru_aski = ["res://tools/environment/kopru_props.gd", "aski"],
	kopru_govde = ["res://tools/environment/kopru_props.gd", "govde"],
	kara_dugum = ["res://tools/environment/kok_props.gd", "dugum"],
	dev_kok = ["res://tools/environment/kok_props.gd", "dev_kok"],
	bos_taht = ["res://tools/environment/kok_props.gd", "bos_taht"],
	genc_kayin = ["res://tools/environment/kok_props.gd", "genc_kayin"],
	filiz = ["res://tools/environment/kok_props.gd", "filiz"],
	cocuk = ["res://tools/environment/kok_props.gd", "cocuk"],
	otag_diregi = ["res://tools/environment/tamu_props.gd", "direk"],
	kam_iskeleti = ["res://tools/environment/tamu_props.gd", "kam"],
	alaz_alev = ["res://tools/environment/spell_props.gd", "alaz_alev"],
	ayi_tozu = ["res://tools/environment/spell_props.gd", "ayi_tozu"],
	kam_hortumu = ["res://tools/environment/spell_props.gd", "kam_hortumu"],
	tiyin_kovuk = ["res://tools/environment/bayterek_yuva.gd", "kovuk"],
	kor_kozalak = ["res://tools/environment/bayterek_yuva.gd", "kozalak"],
	abirga_yumak = ["res://tools/environment/bayterek_yuva.gd", "yumak"],
	abirga_deri = ["res://tools/environment/bayterek_yuva.gd", "deri"],
	gok_kazi = ["res://tools/environment/bayterek_props.gd", "kaz"],
	bulut_basamak = ["res://tools/environment/bayterek_props.gd", "bulut_basamak"],
	yildiz_basamak = ["res://tools/environment/bayterek_props.gd", "yildiz_basamak"],
	ay_basamak = ["res://tools/environment/bayterek_props.gd", "ay_basamak"],
	demir_kazik = ["res://tools/environment/bayterek_props.gd", "demir_kazik"],
	ay_bulutu = ["res://tools/environment/bayterek_props.gd", "ay_bulutu"],
	yaprak_tac = ["res://tools/environment/bayterek_props.gd", "yaprak_tac"],
	yayuci = ["res://tools/environment/bayterek_props.gd", "yayuci"],
	kartal_sureti = ["res://tools/environment/bayterek_props.gd", "kartal_sureti"],
	kara_yavru = ["res://tools/environment/bayterek_props.gd", "yavru"],
	bulut_kapi = ["res://tools/environment/bayterek_props.gd", "bulut_kapi"],
	planted_gurz = ["res://tools/environment/bayterek_props.gd", "gurz"],
	asili_elbise = ["res://tools/environment/bayterek_props.gd", "elbise"],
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
	for id: String in _variants:
		if wanted.is_empty() or id in wanted:
			var rig: RefCounted = load(_variants[id][0]).new()
			rig.kind = _variants[id][1]
			_build(id, rig)
	var objects := Objects.images()
	for id in objects:
		objects[id].save_png(OUTPUT + id + ".png")


## Kareleri çekirdeklere dağıtıp çizer, sayfaya dizer. Aynı poz bir kez çizilir.
func _build(id: String, rig: RefCounted) -> void:
	var animations: Dictionary = rig.all_animations()
	var cell: Vector2i = rig.frame_size
	var poses: Array[Dictionary] = []
	for animation: Dictionary in animations.values():
		var order: Array[int] = [] # Karenin şeritteki yeri
		var strip: Array[Dictionary] = []
		for pose: Dictionary in animation.frames:
			var at := strip.find(pose)
			if at < 0:
				at = strip.size()
				strip.append(pose)
			order.append(at)
		animation.order = order
		animation.first = poses.size()
		animation.count = strip.size()
		poses.append_array(strip)
	var has_glow: bool = not rig.glow_colors.is_empty()
	var layers := ["", "_n", "_glow"].filter(func(layer: String) -> bool: return layer == "" or (rig.is_lit if layer == "_n" else has_glow))
	var drawn: Array[Dictionary] = []
	drawn.resize(poses.size())
	var draw := func(i: int) -> void:
		var frame: Image = rig.render(poses[i])
		var made := {"": frame, "area": frame.get_used_rect()}
		if rig.is_lit:
			made["_n"] = NormalMap.build(frame, cell, 1.6, 0.9)
		if has_glow:
			made["_glow"] = rig.render_glow(frame)
			made.area = made.area.merge(made["_glow"].get_used_rect()) if made["_glow"].get_used_rect().has_area() else made.area
		drawn[i] = made
	WorkerThreadPool.wait_for_group_task_completion(WorkerThreadPool.add_group_task(draw, poses.size()))
	if rig.packs_tight():
		_build_tight(id, animations, drawn, cell, layers)
		return
	var size := _arrange(animations, drawn, cell, rig.fills_between())
	for layer: String in layers:
		var sheet := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
		if layer == "_n":
			sheet.fill(NormalMap.FLAT)
		for animation: Dictionary in animations.values():
			var area: Rect2i = animation.area
			for i: int in animation.count:
				sheet.blit_rect(drawn[animation.first + i][layer], Rect2i(area.position.x, 0, area.size.x, cell.y), animation.at + Vector2i(i * area.size.x, 0))
		sheet.save_png(OUTPUT + id + layer + ".png")
	if size != cell:
		_write_frames(id, animations, cell, rig.is_lit)
	elif rig.is_lit:
		_write_texture(id) # Tek karelik nesneye SpriteFrames gerekmez.
	if has_glow:
		_write_frames(id + "_glow", animations, cell, false)
	print("%s: %d animasyon, %d kare, %s px" % [id, animations.size(), poses.size(), size])


## Büyük karelerin kayıpsız dizimi: her kare dört yanından kendi çizimine kırpılır, aynı olanlar (animasyonlar arasında da)
## bir kez durur. Karenin tam yeri AtlasTexture.margin ile korunur; bunu kullanan görsel, gölgelendiriciye `frame` verir.
func _build_tight(id: String, animations: Dictionary, drawn: Array[Dictionary], cell: Vector2i, layers: Array) -> void:
	var places: Array[int] = [] # Çizimin tekler listesindeki yeri
	var singles: Array[Dictionary] = []
	var known := {}
	for made: Dictionary in drawn:
		var key := ""
		for layer: String in layers:
			key += str(hash(made[layer].get_data())) + "/"
		var at: int = known.get(key, -1)
		if at < 0 or not layers.all(func(layer: String) -> bool: return singles[at][layer].get_data() == made[layer].get_data()):
			at = singles.size()
			known[key] = at
			made.crop = made.area.grow(EDGE).intersection(Rect2i(Vector2i.ZERO, cell))
			singles.append(made)
		places.append(at)
	var size := Vector2i.ZERO
	var spots: Array[Vector2i] = []
	for width in range(1536, 4097, 128):
		var tried: Array[Vector2i] = []
		var height := _fit(singles, width, tried)
		if height <= 4096 and (size == Vector2i.ZERO or width * height < size.x * size.y):
			size = Vector2i(width, height)
			spots = tried
	for layer: String in layers:
		var sheet := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
		if layer == "_n":
			sheet.fill(NormalMap.FLAT)
		for i in singles.size():
			sheet.blit_rect(singles[i][layer], singles[i].crop, spots[i])
		sheet.save_png(OUTPUT + id + layer + ".png")
		if layer == "_n":
			continue
		var is_lit := layer == "" and "_n" in layers
		var atlas := "SubResource(\"lit\")" if is_lit else "ExtResource(\"sheet\")"
		var regions := ""
		for i in singles.size():
			var crop: Rect2i = singles[i].crop
			regions += "[sub_resource type=\"AtlasTexture\" id=\"kare_%d\"]\natlas = %s\nregion = Rect2(%d, %d, %d, %d)\nmargin = Rect2(%d, %d, %d, %d)\n\n" % [
					i, atlas, spots[i].x, spots[i].y, crop.size.x, crop.size.y, crop.position.x, crop.position.y, cell.x - crop.size.x, cell.y - crop.size.y]
		var entries: Array[String] = []
		for animation_name: String in animations:
			var animation: Dictionary = animations[animation_name]
			var frames: Array[String] = []
			for column: int in animation.order:
				frames.append("{\n\"duration\": 1.0,\n\"texture\": SubResource(\"kare_%d\")\n}" % places[animation.first + column])
			entries.append("{\n\"frames\": [%s],\n\"loop\": %s,\n\"name\": &\"%s\",\n\"speed\": %s\n}" % [
					", ".join(frames), animation.loop, animation_name, animation.fps])
		_store_frames(id + layer, is_lit, regions, entries)
	print("%s: %d animasyon, %d kare (%d tek), %s px" % [id, animations.size(), drawn.size(), singles.size(), size])


## Dikdörtgenleri verilen enin içine, her birini en alçak durduğu yere koyar; yükseklik döner.
func _fit(singles: Array[Dictionary], width: int, spots: Array[Vector2i]) -> int:
	spots.resize(singles.size())
	var order := range(singles.size())
	order.sort_custom(func(a: int, b: int) -> bool:
		var left: Vector2i = singles[a].crop.size
		var right: Vector2i = singles[b].crop.size
		return left.y > right.y or left.y == right.y and (left.x > right.x or left.x == right.x and a < b))
	var line: Array[Vector3i] = [Vector3i(0, 0, width)] # Dolu alanın alt çizgisi: x, y, en
	var total := 0
	for i: int in order:
		var size: Vector2i = singles[i].crop.size
		var best := Vector2i(-1, 1 << 30)
		for start in line.size():
			if line[start].x + size.x > width:
				break
			var y := 0
			for part in line:
				if part.x < line[start].x + size.x and part.x + part.z > line[start].x:
					y = maxi(y, part.y)
			if y < best.y:
				best = Vector2i(line[start].x, y)
		spots[i] = best
		total = maxi(total, best.y + size.y)
		var next: Array[Vector3i] = []
		for part in line:
			if part.x < best.x:
				next.append(Vector3i(part.x, part.y, mini(part.z, best.x - part.x)))
		next.append(Vector3i(best.x, best.y + size.y, size.x))
		for part in line:
			var from := maxi(part.x, best.x + size.x)
			if part.x + part.z > from:
				next.append(Vector3i(from, part.y, part.x + part.z - from))
		line = next
	return total


## Her animasyonun sayfadaki yeri (at) ve karesinin kullanılan dilimi (area). Karakterlerde şeritler boş yanlarından
## kırpılıp yan yana dizilir; nesnelerde her satır bir animasyondur. Kare boyu (yükseklik) hiç kırpılmaz: character.gdshader ona bakar.
func _arrange(animations: Dictionary, drawn: Array[Dictionary], cell: Vector2i, is_packed: bool) -> Vector2i:
	var names := animations.keys()
	var total := 0
	var width := 0
	for animation: Dictionary in animations.values():
		animation.area = Rect2i(Vector2i.ZERO, cell)
		if is_packed:
			var used: Rect2i = drawn[animation.first].area
			for i: int in animation.count:
				used = used.merge(drawn[animation.first + i].area)
			var left := maxi(used.position.x - EDGE, 0)
			animation.area = Rect2i(left, 0, mini(used.end.x + EDGE, cell.x) - left, cell.y)
		total += animation.count * animation.area.size.x
		width = maxi(width, animation.count * animation.area.size.x)
	if is_packed:
		width = maxi(width, ceili(sqrt(total * float(cell.y))))
		names.sort_custom(func(a: String, b: String) -> bool:
			return animations[a].count * animations[a].area.size.x > animations[b].count * animations[b].area.size.x)
	var rows: Array[int] = []
	for id: String in names:
		var animation: Dictionary = animations[id]
		var long: int = animation.count * animation.area.size.x
		var row := rows.find_custom(func(filled: int) -> bool: return is_packed and filled + long <= width)
		if row < 0:
			row = rows.size()
			rows.append(0)
		animation.at = Vector2i(rows[row], row * cell.y)
		rows[row] += long
	return Vector2i(width, rows.size() * cell.y)


func _write_frames(id: String, animations: Dictionary, cell: Vector2i, is_lit: bool) -> void:
	var regions := ""
	var atlas := "SubResource(\"lit\")" if is_lit else "ExtResource(\"sheet\")"
	var entries: Array[String] = []
	for animation_name: String in animations:
		var animation: Dictionary = animations[animation_name]
		var area: Rect2i = animation.area
		for column: int in animation.count:
			regions += "[sub_resource type=\"AtlasTexture\" id=\"%s_%d\"]\natlas = %s\nregion = Rect2(%d, %d, %d, %d)\n" % [
					animation_name, column, atlas, animation.at.x + column * area.size.x, animation.at.y, area.size.x, cell.y]
			if area.size.x != cell.x:
				regions += "margin = Rect2(%d, 0, %d, 0)\n" % [area.position.x, cell.x - area.size.x]
			regions += "\n"
		var frames: Array[String] = []
		for column: int in animation.order:
			frames.append("{\n\"duration\": 1.0,\n\"texture\": SubResource(\"%s_%d\")\n}" % [animation_name, column])
		entries.append("{\n\"frames\": [%s],\n\"loop\": %s,\n\"name\": &\"%s\",\n\"speed\": %s\n}" % [
				", ".join(frames), animation.loop, animation_name, animation.fps])
	_store_frames(id, is_lit, regions, entries)


func _store_frames(id: String, is_lit: bool, regions: String, entries: Array[String]) -> void:
	var file := FileAccess.open(OUTPUT + id + "_frames.tres", FileAccess.WRITE)
	file.store_string("[gd_resource type=\"SpriteFrames\" format=3]\n\n"
			+ _sources(id, is_lit)
			+ ("[sub_resource type=\"CanvasTexture\" id=\"lit\"]\n%s\n" % LIT if is_lit else "")
			+ regions + "[resource]\nanimations = [%s]\n" % ", ".join(entries))


func _write_texture(id: String) -> void:
	var file := FileAccess.open(OUTPUT + id + "_lit.tres", FileAccess.WRITE)
	file.store_string("[gd_resource type=\"CanvasTexture\" format=3]\n\n" + _sources(id, true) + "[resource]\n" + LIT)


func _sources(id: String, is_lit: bool) -> String:
	var text := "[ext_resource type=\"Texture2D\" path=\"%s%s.png\" id=\"sheet\"]\n" % [OUTPUT, id]
	if is_lit:
		text += "[ext_resource type=\"Texture2D\" path=\"%s%s_n.png\" id=\"normal\"]\n" % [OUTPUT, id]
	return text + "\n"
