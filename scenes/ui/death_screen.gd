class_name DeathScreen
extends CanvasLayer
## Ölünce beliren "KUTUN SAVRULDU" ekranı. Diriliş, ekran tamamen karardığında yapılır.
## Altında alp'i tutan ataların ışıkları durur (Tutanlar): biri susunca söner ve ekran bir sözle uzar.

@export var dim_alpha := 0.6 ## Yazı okunurken arka planın karartısı
@export var fade_in := 0.7
@export var hold := 1.1
@export var fade_out := 0.5
@export var tired_hold := 0.18 ## Susan her ata dirilişi bu kadar uzatır, sn
@export var word_hold := 2.6 ## Söz varsa eklenen süre, sn

var _tween: Tween
var _lights := AtaIsiklari.new()
var _line := Label.new()

@onready var dim: ColorRect = $Dim
@onready var message: Label = $Message


func _ready() -> void:
	hide()
	_lights.position = Vector2(140, 168)
	_lights.size = Vector2(200, 24)
	message.add_child(_lights)
	_line.position = Vector2(40, 200)
	_line.size = Vector2(400, 20)
	_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_line.theme_type_variation = &"SpeechLabel"
	_line.add_theme_font_size_override(&"font_size", 14)
	message.add_child(_line)


## Ekran tamamen kararınca döner. Bölüm ardından oyuncuyu diriltip finish() çağırır.
## `word`: bu ölümde ne olduğu (Tutanlar.count).
func play(word := &"") -> void:
	dim.modulate.a = 0.0
	message.modulate.a = 0.0
	_lights.visible = not GameManager.is_in_giris()
	_lights.total = Tutanlar.total()
	_lights.holding = Tutanlar.holding()
	_lights.dying = 1.0 if word == Tutanlar.SILENT or word == Tutanlar.RELEASED else 0.0
	_lights.weakness = 0.0 if word != Tutanlar.FADING else 1.0 - (Tutanlar.left() - 1) / float(Tutanlar.LAST)
	_line.text = Tutanlar.line(word)
	_line.modulate.a = 0.0
	show()
	_restart_tween()
	_tween.tween_property(dim, "modulate:a", dim_alpha, fade_in)
	_tween.parallel().tween_property(message, "modulate:a", 1.0, fade_in)
	if word != &"":
		_tween.tween_callback(AudioManager.play.bind(&"ata_sustu" if word != Tutanlar.FADING else &"ata_titrer"))
		_tween.tween_property(_lights, "dying", 0.0, 1.3).set_trans(Tween.TRANS_SINE)
		_tween.parallel().tween_property(_line, "modulate:a", 1.0, 0.7)
		_tween.tween_interval(word_hold)
	_tween.tween_interval(hold + tired_hold * (Tutanlar.total() - Tutanlar.holding()))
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
