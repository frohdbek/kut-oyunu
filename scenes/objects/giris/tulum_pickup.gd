class_name TulumPickup
extends Pickup
## İlk kımız tulumu: alınana kadar alp'in tulumu boştur (Gözcü Sırtı).

const FLAG := "giris:tulum"


func flag() -> String:
	return FLAG


func grant(player: Player) -> void:
	player.flask.refill()
