class_name BossIntro
extends CanvasLayer
## Boss savaşının girişi: kara şeritler iner, kamera boss'a kayar, adı Göktürk harfleriyle ve Türkçe belirir.
## Tek tuş (onay, saldırı, zıplama, duraklat) geçer. İlk görüşten sonra yalnızca kısa bir ad bandıdır:
## oyunu durdurmaz. Düşük efektte kayma yoktur.

signal finished

const BAR_HEIGHT := 34.0
const SKIP_ACTIONS: Array[StringName] = [&"ui_accept", &"light_attack", &"jump", &"pause"]

var focus := Vector2(0, -40) ## Kameranın baktığı yer, boss'un ayağına göre

var _left := 0.0
var _full := false
var _done := false
var _player: Player
var _camera_target := Vector2.ZERO

@onready var top_bar: ColorRect = $TopBar
@onready var bottom_bar: ColorRect = $BottomBar
@onready var card: Control = $Card
@onready var runes: TextureRect = $Card/Box/Runes
@onready var title: Label = $Card/Box/Title
@onready var epithet: Label = $Card/Box/Epithet


## full: ilk görüş (kamera, şeritler, kilit); değilse kısa ad bandı.
func play(boss: Node2D, player: Player, rune_texture: Texture2D, display_name: String, subtitle: String,
		full: bool, duration: float) -> void:
	_full = full
	_player = player
	_left = duration if full else minf(duration, 1.4)
	runes.texture = rune_texture
	runes.visible = rune_texture != null
	title.text = display_name.to_upper()
	epithet.text = subtitle
	epithet.visible = full and not subtitle.is_empty()
	top_bar.visible = full
	bottom_bar.visible = full
	card.modulate.a = 0.0
	var calm := UI.is_calm()
	var tween := create_tween().set_parallel()
	tween.tween_property(card, "modulate:a", 1.0, 0.0 if calm else 0.35)
	if full:
		player.input_locked = true
		_camera_target = boss.global_position + focus - player.global_position
		for bar: ColorRect in [top_bar, bottom_bar]:
			bar.scale.y = 1.0 if calm else 0.0
			tween.tween_property(bar, "scale:y", 1.0, 0.0 if calm else 0.3)
		tween.tween_property(player.camera, "position", _camera_target, 0.0 if calm else 0.8) \
				.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if not display_name.is_empty():
		AudioManager.play(&"intro_drum")


func is_blocking() -> bool:
	return _full and not _done


func skip() -> void:
	_finish()


func _process(delta: float) -> void:
	if _done:
		return
	_left -= delta
	if _full:
		for action: StringName in SKIP_ACTIONS:
			if Input.is_action_just_pressed(action):
				_finish()
				return
	if _left <= 0.0:
		_finish()


func _finish() -> void:
	if _done:
		return
	_done = true
	if _full and is_instance_valid(_player):
		_player.input_locked = false
		var back := create_tween()
		back.tween_property(_player.camera, "position", _player.camera_rest, 0.0 if UI.is_calm() else 0.35)
	finished.emit()
	var fade := create_tween()
	fade.tween_property(card, "modulate:a", 0.0, 0.0 if UI.is_calm() else 0.4)
	if _full:
		fade.parallel().tween_property(top_bar, "scale:y", 0.0, 0.0 if UI.is_calm() else 0.3)
		fade.parallel().tween_property(bottom_bar, "scale:y", 0.0, 0.0 if UI.is_calm() else 0.3)
	fade.tween_callback(queue_free)
