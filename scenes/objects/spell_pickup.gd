class_name SpellPickup
extends Pickup
## Öğrenilen kam yeteneği: ata ruhlarının bıraktığı iz. Alınınca öğrenilir; oyuncu Heybe'den ya da çemberden yuvaya koyar.

@export var spell: SpellData
@export var hover_height := 14.0

var _time := 0.0

@onready var visual: Node2D = $Visual


func _ready() -> void:
	super()
	if not is_queued_for_deletion():
		$Visual/Icon.texture = spell.icon


func _process(delta: float) -> void:
	_time += delta
	visual.position.y = roundf(-hover_height + sin(_time * 2.2) * 2.0)


func flag() -> String:
	return spell.save_flag()


func grant(player: Player) -> void:
	spell.grant(player)
	if not GameManager.knows_drum():
		description = "Öğrendin, ama davulun yok. Davulsuz kam büyü yapamaz."



func equip_hint() -> String:
	return "Heybe, Kam: yuvaya koy" if GameManager.knows_drum() else ""


func taught() -> ItemData:
	return spell
