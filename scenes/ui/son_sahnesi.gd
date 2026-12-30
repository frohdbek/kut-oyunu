class_name SonSahnesi
extends Node2D
## Dört sonun kapanışı (docs/hikaye_son.md, Bölüm 1 ve 5). Kökün dibinde seçim yapılınca açılır; açılış sahnesi gibi
## bölgelerin arka planlarından ve oyunun kendi çizimlerinden kurulur. Kayda dokunmaz: kayıt seçimden önceki anda,
## kökün dibinde (dördüncü sonda son ağaçta, bedeli ödenmiş) durur. Daha önce görülen son tuşla atlanır.

const MAIN_MENU := "res://scenes/ui/main_menu.tscn"
const BACKGROUNDS := "res://assets/backgrounds/"
const SPRITES := "res://assets/sprites/"
const GROUND := 218.0 ## Yer çizgisi, px
const WIDTH := 480.0
const LINES := {
	&"alp": "Borç gömülmez. Bekler.",
	&"kam": "Ben ödedim. Kalan sizindir.",
	&"han": "Bana verileni aldım.",
	&"birakilan": "Toprak seni aldı. Tutan kalmadı.",
}
const TITLES := {&"alp": "Dikilen Taş", &"kam": "Kayın Alp", &"han": "Alacaklı", &"birakilan": "Bırakılan"}
const NIGHT := Color("0b0f1c")
const DAWN := Color("2c3f2f")
const DEEP := Color("150a0c")

const BOSSES: Array[String] = ["sari_albasti", "albasti", "yelbegen", "tepegoz", "kara_kus", "erlik_han"]

static var ending := &"kam" ## Kökün dibi seçimden sonra yazar

@export var blend_time := 1.2
@export var line_time := 4.0
@export var fall_every := 0.62 ## Kam sonunda taşların yatışı arasındaki süre, sn

var was_seen := false
var is_over := false ## Kapanış bitti, döküm açık

var _shot: Node2D

@onready var stage: Node2D = $Stage
@onready var line_label: Label = %Line
@onready var line_panel: Control = %LinePanel
@onready var hint_label: Label = %Hint
@onready var black: ColorRect = %Black
@onready var panel: Control = %Center
@onready var back_button: Button = %BackButton
@onready var menu_button: Button = %MenuButton


func _ready() -> void:
	AudioManager.stop_music()
	was_seen = String(ending) in UI.endings_seen
	line_panel.modulate.a = 0.0
	panel.hide()
	if ending == Tutanlar.ENDING and GameManager.is_released:
		SaveManager.load_game() # Kopuş gecesi bellekteydi
	hint_label.visible = was_seen
	hint_label.text = UI.hint([["accept", "atla"]])
	back_button.pressed.connect(_go_back)
	menu_button.pressed.connect(_go_menu)
	await call("_play_" + ending)
	_show_tally()


func _unhandled_input(event: InputEvent) -> void:
	if was_seen and not is_over and not event.is_echo() and event.is_action_pressed(&"ui_accept"):
		get_viewport().set_input_as_handled()
		_show_tally()


