class_name GoodsData
extends ItemData
## Kuşanılmayan eşya: kımız tulumu, ata tılsımları, henüz takılamayan takılar.

enum Amount { NONE, FLAGS, FLASKS }

@export var flag := "" ## Bulunduğunu gösteren kayıt adı; amount FLAGS ise önekidir
@export var amount := Amount.NONE
@export var completed: GoodsData ## Öbür yarısı bulununca heybede bunun yerine görünen eşya (kırık yazıt)


## Heybede görünen hâli. Kayıttaki bayrağa bakar: yarıyı eskiden almış kayıtlarda da doğrudur.
func shown() -> GoodsData:
	return completed if completed != null and completed.is_owned() else self


func save_flag() -> String:
	return flag


func is_owned() -> bool:
	if flag.is_empty():
		return true
	if amount == Amount.FLAGS:
		return GameManager.count_flags(flag) > 0
	return GameManager.has_flag(flag)


func amount_text(player: Player) -> String:
	match amount:
		Amount.FLAGS:
			return str(GameManager.count_flags(flag))
		Amount.FLASKS:
			return "%d/%d" % [player.flask.charges, player.flask.max_charges]
	return ""
