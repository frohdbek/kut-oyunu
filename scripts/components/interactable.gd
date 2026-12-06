class_name Interactable
extends Area2D
## Oyuncu içindeyken etkileşim tuşuyla kullanılan alan. "Prompt" adlı bir Label çocuğu ister.

signal interacted

@export var enabled := true

var player: Player

@onready var prompt: Label = $Prompt


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _process(_delta: float) -> void:
	prompt.visible = _is_usable()


# Yoklama yerine olay kullanılır: menünün tükettiği tuş buraya ulaşmaz.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"interact") and _is_usable():
		get_viewport().set_input_as_handled()
		interacted.emit()


func _is_usable() -> bool:
	return enabled and player != null and player.can_interact()


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		player = body


func _on_body_exited(body: Node2D) -> void:
	if body == player:
		player = null
