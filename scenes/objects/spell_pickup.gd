class_name SpellPickup
extends Pickup
## Öğrenilen kam yeteneği: ata ruhlarının bıraktığı iz. Alınınca boş büyü yuvasına takılır.

@export var spell: SpellData
@export var hover_height := 14.0
@export var needs_flag := "" ## Boş değilse bu kayıt adı gelene kadar görünmez (yenilen boss)

var _time := 0.0

@onready var visual: Node2D = $Visual


func _ready() -> void:
	super()
	if not needs_flag.is_empty() and not GameManager.has_flag(needs_flag):
		visible = false
		set_deferred(&"monitoring", false)
		GameManager.flag_set.connect(_on_flag_set)
	if not is_queued_for_deletion():
		$Visual/Icon.texture = spell.icon


func _process(delta: float) -> void:
	_time += delta
	visual.position.y = roundf(-hover_height + sin(_time * 2.2) * 2.0)


func flag() -> String:
	return spell.save_flag()


func grant(player: Player) -> void:
	player.put_spell(spell)


func _on_flag_set(flag: String) -> void:
	if flag == needs_flag:
		visible = true
		monitoring = true
