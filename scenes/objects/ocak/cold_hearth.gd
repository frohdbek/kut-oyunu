class_name ColdHearth
extends Kindling
## Sönük ocak: yalnızca Alazlama yakar, yandıktan sonra kayıtta yanık kalır. Karanlık geçidin (`DarkZone`) yolunu aydınlatır.
## Aynı `hearth_set` içindeki ocakların hepsi yanınca `bound` açılır (kapı, perde).

const FLAG := "ocak:"
const FIRE := preload("res://data/spells/alazlama.tres")
const ASK_REACH := 90.0

@export var hearth_id := "" ## Bütün oyunda benzersiz olmalı; kayıtta kullanılır
@export var hearth_set := ""
@export var bound: Node2D ## open(instant) bilen nesne


func _ready() -> void:
	add_to_group(&"cold_hearths")
	add_to_group(&"item_asks")
	lit_at_start = GameManager.has_flag(FLAG + hearth_id)
	super()
	_check_set.call_deferred(true)


func ask(player: Player) -> ItemAsk:
	if is_lit or player.global_position.distance_to(global_position) > ASK_REACH:
		return null
	return ItemAsk.of(FIRE, "{spell}: ocağın dibinde Alazlama yap", "Bu ocağı yalnız Alazlama yakar. Oba'nın ata odasında öğrenilir", "Bu ocağı Alazlama yakar.")


func ignite() -> void:
	if is_lit:
		return
	GameManager.set_flag(FLAG + hearth_id)
	SaveManager.save_game()
	set_lit(true)
	GameFeel.spawn_dust(get_parent(), global_position, 0.6)
	_check_set(false)


func _check_set(instant: bool) -> void:
	if bound == null or not is_lit:
		return
	for hearth: ColdHearth in get_tree().get_nodes_in_group(&"cold_hearths"):
		if hearth.hearth_set == hearth_set and not hearth.is_lit:
			return
	bound.open(instant)
