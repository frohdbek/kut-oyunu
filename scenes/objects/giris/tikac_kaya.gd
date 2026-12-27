class_name TikacKaya
extends FallingStalactite
## Asılı gövdeden kopan yanık parça: altından geri takla ile kaçılır, düşünce önündeki yığını (`bound`) yıkıp yolu açar.

@export var bound: BreakableWall
@export var sense_width := 60.0


func _ready() -> void:
	super()
	var area: CollisionShape2D = sensor.get_child(0)
	area.shape = area.shape.duplicate()
	area.shape.size.x = sense_width


func _shatter() -> void:
	super()
	GameFeel.shake(5.0)
	if not bound.is_broken:
		bound.open()


## Yol bir kez açılınca kaya yeniden asılmaz.
func reset() -> void:
	if not bound.is_broken:
		super()