## Taş dikildi: oba yeşerir, kütükten filiz çıkar. Ama taşın altında düğüm hâlâ atar.
func _play_alp() -> void:
	AudioManager.play_ambience(load("res://assets/audio/ambience/yazi_sabah.wav"))
	_open_shot(["yazi_sabah_sky", "yazi_sabah_far", "yazi_sabah_near"], DAWN)
	for x: float in [56.0, 166.0, 404.0]:
		_add("ak_yurt", Vector2(x, GROUND), Vector2(56, 73))
	_add("cut_birch", Vector2(262, GROUND), Vector2(36, 45))
	var sprout := _add("filiz", Vector2(262, GROUND - 21), Vector2(20, 36))
	sprout.scale = Vector2(0.05, 0.05)
	await _wait(1.6)
	create_tween().tween_property(sprout, "scale", Vector2.ONE, 2.4).set_trans(Tween.TRANS_SINE)
	await _wait(4.4)
	AudioManager.play_ambience(load("res://assets/audio/ambience/kurgan.wav"))
	_open_shot(["tamu_sky", "tamu_far", "tamu_near"], DEEP, Color(0.6, 0.55, 0.6))
	_add("dev_kok", Vector2(240, GROUND), Vector2(128, 228))
	var knot := _add("kara_dugum", Vector2(240, GROUND), Vector2(56, 66))
	_add("balbal_bos", Vector2(240, GROUND - 34), Vector2(14, 41))
	knot.modulate = Color(0.4, 0.4, 0.46)
	await _wait(2.4)
	for beat in 3: # Kor geri gelir
		AudioManager.play(&"heartbeat")
		create_tween().tween_property(knot, "modulate", Color.WHITE * (0.7 + beat * 0.25), 0.5)
		if beat == 0:
			_say(LINES[&"alp"])
		await _wait(1.5)
	await _wait(1.2)


## Sayılan taşlar tek tek yatar, gün ağarır, kesilenin yerinde genç bir kayın. Alp görünmez.
func _play_kam() -> void:
	AudioManager.play_ambience(load("res://assets/audio/ambience/yazi_gece.wav"))
	_open_shot(["yazi_gece_sky", "yazi_gece_far", "yazi_gece_near"], NIGHT)
	var stones: Array[Node2D] = []
	for i in 9:
		stones.append(_add(["balbal", "balbal_2", "balbal_3"][i % 3] if i < 6 else "balbal_damgali", Vector2(48 + i * 48, GROUND + 2), Vector2(14, 41)))
	await _wait(2.4)
	for i in stones.size():
		_fell(stones[i], 1 if i % 2 == 0 else -1)
		await _wait(fall_every)
	await _wait(2.2)
	AudioManager.play_ambience(load("res://assets/audio/ambience/yazi_sabah.wav"))
	_open_shot(["yazi_sabah_sky", "yazi_sabah_far", "yazi_sabah_near"], DAWN)
	for x: float in [66.0, 408.0]:
		_add("ak_yurt", Vector2(x, GROUND), Vector2(56, 73)).modulate = Color(0.85, 0.87, 0.93)
	_add("genc_kayin", Vector2(262, GROUND + 1), Vector2(56, 128))
	await _wait(2.8)
	_say(LINES[&"kam"])
	await _wait(line_time + 1.8) # Söz silinir; bundan sonrası sözsüzdür
	var child := _add("cocuk", Vector2(222, GROUND + 5), Vector2(24, 44))
	child.modulate.a = 0.0
	create_tween().tween_property(child, "modulate:a", 1.0, 1.4)
	await _wait(3.4)
	_far_drum()
	await _wait(1.3)
	child.play(&"Turn")
	await _wait(1.5)
	_far_drum()
	await _wait(0.9)


