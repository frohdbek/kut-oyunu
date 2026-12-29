class_name BossIntro
extends CanvasLayer
## Boss savaşının girişi: kara şeritler iner, kamera boss'a kayar, adı Göktürk harfleriyle ve Türkçe belirir.
## Oyuncu geçemez (OT-18). İlk görüşten sonra yalnızca kısa bir ad bandıdır:
## alttaki şerit yine iner, oyunu durdurmaz. Yazılar her zaman bu kara şeridin içindedir. Düşük efektte kayma yoktur.

signal finished

const TALL_BAR := 16.0 ## Uzun boss'ta üst şeridin eni; alttaki yazıyı taşıdığı için incelmez

var focus := Vector2(0, -40) ## Kameranın baktığı yer, boss'un ayağına göre
var boss_height := 0.0 ## Doluysa boss'un tepesi üst şeridin altına sığacak biçimde bakılır, px

var holds := false ## Alp savrulsa da kamera baktığı yerde kalır (Yelbegen'in inişi)

var _follows := false ## Bir önceki sahnenin şeritleri hiç kalkmadan sürer

var _anchor := Vector2.ZERO
var _slide: Tween

var _left := 0.0
var _full := false
var _done := false
var _player: Player
var _hud: HUD ## Tam girişte gizlenen arayüz
var _camera_target := Vector2.ZERO

@onready var top_bar: ColorRect = $TopBar
@onready var bottom_bar: ColorRect = $BottomBar
@onready var card: Control = $Card
@onready var runes: TextureRect = $Card/Box/Row/Runes
@onready var title: Label = $Card/Box/Row/Title
@onready var epithet: Label = $Card/Box/Epithet


func _ready() -> void:
	add_to_group(UI.CARDS)


## Ardı ardına iki sahne: eski sahne sessizce çekilir, şeritler yerinde kalır, arayüz arada görünmez.
func take_over(old: BossIntro) -> void:
	_follows = old.is_blocking()
	old._done = true
	old.queue_free()


## full: ilk görüş (kamera, şeritler, kilit); değilse kısa ad bandı.
func play(boss: Node2D, player: Player, rune_texture: Texture2D, display_name: String, subtitle: String,
		full: bool, duration: float) -> void:
	_full = full
	_player = player
	_left = duration if full else minf(duration, 1.4)
	runes.texture = rune_texture
	runes.visible = rune_texture != null
	title.text = UI.title_case(display_name)
	epithet.text = subtitle
	epithet.visible = full and not subtitle.is_empty()
	top_bar.visible = full
	card.modulate.a = 0.0
	var calm := UI.is_calm()
	var tween := create_tween().set_parallel()
	tween.tween_property(card, "modulate:a", 1.0, 0.0 if calm else 0.35)
	if full:
		player.input_locked = true
		if boss_height > 0.0:
			top_bar.offset_bottom = TALL_BAR
			focus.y = minf(focus.y, 135.0 - TALL_BAR - 4.0 - boss_height)
			player.camera.drag_vertical_enabled = false
		_hud = (player.owner as Level).hud if player.owner is Level else null
		if _hud != null:
			_hud.set_cinematic(true)
		_camera_target = boss.global_position + focus - player.global_position
		_anchor = boss.global_position + focus
		_slide = tween
		tween.tween_property(player.camera, "position", _camera_target, 0.0 if calm else 0.8) \
				.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	for bar: ColorRect in [top_bar, bottom_bar]:
		bar.scale.y = 1.0 if calm or _follows else 0.0
		tween.tween_property(bar, "scale:y", 1.0, 0.0 if calm else 0.3)
	if not display_name.is_empty():
		AudioManager.play(&"intro_drum")


## Sahnenin ortasında alttaki şeride söz yazar; boşsa söz silinir.
func caption(text: String) -> void:
	var tween := create_tween()
	var fade := 0.0 if UI.is_calm() else 0.35
	tween.tween_property(card, "modulate:a", 0.0, fade if card.modulate.a > 0.0 else 0.0)
	tween.tween_callback(func() -> void:
		epithet.text = text
		epithet.visible = not text.is_empty())
	tween.tween_property(card, "modulate:a", 1.0 if not text.is_empty() else 0.0, fade)


## `holds` ile bakılan yer başka bir noktaya kayar.
func look_to(point: Vector2, time: float) -> void:
	create_tween().tween_property(self, "_anchor", point, 0.0 if UI.is_calm() else time) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func is_blocking() -> bool:
	return _full and not _done


## Savaş bozulunca (alp öldü, bölüm yeniden kuruldu) arena çağırır.
func skip() -> void:
	_finish()


func _process(delta: float) -> void:
	if _done:
		return
	if holds and _full and _slide != null and not _slide.is_running() and is_instance_valid(_player):
		_player.camera.position = _anchor - _player.global_position
	_left -= delta
	if _left <= 0.0:
		_finish()


func _finish() -> void:
	if _done:
		return
	_done = true
	if is_instance_valid(_hud):
		_hud.set_cinematic(false)
	if _full and is_instance_valid(_player):
		_player.input_locked = false
		_player.camera.drag_vertical_enabled = true
		if not (holds and _player.is_spirit_out()): # Dışarıdaki ruha kamera kendi yetişir (PlayerSpirit)
			var back := create_tween()
			back.tween_property(_player.camera, "position", _player.camera_rest, 0.0 if UI.is_calm() else 0.35)
	finished.emit()
	var fade := create_tween()
	fade.tween_property(card, "modulate:a", 0.0, 0.0 if UI.is_calm() else 0.4)
	fade.parallel().tween_property(top_bar, "scale:y", 0.0, 0.0 if UI.is_calm() else 0.3)
	fade.parallel().tween_property(bottom_bar, "scale:y", 0.0, 0.0 if UI.is_calm() else 0.3)
	fade.tween_callback(queue_free)
