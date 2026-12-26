class_name PinarDugumu
extends SpiritSeal
## Kepeneği tutan düğüm: su üstünü örtünce ruh erişemez, çekilmesini bekler. `bound` suyun kendisidir.


func _ready() -> void:
	super()
	add_to_group(&"pinar_dugumu")


func can_be_untied() -> bool:
	return super() and global_position.y < (bound as PinarSuyu).surface_y() - 2.0
