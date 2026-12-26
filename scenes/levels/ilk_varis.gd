class_name IlkVaris
extends Node
## Bir bölgeye ilk geliş (OT-155): alp geçidin ağzında durur, kamera manzaraya kayar, bölgenin adı kendi sesiyle belirir
## ve uzakta merak edilecek bir şey görünür (`UzakIz`). Yalnızca geçitten yürüyerek ya da atlı ilk girişte oynar,
## geçilemez. Oba'nın varışı kendi sahnesidir (`ObaVaris`); Gözcü Sırtı ve kökün dibi kendi başlangıçlarını taşır.

signal finished

## Bölüm dosyasının adı → kameranın baktığı nokta (px), uzaktaki iz, söz, ses.
const VISTAS := {
	"mezar_yolu": {"sound": &"varis_mezar_yolu", "aim": Vector2(690, 176), "sign": UzakIz.Kind.LAMPS, "line": "Kandilleri biri söndürüyor. Yürüyerek değil."},
	"kurgan_yazisi": {"sound": &"varis_kurgan_yazisi", "aim": Vector2(700, 190), "sign": UzakIz.Kind.STONES, "line": "Taşları biri saymış. Sonuncusunun ışığı yok."},
	"kara_orman": {"sound": &"varis_kara_orman", "aim": Vector2(620, 240), "sign": UzakIz.Kind.EYES, "line": "Yedi çift göz, tek bir gövde."},
	"tepegoz_magarasi": {"sound": &"varis_tepegoz_magarasi", "aim": Vector2(760, 230), "sign": UzakIz.Kind.MOUNTAIN, "line": "Dağ uyuyor. Gözü uyumuyor."},
	"ak_yazi": {"sound": &"varis_ak_yazi", "aim": Vector2(640, 180), "sign": UzakIz.Kind.ROOT, "line": "Işık köke iniyor. Geri çıkmıyor."},
	"bayterek_dallari": {"sound": &"varis_bayterek_dallari", "aim": Vector2(330, 2330), "sign": UzakIz.Kind.WING, "line": "Yukarıda biri, geleni çoktan gördü."},
	"yer_ucu": {"sound": &"varis_yer_ucu", "aim": Vector2(700, 200), "sign": UzakIz.Kind.RIFT, "line": "Yer burada bitiyor. Altında bir şey soluyor."},
	"tamu": {"sound": &"varis_tamu", "aim": Vector2(560, 200), "sign": UzakIz.Kind.HORNS, "line": "Burada kimse kovalanmaz. Beklenir."},
}
const GLIDE := 2.8 ## Kameranın manzaraya kayışı, sn
const HOLD := 5.6 ## Manzarada kalışı
const BACK := 2.0

var level: Level


static func flag_of(scene_path: String) -> String:
	return "varis:" + scene_path.get_file().get_basename()


## Bu geliş ilk mi? Eskiden gezilmiş bölge (eski kayıt) sessizce görülmüş sayılır.
static func is_due(scene_path: String, was_seen: bool) -> bool:
	if not VISTAS.has(scene_path.get_file().get_basename()) or GameManager.travel_exit.is_empty():
		return false
	if GameManager.has_flag(flag_of(scene_path)):
		return false
	GameManager.set_flag(flag_of(scene_path))
	return not was_seen and not GameManager.skip_boss_intros


func play(at: Level) -> void:
	level = at
	level.add_child(self)
	var player := level.player
	var vista: Dictionary = VISTAS[level.scene_file_path.get_file().get_basename()]
	var trees := get_tree().get_nodes_in_group(&"sacred_trees")
	for tree: SacredTree in trees: # Asena'nın sözü manzaradan sonra duyulsun
		tree.asena.monitoring = false
	player.input_locked = true
	player.shelter(GLIDE + HOLD + BACK + 1.5)
	level.hud.set_cinematic(true)
	var bars := _make_bars(vista.line)
	AudioManager.play(vista.sound)
	await _wait(0.7)
	player.camera.position_smoothing_enabled = false
	var rig := ObaVaris.RemoteCamera.new()
	rig.setup(player, player.global_position + player.camera_rest)
	add_child(rig)
	var sign := UzakIz.new()
	sign.kind = vista.sign
	sign.life = GLIDE * 0.5 + HOLD
	level.add_child(sign)
	rig.glide(vista.aim, GLIDE)
	await _wait(GLIDE * 0.5)
	sign.open()
	_fade(bars.get_node(^"Name"), 0.9, HOLD - 1.2)
	await _wait(GLIDE * 0.5 + 0.8)
	_fade(bars.get_node(^"Line"), 0.6, HOLD - 1.8)
	await _wait(HOLD - 0.8)
	await rig.glide(player.global_position + player.camera_rest, BACK)
	if UI.is_calm():
		await _wait(0.3)
	rig.queue_free()
	sign.queue_free()
	player.camera.position = player.camera_rest
	player.camera.reset_smoothing()
	player.camera.position_smoothing_enabled = true
	player.input_locked = false
	for tree: SacredTree in trees:
		tree.asena.monitoring = true
	level.hud.set_cinematic(false)
	var away := create_tween().set_parallel()
	away.tween_property(bars.get_node(^"Top"), "position:y", -28.0, 0.5)
	away.tween_property(bars.get_node(^"Bottom"), "position:y", 270.0, 0.5)
	finished.emit()
	await away.finished
	queue_free()


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout


func _fade(item: CanvasItem, rise: float, stay: float) -> void:
	var tween := create_tween()
	tween.tween_property(item, "modulate:a", 1.0, rise)
	tween.tween_interval(stay)
	tween.tween_property(item, "modulate:a", 0.0, 0.7)


## Kayan kara şeritler, altta bölgenin adı, alt şeridin içinde söz.
func _make_bars(text: String) -> Control:
	var layer := CanvasLayer.new()
	layer.layer = 3
	var root := Control.new()
	root.size = Vector2(480, 270)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)
	add_child(layer)
	for side: Array in [["Top", -28.0, 0.0], ["Bottom", 270.0, 242.0]]:
		var bar := ColorRect.new()
		bar.name = side[0]
		bar.color = Color.BLACK
		bar.size = Vector2(480, 28)
		bar.position.y = side[1]
		root.add_child(bar)
		create_tween().tween_property(bar, "position:y", side[2], 0.7).set_trans(Tween.TRANS_SINE)
	var name_box := Control.new()
	name_box.name = "Name"
	name_box.modulate.a = 0.0
	root.add_child(name_box)
	var title := Label.new()
	title.theme_type_variation = &"TitleLabel"
	title.text = UI.title_case(level.display_name)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.position.y = 186
	title.size = Vector2(480, 34)
	title.add_theme_color_override(&"font_shadow_color", Color(0, 0, 0, 0.85))
	title.add_theme_constant_override(&"shadow_outline_size", 6)
	name_box.add_child(title)
	var rule := TextureRect.new()
	rule.texture = preload("res://assets/ui/frames/divider.png")
	rule.stretch_mode = TextureRect.STRETCH_TILE
	rule.position = Vector2(180, 223)
	rule.size = Vector2(120, rule.texture.get_height())
	name_box.add_child(rule)
	var line := Label.new()
	line.name = "Line"
	line.theme_type_variation = &"LoreLabel"
	line.text = text
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	line.position.y = 243
	line.size = Vector2(480, 26)
	line.modulate.a = 0.0
	root.add_child(line)
	return root
