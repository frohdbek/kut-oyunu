class_name DeathScreen
extends CanvasLayer
## Ölünce beliren "KUTUN SAVRULDU" ekranı. Diriliş, ekran tamamen karardığında yapılır.

@export var dim_alpha := 0.6 ## Yazı okunurken arka planın karartısı
@export var fade_in := 0.7
@export var hold := 1.1
@export var fade_out := 0.5

var _tween: Tween

@onready var dim: ColorRect = $Dim
@onready var message: Label = $Message


func _ready() -> void:
	hide()


## Ekran tamamen kararınca döner. Bölüm ardından oyuncuyu diriltip finish() çağırır.
func play() -> void:
	dim.modulate.a = 0.0
	message.modulate.a = 0.0
	show()
	_restart_tween()
	_tween.tween_property(dim, "modulate:a", dim_alpha, fade_in)
	_tween.parallel().tween_property(message, "modulate:a", 1.0, fade_in)
	_tween.tween_interval(hold)
	_tween.tween_property(dim, "modulate:a", 1.0, fade_out)
	_tween.parallel().tween_property(message, "modulate:a", 0.0, fade_out)
	await _tween.finished


func finish() -> void:
	_restart_tween()
	_tween.tween_property(dim, "modulate:a", 0.0, fade_out)
	_tween.tween_callback(hide)


# Dirilir dirilmez yeniden ölünürse eski geçiş yeni ekranı kapatmasın.
func _restart_tween() -> void:
	if _tween != null:
		_tween.kill()
	_tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
