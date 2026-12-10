class_name ArmorPickup
extends Pickup
## Alınınca zırh heybeye girer ve hemen giyilir.

@export var armor: ArmorData


func flag() -> String:
	return armor.save_flag()


func grant(player: Player) -> void:
	player.wear(armor)
