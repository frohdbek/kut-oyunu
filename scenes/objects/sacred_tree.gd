class_name SacredTree
extends Area2D
## Dilek ağacı: dinlenme ve kayıt noktası. Dinlenmenin sonuçlarını bölüm (Level) uygular.

signal rest_requested(tree: SacredTree)

@export var tree_id := "" ## Bölüm içinde benzersiz olmalı; kayıtta kullanılır
@export var dormant_tint := Color(0.6, 0.6, 0.7)

var _player: Player

@onready var visual: Node2D = $Visual
@onready var prompt: Label = $Prompt


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	set_active(false)


func _process(_delta: float) -> void:
	prompt.visible = _player != null and _player.can_interact()


# Yoklama yerine olay kullanılır: menünün tükettiği tuş buraya ulaşmaz.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"interact") and _player != null and _player.can_interact():
		get_viewport().set_input_as_handled()
		rest_requested.emit(self)


## Son dinlenilen ağaç parlak görünür.
func set_active(active: bool) -> void:
	visual.modulate = Color.WHITE if active else dormant_tint


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		_player = body


func _on_body_exited(body: Node2D) -> void:
	if body == _player:
		_player = null
