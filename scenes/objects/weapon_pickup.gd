class_name WeaponPickup
extends Pickup
## Alınınca heybeye girer; oyuncu oradan kuşanır.

@export var weapon: WeaponData


func flag() -> String:
	return GameManager.WEAPON + weapon.id


func grant(player: Player) -> void:
	weapon.grant(player)


func equip_hint() -> String:
	return "Heybe'den kuşan"


func taught() -> ItemData:
	return weapon
