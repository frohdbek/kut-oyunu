class_name VictoryScreen
extends CanvasLayer
## Erlik Han yenilince açılan zafer ekranı: sönmüş otağ, diz çökmüş han, yarığa bakan alp. Hikâye burada bitmez: tahtın ardındaki yarık kökün dibine iner.
## oyuncu Tamu'da kalıp gezebilir ya da ana menüye döner. Oyun durur, kayıt alınmıştır.

const MAIN_MENU := "res://scenes/ui/main_menu.tscn"
const BOSSES := 6 ## Sarı Albastı, Albastı, Yelbegen, Tepegöz, Kara Kuş, Erlik Han

@export var fade_time := 1.4

@onready var stage: Control = $Stage
@onready var rift: OtagYarigi = $Stage/Rift
@onready var alp: AnimatedSprite2D = $Stage/Alp
@onready var panel: Control = $Center
@onready var tally: Label = %Tally
@onready var stay_button: Button = %StayButton
@onready var menu_button: Button = %MenuButton


func _ready() -> void:
	stay_button.pressed.connect(close)
	menu_button.pressed.connect(_on_menu_pressed)
	var lines := summary()
	tally.text = "     ".join(lines)
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if player != null: # Alp o anki zırhı ve silahıyla durur
		alp.sprite_frames = player.visual.sprite.sprite_frames
		alp.play(&"Idle")
	get_tree().paused = true
	AudioManager.play(&"ui_open")
	stay_button.grab_focus()
	if UI.is_calm():
		rift.amount = 1.0
		return
	stage.modulate.a = 0.0
	panel.modulate.a = 0.0
	rift.amount = 0.35
	var tween := create_tween()
	tween.tween_property(stage, "modulate:a", 1.0, fade_time)
	tween.parallel().tween_property(rift, "amount", 1.0, fade_time * 2.0).set_trans(Tween.TRANS_SINE)
	tween.parallel().tween_property(panel, "modulate:a", 1.0, 0.8).set_delay(fade_time * 0.8)


func _input(event: InputEvent) -> void:
	if ScreenFade.is_busy:
		return
	if event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


## Yolculuğun dökümü: yalnızca kayıtta olanlar.
static func summary() -> PackedStringArray:
	var beaten := 0
	for id: String in ["sari_albasti", "albasti", "yelbegen", "tepegoz", "kara_kus", "erlik_han"]:
		if GameManager.flags.keys().any(func(flag: String) -> bool: return flag.ends_with(".tscn:" + id)):
			beaten += 1
	return PackedStringArray([
		TranslationServer.translate("Yenilenler: %d / %d") % [beaten, BOSSES],
		TranslationServer.translate("Ata tılsımları: %d") % GameManager.count_flags(GameManager.TIN_RELIC),
		TranslationServer.translate("Öğrenilen büyüler: %d") % GameManager.count_flags(GameManager.SPELL),
		TranslationServer.translate("Taşınan Kut: %d") % GameManager.kut,
	])


func close() -> void:
	AudioManager.play(&"ui_back")
	get_tree().paused = false
	queue_free()


func _on_menu_pressed() -> void:
	SaveManager.save_game()
	ScreenFade.change_scene(MAIN_MENU)
