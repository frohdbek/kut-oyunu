class_name StudioLogo
extends CanvasLayer
## Oyunun ilk ekranı: stüdyonun logosu belirir, durur, söner, ana menü açılır. Herhangi bir tuş, fare ya da gamepad düğmesi geçer.
## Yalnızca program açılınca görünür; oyundan ana menüye dönen onu görmez.

const MENU := "res://scenes/ui/main_menu.tscn"

@export var delay := 0.3 ## Pencere açıldıktan sonra boş zemin, sn
@export var fade_in := 1.0
@export var hold := 2.0 ## Logonun tam göründüğü süre, sn
@export var fade_out := 0.8

var is_done := false

var _aspect: Window.ContentScaleAspect
var _stretch: Window.ContentScaleStretch

@onready var logo: TextureRect = %Logo


func _ready() -> void:
	# Zemin pencerenin tamamını kaplasın: hiçbir ekranda kenarda kara şerit kalmaz, logo tam oturur
	var window := get_window()
	_aspect = window.content_scale_aspect
	_stretch = window.content_scale_stretch
	window.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	window.content_scale_stretch = Window.CONTENT_SCALE_STRETCH_FRACTIONAL
	logo.modulate.a = 0.0
	set_process_input(false)
	if SaveManager.has_travel(): # Takılan yüklemeden sonra oyun kendini yeniden açtı: yolculuk logosuz sürer
		is_done = true
		get_tree().change_scene_to_file.call_deferred(MENU) # Kararma menünün kendi geçişini yutardı
		return
	for i in 3: # Açılışın uzun ilk kareleri belirmeyi yutmasın
		await get_tree().process_frame
	set_process_input(true) # Oyun yüklenirken basılan tuş logoyu görünmeden geçmesin
	var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_interval(delay)
	tween.tween_property(logo, "modulate:a", 1.0, fade_in)
	tween.tween_interval(hold)
	tween.tween_property(logo, "modulate:a", 0.0, fade_out)
	tween.tween_callback(_finish)


func _exit_tree() -> void:
	get_window().content_scale_aspect = _aspect
	get_window().content_scale_stretch = _stretch


func _input(event: InputEvent) -> void:
	var is_press := event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton
	if is_press and event.is_pressed() and not event.is_echo():
		get_viewport().set_input_as_handled()
		_finish()


func _finish() -> void:
	if is_done:
		return
	is_done = true
	ScreenFade.change_scene(MENU)
