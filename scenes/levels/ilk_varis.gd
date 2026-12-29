class_name IlkVaris
extends Node
## Bir bölgeye ilk geliş (OT-155): alp geçidin ağzında durur, kamera manzaraya kayar, bölgenin adı kendi sesiyle belirir
## ve uzakta merak edilecek bir şey görünür (`UzakIz`). Yalnızca geçitten yürüyerek ya da atlı ilk girişte oynar,
## basılı tutunca geçilir, bir kez izlenen yeni oyunda da çıkmaz. Oba'nın varışı kendi sahnesidir (`ObaVaris`); Gözcü Sırtı ve kökün dibi kendi başlangıçlarını taşır.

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
	return not was_seen and not GameManager.skip_boss_intros and not UI.has_scene(flag_of(scene_path))


func play(at: Level) -> void:
	level = at
	level.add_child(self)
	var player := level.player
	var vista: Dictionary = VISTAS[level.scene_file_path.get_file().get_basename()]
	var trees := get_tree().get_nodes_in_group(&"sacred_trees")
	for tree: SacredTree in trees: # Asena'nın sözü manzaradan sonra duyulsun
		tree.asena.monitoring = false
	var stay := UI.read_time(vista.line, GLIDE * 0.5 + HOLD - 4.5)
	var hold := HOLD + stay - (GLIDE * 0.5 + HOLD - 4.5) # Uzun çeviride manzara da o kadar uzar
	player.input_locked = true
	player.shelter(GLIDE + hold + BACK + 1.5)
	level.hud.set_cinematic(true)
	var bars := SceneBars.new()
	add_child(bars)
	bars.open()
	AudioManager.play(vista.sound)
	var skip := SceneSkip.attach(self)
	await skip.wait(0.7)
	player.camera.position_smoothing_enabled = false
	var rig := ObaVaris.RemoteCamera.new()
	rig.setup(player, player.global_position + player.camera_rest)
	add_child(rig)
	var sign := UzakIz.new()
	sign.kind = vista.sign
	sign.life = GLIDE * 0.5 + hold
	level.add_child(sign)
	rig.glide(vista.aim, GLIDE)
	await skip.wait(GLIDE * 0.5)
	sign.open()
	bars.say_title(level.display_name, 2.4)
	await skip.wait(3.5) # Ad silinir, söz onun yerine gelir
	bars.say(vista.line, stay)
	await skip.wait(GLIDE * 0.5 + hold - 3.5)
	rig.glide(player.global_position + player.camera_rest, BACK)
	await skip.wait(BACK)
	rig.queue_free()
	sign.queue_free()
	player.camera.position = player.camera_rest
	player.camera.reset_smoothing()
	player.camera.position_smoothing_enabled = true
	player.input_locked = false
	for tree: SacredTree in trees:
		tree.asena.monitoring = true
	level.hud.set_cinematic(false)
	if skip.is_skipped:
		player.end_shelter()
	skip.done()
	UI.mark_scene(flag_of(level.scene_file_path))
	finished.emit()
	await bars.close()
	queue_free()

