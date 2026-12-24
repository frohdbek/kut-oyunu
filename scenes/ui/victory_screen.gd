class_name VictoryScreen
extends CanvasLayer
## Erlik Han yenilince açılan zafer ekranı. Hikâye burada bitmez: tahtın ardındaki yarık kökün dibine iner.
## oyuncu Tamu'da kalıp gezebilir ya da ana menüye döner. Oyun durur, kayıt alınmıştır.

const MAIN_MENU := "res://scenes/ui/main_menu.tscn"
const BOSSES := 6 ## Sarı Albastı, Albastı, Yelbegen, Tepegöz, Kara Kuş, Erlik Han

@export var dim_time := 1.2

@onready var dim: ColorRect = $Dim
@onready var panel: Control = $Center
@onready var tally: Label = %Tally
@onready var stay_button: Button = %StayButton
@onready var menu_button: Button = %MenuButton


func _ready() -> void:
	stay_button.pressed.connect(close)
	menu_button.pressed.connect(_on_menu_pressed)
	var lines := summary()
	for i in range(0, lines.size(), 2): # İki sütun: panel 270 piksele sığsın
		tally.text += ("" if i == 0 else "\n") + "     ".join(lines.slice(i, i + 2))
	get_tree().paused = true
	AudioManager.play(&"ui_open")
	dim.modulate.a = 0.0
	if UI.is_calm():
		dim.modulate.a = 1.0
	else:
		create_tween().tween_property(dim, "modulate:a", 1.0, dim_time)
	UI.pop_in(panel)
	stay_button.grab_focus()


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
		"Yenilenler: %d / %d" % [beaten, BOSSES],
		"Ata tılsımları: %d" % GameManager.count_flags(GameManager.TIN_RELIC),
		"Öğrenilen büyüler: %d" % GameManager.count_flags(GameManager.SPELL),
		"Taşınan Kut: %d" % GameManager.kut,
	])


func close() -> void:
	AudioManager.play(&"ui_back")
	get_tree().paused = false
	queue_free()


func _on_menu_pressed() -> void:
	SaveManager.save_game()
	ScreenFade.change_scene(MAIN_MENU)
