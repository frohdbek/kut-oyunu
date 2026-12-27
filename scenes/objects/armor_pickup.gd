class_name ArmorPickup
extends Pickup
## Alınınca zırh heybeye girer; oyuncu oradan giyer.

@export var armor: ArmorData


func flag() -> String:
	return armor.save_flag()


func grant(player: Player) -> void:
	armor.grant(player)


func equip_hint() -> String:
	return "Heybe'den giy"


func taught() -> ItemData:
	return armor
