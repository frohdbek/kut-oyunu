class_name Offering
extends Node2D
## Adak: kansız kurban. Alp E ile bir şey bırakır: taş yığınına taş, balbala ya da taş heykele ok,
## ocağa kımız saçısı, ağaca bez, kara suya tahtadan bir suret. Her adak bir kez yapılır ve kayda geçer (`adak:<id>`).
## Karşılığı küçüktür: bir söz, biraz Kut ya da Tin, bir eşya, ya da bağlı nesnenin açılması.

enum Gift { TAS, OK, SACI, BEZ, SURET }

const FLAG := "adak:"
const PROMPTS := ["{interact}: Taş koy", "{interact}: Ok bırak", "{interact}: Saçı saç", "{interact}: Bez bağla", "{interact}: Sureti suya bırak"]
const EMPTY_FLASK := "Tulum boş."

@export var offering_id := "" ## Bütün oyunda benzersiz olmalı; kayıtta kullanılır
@export var gift := Gift.TAS
@export_multiline var line := "" ## Adaktan sonra ekranın altında
@export var kut := 0
@export var tin := 0.0 ## Anında dolan Tin
@export var item: ItemData ## Verilen eşya (sarf, takı)
@export var bound: Node2D ## open(instant) bilen nesne
@export var ribbon_color := Color(0.62, 0.14, 0.16)

var is_done := false

@onready var look: Interactable = $Look
@onready var sprite: AnimatedSprite2D = $Sprite


func _ready() -> void:
	add_to_group(&"offerings")
	UI.write(look.prompt, PROMPTS[gift])
	look.interacted.connect(_on_offer)
	sprite.visible = gift == Gift.TAS
	if GameManager.has_flag(_flag()):
		_finish(true)


func _draw() -> void:
	if not is_done:
		return
	match gift:
		Gift.OK: # Taşın dibine yaslanmış ok
			draw_line(Vector2(-6, 0), Vector2(3, -17), Color(0.36, 0.26, 0.18), 1.0)
			draw_line(Vector2(2, -15), Vector2(5, -19), Color(0.75, 0.72, 0.66), 1.0)
			draw_line(Vector2(-6, 0), Vector2(-4, -3), Color(0.55, 0.15, 0.15), 1.0)
		Gift.BEZ: # Dala bağlı kızıl bez
			draw_line(Vector2(0, -30), Vector2(3, -22), ribbon_color, 2.0)
			draw_line(Vector2(1, -30), Vector2(6, -24), ribbon_color.darkened(0.3), 1.0)


func _flag() -> String:
	return FLAG + offering_id


func _on_offer() -> void:
	if is_done:
		return
	var player: Player = look.player
	if gift == Gift.SACI:
		if player.flask.charges <= 0:
			_say(EMPTY_FLASK)
			return
		player.flask.consume()
	GameManager.set_flag(_flag())
	AudioManager.play_at(&"offering", global_position)
	if gift == Gift.SACI:
		GameFeel.spawn_particles(get_parent(), global_position + Vector2(0, -6), 1, Color(0.95, 0.92, 0.8), 10)
	_say(line)
	if kut > 0:
		GameManager.add_kut(kut)
	if tin > 0.0:
		player.tin.gain(tin)
	if item != null:
		item.grant(player)
	_finish(false)


func _finish(instant: bool) -> void:
	is_done = true
	look.enabled = false
	if gift == Gift.TAS:
		sprite.play(&"Done")
	queue_redraw()
	if bound != null:
		bound.open(instant)


func _say(text: String) -> void:
	var level := owner as Level
	if level == null:
		level = get_tree().current_scene as Level
	if level != null and not text.is_empty():
		level.hud.show_subtitle(text)
