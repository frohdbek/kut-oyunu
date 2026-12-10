class_name WeaponPickup
extends Pickup
## Alınınca oyuncunun silahlarına katılır ve hemen kuşanılır.

@export var weapon: WeaponData


func flag() -> String:
	return GameManager.WEAPON + weapon.id


func grant(player: Player) -> void:
	player.take_weapon(weapon)
