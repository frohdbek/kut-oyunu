class_name AsciBasi
extends Kazanci
## Aşçıbaşı: Tepegöz'ün başaşçısı, kazancıların ulusu. İki kazan taşır, ikisini sırayla döker.
## Ruh kutunu her kopardığında bir kazan elinden kayar; ikisi de giderse artık yalnızca kepçe sallar.

@export var pot_count := 2

var pots := 2


func reset() -> void:
	super()
	if not is_in_group(&"enemies"):
		return # Yenilmiş
	pots = pot_count
	has_pot = true


func rip_kut(duration: float) -> void:
	var had := pots
	super(duration)
	pots = maxi(had - 1, 0)
	has_pot = pots > 0
