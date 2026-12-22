class_name LoreSpot
extends Node2D
## Bakılan şey: yazıt, kesik ağaç, kapı. E ile her basışta sıradaki söz ekranın altında belirir.
## Hikâye doğrudan söylenmez; buradaki sözler kısa ve yarım kalır.

signal read(index: int)

@export_multiline var lines: PackedStringArray
@export var prompt_text := "{interact}: Bak"
@export var flag := "" ## Doluysa ilk okunuşta kayda geçer (ileride NPC'ler okur)

var _next := 0

@onready var look: Interactable = $Look


func _ready() -> void:
	add_to_group(&"lore_spots")
	UI.write(look.prompt, prompt_text)
	look.interacted.connect(_on_look)


func _on_look() -> void:
	if lines.is_empty():
		return
	var index := _next
	_next = (_next + 1) % lines.size()
	var level := owner as Level
	if level != null:
		level.hud.show_subtitle(lines[index])
	AudioManager.play(&"ui_move")
	if not flag.is_empty():
		GameManager.set_flag(flag)
	read.emit(index)
