class_name ItemData
extends Resource
## Heybede görünen her eşyanın tabanı: silah, zırh, takı ve öteki eşyalar.

@export var id := "" ## Kayıtta kullanılır
@export var display_name := ""
@export_multiline var description := "" ## Heybede görünür; hikâye buradan da anlatılır
@export var icon: Texture2D


## Bulunduğunu gösteren kayıt adı. Boşsa eşya baştan vardır.
func save_flag() -> String:
	return ""


func is_owned() -> bool:
	return save_flag().is_empty() or GameManager.has_flag(save_flag())


## Düşmandan düşebilir mi: sahip olunan eşya bir daha düşmez.
func can_drop() -> bool:
	return not is_owned()


## Heybede adın yanında görünen sayı; boşsa sayı yazılmaz.
func amount_text(_player: Player) -> String:
	return ""


## Eşya bulununca: kayda geçer. Türeyenler gerekirse kendi yerine de koyar.
func grant(_player: Player) -> void:
	if not save_flag().is_empty():
		GameManager.set_flag(save_flag())
