class_name KirikYazit
extends LoreSpot
## Hanın kırık yazıtının Tamu'daki yarısı. Oba'daki yarıyı (`needs`) taşıyan alp bakınca iki parça birleşir ve
## `flag` kayda geçer; Heybe'deki taş da tamamlanır (`GoodsData.completed`). Yarısı olmayan yalnızca eksiği okur,
## kayda bir şey geçmez, sonra dönebilir.

@export var needs: GoodsData ## Oba'daki yarı
@export_multiline var joined_lines: PackedStringArray ## Birleşince okunanlar; ilki birleşme anının sözüdür
@export var joined_title := ""

@onready var half: Sprite2D = $Yarim
@onready var whole: Sprite2D = $Tam


func _ready() -> void:
	super()
	_show_stone(GameManager.has_flag(flag))


func _on_look() -> void:
	var is_joined := GameManager.has_flag(flag)
	if not is_joined and not needs.is_owned():
		_say(lines)
		return
	if not is_joined:
		_next = 0
		_show_stone(true)
		GameManager.set_flag(flag)
		SaveManager.save_game()
		GameFeel.spawn_dust(get_parent(), global_position, 1.0)
		AudioManager.play(&"level_up")
		var level := owner as Level
		if level != null:
			level.hud.show_title(joined_title)
	_say(joined_lines)


func _say(from: PackedStringArray) -> void:
	var index := _next % from.size()
	_next = index + 1
	var level := owner as Level
	if level != null:
		level.hud.show_subtitle(from[index])
	AudioManager.play(&"ui_move")
	read.emit(index)


func _show_stone(is_whole: bool) -> void:
	half.visible = not is_whole
	whole.visible = is_whole