## Tahtta alp, altında boş taş. Bozkurt geri geri çekilir, sayım baştan başlar.
func _play_han() -> void:
	AudioManager.play_ambience(load("res://assets/audio/ambience/kurgan.wav"))
	_open_shot(["tamu_sky", "tamu_far", "tamu_near"], DEEP)
	_add("bos_taht", Vector2(240, GROUND - 6), Vector2(56, 108)).modulate = Color(0.8, 0.62, 0.62)
	var step := _add("balbal_bos", Vector2(222, GROUND - 5), Vector2(14, 41)) # Boş taş tahtın altında yatar
	step.rotation = PI * 0.5
	var alp := _add("alp_uzun", Vector2(238, GROUND - 22), Vector2(48, 76), &"Ride")
	alp.modulate = Color(1.2, 0.5, 0.42)
	var wolf := _add("asena", Vector2(140, GROUND), Vector2(48, 76), &"Sit")
	await _wait(1.8)
	var tween := create_tween().set_parallel()
	tween.tween_property(wolf, "position:x", 44.0, 3.6)
	tween.tween_property(wolf, "modulate:a", 0.0, 1.6).set_delay(2.0)
	await _wait(4.2)
	for i in 6: # Yeni taşlar iki yanda yerden çıkar
		var side := -1.0 if i % 2 == 0 else 1.0
		var stone := _add(["balbal", "balbal_2", "balbal_3"][i % 3], Vector2(240 + side * (92 + (i / 2) * 50), GROUND + 44), Vector2(14, 41), &"", true)
		create_tween().tween_property(stone, "position:y", GROUND + 2, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		AudioManager.play(&"land")
		if i == 2:
			_say(LINES[&"han"])
		await _wait(0.8)
	await _wait(line_time - 0.6)


## Sayılan taşların sonunda yüzü boş taş durur. Ona da bir çentik atılır, yanından yeni bir boş taş çıkar.
func _play_birakilan() -> void:
	AudioManager.play_ambience(load("res://assets/audio/ambience/yazi_gece.wav"))
	_open_shot(["yazi_gece_sky", "yazi_gece_far", "yazi_gece_near"], NIGHT)
	var row := Node2D.new()
	_shot.add_child(row)
	for i in 9:
		var stone := _add(["balbal", "balbal_2", "balbal_3"][i % 3] if i < 6 else "balbal_damgali", Vector2(-190 + i * 48, GROUND + 2), Vector2(14, 41))
		stone.reparent(row)
	var blank := _add("balbal_bos", Vector2(258, GROUND + 2), Vector2(14, 41))
	blank.reparent(row)
	row.position.x = 190.0
	await _wait(0.8)
	create_tween().tween_property(row, "position:x", -18.0, 5.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await _wait(5.2)
	var near := create_tween().set_parallel() # Boş taşa yaklaşılır; yer çizgisi yerinde kalır
	var focus := Vector2(264, GROUND + 8)
	near.tween_property(_shot, "scale", Vector2(2, 2), 2.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	near.tween_property(_shot, "position", -focus, 2.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await _wait(2.8)
	for i in 3: # Çentik: sayıldı
		var notch := Line2D.new()
		notch.width = 1.0
		notch.default_color = Color("0a0810")
		notch.points = PackedVector2Array([Vector2(-4 + i, -25), Vector2(0 + i, -26 + i % 2)])
		notch.position = blank.position + Vector2(0, i * 1.0)
		notch.z_index = 2
		row.add_child(notch)
		AudioManager.play(&"stone_crack")
		await _wait(0.55)
	await _wait(0.9)
	var next := _add("balbal_bos", Vector2(306, GROUND + 46), Vector2(14, 41), &"", true)
	next.reparent(row)
	create_tween().tween_property(next, "position:y", GROUND + 2, 1.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	AudioManager.play(&"boulder_roll")
	await _wait(1.8)
	_say(LINES[&"birakilan"])
	await _wait(line_time + 1.8)


func _fell(stone: Node2D, side: int) -> void:
	var tween := create_tween()
	tween.tween_property(stone, "rotation", side * PI * 0.47, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(AudioManager.play.bind(&"body_fall"))
	var freed := Sprite2D.new() # Sayılan serbest kalır
	freed.texture = load(SPRITES + "light.png")
	freed.modulate = Color(0.55, 0.85, 1.0, 0.0)
	freed.scale = Vector2(0.22, 0.22)
	freed.position = stone.position + Vector2(0, -20)
	stone.get_parent().add_child(freed)
	var rise := create_tween()
	rise.tween_interval(0.4)
	rise.tween_property(freed, "modulate:a", 0.9, 0.3)
	rise.set_parallel()
	rise.tween_property(freed, "position:y", freed.position.y - 150.0, 3.0)
	rise.tween_property(freed, "modulate:a", 0.0, 2.4).set_delay(0.6)


## Çok uzaktan tek davul vuruşu.
func _far_drum() -> void:
	AudioManager.play_at(&"kam_davul", Vector2(WIDTH * 0.5 + 420.0, GROUND))


# ---- Sahne ----

## Yeni kare: arka plan katmanları ve otlu yer; eskisinin üstünde belirir.
func _open_shot(layers: Array, ground: Color, tint := Color.WHITE) -> void:
	var old := _shot
	_shot = Node2D.new()
	stage.add_child(_shot)
	for i in layers.size():
		var image := Sprite2D.new()
		image.texture = load(BACKGROUNDS + layers[i] + ".png")
		image.centered = false
		image.modulate = tint
		_shot.add_child(image)
	var front := SonZemini.new()
	front.color = ground
	front.position.y = GROUND
	front.z_index = 2
	_shot.add_child(front)
	if UI.is_calm() or old == null:
		if old != null:
			old.queue_free()
		return
	_shot.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(_shot, "modulate:a", 1.0, blend_time)
	tween.tween_callback(old.queue_free)


## Oyunun bir çizimini kareye koyar: çok kareli ise oynar.
func _add(id: String, at: Vector2, foot: Vector2, animation := &"Idle", behind := false) -> Node2D:
	var frames_path := SPRITES + id + "_frames.tres"
	var node: Node2D
	if ResourceLoader.exists(frames_path):
		var figure := AnimatedSprite2D.new()
		figure.sprite_frames = load(frames_path)
		figure.centered = false
		figure.offset = -foot
		figure.play(animation)
		node = figure
	else:
		var image := Sprite2D.new()
		image.texture = load(SPRITES + id + ".png")
		image.centered = false
		image.offset = -foot
		node = image
	node.position = at
	node.z_index = 0 if behind else 1
	_shot.add_child(node)
	return node


func _say(text: String) -> void:
	line_label.text = text
	var tween := create_tween()
	tween.tween_property(line_panel, "modulate:a", 1.0, 0.0 if UI.is_calm() else 0.7)
	tween.tween_interval(line_time)
	tween.tween_property(line_panel, "modulate:a", 0.0, 0.0 if UI.is_calm() else 0.7)


func _wait(duration: float) -> void:
	await get_tree().create_timer(duration).timeout


# ---- Döküm ----

## Yolculuğun dökümü: yalnızca kayıtta olanlar.
static func summary() -> PackedStringArray:
	var beaten := 0
	for id in BOSSES:
		if GameManager.flags.keys().any(func(flag: String) -> bool: return flag.ends_with(".tscn:" + id)):
			beaten += 1
	return PackedStringArray([
		TranslationServer.translate("Yenilenler: %d / %d") % [beaten, BOSSES.size()],
		TranslationServer.translate("Ata tılsımları: %d") % GameManager.count_flags(GameManager.TIN_RELIC),
		TranslationServer.translate("Öğrenilen büyüler: %d") % GameManager.count_flags(GameManager.SPELL),
		TranslationServer.translate("Taşınan Kut: %d") % GameManager.kut,
	])


func _show_tally() -> void:
	if is_over:
		return
	is_over = true
	UI.mark_ending(ending)
	hint_label.hide()
	create_tween().tween_property(black, "color:a", 1.0, 0.0 if UI.is_calm() else 1.6)
	await _wait(1.8)
	line_panel.hide()
	%Title.text = TITLES[ending]
	%Quote.text = LINES[ending]
	var lines := summary()
	for i in range(0, lines.size(), 2):
		%Tally.text += ("" if i == 0 else "\n") + "     ".join(lines.slice(i, i + 2))
	%Seen.text = tr("Görülen sonlar: %d / %d") % [UI.endings_seen.size(), SonDamgalari.ORDER.size()]
	if ending == Tutanlar.ENDING:
		back_button.text = "Son Ağaca Dön"
	panel.show()
	UI.pop_in(panel)
	back_button.grab_focus()


## Kayıt kökün dibinde, seçimden önceki andadır; dördüncü sonda son ağaçtadır.
func _go_back() -> void:
	SaveManager.load_game()
	ScreenFade.change_scene(GameManager.current_level())


func _go_menu() -> void:
	SaveManager.load_game()
	ScreenFade.change_scene(MAIN_MENU)
