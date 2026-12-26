class_name Asena
extends Area2D
## Bozkurt Asena: oyuncu yaklaşınca kutsal ağacın yanında ışıktan belirir, sırayla kısa bilgiler verir,
## oyuncu uzaklaşınca ışığa karışır.

signal spoke(line: String)

var lines: PackedStringArray ## Her belirişinde sıradaki söylenir; bitince susar

var _player: Player
var _next_line := 0

@onready var visual: Node2D = $Visual
@onready var sprite: AnimatedSprite2D = $Visual/Sprite


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	sprite.animation_finished.connect(_on_animation_finished)
	sprite.material = ShaderMaterial.new()
	sprite.material.shader = SpriteVisual.SHADER # Kenar ışığı


func _process(_delta: float) -> void:
	if _player != null:
		visual.scale.x = -1.0 if _player.global_position.x < global_position.x else 1.0


func appear() -> void:
	visual.show()
	sprite.play(&"Appear")


## Bir dahaki belirişinde sırayı bekletip bunu söyler.
func say_next(line: String) -> void:
	lines = PackedStringArray([line]) + lines.slice(_next_line)
	_next_line = 0


func _on_body_entered(body: Node2D) -> void:
	if body is not Player:
		return
	_player = body
	if visual.visible and sprite.animation == &"Sit":
		return # Sahne onu zaten belirtti
	AudioManager.play_at(&"asena", global_position)
	appear()


func _on_body_exited(body: Node2D) -> void:
	if body != _player:
		return
	_player = null
	sprite.play(&"Vanish")


func _on_animation_finished() -> void:
	match sprite.animation:
		&"Appear":
			sprite.play(&"Sit")
			_speak()
		&"Vanish":
			visual.hide()


func _speak() -> void:
	if _player != null and _next_line < lines.size():
		spoke.emit(lines[_next_line])
		_next_line += 1
