extends "res://tools/sprites/at.gd"
## Yılkı: bozkırda başıboş otlayan, eyersiz doru at. Boz At'ın iskeleti; yelesi gür, rengi koyu.


func _init() -> void:
	super()
	coat = Palette.HIDE
	far_coat = Palette.HIDE_FAR
	mane = Palette.HAIR


func draw(canvas: Canvas, p: Dictionary) -> void:
	_front_leg(canvas, p, "front_far", Vector2(1.5, 1), far_coat, far_coat[0])
	_back_leg(canvas, p, "back_far", Vector2(2.5, 1), far_coat, far_coat[0])
	_tail(canvas, p)
	_body(canvas, p)
	_back_leg(canvas, p, "back_near", Vector2(-0.5, 1), coat, coat[1])
	_front_leg(canvas, p, "front_near", Vector2(-1.5, 2), coat, coat[1])
	_neck(canvas, p)
	_head(canvas, p)


## Eyersiz atın Rear satırı yoktur; ürkünce doğrudan dörtnala kalkar.
func animations() -> Dictionary:
	var result := super()
	result.erase("Rear")
	return result
