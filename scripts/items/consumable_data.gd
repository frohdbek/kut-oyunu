class_name ConsumableData
extends GoodsData
## Sarf eşyası: heybede sayısıyla durur, Heybe'den Enter ile kullanılır, biter. Dinlenince dolmaz;
## düşmandan düşer, yerde bulunur ya da tüccardan alınır. Etkiler sayıdır, süreli olanları `Boons` yürütür.

@export var max_carry := 5 ## Taşınabilecek en çok sayı; dolunca düşmanlar düşürmez
@export var usable := true ## Malzeme (kara polad) kullanılmaz, yalnızca harcanır
@export var heal := 0.0 ## Anında dolan can
@export var heal_over := 0.0 ## heal_time boyunca yavaş yavaş dolan can
@export var heal_time := 0.0
@export var tin := 0.0 ## Anında dolan Tin
@export var stamina_boost := 1.0 ## Stamina dolma çarpanı, boost_time boyunca
@export var power_boost := 1.0 ## Hasar çarpanı, boost_time boyunca
@export var boost_time := 0.0
@export var use_sound := &"drink"


func save_flag() -> String:
	return ""


func is_owned() -> bool:
	return count() > 0


func count() -> int:
	return GameManager.goods_count(id)


func can_drop() -> bool:
	return count() < max_carry


func amount_text(_player: Player) -> String:
	return "%d/%d" % [count(), max_carry]


func grant(_player: Player) -> void:
	GameManager.add_goods(id, 1, max_carry)


## Bir tane harcar ve etkisini verir. Hiç kalmamışsa false.
func use(player: Player) -> bool:
	if not usable or not GameManager.take_goods(id):
		return false
	if heal > 0.0:
		player.health.heal(heal)
	if tin > 0.0:
		player.tin.gain(tin)
	player.boons.apply(self)
	AudioManager.play(use_sound)
	return true
