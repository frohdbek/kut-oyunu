class_name TalismanPickup
extends Pickup
## Yerde parıldayan takı: alınınca heybeye girer, oyuncu oradan takar.

@export var talisman: TalismanData
@export var hover_height := 14.0

var _time := 0.0

@onready var visual: Node2D = $Visual


func _ready() -> void:
	super()
	if not is_queued_for_deletion():
		$Visual/Icon.texture = talisman.icon


func _process(delta: float) -> void:
	_time += delta
	visual.position.y = roundf(-hover_height + sin(_time * 2.2) * 2.0)


func flag() -> String:
	return talisman.save_flag()


func grant(player: Player) -> void:
	talisman.grant(player)


func equip_hint() -> String:
	return "Heybe'den tak"


func taught() -> ItemData:
	return talisman
